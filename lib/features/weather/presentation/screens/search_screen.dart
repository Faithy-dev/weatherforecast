import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:lottie/lottie.dart';
import '../../../../core/theme/theme.dart';
import '../../../../core/providers.dart';
import '../providers/providers.dart';
import '../widgets/glassmorphic_container.dart';

class SearchScreen extends ConsumerStatefulWidget {
  const SearchScreen({super.key});

  @override
  ConsumerState<SearchScreen> createState() => _SearchScreenState();
}

class _SearchScreenState extends ConsumerState<SearchScreen> {
  final TextEditingController _controller = TextEditingController();
  String _query = '';

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final searchResults = ref.watch(citySearchProvider(_query));

    return Scaffold(
      backgroundColor: Colors.transparent,
      body: SafeArea(
        child: Column(
          children: [
            const Padding(
              padding: EdgeInsets.symmetric(
                horizontal: 24.0,
                vertical: 24.0,
              ),
              child: Center(
                child: Text(
                  'Search For City',
                  style: TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.bold,
                    fontSize: 20,
                  ),
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 24.0),
              child: GlassmorphicContainer(
                padding: EdgeInsets.zero,
                borderRadius: BorderRadius.circular(30),
                child: TextField(
                  controller: _controller,
                  style: const TextStyle(
                    color: Colors.white,
                  ),
                  decoration: const InputDecoration(
                    hintText: 'Search city...',
                    hintStyle: TextStyle(color: Colors.white70),
                    prefixIcon: Icon(
                      Icons.search,
                      color: Colors.white70,
                    ),
                    border: InputBorder.none,
                    contentPadding: EdgeInsets.symmetric(
                      horizontal: 20,
                      vertical: 16,
                    ),
                  ),
                  onChanged: (val) {
                    setState(() {
                      _query = val;
                    });
                  },
                ),
              ).animate().fadeIn().slideY(begin: -0.2, end: 0),
            ),
            const SizedBox(height: 24),
            Expanded(
              child: searchResults.when(
                data: (locations) {
                  if (locations.isEmpty && _query.isNotEmpty) {
                    return const Center(
                      child: Text(
                        'No results found.',
                        style: TextStyle(
                          color: Colors.white,
                        ),
                      ),
                    );
                  }
                  if (locations.isEmpty) {
                    return _buildPopularCities();
                  }
                  return ListView.builder(
                    padding: const EdgeInsets.symmetric(horizontal: 24.0),
                    itemCount: locations.length,
                    itemBuilder: (context, index) {
                      final loc = locations[index];
                      return Padding(
                        padding: const EdgeInsets.only(bottom: 12.0),
                        child:
                            GestureDetector(
                                  onTap: () {
                                    ref
                                        .read(weatherNotifierProvider.notifier)
                                        .fetchWeatherForLocation(loc);
                                    FocusScope.of(context).unfocus();
                                    ref
                                        .read(navigationProvider.notifier)
                                        .setIndex(0); // Navigate to Home
                                  },
                                  child: GlassmorphicContainer(
                                    padding: const EdgeInsets.all(16),
                                    borderRadius: BorderRadius.circular(20),
                                    child: Row(
                                      children: [
                                        const Icon(
                                          Icons.location_on,
                                          color: Colors.white,
                                        ),
                                        const SizedBox(width: 16),
                                        Expanded(
                                          child: Column(
                                            crossAxisAlignment:
                                                CrossAxisAlignment.start,
                                            children: [
                                              Text(
                                                loc.name,
                                                style: const TextStyle(
                                                      color: Colors.white,
                                                      fontSize: 16,
                                                      fontWeight: FontWeight.w600,
                                                    ),
                                              ),
                                              Text(
                                                loc.admin1 != null
                                                    ? '${loc.admin1}, ${loc.country}'
                                                    : loc.country,
                                                style: const TextStyle(
                                                      color: Colors.white70,
                                                      fontSize: 14,
                                                    ),
                                              ),
                                            ],
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                )
                                .animate()
                                .fadeIn(delay: (50 * index).ms)
                                .slideX(begin: 0.2, end: 0),
                      );
                    },
                  );
                },
                loading: () => Column(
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
                error: (e, st) => Center(
                  child: Text(
                    'Error: $e',
                    style: const TextStyle(
                      color: Colors.white,
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildPopularCities() {
    final cities = [
      {'name': 'New York', 'country': 'USA'},
      {'name': 'London', 'country': 'UK'},
      {'name': 'Tokyo', 'country': 'Japan'},
      {'name': 'Paris', 'country': 'France'},
      {'name': 'Dubai', 'country': 'UAE'},
      {'name': 'Sydney', 'country': 'Australia'},
    ];

    return GridView.builder(
      padding: const EdgeInsets.symmetric(horizontal: 24),
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 2,
        mainAxisSpacing: 16,
        crossAxisSpacing: 16,
        childAspectRatio: 2.5,
      ),
      itemCount: cities.length,
      itemBuilder: (context, index) {
        final city = cities[index];
        return GestureDetector(
          onTap: () {
            setState(() {
              _query = city['name']!;
              _controller.text = _query;
            });
          },
          child: GlassmorphicContainer(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            borderRadius: BorderRadius.circular(15),
            child: Row(
              children: [
                const Icon(Icons.star, color: Colors.amber, size: 20),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    city['name']!,
                    style: const TextStyle(
                      fontWeight: FontWeight.bold,
                      color: Colors.white,
                    ),
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
              ],
            ),
          ).animate().fadeIn(delay: (50 * index).ms),
        );
      },
    );
  }
}
