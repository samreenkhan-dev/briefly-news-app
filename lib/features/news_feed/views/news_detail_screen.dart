import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:share_plus/share_plus.dart';
import 'package:iconsax/iconsax.dart';
import 'package:url_launcher/url_launcher.dart';
import '../models/news_article_model.dart';
import '../view_model/bookmark_provider.dart';

class NewsDetailScreen extends ConsumerWidget {
  final NewsArticleModel article;

  const NewsDetailScreen({super.key, required this.article});

  // In-App Browser ya External Browser launch karne ke liye logic
  Future<void> _launchUrl() async {
    final Uri url = Uri.parse(article.url);
    if (!await launchUrl(url, mode: LaunchMode.inAppWebView)) {
      throw Exception('Could not launch ${article.url}');
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    const Color primaryColor = Color(0xFF1A237E);

    // Bookmark status check karne ke liye logic (As per new AsyncNotifier)
    final bookmarkState = ref.watch(bookmarkProvider);
    final isBookmarked = bookmarkState.value?.any((item) => item.url == article.url) ?? false;

    // API ke truncated text ([+xxxx chars]) ko remove karne ke liye logic
    String displayContent = article.content != null
        ? article.content!.replaceAll(RegExp(r'\[\+\d+ chars\]'), '')
        : (article.description ?? "");

    return Scaffold(
      backgroundColor: Colors.white,
      body: CustomScrollView(
        physics: const BouncingScrollPhysics(),
        slivers: [
          // 1. Interactive Image Header
          SliverAppBar(
            expandedHeight: 400,
            pinned: true,
            backgroundColor: primaryColor,
            leading: _buildCircleButton(
              icon: Icons.arrow_back_ios_new,
              onTap: () => Navigator.pop(context),
            ),
            actions: [
              // Bookmark Toggle Button
              _buildCircleButton(
                icon: isBookmarked ? Iconsax.archive_tick5 : Iconsax.archive_add,
                color: isBookmarked ? Colors.amber : Colors.white,
                onTap: () {
                  ref.read(bookmarkProvider.notifier).toggleBookmark(article);
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text(isBookmarked ? "Removed from Saved" : "Article Saved!"),
                      duration: const Duration(seconds: 1),
                      behavior: SnackBarBehavior.floating,
                    ),
                  );
                },
              ),
              // Share Button
              _buildCircleButton(
                icon: Iconsax.export,
                onTap: () => Share.share("Briefly News: ${article.title}\n\nRead more at: ${article.url}"),
              ),
              const SizedBox(width: 10),
            ],
            flexibleSpace: FlexibleSpaceBar(
              background: Hero(
                tag: article.url,
                child: CachedNetworkImage(
                  imageUrl: article.urlToImage ?? '',
                  fit: BoxFit.cover,
                  errorWidget: (context, url, error) => Container(
                    color: Colors.grey.shade100,
                    child: const Icon(Iconsax.image, size: 50, color: Colors.grey),
                  ),
                ),
              ),
            ),
          ),

          // 2. Editorial Content Section
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.all(24.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Source Chip
                  _buildChip(article.sourceName.toUpperCase(), primaryColor),
                  const SizedBox(height: 20),

                  // Headline
                  Text(
                    article.title,
                    style: const TextStyle(
                      fontSize: 26,
                      fontWeight: FontWeight.w900,
                      color: Color(0xFF101828),
                      height: 1.3,
                      letterSpacing: -0.5,
                    ),
                  ),
                  const SizedBox(height: 15),

                  // Date & Time
                  Row(
                    children: [
                      const Icon(Iconsax.calendar, size: 16, color: Colors.grey),
                      const SizedBox(width: 5),
                      Text(
                        "${article.publishedAt?.day}/${article.publishedAt?.month}/${article.publishedAt?.year}",
                        style: const TextStyle(color: Colors.grey, fontWeight: FontWeight.w600),
                      ),
                    ],
                  ),
                  const Padding(
                    padding: EdgeInsets.symmetric(vertical: 25),
                    child: Divider(thickness: 1),
                  ),

                  // Bold Summary/Description
                  if (article.description != null)
                    Text(
                      article.description!,
                      style: const TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.w700,
                        color: Colors.black87,
                        height: 1.5,
                      ),
                    ),

                  const SizedBox(height: 15),

                  // Main Article Body (Cleaned Content)
                  Text(
                    displayContent,
                    style: TextStyle(
                      fontSize: 17,
                      color: Colors.blueGrey.shade700,
                      height: 1.8,
                      fontWeight: FontWeight.w400,
                    ),
                  ),

                  // Read More UX: Agar content truncated (adhoora) hai
                  if (article.content != null && article.content!.contains('[+'))
                    Container(
                      margin: const EdgeInsets.only(top: 30),
                      padding: const EdgeInsets.all(20),
                      decoration: BoxDecoration(
                        color: primaryColor.withOpacity(0.03),
                        borderRadius: BorderRadius.circular(20),
                        border: Border.all(color: primaryColor.withOpacity(0.1)),
                      ),
                      child: Column(
                        children: [
                          const Text(
                            "The complete editorial report is available at the original source.",
                            textAlign: TextAlign.center,
                            style: TextStyle(
                                fontSize: 14,
                                color: primaryColor,
                                fontWeight: FontWeight.w600
                            ),
                          ),
                          const SizedBox(height: 20),
                          ElevatedButton.icon(
                            onPressed: _launchUrl,
                            icon: const Icon(Iconsax.document_text),
                            label: const Text("Continue Reading Full Story"),
                            style: ElevatedButton.styleFrom(
                                backgroundColor: primaryColor,
                                foregroundColor: Colors.white,
                                minimumSize: const Size(double.infinity, 55),
                                elevation: 0,
                                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15))
                            ),
                          ),
                        ],
                      ),
                    ),
                  const SizedBox(height: 100),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  // --- UI Helpers ---

  Widget _buildChip(String label, Color color) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
      decoration: BoxDecoration(
          color: color.withOpacity(0.08),
          borderRadius: BorderRadius.circular(12)
      ),
      child: Text(
          label,
          style: TextStyle(color: color, fontWeight: FontWeight.w900, fontSize: 11, letterSpacing: 1)
      ),
    );
  }

  Widget _buildCircleButton({required IconData icon, required VoidCallback onTap, Color color = Colors.white}) {
    return Padding(
      padding: const EdgeInsets.all(8.0),
      child: CircleAvatar(
        backgroundColor: Colors.black45, // Glassmorphism feel
        child: IconButton(
            icon: Icon(icon, size: 20, color: color),
            onPressed: onTap
        ),
      ),
    );
  }
}