import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

class AppTheme {
  static const Color primary = Color(0xFF0040A1);
  static const Color primaryContainer = Color(0xFF0056D2);
  static const Color onPrimary = Colors.white;
  static const Color onPrimaryContainer = Color(0xFFCCD8FF);
  
  static const Color secondary = Color(0xFF994700);
  static const Color secondaryContainer = Color(0xFFFB7800);
  
  static const Color background = Color(0xFFFAF8FF);
  static const Color onBackground = Color(0xFF191B23);
  
  static const Color surface = Color(0xFFFAF8FF);
  static const Color onSurface = Color(0xFF191B23);
  
  static const Color surfaceContainerLowest = Color(0xFFFFFFFF);
  static const Color surfaceContainerLow = Color(0xFFF2F3FE);
  static const Color surfaceContainer = Color(0xFFEDEDF8);
  static const Color surfaceContainerHigh = Color(0xFFE7E7F2);
  static const Color surfaceContainerHighest = Color(0xFFE1E2EC);
  
  static const Color outline = Color(0xFF737785);
  static const Color outlineVariant = Color(0xFFC3C6D6);

  static ThemeData get lightTheme {
    return ThemeData(
      useMaterial3: true,
      colorScheme: const ColorScheme.light(
        primary: primary,
        onPrimary: onPrimary,
        primaryContainer: primaryContainer,
        onPrimaryContainer: onPrimaryContainer,
        secondary: secondary,
        secondaryContainer: secondaryContainer,
        background: background,
        onBackground: onBackground,
        surface: surface,
        onSurface: onSurface,
        outline: outline,
        outlineVariant: outlineVariant,
      ),
      scaffoldBackgroundColor: background,
      textTheme: GoogleFonts.manropeTextTheme().copyWith(
        displayLarge: GoogleFonts.plusJakartaSans(
          fontWeight: FontWeight.w800,
          color: onSurface,
        ),
        displayMedium: GoogleFonts.plusJakartaSans(
          fontWeight: FontWeight.w800,
          color: onSurface,
        ),
        displaySmall: GoogleFonts.plusJakartaSans(
          fontWeight: FontWeight.w800,
          color: onSurface,
        ),
        headlineLarge: GoogleFonts.plusJakartaSans(
          fontWeight: FontWeight.w700,
          color: onSurface,
        ),
        headlineMedium: GoogleFonts.plusJakartaSans(
          fontWeight: FontWeight.w700,
          color: onSurface,
        ),
        headlineSmall: GoogleFonts.plusJakartaSans(
          fontWeight: FontWeight.w700,
          color: onSurface,
        ),
        titleLarge: GoogleFonts.plusJakartaSans(
          fontWeight: FontWeight.w600,
          color: onSurface,
        ),
        titleMedium: GoogleFonts.plusJakartaSans(
          fontWeight: FontWeight.w600,
          color: onSurface,
        ),
        bodyLarge: GoogleFonts.manrope(
          color: onSurface,
        ),
        bodyMedium: GoogleFonts.manrope(
          color: onSurface,
        ),
      ),
    );
  }
}
