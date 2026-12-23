import "package:flutter/material.dart";

class MaterialTheme {
  final TextTheme textTheme;

  const MaterialTheme(this.textTheme);

  static ColorScheme lightScheme() {
    return const ColorScheme(
      brightness: Brightness.light,
      primary: Color(0xFF0B64D9),
      surfaceTint: Color(4278214071),
      onPrimary: Color(4294967295),
      primaryContainer: Color(4281300176),
      onPrimaryContainer: Color(4294967295),
      secondary: Color(-16751466),
      onSecondary: Color(4294967295),
      secondaryContainer: Color(4280985843),
      onSecondaryContainer: Color(4278195492),
      tertiary: Color(4278210948),
      onTertiary: Color(4294967295),
      tertiaryContainer: Color(4278351805),
      onTertiaryContainer: Color(4294967295),
      error: Color(4290386458),
      onError: Color(4294967295),
      errorContainer: Color(4294957782),
      onErrorContainer: Color(4282449922),
      surface: Color(0xFFFFFFFF),
      onSurface: Color(4279966492),
      onSurfaceVariant: Color(4282533714),
      outline: Color(4285691779),
      outlineVariant: Color(4290954964),
      shadow: Color(4278190080),
      scrim: Color(4278190080),
      inverseSurface: Color(4281413681),
      inversePrimary: Color(4289316863),
      primaryFixed: Color(4292273151),
      onPrimaryFixed: Color(4278197053),
      primaryFixedDim: Color(4289316863),
      onPrimaryFixedVariant: Color(4278208140),
      secondaryFixed: Color(4291553023),
      onSecondaryFixed: Color(4278197809),
      secondaryFixedDim: Color(4287679999),
      onSecondaryFixedVariant: Color(4278209394),
      tertiaryFixed: Color(4291814911),
      onTertiaryFixed: Color(4278197556),
      tertiaryFixedDim: Color(4288269311),
      onTertiaryFixedVariant: Color(4278209144),
      surfaceDim: Color(4292663769),
      surfaceBright: Color(4294769145),
      surfaceContainerLowest: Color(4294967295),
      surfaceContainerLow: Color(4294374387),
      surfaceContainer: Color(4293979629),
      surfaceContainerHigh: Color(4293584871),
      surfaceContainerHighest: Color(4293255906),
    );
  }

  ThemeData light() {
    return theme(lightScheme());
  }

  static ColorScheme lightMediumContrastScheme() {
    return const ColorScheme(
      brightness: Brightness.light,
      primary: Color(0xFF0B64D9),
      surfaceTint: Color(4278214071),
      onPrimary: Color(4294967295),
      primaryContainer: Color(4281300176),
      onPrimaryContainer: Color(4294967295),
      secondary: Color(4278208364),
      onSecondary: Color(4294967295),
      secondaryContainer: Color(4278221751),
      onSecondaryContainer: Color(4294967295),
      tertiary: Color(4278208114),
      onTertiary: Color(4294967295),
      tertiaryContainer: Color(4278351805),
      onTertiaryContainer: Color(4294967295),
      error: Color(4287365129),
      onError: Color(4294967295),
      errorContainer: Color(4292490286),
      onErrorContainer: Color(4294967295),
      surface: Color(4294769145),
      onSurface: Color(4279966492),
      onSurfaceVariant: Color(4282270542),
      outline: Color(4284112747),
      outlineVariant: Color(4285954951),
      shadow: Color(4278190080),
      scrim: Color(4278190080),
      inverseSurface: Color(4281413681),
      inversePrimary: Color(4289316863),
      primaryFixed: Color(4281234640),
      onPrimaryFixed: Color(4294967295),
      primaryFixedDim: Color(4278213555),
      onPrimaryFixedVariant: Color(4294967295),
      secondaryFixed: Color(4278221751),
      onSecondaryFixed: Color(4294967295),
      secondaryFixedDim: Color(4278215058),
      onSecondaryFixedVariant: Color(4294967295),
      tertiaryFixed: Color(4278942143),
      onTertiaryFixed: Color(4294967295),
      tertiaryFixedDim: Color(4278214810),
      onTertiaryFixedVariant: Color(4294967295),
      surfaceDim: Color(4292663769),
      surfaceBright: Color(4294769145),
      surfaceContainerLowest: Color(4294967295),
      surfaceContainerLow: Color(4294374387),
      surfaceContainer: Color(4293979629),
      surfaceContainerHigh: Color(4293584871),
      surfaceContainerHighest: Color(4293255906),
    );
  }

