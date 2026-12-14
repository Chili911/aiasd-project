import 'package:material_ui/material_ui.dart';

class WeatherArtwork extends StatelessWidget {
  final String condition;
  final bool isDay;
  final double height;

  const WeatherArtwork({
    super.key,
    required this.condition,
    required this.isDay,
    this.height = 240,
  });

  String get assetPath {
    final value = condition.toLowerCase();

    if (value.contains('thunder')) {
      return 'assets/weather/thunderstorm.png';
    }

    if (value.contains('snow') ||
        value.contains('sleet')) {
      return 'assets/weather/snowy.png';
    }

    if (value.contains('rain') ||
        value.contains('drizzle') ||
        value.contains('shower')) {
      return 'assets/weather/rainy.png';
    }

    if (value.contains('cloud') ||
        value.contains('fog') ||
        value.contains('overcast')) {
      return 'assets/weather/cloudy.png';
    }

    return isDay
        ? 'assets/weather/sunny.png'
        : 'assets/weather/clear_night.png';
  }

  @override
  Widget build(BuildContext context) {
    return Image.asset(
      assetPath,
      height: height,
      width: double.infinity,
      fit: BoxFit.contain,
      errorBuilder: (context, error, stackTrace) {
        return SizedBox(
          height: height,
          child: const Center(
            child: Icon(Icons.cloud, size: 80),
          ),
        );
      },
    );
  }
}