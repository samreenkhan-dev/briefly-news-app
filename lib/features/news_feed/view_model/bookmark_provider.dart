import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../models/news_article_model.dart';

final bookmarkProvider = AsyncNotifierProvider<BookmarkNotifier, List<NewsArticleModel>>(() {
  return BookmarkNotifier();
});

class BookmarkNotifier extends AsyncNotifier<List<NewsArticleModel>> {
  final _supabase = Supabase.instance.client;

  @override
  Future<List<NewsArticleModel>> build() async {
    // Jab user logout ho kar naya user aaye, to ye provider reset hona chahiye
    return _fetchUserBookmarks();
  }

  // --- Login user ke bookmarks lana ---
  Future<List<NewsArticleModel>> _fetchUserBookmarks() async {
    try {
      final user = _supabase.auth.currentUser;
      if (user == null) return [];

      // Supabase se data fetch krain
      final List<dynamic> response = await _supabase
          .from('bookmarks')
          .select('article_data') // Sirf article_data column mangwayein
          .eq('user_id', user.id)
          .order('created_at', ascending: false); // Latest pehle aayein

      return response.map((item) {
        return NewsArticleModel.fromJson(item['article_data']);
      }).toList();
    } catch (e) {
      debugPrint("Fetch Bookmarks Error: $e");
      return [];
    }
  }

  // --- Bookmark Toggle Logic (Fast & Smooth) ---
  Future<void> toggleBookmark(NewsArticleModel article) async {
    final user = _supabase.auth.currentUser;
    if (user == null) return;

    // Pehle se mojood data ko check krain
    final previousState = state.value ?? [];
    final isAlreadyBookmarked = previousState.any((item) => item.url == article.url);

    // --- OPTIMISTIC UI UPDATE ---
    // Database call se pehle hi UI update krain taake app fast lage
    if (isAlreadyBookmarked) {
      state = AsyncValue.data(previousState.where((item) => item.url != article.url).toList());
    } else {
      state = AsyncValue.data([article, ...previousState]);
    }

    try {
      if (isAlreadyBookmarked) {
        // Database se delete krain
        await _supabase
            .from('bookmarks')
            .delete()
            .eq('user_id', user.id)
            .eq('article_data->>url', article.url);
      } else {
        // Database mein add krain
        await _supabase.from('bookmarks').insert({
          'user_id': user.id,
          'article_data': article.toJson(),
        });
      }
    } catch (e) {
      // Agar database fail ho jaye, to UI wapas purani state par le aayein
      debugPrint("Toggle Bookmark Error: $e");
      state = AsyncValue.data(previousState);

      // User ko error dikhayein (Optional)
    }
  }

  // Helper method: Check karne ke liye ke article saved hai ya nahi
  bool isBookmarked(NewsArticleModel article) {
    return state.value?.any((item) => item.url == article.url) ?? false;
  }
}