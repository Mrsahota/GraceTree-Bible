import 'package:flutter/material.dart';

/// Ocean Blue ("ਸਮੁੰਦਰ") Glassmorphism Design System Tokens
class OceanGlassTheme {
  // Dark Mode Tokens
  static const Color darkBgStart = Color(0xFF04101C);
  static const Color darkBgMid = Color(0xFF061A2B);
  static const Color darkBgEnd = Color(0xFF020810);
  static const Color darkGlassFill = Color.fromRGBO(10, 28, 46, 0.55);
  static const Color darkGlassBorder = Color.fromRGBO(56, 189, 248, 0.16);
  static const Color darkPrimaryText = Color(0xFFE6F1FA);
  static const Color darkSecondaryText = Color(0xFF8EA8BE);
  static const Color darkPrimaryAccent = Color(0xFF22D3EE);
  static const Color darkWarmAccent = Color(0xFFFACC15);

  // Light Mode Tokens
  static const Color lightBgStart = Color(0xFFE0F2FE);
  static const Color lightBgMid = Color(0xFFF0F9FF);
  static const Color lightBgEnd = Color(0xFFFFFFFF);
  static const Color lightGlassFill = Color.fromRGBO(255, 255, 255, 0.72);
  static const Color lightGlassBorder = Color.fromRGBO(14, 165, 233, 0.20);
  static const Color lightPrimaryText = Color(0xFF0A1C2E);
  static const Color lightSecondaryText = Color(0xFF475569);
  static const Color lightPrimaryAccent = Color(0xFF0284C7);
  static const Color lightWarmAccent = Color(0xFFD97706);

  static LinearGradient getGradient(bool isDark) {
    return LinearGradient(
      begin: Alignment.topCenter,
      end: Alignment.bottomCenter,
      colors: isDark
          ? [darkBgStart, darkBgMid, darkBgEnd]
          : [lightBgStart, lightBgMid, lightBgEnd],
    );
  }
}
