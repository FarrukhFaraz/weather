class AppConstants {
  static const String appName = 'Weather Info';
  static const String openWeatherBaseUrl =
      'https://api.openweathermap.org/data/2.5';
}

class PrefKeys {
  static const String favorites = 'favorites';
  static const String unit = 'unit'; // 'C' or 'F'
  static const String theme = 'theme'; // 'light' or 'dark'
}

class RouteNames {
  static const String weather = '/weather';
  static const String search = '/search';
  static const String favorites = '/favorites';
}
