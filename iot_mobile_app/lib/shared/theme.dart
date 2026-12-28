import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

class AppColors {
  // Mapping Design Tokens dari Modul 3 (tailwind.config.js)
  static const Color primary = Color(0xFF3B82F6); // tech-primary
  static const Color warning = Color(0xFFF59E0B); // tech-warning
  static const Color danger = Color(0xFFEF4444); // tech-danger
  static const Color background = Color(0xFFF8FAFC); // tech-bg
  static const Color textDark = Color(0xFF0F172A); // slate-900
}

class AppTheme {
  static ThemeData get lightTheme {
    return ThemeData(
      primaryColor: AppColors.primary,
      scaffoldBackgroundColor: AppColors.background,
      appBarTheme: const AppBarTheme(
        backgroundColor: Colors.transparent,
        elevation: 0,
        centerTitle: false,
        // Ikon status bar gelap agar terbaca di latar terang
        systemOverlayStyle: SystemUiOverlayStyle.dark,
        titleTextStyle: TextStyle(
          color: AppColors.textDark,
          fontSize: 20,
          fontWeight: FontWeight.bold,
        ),
      ),
    );
  }
}
