import 'common.dart';

class CurrentWeatherModel {
  final WxCoord? coord;
  final List<WxWeather>? weather;
  final String? base;
  final Main? main;
  final int? visibility;
  final WxWind? wind;
  final WxClouds? clouds;
  final int? dt;
  final Sys? sys;
  final int? timezone;
  final int? id;
  final String? name;
  final int? cod;

  const CurrentWeatherModel({
    this.coord,
    this.weather,
    this.base,
    this.main,
    this.visibility,
    this.wind,
    this.clouds,
    this.dt,
    this.sys,
    this.timezone,
    this.id,
    this.name,
    this.cod,
  });

  factory CurrentWeatherModel.fromJson(Map<String, dynamic> json) {
    return CurrentWeatherModel(
      coord: json['coord'] != null ? WxCoord.fromJson(json['coord']) : null,
      weather: (json['weather'] as List?)
          ?.map((e) => WxWeather.fromJson(e))
          .toList(),
      base: json['base'] as String?,
      main: json['main'] != null ? Main.fromJson(json['main']) : null,
      visibility: (json['visibility'] as num?)?.toInt(),
      wind: json['wind'] != null ? WxWind.fromJson(json['wind']) : null,
      clouds: json['clouds'] != null ? WxClouds.fromJson(json['clouds']) : null,
      dt: (json['dt'] as num?)?.toInt(),
      sys: json['sys'] != null ? Sys.fromJson(json['sys']) : null,
      timezone: (json['timezone'] as num?)?.toInt(),
      id: (json['id'] as num?)?.toInt(),
      name: json['name'] as String?,
      cod: (json['cod'] as num?)?.toInt(),
    );
  }
}

class Main {
  final double? temp;
  final double? feelsLike;
  final double? tempMin;
  final double? tempMax;
  final int? pressure;
  final int? humidity;
  final int? seaLevel;
  final int? grndLevel;

  const Main({
    this.temp,
    this.feelsLike,
    this.tempMin,
    this.tempMax,
    this.pressure,
    this.humidity,
    this.seaLevel,
    this.grndLevel,
  });

  factory Main.fromJson(Map<String, dynamic> json) {
    return Main(
      temp: (json['temp'] as num?)?.toDouble(),
      feelsLike: (json['feels_like'] as num?)?.toDouble(),
      tempMin: (json['temp_min'] as num?)?.toDouble(),
      tempMax: (json['temp_max'] as num?)?.toDouble(),
      pressure: (json['pressure'] as num?)?.toInt(),
      humidity: (json['humidity'] as num?)?.toInt(),
      seaLevel: (json['sea_level'] as num?)?.toInt(),
      grndLevel: (json['grnd_level'] as num?)?.toInt(),
    );
  }
}

class Sys {
  final String? country;
  final int? sunrise;
  final int? sunset;
  const Sys({this.country, this.sunrise, this.sunset});
  factory Sys.fromJson(Map<String, dynamic> json) => Sys(
        country: json['country'] as String?,
        sunrise: (json['sunrise'] as num?)?.toInt(),
        sunset: (json['sunset'] as num?)?.toInt(),
      );
}
