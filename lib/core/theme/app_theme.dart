import 'package:material_ui/material_ui.dart';

/// Design tokens for the EV Charger app.
abstract final class EvColors {
  static const Color brandGreen = Color(0xFF0A9A58);
  static const Color darkGreen = Color(0xFF0D3928);
  static const Color accentGreen = Color(0xFF39C77A);
  static const Color lightGreen = Color(0xFFE4F6EC);
  static const Color onLightGreen = Color(0xFF0D3928);

  static const Color primary = Color(0xFF087746);
  static const Color onPrimary = Color(0xFFFFFFFF);
  static const Color primaryContainer = Color(0xFFE2F5EA);
  static const Color onPrimaryContainer = Color(0xFF0D3928);

  static const Color surface = Color(0xFFF6F8F6);
  static const Color onSurface = Color(0xFF12251B);
  static const Color surfaceContainerLow = Color(0xFFEDF2EE);
  static const Color surfaceContainer = Color(0xFFFFFFFF);
  static const Color surfaceContainerHigh = Color(0xFFE3EBE5);
  static const Color onSurfaceVariant = Color(0xFF405348);
  static const Color secondaryText = Color(0xFF5B6D60);

  static const Color outline = Color(0xFFB9C9BE);
  static const Color outlineVariant = Color(0xFFDDE7DF);

  static const Color success = Color(0xFF12853D);
  static const Color successContainer = Color(0xFFDCFCE7);
  static const Color onSuccessContainer = Color(0xFF14532D);

  static const Color warning = Color(0xFFA06707);
  static const Color warningContainer = Color(0xFFFEF3C7);
  static const Color onWarningContainer = Color(0xFF78350F);

  static const Color error = Color(0xFFDC2626);
  static const Color onError = Color(0xFFFFFFFF);
  static const Color errorContainer = Color(0xFFFEE2E2);
  static const Color onErrorContainer = Color(0xFF991B1B);

  static const Color mapCanvas = Color(0xFFEEF2F6);
}

abstract final class EvRadii {
  static const double sm = 6;
  static const double regular = 8;
  static const double md = 12;
  static const double lg = 16;
  static const double xl = 24;
  static const double full = 9999;
}

abstract final class EvSpacing {
  static const double xs = 4;
  static const double sm = 8;
  static const double md = 12;
  static const double lg = 16;
  static const double xl = 24;
}

abstract final class EvTextStyles {
  static const TextStyle displayLg = TextStyle(
    fontSize: 36,
    height: 42 / 36,
    letterSpacing: -0.5,
    fontWeight: FontWeight.w700,
    color: EvColors.onSurface,
    fontFeatures: [FontFeature.tabularFigures()],
  );

  static const TextStyle displayLgMobile = TextStyle(
    fontSize: 28,
    height: 34 / 28,
    letterSpacing: -0.4,
    fontWeight: FontWeight.w700,
    color: EvColors.onSurface,
  );

  static const TextStyle headlineLg = TextStyle(
    fontSize: 24,
    height: 30 / 24,
    letterSpacing: -0.3,
    fontWeight: FontWeight.w600,
    color: EvColors.onSurface,
  );

  static const TextStyle headlineMd = TextStyle(
    fontSize: 20,
    height: 26 / 20,
    letterSpacing: -0.2,
    fontWeight: FontWeight.w600,
    color: EvColors.onSurface,
  );

  static const TextStyle headlineSm = TextStyle(
    fontSize: 17,
    height: 23 / 17,
    letterSpacing: -0.1,
    fontWeight: FontWeight.w600,
    color: EvColors.onSurface,
  );

  static const TextStyle titleMd = TextStyle(
    fontSize: 15,
    height: 21 / 15,
    letterSpacing: 0,
    fontWeight: FontWeight.w600,
    color: EvColors.onSurface,
  );

  static const TextStyle bodyMd = TextStyle(
    fontSize: 14,
    height: 20 / 14,
    letterSpacing: 0,
    fontWeight: FontWeight.w400,
    color: EvColors.onSurface,
  );

