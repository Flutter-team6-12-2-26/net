import argparse
from concurrent.futures import ThreadPoolExecutor, as_completed
from http.server import BaseHTTPRequestHandler, ThreadingHTTPServer
import json
import logging
import mimetypes
import os
import threading
import time
from urllib.parse import parse_qs, urlparse
import requests
import schedule

from agents import (
    BaseCollector,
    FirestorePublisherAgent,
    GeminiProcessorAgent,
    RawNewsItem,
    RssCollectorAgent,
    TelegramCollectorAgent,
    YouTubeCollectorAgent,
)
from config import Settings

logging.basicConfig(
    level=logging.INFO,
    format='%(asctime)s [%(levelname)s] %(message)s',
)
logger = logging.getLogger(__name__)


def run_pipeline(settings: Settings, dry_run: bool = False) -> list[dict]:
    collectors: list[BaseCollector] = [
        RssCollectorAgent(settings.rss_sources),
        TelegramCollectorAgent(settings.telegram_channels),
        YouTubeCollectorAgent(
            settings.youtube_channel_ids,
            api_key=settings.youtube_api_key,
        ),
    ]

    # 1. Parallel collection from RSS, Telegram, and YouTube
    raw_items: list[RawNewsItem] = []
    with ThreadPoolExecutor(max_workers=len(collectors)) as pool:
        futures = {pool.submit(c.collect): c.name for c in collectors}
        for future in as_completed(futures):
            name = futures[future]
            try:
                batch = future.result()
                logger.info('[%s] Collected %d items', name, len(batch))
                raw_items.extend(batch)
            except Exception as exc:
                logger.error('[%s] Collector failed: %s', name, exc)

    # 2. Deduplicate by item_id
    unique_map: dict[str, RawNewsItem] = {}
    for item in raw_items:
        if item.title and item.item_id not in unique_map:
            unique_map[item.item_id] = item
    unique_items = list(unique_map.values())
    logger.info('Deduplicated: %d -> %d items', len(raw_items), len(unique_items))

    # 3. AI Filter, Summarize & Classify via Gemini (batched for Free Tier safety)
    gemini = GeminiProcessorAgent(
        api_key=settings.gemini_api_key,
        model=settings.gemini_model,
    )

    def _on_batch(partial: list[dict]) -> None:
        if not dry_run:
            return
        with _ARTICLES_LOCK:
            if len(partial) > len(_LATEST_ARTICLES) or len(_LATEST_ARTICLES) == 0:
                _LATEST_ARTICLES.clear()
                _LATEST_ARTICLES.extend(partial)

    processed = gemini.process_all(unique_items, on_batch=_on_batch)

    logger.info('Processed %d valid articles', len(processed))

    # 4. Publish to Firestore
    if dry_run:
        logger.info('[Dry Run] Skipping Firestore publish.')
        for sample in processed[:5]:
            logger.info(' - [%s] %s (%s)', sample['category'], sample['title'], sample['source'])
        return processed

    publisher = FirestorePublisherAgent(settings.firebase_credentials_path)
    publisher.publish(processed)
    return processed


_LATEST_ARTICLES: list[dict] = []
_ARTICLES_LOCK = threading.Lock()
_LOGO_CACHE: dict[str, tuple[bytes, str]] = {}
_MARKET_CACHE: dict[str, object] = {'ts': 0.0, 'data': None}
_CACHE_FILE = os.path.join(os.path.dirname(__file__), 'articles_cache.json')
_WEB_DIR = os.path.join(os.path.dirname(__file__), 'web_app')


def _load_cached_articles() -> None:
    if not os.path.exists(_CACHE_FILE):
        return
    try:
        with open(_CACHE_FILE, 'r', encoding='utf-8') as f:
            data = json.load(f)
        if isinstance(data, list) and data:
            with _ARTICLES_LOCK:
                _LATEST_ARTICLES.clear()
                _LATEST_ARTICLES.extend(data)
            logger.info('Loaded %d cached articles from disk.', len(data))
    except Exception:
        pass


def _save_cached_articles(articles: list[dict]) -> None:
    try:
        with open(_CACHE_FILE, 'w', encoding='utf-8') as f:
            json.dump(articles, f, ensure_ascii=False)
    except Exception:
        pass


