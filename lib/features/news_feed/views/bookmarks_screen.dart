import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:iconsax/iconsax.dart';
import '../view_model/bookmark_provider.dart';
import '../../news_feed/views/widgets/news_list_item.dart';
import '../../news_feed/views/news_detail_screen.dart';

class BookmarksScreen extends ConsumerWidget {
  const BookmarksScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    const Color primaryColor = Color(0xFF1A237E);
    const Color bgColor = Color(0xFFF8F9FA);

    // Ab hum bookmarkAsync watch kar rahe hain kyunki ye Supabase se data lata hai
    final bookmarkAsync = ref.watch(bookmarkProvider);

    return Scaffold(
      backgroundColor: bgColor,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        title: const Text(
          "Saved Stories",
          style: TextStyle(
            color: primaryColor,
            fontWeight: FontWeight.w900,
            fontSize: 26,
            letterSpacing: 1,
          ),
        ),
        centerTitle: false,
      ),
      // AsyncValue.when use karke hum loading aur data states handle kar rahe hain
      body: bookmarkAsync.when(
        data: (savedArticles) => savedArticles.isEmpty
            ? _buildEmptyState(primaryColor)
            : ListView.builder(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
          physics: const BouncingScrollPhysics(),
          itemCount: savedArticles.length,
          itemBuilder: (context, index) {
            final article = savedArticles[index];
            return Padding(
              padding: const EdgeInsets.only(bottom: 12),
              child: GestureDetector(
                onTap: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (context) => NewsDetailScreen(article: article),
                    ),
                  );
                },
                child: NewsListItem(article: article),
              ),
            );
          },
        ),
        // Jab data fetch ho raha ho
        loading: () => const Center(
          child: CircularProgressIndicator(color: primaryColor),
        ),
        // Agar fetch karne mein koi error aaye
        error: (error, stack) => Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Icon(Iconsax.danger, color: Colors.red, size: 50),
              const SizedBox(height: 16),
              Text("Error loading your library",
                  style: TextStyle(color: Colors.blueGrey.shade700, fontWeight: FontWeight.bold)),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildEmptyState(Color primaryColor) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(40.0),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              padding: const EdgeInsets.all(30),
              decoration: BoxDecoration(
                color: primaryColor.withOpacity(0.05),
                shape: BoxShape.circle,
              ),
              child: Icon(
                Iconsax.archive_add,
                size: 70,
                color: primaryColor.withOpacity(0.2),
              ),
            ),
            const SizedBox(height: 32),
            Text(
              "Library is Empty",
              style: TextStyle(
                fontSize: 22,
                fontWeight: FontWeight.w800,
                color: primaryColor.withOpacity(0.8),
              ),
            ),
            const SizedBox(height: 12),
            Text(
              "Save your favorite editorial pieces here to read them later. Your personal library is synced to your account.",
              textAlign: TextAlign.center,
              style: TextStyle(
                color: Colors.blueGrey.shade400,
                fontSize: 15,
                height: 1.5,
              ),
            ),
          ],
        ),
      ),
    );
  }
}