import 'package:flutter/material.dart';

class AppTheme {
  static const Color _primaryLight = Color(0xFF115E54);
  static const Color _secondaryLight = Color(0xFFD4AF37);
  static const Color _surfaceLight = Color(0xFFFAF8F5);
  static const Color _cardLight = Color(0xFFFFFFFF);
  static const Color _textLight = Color(0xFF1A2A2A);
  static const Color _subtextLight = Color(0xFF5A6B6B);

  static const Color _primaryDark = Color(0xFF2DD4BF);
  static const Color _secondaryDark = Color(0xFFF59E0B);
  static const Color _surfaceDark = Color(0xFF090D16);
  static const Color _cardDark = Color(0xFF131B2E);
  static const Color _textDark = Color(0xFFF1F5F9);
  static const Color _subtextDark = Color(0xFF94A3B8);

  static const Color _footerBg = Color(0xFF0A3D3E);
  static const String _fontFamily = 'Cairo';

  static Color get footerBackground => _footerBg;

  static ThemeData get lightTheme => _buildTheme(
        scheme: ColorScheme.light(
          primary: _primaryLight,
          secondary: _secondaryLight,
          surface: _surfaceLight,
          onPrimary: Colors.white,
          onSecondary: Colors.white,
          onSurface: _textLight,
          onSurfaceVariant: _subtextLight,
          surfaceContainerHighest: const Color(0xFFF0EBE4),
          outline: _primaryLight.withValues(alpha: 0.12),
          error: const Color(0xFFDC2626),
        ),
        cardColor: _cardLight,
        appBarBg: _primaryLight,
        appBarFg: Colors.white,
        shadowColor: _primaryLight.withValues(alpha: 0.06),
        inactiveThumb: const Color(0xFFCBD5D5),
        inactiveTrack: const Color(0xFFE8EDED),
      );

  static ThemeData get darkTheme => _buildTheme(
        scheme: ColorScheme.dark(
          primary: _primaryDark,
          secondary: _secondaryDark,
          surface: _surfaceDark,
          onPrimary: const Color(0xFF003330),
          onSecondary: Colors.black,
          onSurface: _textDark,
          onSurfaceVariant: _subtextDark,
          surfaceContainerHighest: const Color(0xFF1E293B),
          outline: _primaryDark.withValues(alpha: 0.12),
          error: const Color(0xFFF87171),
        ),
        cardColor: _cardDark,
        appBarBg: _cardDark,
        appBarFg: _textDark,
        shadowColor: Colors.black.withValues(alpha: 0.4),
        inactiveThumb: const Color(0xFF475569),
        inactiveTrack: const Color(0xFF1E293B),
      );

  static ThemeData _buildTheme({
    required ColorScheme scheme,
    required Color cardColor,
    required Color appBarBg,
    required Color appBarFg,
    required Color shadowColor,
    required Color inactiveThumb,
    required Color inactiveTrack,
  }) {
    return ThemeData(
      useMaterial3: true,
      brightness: scheme.brightness,
      fontFamily: _fontFamily,
      colorScheme: scheme,
      scaffoldBackgroundColor: scheme.surface,
      cardColor: cardColor,
      textTheme: _buildTextTheme(scheme.brightness),
      appBarTheme: AppBarTheme(
        backgroundColor: appBarBg,
        foregroundColor: appBarFg,
        elevation: 0,
        centerTitle: true,
        surfaceTintColor: Colors.transparent,
        titleTextStyle: TextStyle(
          fontFamily: _fontFamily,
          fontSize: 22,
          fontWeight: FontWeight.w700,
          color: appBarFg,
          letterSpacing: -0.3,
        ),
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: scheme.primary,
          foregroundColor: scheme.onPrimary,
          padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 16),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
          elevation: 0,
        ),
      ),
      cardTheme: CardThemeData(
        color: cardColor,
        elevation: 0,
        shadowColor: shadowColor,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(28)),
      ),
      switchTheme: _buildSwitchTheme(scheme.primary, inactiveThumb, inactiveTrack),
      dividerTheme: DividerThemeData(color: scheme.primary.withValues(alpha: 0.08), thickness: 1, space: 32),
    );
  }

  static SwitchThemeData _buildSwitchTheme(Color primary, Color inactiveThumb, Color inactiveTrack) {
    return SwitchThemeData(
      thumbColor: WidgetStateProperty.resolveWith(
        (s) => s.contains(WidgetState.selected) ? primary : inactiveThumb,
      ),
      trackColor: WidgetStateProperty.resolveWith(
        (s) => s.contains(WidgetState.selected) ? primary.withValues(alpha: 0.25) : inactiveTrack,
      ),
      trackOutlineColor: WidgetStateProperty.all(Colors.transparent),
    );
  }

  static TextTheme _buildTextTheme(Brightness brightness) {
    final color = brightness == Brightness.light ? _textLight : _textDark;
    final sub = brightness == Brightness.light ? _subtextLight : _subtextDark;
    return TextTheme(
      displayLarge: TextStyle(fontFamily: _fontFamily, fontSize: 36, fontWeight: FontWeight.w800, color: color, letterSpacing: -0.5, height: 1.2),
      headlineMedium: TextStyle(fontFamily: _fontFamily, fontSize: 26, fontWeight: FontWeight.w700, color: color, letterSpacing: -0.3, height: 1.3),
      titleLarge: TextStyle(fontFamily: _fontFamily, fontSize: 22, fontWeight: FontWeight.w700, color: color, letterSpacing: -0.2),
      titleMedium: TextStyle(fontFamily: _fontFamily, fontSize: 18, fontWeight: FontWeight.w600, color: color),
      bodyLarge: TextStyle(fontFamily: _fontFamily, fontSize: 18, fontWeight: FontWeight.w400, color: color, height: 1.7),
      bodyMedium: TextStyle(fontFamily: _fontFamily, fontSize: 16, fontWeight: FontWeight.w400, color: color, height: 1.5),
      bodySmall: TextStyle(fontFamily: _fontFamily, fontSize: 13, fontWeight: FontWeight.w400, color: sub, height: 1.4),
      labelLarge: TextStyle(fontFamily: _fontFamily, fontSize: 16, fontWeight: FontWeight.w600, color: color),
      labelSmall: TextStyle(fontFamily: _fontFamily, fontSize: 12, fontWeight: FontWeight.w500, color: sub, letterSpacing: 0.3),
    );
  }
}