  ThemeData lightMediumContrast() {
    return theme(lightMediumContrastScheme());
  }

  static ColorScheme lightHighContrastScheme() {
    return const ColorScheme(
      brightness: Brightness.light,
      primary: Color(0xFF0B64D9),
      surfaceTint: Color(4278214071),
      onPrimary: Color(4294967295),
      primaryContainer: Color(4278207109),
      onPrimaryContainer: Color(4294967295),
      secondary: Color(4278199611),
      onSecondary: Color(4294967295),
      secondaryContainer: Color(4278208364),
      onSecondaryContainer: Color(4294967295),
      tertiary: Color(4278199358),
      onTertiary: Color(4294967295),
      tertiaryContainer: Color(4278208114),
      onTertiaryContainer: Color(4294967295),
      error: Color(4283301890),
      onError: Color(4294967295),
      errorContainer: Color(4287365129),
      onErrorContainer: Color(4294967295),
      surface: Color(4294769145),
      onSurface: Color(4278190080),
      onSurfaceVariant: Color(4280230958),
      outline: Color(4282270542),
      outlineVariant: Color(4282270542),
      shadow: Color(4278190080),
      scrim: Color(4278190080),
      inverseSurface: Color(4281413681),
      inversePrimary: Color(4293258495),
      primaryFixed: Color(4278207109),
      onPrimaryFixed: Color(4294967295),
      primaryFixedDim: Color(4278201437),
      onPrimaryFixedVariant: Color(4294967295),
      secondaryFixed: Color(4278208364),
      onSecondaryFixed: Color(4294967295),
      secondaryFixedDim: Color(4278202442),
      onSecondaryFixedVariant: Color(4294967295),
      tertiaryFixed: Color(4278208114),
      onTertiaryFixed: Color(4294967295),
      tertiaryFixedDim: Color(4278202191),
      onTertiaryFixedVariant: Color(4294967295),
      surfaceDim: Color(4292663769),
      surfaceBright: Color(4294769145),
      surfaceContainerLowest: Color(4294967295),
      surfaceContainerLow: Color(4294374387),
      surfaceContainer: Color(4293979629),
      surfaceContainerHigh: Color(4293584871),
      surfaceContainerHighest: Color(4293255906),
    );
  }

  ThemeData lightHighContrast() {
    return theme(lightHighContrastScheme());
  }

  static ColorScheme darkScheme() {
    return const ColorScheme(
      brightness: Brightness.dark,
      primary: Color(0xFF0B64D9),
      surfaceTint: Color(4289316863),
      onPrimary: Color(4278202467),
      primaryContainer: Color(4278213556),
      onPrimaryContainer: Color(4294967295),
      secondary: Color(4287679999),
      onSecondary: Color(4278203216),
      secondaryContainer: Color(4278221751),
      onSecondaryContainer: Color(4294967295),
      tertiary: Color(4288269311),
      onTertiary: Color(4278203221),
      tertiaryContainer: Color(4278218158),
      onTertiaryContainer: Color(4294967295),
      error: Color(4294948011),
      onError: Color(4285071365),
      errorContainer: Color(4287823882),
      onErrorContainer: Color(4294957782),
      surface: Color(4279440148),
      onSurface: Color(4293255906),
      onSurfaceVariant: Color(4290954964),
      outline: Color(4287402397),
      outlineVariant: Color(4282533714),
      shadow: Color(4278190080),
      scrim: Color(4278190080),
      inverseSurface: Color(4293255906),
      inversePrimary: Color(4278214071),
      primaryFixed: Color(4292273151),
      onPrimaryFixed: Color(4278197053),
      primaryFixedDim: Color(4289316863),
      onPrimaryFixedVariant: Color(4278208140),
      secondaryFixed: Color(4291553023),
      onSecondaryFixed: Color(4278197809),
      secondaryFixedDim: Color(4287679999),
      onSecondaryFixedVariant: Color(4278209394),
      tertiaryFixed: Color(4291814911),
      onTertiaryFixed: Color(4278197556),
      tertiaryFixedDim: Color(4288269311),
      onTertiaryFixedVariant: Color(4278209144),
      surfaceDim: Color(4279440148),
      surfaceBright: Color(4281940281),
      surfaceContainerLowest: Color(4279111183),
      surfaceContainerLow: Color(4279966492),
      surfaceContainer: Color(4280295200),
      surfaceContainerHigh: Color(4280953386),
      surfaceContainerHighest: Color(4281677109),
    );
  }

