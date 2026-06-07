import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/theme/theme.dart';
import '../../../../core/providers.dart';

class DesktopScaffold extends ConsumerStatefulWidget {
  final Widget body;
  final int currentIndex;

  const DesktopScaffold({
    super.key,
    required this.body,
    required this.currentIndex,
  });

  @override
  ConsumerState<DesktopScaffold> createState() => _DesktopScaffoldState();
}

class _DesktopScaffoldState extends ConsumerState<DesktopScaffold> {
  bool _isHoveringSidebar = false;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.transparent,
      body: Row(
        children: [
          _buildSidebar(context, ref),
          Expanded(child: widget.body),
        ],
      ),
    );
  }

  Widget _buildSidebar(BuildContext context, WidgetRef ref) {
    return MouseRegion(
      onEnter: (_) => setState(() => _isHoveringSidebar = true),
      onExit: (_) => setState(() => _isHoveringSidebar = false),
      child: ClipRect(
        child: BackdropFilter(
          filter: ImageFilter.blur(sigmaX: 25, sigmaY: 25),
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 250),
            curve: Curves.easeInOut,
            width: _isHoveringSidebar ? 250 : 69,
            clipBehavior: Clip.antiAlias,
            decoration: BoxDecoration(
              color: Colors.white.withValues(alpha: 0.1),
              border: Border(
                right: BorderSide(
                  color: Colors.white.withValues(alpha: 0.2),
                  width: 1.0,
                ),
              ),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withValues(alpha: 0.2),
                  blurRadius: 20,
                  offset: const Offset(2, 0),
                ),
              ],
            ),
            child: OverflowBox(
              alignment: Alignment.centerLeft,
              minWidth: 250,
              maxWidth: 250,
              child: SafeArea(
                child: Column(
                  children: [
                    const SizedBox(height: 60),
                    _buildSidebarItem(
                      ref,
                      widget.currentIndex,
                      0,
                      Icons.home_filled,
                      'Home',
                    ),
                    _buildSidebarItem(
                      ref,
                      widget.currentIndex,
                      1,
                      Icons.cloud_outlined,
                      'Forecast',
                    ),
                    _buildSidebarItem(
                      ref,
                      widget.currentIndex,
                      2,
                      Icons.map_outlined,
                      'Search',
                    ),
                    const Spacer(),
                    _buildSidebarItem(
                      ref,
                      widget.currentIndex,
                      3,
                      Icons.settings_outlined,
                      'Settings',
                    ),
                    const SizedBox(height: 40),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildSidebarItem(
    WidgetRef ref,
    int currentIndex,
    int index,
    IconData icon,
    String label,
  ) {
    final isSelected = currentIndex == index;

    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: () {
          ref.read(navigationProvider.notifier).setIndex(index);
        },
        hoverColor: Colors.white.withValues(alpha: 0.1),
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 24),
          decoration: BoxDecoration(
            border: Border(
              left: BorderSide(
                color: isSelected ? Colors.white : Colors.transparent,
                width: 4,
              ),
            ),
          ),
          child: Row(
            children: [
              Icon(
                icon,
                color: isSelected ? Colors.white : Colors.white70,
                size: 26,
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Text(
                  label,
                  style: TextStyle(
                    color: isSelected ? Colors.white : Colors.white70,
                    fontWeight: isSelected ? FontWeight.w600 : FontWeight.w400,
                    fontSize: 18,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.fade,
                  softWrap: false,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
