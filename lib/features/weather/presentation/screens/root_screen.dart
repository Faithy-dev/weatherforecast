import 'package:flutter/material.dart';
import 'package:flutter/cupertino.dart';
import '../../../../core/theme/theme.dart';
import 'screens.dart';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/providers.dart';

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

    return Scaffold(
      body: FadeIndexedStack(
        index: currentIndex,
        children: _screens,
      ),
      extendBody: true, // Allows content to scroll behind the floating nav bar
      bottomNavigationBar: _buildBottomNavigationBar(context, ref, currentIndex),
    );
  }

  Widget _buildBottomNavigationBar(BuildContext context, WidgetRef ref, int currentIndex) {
    return SafeArea(
      child: Container(
        margin: const EdgeInsets.only(left: 24, right: 24, bottom: 24),
        padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 24),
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
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            _buildNavItem(ref, currentIndex, 0, Icons.home_filled),
            _buildNavItem(ref, currentIndex, 1, Icons.cloud_outlined),
            _buildNavItem(ref, currentIndex, 2, Icons.map_outlined),
            _buildNavItem(ref, currentIndex, 3, Icons.settings_outlined),
          ],
        ),
      ),
    );
  }

  Widget _buildNavItem(WidgetRef ref, int currentIndex, int index, IconData icon) {
    final isSelected = currentIndex == index;
    return GestureDetector(
      onTap: () {
        ref.read(navigationProvider.notifier).setIndex(index);
      },
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 300),
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: isSelected ? AppColors.primary : Colors.transparent,
          shape: BoxShape.circle,
        ),
        child: Icon(
          icon,
          color: isSelected ? Colors.white : AppColors.textSecondary,
          size: 26,
        ),
      ),
    );
  }
}
