import 'package:material_ui/material_ui.dart';

const double wattSpaceXs = 4.0;
const double wattSpaceSm = 8.0;
const double wattSpaceMd = 12.0;
const double wattSpaceLg = 16.0;
const double wattSpaceXl = 24.0;
const double wattSpace2xl = 32.0;

const double wattRadiusSm = 12.0;
const double wattRadiusMd = 16.0;
const double wattRadiusLg = 24.0;
const double wattRadiusPill = 999.0;

const double wattButtonHeight = 52.0;
const double wattMinTouchTarget = 48.0;
const double wattWideBreakpoint = 720.0;
const double wattMaxContentWidth = 720.0;
const double wattBottomButtonClearance = 88.0;

const Duration wattTabDuration = Duration(milliseconds: 200);
const Duration wattBarDuration = Duration(milliseconds: 400);
const Duration wattSnackDuration = Duration(seconds: 3);

double wattPagePadding(double viewportWidth) =>
    viewportWidth >= wattWideBreakpoint ? wattSpaceXl : wattSpaceLg;

class WattColors extends ThemeExtension<WattColors> {
  final Color barTrack;
  final Color warning;
  final Color warningContainer;
  final Color warningBar;
  final Color heroGradientEnd;
  final List<BoxShadow> cardShadow;

  const WattColors({
    required this.barTrack,
    required this.warning,
    required this.warningContainer,
    required this.warningBar,
    required this.heroGradientEnd,
    required this.cardShadow,
  });

  static const WattColors light = WattColors(
    barTrack: Color(0xFFDDE7D9),
    warning: Color(0xFF8A4B00),
    warningContainer: Color(0xFFFFF0D6),
    warningBar: Color(0xFFB45309),
    heroGradientEnd: Color(0xFFEAF3E6),
    cardShadow: [
      BoxShadow(
        color: Color(0x0F000000),
        blurRadius: 16,
        offset: Offset(0, 4),
      ),
    ],
  );

  static const WattColors dark = WattColors(
    barTrack: Color(0xFF2A3A2F),
    warning: Color(0xFFFFC86B),
    warningContainer: Color(0xFF3B2A0E),
    warningBar: Color(0xFFF2A93B),
    heroGradientEnd: Color(0xFF1B2E21),
    cardShadow: [],
  );

  @override
  WattColors copyWith({
    Color? barTrack,
    Color? warning,
    Color? warningContainer,
    Color? warningBar,
    Color? heroGradientEnd,
    List<BoxShadow>? cardShadow,
  }) =>
      WattColors(
        barTrack: barTrack ?? this.barTrack,
        warning: warning ?? this.warning,
        warningContainer: warningContainer ?? this.warningContainer,
        warningBar: warningBar ?? this.warningBar,
        heroGradientEnd: heroGradientEnd ?? this.heroGradientEnd,
        cardShadow: cardShadow ?? this.cardShadow,
      );

  @override
  WattColors lerp(ThemeExtension<WattColors>? other, double t) {
    if (other is! WattColors) return this;
    return WattColors(
      barTrack: Color.lerp(barTrack, other.barTrack, t) ?? barTrack,
      warning: Color.lerp(warning, other.warning, t) ?? warning,
      warningContainer:
          Color.lerp(warningContainer, other.warningContainer, t) ??
              warningContainer,
      warningBar: Color.lerp(warningBar, other.warningBar, t) ?? warningBar,
      heroGradientEnd:
          Color.lerp(heroGradientEnd, other.heroGradientEnd, t) ??
              heroGradientEnd,
      cardShadow: t < 0.5 ? cardShadow : other.cardShadow,
    );
  }
}

TextTheme _wattTextTheme(Color primaryText, Color secondaryText) {
  const tabular = [FontFeature.tabularFigures()];
  return TextTheme(
    displayLarge: TextStyle(
      fontSize: 40,
      fontWeight: FontWeight.w700,
      height: 1.4,
      color: primaryText,
      fontFeatures: tabular,
    ),
    headlineMedium: TextStyle(
      fontSize: 24,
      fontWeight: FontWeight.w700,
      height: 1.4,
      color: primaryText,
      fontFeatures: tabular,
    ),
    titleMedium: TextStyle(
      fontSize: 18,
      fontWeight: FontWeight.w600,
      height: 1.4,
      color: primaryText,
      fontFeatures: tabular,
    ),
    bodyLarge: TextStyle(
      fontSize: 16,
      fontWeight: FontWeight.w400,
      height: 1.4,
      color: primaryText,
    ),
    bodyMedium: TextStyle(
      fontSize: 16,
      fontWeight: FontWeight.w400,
      height: 1.4,
      color: primaryText,
    ),
    labelLarge: TextStyle(
      fontSize: 14,
      fontWeight: FontWeight.w600,
      height: 1.4,
      color: primaryText,
      fontFeatures: tabular,
    ),
    bodySmall: TextStyle(
      fontSize: 12,
      fontWeight: FontWeight.w400,
      height: 1.4,
      color: secondaryText,
      fontFeatures: tabular,
    ),
  );
}

