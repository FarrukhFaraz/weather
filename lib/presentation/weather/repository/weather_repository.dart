import 'package:dio/dio.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:weather_info/core/network/api_error.dart';
import 'package:weather_info/core/network/dio_client.dart';
import 'package:weather_info/presentation/weather/model/current_weather_model.dart';
import 'package:weather_info/presentation/weather/model/forecast_model.dart';

class WeatherRepository {
  WeatherRepository({DioClient? client}) : _client = client ?? DioClient();

  final DioClient _client;

  Future<CurrentWeatherModel> getCurrentByCity(String city) async {
    try {
      final Response response = await _client.get('/weather', queryParameters: {
        'q': city,
      });
      return CurrentWeatherModel.fromJson(
          response.data as Map<String, dynamic>);
    } on DioException catch (e) {
      throw ApiError.fromDioException(e);
    } catch (e) {
      throw ApiError(code: 0, message: e.toString());
    }
  }

  Future<CurrentWeatherModel> getCurrentByCoords(double lat, double lon) async {
    try {
      final Response response = await _client.get('/weather', queryParameters: {
        'lat': lat,
        'lon': lon,
      });
      return CurrentWeatherModel.fromJson(
          response.data as Map<String, dynamic>);
    } on DioException catch (e) {
      throw ApiError.fromDioException(e);
    } catch (e) {
      throw ApiError(code: 0, message: e.toString());
    }
  }

  Future<ForecastModel> get7DayForecast(double lat, double lon) async {
    try {
      final Response response = await _client.get('/forecast', queryParameters: {
        'lat': lat,
        'lon': lon,
      });
      return ForecastModel.fromJson(response.data);
    } on DioException catch (e) {
      throw ApiError.fromDioException(e);
    } catch (e) {
      throw ApiError(code: 0, message: e.toString());
    }
  }

  // Persistence
  Future<List<String>> loadFavorites() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getStringList('favorites') ?? <String>[];
  }

  Future<void> saveFavorites(List<String> cities) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setStringList('favorites', cities);
  }

  Future<String> loadUnit() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString('unit') ?? 'C';
  }

  Future<void> saveUnit(String unit) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('unit', unit);
  }
}
