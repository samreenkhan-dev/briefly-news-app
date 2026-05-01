import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:iconsax/iconsax.dart';
import '../view_model/news_provider.dart'; // General news fetch karne ke liye
import '../view_model/search_provider.dart';
import 'news_detail_screen.dart';
import 'widgets/news_list_item.dart';

class SearchScreen extends ConsumerWidget {
  const SearchScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    const Color primaryColor = Color(0xFF1A237E);
    const Color bgColor = Color(0xFFF8F9FA);

    final searchQuery = ref.watch(searchQueryProvider);
    final searchResults = ref.watch(searchResultsProvider);

    // Jab search empty ho to hum main news provider se recommended data lenge
    final recommendedNews = ref.watch(newsNotifierProvider);

    return Scaffold(
      backgroundColor: bgColor,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        title: const Text(
          "Discover",
          style: TextStyle(color: primaryColor, fontWeight: FontWeight.w900, fontSize: 30),
        ),
      ),
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Premium Search Bar
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 10, 16, 20),
            child: Container(
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(22),
                boxShadow: [
                  BoxShadow(
                    color: primaryColor.withOpacity(0.05),
                    blurRadius: 20,
                    offset: const Offset(0, 10),
                  )
                ],
              ),
              child: TextField(
                onChanged: (value) => ref.read(searchQueryProvider.notifier).state = value,
                style: const TextStyle(color: primaryColor, fontWeight: FontWeight.w600),
                decoration: InputDecoration(
                  hintText: "Search stories, topics...",
                  hintStyle: TextStyle(color: Colors.blueGrey.shade200, fontSize: 15),
                  prefixIcon: const Icon(Iconsax.search_normal, color: primaryColor, size: 20),
                  border: InputBorder.none,
                  contentPadding: const EdgeInsets.symmetric(vertical: 20),
                ),
              ),
            ),
          ),

          // Content Area
          Expanded(
            child: searchQuery.isEmpty
                ? _buildRecommendedSection(recommendedNews, primaryColor)
                : _buildSearchResults(searchResults, primaryColor),
          ),
        ],
      ),
    );
  }

  // --- Section 1: Real Recommended News (Clickable) ---
  Widget _buildRecommendedSection(AsyncValue recommendedNews, Color primaryColor) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Padding(
          padding: EdgeInsets.symmetric(horizontal: 20, vertical: 10),
          child: Row(
            children: [
              Icon(Iconsax.magic_star, color: Colors.orange, size: 20),
              SizedBox(width: 8),
              Text(
                "Recommended for You",
                style: TextStyle(
                  color: Color(0xFF1A237E),
                  fontSize: 18,
                  fontWeight: FontWeight.w900,
                ),
              ),
            ],
          ),
        ),
        Expanded(
          child: recommendedNews.when(
            data: (articles) => ListView.builder(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              physics: const BouncingScrollPhysics(),
              itemCount: articles.length > 10 ? 10 : articles.length,
              itemBuilder: (context, index) {
                final article = articles[index];
                return Padding(
                  padding: const EdgeInsets.only(bottom: 12),
                  child: GestureDetector(
                    onTap: () => Navigator.push(
                      context,
                      MaterialPageRoute(builder: (_) => NewsDetailScreen(article: article)),
                    ),
                    child: NewsListItem(article: article),
                  ),
                );
              },
            ),
            loading: () => const Center(child: CircularProgressIndicator(color: Color(0xFF1A237E))),
            error: (e, s) => const Center(child: Text("Load some news first")),
          ),
        ),
      ],
    );
  }

  // --- Section 2: Search Results ---
  Widget _buildSearchResults(AsyncValue searchResults, Color primaryColor) {
    return searchResults.when(
      data: (articles) {
        if (articles.isEmpty) {
          return Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(Iconsax.search_status, size: 60, color: primaryColor.withOpacity(0.2)),
                const SizedBox(height: 15),
                const Text("No matches found.", style: TextStyle(color: Colors.grey)),
              ],
            ),
          );
        }
        return ListView.builder(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          itemCount: articles.length,
          itemBuilder: (context, index) {
            final article = articles[index];
            return Padding(
              padding: const EdgeInsets.only(bottom: 12),
              child: GestureDetector(
                onTap: () => Navigator.push(
                    context,
                    MaterialPageRoute(builder: (_) => NewsDetailScreen(article: article))
                ),
                child: NewsListItem(article: article),
              ),
            );
          },
        );
      },
      loading: () => Center(child: CircularProgressIndicator(color: primaryColor)),
      error: (err, stack) => Center(child: Text("Error: $err")),
    );
  }
}