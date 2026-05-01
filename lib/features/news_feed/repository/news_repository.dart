import '../models/news_article_model.dart';

abstract class NewsRepository {
  // CHANGE: pageSize ko 'max' ke mutabiq 10 kar diya hai (Free plan limit)
  Future<List<NewsArticleModel>> getTopHeadlines({
    String category = 'general',
    int page = 1,
    int max = 300,  // GNews 'max' parameter use karta hai
  });

  // CHANGE: searchNews mein bhi max articles 10 kar diye hain
  Future<List<NewsArticleModel>> searchNews(
      String query, {
        int page = 1,
        int max = 300,
      });
}