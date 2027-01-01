import 'package:material_ui/material_ui.dart';

/// The theme for each brightness, with the colours of `assets/branding/` and
/// the font of the phone.
///
/// Orange is the only accent, and it marks what the user is looking for. The
/// light theme uses a darker tone, because the bright one is hard to read in
/// small text on white.
enum AppTheme {
  light(
    ColorScheme.light(
      primary: Color(0xFFB23F12),
      secondary: Color(0xFF1A2455),
      onSecondary: _ice,
      onSurface: _navy,
      onSurfaceVariant: Color(0xFF59607A),
      outlineVariant: Color(0xFFD3D8E6),
    ),
  ),
  dark(
    ColorScheme.dark(
      primary: Color(0xFFFF7A3D),
      onPrimary: _navy,
      secondary: Color(0xFFFFD596),
      onSecondary: _navy,
      surface: _navy,
      onSurface: _ice,
      onSurfaceVariant: Color(0xFFA3ABC6),
      outlineVariant: Color(0xFF232B4D),
    ),
  );

  new(this._colors);

  static const _navy = Color(0xFF070B1E);
  static const _ice = Color(0xFFEAF0FF);

  final ColorScheme _colors;

  ThemeData get data => ThemeData(
    colorScheme: _colors,
    textTheme: TextTheme(
      titleLarge: _text(size: 17, weight: FontWeight.w600),
      titleMedium: _text(size: 17, weight: FontWeight.w600),
      bodyLarge: _text(size: 17),
      bodyMedium: _text(size: 15, color: _colors.onSurfaceVariant),
      bodySmall: _text(size: 13, color: _colors.onSurfaceVariant),
    ),
    appBarTheme: AppBarTheme(
      backgroundColor: _colors.surface,
      foregroundColor: _colors.onSurface,
      scrolledUnderElevation: 0,
    ),
    dividerTheme: DividerThemeData(
      color: _colors.outlineVariant,
      thickness: 0.5,
      space: 0.5,
      indent: 16,
    ),
  );

  /// The sizes are those of iOS: 17 for what matters, 15 and 13 for the rest.
  TextStyle _text({
    required double size,
    FontWeight weight = FontWeight.w400,
    Color? color,
  }) {
    return TextStyle(
      fontSize: size,
      fontWeight: weight,
      height: 1.3,
      letterSpacing: 0,
      color: color ?? _colors.onSurface,
    );
  }
}
