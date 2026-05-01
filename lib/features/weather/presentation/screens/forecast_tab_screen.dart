import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import '../../../../core/theme/theme.dart';
import '../../../../core/utils/utils.dart';
import '../../../settings/presentation/providers/providers.dart';
import '../providers/providers.dart';
import '../widgets/widgets.dart';
import 'detail_forecast_screen.dart';

class ForecastTabScreen extends ConsumerWidget {
  const ForecastTabScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final weatherState = ref.watch(weatherNotifierProvider);
    final settings = ref.watch(settingsProvider);

    return Scaffold(
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        title: const Text('7-Day Forecast', style: TextStyle(color: AppColors.textPrimary, fontWeight: FontWeight.bold)),
        centerTitle: true,
      ),
      body: weatherState.weather == null
          ? const Center(child: Text('Loading...', style: TextStyle(color: AppColors.textSecondary)))
          : ListView.builder(
              padding: const EdgeInsets.all(24),
              itemCount: weatherState.weather!.daily.length,
              itemBuilder: (context, index) {
                final day = weatherState.weather!.daily[index];
                return GestureDetector(
                  onTap: () {
                    Navigator.of(context).push(MaterialPageRoute(
                      builder: (_) => DetailForecastScreen(
                        title: index == 0 ? 'Today' : DateFormat('EEEE').format(day.date),
                        subtitle: 'Expected Conditions',
                        currentTemp: day.maxTemp,
                        maxTemp: day.maxTemp,
                        minTemp: day.minTemp,
                        weatherCode: day.weatherCode,
                      ),
                    ));
                  },
                  child: Container(
                    margin: const EdgeInsets.only(bottom: 16),
                    padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
                    decoration: BoxDecoration(
                      color: Theme.of(context).colorScheme.surface,
                      borderRadius: BorderRadius.circular(20),
                      boxShadow: [BoxShadow(color: Colors.black.withValues(alpha: 0.02), blurRadius: 10)],
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Expanded(
                          flex: 2,
                          child: Text(
                            index == 0 ? 'Today' : DateFormat('EEEE').format(day.date),
                            style: Theme.of(context).textTheme.titleMedium?.copyWith(
                              color: Theme.of(context).textTheme.titleLarge?.color,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                        WeatherIcon(weatherCode: day.weatherCode, size: 32, color: AppColors.primary),
                        Expanded(
                          flex: 2,
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.end,
                            children: [
                              Text(day.maxTemp.toTempStringDegree(settings.isCelsius), style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16, color: Theme.of(context).textTheme.titleLarge?.color)),
                              const SizedBox(width: 8),
                              Text(day.minTemp.toTempStringDegree(settings.isCelsius), style: const TextStyle(color: AppColors.textSecondary, fontSize: 16)),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                );
              },
            ),
    );
  }
}
