import 'dart:math';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:safelab_flutter_app/app/app_theme.dart';

/// Contrast ratio defined by WCAG 2.
double _contrast(Color first, Color second) {
  final a = first.computeLuminance();
  final b = second.computeLuminance();
  return (max(a, b) + .05) / (min(a, b) + .05);
}

void main() {
  for (final dark in [false, true]) {
    test('text is readable in the ${dark ? 'dark' : 'light'} theme', () {
      final theme = safeLabTheme(dark);
      final colors = theme.colorScheme;
      final foregrounds = {
        'text': colors.onSurface,
        'muted text': colors.onSurfaceVariant,
        'accent': dark ? SafeLabPalette.darkAccent : SafeLabPalette.primary,
        'error': colors.error,
      };
      final backgrounds = {
        'background': theme.scaffoldBackgroundColor,
        'surface': colors.surface,
        'soft surface': colors.surfaceContainerHighest,
      };

      foregrounds.forEach((foregroundName, foreground) {
        backgrounds.forEach((backgroundName, background) {
          expect(
            _contrast(foreground, background),
            greaterThanOrEqualTo(4.5),
            reason: '$foregroundName on $backgroundName',
          );
        });
      });
      expect(
        _contrast(colors.onPrimary, colors.primary),
        greaterThanOrEqualTo(4.5),
      );
    });
  }

  test('toolbar badges and the selected tab are readable', () {
    for (final badge in [SafeLabPalette.indigo, SafeLabPalette.blue]) {
      expect(_contrast(Colors.white, badge), greaterThanOrEqualTo(4.5));
    }
    expect(
      _contrast(SafeLabPalette.indigo, SafeLabPalette.navigationIndicator),
      greaterThanOrEqualTo(3),
    );
  });
}
