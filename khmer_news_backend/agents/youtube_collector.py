from concurrent.futures import ThreadPoolExecutor, as_completed
from datetime import datetime, timezone
import logging
import re
import feedparser
import requests

from .base_collector import BaseCollector, RawNewsItem

logger = logging.getLogger(__name__)

HEADERS = {
    'User-Agent': 'Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36',
}


class YouTubeCollectorAgent(BaseCollector):
    """Collects latest videos from YouTube channels (supports UC... IDs or @handles)."""

    name = 'YouTubeCollectorAgent'

    def __init__(
        self,
        channel_ids: list[str],
        api_key: str = '',
        limit_per_channel: int = 15,
    ):
        self.channel_refs = [c.strip() for c in channel_ids if c.strip()]
        self.api_key = api_key.strip()
        self.limit_per_channel = limit_per_channel
        self._resolved_ids: dict[str, str] = {}

    def _collect_one(self, ref: str) -> list[RawNewsItem]:
        channel_id = self._resolve_channel_id(ref)
        if not channel_id:
            return []
        if self.api_key:
            return self._fetch_via_api(channel_id)
        return self._fetch_via_rss(channel_id)

    def collect(self) -> list[RawNewsItem]:
        if not self.channel_refs:
            return []
        items: list[RawNewsItem] = []
        with ThreadPoolExecutor(max_workers=min(8, len(self.channel_refs))) as pool:
            futures = {pool.submit(self._collect_one, ref): ref for ref in self.channel_refs}
            for future in as_completed(futures):
                ref = futures[future]
                try:
                    items.extend(future.result())
                except Exception as exc:
                    logger.warning('[YouTube] Failed %s: %s', ref, exc)
        return items

    def _resolve_channel_id(self, ref: str) -> str | None:
        if not ref.startswith('@'):
            return ref
        if ref in self._resolved_ids:
            return self._resolved_ids[ref]

        resp = requests.get(f'https://www.youtube.com/{ref}', headers=HEADERS, timeout=15)
        resp.raise_for_status()
        match = re.search(r'"externalId"\s*:\s*"(UC[a-zA-Z0-9_-]+)"', resp.text)
        if not match:
            match = re.search(r'channel_id=(UC[a-zA-Z0-9_-]+)', resp.text)
        if match:
            self._resolved_ids[ref] = match.group(1)
            return match.group(1)
        logger.warning('[YouTube] Could not resolve handle %s', ref)
        return None

    def _fetch_via_api(self, channel_id: str) -> list[RawNewsItem]:
        url = 'https://www.googleapis.com/youtube/v3/search'
        params = {
            'key': self.api_key,
            'channelId': channel_id,
            'part': 'snippet',
            'order': 'date',
            'type': 'video',
            'maxResults': self.limit_per_channel,
        }
        resp = requests.get(url, params=params, timeout=15)
        resp.raise_for_status()
        data = resp.json()

        results: list[RawNewsItem] = []
        for item in data.get('items', []):
            video_id = item.get('id', {}).get('videoId')
            snippet = item.get('snippet', {})
            if not video_id:
                continue

            thumbs = snippet.get('thumbnails', {})
            image_url = (
                thumbs.get('high', {}).get('url')
                or thumbs.get('medium', {}).get('url')
            )
            results.append(
                RawNewsItem(
                    title=snippet.get('title', ''),
                    description=snippet.get('description', ''),
                    link=f'https://www.youtube.com/watch?v={video_id}',
                    published_at=snippet.get(
                        'publishedAt', datetime.now(timezone.utc).isoformat()
                    ),
                    source=f"YouTube: {snippet.get('channelTitle', channel_id)}",
                    default_category='ជាតិ',
                    image_url=image_url,
                )
            )
        return results

    def _fetch_via_rss(self, channel_id: str) -> list[RawNewsItem]:
        rss_url = f'https://www.youtube.com/feeds/videos.xml?channel_id={channel_id}'
        resp = requests.get(rss_url, headers=HEADERS, timeout=15)
        resp.raise_for_status()
        feed = feedparser.parse(resp.content)

        results: list[RawNewsItem] = []
        channel_title = feed.feed.get('title', channel_id)
        for entry in feed.entries[: self.limit_per_channel]:
            thumbs = entry.get('media_thumbnail', [])
            image_url = thumbs[0].get('url') if thumbs else None
            results.append(
                RawNewsItem(
                    title=(entry.get('title') or '').strip(),
                    description=(entry.get('summary') or '').strip()[:500],
                    link=(entry.get('link') or '').strip(),
                    published_at=entry.get(
                        'published', datetime.now(timezone.utc).isoformat()
                    ),
                    source=f'YouTube: {channel_title}',
                    default_category='ជាតិ',
                    image_url=image_url,
                )
            )
        return results
