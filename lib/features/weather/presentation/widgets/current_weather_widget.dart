import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/utils/temperature_extension.dart';
import '../../../settings/presentation/providers/settings_provider.dart';
import '../../domain/weather_model.dart';
import 'weather_icon.dart';

class CurrentWeatherWidget extends StatelessWidget {
  final FullWeather weather;
  final SettingsState settings;

  const CurrentWeatherWidget({super.key, required this.weather, required this.settings});

  @override
  Widget build(BuildContext context) {
    final current = weather.currentWeather;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        current.temperature.toTempStringDegree(settings.isCelsius).replaceAll('°', ''),
                        style: Theme.of(context).textTheme.displayLarge?.copyWith(
                          fontSize: 90,
                          fontWeight: FontWeight.w500,
                          color: Theme.of(context).textTheme.titleLarge?.color,
                          height: 1.0,
                        ),
                      ).animate().fadeIn(duration: 500.ms).slideY(begin: 0.2, end: 0),
                      Padding(
                        padding: const EdgeInsets.only(top: 12.0),
                        child: Text(
                          settings.isCelsius ? 'C' : 'F',
                          style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                            color: Theme.of(context).textTheme.titleLarge?.color,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'Real feel ${(current.temperature - 2).toTempString(settings.isCelsius)}', // Dummy real feel logic
                    style: Theme.of(context).textTheme.titleMedium?.copyWith(
                      color: AppColors.textSecondary,
                    ),
                  ).animate().fadeIn(delay: 200.ms),
                ],
              ),
            ),
            WeatherIcon(
              weatherCode: current.weatherCode,
              size: 100,
              color: Colors.amber,
            ).animate(onPlay: (controller) => controller.repeat(reverse: true))
             .moveY(begin: -5, end: 5, duration: 2.seconds)
             .fadeIn(duration: 600.ms),
          ],
        ),
        const SizedBox(height: 32),
        Row(
          children: [
            Expanded(
              child: _buildInfoCard(
                context,
                Icons.air,
                'Wind',
                '${current.windSpeed.round()} km/h',
                0.ms,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: _buildInfoCard(
                context,
                Icons.thermostat,
                'Temperature',
                current.temperature.toTempString(settings.isCelsius),
                100.ms,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: _buildInfoCard(
                context,
                Icons.water_drop_outlined,
                'Humidity',
                '${current.humidity.round()}%',
                200.ms,
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildInfoCard(BuildContext context, IconData icon, String label, String value, Duration delay) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 8),
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.surface,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(color: Colors.black.withValues(alpha: 0.02), blurRadius: 10)
        ]
      ),
      child: Column(
        children: [
          Icon(icon, color: AppColors.textSecondary, size: 28),
          const SizedBox(height: 12),
          Text(
            label,
            style: Theme.of(context).textTheme.bodySmall?.copyWith(
              color: AppColors.textSecondary,
              fontSize: 12,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            value,
            style: Theme.of(context).textTheme.titleSmall?.copyWith(
              color: Theme.of(context).textTheme.titleLarge?.color,
              fontWeight: FontWeight.bold,
            ),
          ),
        ],
      ),
    ).animate().fadeIn(delay: delay).slideY(begin: 0.2, end: 0);
  }
}
