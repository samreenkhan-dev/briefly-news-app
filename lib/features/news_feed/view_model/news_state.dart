import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../models/news_article_model.dart';

class NewsState {
  final List<NewsArticleModel> articles;
  final String selectedCategory;
  final bool isLoading;
  final String? errorMessage;

  NewsState({
    this.articles = const [],
    this.selectedCategory = 'general',
    this.isLoading = false,
    this.errorMessage,
  });

  // State update karne ke liye copyWith method
  NewsState copyWith({
    List<NewsArticleModel>? articles,
    String? selectedCategory,
    bool? isLoading,
    String? errorMessage,
  }) {
    return NewsState(
      articles: articles ?? this.articles,
      selectedCategory: selectedCategory ?? this.selectedCategory,
      isLoading: isLoading ?? this.isLoading,
      errorMessage: errorMessage, // Clear error if not provided
    );
  }
}