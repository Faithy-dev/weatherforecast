import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/theme/theme.dart';
import '../../../../core/utils/utils.dart';
import '../../../settings/presentation/providers/providers.dart';
import '../widgets/weather_icon.dart';
import 'dart:math';

class DetailForecastScreen extends ConsumerWidget {
  final String title;
  final String subtitle;
  final double currentTemp;
  final double maxTemp;
  final double minTemp;
  final int weatherCode;

  const DetailForecastScreen({
    super.key,
    required this.title,
    required this.subtitle,
    required this.currentTemp,
    required this.maxTemp,
    required this.minTemp,
    required this.weatherCode,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final settings = ref.watch(settingsProvider);
    return Scaffold(
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        leading: IconButton(
          icon: Icon(
            Icons.arrow_back_ios_new,
            color: Theme.of(context).textTheme.titleLarge?.color,
            size: 20,
          ),
          onPressed: () => Navigator.of(context).pop(),
        ),
        title: Text(
          title,
          style: TextStyle(
            color: Theme.of(context).textTheme.titleLarge?.color,
            fontWeight: FontWeight.bold,
          ),
        ),
        centerTitle: true,
        actions: [
          IconButton(
            icon: const Icon(Icons.more_horiz, color: AppColors.textPrimary),
            onPressed: () {},
          ),
        ],
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          child: Padding(
            padding: const EdgeInsets.all(24.0),
            child: Container(
              decoration: BoxDecoration(
                color: Theme.of(context).colorScheme.surface,
                borderRadius: BorderRadius.circular(40),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withValues(alpha: 0.05),
                    blurRadius: 20,
                    offset: const Offset(0, 10),
                  ),
                ],
              ),
              child: Column(
                children: [
                  const SizedBox(height: 32),
                  _buildTemperatureGauge(context, settings),
                  const SizedBox(height: 32),
                  const Divider(color: AppColors.cardColorGrey, thickness: 2),
                  const SizedBox(height: 24),
                  _buildDummyHourly(context, settings),
                  const SizedBox(height: 24),
                  const Divider(color: AppColors.cardColorGrey, thickness: 2),
                  const SizedBox(height: 24),
                  _buildGraphSection(context, settings),
                  const SizedBox(height: 32),
                ],
              ),
            ).animate().fadeIn().slideY(begin: 0.1, end: 0),
          ),
        ),
      ),
    );
  }

  Widget _buildTemperatureGauge(BuildContext context, SettingsState settings) {
    double progress = 0.5;
    if (maxTemp > minTemp) {
      progress = ((currentTemp - minTemp) / (maxTemp - minTemp)).clamp(
        0.0,
        1.0,
      );
    }

    return Column(
      children: [
        SizedBox(
          height: 150,
          width: 250,
          child: CustomPaint(
            painter: GaugePainter(
              progress: progress,
              color: AppColors.primary,
              backgroundColor: AppColors.cardColorGrey,
            ),
            child: Center(
              child: Padding(
                padding: const EdgeInsets.only(top: 40.0),
                child: Text(
                  currentTemp.toTempStringDegree(settings.isCelsius),
                  style: Theme.of(context).textTheme.displayLarge?.copyWith(
                    color: Theme.of(context).textTheme.titleLarge?.color,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ),
          ),
        ),
        const SizedBox(height: 8),
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text(
              minTemp.toTempStringDegree(settings.isCelsius),
              style: Theme.of(
                context,
              ).textTheme.titleMedium?.copyWith(color: AppColors.textSecondary),
            ),
            const SizedBox(width: 140),
            Text(
              maxTemp.toTempStringDegree(settings.isCelsius),
              style: Theme.of(
                context,
              ).textTheme.titleMedium?.copyWith(color: AppColors.textSecondary),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildDummyHourly(BuildContext context, SettingsState settings) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceEvenly,
      children: [
        _hourlyItem(context, '12 PM', currentTemp, weatherCode, settings),
        _hourlyItem(
          context,
          '1 PM',
          currentTemp + 2,
          weatherCode,
          settings,
          isSelected: true,
        ),
        _hourlyItem(context, '2 PM', currentTemp + 3, weatherCode, settings),
        _hourlyItem(context, '3 PM', currentTemp + 1, weatherCode, settings),
        _hourlyItem(context, '4 PM', currentTemp - 1, weatherCode, settings),
      ],
    );
  }

  Widget _hourlyItem(
    BuildContext context,
    String time,
    double temp,
    int wCode,
    SettingsState settings, {
    bool isSelected = false,
  }) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 8),
      decoration: BoxDecoration(
        color: isSelected ? AppColors.primary : Colors.transparent,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Column(
        children: [
          Text(
            time,
            style: TextStyle(
              color: isSelected ? Colors.white : AppColors.textSecondary,
              fontSize: 12,
            ),
          ),
          const SizedBox(height: 8),
          WeatherIcon(
            weatherCode: wCode,
            size: 24,
            color: isSelected ? Colors.white : AppColors.textSecondary,
          ),
          const SizedBox(height: 8),
          Text(
            temp.toTempStringDegree(settings.isCelsius),
            style: TextStyle(
              color: isSelected
                  ? Colors.white
                  : Theme.of(context).textTheme.titleLarge?.color,
              fontWeight: FontWeight.bold,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildGraphSection(BuildContext context, SettingsState settings) {
    return Column(
      children: [
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
          decoration: BoxDecoration(
            color: AppColors.primary,
            borderRadius: BorderRadius.circular(20),
          ),
          child: Text(
            subtitle,
            style: const TextStyle(
              color: Colors.white,
              fontWeight: FontWeight.bold,
            ),
          ),
        ),
        const SizedBox(height: 8),
        Text(
          'H: ${maxTemp.toTempStringDegree(settings.isCelsius)} L: ${minTemp.toTempStringDegree(settings.isCelsius)}',
          style: Theme.of(
            context,
          ).textTheme.titleMedium?.copyWith(color: AppColors.textSecondary),
        ),
        const SizedBox(height: 24),
        // Simple graph placeholder
        SizedBox(
          height: 60,
          child: CustomPaint(
            painter: LineGraphPainter(color: AppColors.primary),
            size: const Size(double.infinity, 60),
          ),
        ),
      ],
    );
  }
}

class GaugePainter extends CustomPainter {
  final double progress;
  final Color color;
  final Color backgroundColor;

  GaugePainter({
    required this.progress,
    required this.color,
    required this.backgroundColor,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height);
    final radius = min(size.width / 2, size.height) - 10;
    final rect = Rect.fromCircle(center: center, radius: radius);

    final bgPaint = Paint()
      ..color = backgroundColor
      ..style = PaintingStyle.stroke
      ..strokeWidth = 20
      ..strokeCap = StrokeCap.round;

    final fgPaint = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = 20
      ..strokeCap = StrokeCap.round;

    canvas.drawArc(rect, pi, pi, false, bgPaint);
    canvas.drawArc(rect, pi, pi * progress, false, fgPaint);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => true;
}

class LineGraphPainter extends CustomPainter {
  final Color color;

  LineGraphPainter({required this.color});

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = 3;

    final path = Path();
    path.moveTo(0, size.height * 0.8);
    path.quadraticBezierTo(
      size.width * 0.25,
      size.height * 0.2,
      size.width * 0.5,
      size.height * 0.5,
    );
    path.quadraticBezierTo(
      size.width * 0.75,
      size.height * 0.8,
      size.width,
      size.height * 0.2,
    );

    canvas.drawPath(path, paint);

    final pointPaint = Paint()
      ..color = color
      ..style = PaintingStyle.fill;
    canvas.drawCircle(
      Offset(size.width * 0.5, size.height * 0.5),
      5,
      pointPaint,
    );
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
