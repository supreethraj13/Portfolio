import 'package:flutter/material.dart';

import 'portfolio_tokens.dart';

class AppTheme {
  static ThemeData get lightTheme =>
      _build(PortfolioPalette.light, Brightness.light);
  static ThemeData get darkTheme =>
      _build(PortfolioPalette.dark, Brightness.dark);

  static ThemeData _build(PortfolioPalette palette, Brightness brightness) {
    OutlineInputBorder border(Color color, {double width = 1}) =>
        OutlineInputBorder(
          borderSide: BorderSide(color: color, width: width),
          borderRadius: BorderRadius.circular(8),
        );

    final colorScheme =
        ColorScheme.fromSeed(
          seedColor: palette.ink,
          brightness: brightness,
          dynamicSchemeVariant: DynamicSchemeVariant.monochrome,
        ).copyWith(
          primary: palette.ink,
          onPrimary: palette.bg,
          secondary: palette.inkSoft,
          surface: palette.bg,
          surfaceContainer: palette.surface,
          surfaceContainerHigh: palette.surface,
          onSurface: palette.ink,
          onSurfaceVariant: palette.inkSoft,
          outline: palette.body,
          error: palette.ink,
          onError: palette.bg,
          errorContainer: palette.surface,
          onErrorContainer: palette.ink,
          surfaceTint: Colors.transparent,
        );

    return ThemeData(
      useMaterial3: true,
      colorScheme: colorScheme,
      scaffoldBackgroundColor: palette.bg,
      fontFamily: 'Geist',
      fontFamilyFallback: const ['Arial', 'sans-serif'],
      splashFactory: NoSplash.splashFactory,
      iconTheme: IconThemeData(color: palette.ink),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: palette.surface,
        floatingLabelBehavior: FloatingLabelBehavior.always,
        labelStyle: TextStyle(color: palette.inkSoft),
        floatingLabelStyle: TextStyle(color: palette.ink),
        enabledBorder: border(palette.body),
        border: border(palette.body),
        focusedBorder: border(palette.ink, width: 2),
        errorBorder: border(palette.ink),
        focusedErrorBorder: border(palette.ink, width: 2),
      ),
      snackBarTheme: SnackBarThemeData(
        backgroundColor: palette.ink,
        contentTextStyle: TextStyle(color: palette.bg),
      ),
    );
  }
}
