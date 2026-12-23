import "package:flutter/material.dart";

class MaterialTheme {
  final TextTheme textTheme;

  const MaterialTheme(this.textTheme);

  static ColorScheme lightScheme() {
    return const ColorScheme(
      brightness: Brightness.light,
      primary: Color(0xFF0B64D9),
      surfaceTint: Color(0xFF005DB7),
      onPrimary: Color(0xFFFFFFFF),
      primaryContainer: Color(0xFF2F74D0),
      onPrimaryContainer: Color(0xFFFFFFFF),
      secondary: Color(0xFF006496),
      onSecondary: Color(0xFFFFFFFF),
      secondaryContainer: Color(0xFF2AA8F3),
      onSecondaryContainer: Color(0xFF001524),
      tertiary: Color(0xFF005184),
      onTertiary: Color(0xFFFFFFFF),
      tertiaryContainer: Color(0xFF0277BD),
      onTertiaryContainer: Color(0xFFFFFFFF),
      error: Color(0xFFBA1A1A),
      onError: Color(0xFFFFFFFF),
      errorContainer: Color(0xFFFFDAD6),
      onErrorContainer: Color(0xFF410002),
      surface: Color(0xFFFFFFFF),
      onSurface: Color(0xFF1B1B1C),
      onSurfaceVariant: Color(0xFF424752),
      outline: Color(0xFF727783),
      outlineVariant: Color(0xFFC2C6D4),
      shadow: Color(0xFF000000),
      scrim: Color(0xFF000000),
      inverseSurface: Color(0xFF313031),
      inversePrimary: Color(0xFFA9C7FF),
      primaryFixed: Color(0xFFD6E3FF),
      onPrimaryFixed: Color(0xFF001B3D),
      primaryFixedDim: Color(0xFFA9C7FF),
      onPrimaryFixedVariant: Color(0xFF00468C),
      secondaryFixed: Color(0xFFCBE6FF),
      onSecondaryFixed: Color(0xFF001E31),
      secondaryFixedDim: Color(0xFF90CDFF),
      onSecondaryFixedVariant: Color(0xFF004B72),
      tertiaryFixed: Color(0xFFCFE5FF),
      onTertiaryFixed: Color(0xFF001D34),
      tertiaryFixedDim: Color(0xFF99CBFF),
      onTertiaryFixedVariant: Color(0xFF004A78),
      surfaceDim: Color(0xFFDCD9D9),
      surfaceBright: Color(0xFFFCF9F9),
      surfaceContainerLowest: Color(0xFFFFFFFF),
      surfaceContainerLow: Color(0xFFF6F3F3),
      surfaceContainer: Color(0xFFF0EDED),
      surfaceContainerHigh: Color(0xFFEAE7E7),
      surfaceContainerHighest: Color(0xFFE5E2E2),
    );
  }

  ThemeData light() {
    return theme(lightScheme());
  }

  static ColorScheme lightMediumContrastScheme() {
    return const ColorScheme(
      brightness: Brightness.light,
      primary: Color(0xFF0B64D9),
      surfaceTint: Color(0xFF005DB7),
      onPrimary: Color(0xFFFFFFFF),
      primaryContainer: Color(0xFF2F74D0),
      onPrimaryContainer: Color(0xFFFFFFFF),
      secondary: Color(0xFF00476C),
      onSecondary: Color(0xFFFFFFFF),
      secondaryContainer: Color(0xFF007BB7),
      onSecondaryContainer: Color(0xFFFFFFFF),
      tertiary: Color(0xFF004672),
      onTertiary: Color(0xFFFFFFFF),
      tertiaryContainer: Color(0xFF0277BD),
      onTertiaryContainer: Color(0xFFFFFFFF),
      error: Color(0xFF8C0009),
      onError: Color(0xFFFFFFFF),
      errorContainer: Color(0xFFDA342E),
      onErrorContainer: Color(0xFFFFFFFF),
      surface: Color(0xFFFCF9F9),
      onSurface: Color(0xFF1B1B1C),
      onSurfaceVariant: Color(0xFF3E434E),
      outline: Color(0xFF5A5F6B),
      outlineVariant: Color(0xFF767B87),
      shadow: Color(0xFF000000),
      scrim: Color(0xFF000000),
      inverseSurface: Color(0xFF313031),
      inversePrimary: Color(0xFFA9C7FF),
      primaryFixed: Color(0xFF2E74D0),
      onPrimaryFixed: Color(0xFFFFFFFF),
      primaryFixedDim: Color(0xFF005BB3),
      onPrimaryFixedVariant: Color(0xFFFFFFFF),
      secondaryFixed: Color(0xFF007BB7),
      onSecondaryFixed: Color(0xFFFFFFFF),
      secondaryFixedDim: Color(0xFF006192),
      onSecondaryFixedVariant: Color(0xFFFFFFFF),
      tertiaryFixed: Color(0xFF0B79BF),
      onTertiaryFixed: Color(0xFFFFFFFF),
      tertiaryFixedDim: Color(0xFF00609A),
      onTertiaryFixedVariant: Color(0xFFFFFFFF),
      surfaceDim: Color(0xFFDCD9D9),
      surfaceBright: Color(0xFFFCF9F9),
      surfaceContainerLowest: Color(0xFFFFFFFF),
      surfaceContainerLow: Color(0xFFF6F3F3),
      surfaceContainer: Color(0xFFF0EDED),
      surfaceContainerHigh: Color(0xFFEAE7E7),
      surfaceContainerHighest: Color(0xFFE5E2E2),
    );
  }

