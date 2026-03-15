class Article {
  final String title;
  final String? urlToImage;
  final String source;
  final String publishedAt;
  final String? description;

  Article({
    required this.title,
    this.urlToImage,
    required this.source,
    required this.publishedAt,
    this.description,
  });

  factory Article.fromJson(Map<String, dynamic> json) {
    return Article(
      title: json['title'] ?? 'No Title',
      urlToImage: json['urlToImage'],
      source: (json['source'] != null)
          ? json['source']['name'] ?? 'Unknown'
          : 'Unknown',
      publishedAt: json['publishedAt'] ?? '',
      description: json['description'] ?? 'No description available.',
    );
  }
}
