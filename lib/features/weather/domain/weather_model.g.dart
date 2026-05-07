// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'weather_model.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_WeatherModel _$WeatherModelFromJson(Map<String, dynamic> json) =>
    _WeatherModel(
      temperature: (json['temperature'] as num?)?.toDouble() ?? 0.0,
      weatherCode: (json['weathercode'] as num?)?.toInt() ?? 0,
      windSpeed: (json['windspeed'] as num?)?.toDouble() ?? 0.0,
      humidity: (json['relative_humidity'] as num?)?.toInt() ?? 0,
      time: DateTime.parse(json['time'] as String),
    );

Map<String, dynamic> _$WeatherModelToJson(_WeatherModel instance) =>
    <String, dynamic>{
      'temperature': instance.temperature,
      'weathercode': instance.weatherCode,
      'windspeed': instance.windSpeed,
      'relative_humidity': instance.humidity,
      'time': instance.time.toIso8601String(),
    };

_DailyForecast _$DailyForecastFromJson(Map<String, dynamic> json) =>
    _DailyForecast(
      date: DateTime.parse(json['date'] as String),
      maxTemp: (json['temperature_2m_max'] as num?)?.toDouble() ?? 0.0,
      minTemp: (json['temperature_2m_min'] as num?)?.toDouble() ?? 0.0,
      weatherCode: (json['weathercode'] as num?)?.toInt() ?? 0,
    );

Map<String, dynamic> _$DailyForecastToJson(_DailyForecast instance) =>
    <String, dynamic>{
      'date': instance.date.toIso8601String(),
      'temperature_2m_max': instance.maxTemp,
      'temperature_2m_min': instance.minTemp,
      'weathercode': instance.weatherCode,
    };

_HourlyForecast _$HourlyForecastFromJson(Map<String, dynamic> json) =>
    _HourlyForecast(
      time: DateTime.parse(json['time'] as String),
      temperature: (json['temperature_2m'] as num?)?.toDouble() ?? 0.0,
      weatherCode: (json['weathercode'] as num?)?.toInt() ?? 0,
      humidity: (json['relativehumidity_2m'] as num?)?.toInt() ?? 0,
      windSpeed: (json['windspeed_10m'] as num?)?.toDouble() ?? 0.0,
    );

Map<String, dynamic> _$HourlyForecastToJson(_HourlyForecast instance) =>
    <String, dynamic>{
      'time': instance.time.toIso8601String(),
      'temperature_2m': instance.temperature,
      'weathercode': instance.weatherCode,
      'relativehumidity_2m': instance.humidity,
      'windspeed_10m': instance.windSpeed,
    };
