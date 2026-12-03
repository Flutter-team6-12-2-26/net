import os
from dataclasses import dataclass, field
from dotenv import load_dotenv

load_dotenv()

CATEGORIES = ['ជាតិ', 'សេដ្ឋកិច្ច', 'ទីផ្សារ', 'បច្ចេកវិទ្យា', 'កីឡា', 'អន្តរជាតិ']


def _split_csv(value: str) -> list[str]:
    return [item.strip() for item in value.split(',') if item.strip()]


@dataclass(frozen=True)
class RssSourceConfig:
    name: str
    category: str
    url: str


DEFAULT_RSS_SOURCES = [
    RssSourceConfig('កម្ពុជាថ្មី', 'ជាតិ', 'https://kampucheathmey.com/feed'),
    RssSourceConfig('ដើមអម្ពិល', 'ជាតិ', 'https://dap-news.com/feed/'),
    RssSourceConfig('ខេមបូចា', 'ជាតិ', 'https://cambojanews.com/feed/'),
    RssSourceConfig(
        'ព័ត៌មាន Google ខ្មែរ',
        'ជាតិ',
        'https://news.google.com/rss?hl=km&gl=KH&ceid=KH:km',
    ),
    RssSourceConfig(
        'BBC សេដ្ឋកិច្ច',
        'សេដ្ឋកិច្ច',
        'https://feeds.bbci.co.uk/news/business/rss.xml',
    ),
    RssSourceConfig(
        'CoinDesk ទីផ្សារ',
        'ទីផ្សារ',
        'https://www.coindesk.com/arc/outboundfeeds/rss/',
    ),
    RssSourceConfig(
        'Yahoo ហិរញ្ញវត្ថុ',
        'ទីផ្សារ',
        'https://finance.yahoo.com/news/rssindex',
    ),
    RssSourceConfig(
        'Google ទីផ្សារ',
        'ទីផ្សារ',
        'https://news.google.com/rss/search?q=Bitcoin+OR+Gold+OR+Forex+market&hl=en-US&gl=US&ceid=US:en',
    ),
    RssSourceConfig(
        'BBC បច្ចេកវិទ្យា',
        'បច្ចេកវិទ្យា',
        'https://feeds.bbci.co.uk/news/technology/rss.xml',
    ),
    RssSourceConfig(
        'BBC កីឡា',
        'កីឡា',
        'https://feeds.bbci.co.uk/sport/rss.xml',
    ),
    RssSourceConfig(
        'BBC អន្តរជាតិ',
        'អន្តរជាតិ',
        'https://feeds.bbci.co.uk/news/world/rss.xml',
    ),
]


DEFAULT_YOUTUBE_CHANNELS = [
    '@freshnewstv',
    '@PNNTV',
    '@KampucheathmeyDaily',
    '@VOAKhmer',
    '@RFAKhmer',
    '@BTVNewsCambodia',
    '@CNCNewsCambodia',
    '@HangMeasHDTV',
    '@ThmeyThmeyOfficial',
    '@BBCNews',
]


def _merge_youtube_channels(env_value: str) -> list[str]:
    merged: list[str] = []
    for ch in [*_split_csv(env_value), *DEFAULT_YOUTUBE_CHANNELS]:
        if ch and ch not in merged:
            merged.append(ch)
    return merged


@dataclass
class Settings:
    gemini_api_key: str = os.getenv('GEMINI_API_KEY', '')
    gemini_model: str = os.getenv('GEMINI_MODEL', 'gemini-2.5-flash')
    firebase_credentials_path: str = os.getenv(
        'FIREBASE_CREDENTIALS_PATH', 'serviceAccountKey.json'
    )
    youtube_api_key: str = os.getenv('YOUTUBE_API_KEY', '')
    telegram_channels: list[str] = field(
        default_factory=lambda: _split_csv(os.getenv('TELEGRAM_CHANNELS', ''))
    )
    youtube_channel_ids: list[str] = field(
        default_factory=lambda: _merge_youtube_channels(
            os.getenv('YOUTUBE_CHANNEL_IDS', '')
        )
    )
    fetch_interval_minutes: int = int(os.getenv('FETCH_INTERVAL_MINUTES', '15'))
    rss_sources: list[RssSourceConfig] = field(
        default_factory=lambda: list(DEFAULT_RSS_SOURCES)
    )
