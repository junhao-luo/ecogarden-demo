import 'package:google_fonts/google_fonts.dart';
import 'package:material_ui/material_ui.dart';

import 'tokens.dart';

/// ThemeData built from the active EcoGarden palette (light or dark).
///
/// [useGoogleFonts] is false in widget tests, which have no network.
ThemeData buildEcoTheme({bool useGoogleFonts = true}) {
  final scheme = ColorScheme(
    brightness: EcoColors.palette.brightness,
    primary: EcoColors.primary,
    onPrimary: EcoColors.onPrimary,
    primaryContainer: EcoColors.primarySoft,
    onPrimaryContainer: EcoColors.primaryDark,
    secondary: EcoColors.primaryDark,
    onSecondary: EcoColors.onPrimary,
    tertiary: EcoColors.gold,
    onTertiary: EcoColors.text,
    error: EcoColors.danger,
    onError: EcoColors.onPrimary,
    surface: EcoColors.surface,
    onSurface: EcoColors.text,
    onSurfaceVariant: EcoColors.textMuted,
    outline: EcoColors.divider,
    outlineVariant: EcoColors.divider,
  );

  final base = TextTheme(
    titleLarge: EcoText.title,
    titleMedium: EcoText.cardTitle,
    bodyLarge: EcoText.body,
    bodyMedium: EcoText.body,
    bodySmall: EcoText.caption,
    labelLarge: EcoText.body.copyWith(fontWeight: FontWeight.w600),
  );
  final textTheme =
      useGoogleFonts ? GoogleFonts.notoSansTcTextTheme(base) : base;

  return ThemeData(
    useMaterial3: true,
    colorScheme: scheme,
    scaffoldBackgroundColor: EcoColors.surface,
    textTheme: textTheme,
    fontFamily: useGoogleFonts ? GoogleFonts.notoSansTc().fontFamily : null,
    dividerColor: EcoColors.divider,
    splashFactory: InkSparkle.splashFactory,
    appBarTheme: AppBarTheme(
      backgroundColor: EcoColors.surface,
      foregroundColor: EcoColors.primaryDark,
      elevation: 0,
      centerTitle: true,
    ),
  );
}

/// Style for the `EcoGarden` wordmark: Noto Serif 26/500.
TextStyle ecoWordmarkStyle({bool useGoogleFonts = true}) {
  final style = TextStyle(
    fontSize: 26,
    fontWeight: FontWeight.w500,
    color: EcoColors.primaryDark,
    letterSpacing: 0.2,
  );
  return useGoogleFonts ? GoogleFonts.notoSerif(textStyle: style) : style;
}

/// Tells widgets below the router whether Google Fonts may load
/// (false in widget tests, which have no network).
class EcoFontSwitch extends InheritedWidget {
  const EcoFontSwitch({super.key, required this.useGoogleFonts, required super.child});

  final bool useGoogleFonts;

  static bool of(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<EcoFontSwitch>()?.useGoogleFonts ??
      true;

  @override
  bool updateShouldNotify(EcoFontSwitch oldWidget) =>
      oldWidget.useGoogleFonts != useGoogleFonts;
}