  ThemeData lightMediumContrast() {
    return theme(lightMediumContrastScheme());
  }

  static ColorScheme lightHighContrastScheme() {
    return const ColorScheme(
      brightness: Brightness.light,
      primary: Color(0xFF0B64D9),
      surfaceTint: Color(0xFF005DB7),
      onPrimary: Color(0xFFFFFFFF),
      primaryContainer: Color(0xFF004285),
      onPrimaryContainer: Color(0xFFFFFFFF),
      secondary: Color(0xFF00253B),
      onSecondary: Color(0xFFFFFFFF),
      secondaryContainer: Color(0xFF00476C),
      onSecondaryContainer: Color(0xFFFFFFFF),
      tertiary: Color(0xFF00243E),
      onTertiary: Color(0xFFFFFFFF),
      tertiaryContainer: Color(0xFF004672),
      onTertiaryContainer: Color(0xFFFFFFFF),
      error: Color(0xFF4E0002),
      onError: Color(0xFFFFFFFF),
      errorContainer: Color(0xFF8C0009),
      onErrorContainer: Color(0xFFFFFFFF),
      surface: Color(0xFFFCF9F9),
      onSurface: Color(0xFF000000),
      onSurfaceVariant: Color(0xFF1F242E),
      outline: Color(0xFF3E434E),
      outlineVariant: Color(0xFF3E434E),
      shadow: Color(0xFF000000),
      scrim: Color(0xFF000000),
      inverseSurface: Color(0xFF313031),
      inversePrimary: Color(0xFFE5ECFF),
      primaryFixed: Color(0xFF004285),
      onPrimaryFixed: Color(0xFFFFFFFF),
      primaryFixedDim: Color(0xFF002C5D),
      onPrimaryFixedVariant: Color(0xFFFFFFFF),
      secondaryFixed: Color(0xFF00476C),
      onSecondaryFixed: Color(0xFFFFFFFF),
      secondaryFixedDim: Color(0xFF00304A),
      onSecondaryFixedVariant: Color(0xFFFFFFFF),
      tertiaryFixed: Color(0xFF004672),
      onTertiaryFixed: Color(0xFFFFFFFF),
      tertiaryFixedDim: Color(0xFF002F4F),
      onTertiaryFixedVariant: Color(0xFFFFFFFF),
      surfaceDim: Color(0xFFDCD9D9),
      surfaceBright: Color(0xFFFCF9F9),
      surfaceContainerLowest: Color(0xFFFFFFFF),
      surfaceContainerLow: Color(0xFFF6F3F3),
      surfaceContainer: Color(0xFFF0EDED),
      surfaceContainerHigh: Color(0xFFEAE7E7),
      surfaceContainerHighest: Color(0xFFE5E2E2),
    );
  }

  ThemeData lightHighContrast() {
    return theme(lightHighContrastScheme());
  }

