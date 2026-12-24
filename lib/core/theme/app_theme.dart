import 'package:flutter/material.dart';

class AppTheme {
  // Palet utama baru (selaras dengan desain Figma BersihIn — Teal Modern).
  // Nama konstanta lama (`primaryGreen`, dkk.) dipertahankan agar seluruh layar
  // langsung mengikuti palet baru tanpa memutus referensi yang ada.
  static const Color primaryTeal = Color(0xFF0B91A8);
  static const Color tealDark = Color(0xFF0E809E);
  static const Color tealLight = Color(0xFF12A4AB);
  static const Color ctaStart = Color(0xFF0B929B);
  static const Color ctaEnd = Color(0xFF14A8A4);
  static const Color tealTint = Color(0xFFF1FBFB);
  static const Color tealTintStrong = Color(0xFFE3F5F5);

  static const Color primaryGreen = primaryTeal;
  static const Color primaryGreenLight = tealLight;
  static const Color primaryGreenDark = tealDark;
  static const Color accentOrange = Color(0xFFFFC76B);
  static const Color accentRed = Color(0xFFB23A3A);
  static const Color backgroundLight = Color(0xFFF5F9FA);
  static const Color cardBackground = Colors.white;
  static const Color textPrimary = Color(0xFF132B35);
  static const Color textSecondary = Color(0xFF567178);
  static const Color textMuted = Color(0xFF7D939A);
  static const Color dividerColor = Color(0xFFE6EFF1);
  static const Color successGreen = Color(0xFF0A9B82);
  static const Color warningOrange = Color(0xFFE9A22A);
  static const Color errorRed = Color(0xFFD64545);
  static const Color infoBlue = Color(0xFF0284C7);

