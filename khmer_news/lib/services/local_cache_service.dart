import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/article.dart';

class LocalCacheService {
  static const String _articlesPrefix = 'cached_articles_';
  static const String _bookmarksKey = 'local_bookmarks';
  static const String _darkModeKey = 'is_dark_mode';

  Future<void> saveArticles(String category, List<Article> articles) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final encoded = jsonEncode(articles.map((a) => a.toMap()).toList());
      await prefs.setString('$_articlesPrefix$category', encoded);
    } catch (_) {}
  }

  Future<List<Article>> loadArticles(String category) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final raw = prefs.getString('$_articlesPrefix$category');
      if (raw != null && raw.isNotEmpty) {
        final list = jsonDecode(raw) as List<dynamic>;
        return list
            .map((item) => Article.fromMap(item as Map<String, dynamic>))
            .toList();
      }

      // Fall back to filtering the cached "ទាំងអស់" feed so every tab works offline
      if (category != 'ទាំងអស់') {
        final allRaw = prefs.getString('${_articlesPrefix}ទាំងអស់');
        if (allRaw != null && allRaw.isNotEmpty) {
          final allList = (jsonDecode(allRaw) as List<dynamic>)
              .map((item) => Article.fromMap(item as Map<String, dynamic>))
              .toList();
          if (category == 'វីដេអូ') {
            return allList.where((a) {
              final link = a.link.toLowerCase();
              return link.contains('youtube.com') ||
                  link.contains('youtu.be') ||
                  a.source.toLowerCase().contains('youtube');
            }).toList();
          }
          final filtered =
              allList.where((a) => a.category == category).toList();
          if (filtered.isNotEmpty) return filtered;
        }
      }
      return [];
    } catch (_) {
      return [];
    }
  }

  Future<void> saveBookmarks(List<Article> articles) async {
    final prefs = await SharedPreferences.getInstance();
    final encoded = jsonEncode(articles.map((a) => a.toMap()).toList());
    await prefs.setString(_bookmarksKey, encoded);
  }

  Future<List<Article>> loadBookmarks() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(_bookmarksKey);
    if (raw == null || raw.isEmpty) return [];

    try {
      final list = jsonDecode(raw) as List<dynamic>;
      return list
          .map((item) => Article.fromMap(item as Map<String, dynamic>))
          .toList();
    } catch (_) {
      return [];
    }
  }

  Future<void> saveDarkMode(bool isDark) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_darkModeKey, isDark);
  }

  Future<bool?> loadDarkMode() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getBool(_darkModeKey);
  }

  /// Bundled offline sample articles used only on first launch with no internet
  /// and no cached data yet.
  List<Article> offlineFallbackArticles(String category) {
    final now = DateTime.now();
    final allSamples = [
      Article(
        id: 'offline_1',
        title: 'សេដ្ឋកិច្ចឌីជីថលនៅកម្ពុជាបន្តរីកចម្រើនយ៉ាងឆាប់រហ័ស',
        description:
            'ការប្រើប្រាស់សេវាកម្មឌីជីថល និងការទូទាត់តាមប្រព័ន្ធអេឡិចត្រូនិកនៅកម្ពុជាបានកើនឡើងគួរឱ្យកត់សម្គាល់ ដែលជួយជំរុញកំណើនសេដ្ឋកិច្ចជាតិ។',
        link: 'https://kampucheathmey.com',
        publishedAt: now.subtract(const Duration(hours: 1)),
        source: 'ព័ត៌មានក្រៅបណ្តាញ',
        category: 'សេដ្ឋកិច្ច',
      ),
      Article(
        id: 'offline_2',
        title: 'បច្ចេកវិទ្យា AI កំពុងផ្លាស់ប្តូររបៀបធ្វើការងារ និងការសិក្សា',
        description:
            'អ្នកជំនាញបច្ចេកវិទ្យាលើកទឹកចិត្តឱ្យយុវជនសិក្សាជំនាញឌីជីថល និងបច្ចេកវិទ្យាថ្មីៗ ដើម្បីត្រៀមខ្លួនសម្រាប់ទីផ្សារការងារនាពេលអនាគត។',
        link: 'https://dap-news.com',
        publishedAt: now.subtract(const Duration(hours: 3)),
        source: 'ព័ត៌មានក្រៅបណ្តាញ',
        category: 'បច្ចេកវិទ្យា',
      ),
      Article(
        id: 'offline_3',
        title: 'ព័ត៌មានជាតិ៖ ការអភិវឌ្ឍហេដ្ឋារចនាសម្ព័ន្ធ និងទេសចរណ៍',
        description:
            'គម្រោងអភិវឌ្ឍន៍ហេដ្ឋារចនាសម្ព័ន្ធផ្លូវថ្នល់ និងតំបន់ទេសចរណ៍សំខាន់ៗកំពុងត្រូវបានពន្លឿន ដើម្បីទាក់ទាញភ្ញៀវទេសចរជាតិ និងអន្តរជាតិ។',
        link: 'https://cambojanews.com',
        publishedAt: now.subtract(const Duration(hours: 5)),
        source: 'ព័ត៌មានក្រៅបណ្តាញ',
        category: 'ជាតិ',
      ),
      Article(
        id: 'offline_4',
        title: 'កីឡាជាតិ៖ ការត្រៀមខ្លួនរបស់អត្តពលិកសម្រាប់ព្រឹត្តិការណ៍អន្តរជាតិ',
        description:
            'ក្រុមអត្តពលិកជម្រើសជាតិកំពុងហ្វឹកហាត់យ៉ាងសកម្ម ដើម្បីដណ្តើមមេដាយជូនជាតិក្នុងការប្រកួតនាពេលខាងមុខ។',
        link: 'https://kampucheathmey.com',
        publishedAt: now.subtract(const Duration(hours: 7)),
        source: 'ព័ត៌មានក្រៅបណ្តាញ',
        category: 'កីឡា',
      ),
      Article(
        id: 'offline_5',
        title: 'អន្តរជាតិ៖ កិច្ចសហប្រតិបត្តិការតំបន់លើវិស័យថាមពលបៃតង',
        description:
            'បណ្តាប្រទេសក្នុងតំបន់បានពិភាក្សាអំពីការវិនិយោគលើថាមពលកកើតឡើងវិញ និងការកាត់បន្ថយការបំភាយឧស្ម័នផ្ទះកញ្ចក់។',
        link: 'https://www.bbc.com/news/world',
        publishedAt: now.subtract(const Duration(hours: 9)),
        source: 'ព័ត៌មានក្រៅបណ្តាញ',
        category: 'អន្តរជាតិ',
      ),
      Article(
        id: 'offline_6',
        title: 'ទីផ្សារ៖ តម្លៃមាស និង Bitcoin មានការប្រែប្រួលខ្លាំងក្នុងសប្តាហ៍នេះ',
        description:
            'អ្នកវិនិយោគ និង Trader កំពុងតាមដានយ៉ាងដិតដល់លើការឡើងចុះនៃតម្លៃមាសពិភពលោក និងទីផ្សារគ្រីបតូ។',
        link: 'https://www.coindesk.com',
        publishedAt: now.subtract(const Duration(hours: 2)),
        source: 'ព័ត៌មានក្រៅបណ្តាញ',
        category: 'ទីផ្សារ',
      ),
    ];

    if (category == 'ទាំងអស់') return allSamples;
    final filtered = allSamples.where((a) => a.category == category).toList();
    return filtered.isEmpty ? allSamples : filtered;
  }
}