  static const TextStyle bodySm = TextStyle(
    fontSize: 12,
    height: 17 / 12,
    letterSpacing: 0,
    fontWeight: FontWeight.w400,
    color: EvColors.secondaryText,
  );

  static const TextStyle labelLg = TextStyle(
    fontSize: 14,
    height: 18 / 14,
    letterSpacing: 0.1,
    fontWeight: FontWeight.w600,
    color: EvColors.onSurface,
  );

  static const TextStyle labelMd = TextStyle(
    fontSize: 12,
    height: 16 / 12,
    letterSpacing: 0.2,
    fontWeight: FontWeight.w500,
    color: EvColors.onSurface,
  );

  static const TextStyle labelSm = TextStyle(
    fontSize: 11,
    height: 14 / 11,
    letterSpacing: 0.3,
    fontWeight: FontWeight.w600,
    color: EvColors.onSurface,
  );

  static const TextStyle monoMd = TextStyle(
    fontFamily: 'monospace',
    fontSize: 13,
    height: 18 / 13,
    letterSpacing: 0.2,
    fontWeight: FontWeight.w500,
    color: EvColors.onSurface,
  );
}

ThemeData buildEvTheme() {
  const colorScheme = ColorScheme(
    brightness: Brightness.light,
    primary: EvColors.primary,
    onPrimary: EvColors.onPrimary,
    primaryContainer: EvColors.primaryContainer,
    onPrimaryContainer: EvColors.onPrimaryContainer,
    secondary: EvColors.brandGreen,
    onSecondary: EvColors.onPrimary,
    secondaryContainer: EvColors.lightGreen,
    onSecondaryContainer: EvColors.darkGreen,
    error: EvColors.error,
    onError: EvColors.onError,
    errorContainer: EvColors.errorContainer,
    onErrorContainer: EvColors.onErrorContainer,
    surface: EvColors.surface,
    onSurface: EvColors.onSurface,
    surfaceContainerLow: EvColors.surfaceContainerLow,
    surfaceContainer: EvColors.surfaceContainer,
    surfaceContainerHigh: EvColors.surfaceContainerHigh,
    onSurfaceVariant: EvColors.onSurfaceVariant,
    outline: EvColors.outline,
    outlineVariant: EvColors.outlineVariant,
  );

  return ThemeData(
    useMaterial3: true,
    colorScheme: colorScheme,
    scaffoldBackgroundColor: EvColors.surface,
    appBarTheme: const AppBarTheme(
      backgroundColor: EvColors.surfaceContainer,
      foregroundColor: EvColors.onSurface,
      elevation: 0,
      scrolledUnderElevation: 0,
    ),
    textTheme: const TextTheme(
      headlineLarge: EvTextStyles.displayLg,
      headlineMedium: EvTextStyles.headlineLg,
      headlineSmall: EvTextStyles.headlineMd,
      titleLarge: EvTextStyles.headlineSm,
      titleMedium: EvTextStyles.titleMd,
      bodyLarge: EvTextStyles.bodyMd,
      bodyMedium: EvTextStyles.bodyMd,
      bodySmall: EvTextStyles.bodySm,
    ),
    inputDecorationTheme: InputDecorationTheme(
      filled: true,
      fillColor: EvColors.surfaceContainer,
      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 15),
      hintStyle: EvTextStyles.bodyMd.copyWith(color: EvColors.secondaryText),
      labelStyle: EvTextStyles.labelMd.copyWith(
        color: EvColors.onSurfaceVariant,
      ),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(EvRadii.md),
        borderSide: const BorderSide(color: EvColors.outline),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(EvRadii.md),
        borderSide: const BorderSide(color: EvColors.outlineVariant),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(EvRadii.md),
        borderSide: const BorderSide(color: EvColors.primary, width: 1.6),
      ),
    ),
    sliderTheme: SliderThemeData(
      activeTrackColor: EvColors.primary,
      inactiveTrackColor: EvColors.outlineVariant,
      thumbColor: EvColors.primary,
      overlayColor: EvColors.primaryContainer.withAlpha(128),
    ),
  );
}
