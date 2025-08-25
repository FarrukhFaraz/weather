class WxCoord {
  final double? lon;
  final double? lat;
  const WxCoord({this.lon, this.lat});
  factory WxCoord.fromJson(Map<String, dynamic> json) => WxCoord(
        lon: (json['lon'] as num?)?.toDouble(),
        lat: (json['lat'] as num?)?.toDouble(),
      );
}

class WxWeather {
  final int? id;
  final String? main;
  final String? description;
  final String? icon;
  const WxWeather({this.id, this.main, this.description, this.icon});
  factory WxWeather.fromJson(Map<String, dynamic> json) => WxWeather(
        id: (json['id'] as num?)?.toInt(),
        main: json['main'] as String?,
        description: json['description'] as String?,
        icon: json['icon'] as String?,
      );
}

class WxClouds {
  final int? all;
  const WxClouds({this.all});
  factory WxClouds.fromJson(Map<String, dynamic> json) => WxClouds(
        all: (json['all'] as num?)?.toInt(),
      );
}

class WxWind {
  final double? speed;
  final int? deg;
  final double? gust;
  const WxWind({this.speed, this.deg, this.gust});
  factory WxWind.fromJson(Map<String, dynamic> json) => WxWind(
        speed: (json['speed'] as num?)?.toDouble(),
        deg: (json['deg'] as num?)?.toInt(),
        gust: (json['gust'] as num?)?.toDouble(),
      );
}
