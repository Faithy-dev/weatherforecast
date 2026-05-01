import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:dio/dio.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'network/dio_client.dart';
import '../../features/weather/data/weather_api_client.dart';
import '../../features/weather/data/geocoding_api_client.dart';
import '../../features/weather/data/weather_local_storage.dart';
import '../../features/weather/data/weather_repository.dart';

final sharedPreferencesProvider = Provider<SharedPreferences>((ref) {
  throw UnimplementedError('Initialize this in main.dart');
});

final dioProvider = Provider<Dio>((ref) {
  return DioClient.getInstance();
});

final weatherApiProvider = Provider<WeatherApiClient>((ref) {
  return WeatherApiClient(dio: ref.watch(dioProvider));
});

final geocodingApiProvider = Provider<GeocodingApiClient>((ref) {
  return GeocodingApiClient(dio: ref.watch(dioProvider));
});

final weatherLocalStorageProvider = Provider<WeatherLocalStorage>((ref) {
  return WeatherLocalStorage(prefs: ref.watch(sharedPreferencesProvider));
});

final weatherRepositoryProvider = Provider<WeatherRepository>((ref) {
  return WeatherRepository(
    weatherApi: ref.watch(weatherApiProvider),
    geocodingApi: ref.watch(geocodingApiProvider),
    localStorage: ref.watch(weatherLocalStorageProvider),
  );
});

class NavigationNotifier extends Notifier<int> {
  @override
  int build() => 0;

  void setIndex(int index) {
    state = index;
  }
}

final navigationProvider = NotifierProvider<NavigationNotifier, int>(() {
  return NavigationNotifier();
});
