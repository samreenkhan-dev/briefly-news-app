import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/legacy.dart';
import '../models/news_article_model.dart';
import '../repository/news_repository_provider.dart';

// 1. Search query save karne ke liye
final searchQueryProvider = StateProvider<String>((ref) => "");

// 2. Search results fetch karne wala provider (AutoDispose use krain)
final searchResultsProvider = FutureProvider.autoDispose<List<NewsArticleModel>>((ref) async {
  final query = ref.watch(searchQueryProvider);
  final repository = ref.read(newsRepositoryProvider);

  // Khali ya choti query par API call na krain taake limit waste na ho
  if (query.trim().isEmpty || query.length < 3) {
    return [];
  }

  // 3. Debouncing: User ke har ek character type karne par call na jaye
  // Thora wait krain jab user likhna band kar de tab call ho
  await Future.delayed(const Duration(milliseconds: 500));
  if (ref.container.exists(searchQueryProvider) && ref.read(searchQueryProvider) != query) {
    return []; // Agar query change ho gayi hai to purani request cancel
  }

  // GNews API call (Upgraded plan ke mutabiq max results barha sakte hain)
  return await repository.searchNews(query, max: 20);
});