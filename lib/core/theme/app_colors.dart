import 'package:flutter/material.dart';

class AppColors {
  AppColors._();

  // Primary Colors
  static const Color primary = Color(0xFF000000); // Pure Black for high-end feel
  static const Color accent = Color(0xFFE31E24);
  // News Red for breaking news bits
  final Color primaryColor = const Color(0xFF1A237E); // Deep Indigo/Navy
  final Color bgColor = const Color(0xFFF8F9FA);      // Soft Slate Gray
  final Color fieldColor = Colors.white;

  // Neutral Colors (Light Mode)
  static const Color backgroundLight = Color(0xFFF8F9FA);
  static const Color surfaceLight = Colors.white;
  static const Color textPrimaryLight = Color(0xFF1A1A1A);
  static const Color textSecondaryLight = Color(0xFF757575);

  // Neutral Colors (Dark Mode)
  static const Color backgroundDark = Color(0xFF0F0F0F);
  static const Color surfaceDark = Color(0xFF1E1E1E);
  static const Color textPrimaryDark = Color(0xFFF5F5F5);
  static const Color textSecondaryDark = Color(0xFFB0B0B0);

  // Status Colors
  static const Color error = Color(0xFFD32F2F);
  static const Color success = Color(0xFF388E3C);
  static const Color glassEffect = Colors.white10;
}