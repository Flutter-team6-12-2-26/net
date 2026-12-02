class RssSource {
  final String id;
  final String name;
  final String category;
  final String url;

  const RssSource({
    required this.id,
    required this.name,
    required this.category,
    required this.url,
  });
}

class RssSources {
  RssSources._();

  static const List<String> categories = [
    'ទាំងអស់',
    'វីដេអូ',
    'ជាតិ',
    'សេដ្ឋកិច្ច',
    'ទីផ្សារ',
    'បច្ចេកវិទ្យា',
    'កីឡា',
    'អន្តរជាតិ',
  ];

  static const List<RssSource> sources = [
    RssSource(
      id: 'kampuchea_thmey',
      name: 'កម្ពុជាថ្មី',
      category: 'ជាតិ',
      url: 'https://kampucheathmey.com/feed',
    ),
    RssSource(
      id: 'dap_news',
      name: 'ដើមអម្ពិល',
      category: 'ជាតិ',
      url: 'https://dap-news.com/feed/',
    ),
    RssSource(
      id: 'camboja_news',
      name: 'ខេមបូចា',
      category: 'ជាតិ',
      url: 'https://cambojanews.com/feed/',
    ),
    RssSource(
      id: 'google_news_kh',
      name: 'ព័ត៌មាន Google ខ្មែរ',
      category: 'ជាតិ',
      url: 'https://news.google.com/rss?hl=km&gl=KH&ceid=KH:km',
    ),
    RssSource(
      id: 'google_economy_kh',
      name: 'សេដ្ឋកិច្ចខ្មែរ',
      category: 'សេដ្ឋកិច្ច',
      url:
          'https://news.google.com/rss/search?q=សេដ្ឋកិច្ច+កម្ពុជា&hl=km&gl=KH&ceid=KH:km',
    ),
    RssSource(
      id: 'bbc_business',
      name: 'BBC សេដ្ឋកិច្ច',
      category: 'សេដ្ឋកិច្ច',
      url: 'https://feeds.bbci.co.uk/news/business/rss.xml',
    ),
    RssSource(
      id: 'coindesk_market',
      name: 'CoinDesk ទីផ្សារ',
      category: 'ទីផ្សារ',
      url: 'https://www.coindesk.com/arc/outboundfeeds/rss/',
    ),
    RssSource(
      id: 'yahoo_finance',
      name: 'Yahoo ហិរញ្ញវត្ថុ',
      category: 'ទីផ្សារ',
      url: 'https://finance.yahoo.com/news/rssindex',
    ),
    RssSource(
      id: 'google_tech_kh',
      name: 'បច្ចេកវិទ្យាខ្មែរ',
      category: 'បច្ចេកវិទ្យា',
      url:
          'https://news.google.com/rss/search?q=បច្ចេកវិទ្យា&hl=km&gl=KH&ceid=KH:km',
    ),
    RssSource(
      id: 'bbc_tech',
      name: 'BBC បច្ចេកវិទ្យា',
      category: 'បច្ចេកវិទ្យា',
      url: 'https://feeds.bbci.co.uk/news/technology/rss.xml',
    ),
    RssSource(
      id: 'google_sport_kh',
      name: 'កីឡាខ្មែរ',
      category: 'កីឡា',
      url:
          'https://news.google.com/rss/search?q=កីឡា+កម្ពុជា&hl=km&gl=KH&ceid=KH:km',
    ),
    RssSource(
      id: 'bbc_sport',
      name: 'BBC កីឡា',
      category: 'កីឡា',
      url: 'https://feeds.bbci.co.uk/sport/rss.xml',
    ),
    RssSource(
      id: 'bbc_world',
      name: 'BBC អន្តរជាតិ',
      category: 'អន្តរជាតិ',
      url: 'https://feeds.bbci.co.uk/news/world/rss.xml',
    ),
  ];

  static List<RssSource> byCategory(String category) {
    if (category == 'ទាំងអស់') return sources;
    final filtered = sources.where((s) => s.category == category).toList();
    return filtered.isEmpty ? sources : filtered;
  }
}
