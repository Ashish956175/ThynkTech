import 'package:flutter/material.dart';
import 'dart:ui';
import 'package:google_fonts/google_fonts.dart';

class AppTheme {
  // Light Mode Colors
  static const Color primaryBlue = Color(0xFF1E3A8A);
  static const Color saffronAccent = Color(0xFFFF7A00);
  static const Color backgroundLight = Color(0xFFF8FAFC);
  static const Color successGreen = Color(0xFF16A34A);
  static const Color errorRed = Color(0xFFDC2626);

  // Dark Mode Colors
  static const Color deepNavy = Color(0xFF0F172A);
  static const Color indigoDark = Color(0xFF1E1E3F);
  static const Color cardDark = Color(0xFF1E293B);
  static const Color neonBlue = Color(0xFF3B82F6);
  static const Color accentGlow = Color(0xFFF97316);
  static const Color textLight = Color(0xFFF1F5F9);

  static ThemeData lightTheme = ThemeData(
    useMaterial3: true,
    brightness: Brightness.light,
    primaryColor: primaryBlue,
    scaffoldBackgroundColor: backgroundLight,
    textTheme: GoogleFonts.outfitTextTheme(ThemeData.light().textTheme).copyWith(
      displayLarge: const TextStyle(fontWeight: FontWeight.bold, letterSpacing: -1),
      headlineMedium: const TextStyle(fontWeight: FontWeight.w600, letterSpacing: -0.5),
      titleMedium: const TextStyle(fontWeight: FontWeight.w500),
    ),
    colorScheme: const ColorScheme.light(
      primary: primaryBlue,
      secondary: saffronAccent,
      surface: Colors.white,
      error: errorRed,
    ),
  );

  static ThemeData darkTheme = ThemeData(
    useMaterial3: true,
    brightness: Brightness.dark,
    primaryColor: neonBlue,
    scaffoldBackgroundColor: deepNavy,
    canvasColor: indigoDark,
    textTheme: GoogleFonts.outfitTextTheme(ThemeData.dark().textTheme).copyWith(
      displayLarge: const TextStyle(fontWeight: FontWeight.bold, letterSpacing: -1),
      headlineMedium: const TextStyle(fontWeight: FontWeight.w600, letterSpacing: -0.5),
      titleMedium: const TextStyle(fontWeight: FontWeight.w500),
    ),
    colorScheme: const ColorScheme.dark(
      primary: neonBlue,
      secondary: accentGlow,
      surface: cardDark,
      error: errorRed,
      background: deepNavy,
    ),
  );
}
