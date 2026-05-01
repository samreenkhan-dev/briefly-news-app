import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:iconsax/iconsax.dart';
import '../view_model/news_provider.dart';
import 'navigation_provider.dart';
import 'news_detail_screen.dart';
import 'widgets/category_bar.dart';
import 'widgets/news_card_large.dart';
import 'widgets/news_list_item.dart';

class NewsFeedScreen extends ConsumerWidget {
  const NewsFeedScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    const Color primaryColor = Color(0xFF1A237E);
    const Color bgColor = Color(0xFFF8F9FA);

    final newsAsync = ref.watch(newsNotifierProvider);
    // Mazeed data load ho raha hai ya nahi, check karne ke liye
    final isFetchingMore = ref.watch(isFetchingMoreProvider);

    return Scaffold(
      backgroundColor: bgColor,
      body: SafeArea(
        child: RefreshIndicator(
          color: primaryColor,
          strokeWidth: 3,
          onRefresh: () async => ref.read(newsNotifierProvider.notifier).refreshNews(),
          // NotificationListener add kiya hai jo scroll track karega
          child: NotificationListener<ScrollNotification>(
            onNotification: (ScrollNotification scrollInfo) {
              // Agar user 90% scroll kar chuka hai to load more call krain
              if (scrollInfo.metrics.pixels >= scrollInfo.metrics.maxScrollExtent * 0.9) {
                ref.read(newsNotifierProvider.notifier).loadMore();
              }
              return false;
            },
            child: CustomScrollView(
              physics: const BouncingScrollPhysics(),
              slivers: [
                // 1. Header
                _buildHeader(primaryColor, ref),

                // 2. Category Bar
                const SliverToBoxAdapter(child: CategoryBar()),
                const SliverToBoxAdapter(child: SizedBox(height: 15)),

                // 3. Trending Now
                newsAsync.when(
                  data: (articles) => SliverToBoxAdapter(
                    child: articles.isEmpty
                        ? const SizedBox.shrink()
                        : Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Padding(
                          padding: EdgeInsets.symmetric(horizontal: 20, vertical: 10),
                          child: Text(
                            "Trending Now",
                            style: TextStyle(color: primaryColor, fontSize: 22, fontWeight: FontWeight.w900),
                          ),
                        ),
                        SizedBox(
                          height: 330,
                          child: ListView.builder(
                            scrollDirection: Axis.horizontal,
                            physics: const BouncingScrollPhysics(),
                            padding: const EdgeInsets.only(left: 20, right: 10),
                            itemCount: articles.length > 50 ? 50 : articles.length, // Trending sirf top 50 rakhain
                            itemBuilder: (context, index) {
                              final article = articles[index];
                              return GestureDetector(
                                onTap: () => Navigator.push(
                                    context,
                                    MaterialPageRoute(builder: (_) => NewsDetailScreen(article: article))),
                                child: NewsCardLarge(article: article),
                              );
                            },
                          ),
                        ),
                      ],
                    ),
                  ),
                  loading: () => const SliverToBoxAdapter(child: SizedBox.shrink()),
                  error: (e, s) => const SliverToBoxAdapter(child: SizedBox.shrink()),
                ),

                // 4. Latest News Title
                const SliverToBoxAdapter(
                  child: Padding(
                    padding: EdgeInsets.fromLTRB(20, 35, 20, 15),
                    child: Row(
                      children: [
                        Icon(Iconsax.flash_1, color: Colors.orange, size: 24),
                        SizedBox(width: 10),
                        Text(
                          "Latest Intelligence",
                          style: TextStyle(color: primaryColor, fontSize: 22, fontWeight: FontWeight.w900),
                        ),
                      ],
                    ),
                  ),
                ),

                // 5. Main News List (Unlimited)
                newsAsync.when(
                  data: (articles) {
                    if (articles.isEmpty) {
                      return const SliverToBoxAdapter(
                        child: Center(child: Padding(
                          padding: EdgeInsets.only(top: 50),
                          child: Text("No articles found."),
                        )),
                      );
                    }
                    return SliverPadding(
                      padding: const EdgeInsets.symmetric(horizontal: 20),
                      sliver: SliverList(
                        delegate: SliverChildBuilderDelegate(
                              (context, index) {
                            if (index >= articles.length) return null;
                            final article = articles[index];
                            return Padding(
                              padding: const EdgeInsets.only(bottom: 18),
                              child: GestureDetector(
                                onTap: () => Navigator.push(
                                    context,
                                    MaterialPageRoute(builder: (_) => NewsDetailScreen(article: article))),
                                child: NewsListItem(article: article),
                              ),
                            );
                          },
                          childCount: articles.length,
                        ),
                      ),
                    );
                  },
                  loading: () => const SliverToBoxAdapter(
                    child: Center(
                      child: Padding(
                        padding: EdgeInsets.all(80.0),
                        child: CircularProgressIndicator(color: primaryColor, strokeWidth: 2),
                      ),
                    ),
                  ),
                  error: (err, stack) => SliverToBoxAdapter(
                    child: Center(child: Text("Error loading news")),
                  ),
                ),

                // 6. Pagination Loader
                // Jab naya data load ho raha ho to niche chota loader dikhayein
                if (isFetchingMore)
                  const SliverToBoxAdapter(
                    child: Padding(
                      padding: EdgeInsets.symmetric(vertical: 20),
                      child: Center(
                        child: SizedBox(
                          height: 25,
                          width: 25,
                          child: CircularProgressIndicator(strokeWidth: 2, color: primaryColor),
                        ),
                      ),
                    ),
                  ),

                const SliverToBoxAdapter(child: SizedBox(height: 50)),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildHeader(Color primaryColor, WidgetRef ref) {
    return SliverToBoxAdapter(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(20, 25, 20, 15),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  "BRIEFLY",
                  style: TextStyle(
                    color: Color(0xFF1A237E),
                    fontSize: 30,
                    fontWeight: FontWeight.w900,
                    letterSpacing: 6,
                  ),
                ),
                Text(
                  "Curated Editorial Feed",
                  style: TextStyle(
                    color: Colors.blueGrey.shade300,
                    fontSize: 12,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ],
            ),
            GestureDetector(
              onTap: () => ref.read(navIndexProvider.notifier).state = 1,
              child: Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: Colors.white,
                  shape: BoxShape.circle,
                  boxShadow: [
                    BoxShadow(color: primaryColor.withOpacity(0.05), blurRadius: 15, offset: const Offset(0, 5))
                  ],
                ),
                child: const Icon(Iconsax.search_normal, color: Color(0xFF1A237E), size: 22),
              ),
            ),
          ],
        ),
      ),
    );
  }
}