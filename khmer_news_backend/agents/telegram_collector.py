from datetime import datetime, timezone
import logging
import re
from bs4 import BeautifulSoup
import requests

from .base_collector import BaseCollector, RawNewsItem

logger = logging.getLogger(__name__)

HEADERS = {
    'User-Agent': 'Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36',
}


class TelegramCollectorAgent(BaseCollector):
    """Collects recent posts from public Telegram channels via t.me/s/<channel>."""

    name = 'TelegramCollectorAgent'

    def __init__(self, channels: list[str], limit_per_channel: int = 8):
        self.channels = [c.lstrip('@') for c in channels if c.strip()]
        self.limit_per_channel = limit_per_channel

    def collect(self) -> list[RawNewsItem]:
        items: list[RawNewsItem] = []
        for channel in self.channels:
            try:
                url = f'https://t.me/s/{channel}'
                resp = requests.get(url, headers=HEADERS, timeout=15)
                resp.raise_for_status()
                items.extend(self._parse_channel_html(channel, resp.text))
            except Exception as exc:
                logger.warning('[Telegram] Failed @%s: %s', channel, exc)
        return items

    def _parse_channel_html(self, channel: str, html: str) -> list[RawNewsItem]:
        soup = BeautifulSoup(html, 'html.parser')
        messages = soup.select('.tgme_widget_message_wrap')
        results: list[RawNewsItem] = []

        for wrap in reversed(messages[-self.limit_per_channel :]):
            text_el = wrap.select_one('.tgme_widget_message_text')
            if not text_el:
                continue

            full_text = text_el.get_text(separator=' ', strip=True)
            if len(full_text) < 20:
                continue

            lines = [ln.strip() for ln in full_text.splitlines() if ln.strip()]
            title = lines[0][:140] if lines else full_text[:140]

            link_el = wrap.select_one('a.tgme_widget_message_date')
            post_link = link_el['href'] if link_el and link_el.has_attr('href') else f'https://t.me/{channel}'

            time_el = wrap.select_one('time')
            published_at = (
                time_el['datetime']
                if time_el and time_el.has_attr('datetime')
                else datetime.now(timezone.utc).isoformat()
            )

            photo_el = wrap.select_one('.tgme_widget_message_photo_wrap')
            image_url = None
            if photo_el and photo_el.has_attr('style'):
                match = re.search(r"url\(['\"]?(https?://[^'\")]+)", photo_el['style'])
                if match:
                    image_url = match.group(1)

            results.append(
                RawNewsItem(
                    title=title,
                    description=full_text[:600],
                    link=post_link,
                    published_at=published_at,
                    source=f'Telegram @{channel}',
                    default_category='ជាតិ',
                    image_url=image_url,
                )
            )
        return results
