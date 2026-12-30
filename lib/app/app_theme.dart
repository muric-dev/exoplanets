import 'package:material_ui/material_ui.dart';

/// The theme for each brightness, with the colours of `assets/branding/`.
///
/// Orange is the only accent. The light theme uses its darker tone, because
/// the bright one doesn't stand out enough on a light surface.
enum AppTheme {
  light(
    ColorScheme.light(
      primary: Color(0xFFE0602F),
      onPrimary: _navy,
      secondary: Color(0xFF1A2455),
      onSecondary: _ice,
      surface: Color(0xFFF4F6FC),
      onSurface: _navy,
      onSurfaceVariant: Color(0xFF2A3570),
      surfaceContainer: _ice,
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
      onSurfaceVariant: Color(0xBFEAF0FF),
      surfaceContainer: Color(0xFF0E1536),
    ),
  );

  new(this._colors);

  static const _navy = Color(0xFF070B1E);
  static const _ice = Color(0xFFEAF0FF);

  final ColorScheme _colors;

  ThemeData get data => ThemeData(
    colorScheme: _colors,
    appBarTheme: AppBarTheme(
      backgroundColor: _colors.surfaceContainer,
      foregroundColor: _colors.onSurface,
    ),
  );
}
