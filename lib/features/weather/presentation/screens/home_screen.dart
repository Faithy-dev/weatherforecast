import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:flutter_animate/flutter_animate.dart';
import '../../../../core/utils/utils.dart';
import '../../../../core/utils/weather_gradients.dart';
import '../../../settings/presentation/providers/providers.dart';
import '../../domain/domain.dart';
import '../providers/providers.dart';
import '../widgets/widgets.dart';
import '../widgets/glassmorphic_container.dart';

class HomeScreen extends ConsumerStatefulWidget {
  const HomeScreen({super.key});

  @override
  ConsumerState<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends ConsumerState<HomeScreen> {
  @override
  Widget build(BuildContext context) {
    final weatherState = ref.watch(weatherNotifierProvider);
    final settings = ref.watch(settingsProvider);

    int weatherCode = 0;
    if (weatherState.weather != null) {
      weatherCode = weatherState.weather!.currentWeather.weatherCode;
    }

    return Scaffold(
      backgroundColor: Colors.transparent,
      extendBodyBehindAppBar: true,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        actions: [
          IconButton(
            icon: const Icon(Icons.my_location, color: Colors.white),
            tooltip: 'My Location',
            onPressed: () async {
              final loc = await ref.read(locationProvider.future);
              ref.read(weatherNotifierProvider.notifier).fetchWeatherForLocation(loc);
            },
          ),
          const SizedBox(width: 8),
        ],
      ),
      body: SafeArea(
        top: false,
        child: _buildBody(context, weatherState, ref, settings),
      ),
    );
  }

