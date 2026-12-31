import 'package:dio/dio.dart';

class ApiException implements Exception {
  const ApiException({
    required this.message,
    this.statusCode,
    this.code,
  });

  final String message;
  final int? statusCode;
  final String? code;

  factory ApiException.fromDioException(DioException error) {
    final response = error.response;
    final statusCode = response?.statusCode;
    final data = response?.data;

    String message = 'Something went wrong. Please try again.';
    String? code;

    if (data is Map<String, dynamic>) {
      final dynamic errors = data['errors'];
      String? firstValidationError;
      if (errors is Map<String, dynamic>) {
        for (final entry in errors.values) {
          if (entry is List && entry.isNotEmpty && entry.first is String) {
            firstValidationError = entry.first as String;
            break;
          }
        }
      }

      final dynamic serverMsg = firstValidationError ??
          data['message'] ??
          data['detail'] ??
          data['title'] ??
          data['error'];
      if (serverMsg is String && serverMsg.trim().isNotEmpty) {
        message = serverMsg.trim();
      }
      if (data['code'] is String) {
        code = data['code'] as String;
      }
    } else if (error.type == DioExceptionType.connectionTimeout ||
        error.type == DioExceptionType.receiveTimeout ||
        error.type == DioExceptionType.sendTimeout) {
      message = 'Connection timed out. Please check your internet.';
    } else if (error.type == DioExceptionType.connectionError) {
      message = 'Unable to reach the server. Please check your connection.';
    }

    return ApiException(
      message: message,
      statusCode: statusCode,
      code: code,
    );
  }

  @override
  String toString() => message;
}
