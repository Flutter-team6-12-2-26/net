import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_core/firebase_core.dart';
import '../models/article.dart';

class BookmarkService {
  bool get isFirebaseReady => Firebase.apps.isNotEmpty;

  CollectionReference<Map<String, dynamic>>? _userBookmarks(String uid) {
    if (!isFirebaseReady) return null;
    return FirebaseFirestore.instance
        .collection('users')
        .doc(uid)
        .collection('bookmarks');
  }

  Stream<List<Article>> watchBookmarks(String uid) {
    final collection = _userBookmarks(uid);
    if (collection == null) return Stream.value([]);

    return collection
        .orderBy('publishedAt', descending: true)
        .snapshots()
        .map(
          (snapshot) => snapshot.docs
              .map((doc) => Article.fromMap(doc.data()))
              .toList(),
        );
  }

  Future<void> addBookmark(String uid, Article article) async {
    final collection = _userBookmarks(uid);
    if (collection == null) return;
    await collection.doc(article.id).set(article.toMap());
  }

  Future<void> removeBookmark(String uid, String articleId) async {
    final collection = _userBookmarks(uid);
    if (collection == null) return;
    await collection.doc(articleId).delete();
  }
}
