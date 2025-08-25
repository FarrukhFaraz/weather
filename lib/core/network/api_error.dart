import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';

class ApiError implements Exception {
  final int? code;
  final String? message;

  ApiError({this.code, required this.message});

  factory ApiError.fromDioException(DioException dioException) {
    const String defaultMessage = 'Something went wrong. Please try again.';
    final response = dioException.response;
    if (response != null) {
      if (kDebugMode) {
        // ignore: avoid_print
        print('ApiError.fromDioException: ${response.data}');
      }
      final status = response.statusCode;
      final dynamic data = response.data;
      final String serverMessage = (data is Map<String, dynamic>)
          ? (data['message'] as String? ?? defaultMessage)
          : defaultMessage;
      switch (status) {
        case 401:
        case 404:
        case 405:
        case 500:
        case 503:
          return ApiError(code: status, message: serverMessage);
        default:
          return ApiError(code: status ?? 0, message: serverMessage);
      }
    } else if (dioException.type == DioExceptionType.unknown) {
      return ApiError(code: 503, message: 'No internet');
    } else if (dioException.type == DioExceptionType.connectionError) {
      final errorText = dioException.error.toString();
      if (errorText.contains('Failed host lookup')) {
        return ApiError(code: 503, message: 'No internet');
      } else {
        return ApiError(code: 500, message: 'Internal server error');
      }
    } else if (dioException.type == DioExceptionType.connectionTimeout ||
        dioException.type == DioExceptionType.sendTimeout ||
        dioException.type == DioExceptionType.receiveTimeout) {
      return ApiError(code: 0, message: 'Time out, try again!');
    }
    return ApiError(
        code: response?.statusCode ?? 0,
        message: dioException.message ?? defaultMessage);
  }

  @override
  String toString() => 'ApiError(code: $code, message: $message)';
}
