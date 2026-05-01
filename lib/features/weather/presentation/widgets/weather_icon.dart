import 'package:flutter/material.dart';
import 'package:flutter/cupertino.dart';

class WeatherIcon extends StatelessWidget {
  final int weatherCode;
  final double size;
  final Color color;

  const WeatherIcon({
    super.key,
    required this.weatherCode,
    this.size = 24.0,
    this.color = Colors.white,
  });

  @override
  Widget build(BuildContext context) {
    IconData iconData;

    // Open-Meteo WMO weather interpretation codes
    switch (weatherCode) {
      case 0: // Clear sky
        iconData = CupertinoIcons.sun_max_fill;
        break;
      case 1:
      case 2:
      case 3: // Mainly clear, partly cloudy, and overcast
        iconData = CupertinoIcons.cloud_sun_fill;
        break;
      case 45:
      case 48: // Fog
        iconData = CupertinoIcons.cloud_fog_fill;
        break;
      case 51:
      case 53:
      case 55: // Drizzle
      case 56:
      case 57:
        iconData = CupertinoIcons.cloud_drizzle_fill;
        break;
      case 61:
      case 63:
      case 65: // Rain
      case 66:
      case 67:
        iconData = CupertinoIcons.cloud_rain_fill;
        break;
      case 71:
      case 73:
      case 75: // Snow fall
      case 77:
      case 85:
      case 86:
        iconData = CupertinoIcons.snow;
        break;
      case 80:
      case 81:
      case 82: // Rain showers
        iconData = CupertinoIcons.cloud_heavyrain_fill;
        break;
      case 95: // Thunderstorm
      case 96:
      case 99:
        iconData = CupertinoIcons.cloud_bolt_rain_fill;
        break;
      default:
        iconData = CupertinoIcons.cloud_fill;
    }

    return Icon(
      iconData,
      size: size,
      color: color,
    );
  }
}

String getWeatherDescription(int weatherCode) {
  switch (weatherCode) {
    case 0: return 'Clear Sky';
    case 1: return 'Mainly Clear';
    case 2: return 'Partly Cloudy';
    case 3: return 'Overcast';
    case 45: 
    case 48: return 'Fog';
    case 51: 
    case 53: 
    case 55: return 'Drizzle';
    case 56: 
    case 57: return 'Freezing Drizzle';
    case 61: return 'Light Rain';
    case 63: return 'Moderate Rain';
    case 65: return 'Heavy Rain';
    case 66: 
    case 67: return 'Freezing Rain';
    case 71: return 'Light Snow';
    case 73: return 'Moderate Snow';
    case 75: return 'Heavy Snow';
    case 77: return 'Snow Grains';
    case 80: 
    case 81: 
    case 82: return 'Rain Showers';
    case 85: 
    case 86: return 'Snow Showers';
    case 95: return 'Thunderstorm';
    case 96: 
    case 99: return 'Thunderstorm & Hail';
    default: return 'Unknown';
  }
}
