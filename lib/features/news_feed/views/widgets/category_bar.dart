import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../view_model/news_provider.dart';
// Ensure krain path sahi ho

class CategoryBar extends ConsumerWidget {
  const CategoryBar({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    // 1. Theme Colors (Matching with Splash/Login)
    const Color primaryColor = Color(0xFF1A237E);

    // 2. Selected category ko watch krain taake UI update ho
    final selectedCategory = ref.watch(newsCategoryProvider);

    final List<String> categories = [
      "General",
      "Business",
      "Technology",
      "Entertainment",
      "Health",
      "Science",
      "Sports"
    ];

    return SizedBox(
      height: 48, // Thori extra height padding ke liye
      child: ListView.builder(
        scrollDirection: Axis.horizontal,
        physics: const BouncingScrollPhysics(),
        padding: const EdgeInsets.symmetric(horizontal: 16),
        itemCount: categories.length,
        itemBuilder: (context, index) {
          final category = categories[index];
          // Check krain ke ye item select hai ya nahi
          final isSelected = selectedCategory == category.toLowerCase();

          return GestureDetector(
            onTap: () {
              // A: UI State update krain (Indigo color show hoga)
              ref.read(newsCategoryProvider.notifier).state = category.toLowerCase();

              // B: Backend se data fetch krain (changeCategory method use krain)
              ref.read(newsNotifierProvider.notifier).changeCategory(category.toLowerCase());
            },
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 300),
              margin: const EdgeInsets.only(right: 12),
              padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 10),
              decoration: BoxDecoration(
                // Selected hai to Indigo, warna White
                color: isSelected ? primaryColor : Colors.white,
                borderRadius: BorderRadius.circular(22),
                boxShadow: [
                  if (isSelected)
                    BoxShadow(
                      color: primaryColor.withOpacity(0.3),
                      blurRadius: 12,
                      offset: const Offset(0, 5),
                    )
                  else
                    BoxShadow(
                      color: Colors.black.withOpacity(0.02),
                      blurRadius: 5,
                      offset: const Offset(0, 2),
                    ),
                ],
                border: Border.all(
                  color: isSelected ? Colors.transparent : Colors.grey.shade200,
                  width: 1,
                ),
              ),
              child: Center(
                child: Text(
                  category,
                  style: TextStyle(
                    color: isSelected ? Colors.white : Colors.blueGrey.shade600,
                    fontWeight: isSelected ? FontWeight.w800 : FontWeight.w600,
                    fontSize: 14,
                  ),
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}