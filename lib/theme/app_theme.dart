import 'package:flutter/material.dart';
import 'package:flutter/services.dart' show SystemUiOverlayStyle;

/// Lamp colours the student can choose (DESIGN.md 19). None is close to the
/// partner's seaglass, so the two lamps stay easy to tell apart.
enum LampHue { amber, rose, violet, sky }

const lampHues = {
  LampHue.amber: Color(0xFFFFB23F),
  LampHue.rose: Color(0xFFFF8FAB),
  LampHue.violet: Color(0xFFB9A2FF),
  LampHue.sky: Color(0xFF86B8FF),
};

const lampHueNames = {
  LampHue.amber: 'Amber',
  LampHue.rose: 'Rose',
  LampHue.violet: 'Violet',
  LampHue.sky: 'Sky',
};

/// The chosen hue (loaded and saved by services/lamp_color.dart). MyApp
/// rebuilds the whole app when it changes.
final lampHue = ValueNotifier<LampHue>(LampHue.amber);

/// Colour tokens from DESIGN.md section 2 ("Two Lamps"). No other file may
/// hard-code a colour: screens use these names or the theme's colorScheme.
class AppColors {
  static const ink = Color(0xFF1E2440); // session background; text + buttons on light
  static const inkRaised = Color(0xFF2A3156); // cards on ink
  static const paper = Color(0xFFEEF0F6); // tab screens background
  static const surface = Color(0xFFFFFFFF); // cards on paper
  static const surfaceMuted = Color(0xFFF3F4F8); // grouped lists (DESIGN.md 11.5)
  static const night = Color(0xFF151A30); // the sky in the room's window (DESIGN.md 13)
  /// YOUR lamp, streak, highlights, the filled button on ink. The student
  /// picks its colour in Settings (DESIGN.md 19), so it is read live from
  /// [lampHue]; every hue keeps >= 7:1 with ink text (contrast tests).
  static Color get lamp => lampHues[lampHue.value]!;
  static const seaglass = Color(0xFF8FD6C8); // PARTNER's lamp
  static const star = Color(0xFFF2EFE8); // text on ink
  static const mutedOnDark = Color(0xFFA9AEC8);
  static const mutedOnLight = Color(0xFF5B6280);
  static const success = Color(0xFF3FB68B); // fills/icons on dark only
  static const successText = Color(0xFF1F7A5A); // success TEXT on light
  static const alert = Color(0xFFE5484D); // fills/icons on dark only
  static const alertText = Color(0xFFC62F34); // alert TEXT + destructive buttons on light
  static const alertOnDark = Color(0xFFFF8A8F); // destructive TEXT on ink/inkRaised (5.5:1+)

  // Derived tints: the same hues with lower alpha, for borders and soft
  // backgrounds. Never used as text colours.
  static const line = Color(0x241E2440); // ink 14%: borders on paper
  static const lineOnDark = Color(0x29F2EFE8); // star 16%: borders on ink
  static Color get lampSoft => lamp.withValues(alpha: 0.22); // highlight tint
  static const seaglassSoft = Color(0x4D8FD6C8); // seaglass 30%
  static const alertSoft = Color(0x1FC62F34); // alertText 12%
}

