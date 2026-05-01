import 'package:dio/dio.dart';
import '../../../core/constants/api_constants.dart';
import '../models/news_article_model.dart';
import 'news_repository.dart';
// Apne constants ka path dein

class NewsRepositoryImpl implements NewsRepository {
  final Dio _dio;

  NewsRepositoryImpl(this._dio);

  @override
  Future<List<NewsArticleModel>> getTopHeadlines({
    String category = 'general',
    int page = 1,
    int max = 300,
  }) async {
    try {
      final response = await _dio.get(
        "${ApiConstants.baseUrl}${ApiConstants.topHeadlines}",
        queryParameters: {
          'category': category,
          'lang': 'en',
          'country': 'us',
          'max': max, // 'pageSize' ki jagah 'max'
          'apikey': ApiConstants.apiKey, // 'apiKey' ki jagah 'apikey' (all lowercase)
        },
      );

      if (response.statusCode == 200) {
        final List articles = response.data['articles'];
        return articles.map((json) => NewsArticleModel.fromJson(json)).toList();
      }
      return [];
    } on DioException catch (e) {
      // Error logging taake aapko pata chale error kyun aa raha hai
      final errorMsg = e.response?.data['errors']?[0] ?? e.message;
      throw Exception("GNews Error: $errorMsg");
    }
  }

  @override
  Future<List<NewsArticleModel>> searchNews(
      String query, {
        int page = 1,
        int max = 300,
      }) async {
    try {
      final response = await _dio.get(
        "${ApiConstants.baseUrl}${ApiConstants.everything}", // GNews mein ye '/search' endpoint hai
        queryParameters: {
          'q': query,
          'lang': 'en',
          'max': max,
          'apikey': ApiConstants.apiKey,
        },
      );

      if (response.statusCode == 200) {
        final List articles = response.data['articles'];
        return articles.map((json) => NewsArticleModel.fromJson(json)).toList();
      }
      return [];
    } on DioException catch (e) {
      throw Exception("Search Error: ${e.message}");
    }
  }
}