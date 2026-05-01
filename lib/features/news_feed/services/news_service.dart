import 'package:dio/dio.dart';
import '../models/news_article_model.dart';

class NewsService {
  final Dio _dio = Dio();

  // API Key: Yahan apni NewsAPI.org ki key lagayein
  final String _apiKey = "YOUR_NEWS_API_KEY_HERE";
  final String _baseUrl = "https://newsapi.org/v2/top-headlines";

  Future<List<NewsArticleModel>> getTopHeadlines({String category = "general"}) async {
    try {
      final response = await _dio.get(
        _baseUrl,
        queryParameters: {
          'country': 'us',          // Ya 'in' / 'pk'
          'category': category,     // Dynamic category
          'pageSize': 100,          // UNLIMITED SCROLL KE LIYE: Isay 100 krain
          'apiKey': _apiKey,
        },
      );

      if (response.statusCode == 200) {
        List articles = response.data['articles'];
        // Sirf wo news rakhen jin mein image aur title ho
        return articles
            .map((json) => NewsArticleModel.fromJson(json))
            .where((article) => article.title != null && article.urlToImage != null)
            .toList();
      } else {
        throw Exception("Failed to load news");
      }
    } catch (e) {
      throw Exception("Error fetching news: $e");
    }
  }
}