/// Fraunces for display (timer, big numbers, titles), DM Sans for the rest.
/// Scale from DESIGN.md section 4: 72/48/32 display, 22 title, 16 body,
/// 14 label, 12 caption. Colour comes from the theme, so one style works on
/// paper and on ink.
class AppText {
  static const _display = 'Fraunces';
  static const _body = 'DMSans';
  // Tabular figures: every digit has the same width, so "11:11" and "10:00"
  // do not make the countdown jiggle sideways every second.
  // Light 300 (DESIGN.md 11.3): very large but calm.
  static const timer = TextStyle(
      fontFamily: _display, fontSize: 72, fontWeight: FontWeight.w300,
      height: 1.1, fontFeatures: [FontFeature.tabularFigures()]);
  static const title = TextStyle(
      fontFamily: _display, fontSize: 48, fontWeight: FontWeight.w600, height: 1.1);
  static const h1 = TextStyle(
      fontFamily: _display, fontSize: 32, fontWeight: FontWeight.w600, height: 1.15);
  static const h2 = TextStyle(
      fontFamily: _display, fontSize: 22, fontWeight: FontWeight.w600, height: 1.3);
  static const h3 = TextStyle(
      fontFamily: _body, fontSize: 16, fontWeight: FontWeight.w700, height: 1.4);
  static const bodyLarge = TextStyle(
      fontFamily: _body, fontSize: 16, fontWeight: FontWeight.w500, height: 1.45);
  static const body = TextStyle(fontFamily: _body, fontSize: 16, height: 1.45);
  static const bodySmall = TextStyle(fontFamily: _body, fontSize: 14, height: 1.4);
  static const label = TextStyle(
      fontFamily: _body, fontSize: 14, fontWeight: FontWeight.w500, height: 1.4);
  static const button = TextStyle(
      fontFamily: _body, fontSize: 16, fontWeight: FontWeight.w500, height: 1.4);
  static const caption = TextStyle(
      fontFamily: _body, fontSize: 12, fontWeight: FontWeight.w500, height: 1.4);
}

/// Tabs, auth screens, Settings, Privacy: paper background, ink text.
ThemeData appTheme() => _theme(dark: false);

/// Session flow (Waiting, Session, Summary): full-screen ink, immersive.
ThemeData inkTheme() => _theme(dark: true);

/// System bars on every ink screen (DESIGN.md 22): light icons, a clear
/// status bar and an INK Android navigation bar, like the launch screen
/// (SystemUiOverlayStyle.light alone would paint that bar black).
final inkSystemBars = SystemUiOverlayStyle.light.copyWith(
  statusBarColor: AppColors.ink.withValues(alpha: 0),
  systemNavigationBarColor: AppColors.ink,
);

/// Secondary text colour for the current screen (paper or ink).
Color mutedOf(BuildContext context) =>
    Theme.of(context).colorScheme.onSurfaceVariant;

bool isInk(BuildContext context) =>
    Theme.of(context).brightness == Brightness.dark;