ThemeData _buildTheme({
  required Brightness brightness,
  required Color bg,
  required Color surface,
  required Color surfaceAlt,
  required Color primary,
  required Color onPrimary,
  required Color primaryContainer,
  required Color onPrimaryContainer,
  required Color text,
  required Color textSecondary,
  required Color outline,
  required Color outlineStrong,
  required Color error,
  required Color onError,
  required Color errorContainer,
  required Color onErrorContainer,
  required WattColors wattColors,
}) {
  final colorScheme = ColorScheme(
    brightness: brightness,
    primary: primary,
    onPrimary: onPrimary,
    primaryContainer: primaryContainer,
    onPrimaryContainer: onPrimaryContainer,
    secondary: primary,
    onSecondary: onPrimary,
    secondaryContainer: primaryContainer,
    onSecondaryContainer: onPrimaryContainer,
    error: error,
    onError: onError,
    errorContainer: errorContainer,
    onErrorContainer: onErrorContainer,
    surface: surface,
    onSurface: text,
    surfaceContainerHighest: surfaceAlt,
    onSurfaceVariant: textSecondary,
    outline: outlineStrong,
    outlineVariant: outline,
  );

  final textTheme = _wattTextTheme(text, textSecondary);

  return ThemeData(
    useMaterial3: true,
    brightness: brightness,
    colorScheme: colorScheme,
    scaffoldBackgroundColor: bg,
    textTheme: textTheme,
    dividerColor: outline,
    focusColor: primary.withValues(alpha: 0.16),
    appBarTheme: AppBarTheme(
      backgroundColor: bg,
      foregroundColor: text,
      elevation: 0,
      scrolledUnderElevation: 0,
    ),
    navigationBarTheme: NavigationBarThemeData(
      backgroundColor: surface,
      indicatorColor: primary,
      iconTheme: WidgetStateProperty.resolveWith((states) {
        final selected = states.contains(WidgetState.selected);
        return IconThemeData(color: selected ? onPrimary : textSecondary);
      }),
      labelTextStyle: WidgetStateProperty.resolveWith((states) {
        final selected = states.contains(WidgetState.selected);
        return textTheme.labelLarge!.copyWith(
          color: selected ? primary : textSecondary,
        );
      }),
    ),
    navigationRailTheme: NavigationRailThemeData(
      backgroundColor: surface,
      indicatorColor: primary,
      selectedIconTheme: IconThemeData(color: onPrimary),
      unselectedIconTheme: IconThemeData(color: textSecondary),
      selectedLabelTextStyle: textTheme.labelLarge!.copyWith(color: primary),
      unselectedLabelTextStyle:
          textTheme.labelLarge!.copyWith(color: textSecondary),
    ),
    inputDecorationTheme: InputDecorationTheme(
      filled: true,
      fillColor: surface,
      labelStyle: textTheme.bodyLarge!.copyWith(color: textSecondary),
      hintStyle: textTheme.bodyLarge!.copyWith(color: textSecondary),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(wattRadiusSm),
        borderSide: BorderSide(color: outlineStrong),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(wattRadiusSm),
        borderSide: BorderSide(color: outlineStrong),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(wattRadiusSm),
        borderSide: BorderSide(color: primary, width: 2),
      ),
      errorBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(wattRadiusSm),
        borderSide: BorderSide(color: error),
      ),
      focusedErrorBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(wattRadiusSm),
        borderSide: BorderSide(color: error, width: 2),
      ),
      disabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(wattRadiusSm),
        borderSide: BorderSide(color: outline),
      ),
    ),
    dialogTheme: DialogThemeData(
      backgroundColor: surface,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(wattRadiusLg),
      ),
    ),
    snackBarTheme: SnackBarThemeData(
      backgroundColor: text,
      contentTextStyle: textTheme.bodyLarge!.copyWith(color: surface),
      behavior: SnackBarBehavior.floating,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(wattRadiusMd),
      ),
    ),
    extensions: [wattColors],
  );
}

final ThemeData wattLightTheme = _buildTheme(
  brightness: Brightness.light,
  bg: const Color(0xFFF4F7F2),
  surface: const Color(0xFFFFFFFF),
  surfaceAlt: const Color(0xFFE7EFE3),
  primary: const Color(0xFF2E6B3E),
  onPrimary: const Color(0xFFFFFFFF),
  primaryContainer: const Color(0xFFD6E8D2),
  onPrimaryContainer: const Color(0xFF17391F),
  text: const Color(0xFF18261C),
  textSecondary: const Color(0xFF51635A),
  outline: const Color(0xFFCBD6C8),
  outlineStrong: const Color(0xFF7C9482),
  error: const Color(0xFFB3261E),
  onError: const Color(0xFFFFFFFF),
  errorContainer: const Color(0xFFFCE4E1),
  onErrorContainer: const Color(0xFF7A1712),
  wattColors: WattColors.light,
);

final ThemeData wattDarkTheme = _buildTheme(
  brightness: Brightness.dark,
  bg: const Color(0xFF0E1611),
  surface: const Color(0xFF162019),
  surfaceAlt: const Color(0xFF1F2D24),
  primary: const Color(0xFF8CC99A),
  onPrimary: const Color(0xFF0A2312),
  primaryContainer: const Color(0xFF25402D),
  onPrimaryContainer: const Color(0xFFC9EBD1),
  text: const Color(0xFFE5EEE7),
  textSecondary: const Color(0xFFA8BCAE),
  outline: const Color(0xFF2F4036),
  outlineStrong: const Color(0xFF6F8A77),
  error: const Color(0xFFF2B8B5),
  onError: const Color(0xFF442220),
  errorContainer: const Color(0xFF442220),
  onErrorContainer: const Color(0xFFFFDAD6),
  wattColors: WattColors.dark,
);
