
import 'package:material_ui/material_ui.dart';
import '../services/api_service.dart';
import '../services/location_service.dart';
import '../theme/theme_controller.dart';
import '../widgets/glass_card.dart';
import '../widgets/weather_background.dart';
import 'location_search_screen.dart';

class OutfitsScreen extends StatefulWidget {
  const OutfitsScreen({super.key});

  @override
  State<OutfitsScreen> createState() => _OutfitsScreenState();
}

class _OutfitsScreenState extends State<OutfitsScreen> {
  dynamic outfits;
  bool loading = false;
  String error = '';
  int selectedDay = 0;
  int requestId = 0;

  @override
  void initState() {
    super.initState();
    LocationService.selectedLocation.addListener(loadOutfits);
    loadOutfits();
  }

  Future<void> loadOutfits() async {
    final location = LocationService.currentLocation;
    final id = ++requestId;

    setState(() {
      outfits = null;
      error = '';
      selectedDay = 0;
      loading = location != null;
    });

    if (location == null) return;

    try {
      final query = Uri(queryParameters: {
        'city': location['city'].toString(),
        'country': location['country']?.toString() ?? '',
        'latitude': location['latitude'].toString(),
        'longitude': location['longitude'].toString(),
      }).query;

      final data = await ApiService.get('/api/outfits?$query');

      if (!mounted || id != requestId) return;

      setState(() => outfits = data);
    } catch (_) {
      if (!mounted || id != requestId) return;

      setState(() {
        error = 'Unable to load recommendations. Please try again.';
      });
    } finally {
      if (mounted && id == requestId) {
        setState(() => loading = false);
      }
    }
  }

