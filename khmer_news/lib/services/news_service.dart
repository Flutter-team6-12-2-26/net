import 'dart:convert';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;
import 'package:xml/xml.dart';
import '../core/constants/rss_sources.dart';
import '../core/utils/date_formatter.dart';
import '../models/article.dart';

class NewsService {
  final http.Client _client;

  static const Map<String, String> _requestHeaders = {
    'User-Agent': 'Mozilla/5.0 (Linux; Android 13) AppleWebKit/537.36',
    'Accept': 'application/rss+xml, application/xml, text/xml, */*',
  };

  NewsService({http.Client? client}) : _client = client ?? http.Client();

  Future<List<Article>> fetchByCategory(String category) async {
    final isVideoTab = category == 'វីដេអូ';
    if (isVideoTab) {
      final dedicatedVideos = await _fetchDedicatedVideos();
      if (dedicatedVideos.isNotEmpty) return dedicatedVideos;
    }

    final queryCategory = isVideoTab ? 'ទាំងអស់' : category;

    final firestoreArticles = await _fetchFromFirestore(queryCategory);
    if (firestoreArticles.isNotEmpty) {
      return isVideoTab ? _filterVideos(firestoreArticles) : firestoreArticles;
    }

    final localBackendArticles = await _fetchFromLocalBackend(queryCategory);
    if (localBackendArticles.isNotEmpty) {
      return isVideoTab
          ? _filterVideos(localBackendArticles)
          : localBackendArticles;
    }

    final sources = RssSources.byCategory(queryCategory);
    final results = await Future.wait(
      sources.map((source) => _fetchSource(source)),
    );

    final articles = results.expand((list) => list).toList()
      ..sort((a, b) => b.publishedAt.compareTo(a.publishedAt));

    return isVideoTab ? _filterVideos(articles) : articles;
  }

  List<Article> _filterVideos(List<Article> items) {
    return items.where((a) {
      final link = a.link.toLowerCase();
      return link.contains('youtube.com') ||
          link.contains('youtu.be') ||
          a.source.toLowerCase().contains('youtube');
    }).toList();
  }

  Future<List<Article>> _fetchDedicatedVideos() async {
    final candidates = kIsWeb &&
            (Uri.base.host == 'localhost' || Uri.base.host == '127.0.0.1')
        ? ['http://127.0.0.1:8000', 'https://net-tgrv.onrender.com']
        : ['https://net-tgrv.onrender.com', 'http://127.0.0.1:8000'];

    for (final baseUrl in candidates) {
      try {
        final response = await _client
            .get(Uri.parse('$baseUrl/videos'))
            .timeout(const Duration(seconds: 6));
        if (response.statusCode != 200) continue;
        final text = utf8.decode(response.bodyBytes).trim();
        if (!text.startsWith('[')) continue;
        final decoded = jsonDecode(text) as List<dynamic>;
        if (decoded.isEmpty) continue;
        return decoded
            .map((item) => Article.fromMap(item as Map<String, dynamic>))
            .toList();
      } catch (_) {
        continue;
      }
    }
    return [];
  }

  Future<List<Article>> _fetchFromLocalBackend(String category) async {
    final candidates = kIsWeb &&
            (Uri.base.host == 'localhost' || Uri.base.host == '127.0.0.1')
        ? ['http://127.0.0.1:8000', 'https://net-tgrv.onrender.com']
        : ['https://net-tgrv.onrender.com', 'http://127.0.0.1:8000'];

    for (final baseUrl in candidates) {
      try {
        final uri = Uri.parse('$baseUrl/articles').replace(
          queryParameters: {'category': category},
        );
        final response =
            await _client.get(uri).timeout(const Duration(seconds: 8));
        if (response.statusCode != 200) continue;

        final decoded =
            jsonDecode(utf8.decode(response.bodyBytes)) as List<dynamic>;
        if (decoded.isEmpty) continue;
        return decoded
            .map((item) => Article.fromMap(item as Map<String, dynamic>))
            .toList();
      } catch (_) {
        continue;
      }
    }
    return [];
  }

