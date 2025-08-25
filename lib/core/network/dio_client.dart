import 'package:dio/dio.dart';
import 'package:dio/io.dart';
import 'package:weather_info/config/env.dart';

class DioClient extends DioForNative {
  String? _authToken;

  void setToken(String token) {
    _authToken = token;
  }

  DioClient() : super() {
    options = BaseOptions(
      baseUrl: 'https://api.openweathermap.org/data/2.5',
      responseType: ResponseType.json,
      connectTimeout: const Duration(seconds: 15),
      receiveTimeout: const Duration(seconds: 15),
      headers: {
        'accept': 'application/json',
      },
    );

    interceptors.add(
      InterceptorsWrapper(
        onRequest: (options, handler) {
          if (_authToken != null) {
            options.headers
                .putIfAbsent('Authorization', () => 'Bearer $_authToken');
          }
          options.queryParameters
              .putIfAbsent('appid', () => Env.openWeatherApiKey);
          return handler.next(options);
        },
      ),
    );
    interceptors.add(
      LogInterceptor(
        request: false,
        requestHeader: false,
        requestBody: true,
        responseHeader: false,
        responseBody: true,
      ),
    );
  }
}
