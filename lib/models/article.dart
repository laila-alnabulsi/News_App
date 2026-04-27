class Article {
  final String title;
  final String description;
  final String? urlToImage;
  final String? publishedAt;
  final String sourceName;
  final String url;

  const Article({
    required this.title,
    required this.description,
    required this.urlToImage,
    required this.publishedAt,
    required this.sourceName,
    required this.url,
  });

  factory Article.fromJson(Map<String, dynamic> json) {
    final source = json['source'] as Map<String, dynamic>?;

    return Article(
      title:
          json['title']?.toString().trim().isNotEmpty == true
              ? json['title'].toString()
              : 'No Title',
      description:
          json['description']?.toString().trim().isNotEmpty == true
              ? json['description'].toString()
              : 'No description available.',
      urlToImage: json['urlToImage']?.toString(),
      publishedAt: json['publishedAt']?.toString(),
      sourceName: source?['name']?.toString() ?? 'Unknown Source',
      url: json['url']?.toString() ?? '',
    );
  }
}