def _fetch_market_data() -> list[dict]:
    now = time.time()
    if _MARKET_CACHE['data'] is not None and now - float(_MARKET_CACHE['ts']) < 180:
        return _MARKET_CACHE['data']  # type: ignore[return-value]

    items: list[dict] = []

    # 1. Try Binance public 24hr ticker (fast, reliable, rarely rate-limited)
    try:
        bn = requests.get(
            'https://api.binance.com/api/v3/ticker/24hr',
            params={'symbols': '["BTCUSDT","ETHUSDT","PAXGUSDT"]'},
            timeout=6,
        )
        if bn.status_code == 200:
            label_map = {
                'BTCUSDT': 'BTC/USD',
                'ETHUSDT': 'ETH/USD',
                'PAXGUSDT': 'មាស (XAU)',
            }
            for row in bn.json():
                sym = row.get('symbol')
                if sym in label_map:
                    price = float(row.get('lastPrice', 0))
                    change = float(row.get('priceChangePercent', 0))
                    items.append({
                        'symbol': label_map[sym],
                        'price': f'${price:,.2f}',
                        'change': round(change, 2),
                    })
    except Exception:
        pass

    # 2. Fallback to CoinGecko if Binance didn't return items
    if not items:
        try:
            cg = requests.get(
                'https://api.coingecko.com/api/v3/simple/price',
                params={
                    'ids': 'bitcoin,ethereum,pax-gold',
                    'vs_currencies': 'usd',
                    'include_24hr_change': 'true',
                },
                timeout=8,
            )
            if cg.status_code == 200:
                data = cg.json()
                for key, label in [
                    ('bitcoin', 'BTC/USD'),
                    ('ethereum', 'ETH/USD'),
                    ('pax-gold', 'មាស (XAU)'),
                ]:
                    if key in data:
                        items.append({
                            'symbol': label,
                            'price': f"${data[key]['usd']:,.2f}",
                            'change': round(float(data[key].get('usd_24h_change') or 0), 2),
                        })
        except Exception:
            pass

    # 3. USD/KHR exchange rate
    try:
        fx = requests.get('https://open.er-api.com/v6/latest/USD', timeout=8)
        if fx.status_code == 200:
            khr = fx.json().get('rates', {}).get('KHR')
            if khr:
                items.append({
                    'symbol': 'USD/KHR',
                    'price': f'{float(khr):,.0f} ៛',
                    'change': 0.0,
                })
    except Exception:
        pass

    if len(items) >= 3:
        _MARKET_CACHE['ts'] = now
        _MARKET_CACHE['data'] = items
    elif _MARKET_CACHE['data'] is not None:
        return _MARKET_CACHE['data']  # type: ignore[return-value]
    return items


def _fetch_logo_bytes(domain: str) -> tuple[bytes, str] | None:
    if domain in _LOGO_CACHE:
        return _LOGO_CACHE[domain]

    urls = [
        f'https://logo.clearbit.com/{domain}?size=256',
        f'https://{domain}/apple-touch-icon.png',
        f'https://www.google.com/s2/favicons?domain={domain}&sz=256',
        f'https://icons.duckduckgo.com/ip3/{domain}.ico',
    ]
    for url in urls:
        try:
            resp = requests.get(
                url,
                headers={'User-Agent': 'Mozilla/5.0'},
                timeout=8,
            )
            ctype = resp.headers.get('Content-Type', '')
            if (
                resp.status_code == 200
                and len(resp.content) > 400
                and ctype.startswith('image/')
            ):
                _LOGO_CACHE[domain] = (resp.content, ctype)
                return _LOGO_CACHE[domain]
        except Exception:
            continue
    return None


