import 'package:flutter/material.dart';
import 'screens.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/providers.dart';
import '../../../../core/responsive/responsive_layout.dart';
import '../../../../core/utils/weather_gradients.dart';
import '../providers/providers.dart';

class FadeIndexedStack extends StatefulWidget {
  final int index;
  final List<Widget> children;
  final Duration duration;

  const FadeIndexedStack({
    super.key,
    required this.index,
    required this.children,
    this.duration = const Duration(milliseconds: 300),
  });

  @override
  State<FadeIndexedStack> createState() => _FadeIndexedStackState();
}

class _FadeIndexedStackState extends State<FadeIndexedStack>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  int _previousIndex = 0;

  @override
  void initState() {
    super.initState();
    _previousIndex = widget.index;
    _controller = AnimationController(
      vsync: this,
      duration: widget.duration,
    )..forward(from: 1.0);
  }

  @override
  void didUpdateWidget(FadeIndexedStack oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.index != oldWidget.index) {
      _previousIndex = oldWidget.index;
      _controller.forward(from: 0.0);
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: List.generate(widget.children.length, (index) {
        final isCurrent = index == widget.index;
        final isPrevious = index == _previousIndex;

        if (!isCurrent && !isPrevious) {
          return Offstage(
            offstage: true,
            child: widget.children[index],
          );
        }

        return IgnorePointer(
          ignoring: !isCurrent,
          child: AnimatedBuilder(
            animation: _controller,
            builder: (context, child) {
              double opacity = 0.0;
              if (isCurrent) {
                opacity = _controller.value;
              } else if (isPrevious) {
                opacity = 1.0 - _controller.value;
              }

              return Offstage(
                offstage: opacity == 0.0 && !isCurrent,
                child: Opacity(
                  opacity: opacity,
                  child: child,
                ),
              );
            },
            child: widget.children[index],
          ),
        );
      }),
    );
  }
}

class RootScreen extends ConsumerWidget {
  const RootScreen({super.key});

  final List<Widget> _screens = const [
    HomeScreen(),
    ForecastTabScreen(),
    SearchScreen(),
    SettingsTabScreen(),
  ];

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final currentIndex = ref.watch(navigationProvider);
    final weatherState = ref.watch(weatherNotifierProvider);
    
    int weatherCode = 0;
    if (weatherState.weather != null) {
      weatherCode = weatherState.weather!.currentWeather.weatherCode;
    }

    final body = FadeIndexedStack(
      index: currentIndex,
      children: _screens,
    );

    return Container(
      decoration: BoxDecoration(
        gradient: WeatherGradients.getGradient(weatherCode),
      ),
      child: ResponsiveLayout(
        mobile: MobileScaffold(
          body: body,
          currentIndex: currentIndex,
        ),
        desktop: DesktopScaffold(
          body: body,
          currentIndex: currentIndex,
        ),
      ),
    );
  }
}
