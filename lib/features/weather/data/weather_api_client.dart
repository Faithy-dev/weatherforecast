import 'package:dio/dio.dart';

class WeatherApiClient {
  final Dio dio;

  WeatherApiClient({required this.dio});

  Future<Map<String, dynamic>> getWeatherData({
    required double lat,
    required double lon,
  }) async {
    const url = 'https://api.open-meteo.com/v1/forecast';
    final response = await dio.get(url, queryParameters: {
      'latitude': lat,
      'longitude': lon,
      'current_weather': true,
      'hourly': 'temperature_2m,weathercode,relativehumidity_2m,windspeed_10m',
      'daily': 'weathercode,temperature_2m_max,temperature_2m_min',
      'timezone': 'auto'
    });
    return response.data;
  }
}