  static ColorScheme darkScheme() {
    return const ColorScheme(
      brightness: Brightness.dark,
      primary: Color(0xFF0B64D9),
      surfaceTint: Color(0xFFA9C7FF),
      onPrimary: Color(0xFF003063),
      primaryContainer: Color(0xFF005BB4),
      onPrimaryContainer: Color(0xFFFFFFFF),
      secondary: Color(0xFF90CDFF),
      onSecondary: Color(0xFF003350),
      secondaryContainer: Color(0xFF007BB7),
      onSecondaryContainer: Color(0xFFFFFFFF),
      tertiary: Color(0xFF99CBFF),
      onTertiary: Color(0xFF003355),
      tertiaryContainer: Color(0xFF006DAE),
      onTertiaryContainer: Color(0xFFFFFFFF),
      error: Color(0xFFFFB4AB),
      onError: Color(0xFF690005),
      errorContainer: Color(0xFF93000A),
      onErrorContainer: Color(0xFFFFDAD6),
      surface: Color(0xFF131314),
      onSurface: Color(0xFFE5E2E2),
      onSurfaceVariant: Color(0xFFC2C6D4),
      outline: Color(0xFF8C919D),
      outlineVariant: Color(0xFF424752),
      shadow: Color(0xFF000000),
      scrim: Color(0xFF000000),
      inverseSurface: Color(0xFFE5E2E2),
      inversePrimary: Color(0xFF005DB7),
      primaryFixed: Color(0xFFD6E3FF),
      onPrimaryFixed: Color(0xFF001B3D),
      primaryFixedDim: Color(0xFFA9C7FF),
      onPrimaryFixedVariant: Color(0xFF00468C),
      secondaryFixed: Color(0xFFCBE6FF),
      onSecondaryFixed: Color(0xFF001E31),
      secondaryFixedDim: Color(0xFF90CDFF),
      onSecondaryFixedVariant: Color(0xFF004B72),
      tertiaryFixed: Color(0xFFCFE5FF),
      onTertiaryFixed: Color(0xFF001D34),
      tertiaryFixedDim: Color(0xFF99CBFF),
      onTertiaryFixedVariant: Color(0xFF004A78),
      surfaceDim: Color(0xFF131314),
      surfaceBright: Color(0xFF393939),
      surfaceContainerLowest: Color(0xFF0E0E0F),
      surfaceContainerLow: Color(0xFF1B1B1C),
      surfaceContainer: Color(0xFF201F20),
      surfaceContainerHigh: Color(0xFF2A2A2A),
      surfaceContainerHighest: Color(0xFF353535),
    );
  }

  ThemeData dark() {
    return theme(darkScheme());
  }

  static ColorScheme darkMediumContrastScheme() {
    return const ColorScheme(
      brightness: Brightness.dark,
      primary: Color(0xFFB0CCFF),
      surfaceTint: Color(0xFFA9C7FF),
      onPrimary: Color(0xFF001634),
      primaryContainer: Color(0xFF5191EE),
      onPrimaryContainer: Color(0xFF000000),
      secondary: Color(0xFF9AD0FF),
      onSecondary: Color(0xFF001829),
      secondaryContainer: Color(0xFF0099E2),
      onSecondaryContainer: Color(0xFF000000),
      tertiary: Color(0xFFA2CFFF),
      onTertiary: Color(0xFF00182B),
      tertiaryContainer: Color(0xFF3F96DE),
      onTertiaryContainer: Color(0xFF000000),
      error: Color(0xFFFFBAB1),
      onError: Color(0xFF370001),
      errorContainer: Color(0xFFFF5449),
      onErrorContainer: Color(0xFF000000),
      surface: Color(0xFF131314),
      onSurface: Color(0xFFFDFAFA),
      onSurfaceVariant: Color(0xFFC6CAD8),
      outline: Color(0xFF9EA3B0),
      outlineVariant: Color(0xFF7E8390),
      shadow: Color(0xFF000000),
      scrim: Color(0xFF000000),
      inverseSurface: Color(0xFFE5E2E2),
      inversePrimary: Color(0xFF00478E),
      primaryFixed: Color(0xFFD6E3FF),
      onPrimaryFixed: Color(0xFF00112A),
      primaryFixedDim: Color(0xFFA9C7FF),
      onPrimaryFixedVariant: Color(0xFF00356E),
      secondaryFixed: Color(0xFFCBE6FF),
      onSecondaryFixed: Color(0xFF001321),
      secondaryFixedDim: Color(0xFF90CDFF),
      onSecondaryFixedVariant: Color(0xFF003A59),
      tertiaryFixed: Color(0xFFCFE5FF),
      onTertiaryFixed: Color(0xFF001223),
      tertiaryFixedDim: Color(0xFF99CBFF),
      onTertiaryFixedVariant: Color(0xFF00395E),
      surfaceDim: Color(0xFF131314),
      surfaceBright: Color(0xFF393939),
      surfaceContainerLowest: Color(0xFF0E0E0F),
      surfaceContainerLow: Color(0xFF1B1B1C),
      surfaceContainer: Color(0xFF201F20),
      surfaceContainerHigh: Color(0xFF2A2A2A),
      surfaceContainerHighest: Color(0xFF353535),
    );
  }

