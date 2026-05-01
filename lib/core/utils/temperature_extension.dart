extension TemperatureExtension on double {
  String toTempString(bool isCelsius) {
    if (isCelsius) {
      return '${round()}°C';
    } else {
      final fahrenheit = (this * 9 / 5) + 32;
      return '${fahrenheit.round()}°F';
    }
  }

  String toTempStringDegree(bool isCelsius) {
    if (isCelsius) {
      return '${round()}°';
    } else {
      final fahrenheit = (this * 9 / 5) + 32;
      return '${fahrenheit.round()}°';
    }
  }
}
