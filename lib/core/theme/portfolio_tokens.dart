import 'package:flutter/material.dart';

/// Flutter renders on a canvas, so these values mirror web/design_tokens.css.
class PortfolioTokens {
  const PortfolioTokens._();

  static const double tablet = 810;
  static const double desktop = 1200;
  static const double maxWidth = 1400;
  static const double tight = 10;
  static const double related = 20;
  static const double group = 40;
  static const double subgroup = 50;
  static const double tapTarget = 44;

  static double gutter(double width) => _at(width, 15, 20, 30);
  static double sectionSpace(double width) => _at(width, 80, 96, 120);

  static double _at(double width, double phone, double medium, double wide) {
    if (width >= desktop) return wide;
    if (width >= tablet) return medium;
    return phone;
  }

  static TextStyle hero(double width) =>
      _type(_at(width, 34, 42, 51), 1.03, -.043, FontWeight.w600);
  static TextStyle heading(double width) =>
      _type(_at(width, 28, 34, 40), 1.03, -.055, FontWeight.w600);
  static TextStyle intro(double width) =>
      _type(_at(width, 22, 26, 32), 1.14, -.031, FontWeight.w500);
  static TextStyle smallHeading(double width) =>
      _type(_at(width, 14, 16, 18), 1.3, -.022, FontWeight.w500);
  static TextStyle body(double width) =>
      _type(_at(width, 14, 15, 16), 1.41, -.0125, FontWeight.w500);

  static TextStyle _type(
    double size,
    double height,
    double tracking,
    FontWeight weight,
  ) => TextStyle(
    fontSize: size,
    height: height,
    letterSpacing: size * tracking,
    fontWeight: weight,
  );
}

class PortfolioPalette {
  const PortfolioPalette({
    required this.bg,
    required this.ink,
    required this.inkSoft,
    required this.body,
    required this.muted,
    required this.secondary,
    required this.surface,
    required this.border,
  });

  final Color bg;
  final Color ink;
  final Color inkSoft;
  final Color body;
  final Color muted;
  final Color secondary;
  final Color surface;
  final Color border;

  static const darkPhoneBezel = Color(0xFF2A2A2A);

  static PortfolioPalette of(BuildContext context) =>
      Theme.of(context).brightness == Brightness.dark ? dark : light;

  static const light = PortfolioPalette(
    bg: Color(0xFFFFFFFF),
    ink: Color(0xFF090909),
    inkSoft: Color(0xFF4A4A4A),
    body: Color(0xFF666666),
    muted: Color(0xFF999999),
    secondary: Color(0xFFE0E0E0),
    surface: Color(0xFFF7F7F7),
    border: Color(0xFFD2D2D2),
  );
  static const dark = PortfolioPalette(
    bg: Color(0xFF090909),
    ink: Color(0xFFF7F7F7),
    inkSoft: Color(0xFFC7C7C7),
    body: Color(0xFFAAAAAA),
    muted: Color(0xFF888888),
    secondary: Color(0xFF303030),
    surface: Color(0xFF181818),
    border: Color(0xFF4A4A4A),
  );
}
