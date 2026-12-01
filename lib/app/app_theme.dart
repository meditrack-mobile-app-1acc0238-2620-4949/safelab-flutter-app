import 'package:flutter/material.dart';

import '../shared/presentation/status_labels.dart';

/// Colors of the Android app (`ui/theme/Color.kt`), plus the few variants
/// needed for readable text.
abstract final class SafeLabPalette {
  static const primary = Color(0xFF4F35E8);
  static const blue = Color(0xFF1056D9);
  static const teal = Color(0xFF14B8A6);
  static const success = Color(0xFF10B981);
  static const danger = Color(0xFFEF4444);
  static const amber = Color(0xFFF59E0B);
  static const cyan = Color(0xFF0891B2);

  /// Backgrounds of the status labels.
  static const statusGood = Color(0xFF0D9B72);
  static const statusCaution = Color(0xFFE69A19);
  static const statusCritical = Color(0xFFE44848);
  static const statusNeutral = Color(0xFF64748B);

  /// Text of the status labels. Android writes it in the background color,
  /// which does not reach the minimum contrast.
  static const lightStatusGood = Color(0xFF046C4E);
  static const lightStatusCaution = Color(0xFF8A4B08);
  static const lightStatusCritical = Color(0xFFA91B1B);
  static const lightStatusNeutral = Color(0xFF475569);
  static const darkStatusGood = Color(0xFF34D399);
  static const darkStatusCaution = Color(0xFFFBBF24);
  static const darkStatusCritical = Color(0xFFFCA5A5);
  static const darkStatusNeutral = Color(0xFFB6C5DA);

  /// Selected navigation icon and language badge.
  static const indigo = Color(0xFF4338CA);
  static const navigationIndicator = Color(0xFFEDE9FE);

  static const lightBackground = Color(0xFFF4F7FB);
  static const lightSurface = Color(0xFFFFFFFF);
  static const lightSurfaceSoft = Color(0xFFEEF4FF);
  static const lightText = Color(0xFF111827);

  /// Android uses `#64748B`, which is below 4.5:1 on the light background.
  static const lightMuted = Color(0xFF607086);

  /// Android uses [danger], which is below 4.5:1 as text on light surfaces.
  static const lightError = Color(0xFFB91C1C);

  static const darkBackground = Color(0xFF0F172A);
  static const darkSurface = Color(0xFF111C31);
  static const darkSurfaceSoft = Color(0xFF18243A);
  static const darkText = Color(0xFFE5EDF9);
  static const darkMuted = Color(0xFF9CAEC8);

  /// Replace [primary] and [danger] for text and icons on dark surfaces, where
  /// the Android colors do not reach the minimum contrast.
  static const darkAccent = Color(0xFFB4A9FF);
  static const darkError = Color(0xFFF87171);
}

