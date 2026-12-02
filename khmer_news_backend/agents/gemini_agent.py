import json
import logging
import time
from google import genai
from google.genai import types

from config import CATEGORIES
from .base_collector import RawNewsItem

logger = logging.getLogger(__name__)


class GeminiProcessorAgent:
    """Uses Gemini API in batches to filter spam, summarize/translate to Khmer, and classify."""

    name = 'GeminiProcessorAgent'

    def __init__(
        self,
        api_key: str,
        model: str = 'gemini-2.5-flash',
        batch_size: int = 10,
        delay_seconds: float = 4.5,
    ):
        self.model = model
        self.batch_size = batch_size
        self.delay_seconds = delay_seconds
        self._client = (
            genai.Client(api_key=api_key)
            if api_key and not api_key.startswith('your_')
            else None
        )

    def process_all(self, items: list[RawNewsItem], on_batch=None) -> list[dict]:
        """Processes items in batches to stay well within Free Tier RPM limits."""
        if not items:
            return []
        if self._client is None:
            out = [self._fallback_article(item) for item in items]
            if on_batch:
                on_batch(out)
            return out

        results: list[dict] = []
        for i in range(0, len(items), self.batch_size):
            batch = items[i : i + self.batch_size]
            if i > 0:
                time.sleep(self.delay_seconds)
            processed_batch = self._process_batch(batch)
            results.extend(processed_batch)
            if on_batch:
                on_batch(list(results))
        return results

    def _process_batch(self, batch: list[RawNewsItem]) -> list[dict]:
        payload = [
            {
                'index': idx,
                'source': item.source,
                'title': item.title,
                'text': item.description[:600],
            }
            for idx, item in enumerate(batch)
        ]

        prompt = (
            'You are a professional Khmer newsroom editor.\n'
            'For each item in the JSON array below:\n'
            '1. Set is_news=false if it is spam, ads, or meaningless.\n'
            '2. Write a clean, formal, well-structured Khmer headline (title_km) '
            'using proper Khmer spelling and no unnecessary English words.\n'
            '3. Write a neat 2-sentence formal Khmer news summary (summary_km).\n'
            f'4. Classify category as exactly one of: {CATEGORIES}.\n'
            '5. Keep the exact index.\n\n'
            f'Items:\n{json.dumps(payload, ensure_ascii=False)}'
        )

        for attempt in range(2):
            try:
                response = self._client.models.generate_content(
                    model=self.model,
                    contents=prompt,
                    config=types.GenerateContentConfig(
                        response_mime_type='application/json',
                        response_schema={
                            'type': 'ARRAY',
                            'items': {
                                'type': 'OBJECT',
                                'properties': {
                                    'index': {'type': 'INTEGER'},
                                    'is_news': {'type': 'BOOLEAN'},
                                    'title_km': {'type': 'STRING'},
                                    'summary_km': {'type': 'STRING'},
                                    'category': {'type': 'STRING'},
                                },
                                'required': [
                                    'index',
                                    'is_news',
                                    'title_km',
                                    'summary_km',
                                    'category',
                                ],
                            },
                        },
                    ),
                )
                parsed = json.loads(response.text)
                by_index = {entry['index']: entry for entry in parsed}

                out: list[dict] = []
                for idx, item in enumerate(batch):
                    data = by_index.get(idx)
                    if data is None:
                        out.append(self._fallback_article(item))
                        continue
                    if not data.get('is_news', True):
                        continue
                    category = data.get('category', item.default_category)
                    if category not in CATEGORIES:
                        category = item.default_category
                    out.append(
                        {
                            'id': item.item_id,
                            'title': data.get('title_km') or item.title,
                            'description': data.get('summary_km') or item.description,
                            'imageUrl': item.image_url,
                            'link': item.link,
                            'publishedAt': item.published_at,
                            'source': item.source,
                            'category': category,
                        }
                    )
                return out
            except Exception as exc:
                err = str(exc)
                if ('RESOURCE_EXHAUSTED' in err or '503' in err or 'UNAVAILABLE' in err) and attempt == 0:
                    wait_sec = 20 if 'RESOURCE_EXHAUSTED' in err else 6
                    logger.warning('[Gemini] Temporary error, retrying in %ds...', wait_sec)
                    time.sleep(wait_sec)
                    continue
                logger.warning('[Gemini] Batch fallback: %s', exc)
                return [self._fallback_article(item) for item in batch]

        return [self._fallback_article(item) for item in batch]

    def _fallback_article(self, item: RawNewsItem) -> dict:
        return {
            'id': item.item_id,
            'title': item.title,
            'description': item.description,
            'imageUrl': item.image_url,
            'link': item.link,
            'publishedAt': item.published_at,
            'source': item.source,
            'category': item.default_category,
        }
