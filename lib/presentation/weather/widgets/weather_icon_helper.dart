import 'package:flutter/material.dart';
import 'package:weather_icons/weather_icons.dart';

class WeatherIconHelper {
  static IconData getWeatherIcon(String? iconCode) {
    if (iconCode == null) return WeatherIcons.day_cloudy;

    switch (iconCode) {
      // Clear sky
      case '01d':
        return WeatherIcons.day_sunny;
      case '01n':
        return WeatherIcons.night_clear;

      // Few clouds
      case '02d':
        return WeatherIcons.day_cloudy;
      case '02n':
        return WeatherIcons.night_alt_cloudy;

      // Scattered clouds
      case '03d':
      case '03n':
        return WeatherIcons.cloud;

      // Broken clouds
      case '04d':
      case '04n':
        return WeatherIcons.cloudy;

      // Shower rain
      case '09d':
      case '09n':
        return WeatherIcons.showers;

      // Rain
      case '10d':
        return WeatherIcons.day_rain;
      case '10n':
        return WeatherIcons.night_alt_rain;

      // Thunderstorm
      case '11d':
      case '11n':
        return WeatherIcons.thunderstorm;

      // Snow
      case '13d':
      case '13n':
        return WeatherIcons.snow;

      // Mist
      case '50d':
      case '50n':
        return WeatherIcons.fog;

      default:
        return WeatherIcons.day_cloudy;
    }
  }

  static Color getWeatherColor(String? iconCode, BuildContext context) {
    if (iconCode == null) return Theme.of(context).colorScheme.primary;

    // Day icons
    if (iconCode.contains('d')) {
      switch (iconCode) {
        case '01d':
          return Colors.orange;
        case '02d':
        case '03d':
        case '04d':
          return Colors.blueGrey;
        case '09d':
        case '10d':
          return Colors.blue;
        case '11d':
          return Colors.purple;
        case '13d':
          return Colors.cyan;
        case '50d':
          return Colors.grey;
        default:
          return Theme.of(context).colorScheme.primary;
      }
    }

    // Night icons
    if (iconCode.contains('n')) {
      switch (iconCode) {
        case '01n':
          return Colors.indigo;
        case '02n':
        case '03n':
        case '04n':
          return Colors.blueGrey;
        case '09n':
        case '10n':
          return Colors.blue;
        case '11n':
          return Colors.purple;
        case '13n':
          return Colors.cyan;
        case '50n':
          return Colors.grey;
        default:
          return Theme.of(context).colorScheme.primary;
      }
    }

    return Theme.of(context).colorScheme.primary;
  }
}
