import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:intl/intl.dart';
import '../../../../core/theme/glassmorphism_utils.dart';
import '../../domain/weather_model.dart';
import 'weather_icon.dart';
import '../../../../core/shortcuts/app_shortcuts.dart';
class DailyForecastList extends StatelessWidget {
  final List<DailyForecast> daily;

  const DailyForecastList({super.key, required this.daily});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16.0),
          child: Text(
            '7-Day Forecast',
            style: Theme.of(context).textTheme.titleMedium,
          ).animate().fadeIn().slideX(),
        ),
        const SizedBox(height: 12),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16.0),
          child: GlassContainer(
            padding: const EdgeInsets.all(16),
            child: ListView.separated(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              padding: EdgeInsets.zero,
              itemCount: daily.length.clamp(0, 7),
              separatorBuilder: (context, index) => const Divider(color: Colors.white24, height: 24),
              itemBuilder: (context, index) {
                final forecast = daily[index];
                return _DailyForecastRow(forecast: forecast, index: index);
              },
            ),
          ),
        ),
      ],
    );
  }
}

class _DailyForecastRow extends StatefulWidget {
  final DailyForecast forecast;
  final int index;

  const _DailyForecastRow({required this.forecast, required this.index});

  @override
  State<_DailyForecastRow> createState() => _DailyForecastRowState();
}

class _DailyForecastRowState extends State<_DailyForecastRow> {
  bool _expanded = false;

  @override
  Widget build(BuildContext context) {
    final dayName = widget.index == 0 ? 'Today' : DateFormat('EEEE').format(widget.forecast.date);

    return MenuAnchor(
      menuChildren: [
        MenuItemButton(
          child: const Text('Refresh Forecast'),
          onPressed: () {
            // Trigger refresh intent
            Actions.invoke(context, const RefreshIntent());
          },
        ),
      ],
      builder: (context, MenuController controller, Widget? child) {
        return MouseRegion(
          cursor: SystemMouseCursors.click,
          child: GestureDetector(
            onSecondaryTapDown: (details) {
              controller.open(position: details.localPosition);
            },
            onLongPress: () {
              controller.open();
            },
            onTap: () {
              setState(() {
                _expanded = !_expanded;
              });
            },
            behavior: HitTestBehavior.opaque,
            child: Column(
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Expanded(
                      flex: 2,
                      child: Text(
                        dayName,
                        style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                          fontWeight: widget.index == 0 ? FontWeight.bold : FontWeight.normal,
                        ),
                      ),
                    ),
                    Expanded(
                      flex: 1,
                      child: Center(
                        child: WeatherIcon(
                          weatherCode: widget.forecast.weatherCode,
                          size: 24,
                        ),
                      ),
                    ),
                    Expanded(
                      flex: 2,
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.end,
                        children: [
                          Text(
                            '${widget.forecast.maxTemp.round()}°',
                            style: Theme.of(context).textTheme.bodyLarge?.copyWith(fontWeight: FontWeight.bold),
                          ),
                          const SizedBox(width: 8),
                          Text(
                            '${widget.forecast.minTemp.round()}°',
                            style: Theme.of(context).textTheme.bodyMedium,
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                AnimatedSize(
                  duration: 300.ms,
                  curve: Curves.easeInOut,
                  child: _expanded
                      ? Padding(
                          padding: const EdgeInsets.only(top: 16.0, bottom: 8.0),
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                            children: [
                              Text('Conditions: ${getWeatherDescription(widget.forecast.weatherCode)}', 
                                   style: Theme.of(context).textTheme.bodyMedium),
                            ],
                          ).animate().fadeIn(),
                        )
                      : const SizedBox.shrink(),
                ),
              ],
            ).animate()
             .fadeIn(delay: (100 * widget.index).ms)
             .slideY(begin: 0.2, end: 0, delay: (100 * widget.index).ms),
          ),
        );
      },
    );
  }
}