  Future<void> chooseLocation() async {
    await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => const LocationSearchScreen(),
      ),
    );
  }

  String temperature(dynamic value) {
    if (value is num) return '${value.round()}°';
    return '--';
  }

  IconData weatherIcon(String condition) {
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

    return Icons.wb_sunny_rounded;
  }

  String dayLabel(int index, dynamic date) {
    if (index == 0) return 'Today';
    if (index == 1) return 'Tomorrow';

    final parsed = DateTime.tryParse(date.toString());

    if (parsed == null) return 'Day ${index + 1}';

    const weekdays = [
      'Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'
    ];

    return weekdays[parsed.weekday - 1];
  }

  String weatherTip(Map day) {
    final condition =
        (day['condition'] ?? '').toString().toLowerCase();

    final rain = num.tryParse(
      '${day['rain_probability'] ?? ''}',
    );

    final high = num.tryParse(
      '${day['max_temperature'] ?? ''}',
    );

    final low = num.tryParse(
      '${day['min_temperature'] ?? ''}',
    );

    final wind = num.tryParse(
      '${day['wind_speed'] ?? ''}',
    );

    if (condition.contains('snow')) {
      return 'Stay warm with insulating layers and shoes '
          'with good grip.';
    }

    if (condition.contains('thunder')) {
      return 'Thunderstorms are possible. Avoid exposed '
          'outdoor areas during storms.';
    }

    if ((rain != null && rain >= 50) ||
        condition.contains('rain') ||
        condition.contains('drizzle') ||
        condition.contains('shower')) {
      return 'Keep an umbrella or waterproof jacket handy '
          'in case of rain.';
    }

    if (high != null && high >= 30) {
      return 'Choose breathable fabrics, stay hydrated '
          'and protect yourself from the sun.';
    }

    if (low != null && low <= 5) {
      return 'Wear warm layers, especially during '
          'the colder parts of the day.';
    }

    if (wind != null && wind >= 30) {
      return 'A wind-resistant outer layer may help '
          'you stay comfortable.';
    }

    if (high != null && low != null && high - low >= 8) {
      return 'Wear removable layers to stay comfortable '
          'as temperatures change.';
    }

    return 'Choose comfortable clothing suited to '
        'the forecast for your day.';
  }

  @override
  void dispose() {
    LocationService.selectedLocation.removeListener(loadOutfits);
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final palette = ThemeController.of(context);
    final location = LocationService.currentLocation;

    final muted = palette.text.withValues(alpha: 0.7);

    final rawForecast =
        outfits is Map ? outfits['forecast'] : null;

    final forecast =
        rawForecast is List ? rawForecast : [];

    final day = forecast.isNotEmpty &&
            selectedDay < forecast.length
        ? forecast[selectedDay]
        : null;

    final recommendations =
        day is Map && day['outfits'] is List
            ? day['outfits'] as List
            : [];

    return Scaffold(
      body: WeatherBackground(
        child: SafeArea(
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 480),
              child: ListView(
                padding: const EdgeInsets.fromLTRB(
                  20, 24, 20, 24,
                ),
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          'Dress for your day',
                          style: TextStyle(
                            color: palette.text,
                            fontSize: 27,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                      IconButton(
                        tooltip: 'Refresh recommendations',
                        onPressed: loading || location == null
                            ? null
                            : loadOutfits,
                        icon: Icon(
                          Icons.refresh,
                          color: palette.accent,
                        ),
                      ),
                    ],
                  ),
                  Text(
                    'A little comfort, whatever the weather.',
                    style: TextStyle(
                      color: muted,
                      fontSize: 13,
                    ),
                  ),
                  const SizedBox(height: 20),

                  GestureDetector(
                    onTap: chooseLocation,
                    child: GlassCard(
                      radius: 18,
                      padding: const EdgeInsets.all(14),
                      child: Row(
                        children: [
                          Icon(
                            Icons.location_on_outlined,
                            color: palette.accent,
                            size: 21,
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: Text(
                              location == null
                                  ? 'Choose your location'
                                  : '${location['city']}, '
                                    '${location['country'] ?? ''}',
                              style: TextStyle(
                                color: palette.text,
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                          ),
                          Icon(
                            Icons.search,
                            color: palette.accent,
                            size: 20,
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 20),

                  if (loading)
                    Padding(
                      padding: const EdgeInsets.all(30),
                      child: Center(
                        child: CircularProgressIndicator(
                          color: palette.accent,
                        ),
                      ),
                    ),

                  if (error.isNotEmpty)
                    GlassCard(
                      child: Column(
                        children: [
                          Text(
                            error,
                            textAlign: TextAlign.center,
                            style: TextStyle(color: palette.text),
                          ),
                          TextButton(
                            onPressed: loadOutfits,
                            child: Text(
                              'Try again',
                              style: TextStyle(
                                color: palette.accent,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),

                  if (location == null)
                    GlassCard(
                      child: Text(
                        'Choose a location to discover what '
                        'to wear for the weather.',
                        textAlign: TextAlign.center,
                        style: TextStyle(color: muted),
                      ),
                    ),

                  if (!loading &&
                      error.isEmpty &&
                      location != null &&
                      forecast.isEmpty)
                    GlassCard(
                      child: Text(
                        'No forecast is available right now.',
                        style: TextStyle(color: muted),
                      ),
                    ),

                  if (forecast.isNotEmpty) ...[
                    SizedBox(
                      height: 42,
                      child: ListView.separated(
                        scrollDirection: Axis.horizontal,
                        itemCount: forecast.length,
                        separatorBuilder: (_, _) =>
                            const SizedBox(width: 8),
                        itemBuilder: (context, index) {
                          final selected = selectedDay == index;

                          return GestureDetector(
                            onTap: () {
                              setState(() => selectedDay = index);
                            },
                            child: AnimatedContainer(
                              duration: const Duration(
                                milliseconds: 180,
                              ),
                              alignment: Alignment.center,
                              padding: const EdgeInsets.symmetric(
                                horizontal: 16,
                              ),
                              decoration: BoxDecoration(
                                color: selected
                                    ? palette.accent
                                        .withValues(alpha: 0.28)
                                    : palette.glassColor,
                                borderRadius:
                                    BorderRadius.circular(15),
                                border: Border.all(
                                  color: palette.accent.withValues(
                                    alpha: selected ? 0.8 : 0.2,
                                  ),
                                ),
                              ),
                              child: Text(
                                dayLabel(
                                  index,
                                  forecast[index]['date'],
                                ),
                                style: TextStyle(
                                  color: palette.text,
                                  fontWeight: selected
                                      ? FontWeight.bold
                                      : FontWeight.normal,
                                ),
                              ),
                            ),
                          );
                        },
                      ),
                    ),
                    const SizedBox(height: 20),
                  ],

                  if (day is Map) ...[
                    GlassCard(
                      radius: 26,
                      padding: const EdgeInsets.all(20),
                      child: Column(
                        crossAxisAlignment:
                            CrossAxisAlignment.start,
                        children: [
                          Text(
                            "${dayLabel(selectedDay, day['date']).toUpperCase()}'S WEATHER",
                            style: TextStyle(
                              color: muted,
                              fontSize: 11,
                              letterSpacing: 1.5,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                          const SizedBox(height: 12),
                          Row(
                            children: [
                              Expanded(
                                child: Column(
                                  crossAxisAlignment:
                                      CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      temperature(
                                        day['max_temperature'],
                                      ),
                                      style: TextStyle(
                                        color: palette.text,
                                        fontSize: 48,
                                        fontWeight: FontWeight.w300,
                                      ),
                                    ),
                                    Text(
                                      '${day['condition'] ?? 'Weather'}',
                                      style: TextStyle(
                                        color: palette.text,
                                        fontSize: 16,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              Column(
                                crossAxisAlignment:
                                    CrossAxisAlignment.end,
                                children: [
                                  Icon(
                                    weatherIcon(
                                      '${day['condition'] ?? ''}',
                                    ),
                                    size: 48,
                                    color: palette.accent,
                                  ),
                                  const SizedBox(height: 10),
                                  Text(
                                    'H: ${temperature(day['max_temperature'])}'
                                    '  L: ${temperature(day['min_temperature'])}',
                                    style: TextStyle(
                                      color: palette.text,
                                      fontSize: 13,
                                    ),
                                  ),
                                  const SizedBox(height: 5),
                                  Text(
                                    'Rain: ${day['rain_probability'] ?? '--'}%',
                                    style: TextStyle(
                                      color: muted,
                                      fontSize: 12,
                                    ),
                                  ),
                                ],
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 26),

                    Text(
                      'What to wear',
                      style: TextStyle(
                        color: palette.text,
                        fontSize: 22,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 12),

                    GlassCard(
                      radius: 22,
                      padding: const EdgeInsets.symmetric(
                        horizontal: 16,
                        vertical: 6,
                      ),
                      child: Column(
                        children: [
                          if (recommendations.isEmpty)
                            Padding(
                              padding: const EdgeInsets.all(12),
                              child: Text(
                                'No clothing suggestions available.',
                                style: TextStyle(color: muted),
                              ),
                            ),
                          for (
                            int i = 0;
                            i < recommendations.length;
                            i++
                          ) ...[
                            Padding(
                              padding: const EdgeInsets.symmetric(
                                vertical: 14,
                              ),
                              child: Row(
                                crossAxisAlignment:
                                    CrossAxisAlignment.start,
                                children: [
                                  Padding(
                                    padding:
                                        const EdgeInsets.only(top: 7),
                                    child: Container(
                                      width: 6,
                                      height: 6,
                                      decoration: BoxDecoration(
                                        color: palette.accent,
                                        shape: BoxShape.circle,
                                      ),
                                    ),
                                  ),
                                  const SizedBox(width: 12),
                                  Expanded(
                                    child: Text(
                                      recommendations[i].toString(),
                                      style: TextStyle(
                                        color: palette.text,
                                        fontSize: 15,
                                        height: 1.4,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            if (i < recommendations.length - 1)
                              Divider(
                                height: 1,
                                color: palette.text.withValues(
                                  alpha: 0.10,
                                ),
                              ),
                          ],
                        ],
                      ),
                    ),
                    const SizedBox(height: 24),

                    Text(
                      'A LITTLE WEATHER TIP',
                      style: TextStyle(
                        color: palette.accent,
                        fontSize: 11,
                        letterSpacing: 1.3,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      weatherTip(day),
                      style: TextStyle(
                        color: muted,
                        fontSize: 14,
                        height: 1.6,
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