  ThemeData dark() {
    return theme(darkScheme());
  }

  static ColorScheme darkMediumContrastScheme() {
    return const ColorScheme(
      brightness: Brightness.dark,
      primary: Color(4289776895),
      surfaceTint: Color(4289316863),
      onPrimary: Color(4278195764),
      primaryContainer: Color(4283535854),
      onPrimaryContainer: Color(4278190080),
      secondary: Color(4288336127),
      onSecondary: Color(4278196265),
      secondaryContainer: Color(4278229474),
      onSecondaryContainer: Color(4278190080),
      tertiary: Color(4288860159),
      onTertiary: Color(4278196267),
      tertiaryContainer: Color(4282357470),
      onTertiaryContainer: Color(4278190080),
      error: Color(4294949553),
      onError: Color(4281794561),
      errorContainer: Color(4294923337),
      onErrorContainer: Color(4278190080),
      surface: Color(4279440148),
      onSurface: Color(4294834938),
      onSurfaceVariant: Color(4291218136),
      outline: Color(4288586672),
      outlineVariant: Color(4286481296),
      shadow: Color(4278190080),
      scrim: Color(4278190080),
      inverseSurface: Color(4293255906),
      inversePrimary: Color(4278208398),
      primaryFixed: Color(4292273151),
      onPrimaryFixed: Color(4278194474),
      primaryFixedDim: Color(4289316863),
      onPrimaryFixedVariant: Color(4278203758),
      secondaryFixed: Color(4291553023),
      onSecondaryFixed: Color(4278194977),
      secondaryFixedDim: Color(4287679999),
      onSecondaryFixedVariant: Color(4278205017),
      tertiaryFixed: Color(4291814911),
      onTertiaryFixed: Color(4278194723),
      tertiaryFixedDim: Color(4288269311),
      onTertiaryFixedVariant: Color(4278204766),
      surfaceDim: Color(4279440148),
      surfaceBright: Color(4281940281),
      surfaceContainerLowest: Color(4279111183),
      surfaceContainerLow: Color(4279966492),
      surfaceContainer: Color(4280295200),
      surfaceContainerHigh: Color(4280953386),
      surfaceContainerHighest: Color(4281677109),
    );
  }

  ThemeData darkMediumContrast() {
    return theme(darkMediumContrastScheme());
  }

  static ColorScheme darkHighContrastScheme() {
    return const ColorScheme(
      brightness: Brightness.dark,
      primary: Color(4294703871),
      surfaceTint: Color(4289316863),
      onPrimary: Color(4278190080),
      primaryContainer: Color(4289776895),
      onPrimaryContainer: Color(4278190080),
      secondary: Color(4294573055),
      onSecondary: Color(4278190080),
      secondaryContainer: Color(4288336127),
      onSecondaryContainer: Color(4278190080),
      tertiary: Color(4294638335),
      onTertiary: Color(4278190080),
      tertiaryContainer: Color(4288860159),
      onTertiaryContainer: Color(4278190080),
      error: Color(4294965753),
      onError: Color(4278190080),
      errorContainer: Color(4294949553),
      onErrorContainer: Color(4278190080),
      surface: Color(4279440148),
      onSurface: Color(4294967295),
      onSurfaceVariant: Color(4294703871),
      outline: Color(4291218136),
      outlineVariant: Color(4291218136),
      shadow: Color(4278190080),
      scrim: Color(4278190080),
      inverseSurface: Color(4293255906),
      inversePrimary: Color(4278200664),
      primaryFixed: Color(4292732927),
      onPrimaryFixed: Color(4278190080),
      primaryFixedDim: Color(4289776895),
      onPrimaryFixedVariant: Color(4278195764),
      secondaryFixed: Color(4292143615),
      onSecondaryFixed: Color(4278190080),
      secondaryFixedDim: Color(4288336127),
      onSecondaryFixedVariant: Color(4278196265),
      tertiaryFixed: Color(4292340223),
      onTertiaryFixed: Color(4278190080),
      tertiaryFixedDim: Color(4288860159),
      onTertiaryFixedVariant: Color(4278196267),
      surfaceDim: Color(4279440148),
      surfaceBright: Color(4281940281),
      surfaceContainerLowest: Color(4279111183),
      surfaceContainerLow: Color(4279966492),
      surfaceContainer: Color(4280295200),
      surfaceContainerHigh: Color(4280953386),
      surfaceContainerHighest: Color(4281677109),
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
    scaffoldBackgroundColor: colorScheme.background,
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