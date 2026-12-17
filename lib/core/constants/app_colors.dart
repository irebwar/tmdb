import 'package:flutter/material.dart';

/// Semantic colors for Dark and Light themes.
class AppColors {
  AppColors._();

  // Primary brand colors
  static const Color primary = Color(0xFF6366F1); // Indigo
  static const Color primaryLight = Color(0xFF818CF8);
  static const Color primaryDark = Color(0xFF4F46E5);
  static const Color accent = Color(0xFFEC4899); // Vibrant Pink Accent
  static const Color ratingAmber = Color(0xFFFBBF24); // Star rating gold

  // Dark Theme Palette (Deep Cinematic Obsidian)
  static const Color darkBackground = Color(0xFF0D0F17);
  static const Color darkSurface = Color(0xFF161926);
  static const Color darkCard = Color(0xFF1F2336);
  static const Color darkBorder = Color(0xFF2A2E45);
  static const Color darkTextPrimary = Color(0xFFF8FAFC);
  static const Color darkTextSecondary = Color(0xFF94A3B8);
  static const Color darkTextMuted = Color(0xFF64748B);

  // Light Theme Palette (Clean Slate)
  static const Color lightBackground = Color(0xFFF8FAFC);
  static const Color lightSurface = Color(0xFFFFFFFF);
  static const Color lightCard = Color(0xFFFFFFFF);
  static const Color lightBorder = Color(0xFFE2E8F0);
  static const Color lightTextPrimary = Color(0xFF0F172A);
  static const Color lightTextSecondary = Color(0xFF475569);
  static const Color lightTextMuted = Color(0xFF94A3B8);

  // State colors
  static const Color success = Color(0xFF10B981);
  static const Color error = Color(0xFFEF4444);
  static const Color warning = Color(0xFFF59E0B);
}