def _start_api_server(port: int | None = None) -> None:
    bind_port = port or int(os.getenv('PORT', '8000'))
    class ArticlesHandler(BaseHTTPRequestHandler):
        def do_HEAD(self):
            self.send_response(200)
            self.send_header('Content-Type', 'application/json; charset=utf-8')
            self.send_header('Access-Control-Allow-Origin', '*')
            self.end_headers()

        def do_GET(self):
            parsed = urlparse(self.path)
            params = parse_qs(parsed.query)

            if parsed.path == '/health':
                with _ARTICLES_LOCK:
                    count = len(_LATEST_ARTICLES)
                body = json.dumps({'status': 'ok', 'articles': count}).encode('utf-8')
                self.send_response(200)
                self.send_header('Content-Type', 'application/json; charset=utf-8')
                self.send_header('Access-Control-Allow-Origin', '*')
                self.send_header('Content-Length', str(len(body)))
                self.end_headers()
                self.wfile.write(body)
                return

            if parsed.path == '/market':
                body = json.dumps(_fetch_market_data(), ensure_ascii=False).encode('utf-8')
                self.send_response(200)
                self.send_header('Content-Type', 'application/json; charset=utf-8')
                self.send_header('Access-Control-Allow-Origin', '*')
                self.send_header('Content-Length', str(len(body)))
                self.end_headers()
                self.wfile.write(body)
                return

            if parsed.path == '/logo':
                domain = params.get('domain', [''])[0].strip()
                logo = _fetch_logo_bytes(domain) if domain else None
                if logo is None:
                    self.send_response(404)
                    self.end_headers()
                    return
                data, ctype = logo
                self.send_response(200)
                self.send_header('Content-Type', ctype)
                self.send_header('Access-Control-Allow-Origin', '*')
                self.send_header('Cache-Control', 'public, max-age=86400')
                self.send_header('Content-Length', str(len(data)))
                self.end_headers()
                self.wfile.write(data)
                return

            if parsed.path != '/articles':
                if os.path.isdir(_WEB_DIR):
                    rel_path = parsed.path.lstrip('/') or 'index.html'
                    safe_path = os.path.normpath(os.path.join(_WEB_DIR, rel_path))
                    if not safe_path.startswith(_WEB_DIR) or not os.path.isfile(safe_path):
                        safe_path = os.path.join(_WEB_DIR, 'index.html')
                    if os.path.isfile(safe_path):
                        with open(safe_path, 'rb') as f:
                            data = f.read()
                        ctype, _ = mimetypes.guess_type(safe_path)
                        self.send_response(200)
                        self.send_header('Content-Type', ctype or 'application/octet-stream')
                        self.send_header('Content-Length', str(len(data)))
                        self.end_headers()
                        self.wfile.write(data)
                        return

                if parsed.path == '/':
                    with _ARTICLES_LOCK:
                        count = len(_LATEST_ARTICLES)
                    body = json.dumps({'status': 'ok', 'articles': count}).encode('utf-8')
                    self.send_response(200)
                    self.send_header('Content-Type', 'application/json; charset=utf-8')
                    self.send_header('Access-Control-Allow-Origin', '*')
                    self.send_header('Content-Length', str(len(body)))
                    self.end_headers()
                    self.wfile.write(body)
                    return

                self.send_response(404)
                self.end_headers()
                return

            category = params.get('category', ['ទាំងអស់'])[0]

            with _ARTICLES_LOCK:
                items = list(_LATEST_ARTICLES)

            if category and category != 'ទាំងអស់':
                items = [a for a in items if a.get('category') == category]

            body = json.dumps(items, ensure_ascii=False).encode('utf-8')
            self.send_response(200)
            self.send_header('Content-Type', 'application/json; charset=utf-8')
            self.send_header('Access-Control-Allow-Origin', '*')
            self.send_header('Content-Length', str(len(body)))
            self.end_headers()
            self.wfile.write(body)

        def log_message(self, format, *args):
            return

    server = ThreadingHTTPServer(('0.0.0.0', bind_port), ArticlesHandler)
    thread = threading.Thread(target=server.serve_forever, daemon=True)
    thread.start()
    logger.info('API server listening on http://0.0.0.0:%d/articles', bind_port)


def main() -> None:
    parser = argparse.ArgumentParser(description='Khmer News Multi-Agent Backend')
    parser.add_argument('--loop', action='store_true', help='Run on a recurring schedule')
    parser.add_argument('--dry-run', action='store_true', help='Collect & process without writing to Firestore')
    parser.add_argument('--serve', action='store_true', help='Start CORS API server for Flutter Web/App')
    args = parser.parse_args()

    settings = Settings()

    def _job():
        articles = run_pipeline(settings, dry_run=args.dry_run)
        if articles:
            with _ARTICLES_LOCK:
                _LATEST_ARTICLES.clear()
                _LATEST_ARTICLES.extend(articles)
            _save_cached_articles(articles)

    _load_cached_articles()
    should_serve = args.serve or bool(os.getenv('PORT'))

    if should_serve:
        _start_api_server()
        threading.Thread(target=_job, daemon=True).start()
    else:
        _job()

    if args.loop or should_serve:
        interval = settings.fetch_interval_minutes
        logger.info('Scheduler started: running every %d minutes.', interval)
        schedule.every(interval).minutes.do(_job)
        while True:
            schedule.run_pending()
            time.sleep(10)


if __name__ == '__main__':
    main()