/// One builder for both looks, so paper and ink screens stay consistent.
/// Stock Material widgets (FilledButton, TextField, Switch...) pick these up.
ThemeData _theme({required bool dark}) {
  final bg = dark ? AppColors.ink : AppColors.paper;
  final card = dark ? AppColors.inkRaised : AppColors.surface;
  final text = dark ? AppColors.star : AppColors.ink;
  final muted = dark ? AppColors.mutedOnDark : AppColors.mutedOnLight;
  final line = dark ? AppColors.lineOnDark : AppColors.line;
  // The one filled button per screen: ink on paper, lamp on ink.
  // (Lamp is never a button fill on light screens: 1.6:1 against paper.)
  final fill = dark ? AppColors.lamp : AppColors.ink;
  final onFill = dark ? AppColors.ink : AppColors.star;
  final error = dark ? AppColors.alert : AppColors.alertText;

  const pill = StadiumBorder();
  const buttonPadding = EdgeInsets.symmetric(horizontal: 24, vertical: 14);
  OutlineInputBorder field(Color c, [double w = 1.5]) => OutlineInputBorder(
      borderRadius: BorderRadius.circular(16),
      borderSide: BorderSide(color: c, width: w));

  return ThemeData(
    useMaterial3: true,
    brightness: dark ? Brightness.dark : Brightness.light,
    fontFamily: 'DMSans',
    scaffoldBackgroundColor: bg,
    colorScheme: ColorScheme(
      brightness: dark ? Brightness.dark : Brightness.light,
      primary: fill,
      onPrimary: onFill,
      secondary: dark ? AppColors.seaglass : AppColors.successText,
      onSecondary: dark ? AppColors.ink : AppColors.surface,
      error: error,
      onError: AppColors.surface,
      surface: card,
      onSurface: text,
      onSurfaceVariant: muted,
      outline: muted, // component borders need 3:1, so muted, not line
      outlineVariant: line,
      surfaceContainerHighest: card,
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
      labelMedium: AppText.label,
      labelSmall: AppText.caption,
    ).apply(bodyColor: text, displayColor: text),
    iconTheme: IconThemeData(color: text),
    appBarTheme: AppBarTheme(
      backgroundColor: bg,
      foregroundColor: text,
      elevation: 0,
      scrolledUnderElevation: 0,
      centerTitle: true,
      titleTextStyle: AppText.h2.copyWith(color: text),
    ),
    filledButtonTheme: FilledButtonThemeData(
      style: FilledButton.styleFrom(
        backgroundColor: fill,
        foregroundColor: onFill,
        disabledBackgroundColor: line,
        disabledForegroundColor: muted,
        shape: pill,
        padding: buttonPadding,
        minimumSize: const Size(0, 54),
        textStyle: AppText.button,
      ),
    ),
    outlinedButtonTheme: OutlinedButtonThemeData(
      style: OutlinedButton.styleFrom(
        foregroundColor: text,
        side: BorderSide(color: muted, width: 1.5),
        shape: pill,
        padding: buttonPadding,
        minimumSize: const Size(0, 54),
        textStyle: AppText.button,
      ),
    ),
    textButtonTheme: TextButtonThemeData(
      style: TextButton.styleFrom(
        foregroundColor: text,
        shape: pill,
        minimumSize: const Size(48, 48),
        textStyle: AppText.button,
      ),
    ),
    inputDecorationTheme: InputDecorationTheme(
      filled: true,
      fillColor: card,
      hintStyle: AppText.body.copyWith(color: muted),
      helperStyle: AppText.caption.copyWith(color: muted),
      errorStyle: AppText.caption.copyWith(color: error),
      prefixIconColor: muted,
      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
      enabledBorder: field(muted, 1),
      focusedBorder: field(text, 2),
      errorBorder: field(error),
      focusedErrorBorder: field(error, 2),
    ),
    // Lamp/ink toggles (DESIGN.md 11.5): on paper an ink track with a lit
    // lamp-amber thumb (8.5:1); on ink a lamp track with an ink thumb.
    switchTheme: SwitchThemeData(
      thumbColor: WidgetStateProperty.resolveWith((s) =>
          s.contains(WidgetState.selected)
              ? (dark ? AppColors.ink : AppColors.lamp)
              : muted),
      trackColor: WidgetStateProperty.resolveWith(
          (s) => s.contains(WidgetState.selected) ? fill : card),
      trackOutlineColor: WidgetStateProperty.resolveWith(
          (s) => s.contains(WidgetState.selected) ? fill : muted),
    ),
    progressIndicatorTheme: ProgressIndicatorThemeData(
        color: fill, linearTrackColor: line, circularTrackColor: line),
    navigationBarTheme: NavigationBarThemeData(
      backgroundColor: card,
      indicatorColor: AppColors.lampSoft,
      height: 72,
      labelTextStyle: WidgetStateProperty.resolveWith((s) => AppText.caption
          .copyWith(color: s.contains(WidgetState.selected) ? text : muted)),
      iconTheme: WidgetStateProperty.resolveWith((s) =>
          IconThemeData(color: s.contains(WidgetState.selected) ? text : muted)),
    ),
    dialogTheme: DialogThemeData(
      backgroundColor: card,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(28)),
      titleTextStyle: AppText.h2.copyWith(color: text),
      contentTextStyle: AppText.body.copyWith(color: text),
    ),
    bottomSheetTheme: BottomSheetThemeData(
        backgroundColor: bg, dragHandleColor: muted),
    // Snackbars are the reverse of the page, so they stand out on both looks.
    snackBarTheme: SnackBarThemeData(
      behavior: SnackBarBehavior.floating,
      backgroundColor: dark ? AppColors.star : AppColors.ink,
      contentTextStyle:
          AppText.bodySmall.copyWith(color: dark ? AppColors.ink : AppColors.star),
    ),
    dividerTheme: DividerThemeData(color: line),
  );
}
