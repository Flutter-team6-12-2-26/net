import argparse
import base64
from concurrent.futures import ThreadPoolExecutor, as_completed
import hashlib
import hmac
from http.server import BaseHTTPRequestHandler, ThreadingHTTPServer
import json
import logging
import mimetypes
import os
import secrets
import threading
import time
from urllib.parse import parse_qs, urlencode, urlparse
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
                if name == 'YouTubeCollectorAgent' and batch:
                    video_dicts = [
                        {
                            'id': item.item_id,
                            'title': item.title,
                            'description': item.description,
                            'link': item.link,
                            'publishedAt': item.published_at,
                            'source': item.source,
                            'category': 'វីដេអូ',
                            'imageUrl': item.image_url,
                        }
                        for item in batch
                        if item.title and item.link
                    ]
                    video_dicts.sort(
                        key=lambda x: x.get('publishedAt', ''),
                        reverse=True,
                    )
                    with _VIDEOS_LOCK:
                        _LATEST_VIDEOS.clear()
                        _LATEST_VIDEOS.extend(video_dicts)
                    _save_cached_videos(video_dicts)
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
_LATEST_VIDEOS: list[dict] = []
_VIDEOS_LOCK = threading.Lock()
_LOGO_CACHE: dict[str, tuple[bytes, str]] = {}
_BASE_DIR = os.path.dirname(os.path.abspath(__file__))
_USERS_CACHE_FILE = os.path.join(_BASE_DIR, 'users_cache.json')
_VIDEOS_CACHE_FILE = os.path.join(_BASE_DIR, 'videos_cache.json')


def _load_cached_videos() -> None:
    if not os.path.exists(_VIDEOS_CACHE_FILE):
        return
    try:
        with open(_VIDEOS_CACHE_FILE, 'r', encoding='utf-8') as f:
            data = json.load(f)
        if isinstance(data, list) and data:
            with _VIDEOS_LOCK:
                _LATEST_VIDEOS.clear()
                _LATEST_VIDEOS.extend(data)
            logger.info('[VideosCache] Loaded %d cached videos', len(data))
    except Exception as exc:
        logger.warning('[VideosCache] Failed to load: %s', exc)


def _save_cached_videos(videos: list[dict]) -> None:
    try:
        with open(_VIDEOS_CACHE_FILE, 'w', encoding='utf-8') as f:
            json.dump(videos, f, ensure_ascii=False)
    except Exception as exc:
        logger.warning('[VideosCache] Failed to save: %s', exc)
_USERS_LOCK = threading.Lock()
_OAUTH_STATES: dict[str, tuple[str, float]] = {}


def _load_users() -> dict[str, dict]:
    try:
        if os.path.exists(_USERS_CACHE_FILE):
            with open(_USERS_CACHE_FILE, 'r', encoding='utf-8') as f:
                data = json.load(f)
                if isinstance(data, dict):
                    return data
    except Exception as exc:
        logger.warning('[UsersCache] Failed to load: %s', exc)
    return {}


def _save_users(users: dict[str, dict]) -> None:
    try:
        with open(_USERS_CACHE_FILE, 'w', encoding='utf-8') as f:
            json.dump(users, f, ensure_ascii=False, indent=2)
    except Exception as exc:
        logger.warning('[UsersCache] Failed to save: %s', exc)


def _hash_password(password: str, salt_hex: str | None = None) -> tuple[str, str]:
    salt = bytes.fromhex(salt_hex) if salt_hex else secrets.token_bytes(16)
    dk = hashlib.pbkdf2_hmac('sha256', password.encode('utf-8'), salt, 120_000)
    return salt.hex(), dk.hex()


def _google_config() -> tuple[str, str, str, str]:
    app_url = os.getenv('APP_URL', 'https://net-tgrv.onrender.com').strip().rstrip('/')
    client_id = os.getenv('GOOGLE_CLIENT_ID', '').strip()
    client_secret = os.getenv('GOOGLE_CLIENT_SECRET', '').strip()
    raw_redirect = os.getenv('GOOGLE_REDIRECT_URI', '').strip()
    if raw_redirect:
        redirect_uri = raw_redirect.replace('${APP_URL}', app_url)
    else:
        redirect_uri = f'{app_url}/auth/google/callback'
    return app_url, client_id, client_secret, redirect_uri


