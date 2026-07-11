import 'package:flutter/material.dart';

/// Primary brand color constants for Ryan International School ERP Student App.
class AppColors {
  AppColors._(); // Prevent instantiation

  // Primary Blue Palette
  static const Color primary = Color(0xFF1565C0);       // Deep Blue
  static const Color primaryLight = Color(0xFF1E88E5);  // Medium Blue
  static const Color primaryLighter = Color(0xFF42A5F5); // Light Blue
  static const Color primarySurface = Color(0xFFE3F2FD); // Blue surface tint

  // Accent
  static const Color accent = Color(0xFF0288D1);        // Cyan-Blue accent

  // Neutral / Background
  static const Color background = Color(0xFFF5F7FA);
  static const Color surface = Color(0xFFFFFFFF);
  static const Color surfaceVariant = Color(0xFFEEF2F7);

  // Text
  static const Color textPrimary = Color(0xFF1A1A2E);
  static const Color textSecondary = Color(0xFF4A5568);
  static const Color textHint = Color(0xFF9AA3AF);

  // Status
  static const Color success = Color(0xFF2E7D32);
  static const Color warning = Color(0xFFF57F17);
  static const Color error = Color(0xFFC62828);
  static const Color info = Color(0xFF0277BD);

  // Divider / Border
  static const Color divider = Color(0xFFDDE3EC);
}
