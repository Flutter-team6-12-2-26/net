import 'dart:async';
import 'package:flutter/foundation.dart';
import '../models/article.dart';
import '../services/bookmark_service.dart';
import '../services/local_cache_service.dart';

class BookmarkProvider extends ChangeNotifier {
  final BookmarkService _bookmarkService;
  final LocalCacheService _cacheService;
  StreamSubscription<List<Article>>? _sub;

  String? _uid;
  List<Article> _bookmarks = [];

  BookmarkProvider({
    BookmarkService? bookmarkService,
    LocalCacheService? cacheService,
  })  : _bookmarkService = bookmarkService ?? BookmarkService(),
        _cacheService = cacheService ?? LocalCacheService() {
    _loadLocalBookmarks();
  }

  List<Article> get bookmarks => _bookmarks;

  Future<void> _loadLocalBookmarks() async {
    final saved = await _cacheService.loadBookmarks();
    if (saved.isNotEmpty && _bookmarks.isEmpty) {
      _bookmarks = saved;
      notifyListeners();
    }
  }

  bool isBookmarked(String articleId) {
    return _bookmarks.any((a) => a.id == articleId);
  }

  void bindUser(String? uid) {
    if (_uid == uid) return;
    _uid = uid;
    _sub?.cancel();

    if (uid == null || !_bookmarkService.isFirebaseReady) {
      return;
    }

    _sub = _bookmarkService.watchBookmarks(uid).listen((items) {
      _bookmarks = items;
      _cacheService.saveBookmarks(items);
      notifyListeners();
    });
  }

  Future<void> toggleBookmark(Article article) async {
    final exists = isBookmarked(article.id);

    if (exists) {
      _bookmarks = _bookmarks.where((a) => a.id != article.id).toList();
    } else {
      _bookmarks = [article, ..._bookmarks];
    }
    notifyListeners();
    await _cacheService.saveBookmarks(_bookmarks);

    final uid = _uid;
    if (uid != null && _bookmarkService.isFirebaseReady) {
      if (exists) {
        await _bookmarkService.removeBookmark(uid, article.id);
      } else {
        await _bookmarkService.addBookmark(uid, article);
      }
    }
  }

  Future<void> clearAll() async {
    final previous = List<Article>.from(_bookmarks);
    _bookmarks = [];
    notifyListeners();
    await _cacheService.saveBookmarks([]);

    final uid = _uid;
    if (uid != null && _bookmarkService.isFirebaseReady) {
      for (final article in previous) {
        await _bookmarkService.removeBookmark(uid, article.id);
      }
    }
  }

  @override
  void dispose() {
    _sub?.cancel();
    super.dispose();
  }
}
