import 'package:flutter/material.dart';

/// Colour tokens from the Figma "Design System" page (same names as Figma).
class AppColors {
  static const cream = Color(0xFFFFF6EC); // bg/cream: screen background
  static const surface = Color(0xFFFFFFFF); // bg/surface: cards
  static const warm = Color(0xFFFCEBDD); // bg/warm
  static const primary = Color(0xFFE8704F); // brand/primary (terracotta)
  static const primaryDark = Color(0xFFC95A3C);
  static const primarySoft = Color(0xFFFBDCCF);
  static const sage = Color(0xFF6FA287); // breaks / studying chip
  static const sageSoft = Color(0xFFDDEBE1);
  static const honey = Color(0xFFF2B544); // streaks
  static const honeySoft = Color(0xFFFCEFCB);
  static const text = Color(0xFF3A2A24); // text/primary
  static const muted = Color(0xFF8B7468); // text/muted
  static const onBrand = Color(0xFFFFFFFF);
  static const border = Color(0xFFEBDCCD); // border/default
  static const danger = Color(0xFFD4483F);
  static const dangerSoft = Color(0xFFFADDDA);
}

/// Nunito text styles from Figma (size / weight / line height).
class AppText {
  static const _f = 'Nunito';
  static const timer = TextStyle(fontFamily: _f, fontSize: 64, fontWeight: FontWeight.w800, height: 1.15);
  static const title = TextStyle(fontFamily: _f, fontSize: 36, fontWeight: FontWeight.w800, height: 1.15);
  static const h1 = TextStyle(fontFamily: _f, fontSize: 28, fontWeight: FontWeight.w700, height: 1.15);
  static const h2 = TextStyle(fontFamily: _f, fontSize: 22, fontWeight: FontWeight.w700, height: 1.4);
  static const h3 = TextStyle(fontFamily: _f, fontSize: 18, fontWeight: FontWeight.w600, height: 1.4);
  static const bodyLarge = TextStyle(fontFamily: _f, fontSize: 18, height: 1.4);
  static const body = TextStyle(fontFamily: _f, fontSize: 16, height: 1.4);
  static const bodySmall = TextStyle(fontFamily: _f, fontSize: 14, height: 1.4);
  static const button = TextStyle(fontFamily: _f, fontSize: 16, fontWeight: FontWeight.w700, height: 1.4);
  static const caption = TextStyle(fontFamily: _f, fontSize: 12, fontWeight: FontWeight.w600, height: 1.4);
}

