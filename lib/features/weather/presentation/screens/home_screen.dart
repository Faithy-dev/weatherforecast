import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:lottie/lottie.dart';
import '../../../../core/theme/theme.dart';
import '../../../../core/utils/utils.dart';
import '../../../settings/presentation/providers/providers.dart';
import '../../domain/domain.dart';
import '../providers/providers.dart';
import '../widgets/widgets.dart';
import 'detail_forecast_screen.dart';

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

    return Scaffold(
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      body: SafeArea(child: _buildBody(context, weatherState, ref, settings)),
    );
  }

  Widget _buildBody(
    BuildContext context,
    WeatherState state,
    WidgetRef ref,
    SettingsState settings,
  ) {
    if (state.isLoading && state.weather == null) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Center(
              child: Lottie.asset(
                'assets/animations/loading.json',
                width: 400,
                height: 400,
                fit: BoxFit.contain,
                repeat: true,
              ),
            ),
          ],
        ),
      );
    }

    if (state.error != null && state.weather == null) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(Icons.error_outline, color: Colors.redAccent, size: 48),
            const SizedBox(height: 16),
            Text(
              state.error!,
              style: const TextStyle(color: AppColors.textPrimary),
            ),
            const SizedBox(height: 16),
            ElevatedButton(
              onPressed: () {
                ref.read(locationProvider.future).then((loc) {
                  ref
                      .read(weatherNotifierProvider.notifier)
                      .fetchWeatherForLocation(loc);
                });
              },
              child: const Text('Retry'),
            ),
          ],
        ),
      );
    }

    if (state.weather == null) {
      return const Center(child: Text('No weather data available'));
    }

    final weather = state.weather!;
    final now = DateTime.now();
    final tomorrow = now.add(const Duration(days: 1));
    final tomorrowForecast = weather.daily.firstWhere(
      (d) => d.date.day == tomorrow.day,
      orElse: () => weather.daily.first,
    );

    return RefreshIndicator(
      onRefresh: () async {
        final loc = await ref.read(locationProvider.future);
        await ref
            .read(weatherNotifierProvider.notifier)
            .fetchWeatherForLocation(loc);
      },
      child: ListView(
        padding: const EdgeInsets.symmetric(horizontal: 24.0, vertical: 16.0),
        children: [
          _buildHeader(weather.cityName, now),
          const SizedBox(height: 32),
          CurrentWeatherWidget(weather: weather, settings: settings),
          const SizedBox(height: 32),
          Text(
            'Hourly Forecast',
            style: Theme.of(context).textTheme.titleLarge?.copyWith(
              color: Theme.of(context).textTheme.titleLarge?.color,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 16),
          SizedBox(height: 110, child: HourlyForecastList(weather: weather)),
          const SizedBox(height: 24),
          _buildTomorrowCard(context, tomorrowForecast, settings),
          const SizedBox(height: 16),
          ..._buildUpcomingDays(context, weather, settings),
          const SizedBox(height: 24),
        ],
      ),
    );
  }

  Widget _buildHeader(String cityName, DateTime date) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Container(
          decoration: BoxDecoration(
            color: Theme.of(context).colorScheme.surface,
            shape: BoxShape.circle,
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: 0.05),
                blurRadius: 10,
              ),
            ],
          ),
          child: IconButton(
            icon: Icon(
              Icons.arrow_back_ios_new,
              size: 20,
              color: Theme.of(context).textTheme.titleLarge?.color,
            ),
            onPressed: () {},
          ),
        ),
        Column(
          children: [
            Text(
              cityName,
              style: Theme.of(context).textTheme.titleLarge?.copyWith(
                color: Theme.of(context).textTheme.titleLarge?.color,
                fontWeight: FontWeight.bold,
                fontSize: 22,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              DateFormat('dd MMMM, EEEE').format(date),
              style: Theme.of(
                context,
              ).textTheme.bodyMedium?.copyWith(color: AppColors.textSecondary),
            ),
          ],
        ),
        Container(
          decoration: BoxDecoration(
            color: Theme.of(context).colorScheme.surface,
            shape: BoxShape.circle,
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: 0.05),
                blurRadius: 10,
              ),
            ],
          ),
          child: IconButton(
            icon: Icon(
              Icons.more_horiz,
              size: 24,
              color: Theme.of(context).textTheme.titleLarge?.color,
            ),
            onPressed: () {},
          ),
        ),
      ],
    );
  }

  Widget _buildTomorrowCard(
    BuildContext context,
    DailyForecast tomorrowForecast,
    SettingsState settings,
  ) {
    return GestureDetector(
      onTap: () {
        Navigator.of(context).push(
          MaterialPageRoute(
            builder: (_) => DetailForecastScreen(
              title: 'Tomorrow',
              subtitle: 'Expected Conditions',
              currentTemp: tomorrowForecast.maxTemp,
              maxTemp: tomorrowForecast.maxTemp,
              minTemp: tomorrowForecast.minTemp,
              weatherCode: tomorrowForecast.weatherCode,
            ),
          ),
        );
      },
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 20),
        decoration: BoxDecoration(
          color: AppColors.primary,
          borderRadius: BorderRadius.circular(24),
          boxShadow: [
            BoxShadow(
              color: AppColors.primary.withValues(alpha: 0.3),
              blurRadius: 15,
              offset: const Offset(0, 8),
            ),
          ],
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Tomorrow',
                  style: TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.bold,
                    fontSize: 18,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  'Expected Conditions', // Could be dynamic
                  style: TextStyle(
                    color: Colors.white.withValues(alpha: 0.8),
                    fontSize: 14,
                  ),
                ),
              ],
            ),
            Row(
              children: [
                Text(
                  tomorrowForecast.maxTemp.toTempStringDegree(
                    settings.isCelsius,
                  ),
                  style: const TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.bold,
                    fontSize: 18,
                  ),
                ),
                const SizedBox(width: 8),
                Text(
                  tomorrowForecast.minTemp.toTempStringDegree(
                    settings.isCelsius,
                  ),
                  style: TextStyle(
                    color: Colors.white.withValues(alpha: 0.7),
                    fontWeight: FontWeight.bold,
                    fontSize: 18,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  List<Widget> _buildUpcomingDays(
    BuildContext context,
    FullWeather weather,
    SettingsState settings,
  ) {
    final List<Widget> widgets = [];
    // Skip today (day 0) and tomorrow (day 1), show day 2, 3, 4
    for (int i = 2; i < weather.daily.length && i < 5; i++) {
      final day = weather.daily[i];
      widgets.add(
        Padding(
          padding: const EdgeInsets.only(bottom: 12.0),
          child: GestureDetector(
            onTap: () {
              Navigator.of(context).push(
                MaterialPageRoute(
                  builder: (_) => DetailForecastScreen(
                    title: DateFormat('EEEE').format(day.date),
                    subtitle: 'Expected Conditions',
                    currentTemp: day.maxTemp,
                    maxTemp: day.maxTemp,
                    minTemp: day.minTemp,
                    weatherCode: day.weatherCode,
                  ),
                ),
              );
            },
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
              decoration: BoxDecoration(
                color: Theme.of(context).colorScheme.surface,
                borderRadius: BorderRadius.circular(20),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withValues(alpha: 0.02),
                    blurRadius: 10,
                  ),
                ],
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Expanded(
                    flex: 2,
                    child: Text(
                      DateFormat('EEEE').format(day.date),
                      style: TextStyle(
                        color: Theme.of(context).textTheme.titleMedium?.color,
                        fontWeight: FontWeight.w600,
                        fontSize: 16,
                      ),
                    ),
                  ),
                  Expanded(
                    flex: 2,
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.end,
                      children: [
                        Text(
                          day.maxTemp.toTempStringDegree(settings.isCelsius),
                          style: TextStyle(
                            color: Theme.of(
                              context,
                            ).textTheme.titleMedium?.color,
                            fontWeight: FontWeight.bold,
                            fontSize: 16,
                          ),
                        ),
                        const SizedBox(width: 8),
                        Text(
                          day.minTemp.toTempStringDegree(settings.isCelsius),
                          style: const TextStyle(
                            color: AppColors.textSecondary,
                            fontWeight: FontWeight.bold,
                            fontSize: 16,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      );
    }
    return widgets;
  }
}
