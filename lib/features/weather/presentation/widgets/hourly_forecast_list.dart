import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/utils/temperature_extension.dart';
import '../../../settings/presentation/providers/settings_provider.dart';
import '../../domain/weather_model.dart';
import 'weather_icon.dart';
import '../screens/detail_forecast_screen.dart';

class HourlyForecastList extends ConsumerWidget {
  final FullWeather weather;

  const HourlyForecastList({super.key, required this.weather});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final settings = ref.watch(settingsProvider);
    final now = DateTime.now();
    final next24Hours = weather.hourly.where((element) => element.time.isAfter(now.subtract(const Duration(hours: 1)))).take(24).toList();

    return ListView.builder(
      scrollDirection: Axis.horizontal,
      physics: const BouncingScrollPhysics(),
      itemCount: next24Hours.length,
      itemBuilder: (context, index) {
        final forecast = next24Hours[index];
        final isNow = index == 0;
        
        return Padding(
          padding: const EdgeInsets.only(right: 24.0),
          child: GestureDetector(
            onTap: () {
              Navigator.of(context).push(
                MaterialPageRoute(
                  builder: (_) => DetailForecastScreen(
                    title: DateFormat('hh:mm a').format(forecast.time),
                    subtitle: 'Hourly Forecast',
                    currentTemp: forecast.temperature,
                    maxTemp: weather.daily.first.maxTemp,
                    minTemp: weather.daily.first.minTemp,
                    weatherCode: forecast.weatherCode,
                  ),
                ),
              );
            },
            child: Column(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  isNow ? 'Now' : DateFormat('hh:mm a').format(forecast.time),
                  style: Theme.of(context).textTheme.bodySmall?.copyWith(
                    color: isNow ? AppColors.primary : AppColors.textSecondary,
                    fontWeight: isNow ? FontWeight.bold : FontWeight.normal,
                  ),
                ),
                WeatherIcon(
                  weatherCode: forecast.weatherCode,
                  size: 36,
                  color: isNow ? AppColors.primary : AppColors.textSecondary,
                ),
                Text(
                  forecast.temperature.toTempStringDegree(settings.isCelsius),
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(
                    color: Theme.of(context).textTheme.titleLarge?.color,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ).animate()
             .fadeIn(delay: (50 * index).ms)
             .slideX(begin: 0.2, end: 0, delay: (50 * index).ms, duration: 400.ms),
          ),
        );
      },
    );
  }
}