/// One ThemeData for the whole app, so screens use the stock Material widgets
/// (FilledButton, OutlinedButton, TextButton, TextField, Switch, NavigationBar)
/// and they already look like Figma.
ThemeData appTheme() {
  const pill = StadiumBorder(); // Figma buttons are fully rounded
  const buttonPadding = EdgeInsets.symmetric(horizontal: 24, vertical: 14);
  OutlineInputBorder field(Color c, [double w = 1.5]) => OutlineInputBorder(
      borderRadius: BorderRadius.circular(16),
      borderSide: BorderSide(color: c, width: w));

  return ThemeData(
    useMaterial3: true,
    fontFamily: 'Nunito',
    scaffoldBackgroundColor: AppColors.cream,
    colorScheme: ColorScheme.fromSeed(
      seedColor: AppColors.primary,
      primary: AppColors.primary,
      onPrimary: AppColors.onBrand,
      primaryContainer: AppColors.primarySoft,
      secondary: AppColors.sage,
      secondaryContainer: AppColors.sageSoft,
      tertiary: AppColors.honey,
      tertiaryContainer: AppColors.honeySoft,
      error: AppColors.danger,
      errorContainer: AppColors.dangerSoft,
      surface: AppColors.surface,
      onSurface: AppColors.text,
      onSurfaceVariant: AppColors.muted,
      outline: AppColors.border,
      outlineVariant: AppColors.border,
    ),
    textTheme: const TextTheme(
      displayLarge: AppText.timer,
      displayMedium: AppText.title,
      headlineLarge: AppText.h1,
      headlineMedium: AppText.h2,
      titleLarge: AppText.h2,
      titleMedium: AppText.h3,
      bodyLarge: AppText.bodyLarge,
      bodyMedium: AppText.body,
      bodySmall: AppText.bodySmall,
      labelLarge: AppText.button,
      labelSmall: AppText.caption,
    ).apply(bodyColor: AppColors.text, displayColor: AppColors.text),
    appBarTheme: const AppBarTheme(
      backgroundColor: AppColors.cream,
      foregroundColor: AppColors.text,
      elevation: 0,
      scrolledUnderElevation: 0,
      centerTitle: true,
      titleTextStyle: TextStyle(
          fontFamily: 'Nunito', fontSize: 18, fontWeight: FontWeight.w700,
          color: AppColors.text),
    ),
    filledButtonTheme: FilledButtonThemeData(
      style: FilledButton.styleFrom(
        backgroundColor: AppColors.primary,
        foregroundColor: AppColors.onBrand,
        shape: pill,
        padding: buttonPadding,
        minimumSize: const Size(0, 54),
        textStyle: AppText.button,
      ),
    ),
    // ElevatedButton is still used by older screens: make it look like Primary.
    elevatedButtonTheme: ElevatedButtonThemeData(
      style: ElevatedButton.styleFrom(
        backgroundColor: AppColors.primary,
        foregroundColor: AppColors.onBrand,
        elevation: 0,
        shape: pill,
        padding: buttonPadding,
        minimumSize: const Size(0, 54),
        textStyle: AppText.button,
      ),
    ),
    outlinedButtonTheme: OutlinedButtonThemeData(
      style: OutlinedButton.styleFrom(
        foregroundColor: AppColors.primaryDark,
        backgroundColor: AppColors.surface,
        side: const BorderSide(color: AppColors.primary, width: 2),
        shape: pill,
        padding: buttonPadding,
        minimumSize: const Size(0, 54),
        textStyle: AppText.button,
      ),
    ),
    textButtonTheme: TextButtonThemeData(
      style: TextButton.styleFrom(
        foregroundColor: AppColors.primaryDark,
        shape: pill,
        textStyle: AppText.button,
      ),
    ),
    inputDecorationTheme: InputDecorationTheme(
      filled: true,
      fillColor: AppColors.surface,
      hintStyle: AppText.body.copyWith(color: AppColors.muted),
      helperStyle: AppText.caption.copyWith(color: AppColors.muted),
      errorStyle: AppText.caption.copyWith(color: AppColors.danger),
      prefixIconColor: AppColors.muted,
      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
      enabledBorder: field(AppColors.border),
      focusedBorder: field(AppColors.primary, 2),
      errorBorder: field(AppColors.danger),
      focusedErrorBorder: field(AppColors.danger, 2),
    ),
    switchTheme: SwitchThemeData(
      thumbColor: const WidgetStatePropertyAll(AppColors.surface),
      trackColor: WidgetStateProperty.resolveWith((s) =>
          s.contains(WidgetState.selected) ? AppColors.primary : AppColors.border),
      trackOutlineColor: const WidgetStatePropertyAll(Colors.transparent),
    ),
    navigationBarTheme: NavigationBarThemeData(
      backgroundColor: AppColors.surface,
      indicatorColor: Colors.transparent, // Figma: colour change only, no pill
      height: 72,
      labelTextStyle: WidgetStateProperty.resolveWith((s) => AppText.caption.copyWith(
          color: s.contains(WidgetState.selected) ? AppColors.primary : AppColors.muted)),
      iconTheme: WidgetStateProperty.resolveWith((s) => IconThemeData(
          color: s.contains(WidgetState.selected) ? AppColors.primary : AppColors.muted)),
    ),
    dialogTheme: DialogThemeData(
      backgroundColor: AppColors.surface,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
      titleTextStyle: AppText.h2.copyWith(color: AppColors.text),
      contentTextStyle: AppText.body.copyWith(color: AppColors.text),
    ),
    snackBarTheme: const SnackBarThemeData(behavior: SnackBarBehavior.floating),
    dividerTheme: const DividerThemeData(color: AppColors.border),
  );
}
