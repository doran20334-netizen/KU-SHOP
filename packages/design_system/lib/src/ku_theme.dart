import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'ku_colors.dart';
import 'ku_tokens.dart';

class KuTheme {
  KuTheme._();

  static ThemeData light() {
    final textTheme = GoogleFonts.cairoTextTheme().apply(
      bodyColor: KuColors.charcoal,
      displayColor: KuColors.charcoal,
    );

    return ThemeData(
      useMaterial3: true,
      brightness: Brightness.light,
      scaffoldBackgroundColor: KuColors.white,
      colorScheme: const ColorScheme.light(
        primary: KuColors.charcoal,
        secondary: KuColors.accent,
        surface: KuColors.white,
        error: KuColors.danger,
        onPrimary: KuColors.white,
        onSecondary: KuColors.white,
        onSurface: KuColors.charcoal,
      ),
      textTheme: textTheme,
      appBarTheme: AppBarTheme(
        backgroundColor: KuColors.white,
        foregroundColor: KuColors.charcoal,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        centerTitle: false,
        titleTextStyle: GoogleFonts.cairo(
          fontSize: 18,
          fontWeight: FontWeight.w800,
          color: KuColors.charcoal,
        ),
      ),
      cardTheme: CardThemeData(
        color: KuColors.white,
        elevation: 0,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(KuRadius.lg),
          side: const BorderSide(color: KuColors.border),
        ),
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: KuColors.charcoal,
          foregroundColor: KuColors.white,
          disabledBackgroundColor: KuColors.border,
          disabledForegroundColor: KuColors.textMuted,
          elevation: 0,
          minimumSize: const Size(double.infinity, 52),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(KuRadius.md),
          ),
          textStyle: GoogleFonts.cairo(
            fontSize: 15,
            fontWeight: FontWeight.w800,
          ),
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          foregroundColor: KuColors.charcoal,
          side: const BorderSide(color: KuColors.border, width: 1.2),
          minimumSize: const Size(double.infinity, 50),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(KuRadius.md),
          ),
          textStyle: GoogleFonts.cairo(
            fontSize: 14.5,
            fontWeight: FontWeight.w700,
          ),
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: KuColors.surfaceSecondary,
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 16,
          vertical: 15,
        ),
        hintStyle: GoogleFonts.cairo(
          color: KuColors.textMuted,
          fontSize: 13.5,
        ),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(KuRadius.md),
          borderSide: const BorderSide(color: KuColors.border),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(KuRadius.md),
          borderSide: const BorderSide(color: KuColors.border),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(KuRadius.md),
          borderSide: const BorderSide(color: KuColors.accent, width: 1.6),
        ),
        errorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(KuRadius.md),
          borderSide: const BorderSide(color: KuColors.danger),
        ),
      ),
      dividerTheme: const DividerThemeData(
        color: KuColors.divider,
        thickness: 1,
      ),
    );
  }

  static ThemeData dark() {
    final textTheme = GoogleFonts.cairoTextTheme(ThemeData.dark().textTheme)
        .apply(bodyColor: KuColors.white, displayColor: KuColors.white);

    return ThemeData(
      useMaterial3: true,
      brightness: Brightness.dark,
      scaffoldBackgroundColor: KuColors.darkBg,
      colorScheme: const ColorScheme.dark(
        primary: KuColors.accent,
        secondary: KuColors.accent,
        surface: KuColors.darkSurface,
        error: KuColors.danger,
        onPrimary: KuColors.white,
        onSurface: KuColors.white,
      ),
      textTheme: textTheme,
      appBarTheme: AppBarTheme(
        backgroundColor: KuColors.darkSurface,
        foregroundColor: KuColors.white,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        titleTextStyle: GoogleFonts.cairo(
          fontSize: 18,
          fontWeight: FontWeight.w800,
          color: KuColors.white,
        ),
      ),
      cardTheme: CardThemeData(
        color: KuColors.darkSurface,
        elevation: 0,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(KuRadius.lg),
          side: const BorderSide(color: KuColors.darkBorder),
        ),
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: KuColors.accent,
          foregroundColor: KuColors.white,
          elevation: 0,
          minimumSize: const Size(double.infinity, 52),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(KuRadius.md),
          ),
          textStyle: GoogleFonts.cairo(
            fontSize: 15,
            fontWeight: FontWeight.w800,
          ),
        ),
      ),
    );
  }
}
