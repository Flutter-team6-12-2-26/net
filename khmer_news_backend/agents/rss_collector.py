from datetime import datetime, timezone
import logging
import re
import feedparser
import requests

from config import RssSourceConfig
from .base_collector import BaseCollector, RawNewsItem

logger = logging.getLogger(__name__)

HEADERS = {
    'User-Agent': 'Mozilla/5.0 (compatible; KhmerNewsAgent/1.0)',
    'Accept': 'application/rss+xml, application/xml, text/xml, */*',
}


class RssCollectorAgent(BaseCollector):
    """Collects news articles from configured RSS/Atom feeds."""

    name = 'RssCollectorAgent'

    def __init__(self, sources: list[RssSourceConfig], limit_per_source: int = 10):
        self.sources = sources
        self.limit_per_source = limit_per_source

    def collect(self) -> list[RawNewsItem]:
        items: list[RawNewsItem] = []
        for source in self.sources:
            try:
                resp = requests.get(source.url, headers=HEADERS, timeout=15)
                resp.raise_for_status()
                feed = feedparser.parse(resp.content)
                for entry in feed.entries[: self.limit_per_source]:
                    items.append(self._to_raw_item(entry, source))
            except Exception as exc:
                logger.warning('[RSS] Failed %s (%s): %s', source.name, source.url, exc)
        return items

    def _to_raw_item(self, entry, source: RssSourceConfig) -> RawNewsItem:
        raw_desc = entry.get('summary') or entry.get('description') or ''
        clean_desc = re.sub(r'<[^>]+>', ' ', raw_desc)
        clean_desc = re.sub(r'\s+', ' ', clean_desc).strip()

        published = datetime.now(timezone.utc).isoformat()
        if entry.get('published_parsed'):
            dt = datetime(*entry.published_parsed[:6], tzinfo=timezone.utc)
            published = dt.isoformat()

        return RawNewsItem(
            title=(entry.get('title') or '').strip(),
            description=clean_desc,
            link=(entry.get('link') or '').strip(),
            published_at=published,
            source=source.name,
            default_category=source.category,
            image_url=self._extract_image(entry, raw_desc),
        )

    def _extract_image(self, entry, raw_html: str) -> str | None:
        for key in ('media_content', 'media_thumbnail'):
            media = entry.get(key)
            if isinstance(media, list) and media:
                url = media[0].get('url')
                if url and url.startswith('http'):
                    return url

        for link in entry.get('links', []):
            href = link.get('href', '')
            if str(link.get('type', '')).startswith('image/') and href.startswith('http'):
                return href

        for enc in entry.get('enclosures', []):
            href = enc.get('href', '') or enc.get('url', '')
            if href.startswith('http'):
                return href

        content_list = entry.get('content', [])
        content_html = content_list[0].get('value', '') if content_list else ''
        for html_chunk in (raw_html, content_html):
            match = re.search(r'<img[^>]+src=["\']([^"\']+)["\']', html_chunk, re.I)
            if match and match.group(1).startswith('http'):
                return match.group(1)
        return None
