import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

/// Colours taken from the high-fidelity home screen.
class AppColors {
  static const background = Color(0xFFF6F5F0);
  static const card = Color(0xFFEFEEE7);
  static const forest = Color(0xFF1F5C4A);
  static const forestSoft = Color(0xFFE3EFEA);
  static const orange = Color(0xFFD2693A);
  static const orangeText = Color(0xFF8F3F1C);
  static const orangeSoft = Color(0xFFFBE7DC);
  static const ink = Color(0xFF12231F);
  static const muted = Color(0xFF5B6B65);
  static const outline = Color(0xFFD8D6CB);
}

class AppTheme {
  static ThemeData light() {
    final base = ThemeData(
      useMaterial3: true,
      colorScheme: ColorScheme.fromSeed(
        seedColor: AppColors.forest,
        primary: AppColors.forest,
        surface: AppColors.background,
      ),
      scaffoldBackgroundColor: AppColors.background,
    );
    return base.copyWith(
      textTheme: GoogleFonts.dmSansTextTheme(base.textTheme).apply(
        bodyColor: AppColors.ink,
        displayColor: AppColors.ink,
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          backgroundColor: AppColors.forest,
          foregroundColor: Colors.white,
          minimumSize: const Size.fromHeight(54),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
          textStyle: GoogleFonts.dmSans(fontSize: 16, fontWeight: FontWeight.w600),
        ),
      ),
    );
  }
}
