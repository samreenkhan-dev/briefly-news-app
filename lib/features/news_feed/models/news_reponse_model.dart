import 'news_article_model.dart';

class NewsResponseModel {
  final String status;
  final int totalResults;
  final List<NewsArticleModel> articles;

  NewsResponseModel({
    required this.status,
    required this.totalResults,
    required this.articles,
  });

  factory NewsResponseModel.fromJson(Map<String, dynamic> json) {
    return NewsResponseModel(
      status: json['status'] ?? 'error',
      totalResults: json['totalResults'] ?? 0,
      articles: json['articles'] != null
          ? (json['articles'] as List)
          .map((article) => NewsArticleModel.fromJson(article))
          .where((article) => article.title != "[Removed]") // Filter junk news
          .toList()
          : [],
    );
  }
}