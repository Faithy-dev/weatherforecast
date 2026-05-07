import 'package:freezed_annotation/freezed_annotation.dart';

part 'weather_model.freezed.dart';
part 'weather_model.g.dart';

@freezed
abstract class WeatherModel with _$WeatherModel {
  const factory WeatherModel({
    @Default(0.0) double temperature,
    @JsonKey(name: 'weathercode') @Default(0) int weatherCode,
    @JsonKey(name: 'windspeed') @Default(0.0) double windSpeed,
    @JsonKey(name: 'relative_humidity') @Default(0) int humidity,
    required DateTime time,
  }) = _WeatherModel;

  factory WeatherModel.fromJson(Map<String, dynamic> json) => _$WeatherModelFromJson(json);
}

@freezed
abstract class DailyForecast with _$DailyForecast {
  const factory DailyForecast({
    required DateTime date,
    @JsonKey(name: 'temperature_2m_max') @Default(0.0) double maxTemp,
    @JsonKey(name: 'temperature_2m_min') @Default(0.0) double minTemp,
    @JsonKey(name: 'weathercode') @Default(0) int weatherCode,
  }) = _DailyForecast;

  factory DailyForecast.fromJson(Map<String, dynamic> json) => _$DailyForecastFromJson(json);
}

@freezed
abstract class HourlyForecast with _$HourlyForecast {
  const factory HourlyForecast({
    required DateTime time,
    @JsonKey(name: 'temperature_2m') @Default(0.0) double temperature,
    @JsonKey(name: 'weathercode') @Default(0) int weatherCode,
    @JsonKey(name: 'relativehumidity_2m') @Default(0) int humidity,
    @JsonKey(name: 'windspeed_10m') @Default(0.0) double windSpeed,
  }) = _HourlyForecast;

  factory HourlyForecast.fromJson(Map<String, dynamic> json) => _$HourlyForecastFromJson(json);
}

@freezed
abstract class FullWeather with _$FullWeather {
  const FullWeather._();

  const factory FullWeather({
    required WeatherModel currentWeather,
    required List<HourlyForecast> hourly,
    required List<DailyForecast> daily,
    required String cityName,
  }) = _FullWeather;

  factory FullWeather.fromJson(Map<String, dynamic> json, String cityName) {
    final current = WeatherModel.fromJson(json['current_weather']);
    
    List<HourlyForecast> hourlyList = [];
    final hourlyData = json['hourly'];
    if (hourlyData != null) {
      for (int i = 0; i < (hourlyData['time'] as List).length; i++) {
        hourlyList.add(HourlyForecast(
          time: DateTime.parse(hourlyData['time'][i]),
          temperature: (hourlyData['temperature_2m'][i] as num).toDouble(),
          weatherCode: hourlyData['weathercode'][i] as int,
          humidity: hourlyData['relativehumidity_2m'][i] as int,
          windSpeed: (hourlyData['windspeed_10m'][i] as num).toDouble(),
        ));
      }
    }

    List<DailyForecast> dailyList = [];
    final dailyData = json['daily'];
    if (dailyData != null) {
      for (int i = 0; i < (dailyData['time'] as List).length; i++) {
        dailyList.add(DailyForecast(
          date: DateTime.parse(dailyData['time'][i]),
          maxTemp: (dailyData['temperature_2m_max'][i] as num).toDouble(),
          minTemp: (dailyData['temperature_2m_min'][i] as num).toDouble(),
          weatherCode: dailyData['weathercode'][i] as int,
        ));
      }
    }

    return FullWeather(
      currentWeather: current,
      hourly: hourlyList,
      daily: dailyList,
      cityName: cityName,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'current_weather': currentWeather.toJson(),
      'hourly': {
        'time': hourly.map((e) => e.time.toIso8601String()).toList(),
        'temperature_2m': hourly.map((e) => e.temperature).toList(),
        'weathercode': hourly.map((e) => e.weatherCode).toList(),
        'relativehumidity_2m': hourly.map((e) => e.humidity).toList(),
        'windspeed_10m': hourly.map((e) => e.windSpeed).toList(),
      },
      'daily': {
        'time': daily.map((e) => e.date.toIso8601String()).toList(),
        'temperature_2m_max': daily.map((e) => e.maxTemp).toList(),
        'temperature_2m_min': daily.map((e) => e.minTemp).toList(),
        'weathercode': daily.map((e) => e.weatherCode).toList(),
      },
      'cityName': cityName,
    };
  }
}
