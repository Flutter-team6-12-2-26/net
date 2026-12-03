import 'package:flutter/foundation.dart';
import '../core/constants/rss_sources.dart';
import '../models/article.dart';
import '../services/local_cache_service.dart';
import '../services/news_service.dart';

class NewsProvider extends ChangeNotifier {
  final NewsService _newsService;
  final LocalCacheService _cacheService;

  NewsProvider({
    NewsService? newsService,
    LocalCacheService? cacheService,
  })  : _newsService = newsService ?? NewsService(),
        _cacheService = cacheService ?? LocalCacheService() {
    _preloadCache();
  }

  bool _isVideoArticle(Article a) {
    final link = a.link.toLowerCase();
    return link.contains('youtube.com') ||
        link.contains('youtu.be') ||
        a.source.toLowerCase().contains('youtube');
  }

  Future<void> _preloadCache() async {
    final cached = await _cacheService.loadArticles(_selectedCategory);
    if (cached.isNotEmpty && _articles.isEmpty) {
      _articles = cached;
    }
    final cachedVideos = await _cacheService.loadArticles('វីដេអូ');
    if (cachedVideos.isNotEmpty) {
      _videos = cachedVideos;
    } else if (_videos.isEmpty) {
      _videos = _cacheService.offlineFallbackArticles('វីដេអូ');
    }
    notifyListeners();
  }

  String _selectedCategory = RssSources.categories.first;
  List<Article> _articles = [];
  List<Article> _videos = [];
  bool _isLoading = false;
  bool _isOffline = false;
  String? _errorMessage;

  String get selectedCategory => _selectedCategory;
  List<Article> get articles => _articles;
  List<Article> get videos => _videos;
  bool get isLoading => _isLoading;
  bool get isOffline => _isOffline;
  String? get errorMessage => _errorMessage;

  Future<void> loadNews({String? category}) async {
    if (category != null) {
      _selectedCategory = category;
    }

    // Show cached old news immediately without blocking with a loading shimmer
    final cached = await _cacheService.loadArticles(_selectedCategory);
    if (cached.isNotEmpty) {
      _articles = cached;
      _isLoading = false;
      _errorMessage = null;
      notifyListeners();
    } else {
      _isLoading = true;
      _errorMessage = null;
      notifyListeners();
    }

    try {
      final fetched = await _newsService.fetchByCategory(_selectedCategory);
      if (fetched.isNotEmpty) {
        _articles = fetched;
        _isOffline = false;
        await _cacheService.saveArticles(_selectedCategory, fetched);

        if (_selectedCategory == 'វីដេអូ') {
          _videos = fetched;
          await _cacheService.saveArticles('វីដេអូ', fetched);
        } else {
          final fetchedVideos = fetched.where(_isVideoArticle).toList();
          if (fetchedVideos.length > _videos.length) {
            _videos = fetchedVideos;
            await _cacheService.saveArticles('វីដេអូ', fetchedVideos);
          }
          // Also refresh full dedicated /videos feed in the background
          loadVideos();
        }
      } else {
        await _loadOfflineData();
      }
    } catch (_) {
      await _loadOfflineData();
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> loadVideos() async {
    try {
      final fetched = await _newsService.fetchByCategory('វីដេអូ');
      if (fetched.isNotEmpty) {
        _videos = fetched;
        await _cacheService.saveArticles('វីដេអូ', fetched);
        notifyListeners();
      }
    } catch (_) {
      // Keep cached/offline videos if network fails.
    }
  }

  Future<void> _loadOfflineData() async {
    final cached = await _cacheService.loadArticles(_selectedCategory);
    if (cached.isNotEmpty) {
      _articles = cached;
    } else {
      _articles = _cacheService.offlineFallbackArticles(_selectedCategory);
    }
    _isOffline = true;
    _errorMessage = null;
  }

  List<Article> searchArticles(String query) {
    final normalized = query.trim().toLowerCase();
    if (normalized.isEmpty) return _articles;

    return _articles.where((article) {
      return article.title.toLowerCase().contains(normalized) ||
          article.description.toLowerCase().contains(normalized) ||
          article.source.toLowerCase().contains(normalized);
    }).toList();
  }
}
