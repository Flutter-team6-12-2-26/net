class Article {
  final String id;
  final String title;
  final String description;
  final String? imageUrl;
  final String link;
  final DateTime publishedAt;
  final String source;
  final String category;

  const Article({
    required this.id,
    required this.title,
    required this.description,
    this.imageUrl,
    required this.link,
    required this.publishedAt,
    required this.source,
    required this.category,
  });

  factory Article.fromMap(Map<String, dynamic> map) {
    return Article(
      id: map['id'] as String? ?? '',
      title: map['title'] as String? ?? '',
      description: map['description'] as String? ?? '',
      imageUrl: map['imageUrl'] as String?,
      link: map['link'] as String? ?? '',
      publishedAt: map['publishedAt'] != null
          ? DateTime.tryParse(map['publishedAt'].toString()) ?? DateTime.now()
          : DateTime.now(),
      source: map['source'] as String? ?? '',
      category: map['category'] as String? ?? 'ទាំងអស់',
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'title': title,
      'description': description,
      'imageUrl': imageUrl,
      'link': link,
      'publishedAt': publishedAt.toIso8601String(),
      'source': source,
      'category': category,
    };
  }
}