ThemeData safeLabTheme(bool dark) {
  final background = dark
      ? SafeLabPalette.darkBackground
      : SafeLabPalette.lightBackground;
  final surface = dark
      ? SafeLabPalette.darkSurface
      : SafeLabPalette.lightSurface;
  final text = dark ? SafeLabPalette.darkText : SafeLabPalette.lightText;
  final muted = dark ? SafeLabPalette.darkMuted : SafeLabPalette.lightMuted;
  final accent = dark ? SafeLabPalette.darkAccent : SafeLabPalette.primary;
  final scheme =
      ColorScheme.fromSeed(
        seedColor: SafeLabPalette.primary,
        brightness: dark ? Brightness.dark : Brightness.light,
      ).copyWith(
        primary: SafeLabPalette.primary,
        onPrimary: dark ? SafeLabPalette.darkText : Colors.white,
        secondary: SafeLabPalette.blue,
        onSecondary: Colors.white,
        tertiary: SafeLabPalette.teal,
        error: dark ? SafeLabPalette.darkError : SafeLabPalette.lightError,
        onError: dark ? SafeLabPalette.darkBackground : Colors.white,
        surface: surface,
        onSurface: text,
        onSurfaceVariant: muted,
        surfaceContainerLowest: surface,
        surfaceContainerLow: surface,
        surfaceContainer: surface,
        surfaceContainerHigh: surface,
        surfaceContainerHighest: dark
            ? SafeLabPalette.darkSurfaceSoft
            : SafeLabPalette.lightSurfaceSoft,
        surfaceTint: Colors.transparent,
      );
  OutlineInputBorder inputBorder(Color color, double width) =>
      OutlineInputBorder(
        borderRadius: BorderRadius.circular(18),
        borderSide: BorderSide(color: color, width: width),
      );
  final outline = dark ? const Color(0xFF788097) : const Color(0xFF7C818C);

  return ThemeData(
    useMaterial3: true,
    colorScheme: scheme,
    scaffoldBackgroundColor: background,
    cardColor: surface,
    appBarTheme: AppBarTheme(
      backgroundColor: surface,
      scrolledUnderElevation: 0,
      elevation: 0,
      foregroundColor: text,
      titleTextStyle: TextStyle(
        color: text,
        fontWeight: FontWeight.w800,
        fontSize: 19,
      ),
    ),
    navigationBarTheme: NavigationBarThemeData(
      backgroundColor: surface,
      indicatorColor: SafeLabPalette.navigationIndicator,
      labelBehavior: NavigationDestinationLabelBehavior.alwaysShow,
      iconTheme: WidgetStateProperty.resolveWith(
        (states) => IconThemeData(
          color: states.contains(WidgetState.selected)
              ? SafeLabPalette.indigo
              : muted,
        ),
      ),
      labelTextStyle: WidgetStateProperty.resolveWith(
        (states) => TextStyle(
          fontSize: 12,
          fontWeight: FontWeight.w600,
          color: states.contains(WidgetState.selected) ? text : muted,
        ),
      ),
    ),
    inputDecorationTheme: InputDecorationTheme(
      filled: true,
      fillColor: surface,
      contentPadding: const EdgeInsets.symmetric(horizontal: 17, vertical: 18),
      floatingLabelStyle: WidgetStateTextStyle.resolveWith(
        (states) => TextStyle(
          color: states.contains(WidgetState.error)
              ? scheme.error
              : states.contains(WidgetState.focused)
              ? accent
              : muted,
        ),
      ),
      border: inputBorder(outline, 1.3),
      enabledBorder: inputBorder(outline, 1.3),
      focusedBorder: inputBorder(accent, 2),
      errorBorder: inputBorder(scheme.error, 1.3),
      focusedErrorBorder: inputBorder(scheme.error, 2),
    ),
    filledButtonTheme: FilledButtonThemeData(
      style: FilledButton.styleFrom(
        minimumSize: const Size.fromHeight(54),
        backgroundColor: scheme.primary,
        foregroundColor: scheme.onPrimary,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(17)),
        textStyle: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
      ),
    ),
    textButtonTheme: TextButtonThemeData(
      style: TextButton.styleFrom(foregroundColor: accent),
    ),
    outlinedButtonTheme: OutlinedButtonThemeData(
      style: OutlinedButton.styleFrom(foregroundColor: accent),
    ),
    textSelectionTheme: TextSelectionThemeData(
      cursorColor: accent,
      selectionHandleColor: accent,
      selectionColor: accent.withValues(alpha: .3),
    ),
    progressIndicatorTheme: ProgressIndicatorThemeData(color: accent),
    snackBarTheme: SnackBarThemeData(
      backgroundColor: dark ? const Color(0xFF293556) : const Color(0xFF1E293B),
      contentTextStyle: const TextStyle(color: Colors.white),
      behavior: SnackBarBehavior.floating,
    ),
    dividerTheme: DividerThemeData(
      color: scheme.outline.withValues(alpha: .18),
    ),
  );
}

bool _isDark(BuildContext context) =>
    Theme.of(context).brightness == Brightness.dark;

Color panelColor(BuildContext context) => Theme.of(context).colorScheme.surface;

Color mutedColor(BuildContext context) =>
    Theme.of(context).colorScheme.onSurfaceVariant;

/// Brand color for text and icons placed on a surface.
Color accentColor(BuildContext context) =>
    _isDark(context) ? SafeLabPalette.darkAccent : SafeLabPalette.primary;

Color statusTint(StatusTone tone) => switch (tone) {
  StatusTone.good => SafeLabPalette.statusGood,
  StatusTone.caution => SafeLabPalette.statusCaution,
  StatusTone.critical => SafeLabPalette.statusCritical,
  StatusTone.neutral => SafeLabPalette.statusNeutral,
};

Color statusTextColor(BuildContext context, StatusTone tone) =>
    statusTextColorFor(tone, dark: _isDark(context));

Color statusTextColorFor(
  StatusTone tone, {
  required bool dark,
}) => switch (tone) {
  StatusTone.good =>
    dark ? SafeLabPalette.darkStatusGood : SafeLabPalette.lightStatusGood,
  StatusTone.caution =>
    dark ? SafeLabPalette.darkStatusCaution : SafeLabPalette.lightStatusCaution,
  StatusTone.critical =>
    dark
        ? SafeLabPalette.darkStatusCritical
        : SafeLabPalette.lightStatusCritical,
  StatusTone.neutral =>
    dark ? SafeLabPalette.darkStatusNeutral : SafeLabPalette.lightStatusNeutral,
};

LinearGradient safeLabGradient(BuildContext context) => LinearGradient(
  begin: Alignment.topLeft,
  end: Alignment.bottomRight,
  colors: _isDark(context)
      ? const [Color(0xFF17213E), Color(0xFF16233F), Color(0xFF103646)]
      : const [Color(0xFFFFFFFF), Color(0xFFF0F1FF), Color(0xFFDCF7F4)],
);