  Widget _buildBody(BuildContext context, WeatherState state, WidgetRef ref, SettingsState settings) {
    if (state.isLoading && state.weather == null) {
      return const Center(child: CircularProgressIndicator(color: Colors.white));
    }

    if (state.error != null && state.weather == null) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(Icons.error_outline, color: Colors.white, size: 48),
            const SizedBox(height: 16),
            Text(state.error!, style: const TextStyle(color: Colors.white)),
            const SizedBox(height: 16),
            ElevatedButton(
              onPressed: () {
                ref.read(locationProvider.future).then((loc) {
                  ref.read(weatherNotifierProvider.notifier).fetchWeatherForLocation(loc);
                });
              },
              child: const Text('Retry'),
            ),
          ],
        ),
      );
    }

    if (state.weather == null) {
      return const Center(child: Text('No weather data', style: TextStyle(color: Colors.white)));
    }

    final weather = state.weather!;
    final current = weather.currentWeather;

    return RefreshIndicator(
      color: Colors.white,
      backgroundColor: Colors.transparent,
      onRefresh: () async {
        final loc = await ref.read(locationProvider.future);
        await ref.read(weatherNotifierProvider.notifier).fetchWeatherForLocation(loc);
      },
      child: CustomScrollView(
        physics: const AlwaysScrollableScrollPhysics(),
        slivers: [
          SliverToBoxAdapter(
            child: SafeArea(
              bottom: false,
              child: _buildHeroSection(weather, settings),
            ),
          ),
          SliverPadding(
            padding: const EdgeInsets.symmetric(horizontal: 20),
            sliver: SliverList(
              delegate: SliverChildListDelegate([
                const SizedBox(height: 32),
                _buildHourlyForecast(weather),
                const SizedBox(height: 16),
                _build10DayForecast(context, weather, settings),
                const SizedBox(height: 16),
                _buildDetailsGrid(current, settings),
                const SizedBox(height: 40),
              ]),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildHeroSection(FullWeather weather, SettingsState settings) {
    final current = weather.currentWeather;
    final today = weather.daily.first;

    return Column(
      children: [
        const SizedBox(height: 10),
        Text(
          weather.cityName,
          style: const TextStyle(color: Colors.white, fontSize: 34, fontWeight: FontWeight.w400),
        ).animate().fadeIn(duration: 600.ms).slideY(begin: -0.2, end: 0),
        Text(
          current.temperature.toTempStringDegree(settings.isCelsius).replaceAll('°', '°'),
          style: const TextStyle(color: Colors.white, fontSize: 96, fontWeight: FontWeight.w200, height: 1.1),
        ).animate().fadeIn(duration: 800.ms).scale(begin: const Offset(0.8, 0.8)),
        Text(
          getWeatherDescription(current.weatherCode),
          style: const TextStyle(color: Colors.white, fontSize: 24, fontWeight: FontWeight.w500),
        ).animate().fadeIn(duration: 1000.ms),
        const SizedBox(height: 4),
        Text(
          'H:${today.maxTemp.toTempStringDegree(settings.isCelsius)}  L:${today.minTemp.toTempStringDegree(settings.isCelsius)}',
          style: const TextStyle(color: Colors.white, fontSize: 20, fontWeight: FontWeight.w500),
        ).animate().fadeIn(duration: 1200.ms),
      ],
    );
  }

  Widget _buildHourlyForecast(FullWeather weather) {
    return GlassmorphicContainer(
      padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Row(
            children: [
              Icon(Icons.access_time, color: Colors.white70, size: 16),
              SizedBox(width: 8),
              Text('HOURLY FORECAST', style: TextStyle(color: Colors.white70, fontSize: 13, fontWeight: FontWeight.w600)),
            ],
          ),
          const SizedBox(height: 16),
          SizedBox(
            height: 110,
            child: HourlyForecastList(weather: weather),
          ),
        ],
      ),
    ).animate().fadeIn(duration: 500.ms).slideY(begin: 0.1, end: 0);
  }

  Widget _build10DayForecast(BuildContext context, FullWeather weather, SettingsState settings) {
    return GlassmorphicContainer(
      padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Row(
            children: [
              Icon(Icons.calendar_today, color: Colors.white70, size: 16),
              SizedBox(width: 8),
              Text('7-DAY FORECAST', style: TextStyle(color: Colors.white70, fontSize: 13, fontWeight: FontWeight.w600)),
            ],
          ),
          const SizedBox(height: 12),
          ...weather.daily.map((day) {
            final isToday = day.date.day == DateTime.now().day;
            return Padding(
              padding: const EdgeInsets.symmetric(vertical: 12),
              child: Row(
                children: [
                  SizedBox(
                    width: 50,
                    child: Text(
                      isToday ? 'Today' : DateFormat('EEE').format(day.date),
                      style: const TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.w500),
                    ),
                  ),
                  const SizedBox(width: 16),
                  WeatherIcon(weatherCode: day.weatherCode, size: 28, color: Colors.white),
                  const SizedBox(width: 16),
                  SizedBox(
                    width: 40,
                    child: Text(
                      day.minTemp.toTempStringDegree(settings.isCelsius),
                      style: const TextStyle(color: Colors.white70, fontSize: 18, fontWeight: FontWeight.w500),
                    ),
                  ),
                  Expanded(
                    child: Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 8.0),
                      child: Container(
                        height: 4,
                        decoration: BoxDecoration(
                          color: Colors.white.withValues(alpha: 0.2),
                          borderRadius: BorderRadius.circular(2),
                        ),
                      ),
                    ),
                  ),
                  SizedBox(
                    width: 40,
                    child: Text(
                      day.maxTemp.toTempStringDegree(settings.isCelsius),
                      style: const TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.w500),
                      textAlign: TextAlign.right,
                    ),
                  ),
                ],
              ),
            );
          }),
        ],
      ),
    ).animate().fadeIn(duration: 600.ms).slideY(begin: 0.1, end: 0);
  }

  Widget _buildDetailsGrid(WeatherModel current, SettingsState settings) {
    return Row(
      children: [
        Expanded(
          child: GlassmorphicContainer(
            padding: const EdgeInsets.all(16),
            height: 160,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Row(
                  children: [
                    Icon(Icons.air, color: Colors.white70, size: 16),
                    SizedBox(width: 8),
                    Text('WIND', style: TextStyle(color: Colors.white70, fontSize: 13, fontWeight: FontWeight.w600)),
                  ],
                ),
                const SizedBox(height: 16),
                Text(
                  '${current.windSpeed.round()} km/h',
                  style: const TextStyle(color: Colors.white, fontSize: 28, fontWeight: FontWeight.w400),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(width: 16),
        Expanded(
          child: GlassmorphicContainer(
            padding: const EdgeInsets.all(16),
            height: 160,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Row(
                  children: [
                    Icon(Icons.water_drop, color: Colors.white70, size: 16),
                    SizedBox(width: 8),
                    Text('HUMIDITY', style: TextStyle(color: Colors.white70, fontSize: 13, fontWeight: FontWeight.w600)),
                  ],
                ),
                const SizedBox(height: 16),
                Text(
                  '${current.humidity.round()}%',
                  style: const TextStyle(color: Colors.white, fontSize: 28, fontWeight: FontWeight.w400),
                ),
              ],
            ),
          ),
        ),
      ],
    ).animate().fadeIn(duration: 700.ms).slideY(begin: 0.1, end: 0);
  }
}
