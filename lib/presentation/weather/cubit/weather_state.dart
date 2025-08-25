import 'package:flutter/material.dart';
import 'package:weather_info/presentation/weather/model/current_weather_model.dart';
import 'package:weather_info/presentation/weather/model/forecast_model.dart';

class WeatherState {
  final bool isLoading;
  final CurrentWeatherModel? currentWeather;
  final ForecastModel? forecast;
  final List<String> favorites;
  final String unit; // "C" or "F"
  final ThemeMode themeMode;
  final String? errorMessage;

  const WeatherState({
    required this.isLoading,
    required this.favorites,
    required this.unit,
    required this.themeMode,
    this.currentWeather,
    this.forecast,
    this.errorMessage,
  });

  factory WeatherState.initial() {
    return WeatherState(
      isLoading: false,
      currentWeather: null,
      forecast: null,
      errorMessage: null,
      favorites: [],
      themeMode: ThemeMode.light,
      unit: 'C',
    );
  }

  WeatherState copyWith({
    bool? isLoading,
    CurrentWeatherModel? currentWeather,
    ForecastModel? forecast,
    List<String>? favorites,
    String? unit,
    ThemeMode? themeMode,
    String? errorMessage,
  }) {
    return WeatherState(
      isLoading: isLoading ?? this.isLoading,
      currentWeather: currentWeather ?? this.currentWeather,
      forecast: forecast ?? this.forecast,
      favorites: favorites ?? this.favorites,
      unit: unit ?? this.unit,
      themeMode: themeMode ?? this.themeMode,
      errorMessage: errorMessage,
    );
  }
}
