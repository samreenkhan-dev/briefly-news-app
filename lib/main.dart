import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:hive_flutter/hive_flutter.dart';

// Core aur Features ke imports
import 'core/theme/app_theme.dart';
import 'features/news_feed/views/splash_screen.dart';

void main() async {
  // 1. Flutter bindings ko initialize karna lazmi hai
  WidgetsFlutterBinding.ensureInitialized();

  // 2. Environment variables (.env) load krain
  await dotenv.load(fileName: ".env");

  // 3. Supabase initialize krain
  await Supabase.initialize(
    url: dotenv.env['SUPABASE_URL']!,
    anonKey: dotenv.env['SUPABASE_ANON_KEY']!,
  );

  // 4. Hive (Local Database) initialize krain bookmarks ke liye
  await Hive.initFlutter();
  await Hive.openBox('bookmarks_box');

  // 5. App ko ProviderScope mein wrap krain (Riverpod ke liye)
  runApp(
    const ProviderScope(
      child: NewsApp(),
    ),
  );
}

class NewsApp extends StatelessWidget {
  const NewsApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'NewsLens Premium',
      debugShowCheckedModeBanner: false,

      // Humne jo AppTheme banaya tha usay yahan use krain
      theme: AppTheme.lightTheme,
      darkTheme: AppTheme.darkTheme,
      themeMode: ThemeMode.system, // Phone ki settings ke mutabiq auto change

      // App Splash Screen se shuru hogi
      home: const SplashScreen(),
    );
  }
}