  static const LinearGradient heroGradient = LinearGradient(
    colors: [tealDark, tealLight],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  static const LinearGradient ctaGradient = LinearGradient(
    colors: [ctaStart, ctaEnd],
    begin: Alignment.centerLeft,
    end: Alignment.centerRight,
  );

  static List<BoxShadow> cardShadow(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    if (isDark) return const [];
    return [
      BoxShadow(
        color: const Color(0xFF0E4A56).withValues(alpha: 0.06),
        blurRadius: 18,
        offset: const Offset(0, 6),
      ),
      BoxShadow(
        color: const Color(0xFF0E4A56).withValues(alpha: 0.03),
        blurRadius: 3,
        offset: const Offset(0, 1),
      ),
    ];
  }

  static List<BoxShadow> ctaShadow = [
    BoxShadow(
      color: primaryTeal.withValues(alpha: 0.28),
      blurRadius: 18,
      offset: const Offset(0, 6),
    ),
  ];

  static const String fontFamily = 'Inter';

  static ThemeData lightTheme = ThemeData(
    useMaterial3: true,
    fontFamily: fontFamily,
    colorScheme: ColorScheme.fromSeed(
      seedColor: primaryGreen,
      brightness: Brightness.light,
      primary: primaryGreen,
      secondary: primaryGreenLight,
      tertiary: accentOrange,
      surface: cardBackground,
      surfaceContainerHighest: backgroundLight,
      error: errorRed,
    ),
    textTheme: const TextTheme(
      displayLarge: TextStyle(fontSize: 32, fontWeight: FontWeight.w700, color: textPrimary),
      displayMedium: TextStyle(fontSize: 28, fontWeight: FontWeight.w600, color: textPrimary),
      displaySmall: TextStyle(fontSize: 24, fontWeight: FontWeight.w600, color: textPrimary),
      headlineLarge: TextStyle(fontSize: 22, fontWeight: FontWeight.w600, color: textPrimary),
      headlineMedium: TextStyle(fontSize: 20, fontWeight: FontWeight.w600, color: textPrimary),
      headlineSmall: TextStyle(fontSize: 18, fontWeight: FontWeight.w600, color: textPrimary),
      titleLarge: TextStyle(fontSize: 16, fontWeight: FontWeight.w600, color: textPrimary),
      titleMedium: TextStyle(fontSize: 14, fontWeight: FontWeight.w500, color: textPrimary),
      titleSmall: TextStyle(fontSize: 12, fontWeight: FontWeight.w500, color: textSecondary),
      bodyLarge: TextStyle(fontSize: 16, fontWeight: FontWeight.w400, color: textPrimary),
      bodyMedium: TextStyle(fontSize: 14, fontWeight: FontWeight.w400, color: textPrimary),
      bodySmall: TextStyle(fontSize: 12, fontWeight: FontWeight.w400, color: textSecondary),
      labelLarge: TextStyle(fontSize: 14, fontWeight: FontWeight.w600, color: Colors.white),
      labelMedium: TextStyle(fontSize: 12, fontWeight: FontWeight.w500, color: Colors.white),
      labelSmall: TextStyle(fontSize: 10, fontWeight: FontWeight.w500, color: Colors.white),
    ),
    appBarTheme: const AppBarTheme(
      backgroundColor: Colors.transparent,
      elevation: 0,
      centerTitle: false,
      titleTextStyle: TextStyle(fontSize: 20, fontWeight: FontWeight.w600, color: textPrimary),
      iconTheme: IconThemeData(color: textPrimary, size: 24),
      actionsIconTheme: IconThemeData(color: textPrimary, size: 24),
    ),
    elevatedButtonTheme: ElevatedButtonThemeData(
      style: ElevatedButton.styleFrom(
        backgroundColor: primaryGreen,
        foregroundColor: Colors.white,
        elevation: 0,
        padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 14),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        textStyle: const TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
      ),
    ),
    outlinedButtonTheme: OutlinedButtonThemeData(
      style: OutlinedButton.styleFrom(
        foregroundColor: primaryGreen,
        side: const BorderSide(color: primaryGreen, width: 1.5),
        padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 14),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        textStyle: const TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
      ),
    ),
    textButtonTheme: TextButtonThemeData(
      style: TextButton.styleFrom(
        foregroundColor: primaryGreen,
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        textStyle: const TextStyle(fontSize: 14, fontWeight: FontWeight.w600),
      ),
    ),
    inputDecorationTheme: InputDecorationTheme(
      filled: true,
      fillColor: backgroundLight,
      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: BorderSide.none,
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: const BorderSide(color: dividerColor),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: const BorderSide(color: primaryGreen, width: 2),
      ),
      errorBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: const BorderSide(color: errorRed),
      ),
      labelStyle: const TextStyle(fontSize: 14, color: textSecondary),
      hintStyle: const TextStyle(fontSize: 14, color: textSecondary),
    ),
    cardTheme: CardThemeData(
      color: cardBackground,
      elevation: 0,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
        side: const BorderSide(color: dividerColor),
      ),
      margin: EdgeInsets.zero,
    ),
    chipTheme: ChipThemeData(
      backgroundColor: backgroundLight,
      selectedColor: primaryGreen.withValues(alpha: 0.1),
      checkmarkColor: primaryGreen,
      labelStyle: const TextStyle(fontSize: 13, fontWeight: FontWeight.w500, color: textPrimary),
      secondaryLabelStyle: const TextStyle(fontSize: 13, fontWeight: FontWeight.w500, color: primaryGreen),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
      side: const BorderSide(color: dividerColor),
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
    ),
    bottomNavigationBarTheme: const BottomNavigationBarThemeData(
      backgroundColor: cardBackground,
      selectedItemColor: primaryGreen,
      unselectedItemColor: textSecondary,
      type: BottomNavigationBarType.fixed,
      elevation: 8,
      selectedLabelStyle: TextStyle(fontSize: 11, fontWeight: FontWeight.w600),
      unselectedLabelStyle: TextStyle(fontSize: 11, fontWeight: FontWeight.w500),
    ),
    dividerTheme: const DividerThemeData(
      color: dividerColor,
      thickness: 1,
      space: 1,
    ),
    listTileTheme: const ListTileThemeData(
      contentPadding: EdgeInsets.symmetric(horizontal: 16, vertical: 4),
      titleTextStyle: TextStyle(fontSize: 16, fontWeight: FontWeight.w500, color: textPrimary),
      subtitleTextStyle: TextStyle(fontSize: 13, fontWeight: FontWeight.w400, color: textSecondary),
      leadingAndTrailingTextStyle: TextStyle(fontSize: 14, color: textSecondary),
    ),
    dialogTheme: const DialogThemeData(
      backgroundColor: cardBackground,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.all(Radius.circular(20))),
      titleTextStyle: TextStyle(fontSize: 18, fontWeight: FontWeight.w600, color: textPrimary),
      contentTextStyle: TextStyle(fontSize: 14, color: textPrimary),
    ),
    bottomSheetTheme: const BottomSheetThemeData(
      backgroundColor: cardBackground,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(24))),
      modalBackgroundColor: cardBackground,
    ),
  );

  // ---------------------------------------------------------------------------
  // Dark theme
  // ---------------------------------------------------------------------------

  static const Color darkBackground = Color(0xFF0C171B);
  static const Color darkCardBackground = Color(0xFF132329);
  static const Color darkElevated = Color(0xFF1B3038);
  static const Color darkPrimaryGreen = Color(0xFF3FC3D1);
  static const Color darkDividerColor = Color(0xFF243B44);
  static const Color darkTextPrimary = Color(0xFFEAF4F6);
  static const Color darkTextSecondary = Color(0xFF8FAAB2);

  /// Theme gelap dengan palet teal modern.
  ///
  /// Sengaja ditulis sebagai `ThemeData` utuh (bukan `lightTheme.copyWith`)
  /// karena `lightTheme.textTheme` memakai warna teks yang di-hardcode gelap —
  /// menyalinnya akan menghasilkan teks hitam di atas latar gelap.
  static ThemeData darkTheme = ThemeData(
    useMaterial3: true,
    fontFamily: fontFamily,
    brightness: Brightness.dark,
    scaffoldBackgroundColor: darkBackground,
    colorScheme: ColorScheme.fromSeed(
      seedColor: primaryTeal,
      brightness: Brightness.dark,
      primary: darkPrimaryGreen,
      onPrimary: const Color(0xFF062026),
      primaryContainer: tealDark,
      onPrimaryContainer: const Color(0xFFCFF2F5),
      secondary: const Color(0xFF6BD7DF),
      tertiary: accentOrange,
      surface: darkCardBackground,
      onSurface: darkTextPrimary,
      surfaceContainerHighest: darkElevated,
      onSurfaceVariant: darkTextSecondary,
      error: const Color(0xFFF29B9B),
      outline: darkDividerColor,
    ),
    textTheme: const TextTheme(
      displayLarge: TextStyle(fontSize: 32, fontWeight: FontWeight.w700, color: darkTextPrimary),
      displayMedium: TextStyle(fontSize: 28, fontWeight: FontWeight.w600, color: darkTextPrimary),
      displaySmall: TextStyle(fontSize: 24, fontWeight: FontWeight.w600, color: darkTextPrimary),
      headlineLarge: TextStyle(fontSize: 22, fontWeight: FontWeight.w600, color: darkTextPrimary),
      headlineMedium: TextStyle(fontSize: 20, fontWeight: FontWeight.w600, color: darkTextPrimary),
      headlineSmall: TextStyle(fontSize: 18, fontWeight: FontWeight.w600, color: darkTextPrimary),
      titleLarge: TextStyle(fontSize: 16, fontWeight: FontWeight.w600, color: darkTextPrimary),
      titleMedium: TextStyle(fontSize: 14, fontWeight: FontWeight.w500, color: darkTextPrimary),
      titleSmall: TextStyle(fontSize: 12, fontWeight: FontWeight.w500, color: darkTextSecondary),
      bodyLarge: TextStyle(fontSize: 16, fontWeight: FontWeight.w400, color: darkTextPrimary),
      bodyMedium: TextStyle(fontSize: 14, fontWeight: FontWeight.w400, color: darkTextPrimary),
      bodySmall: TextStyle(fontSize: 12, fontWeight: FontWeight.w400, color: darkTextSecondary),
      labelLarge: TextStyle(fontSize: 14, fontWeight: FontWeight.w600, color: Color(0xFF0B1F0E)),
      labelMedium: TextStyle(fontSize: 12, fontWeight: FontWeight.w500, color: Color(0xFF0B1F0E)),
      labelSmall: TextStyle(fontSize: 10, fontWeight: FontWeight.w500, color: Color(0xFF0B1F0E)),
    ),
    appBarTheme: const AppBarTheme(
      backgroundColor: Colors.transparent,
      elevation: 0,
      centerTitle: false,
      titleTextStyle: TextStyle(fontSize: 20, fontWeight: FontWeight.w600, color: darkTextPrimary),
      iconTheme: IconThemeData(color: darkTextPrimary, size: 24),
      actionsIconTheme: IconThemeData(color: darkTextPrimary, size: 24),
    ),
    elevatedButtonTheme: ElevatedButtonThemeData(
      style: ElevatedButton.styleFrom(
        backgroundColor: darkPrimaryGreen,
        foregroundColor: const Color(0xFF0B1F0E),
        disabledBackgroundColor: darkElevated,
        disabledForegroundColor: darkTextSecondary,
        elevation: 0,
        padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 14),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        textStyle: const TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
      ),
    ),
    outlinedButtonTheme: OutlinedButtonThemeData(
      style: OutlinedButton.styleFrom(
        foregroundColor: darkPrimaryGreen,
        side: const BorderSide(color: darkPrimaryGreen, width: 1.5),
        padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 14),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        textStyle: const TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
      ),
    ),
    textButtonTheme: TextButtonThemeData(
      style: TextButton.styleFrom(
        foregroundColor: darkPrimaryGreen,
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        textStyle: const TextStyle(fontSize: 14, fontWeight: FontWeight.w600),
      ),
    ),
    inputDecorationTheme: InputDecorationTheme(
      filled: true,
      fillColor: darkElevated,
      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: BorderSide.none,
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: const BorderSide(color: darkDividerColor),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: const BorderSide(color: darkPrimaryGreen, width: 2),
      ),
      errorBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: const BorderSide(color: Color(0xFFEF9A9A)),
      ),
      labelStyle: const TextStyle(fontSize: 14, color: darkTextSecondary),
      hintStyle: const TextStyle(fontSize: 14, color: darkTextSecondary),
    ),
    cardTheme: CardThemeData(
      color: darkCardBackground,
      elevation: 0,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
        side: const BorderSide(color: darkDividerColor),
      ),
      margin: EdgeInsets.zero,
    ),
    chipTheme: ChipThemeData(
      backgroundColor: darkElevated,
      selectedColor: darkPrimaryGreen.withValues(alpha: 0.18),
      checkmarkColor: darkPrimaryGreen,
      labelStyle: const TextStyle(fontSize: 13, fontWeight: FontWeight.w500, color: darkTextPrimary),
      secondaryLabelStyle: const TextStyle(fontSize: 13, fontWeight: FontWeight.w500, color: darkPrimaryGreen),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
      side: const BorderSide(color: darkDividerColor),
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
    ),
    bottomNavigationBarTheme: const BottomNavigationBarThemeData(
      backgroundColor: darkCardBackground,
      selectedItemColor: darkPrimaryGreen,
      unselectedItemColor: darkTextSecondary,
      type: BottomNavigationBarType.fixed,
      elevation: 8,
      selectedLabelStyle: TextStyle(fontSize: 11, fontWeight: FontWeight.w600),
      unselectedLabelStyle: TextStyle(fontSize: 11, fontWeight: FontWeight.w500),
    ),
    dividerTheme: const DividerThemeData(
      color: darkDividerColor,
      thickness: 1,
      space: 1,
    ),
    listTileTheme: const ListTileThemeData(
      contentPadding: EdgeInsets.symmetric(horizontal: 16, vertical: 4),
      iconColor: darkTextSecondary,
      titleTextStyle: TextStyle(fontSize: 16, fontWeight: FontWeight.w500, color: darkTextPrimary),
      subtitleTextStyle: TextStyle(fontSize: 13, fontWeight: FontWeight.w400, color: darkTextSecondary),
      leadingAndTrailingTextStyle: TextStyle(fontSize: 14, color: darkTextSecondary),
    ),
    dialogTheme: const DialogThemeData(
      backgroundColor: darkCardBackground,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.all(Radius.circular(20))),
      titleTextStyle: TextStyle(fontSize: 18, fontWeight: FontWeight.w600, color: darkTextPrimary),
      contentTextStyle: TextStyle(fontSize: 14, color: darkTextPrimary),
    ),
    bottomSheetTheme: const BottomSheetThemeData(
      backgroundColor: darkCardBackground,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(24))),
      modalBackgroundColor: darkCardBackground,
    ),
    snackBarTheme: const SnackBarThemeData(
      backgroundColor: darkElevated,
      contentTextStyle: TextStyle(fontSize: 14, color: darkTextPrimary),
      actionTextColor: darkPrimaryGreen,
    ),
    iconTheme: const IconThemeData(color: darkTextSecondary, size: 24),
    progressIndicatorTheme: const ProgressIndicatorThemeData(color: darkPrimaryGreen),
  );

  /// Warna teks utama yang mengikuti tema aktif.
  static Color textPrimaryOf(BuildContext context) =>
      Theme.of(context).brightness == Brightness.dark ? darkTextPrimary : textPrimary;

  /// Warna teks sekunder (caption, hint) yang mengikuti tema aktif.
  static Color textSecondaryOf(BuildContext context) =>
      Theme.of(context).brightness == Brightness.dark ? darkTextSecondary : textSecondary;

  /// Warna kartu/sheet yang mengikuti tema aktif.
  static Color cardOf(BuildContext context) =>
      Theme.of(context).brightness == Brightness.dark ? darkCardBackground : cardBackground;

  /// Warna latar halaman yang mengikuti tema aktif.
  static Color backgroundOf(BuildContext context) =>
      Theme.of(context).brightness == Brightness.dark ? darkBackground : backgroundLight;

  /// Warna garis pemisah yang mengikuti tema aktif.
  static Color dividerOf(BuildContext context) =>
      Theme.of(context).brightness == Brightness.dark ? darkDividerColor : dividerColor;

  /// Warna hijau brand yang sudah disesuaikan kontrasnya untuk tema aktif.
  static Color primaryOf(BuildContext context) =>
      Theme.of(context).brightness == Brightness.dark ? darkPrimaryGreen : primaryGreen;
}