import 'dart:async';
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/legacy.dart';
import '../models/news_article_model.dart';
import '../repository/news_repository_provider.dart';

// 1. Category Provider: Current active category ko track karne ke liye
final newsCategoryProvider = StateProvider<String>((ref) => 'general');

// 2. Pagination Providers: Page number aur fetching state ke liye
final currentPageProvider = StateProvider<int>((ref) => 1);
final isFetchingMoreProvider = StateProvider<bool>((ref) => false);

// 3. Main Notifier Provider
final newsNotifierProvider = AsyncNotifierProvider<NewsNotifier, List<NewsArticleModel>>(() {
  return NewsNotifier();
});

class NewsNotifier extends AsyncNotifier<List<NewsArticleModel>> {

  @override
  FutureOr<List<NewsArticleModel>> build() async {
    // Watch category: Jab bhi category badlegi, ye build method re-run hoga
    final category = ref.watch(newsCategoryProvider);

    // Reset Page: Nayi category ke liye page count hamesha 1 se shuru hoga
    // Future.delayed zero isliye use kiya taake Riverpod ka "updating during build" error na aaye
    Future.delayed(Duration.zero, () {
      ref.read(currentPageProvider.notifier).state = 1;
    });

    return _fetchNews(category: category, page: 1);
  }

  // --- Private Fetch Logic ---
  Future<List<NewsArticleModel>> _fetchNews({required String category, required int page}) async {
    final repository = ref.read(newsRepositoryProvider);

    // PageSize 100 ensures ke aapko pichle 2-3 din ka mukammal data milega
    return await repository.getTopHeadlines(
      category: category,
      page: page,
      max: 100,
    );
  }

  // --- Category Change Logic ---
  Future<void> changeCategory(String category) async {
    if (ref.read(newsCategoryProvider) == category) return;

    // UI ko foran loading state mein bhejne ke liye
    state = const AsyncLoading();
    ref.read(newsCategoryProvider.notifier).state = category;
  }

  // --- Unlimited Scroll (Load More) ---
  Future<void> loadMore() async {
    final isFetchingMore = ref.read(isFetchingMoreProvider);

    // Guard Clauses: Pehle se fetch ho raha ho ya main state loading ho toh mazeed requests block krain
    if (isFetchingMore || state.isLoading || state.isRefreshing) return;

    final category = ref.read(newsCategoryProvider);
    final nextPage = ref.read(currentPageProvider) + 1;

    // Start loading indicator for pagination
    ref.read(isFetchingMoreProvider.notifier).state = true;

    try {
      final moreNews = await _fetchNews(category: category, page: nextPage);

      if (moreNews.isNotEmpty) {
        final previousData = state.value ?? [];
        // Purani news ke aakhir mein nayi news ko joar (append) dena
        state = AsyncValue.data([...previousData, ...moreNews]);

        // Page count ko update krain
        ref.read(currentPageProvider.notifier).state = nextPage;
      }
    } catch (e, stack) {
      debugPrint("Load More Error: $e");
      // Hum state ko error state mein change nahi karte taake purana data screen par rahe
    } finally {
      // Fetching complete: flag ko wapas false krain
      ref.read(isFetchingMoreProvider.notifier).state = false;
    }
  }

  // --- Refresh News (Pull to Refresh) ---
  Future<void> refreshNews() async {
    final category = ref.read(newsCategoryProvider);

    // Reset back to page 1
    ref.read(currentPageProvider.notifier).state = 1;

    // Refresh state manually update krain
    state = await AsyncValue.guard(() => _fetchNews(category: category, page: 1));
  }
}