  ThemeData darkMediumContrast() {
    return theme(darkMediumContrastScheme());
  }

  static ColorScheme darkHighContrastScheme() {
    return const ColorScheme(
      brightness: Brightness.dark,
      primary: Color(0xFFFBFAFF),
      surfaceTint: Color(0xFFA9C7FF),
      onPrimary: Color(0xFF000000),
      primaryContainer: Color(0xFFB0CCFF),
      onPrimaryContainer: Color(0xFF000000),
      secondary: Color(0xFFF9FBFF),
      onSecondary: Color(0xFF000000),
      secondaryContainer: Color(0xFF9AD0FF),
      onSecondaryContainer: Color(0xFF000000),
      tertiary: Color(0xFFFAFAFF),
      onTertiary: Color(0xFF000000),
      tertiaryContainer: Color(0xFFA2CFFF),
      onTertiaryContainer: Color(0xFF000000),
      error: Color(0xFFFFF9F9),
      onError: Color(0xFF000000),
      errorContainer: Color(0xFFFFBAB1),
      onErrorContainer: Color(0xFF000000),
      surface: Color(0xFF131314),
      onSurface: Color(0xFFFFFFFF),
      onSurfaceVariant: Color(0xFFFBFAFF),
      outline: Color(0xFFC6CAD8),
      outlineVariant: Color(0xFFC6CAD8),
      shadow: Color(0xFF000000),
      scrim: Color(0xFF000000),
      inverseSurface: Color(0xFFE5E2E2),
      inversePrimary: Color(0xFF002958),
      primaryFixed: Color(0xFFDDE7FF),
      onPrimaryFixed: Color(0xFF000000),
      primaryFixedDim: Color(0xFFB0CCFF),
      onPrimaryFixedVariant: Color(0xFF001634),
      secondaryFixed: Color(0xFFD4E9FF),
      onSecondaryFixed: Color(0xFF000000),
      secondaryFixedDim: Color(0xFF9AD0FF),
      onSecondaryFixedVariant: Color(0xFF001829),
      tertiaryFixed: Color(0xFFD7E9FF),
      onTertiaryFixed: Color(0xFF000000),
      tertiaryFixedDim: Color(0xFFA2CFFF),
      onTertiaryFixedVariant: Color(0xFF00182B),
      surfaceDim: Color(0xFF131314),
      surfaceBright: Color(0xFF393939),
      surfaceContainerLowest: Color(0xFF0E0E0F),
      surfaceContainerLow: Color(0xFF1B1B1C),
      surfaceContainer: Color(0xFF201F20),
      surfaceContainerHigh: Color(0xFF2A2A2A),
      surfaceContainerHighest: Color(0xFF353535),
    );
  }

  ThemeData darkHighContrast() {
    return theme(darkHighContrastScheme());
  }

  ThemeData theme(ColorScheme colorScheme) => ThemeData(
    useMaterial3: true,
    brightness: colorScheme.brightness,
    colorScheme: colorScheme,
    textTheme: textTheme.apply(
      bodyColor: colorScheme.onSurface,
      displayColor: colorScheme.onSurface,
    ),
    scaffoldBackgroundColor: colorScheme.surface,
    canvasColor: colorScheme.surface,
  );

  List<ExtendedColor> get extendedColors => [];
}

class ExtendedColor {
  final Color seed, value;
  final ColorFamily light;
  final ColorFamily lightHighContrast;
  final ColorFamily lightMediumContrast;
  final ColorFamily dark;
  final ColorFamily darkHighContrast;
  final ColorFamily darkMediumContrast;

  const ExtendedColor({
    required this.seed,
    required this.value,
    required this.light,
    required this.lightHighContrast,
    required this.lightMediumContrast,
    required this.dark,
    required this.darkHighContrast,
    required this.darkMediumContrast,
  });
}

class ColorFamily {
  const ColorFamily({
    required this.color,
    required this.onColor,
    required this.colorContainer,
    required this.onColorContainer,
  });

  final Color color;
  final Color onColor;
  final Color colorContainer;
  final Color onColorContainer;
}