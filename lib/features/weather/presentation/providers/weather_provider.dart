import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:geolocator/geolocator.dart';
import '../../../../core/providers.dart';
import '../../domain/weather_model.dart';
import '../../domain/location_model.dart';

final locationProvider = FutureProvider<LocationModel>((ref) async {
  bool serviceEnabled;
  LocationPermission permission;

  serviceEnabled = await Geolocator.isLocationServiceEnabled();
  if (!serviceEnabled) {
    return _getDefaultLocation();
  }

  permission = await Geolocator.checkPermission();
  if (permission == LocationPermission.denied) {
    permission = await Geolocator.requestPermission();
    if (permission == LocationPermission.denied || permission == LocationPermission.deniedForever) {
      return _getDefaultLocation();
    }
  }

  try {
    final position = await Geolocator.getCurrentPosition(
      locationSettings: const LocationSettings(
        accuracy: LocationAccuracy.high,
        timeLimit: Duration(seconds: 5),
      ),
    );
    return LocationModel(
      name: 'Current Location',
      latitude: position.latitude,
      longitude: position.longitude,
      country: '',
    );
  } catch (e) {
    return _getDefaultLocation();
  }
});

LocationModel _getDefaultLocation() {
  return LocationModel(
    name: 'London',
    latitude: 51.5074,
    longitude: -0.1278,
    country: 'United Kingdom',
  );
}

class WeatherState {
  final bool isLoading;
  final FullWeather? weather;
  final String? error;

  WeatherState({this.isLoading = false, this.weather, this.error});

  WeatherState copyWith({bool? isLoading, FullWeather? weather, String? error}) {
    return WeatherState(
      isLoading: isLoading ?? this.isLoading,
      weather: weather ?? this.weather,
      error: error,
    );
  }
}

class WeatherNotifier extends Notifier<WeatherState> {
  @override
  WeatherState build() {
    Future.microtask(() => _init());
    return WeatherState();
  }

  Future<void> _init() async {
    state = state.copyWith(isLoading: true, error: null);
    
    // Instantly load default location (London) to prevent empty UI
    await fetchWeatherForLocation(_getDefaultLocation());

    // Then attempt to fetch real location in background
    try {
      final location = await ref.read(locationProvider.future);
      // Only refetch if location is different from default
      if (location.name != _getDefaultLocation().name) {
        await fetchWeatherForLocation(location);
      }
    } catch (e) {
      // Ignore background fetch error since default is already loaded
    }
  }

  Future<void> fetchWeatherForLocation(LocationModel location) async {
    state = state.copyWith(isLoading: true, error: null);
    try {
      final repo = ref.read(weatherRepositoryProvider);
      final weather = await repo.getWeather(location.latitude, location.longitude, location.name);
      state = state.copyWith(isLoading: false, weather: weather);
    } catch (e) {
      _fallbackToCache('Failed to fetch weather: $e', offlineMessage: 'Offline mode. Showing cached data.');
    }
  }

  void _fallbackToCache(String defaultError, {String? offlineMessage}) {
    final repo = ref.read(weatherRepositoryProvider);
    final cached = repo.getCachedWeather();
    if (cached != null) {
      state = state.copyWith(isLoading: false, weather: cached, error: offlineMessage);
    } else {
      state = state.copyWith(isLoading: false, error: defaultError);
    }
  }
}

final weatherNotifierProvider = NotifierProvider<WeatherNotifier, WeatherState>(() {
  return WeatherNotifier();
});

final citySearchProvider = FutureProvider.family<List<LocationModel>, String>((ref, query) async {
  if (query.isEmpty) return [];
  final repo = ref.read(weatherRepositoryProvider);
  return repo.searchCity(query);
});
