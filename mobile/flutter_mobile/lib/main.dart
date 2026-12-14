import 'package:material_ui/material_ui.dart';

import 'screens/privacy_gate.dart';
import 'services/location_service.dart';
import 'theme/app_theme.dart';
import 'theme/theme_controller.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  await LocationService.initialize();
  await ThemeController.initialize();

  runApp(const WeatherlyApp());
}

class WeatherlyApp extends StatelessWidget {
  const WeatherlyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<WeatherlyTheme>(
      valueListenable: ThemeController.selectedTheme,
      builder: (context, selectedTheme, child) {
        return MaterialApp(
          title: 'Weatherly',
          debugShowCheckedModeBanner: false,
          theme: AppTheme.buildTheme(selectedTheme),
          home: const PrivacyGate(),
        );
      },
    );
  }
}