  Future<List<Article>> _fetchFromFirestore(String category) async {
    if (Firebase.apps.isEmpty) return [];

    try {
      Query<Map<String, dynamic>> query = FirebaseFirestore.instance
          .collection('articles')
          .orderBy('publishedAt', descending: true)
          .limit(40);

      if (category != 'ទាំងអស់') {
        query = FirebaseFirestore.instance
            .collection('articles')
            .where('category', isEqualTo: category)
            .orderBy('publishedAt', descending: true)
            .limit(40);
      }

      final snapshot = await query.get().timeout(const Duration(seconds: 6));
      return snapshot.docs
          .map((doc) => Article.fromMap(doc.data()))
          .toList();
    } catch (e) {
      debugPrint('FIRESTORE NEWS FALLBACK: $e');
      return [];
    }
  }

  Future<List<Article>> _fetchSource(RssSource source) async {
    try {
      final response = await _client
          .get(Uri.parse(source.url), headers: _requestHeaders)
          .timeout(const Duration(seconds: 15));

      if (response.statusCode != 200) {
        debugPrint(
          'NEWS HTTP ${response.statusCode} (${source.name}): ${source.url}',
        );
        return [];
      }

      final xmlString = utf8.decode(response.bodyBytes, allowMalformed: true);
      final document = XmlDocument.parse(xmlString);

      final items = document.findAllElements('item');
      if (items.isNotEmpty) {
        return items.map((item) => _parseRssItem(item, source)).toList();
      }

      final entries = document.findAllElements('entry');
      return entries.map((entry) => _parseAtomEntry(entry, source)).toList();
    } catch (e, st) {
      debugPrint('NEWS ERROR (${source.name}): $e');
      debugPrint('$st');
      return [];
    }
  }

  Article _parseRssItem(XmlElement item, RssSource source) {
    final title = _decodeEntities(_textOf(item, 'title'));
    final link = _textOf(item, 'link');
    final rawDesc = _textOf(item, 'description');
    final pubDate = _textOf(item, 'pubDate');
    final imageUrl = _extractImageUrl(item, rawDesc);

    return Article(
      id: _buildId(link, title),
      title: title,
      description: _stripHtml(rawDesc),
      imageUrl: imageUrl,
      link: link,
      publishedAt: DateFormatter.parseRssDate(pubDate),
      source: source.name,
      category: source.category,
    );
  }

  Article _parseAtomEntry(XmlElement entry, RssSource source) {
    final title = _decodeEntities(_textOf(entry, 'title'));
    final linkElement = entry.findElements('link').firstOrNull;
    final link = linkElement?.getAttribute('href') ?? _textOf(entry, 'link');
    final rawDesc = _textOf(entry, 'summary').isNotEmpty
        ? _textOf(entry, 'summary')
        : _textOf(entry, 'content');
    final updated = _textOf(entry, 'updated').isNotEmpty
        ? _textOf(entry, 'updated')
        : _textOf(entry, 'published');

    return Article(
      id: _buildId(link, title),
      title: title,
      description: _stripHtml(rawDesc),
      imageUrl: _extractImageUrl(entry, rawDesc),
      link: link,
      publishedAt: DateFormatter.parseRssDate(updated),
      source: source.name,
      category: source.category,
    );
  }

  String _textOf(XmlElement parent, String tag) {
    return parent.findElements(tag).firstOrNull?.innerText.trim() ?? '';
  }

  String? _extractImageUrl(XmlElement item, String rawHtml) {
    for (final tag in ['media:content', 'media:thumbnail', 'enclosure']) {
      for (final el in item.findElements(tag)) {
        final url = el.getAttribute('url');
        if (url != null && url.startsWith('http')) {
          return url;
        }
      }
    }

    final imgMatch = RegExp(
      r'''<img[^>]+src=["']([^"']+)["']''',
      caseSensitive: false,
    ).firstMatch(rawHtml);
    final src = imgMatch?.group(1);
    if (src != null && src.startsWith('http')) {
      return src;
    }
    return null;
  }

  String _stripHtml(String html) {
    final stripped = html
        .replaceAll(RegExp(r'<[^>]*>'), ' ')
        .replaceAll(RegExp(r'\s+'), ' ')
        .trim();
    return _decodeEntities(stripped);
  }

  String _decodeEntities(String text) {
    return text
        .replaceAll('&amp;', '&')
        .replaceAll('&quot;', '"')
        .replaceAll('&#39;', "'")
        .replaceAll('&apos;', "'")
        .replaceAll('&nbsp;', ' ')
        .replaceAll('&lt;', '<')
        .replaceAll('&gt;', '>');
  }

  String _buildId(String link, String title) {
    final base = link.isNotEmpty ? link : title;
    return base.hashCode.abs().toString();
  }
}
