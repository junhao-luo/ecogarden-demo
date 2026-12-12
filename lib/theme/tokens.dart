import 'dart:ui' show Color, FontFeature, FontWeight;

import 'package:material_ui/material_ui.dart' show BoxShadow, Offset, TextStyle;

/// Colors from docs/DESIGN.md section 2. Names must stay in sync with it.
abstract final class EcoColors {
  static const background = Color(0xFFF3F1E8);
  static const surface = Color(0xFFFBFAF5);
  static const primary = Color(0xFF7C8F5E);
  static const primaryDark = Color(0xFF4F6141);
  static const primarySoft = Color(0xFFE3E8D6);
  static const text = Color(0xFF3E4436);
  static const textMuted = Color(0xFF8A8F80);
  static const divider = Color(0xFFE6E2D6);
  static const blossom = Color(0xFFF2C4CF);
  static const gold = Color(0xFFD9B04C);
  static const danger = Color(0xFFC26B5A);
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
  static const card = [
    BoxShadow(
      color: Color(0x144F6141),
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
  static const title = TextStyle(
    fontSize: 20,
    fontWeight: FontWeight.w600,
    height: 1.35,
    color: EcoColors.primaryDark,
  );
  static const cardTitle = TextStyle(
    fontSize: 17,
    fontWeight: FontWeight.w600,
    height: 1.4,
    color: EcoColors.text,
  );
  static const body = TextStyle(
    fontSize: 15,
    fontWeight: FontWeight.w400,
    height: 1.5,
    color: EcoColors.text,
  );
  static const caption = TextStyle(
    fontSize: 13,
    fontWeight: FontWeight.w400,
    height: 1.45,
    color: EcoColors.textMuted,
  );

  /// Numbers that change (points, kg, minutes) keep their width.
  static const tabular = [FontFeature.tabularFigures()];
}