def _sanitize_origin(origin: str, fallback: str) -> str:
    origin = (origin or '').strip().rstrip('/')
    if origin.startswith('http://localhost:') or origin.startswith('http://127.0.0.1:'):
        return origin
    if origin == fallback or origin.endswith('.onrender.com'):
        return origin
    return fallback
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
        def _send_json(self, status: int, payload: object) -> None:
            body = json.dumps(payload, ensure_ascii=False).encode('utf-8')
            self.send_response(status)
            self.send_header('Content-Type', 'application/json; charset=utf-8')
            self.send_header('Access-Control-Allow-Origin', '*')
            self.send_header('Access-Control-Allow-Methods', 'GET, POST, OPTIONS')
            self.send_header('Access-Control-Allow-Headers', 'Content-Type')
            self.send_header('Content-Length', str(len(body)))
            self.end_headers()
            self.wfile.write(body)

        def do_OPTIONS(self):
            self.send_response(204)
            self.send_header('Access-Control-Allow-Origin', '*')
            self.send_header('Access-Control-Allow-Methods', 'GET, POST, OPTIONS')
            self.send_header('Access-Control-Allow-Headers', 'Content-Type')
            self.end_headers()

        def do_HEAD(self):
            self.send_response(200)
            self.send_header('Content-Type', 'application/json; charset=utf-8')
            self.send_header('Access-Control-Allow-Origin', '*')
            self.end_headers()

        def do_POST(self):
            parsed = urlparse(self.path)
            if parsed.path not in ('/auth/register', '/auth/login', '/auth/reset-password'):
                self._send_json(404, {'error': 'Not found'})
                return

            length = int(self.headers.get('Content-Length', '0') or '0')
            raw = self.rfile.read(min(length, 65536))
            try:
                data = json.loads(raw.decode('utf-8'))
            except Exception:
                self._send_json(400, {'error': 'ទិន្នន័យមិនត្រឹមត្រូវ'})
                return

            email = str(data.get('email', '')).strip().lower()
            password = str(data.get('password', ''))
            display_name = str(data.get('displayName', '')).strip()

            if '@' not in email or len(password) < 6:
                self._send_json(
                    400,
                    {'error': 'សូមបញ្ចូលអ៊ីមែល និងពាក្យសម្ងាត់យ៉ាងតិច ៦ តួអក្សរ'},
                )
                return

            with _USERS_LOCK:
                users = _load_users()
                existing = users.get(email)

                if parsed.path == '/auth/register':
                    if existing:
                        self._send_json(409, {'error': 'អ៊ីមែលនេះមានគណនីរួចហើយ'})
                        return
                    salt_hex, hash_hex = _hash_password(password)
                    uid = f'usr_{hashlib.sha256(email.encode()).hexdigest()[:16]}'
                    name = display_name or email.split('@')[0]
                    users[email] = {
                        'uid': uid,
                        'email': email,
                        'displayName': name,
                        'photoUrl': None,
                        'salt': salt_hex,
                        'passwordHash': hash_hex,
                        'provider': 'password',
                    }
                    _save_users(users)
                    self._send_json(
                        200,
                        {
                            'uid': uid,
                            'email': email,
                            'displayName': name,
                            'photoUrl': None,
                        },
                    )
                    return

                # /auth/reset-password
                if parsed.path == '/auth/reset-password':
                    if not existing:
                        self._send_json(404, {'error': 'រកមិនឃើញគណនីអ៊ីមែលនេះទេ'})
                        return
                    salt_hex, hash_hex = _hash_password(password)
                    existing['salt'] = salt_hex
                    existing['passwordHash'] = hash_hex
                    _save_users(users)
                    self._send_json(200, {'status': 'ok'})
                    return

                # /auth/login
                if not existing or not existing.get('salt'):
                    self._send_json(401, {'error': 'អ៊ីមែល ឬពាក្យសម្ងាត់មិនត្រឹមត្រូវទេ'})
                    return
                _, check_hex = _hash_password(password, existing['salt'])
                if not hmac.compare_digest(check_hex, existing.get('passwordHash', '')):
                    self._send_json(401, {'error': 'អ៊ីមែល ឬពាក្យសម្ងាត់មិនត្រឹមត្រូវទេ'})
                    return
                self._send_json(
                    200,
                    {
                        'uid': existing['uid'],
                        'email': existing['email'],
                        'displayName': existing['displayName'],
                        'photoUrl': existing.get('photoUrl'),
                    },
                )
                return

        def do_GET(self):
            parsed = urlparse(self.path)
            params = parse_qs(parsed.query)

            if parsed.path == '/auth/google/login':
                app_url, client_id, _, redirect_uri = _google_config()
                if not client_id:
                    self._send_json(500, {'error': 'GOOGLE_CLIENT_ID not configured'})
                    return
                origin = _sanitize_origin(params.get('origin', [''])[0], app_url)
                state = secrets.token_urlsafe(24)
                now = time.time()
                # Prune expired states
                for k in [k for k, (_, ts) in _OAUTH_STATES.items() if now - ts > 600]:
                    _OAUTH_STATES.pop(k, None)
                _OAUTH_STATES[state] = (origin, now)

                query = urlencode({
                    'client_id': client_id,
                    'redirect_uri': redirect_uri,
                    'response_type': 'code',
                    'scope': 'openid email profile',
                    'access_type': 'online',
                    'prompt': 'select_account',
                    'state': state,
                })
                self.send_response(302)
                self.send_header('Location', f'https://accounts.google.com/o/oauth2/v2/auth?{query}')
                self.end_headers()
                return

            if parsed.path == '/auth/google/callback':
                app_url, client_id, client_secret, redirect_uri = _google_config()
                state = params.get('state', [''])[0]
                code = params.get('code', [''])[0]
                entry = _OAUTH_STATES.pop(state, None)
                origin = entry[0] if entry else app_url

                if not code or not client_id or not client_secret:
                    self.send_response(302)
                    self.send_header('Location', f'{origin}/#google_error=missing_code')
                    self.end_headers()
                    return

                try:
                    token_resp = requests.post(
                        'https://oauth2.googleapis.com/token',
                        data={
                            'code': code,
                            'client_id': client_id,
                            'client_secret': client_secret,
                            'redirect_uri': redirect_uri,
                            'grant_type': 'authorization_code',
                        },
                        timeout=15,
                    )
                    token_resp.raise_for_status()
                    access_token = token_resp.json().get('access_token', '')
                    user_resp = requests.get(
                        'https://www.googleapis.com/oauth2/v3/userinfo',
                        headers={'Authorization': f'Bearer {access_token}'},
                        timeout=15,
                    )
                    user_resp.raise_for_status()
                    info = user_resp.json()
                    email = str(info.get('email', '')).strip().lower()
                    name = str(info.get('name', '') or email.split('@')[0]).strip()
                    photo = info.get('picture')
                    uid = f"google_{info.get('sub', '')}"

                    with _USERS_LOCK:
                        users = _load_users()
                        users[email] = {
                            'uid': uid,
                            'email': email,
                            'displayName': name,
                            'photoUrl': photo,
                            'provider': 'google',
                        }
                        _save_users(users)

                    profile_json = json.dumps({
                        'uid': uid,
                        'email': email,
                        'displayName': name,
                        'photoUrl': photo,
                    }, ensure_ascii=False).encode('utf-8')
                    encoded = base64.urlsafe_b64encode(profile_json).decode('ascii').rstrip('=')
                    self.send_response(302)
                    self.send_header('Location', f'{origin}/#google_auth={encoded}')
                    self.end_headers()
                    return
                except Exception as exc:
                    logger.warning('[GoogleOAuth] Callback failed: %s', exc)
                    self.send_response(302)
                    self.send_header('Location', f'{origin}/#google_error=oauth_failed')
                    self.end_headers()
                    return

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

            if parsed.path == '/videos':
                with _VIDEOS_LOCK:
                    items = list(_LATEST_VIDEOS)
                self._send_json(200, items)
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
    _load_cached_videos()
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
