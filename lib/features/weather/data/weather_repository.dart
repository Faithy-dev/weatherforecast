import '../domain/weather_model.dart';
import '../domain/location_model.dart';
import 'weather_api_client.dart';
import 'geocoding_api_client.dart';
import 'weather_local_storage.dart';

class WeatherRepository {
  final WeatherApiClient weatherApi;
  final GeocodingApiClient geocodingApi;
  final WeatherLocalStorage localStorage;

  WeatherRepository({
    required this.weatherApi,
    required this.geocodingApi,
    required this.localStorage,
  });

  Future<FullWeather> getWeather(double lat, double lon, String cityName) async {
    try {
      final data = await weatherApi.getWeatherData(lat: lat, lon: lon);
      final weather = FullWeather.fromJson(data, cityName);
      
      // Cache the result
      await localStorage.cacheWeather(weather);
      
      return weather;
    } catch (e) {
      // Fallback to cache
      final cached = localStorage.getCachedWeather();
      if (cached != null) {
        return cached;
      }
      rethrow;
    }
  }

  Future<List<LocationModel>> searchCity(String query) async {
    return await geocodingApi.searchCity(query);
  }

  FullWeather? getCachedWeather() {
    return localStorage.getCachedWeather();
  }
}
