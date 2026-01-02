import 'package:flutter/material.dart';

class AppTheme {
  // Professional Gamification Color Scheme
  static const Color navyBlue = Color(0xFF1a237e);        // 다크 네이비 - 메인
  static const Color deepNavy = Color(0xFF0d1642);        // 더 진한 네이비 - 배경
  static const Color gold = Color(0xFFffd700);            // 골드 - 액센트
  static const Color mintGreen = Color(0xFF00e676);       // 민트 그린 - 수익
  static const Color coralRed = Color(0xFFff5252);        // 코랄 레드 - 손실
  static const Color purpleGradientStart = Color(0xFF6a1b9a); // 보라 그라디언트 시작
  static const Color blueGradientEnd = Color(0xFF1976d2);     // 파랑 그라디언트 끝
  static const Color lightGray = Color(0xFFe0e0e0);
  static const Color darkGray = Color(0xFF424242);

  static ThemeData get darkTheme {
    return ThemeData(
      brightness: Brightness.dark,
      primaryColor: navyBlue,
      scaffoldBackgroundColor: deepNavy,
      colorScheme: ColorScheme.dark(
        primary: navyBlue,
        secondary: gold,
        surface: navyBlue,
        error: coralRed,
        onPrimary: Colors.white,
        onSecondary: deepNavy,
        onSurface: Colors.white,
        onError: Colors.white,
      ),
      
      // AppBar Theme
      appBarTheme: AppBarTheme(
        backgroundColor: navyBlue,
        elevation: 0,
        centerTitle: true,
        iconTheme: IconThemeData(color: Colors.white),
        titleTextStyle: TextStyle(
          color: Colors.white,
          fontSize: 20,
          fontWeight: FontWeight.bold,
        ),
      ),
      
      // Card Theme
      cardTheme: CardThemeData(
        color: navyBlue,
        elevation: 4,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
        ),
      ),
      
      // Floating Action Button Theme
      floatingActionButtonTheme: FloatingActionButtonThemeData(
        backgroundColor: gold,
        foregroundColor: deepNavy,
        elevation: 6,
      ),
      
      // Bottom Navigation Bar Theme
      bottomNavigationBarTheme: BottomNavigationBarThemeData(
        backgroundColor: navyBlue,
        selectedItemColor: gold,
        unselectedItemColor: lightGray,
        type: BottomNavigationBarType.fixed,
        elevation: 8,
      ),
      
      // Text Theme
      textTheme: TextTheme(
        headlineLarge: TextStyle(
          fontSize: 32,
          fontWeight: FontWeight.bold,
          color: Colors.white,
        ),
        headlineMedium: TextStyle(
          fontSize: 24,
          fontWeight: FontWeight.bold,
          color: Colors.white,
        ),
        titleLarge: TextStyle(
          fontSize: 20,
          fontWeight: FontWeight.w600,
          color: Colors.white,
        ),
        titleMedium: TextStyle(
          fontSize: 16,
          fontWeight: FontWeight.w500,
          color: Colors.white,
        ),
        bodyLarge: TextStyle(
          fontSize: 16,
          color: Colors.white70,
        ),
        bodyMedium: TextStyle(
          fontSize: 14,
          color: Colors.white60,
        ),
      ),
      
      // Input Decoration Theme
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: navyBlue,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(color: gold),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(color: darkGray),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(color: gold, width: 2),
        ),
        labelStyle: TextStyle(color: lightGray),
        hintStyle: TextStyle(color: darkGray),
      ),
      
      // Elevated Button Theme
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: gold,
          foregroundColor: deepNavy,
          padding: EdgeInsets.symmetric(horizontal: 24, vertical: 12),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
          elevation: 4,
          textStyle: TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.bold,
          ),
        ),
      ),
      
      // Icon Theme
      iconTheme: IconThemeData(
        color: gold,
        size: 24,
      ),
    );
  }

  // Gradient for gamification elements
  static LinearGradient get gamificationGradient {
    return LinearGradient(
      colors: [purpleGradientStart, blueGradientEnd],
      begin: Alignment.topLeft,
      end: Alignment.bottomRight,
    );
  }

  // Helper methods for profit/loss colors
  static Color getProfitLossColor(double value) {
    if (value > 0) return mintGreen;
    if (value < 0) return coralRed;
    return lightGray;
  }

  static IconData getProfitLossIcon(double value) {
    if (value > 0) return Icons.trending_up;
    if (value < 0) return Icons.trending_down;
    return Icons.trending_flat;
  }
}
