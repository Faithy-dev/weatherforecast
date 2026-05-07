import 'package:flutter/material.dart';

class WeatherGradients {
  static LinearGradient getGradient(int weatherCode) {
    switch (weatherCode) {
      case 0: // Clear sky
      case 1:
        return const LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [Color(0xFF2A73C5), Color(0xFF67A9E5)], // Bright blue sky
        );
      case 2: // Partly cloudy
      case 3: // Overcast
        return const LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [Color(0xFF5A728A), Color(0xFF8F9DAA)], // Greyish blue
        );
      case 45: // Fog
      case 48:
        return const LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [Color(0xFF7D878A), Color(0xFFA1AAB0)], // Foggy grey
        );
      case 51: // Drizzle
      case 53:
      case 55:
      case 56:
      case 57:
      case 61: // Rain
      case 63:
      case 65:
      case 66:
      case 67:
      case 80: // Rain showers
      case 81:
      case 82:
        return const LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [Color(0xFF334257), Color(0xFF5E6D82)], // Dark rainy blue
        );
      case 71: // Snow
      case 73:
      case 75:
      case 77:
      case 85:
      case 86:
        return const LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [Color(0xFF819EBD), Color(0xFFC0CDDB)], // Cold winter blue
        );
      case 95: // Thunderstorm
      case 96:
      case 99:
        return const LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [Color(0xFF1E2433), Color(0xFF38405A)], // Thunderstorm dark
        );
      default:
        return const LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [Color(0xFF2A73C5), Color(0xFF67A9E5)],
        );
    }
  }
}
