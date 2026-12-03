import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

/// Palet warna Emerald & Moss segar (tanpa warna oranye).
class AppColors {
  AppColors._();

  static const Color primary = Color(0xFF1F9D63); // Hijau utama segar
  static const Color primaryLight =
      Color(0xFF42D68B); // Hijau muda cerah (aktif)
  static const Color primarySoft = Color(0xFF8BE8B8); // Hijau mint terang
  static const Color mossDark = Color(0xFF185C3F); // Hijau lumut tua (Tercapai)
  static const Color mossSoft = Color(0xFFD6F3E3); // Latar mint lembut
  static const Color darkGreen = Color(0xFF0B3527); // Teks judul & angka
  static const Color sageSurface = Color(0xFFE3F5EB); // Permukaan mint halus
  static const Color background = Color(0xFFF5FBF7); // Latar putih kehijauan
  static const Color card = Color(0xFFFFFFFF); // Kartu putih bersih
  static const Color danger = Color(0xFFE5484D); // Aksi hapus
  static const Color textMuted = Color(0xFF5D786C); // Label abu kehijauan
  static const Color borderSoft = Color(0xFFDFEFE6); // Garis batas halus
  static const Color shadow = Color(0x0D0B3527); // Bayangan sangat lembut
}

/// Tema Material 3 eksplisit dengan Plus Jakarta Sans yang bobotnya ter-resolve benar.
class AppTheme {
  AppTheme._();

  static TextStyle jakarta({
    double? fontSize,
    FontWeight fontWeight = FontWeight.w400,
    Color? color,
    double? letterSpacing,
    double? height,
    bool tabular = false,
  }) {
    return GoogleFonts.plusJakartaSans(
      fontSize: fontSize,
      fontWeight: fontWeight,
      color: color,
      letterSpacing: letterSpacing,
      height: height,
      fontFeatures: tabular ? const [FontFeature.tabularFigures()] : null,
    );
  }

  static ThemeData build() {
    const colorScheme = ColorScheme(
      brightness: Brightness.light,
      primary: AppColors.primary,
      onPrimary: AppColors.card,
      primaryContainer: AppColors.sageSurface,
      onPrimaryContainer: AppColors.darkGreen,
      secondary: AppColors.mossDark,
      onSecondary: AppColors.card,
      secondaryContainer: AppColors.mossSoft,
      onSecondaryContainer: AppColors.darkGreen,
      tertiary: AppColors.primaryLight,
      onTertiary: AppColors.darkGreen,
      tertiaryContainer: AppColors.sageSurface,
      onTertiaryContainer: AppColors.darkGreen,
      error: AppColors.danger,
      onError: AppColors.card,
      surface: AppColors.card,
      onSurface: AppColors.darkGreen,
      surfaceContainerLowest: AppColors.card,
      surfaceContainerLow: AppColors.background,
      surfaceContainer: AppColors.card,
      surfaceContainerHigh: AppColors.sageSurface,
      surfaceContainerHighest: AppColors.sageSurface,
      onSurfaceVariant: AppColors.textMuted,
      outline: AppColors.borderSoft,
      outlineVariant: AppColors.borderSoft,
    );

    final textTheme = TextTheme(
      headlineSmall: jakarta(
        fontSize: 26,
        fontWeight: FontWeight.w700,
        color: AppColors.darkGreen,
        letterSpacing: -0.5,
      ),
      titleLarge: jakarta(
        fontSize: 20,
        fontWeight: FontWeight.w700,
        color: AppColors.darkGreen,
        letterSpacing: -0.3,
      ),
      titleMedium: jakarta(
        fontSize: 16,
        fontWeight: FontWeight.w700,
        color: AppColors.darkGreen,
        letterSpacing: -0.2,
      ),
      bodyLarge: jakarta(
        fontSize: 16,
        fontWeight: FontWeight.w400,
        color: AppColors.darkGreen,
      ),
      bodyMedium: jakarta(
        fontSize: 14,
        fontWeight: FontWeight.w400,
        color: AppColors.darkGreen,
      ),
      bodySmall: jakarta(
        fontSize: 12,
        fontWeight: FontWeight.w400,
        color: AppColors.textMuted,
      ),
      labelMedium: jakarta(
        fontSize: 12,
        fontWeight: FontWeight.w600,
        color: AppColors.textMuted,
      ),
    );

    return ThemeData(
      useMaterial3: true,
      brightness: Brightness.light,
      colorScheme: colorScheme,
      scaffoldBackgroundColor: AppColors.background,
      textTheme: textTheme,
      appBarTheme: AppBarTheme(
        backgroundColor: AppColors.background,
        foregroundColor: AppColors.darkGreen,
        elevation: 0,
        scrolledUnderElevation: 0,
        centerTitle: false,
        titleTextStyle: jakarta(
          color: AppColors.darkGreen,
          fontSize: 21,
          fontWeight: FontWeight.w700,
          letterSpacing: -0.4,
        ),
        iconTheme: const IconThemeData(color: AppColors.darkGreen),
      ),
      cardTheme: CardThemeData(
        color: AppColors.card,
        elevation: 0,
        margin: EdgeInsets.zero,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(20),
          side: const BorderSide(color: AppColors.borderSoft, width: 1),
        ),
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          backgroundColor: AppColors.primary,
          foregroundColor: AppColors.card,
          elevation: 0,
          minimumSize: const Size(0, 52),
          textStyle: jakarta(
            fontWeight: FontWeight.w700,
            fontSize: 15,
          ),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
        ),
      ),
      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(
          foregroundColor: AppColors.textMuted,
          textStyle: jakarta(fontWeight: FontWeight.w600),
        ),
      ),
      floatingActionButtonTheme: FloatingActionButtonThemeData(
        backgroundColor: AppColors.primary,
        foregroundColor: AppColors.card,
        elevation: 3,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(18),
        ),
        extendedTextStyle: jakarta(
          fontWeight: FontWeight.w700,
          fontSize: 14,
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: AppColors.background,
        labelStyle: jakarta(color: AppColors.textMuted, fontSize: 14),
        hintStyle: jakarta(color: AppColors.textMuted, fontSize: 14),
        prefixIconColor: AppColors.primary,
        prefixStyle: jakarta(
          color: AppColors.darkGreen,
          fontWeight: FontWeight.w700,
          fontSize: 14,
        ),
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 16,
          vertical: 16,
        ),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: const BorderSide(color: AppColors.borderSoft),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: const BorderSide(color: AppColors.borderSoft),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: const BorderSide(color: AppColors.primary, width: 1.6),
        ),
        errorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: const BorderSide(color: AppColors.danger),
        ),
        focusedErrorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: const BorderSide(color: AppColors.danger, width: 1.6),
        ),
      ),
      dialogTheme: DialogThemeData(
        backgroundColor: AppColors.card,
        surfaceTintColor: Colors.transparent,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(24),
        ),
      ),
      snackBarTheme: SnackBarThemeData(
        backgroundColor: AppColors.mossDark,
        contentTextStyle: jakarta(
          color: AppColors.card,
          fontWeight: FontWeight.w600,
          fontSize: 13,
        ),
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(14),
        ),
      ),
      popupMenuTheme: PopupMenuThemeData(
        color: AppColors.card,
        surfaceTintColor: Colors.transparent,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
          side: const BorderSide(color: AppColors.borderSoft),
        ),
      ),
      dividerTheme: const DividerThemeData(
        color: AppColors.borderSoft,
        thickness: 1,
      ),
    );
  }
}
