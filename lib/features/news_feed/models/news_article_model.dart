class NewsArticleModel {
  final String title;
  final String? description;
  final String url;
  final String? urlToImage; // GNews mein ye 'image' key se aata hai
  final DateTime? publishedAt;
  final String? content;
  final String sourceName;

  NewsArticleModel({
    required this.title,
    this.description,
    required this.url,
    this.urlToImage,
    this.publishedAt,
    this.content,
    required this.sourceName,
  });

  factory NewsArticleModel.fromJson(Map<String, dynamic> json) {
    return NewsArticleModel(
      title: json['title'] ?? 'No Title Available',
      description: json['description'],
      url: json['url'] ?? '',

      // CHANGE 1: GNews mein 'urlToImage' nahi balki 'image' key hoti hai
      urlToImage: json['image'],

      publishedAt: json['publishedAt'] != null
          ? DateTime.tryParse(json['publishedAt'])
          : null,
      content: json['content'],

      // CHANGE 2: GNews source object ke andar 'name' bhejta hai
      sourceName: json['source'] != null
          ? (json['source']['name'] ?? 'Unknown Source')
          : 'Unknown Source',
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'title': title,
      'description': description,
      'url': url,
      // Database mein bhi 'image' key use krain taake structure consistent rahe
      'image': urlToImage,
      'publishedAt': publishedAt?.toIso8601String(),
      'content': content,
      'source': {'name': sourceName},
    };
  }
}