from abc import ABC, abstractmethod
from dataclasses import dataclass
import hashlib


@dataclass
class RawNewsItem:
    title: str
    description: str
    link: str
    published_at: str
    source: str
    default_category: str = 'ជាតិ'
    image_url: str | None = None

    @property
    def item_id(self) -> str:
        key = self.link or self.title
        return hashlib.sha256(key.encode('utf-8')).hexdigest()[:20]


class BaseCollector(ABC):
    """Base interface for all news/social media collector agents."""

    name: str = 'BaseCollector'

    @abstractmethod
    def collect(self) -> list[RawNewsItem]:
        """Fetch recent items from the target source."""
