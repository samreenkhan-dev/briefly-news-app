import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:iconsax/iconsax.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import 'features/news_feed/views/bookmarks_screen.dart';
import 'features/news_feed/views/navigation_provider.dart';
import 'features/news_feed/views/news_feed_screen.dart';
import 'features/news_feed/views/profile_screen.dart';
import 'features/news_feed/views/search_screen.dart';

class MainWrapper extends ConsumerWidget {
  const MainWrapper({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    // Theme Colors
    const Color primaryColor = Color(0xFF1A237E); // Deep Indigo
    const Color navBgColor = Colors.white;         // Clean White Nav
    const Color inactiveColor = Color(0xFF94A3B8); // Slate Gray for inactive icons

    final index = ref.watch(navIndexProvider);

    // Supabase se user data aur avatar nikalna
    final user = Supabase.instance.client.auth.currentUser;
    final avatarUrl = user?.userMetadata?['avatar_url'];

    final List<Widget> screens = [
      const NewsFeedScreen(),
      const SearchScreen(),
      const BookmarksScreen(),
      const ProfileScreen(),
    ];

    return Scaffold(
      body: IndexedStack(
        index: index,
        children: screens,
      ),
      bottomNavigationBar: Container(
        decoration: BoxDecoration(
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.04),
              blurRadius: 20,
              offset: const Offset(0, -5),
            ),
          ],
        ),
        child: NavigationBarTheme(
          data: NavigationBarThemeData(
            labelTextStyle: WidgetStateProperty.resolveWith((states) {
              if (states.contains(WidgetState.selected)) {
                return const TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.bold,
                  color: primaryColor,
                );
              }
              return const TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w500,
                color: inactiveColor,
              );
            }),
          ),
          child: NavigationBar(
            selectedIndex: index,
            onDestinationSelected: (val) => ref.read(navIndexProvider.notifier).state = val,
            backgroundColor: navBgColor,
            elevation: 0,
            height: 75,
            // Custom pill-shaped indicator color
            indicatorColor: primaryColor.withOpacity(0.08),
            animationDuration: const Duration(milliseconds: 500),
            destinations: [
              NavigationDestination(
                icon: const Icon(Iconsax.home, color: inactiveColor),
                selectedIcon: const Icon(Iconsax.home5, color: primaryColor),
                label: 'Home',
              ),
              NavigationDestination(
                icon: const Icon(Iconsax.search_normal, color: inactiveColor),
                selectedIcon: const Icon(Iconsax.search_status5, color: primaryColor),
                label: 'Discover',
              ),
              NavigationDestination(
                icon: const Icon(Iconsax.archive_add, color: inactiveColor),
                selectedIcon: const Icon(Iconsax.archive_tick5, color: primaryColor),
                label: 'Saved',
              ),
              NavigationDestination(
                icon: _buildProfileIcon(avatarUrl, isSelected: false, primaryColor: primaryColor, inactiveColor: inactiveColor),
                selectedIcon: _buildProfileIcon(avatarUrl, isSelected: true, primaryColor: primaryColor, inactiveColor: inactiveColor),
                label: 'Profile',
              ),
            ],
          ),
        ),
      ),
    );
  }

  // Improved Profile Icon Builder
  Widget _buildProfileIcon(String? url, {required bool isSelected, required Color primaryColor, required Color inactiveColor}) {
    return AnimatedContainer(
      duration: const Duration(milliseconds: 300),
      padding: const EdgeInsets.all(2),
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        border: Border.all(
          color: isSelected ? primaryColor : Colors.transparent,
          width: 1.5,
        ),
      ),
      child: CircleAvatar(
        radius: 13,
        backgroundColor: Colors.grey.shade100,
        backgroundImage: url != null ? NetworkImage(url) : null,
        child: url == null
            ? Icon(
          Iconsax.user,
          size: 16,
          color: isSelected ? primaryColor : inactiveColor,
        )
            : null,
      ),
    );
  }
}