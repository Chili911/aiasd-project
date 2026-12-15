import 'package:material_ui/material_ui.dart';

import '../services/api_service.dart';
import '../services/location_service.dart';
import '../theme/theme_controller.dart';
import '../widgets/glass_card.dart';
import '../widgets/weather_background.dart';
import '../widgets/weather_artwork.dart';
import 'location_search_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  dynamic weather;
  bool loading = false;
  bool showHourly = true;
  String error = '';
  int requestId = 0;

  @override
  void initState() {
    super.initState();
    LocationService.selectedLocation.addListener(loadWeather);

    if (LocationService.currentLocation != null) {
      loadWeather();
    }
  }

  Future<void> chooseLocation() async {
    await Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => const LocationSearchScreen()),
    );
  }

  Future<void> loadWeather() async {
    final location = LocationService.currentLocation;
    final id = ++requestId;

    if (location == null) {
      setState(() {
        weather = null;
        loading = false;
        error = '';
      });
      return;
    }

    setState(() {
      loading = true;
      error = '';
      weather = null;
    });

    try {
      final query = Uri(
        queryParameters: {
          'city': location['city'].toString(),
          'latitude': location['latitude'].toString(),
          'longitude': location['longitude'].toString(),
          'country': location['country']?.toString() ?? '',
        },
      ).query;

      final data = await ApiService.get('/api/weather?$query');

      if (!mounted || id != requestId) return;

      setState(() {
        weather = data;
      });
    } catch (_) {
      if (!mounted || id != requestId) return;

      setState(() {
        error = 'Unable to load weather. Please try again.';
      });
    } finally {
      if (mounted && id == requestId) {
        setState(() => loading = false);
      }
    }
  }

  String temperature(dynamic value) {
    if (value is num) {
      return '${value.round()}\u00B0';
    }
    return '--';
  }

  IconData weatherIcon(String condition, {bool isDay = true}) {
    final value = condition.toLowerCase();

    if (value.contains('thunder')) return Icons.thunderstorm;
    if (value.contains('snow')) return Icons.ac_unit;

    if (value.contains('rain') ||
        value.contains('drizzle') ||
        value.contains('shower')) {
      return Icons.water_drop;
    }

    if (value.contains('cloud')) return Icons.cloud;
    if (value.contains('fog')) return Icons.foggy;

    return isDay ? Icons.wb_sunny_rounded : Icons.nightlight_round;
  }

  String dayLabel(dynamic value) {
    final date = DateTime.tryParse(value.toString());

    if (date == null) return '--';

    const days = ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'];

    return days[date.weekday - 1];
  }

  String hourLabel(dynamic value) {
    final time = DateTime.tryParse(value.toString());

    if (time == null) return '--';

    return '${time.hour.toString().padLeft(2, '0')}:00';
  }

  Widget forecastTab(String label, bool hourly) {
    final palette = ThemeController.of(context);
    final selected = showHourly == hourly;

    return Expanded(
      child: GestureDetector(
        onTap: () {
          setState(() => showHourly = hourly);
        },
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          padding: const EdgeInsets.symmetric(vertical: 12),
          decoration: BoxDecoration(
            color: selected
                ? palette.accent.withValues(alpha: 0.22)
                : Colors.transparent,
            borderRadius: BorderRadius.circular(20),
            border: Border.all(
              color: selected
                  ? palette.accent.withValues(alpha: 0.5)
                  : Colors.transparent,
            ),
          ),
          child: Text(
            label,
            textAlign: TextAlign.center,
            style: TextStyle(
              color: palette.text,
              fontWeight: selected ? FontWeight.bold : FontWeight.normal,
            ),
          ),
        ),
      ),
    );
  }

  Widget forecastCard(Map item, int index) {
    final palette = ThemeController.of(context);
    final condition = item['condition']?.toString() ?? '';
    final isDay = item['is_day'] != 0 && item['is_day'] != false;

    return SizedBox(
      width: 74,
      child: GlassCard(
        radius: 36,
        glowing: index == 0,
        padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 14),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              showHourly ? hourLabel(item['time']) : dayLabel(item['date']),
              style: TextStyle(color: palette.text, fontSize: 12),
            ),
            Icon(
              weatherIcon(condition, isDay: isDay),
              color: palette.accent,
              size: 28,
            ),
            Text(
              temperature(
                showHourly ? item['temperature'] : item['max_temperature'],
              ),
              style: TextStyle(
                color: palette.text,
                fontSize: 20,
                fontWeight: FontWeight.w600,
              ),
            ),
            Text(
              showHourly
                  ? '${item['rain_probability'] ?? '--'}%'
                  : temperature(item['min_temperature']),
              style: TextStyle(
                color: palette.text.withValues(alpha: 0.65),
                fontSize: 11,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget weatherDetail(IconData icon, String label, String value) {
    final palette = ThemeController.of(context);

    return Expanded(
      child: Column(
        children: [
          Icon(icon, color: palette.accent, size: 25),
          const SizedBox(height: 8),
          Text(
            value,
            style: TextStyle(
              color: palette.text,
              fontSize: 15,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            label,
            style: TextStyle(
              color: palette.text.withValues(alpha: 0.65),
              fontSize: 11,
            ),
          ),
        ],
      ),
    );
  }

  @override
  void dispose() {
    LocationService.selectedLocation.removeListener(loadWeather);
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final palette = ThemeController.of(context);
    final location = LocationService.currentLocation;
    final current = weather is Map ? weather['current'] : null;
    final today = weather is Map ? weather['today'] : null;

    final hourly = weather is Map && weather['hourly'] is List
        ? weather['hourly'] as List
        : [];

    final weekly = weather is Map && weather['forecast'] is List
        ? weather['forecast'] as List
        : [];

    final forecasts = (showHourly ? hourly : weekly).whereType<Map>().toList();

    return Scaffold(
      body: WeatherBackground(
        child: SafeArea(
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 480),
              child: ListView(
                padding: const EdgeInsets.fromLTRB(18, 8, 18, 24),
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      IconButton(
                        tooltip: 'Choose location',
                        onPressed: chooseLocation,
                        icon: Icon(
                          Icons.location_on_outlined,
                          color: palette.accent,
                        ),
                      ),
                      Text(
                        'Weatherly',
                        style: TextStyle(
                          color: palette.text,
                          fontSize: 19,
                          fontWeight: FontWeight.w500,
                          letterSpacing: 2,
                        ),
                      ),
                      IconButton(
                        tooltip: 'Refresh weather',
                        onPressed: loading || location == null
                            ? null
                            : loadWeather,
                        icon: Icon(Icons.refresh, color: palette.accent),
                      ),
                    ],
                  ),

                  const SizedBox(height: 12),

                  if (location == null)
                    GlassCard(
                      child: Column(
                        children: [
                          const WeatherArtwork(
                            condition: 'Clear sky',
                            isDay: false,
                            height: 240,
                          ),
                          const Text(
                            'Discover your weather',
                            style: TextStyle(fontSize: 24),
                          ),
                          const SizedBox(height: 16),
                          ElevatedButton(
                            onPressed: chooseLocation,
                            child: const Text('Choose location'),
                          ),
                        ],
                      ),
                    ),

                  if (loading)
                    const Padding(
                      padding: EdgeInsets.all(60),
                      child: Center(child: CircularProgressIndicator()),
                    ),

                  if (error.isNotEmpty)
                    GlassCard(
                      child: Column(
                        children: [
                          Text(error),
                          const SizedBox(height: 12),
                          ElevatedButton(
                            onPressed: loadWeather,
                            child: const Text('Try again'),
                          ),
                        ],
                      ),
                    ),

                  if (current is Map) ...[
                    if (weather['stale'] == true) ...[
                      GlassCard(
                        child: Text(
                          'Live weather is temporarily unavailable. '
                          'Showing previously saved weather data.',
                          textAlign: TextAlign.center,
                          style: TextStyle(color: palette.text),
                        ),
                      ),
                      const SizedBox(height: 12),
                    ],
                    GestureDetector(
                      onTap: chooseLocation,
                      child: Column(
                        children: [
                          Text(
                            '${weather['city'] ?? location?['city'] ?? ''}',
                            textAlign: TextAlign.center,
                            style: TextStyle(
                              color: palette.text,
                              fontSize: 30,
                              fontWeight: FontWeight.w400,
                            ),
                          ),
                          Text(
                            '${weather['country'] ?? ''}',
                            style: TextStyle(
                              color: palette.text.withValues(alpha: 0.65),
                              fontSize: 13,
                            ),
                          ),
                        ],
                      ),
                    ),

                    Text(
                      temperature(current['temperature']),
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        color: palette.text,
                        fontSize: 88,
                        height: 1.1,
                        fontWeight: FontWeight.w200,
                      ),
                    ),

                    Text(
                      '${current['condition'] ?? ''}',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        color: palette.text.withValues(alpha: 0.8),
                        fontSize: 17,
                      ),
                    ),

                    const SizedBox(height: 6),

                    if (today is Map)
                      Text(
                        'H: ${temperature(today['max_temperature'])}'
                        '    L: ${temperature(today['min_temperature'])}',
                        textAlign: TextAlign.center,
                        style: TextStyle(color: palette.text, fontSize: 15),
                      ),

                    WeatherArtwork(
                      condition: '${current['condition'] ?? ''}',
                      isDay:
                          current['is_day'] == 1 || current['is_day'] == true,
                      height: 260,
                    ),

                    GlassCard(
                      radius: 30,
                      padding: const EdgeInsets.all(14),
                      child: Column(
                        children: [
                          Row(
                            children: [
                              forecastTab('Hourly Forecast', true),
                              forecastTab(
                                weekly.length >= 7
                                    ? 'Weekly Forecast'
                                    : 'Daily Forecast',
                                false,
                              ),
                            ],
                          ),

                          const SizedBox(height: 16),

                          if (forecasts.isEmpty)
                            const Padding(
                              padding: EdgeInsets.all(16),
                              child: Text(
                                'Forecast unavailable. Try the other forecast tab.',
                              ),
                            )
                          else
                            SizedBox(
                              height: 148,
                              child: ListView.separated(
                                scrollDirection: Axis.horizontal,
                                itemCount: forecasts.length,
                                separatorBuilder: (_, _) =>
                                    const SizedBox(width: 10),
                                itemBuilder: (context, index) =>
                                    forecastCard(forecasts[index], index),
                              ),
                            ),
                        ],
                      ),
                    ),

                    const SizedBox(height: 16),

                    GlassCard(
                      child: Row(
                        children: [
                          weatherDetail(
                            Icons.thermostat,
                            'Feels like',
                            temperature(current['feels_like']),
                          ),
                          weatherDetail(
                            Icons.water_drop_outlined,
                            'Humidity',
                            '${current['humidity'] ?? '--'}%',
                          ),
                          weatherDetail(
                            Icons.air,
                            'Wind',
                            '${current['wind_speed'] ?? '--'} km/h',
                          ),
                        ],
                      ),
                    ),

                    const SizedBox(height: 18),

                    Text(
                      'Weather data by ${weather['source'] ?? 'Unknown provider'} \u00B7 \u00B0C',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        color: palette.text.withValues(alpha: 0.5),
                        fontSize: 11,
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
