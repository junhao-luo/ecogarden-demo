import 'dart:ui' show Brightness, Color, FontFeature, FontWeight;

import 'package:material_ui/material_ui.dart' show BoxShadow, Offset, TextStyle;

/// One full set of colors. [light] is docs/DESIGN.md section 2;
/// [dark] is the 深色模式 section appended to DESIGN.md.
class EcoPalette {
  const EcoPalette({
    required this.brightness,
    required this.background,
    required this.surface,
    required this.primary,
    required this.onPrimary,
    required this.primaryDark,
    required this.primarySoft,
    required this.text,
    required this.textMuted,
    required this.divider,
    required this.blossom,
    required this.gold,
    required this.danger,
    required this.heart,
    required this.heroStart,
    required this.heroEnd,
    required this.glass,
    required this.frameBorder,
    required this.shadow,
  });

  final Brightness brightness;
  final Color background, surface, primary, onPrimary, primaryDark,
      primarySoft, text, textMuted, divider, blossom, gold, danger, heart,
      heroStart, heroEnd, glass, frameBorder, shadow;

  static const light = EcoPalette(
    brightness: Brightness.light,
    background: Color(0xFFF3F1E8),
    surface: Color(0xFFFBFAF5),
    primary: Color(0xFF7C8F5E),
    onPrimary: Color(0xFFFFFFFF),
    primaryDark: Color(0xFF4F6141),
    primarySoft: Color(0xFFE3E8D6),
    text: Color(0xFF3E4436),
    textMuted: Color(0xFF8A8F80),
    divider: Color(0xFFE6E2D6),
    blossom: Color(0xFFF2C4CF),
    gold: Color(0xFFD9B04C),
    danger: Color(0xFFC26B5A),
    heart: Color(0xFFE0668A),
    heroStart: Color(0xFFEDEBD4),
    heroEnd: Color(0xFFDBE0BF),
    glass: Color(0x8FFFFFFF),
    frameBorder: Color(0xFFE9E5D8),
    shadow: Color(0xFF4F6141),
  );

  static const dark = EcoPalette(
    brightness: Brightness.dark,
    background: Color(0xFF161913),
    surface: Color(0xFF21251D),
    primary: Color(0xFFA3B784),
    onPrimary: Color(0xFF1A2112),
    primaryDark: Color(0xFFD5DFC3),
    primarySoft: Color(0xFF323C28),
    text: Color(0xFFE7E9E0),
    textMuted: Color(0xFFA0A596),
    divider: Color(0xFF363C2F),
    blossom: Color(0xFFC78F9C),
    gold: Color(0xFFE3C16A),
    danger: Color(0xFFE59684),
    heart: Color(0xFFF08AA6),
    heroStart: Color(0xFF2B3122),
    heroEnd: Color(0xFF39432C),
    glass: Color(0x1FFFFFFF),
    frameBorder: Color(0xFF3A4033),
    shadow: Color(0xFF000000),
  );
}

/// The active palette. Read through these getters so a theme switch
/// reaches every widget (the app rebuilds the whole tree on a switch).
abstract final class EcoColors {
  static EcoPalette _p = EcoPalette.light;

  static EcoPalette get palette => _p;
  static bool get isDark => _p.brightness == Brightness.dark;
  static void use({required bool dark}) =>
      _p = dark ? EcoPalette.dark : EcoPalette.light;

  static Color get background => _p.background;
  static Color get surface => _p.surface;
  static Color get primary => _p.primary;
  static Color get onPrimary => _p.onPrimary;
  static Color get primaryDark => _p.primaryDark;
  static Color get primarySoft => _p.primarySoft;
  static Color get text => _p.text;
  static Color get textMuted => _p.textMuted;
  static Color get divider => _p.divider;
  static Color get blossom => _p.blossom;
  static Color get gold => _p.gold;
  static Color get danger => _p.danger;
  static Color get heart => _p.heart;
  static Color get heroStart => _p.heroStart;
  static Color get heroEnd => _p.heroEnd;
  static Color get glass => _p.glass;
  static Color get frameBorder => _p.frameBorder;

  /// Shadow tint at [alpha] (0-1).
  static Color shadow(double alpha) =>
      _p.shadow.withValues(alpha: isDark ? alpha * 3 : alpha);
}

abstract final class EcoRadii {
  static const double chip = 12;
  static const double card = 20;
  static const double button = 26;
  static const double phone = 44;
}

abstract final class EcoSpacing {
  static const double xs = 4;
  static const double sm = 8;
  static const double md = 12;
  static const double lg = 16;
  static const double xl = 24;
  static const double xxl = 32;
}

abstract final class EcoShadows {
  /// `0 4 16 rgba(79,97,65,0.08)` from DESIGN.md section 4.
  static List<BoxShadow> get card => [
    BoxShadow(
      color: EcoColors.shadow(0.08),
      offset: Offset(0, 4),
      blurRadius: 16,
    ),
  ];
}

/// Font family names. The actual font files come from google_fonts.
abstract final class EcoFonts {
  static const sans = 'Noto Sans TC';
  static const serif = 'Noto Serif';
}

/// Type scale from DESIGN.md section 3. Family is applied by the theme.
abstract final class EcoText {
  static TextStyle get title => TextStyle(
    fontSize: 20,
    fontWeight: FontWeight.w600,
    height: 1.35,
    color: EcoColors.primaryDark,
  );
  static TextStyle get cardTitle => TextStyle(
    fontSize: 17,
    fontWeight: FontWeight.w600,
    height: 1.4,
    color: EcoColors.text,
  );
  static TextStyle get body => TextStyle(
    fontSize: 15,
    fontWeight: FontWeight.w400,
    height: 1.5,
    color: EcoColors.text,
  );
  static TextStyle get caption => TextStyle(
    fontSize: 13,
    fontWeight: FontWeight.w400,
    height: 1.45,
    color: EcoColors.textMuted,
  );

  /// Numbers that change (points, kg, minutes) keep their width.
  static const tabular = [FontFeature.tabularFigures()];
}
