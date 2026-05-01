import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import '../domain/weather_model.dart';

class WeatherLocalStorage {
  static const String _weatherKey = 'cached_weather';

  final SharedPreferences prefs;

  WeatherLocalStorage({required this.prefs});

  Future<void> cacheWeather(FullWeather weather) async {
    final jsonString = jsonEncode(weather.toJson());
    await prefs.setString(_weatherKey, jsonString);
  }

  FullWeather? getCachedWeather() {
    final jsonString = prefs.getString(_weatherKey);
    if (jsonString != null) {
      try {
        final jsonMap = jsonDecode(jsonString);
        return FullWeather.fromJson(jsonMap, jsonMap['cityName'] ?? 'Unknown');
      } catch (e) {
        return null;
      }
    }
    return null;
  }
}
