import 'package:flutter/material.dart';

/// 应用主题配置
class AppTheme {
  // ============ 浅色主题 ============
  static ThemeData get lightTheme {
    return ThemeData(
      brightness: Brightness.light,
      useMaterial3: true,
      fontFamily: 'Roboto',
      colorScheme: ColorScheme.fromSeed(
        seedColor: const Color(0xFF2563EB),
        brightness: Brightness.light,
        primary: const Color(0xFF2563EB),
        secondary: const Color(0xFF3B82F6),
        surface: const Color(0xFFF8FAFC),
      ),
      scaffoldBackgroundColor: const Color(0xFFF1F5F9),
      appBarTheme: const AppBarTheme(
        backgroundColor: Color(0xFFF1F5F9),
        foregroundColor: Color(0xFF0F172A),
        elevation: 0,
        centerTitle: true,
      ),
      cardTheme: CardThemeData(
        color: Colors.white,
        elevation: 0,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: Colors.white,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide.none,
        ),
        hintStyle: TextStyle(color: Colors.grey.shade400),
      ),
    );
  }

  // ============ 深色主题 ============
  static ThemeData get darkTheme {
    return ThemeData(
      brightness: Brightness.dark,
      useMaterial3: true,
      fontFamily: 'Roboto',
      colorScheme: ColorScheme.fromSeed(
        seedColor: const Color(0xFF7C3AED),
        brightness: Brightness.dark,
        primary: const Color(0xFF7C3AED),
        secondary: const Color(0xFF8B5CF6),
        surface: const Color(0xFF1A1B2E),
      ),
      scaffoldBackgroundColor: const Color(0xFF0F1021),
      appBarTheme: const AppBarTheme(
        backgroundColor: Color(0xFF0F1021),
        foregroundColor: Colors.white,
        elevation: 0,
        centerTitle: true,
      ),
      cardTheme: CardThemeData(
        color: const Color(0xFF1E2040),
        elevation: 0,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: const Color(0xFF1E2040),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide.none,
        ),
        hintStyle: TextStyle(color: Colors.grey.shade600),
      ),
    );
  }
}

/// 扩展颜色，用于卡片等自定义颜色
extension AppColors on BuildContext {
  bool get isDark => Theme.of(this).brightness == Brightness.dark;

  Color get cardColor => isDark ? const Color(0xFF1E2040) : Colors.white;

  Color get cardBorderColor =>
      isDark ? const Color(0xFF2D2F56) : const Color(0xFFE2E8F0);

  Color get accentColor =>
      isDark ? const Color(0xFF7C3AED) : const Color(0xFF2563EB);

  Color get subtitleColor =>
      isDark ? Colors.grey.shade400 : Colors.grey.shade600;

  Color get surfaceColor =>
      isDark ? const Color(0xFF0F1021) : const Color(0xFFF1F5F9);

  Color get primaryTextColor => isDark ? Colors.white : const Color(0xFF0F172A);

  Color get secondaryTextColor =>
      isDark ? Colors.grey.shade300 : Colors.grey.shade700;
}
