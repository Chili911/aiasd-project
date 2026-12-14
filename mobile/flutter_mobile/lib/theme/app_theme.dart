import 'package:material_ui/material_ui.dart';

enum WeatherlyTheme {
  midnight,
  lavender,
  ocean,
  sunset,
  forest,
  blossom,
}

class WeatherlyPalette {
  final String name;
  final Color background;
  final Color secondaryBackground;
  final Color accent;
  final Color text;
  final bool isDark;

  const WeatherlyPalette({
    required this.name,
    required this.background,
    required this.secondaryBackground,
    required this.accent,
    required this.text,
    required this.isDark,
  });

  LinearGradient get gradient => LinearGradient(
    begin: Alignment.topCenter,
    end: Alignment.bottomCenter,
    colors: [background, secondaryBackground],
  );

  Color get glassColor => isDark
      ? Colors.white.withValues(alpha: 0.10)
      : Colors.white.withValues(alpha: 0.55);
}

class AppTheme {
  // Keep existing screens compatible during redesign.
  static const Color primary = Color(0xFF7C3AED);
  static const Color secondary = Color(0xFFA78BFA);
  static const Color background = Color(0xFFF5F3FF);
  static const Color textColor = Color(0xFF1F2937);

  static const palettes = {

    WeatherlyTheme.midnight: WeatherlyPalette(
  name: 'Midnight Dream',
  background: Color(0xFF17172F),
  secondaryBackground: Color(0xFF38345D),
  accent: Color(0xFFB995FF),
  text: Color(0xFFF4EFFF),
  isDark: true, 
  ),

    WeatherlyTheme.lavender: WeatherlyPalette(
      name: 'Lavender Sky',
      background: Color(0xFFEDE5FF),
      secondaryBackground: Color(0xFFC9B5F2),
      accent: Color(0xFF7653BC),
      text: Color(0xFF49336F),
      isDark: false,
    ),
    WeatherlyTheme.ocean: WeatherlyPalette(
      name: 'Ocean Breeze',
      background: Color(0xFF092D48),
      secondaryBackground: Color(0xFF175D82),
      accent: Color(0xFF55B8D4),
      text: Color(0xFFD9F7FF),
      isDark: true,
    ),
    WeatherlyTheme.sunset: WeatherlyPalette(
      name: 'Peach Sunset',
      background: Color(0xFF50283E),
      secondaryBackground: Color(0xFF914B60),
      accent: Color(0xFFF5A77F),
      text: Color(0xFFFFE5C5),
      isDark: true,
    ),
    WeatherlyTheme.forest: WeatherlyPalette(
      name: 'Forest Mist',
      background: Color(0xFF142F29),
      secondaryBackground: Color(0xFF386653),
      accent: Color(0xFF91B99C),
      text: Color(0xFFE1F1D9),
      isDark: true,
    ),
    WeatherlyTheme.blossom: WeatherlyPalette(
      name: 'Pink Blossom',
      background: Color(0xFFFDEBF3),
      secondaryBackground: Color(0xFFF1BBD5),
      accent: Color(0xFFB65387),
      text: Color(0xFF753056),
      isDark: false,
    ),
  };

  static ThemeData get lightTheme =>
      buildTheme(WeatherlyTheme.lavender);

  static ThemeData buildTheme(WeatherlyTheme selected) {
    final palette = palettes[selected]!;

    return ThemeData(
      useMaterial3: true,
      brightness: palette.isDark
          ? Brightness.dark
          : Brightness.light,
      scaffoldBackgroundColor: palette.background,
      colorScheme: ColorScheme.fromSeed(
        seedColor: palette.accent,
        brightness: palette.isDark
            ? Brightness.dark
            : Brightness.light,
      ),
      appBarTheme: AppBarTheme(
        backgroundColor: Colors.transparent,
        foregroundColor: palette.text,
        elevation: 0,
        centerTitle: true,
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: palette.accent,
          foregroundColor: palette.isDark
              ? palette.background
              : Colors.white,
          minimumSize: const Size(double.infinity, 52),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(20),
          ),
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: palette.glassColor,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(20),
          borderSide: BorderSide.none,
        ),
      ),
      navigationBarTheme: NavigationBarThemeData(
        backgroundColor: palette.background,
        indicatorColor: palette.accent.withValues(alpha: 0.25),
        elevation: 0,
      ),
      textTheme: const TextTheme().apply(
        bodyColor: palette.text,
        displayColor: palette.text,
      ),
    );
  }
}