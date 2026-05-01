class WeatherModel {
  final double temperature;
  final int weatherCode;
  final double windSpeed;
  final int humidity;
  final DateTime time;

  WeatherModel({
    required this.temperature,
    required this.weatherCode,
    required this.windSpeed,
    required this.humidity,
    required this.time,
  });

  factory WeatherModel.fromJson(Map<String, dynamic> json) {
    return WeatherModel(
      temperature: (json['temperature'] ?? 0.0).toDouble(),
      weatherCode: json['weathercode'] ?? 0,
      windSpeed: (json['windspeed'] ?? 0.0).toDouble(),
      humidity: json['relative_humidity'] ?? 0,
      time: DateTime.tryParse(json['time'] ?? '') ?? DateTime.now(),
    );
  }

  Map<String, dynamic> toJson() => {
    'temperature': temperature,
    'weathercode': weatherCode,
    'windspeed': windSpeed,
    'relative_humidity': humidity,
    'time': time.toIso8601String(),
  };
}

class DailyForecast {
  final DateTime date;
  final double maxTemp;
  final double minTemp;
  final int weatherCode;

  DailyForecast({
    required this.date,
    required this.maxTemp,
    required this.minTemp,
    required this.weatherCode,
  });

  factory DailyForecast.fromJson(Map<String, dynamic> json) {
    return DailyForecast(
      date: DateTime.parse(json['time']),
      maxTemp: (json['temperature_2m_max'] ?? 0.0).toDouble(),
      minTemp: (json['temperature_2m_min'] ?? 0.0).toDouble(),
      weatherCode: json['weathercode'] ?? 0,
    );
  }

  Map<String, dynamic> toJson() => {
    'time': date.toIso8601String(),
    'temperature_2m_max': maxTemp,
    'temperature_2m_min': minTemp,
    'weathercode': weatherCode,
  };
}

class HourlyForecast {
  final DateTime time;
  final double temperature;
  final int weatherCode;
  final int humidity;
  final double windSpeed;

  HourlyForecast({
    required this.time,
    required this.temperature,
    required this.weatherCode,
    required this.humidity,
    required this.windSpeed,
  });

  factory HourlyForecast.fromJson(Map<String, dynamic> json) {
    return HourlyForecast(
      time: DateTime.parse(json['time']),
      temperature: (json['temperature_2m'] ?? 0.0).toDouble(),
      weatherCode: json['weathercode'] ?? 0,
      humidity: json['relativehumidity_2m'] ?? 0,
      windSpeed: (json['windspeed_10m'] ?? 0.0).toDouble(),
    );
  }

  Map<String, dynamic> toJson() => {
    'time': time.toIso8601String(),
    'temperature_2m': temperature,
    'weathercode': weatherCode,
    'relativehumidity_2m': humidity,
    'windspeed_10m': windSpeed,
  };
}

class FullWeather {
  final WeatherModel currentWeather;
  final List<HourlyForecast> hourly;
  final List<DailyForecast> daily;
  final String cityName;

  FullWeather({
    required this.currentWeather,
    required this.hourly,
    required this.daily,
    required this.cityName,
  });

  factory FullWeather.fromJson(Map<String, dynamic> json, String cityName) {
    final current = WeatherModel.fromJson(json['current_weather']);
    
    List<HourlyForecast> hourlyList = [];
    final hourlyData = json['hourly'];
    if (hourlyData != null) {
      for (int i = 0; i < (hourlyData['time'] as List).length; i++) {
        hourlyList.add(HourlyForecast.fromJson({
          'time': hourlyData['time'][i],
          'temperature_2m': hourlyData['temperature_2m'][i],
          'weathercode': hourlyData['weathercode'][i],
          'relativehumidity_2m': hourlyData['relativehumidity_2m'][i],
          'windspeed_10m': hourlyData['windspeed_10m'][i],
        }));
      }
    }

    List<DailyForecast> dailyList = [];
    final dailyData = json['daily'];
    if (dailyData != null) {
      for (int i = 0; i < (dailyData['time'] as List).length; i++) {
        dailyList.add(DailyForecast.fromJson({
          'time': dailyData['time'][i],
          'temperature_2m_max': dailyData['temperature_2m_max'][i],
          'temperature_2m_min': dailyData['temperature_2m_min'][i],
          'weathercode': dailyData['weathercode'][i],
        }));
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
