import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import '../../../../core/theme/theme.dart';
import '../../../../core/utils/utils.dart';
import '../../../settings/presentation/providers/providers.dart';
import '../providers/providers.dart';
import '../widgets/widgets.dart';
import '../widgets/glassmorphic_container.dart';
import 'detail_forecast_screen.dart';

class ForecastTabScreen extends ConsumerWidget {
  const ForecastTabScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final weatherState = ref.watch(weatherNotifierProvider);
    final settings = ref.watch(settingsProvider);

    return Scaffold(
      backgroundColor: Colors.transparent,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        title: const Text('7-Day Forecast', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
        centerTitle: true,
      ),
      body: weatherState.weather == null
          ? const Center(child: Text('Loading...', style: TextStyle(color: Colors.white70)))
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
                    onSecondaryTapDown: (details) {
                      showMenu(
                        context: context,
                        position: RelativeRect.fromLTRB(
                          details.globalPosition.dx,
                          details.globalPosition.dy,
                          details.globalPosition.dx,
                          details.globalPosition.dy,
                        ),
                        items: [
                          PopupMenuItem(
                            child: const Text('Copy Forecast Details'),
                            onTap: () {
                              ScaffoldMessenger.of(context).showSnackBar(
                                const SnackBar(content: Text('Forecast details copied to clipboard')),
                              );
                            },
                          ),
                          PopupMenuItem(
                            child: const Text('Share Forecast'),
                            onTap: () {
                              ScaffoldMessenger.of(context).showSnackBar(
                                const SnackBar(content: Text('Share dialog opened')),
                              );
                            },
                          ),
                        ],
                      );
                    },
                    child: Padding(
                      padding: const EdgeInsets.only(bottom: 16),
                      child: GlassmorphicContainer(
                        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
                        borderRadius: BorderRadius.circular(20),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Expanded(
                              flex: 2,
                              child: Text(
                                index == 0 ? 'Today' : DateFormat('EEEE').format(day.date),
                                style: const TextStyle(
                                  color: Colors.white,
                                  fontWeight: FontWeight.bold,
                                  fontSize: 16,
                                ),
                              ),
                            ),
                            WeatherIcon(weatherCode: day.weatherCode, size: 32, color: Colors.white),
                            Expanded(
                              flex: 2,
                              child: Row(
                                mainAxisAlignment: MainAxisAlignment.end,
                                children: [
                                  Text(day.maxTemp.toTempStringDegree(settings.isCelsius), style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16, color: Colors.white)),
                                  const SizedBox(width: 8),
                                  Text(day.minTemp.toTempStringDegree(settings.isCelsius), style: const TextStyle(color: Colors.white70, fontSize: 16)),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                );
              },
            ),
    );
  }
}

