import logging
import os
import firebase_admin
from firebase_admin import credentials, firestore

logger = logging.getLogger(__name__)


class FirestorePublisherAgent:
    """Publishes processed articles to the Firestore `articles` collection."""

    name = 'FirestorePublisherAgent'

    def __init__(self, credentials_path: str):
        self._db = None
        if credentials_path and os.path.exists(credentials_path):
            if not firebase_admin._apps:
                cred = credentials.Certificate(credentials_path)
                firebase_admin.initialize_app(cred)
            self._db = firestore.client()
        else:
            logger.warning(
                '[Firestore] Credentials not found at "%s". Running without Firestore.',
                credentials_path,
            )

    @property
    def is_ready(self) -> bool:
        return self._db is not None

    def publish(self, articles: list[dict]) -> int:
        if not self.is_ready or not articles:
            return 0

        collection = self._db.collection('articles')
        batch = self._db.batch()
        count = 0

        for article in articles:
            doc_ref = collection.document(article['id'])
            batch.set(doc_ref, article, merge=True)
            count += 1
            if count % 400 == 0:
                batch.commit()
                batch = self._db.batch()

        if count % 400 != 0:
            batch.commit()

        logger.info('[Firestore] Published %d articles.', count)
        return count
