// lib/utils/app_theme.dart

import 'package:flutter/material.dart';

class AppColors {
  // Primary brand colors - biru bersih, trustworthy
  static const Color primary = Color(0xFF1A6EB5);
  static const Color primaryLight = Color(0xFF2D87D4);
  static const Color primaryDark = Color(0xFF0D4F8A);
  
  // Accent - teal segar seperti air bersih
  static const Color accent = Color(0xFF00B4D8);
  static const Color accentLight = Color(0xFF48CAE4);
  
  // Background
  static const Color bgMain = Color(0xFFF0F5FB);
  static const Color bgCard = Color(0xFFFFFFFF);
  static const Color bgDark = Color(0xFF0D2137);
  
  // Status colors
  static const Color excellent = Color(0xFF2DC653);
  static const Color good = Color(0xFF7AC943);
  static const Color warning = Color(0xFFFFB703);
  static const Color danger = Color(0xFFE63946);
  
  // Text
  static const Color textPrimary = Color(0xFF0D2137);
  static const Color textSecondary = Color(0xFF5B7A99);
  static const Color textLight = Color(0xFFFFFFFF);
  
  // Sensor specific
  static const Color phColor = Color(0xFFFF6B35);
  static const Color tdsColor = Color(0xFF1A6EB5);
  static const Color turbColor = Color(0xFF9B5DE5);
}

class AppTheme {
  static ThemeData get theme {
    return ThemeData(
      useMaterial3: true,
      colorScheme: ColorScheme.fromSeed(
        seedColor: AppColors.primary,
        brightness: Brightness.light,
      ),
      scaffoldBackgroundColor: AppColors.bgMain,
      fontFamily: 'Roboto',
      appBarTheme: const AppBarTheme(
        backgroundColor: Colors.transparent,
        elevation: 0,
        centerTitle: false,
        iconTheme: IconThemeData(color: AppColors.textPrimary),
        titleTextStyle: TextStyle(
          color: AppColors.textPrimary,
          fontSize: 20,
          fontWeight: FontWeight.w700,
        ),
      ),
      cardTheme: CardThemeData(
        color: AppColors.bgCard,
        elevation: 0,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(20),
        ),
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: AppColors.primary,
          foregroundColor: Colors.white,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(14),
          ),
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 14),
          textStyle: const TextStyle(
            fontSize: 15,
            fontWeight: FontWeight.w600,
          ),
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: AppColors.bgMain,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: BorderSide.none,
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: BorderSide(color: Colors.grey.shade200),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: BorderSide(color: AppColors.primary, width: 2),
        ),
        contentPadding: EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        labelStyle: TextStyle(color: AppColors.textSecondary),
      ),
    );
  }
}

// Helper untuk menentukan warna berdasarkan nilai sensor
class SensorHelper {
  static Color phColor(double ph) {
    if (ph >= 6.5 && ph <= 8.5) return AppColors.excellent;
    if ((ph >= 6.0 && ph < 6.5) || (ph > 8.5 && ph <= 9.0)) return AppColors.warning;
    return AppColors.danger;
  }

  static String phLabel(double ph) {
    if (ph < 6.0) return 'Sangat Asam';
    if (ph < 6.5) return 'Asam';
    if (ph < 7.0) return 'Sedikit Asam';
    if (ph <= 7.5) return 'Netral';
    if (ph <= 8.5) return 'Sedikit Basa';
    return 'Sangat Basa';
  }

  static Color tdsColor(double tds) {
    if (tds <= 100) return AppColors.excellent;
    if (tds <= 300) return AppColors.good;
    if (tds <= 600) return AppColors.warning;
    return AppColors.danger;
  }

  static String tdsLabel(double tds) {
    if (tds <= 100) return 'Sangat Baik';
    if (tds <= 300) return 'Baik';
    if (tds <= 600) return 'Tinggi';
    return 'Sangat Tinggi';
  }

  static Color turbidityColor(double ntu) {
    if (ntu <= 1) return AppColors.excellent;
    if (ntu <= 5) return AppColors.good;
    if (ntu <= 50) return AppColors.warning;
    return AppColors.danger;
  }

  static String turbidityLabel(double ntu) {
    if (ntu <= 1) return 'Sangat Jernih';
    if (ntu <= 5) return 'Jernih';
    if (ntu <= 50) return 'Keruh';
    if (ntu <= 500) return 'Sangat Keruh';
    return 'Kotor';
  }

  static Color healthColor(double score) {
    if (score >= 80) return AppColors.excellent;
    if (score >= 60) return AppColors.good;
    if (score >= 40) return AppColors.warning;
    return AppColors.danger;
  }
}
