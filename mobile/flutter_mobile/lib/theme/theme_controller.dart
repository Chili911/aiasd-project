import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'app_theme.dart';

class ThemeController {
  static const String _storageKey = 'weatherly_theme';

  static final ValueNotifier<WeatherlyTheme> selectedTheme =
      ValueNotifier(WeatherlyTheme.midnight);

  static WeatherlyPalette get palette =>
      AppTheme.palettes[selectedTheme.value]!;

  static WeatherlyPalette of(BuildContext context) {
    Theme.of(context);
    return palette;
  }

  static Future<void> initialize() async {
    final prefs = await SharedPreferences.getInstance();
    final savedTheme = prefs.getString(_storageKey);

    selectedTheme.value = WeatherlyTheme.values.firstWhere(
      (theme) => theme.name == savedTheme,
      orElse: () => WeatherlyTheme.midnight,
    );
  }

  static Future<void> changeTheme(WeatherlyTheme theme) async {
    selectedTheme.value = theme;

    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_storageKey, theme.name);
  }
}