import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

class AppColors {
  static const Color background = Color(0xFF0a0a0a);
  static const Color surface = Color(0xFF18181B);
  static const Color surfaceLight = Color(0xFF27272A);
  static const Color surfaceLighter = Color(0xFF3F3F46);
  static const Color border = Color(0xFF27272A);
  static const Color borderLight = Color(0xFF3F3F46);
  static const Color primary = Color(0xFF10B981);
  static const Color primaryLight = Color(0xFF34D399);
  static const Color primaryDark = Color(0xFF059669);
  static const Color secondary = Color(0xFF8B5CF6);
  static const Color accent = Color(0xFFF59E0B);
  static const Color textPrimary = Color(0xFFFFFFFF);
  static const Color textSecondary = Color(0xFFA1A1AA);
  static const Color textMuted = Color(0xFF71717A);
  static const Color error = Color(0xFFEF4444);
  static const Color success = Color(0xFF22C55E);
  static const Color warning = Color(0xFFF59E0B);
  static const Color gold = Color(0xFFD4AF37);
  static const Color rose = Color(0xFFEC4899);
  static const Color cyan = Color(0xFF06B6D4);
  static const Color indigo = Color(0xFF6366F1);
  static const Color orange = Color(0xFFF97316);
  static const Color teal = Color(0xFF14B8A6);
  static const List<Color> primaryGradient = [Color(0xFF059669), Color(0xFF10B981)];
  static const List<Color> secondaryGradient = [Color(0xFF7C3AED), Color(0xFF8B5CF6)];
  static const List<Color> goldGradient = [Color(0xFFB8860B), Color(0xFFD4AF37)];
  static const List<Color> sunriseGradient = [Color(0xFFf97316), Color(0xFFFBBF24)];
  static const List<Color> nightGradient = [Color(0xFF1e1b4b), Color(0xFF312e81)];
  static const List<Color> cyanGradient = [Color(0xFF0891B2), Color(0xFF06B6D4)];
}

class LightColors {
  static const Color background = Color(0xFFF8FAF9);
  static const Color surface = Color(0xFFFFFFFF);
  static const Color surfaceLight = Color(0xFFF1F5F4);
  static const Color surfaceLighter = Color(0xFFE5E7EB);
  static const Color border = Color(0xFFE5E7EB);
  static const Color textPrimary = Color(0xFF111827);
  static const Color textSecondary = Color(0xFF4B5563);
  static const Color textMuted = Color(0xFF9CA3AF);
}

class AppTheme {
  static ThemeData get darkTheme {
    return _buildTheme(
      brightness: Brightness.dark,
      background: AppColors.background,
      surface: AppColors.surface,
      textColor: AppColors.textPrimary,
      hintColor: AppColors.textMuted,
      inputFill: AppColors.surface,
      inputBorder: AppColors.border,
      cardColor: AppColors.surface,
      divider: AppColors.border,
      snackBg: AppColors.surface,
      dialogBg: AppColors.surface,
      sheetBg: AppColors.surface,
      navBg: AppColors.surface,
      dropdownBg: AppColors.surfaceLight,
    );
  }

  static ThemeData get lightTheme {
    return _buildTheme(
      brightness: Brightness.light,
      background: LightColors.background,
      surface: LightColors.surface,
      textColor: LightColors.textPrimary,
      hintColor: LightColors.textMuted,
      inputFill: LightColors.surfaceLight,
      inputBorder: LightColors.border,
      cardColor: LightColors.surface,
      divider: LightColors.border,
      snackBg: LightColors.textPrimary,
      dialogBg: LightColors.surface,
      sheetBg: LightColors.surface,
      navBg: LightColors.surface,
      dropdownBg: LightColors.surfaceLight,
    );
  }

  static ThemeData _buildTheme({
    required Brightness brightness,
    required Color background,
    required Color surface,
    required Color textColor,
    required Color hintColor,
    required Color inputFill,
    required Color inputBorder,
    required Color cardColor,
    required Color divider,
    required Color snackBg,
    required Color dialogBg,
    required Color sheetBg,
    required Color navBg,
    required Color dropdownBg,
  }) {
    final base = brightness == Brightness.dark ? ThemeData.dark() : ThemeData.light();
    return ThemeData(
      brightness: brightness,
      scaffoldBackgroundColor: background,
      colorScheme: ColorScheme(
        brightness: brightness,
        primary: AppColors.primary,
        onPrimary: Colors.white,
        secondary: AppColors.secondary,
        onSecondary: Colors.white,
        surface: surface,
        onSurface: textColor,
        error: AppColors.error,
        onError: Colors.white,
      ),
      useMaterial3: true,
      textTheme: GoogleFonts.cairoTextTheme(base.textTheme).apply(bodyColor: textColor, displayColor: textColor),
      appBarTheme: AppBarTheme(
        backgroundColor: background,
        elevation: 0,
        scrolledUnderElevation: 0,
        titleTextStyle: GoogleFonts.cairo(color: textColor, fontSize: 20, fontWeight: FontWeight.w700),
        iconTheme: IconThemeData(color: textColor),
      ),
      cardTheme: CardThemeData(
        color: cardColor,
        elevation: 0,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20), side: BorderSide(color: divider)),
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: AppColors.primary,
          foregroundColor: Colors.white,
          elevation: 0,
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 14),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
          textStyle: GoogleFonts.cairo(fontSize: 16, fontWeight: FontWeight.w600),
        ),
      ),
      bottomNavigationBarTheme: BottomNavigationBarThemeData(
        backgroundColor: navBg,
        selectedItemColor: AppColors.primary,
        unselectedItemColor: hintColor,
        type: BottomNavigationBarType.fixed,
        elevation: 0,
      ),
      iconTheme: IconThemeData(color: hintColor),
      dividerColor: divider,
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: inputFill,
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(14), borderSide: BorderSide(color: inputBorder)),
        enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(14), borderSide: BorderSide(color: inputBorder)),
        focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(14), borderSide: const BorderSide(color: AppColors.primary, width: 2)),
        hintStyle: TextStyle(color: hintColor),
        contentPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
      ),
      snackBarTheme: SnackBarThemeData(
        behavior: SnackBarBehavior.floating,
        backgroundColor: snackBg,
        contentTextStyle: GoogleFonts.cairo(color: brightness == Brightness.dark ? Colors.white : Colors.white),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      ),
      dialogTheme: DialogThemeData(backgroundColor: dialogBg, shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24))),
      bottomSheetTheme: BottomSheetThemeData(backgroundColor: sheetBg, shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(24)))),
      pageTransitionsTheme: const PageTransitionsTheme(
        builders: {TargetPlatform.android: CupertinoPageTransitionsBuilder(), TargetPlatform.iOS: CupertinoPageTransitionsBuilder()},
      ),
    );
  }
}
