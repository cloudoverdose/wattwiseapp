import 'dart:math' as math;

import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:wattwise/ui/theme.dart';

double _relativeLuminance(Color color) {
  double linearize(double channel) {
    if (channel <= 0.03928) {
      return channel / 12.92;
    }
    return math.pow((channel + 0.055) / 1.055, 2.4).toDouble();
  }

  final r = linearize(color.r);
  final g = linearize(color.g);
  final b = linearize(color.b);
  return 0.2126 * r + 0.7152 * g + 0.0722 * b;
}

double _contrastRatio(Color foreground, Color background) {
  final l1 = _relativeLuminance(foreground);
  final l2 = _relativeLuminance(background);
  final lighter = math.max(l1, l2);
  final darker = math.min(l1, l2);
  return (lighter + 0.05) / (darker + 0.05);
}

void _verifyThemeContrast(ThemeData theme) {
  final colors = theme.colorScheme;
  final watt = theme.extension<WattColors>()!;
  final bg = theme.scaffoldBackgroundColor;

  final textPairs = <String, (Color, Color)>{
    'text on bg': (colors.onSurface, bg),
    'text on surface': (colors.onSurface, colors.surface),
    'textSecondary on surface': (colors.onSurfaceVariant, colors.surface),
    'textSecondary on surfaceAlt': (
      colors.onSurfaceVariant,
      colors.surfaceContainerHighest,
    ),
    'textSecondary on primaryContainer': (
      colors.onSurfaceVariant,
      colors.primaryContainer,
    ),
    'textSecondary on heroGradientEnd': (
      colors.onSurfaceVariant,
      watt.heroGradientEnd,
    ),
    'onPrimaryContainer on heroGradientEnd': (
      colors.onPrimaryContainer,
      watt.heroGradientEnd,
    ),
    'onPrimary on primary': (colors.onPrimary, colors.primary),
    'onPrimaryContainer on primaryContainer': (
      colors.onPrimaryContainer,
      colors.primaryContainer,
    ),
    'primary on surface': (colors.primary, colors.surface),
    'warning on warningContainer': (watt.warning, watt.warningContainer),
    'error on surface': (colors.error, colors.surface),
    'onErrorContainer on errorContainer': (
      colors.onErrorContainer,
      colors.errorContainer,
    ),
  };

  for (final entry in textPairs.entries) {
    final ratio = _contrastRatio(entry.value.$1, entry.value.$2);
    expect(
      ratio,
      greaterThanOrEqualTo(4.5),
      reason: '${theme.brightness.name} ${entry.key} ratio was $ratio',
    );
  }

  final nonTextPairs = <String, (Color, Color)>{
    'outlineStrong on surface': (colors.outline, colors.surface),
    'primary on barTrack': (colors.primary, watt.barTrack),
    'warningBar on barTrack': (watt.warningBar, watt.barTrack),
  };

  for (final entry in nonTextPairs.entries) {
    final ratio = _contrastRatio(entry.value.$1, entry.value.$2);
    expect(
      ratio,
      greaterThanOrEqualTo(3.0),
      reason: '${theme.brightness.name} ${entry.key} ratio was $ratio',
    );
  }
}

void main() {
  test('light and dark theme color pairs satisfy DESIGN 2.2 WCAG contrast', () {
    _verifyThemeContrast(wattLightTheme);
    _verifyThemeContrast(wattDarkTheme);
  });
}
