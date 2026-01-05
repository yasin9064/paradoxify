import 'package:flutter/material.dart';

class AppColors {
  static const Color background = Color(0xFF0F0F1A); // Deep dark blue-black
  static const Color surface = Color(0xFF1E1E2E);
  static const Color card = Color(0xFF252538);

  // Neon Accents
  static const Color primary = Color(0xFF7F00FF); // Electric Violet
  static const Color secondary = Color(0xFF00FFFF); // Cyan Neon
  static const Color accent = Color(0xFFFF007F); // Hot Pink
  static const Color success = Color(0xFF00FF99); // Neon Green

  static const LinearGradient primaryGradient = LinearGradient(
    colors: [Color(0xFF7F00FF), Color(0xFFE100FF)],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  static const LinearGradient darkGradient = LinearGradient(
    colors: [Color(0xFF0F0F1A), Color(0xFF1A1A2E)],
    begin: Alignment.topCenter,
    end: Alignment.bottomCenter,
  );

  static const Color textPrimary = Colors.white;
  static const Color textSecondary = Colors.white70;
  static const Color textDisabled = Colors.white38;
}
