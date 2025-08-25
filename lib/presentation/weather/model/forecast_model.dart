import 'common.dart';

class ForecastModel {
  final String? cod;
  final int? message;
  final int? cnt;
  final List<ForecastItem>? forecastItem;

  ForecastModel({
    this.cod,
    this.message,
    this.cnt,
    this.forecastItem,
  });

  factory ForecastModel.fromJson(Map<String, dynamic> json) {
    return ForecastModel(
      cod: json['cod'] as String?,
      message: json['message'] is int
          ? json['message'] as int?
          : int.tryParse(json['message']?.toString() ?? ''),
      cnt: json['cnt'] as int?,
      forecastItem: (json['list'] as List<dynamic>?)
          ?.map((e) => ForecastItem.fromJson(e as Map<String, dynamic>))
          .toList(),
    );
  }
}

class ForecastItem {
  final int? dt;
  final MainWeather? main;
  final List<WxWeather>? weather;
  final WxClouds? clouds;
  final WxWind? wind;
  final int? visibility;
  final double? pop;
  final Rain? rain;
  final Sys? sys;
  final String? dtTxt;

  ForecastItem({
    this.dt,
    this.main,
    this.weather,
    this.clouds,
    this.wind,
    this.visibility,
    this.pop,
    this.rain,
    this.sys,
    this.dtTxt,
  });

  factory ForecastItem.fromJson(Map<String, dynamic> json) {
    return ForecastItem(
      dt: json['dt'] as int?,
      main: json['main'] != null ? MainWeather.fromJson(json['main']) : null,
      weather: (json['weather'] as List<dynamic>?)
          ?.map((e) => WxWeather.fromJson(e as Map<String, dynamic>))
          .toList(),
      clouds: json['clouds'] != null ? WxClouds.fromJson(json['clouds']) : null,
      wind: json['wind'] != null ? WxWind.fromJson(json['wind']) : null,
      visibility: json['visibility'] as int?,
      pop: (json['pop'] != null) ? (json['pop'] as num?)?.toDouble() : null,
      rain: json['rain'] != null ? Rain.fromJson(json['rain']) : null,
      sys: json['sys'] != null ? Sys.fromJson(json['sys']) : null,
      dtTxt: json['dt_txt'] as String?,
    );
  }
}

class MainWeather {
  final double? temp;
  final double? feelsLike;
  final double? tempMin;
  final double? tempMax;
  final int? pressure;
  final int? humidity;

  MainWeather({
    this.temp,
    this.feelsLike,
    this.tempMin,
    this.tempMax,
    this.pressure,
    this.humidity,
  });

  factory MainWeather.fromJson(Map<String, dynamic> json) {
    return MainWeather(
      temp: (json['temp'] as num?)?.toDouble(),
      feelsLike: (json['feels_like'] as num?)?.toDouble(),
      tempMin: (json['temp_min'] as num?)?.toDouble(),
      tempMax: (json['temp_max'] as num?)?.toDouble(),
      pressure: json['pressure'] as int?,
      humidity: json['humidity'] as int?,
    );
  }
}

class Rain {
  final double? d3h;

  Rain({this.d3h});

  factory Rain.fromJson(Map<String, dynamic> json) {
    return Rain(
      d3h: (json['3h'] as num?)?.toDouble(),
    );
  }
}

class Sys {
  final String? pod;

  Sys({this.pod});

  factory Sys.fromJson(Map<String, dynamic> json) {
    return Sys(
      pod: json['pod'] as String?,
    );
  }
}
