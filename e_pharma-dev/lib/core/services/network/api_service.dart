import 'package:dio/dio.dart';
import 'package:e_pharma/core/configs/api_config.dart';
import 'package:e_pharma/core/globals_settings.dart';
import 'package:e_pharma/core/services/shared_preference_service.dart';
import 'package:flutter/foundation.dart';
import 'api_response.dart';

/// Shared HTTP client wrapper built on [Dio] with optional Bearer auth
/// injection and unified [ApiResponse] error handling.
class ApiService {
  late final Dio dio;

  ApiService({Dio? dioClient}) {
    dio = dioClient ??
        Dio(
          BaseOptions(
            baseUrl: ApiConfig.BASE_URL,
            connectTimeout: const Duration(seconds: 30),
            receiveTimeout: const Duration(seconds: 30),
            headers: const {'Accept': 'application/json'},
          ),
        );

    if (dioClient == null) {
      dio.interceptors.add(
        InterceptorsWrapper(
          onRequest: (options, handler) async {
            if (!options.headers.containsKey('Authorization')) {
              final token = await _resolveToken();
              if (token != null && token.isNotEmpty) {
                options.headers['Authorization'] = 'Bearer $token';
              }
            }
            handler.next(options);
          },
        ),
      );

      if (kDebugMode) {
        dio.interceptors.add(
          LogInterceptor(
            request: true,
            requestHeader: true,
            requestBody: true,
            responseHeader: true,
            responseBody: true,
            error: true,
          ),
        );
      }
    }
  }

  Future<String?> _resolveToken() async {
    if (JWT_TOKEN.isNotEmpty) {
      return JWT_TOKEN;
    }
    return SharedPrefService.getToken();
  }

  /// Sends a GET request to [endpoint] and normalizes the result into [ApiResponse].
  Future<ApiResponse<dynamic>> get(
    String endpoint, {
    Map<String, dynamic>? queryParameters,
    Options? options,
    CancelToken? cancelToken,
  }) {
    return _request(
      () => dio.get(
        endpoint,
        queryParameters: queryParameters,
        options: options,
        cancelToken: cancelToken,
      ),
    );
  }

  /// Sends a POST request to [endpoint] and normalizes the result into [ApiResponse].
  Future<ApiResponse<dynamic>> post(
    String endpoint, {
    dynamic data,
    Map<String, dynamic>? queryParameters,
    Options? options,
    CancelToken? cancelToken,
  }) {
    return _request(
      () => dio.post(
        endpoint,
        data: data,
        queryParameters: queryParameters,
        options: options,
        cancelToken: cancelToken,
      ),
    );
  }

  Future<ApiResponse<dynamic>> _request(
    Future<Response<dynamic>> Function() call,
  ) async {
    try {
      final response = await call();
      final body = response.data;

      if (body is Map<String, dynamic>) {
        final bool isSuccess = body['success'] as bool? ?? true;
        final String message =
            body['message']?.toString() ?? (isSuccess ? 'Success' : 'Request failed');
        if (!isSuccess) {
          return ApiResponse.error(message);
        }
        return ApiResponse.success(body, message: message);
      }

      return ApiResponse.success(body);
    } on DioException catch (e) {
      return ApiResponse.error(_mapDioError(e));
    } catch (e) {
      return ApiResponse.error('Unexpected error: $e');
    }
  }

  String _mapDioError(DioException error) {
    final responseData = error.response?.data;
    if (responseData is Map<String, dynamic>) {
      final serverMessage = responseData['message']?.toString();
      if (serverMessage != null && serverMessage.isNotEmpty) {
        return serverMessage;
      }
    }

    switch (error.type) {
      case DioExceptionType.connectionTimeout:
      case DioExceptionType.sendTimeout:
      case DioExceptionType.receiveTimeout:
      case DioExceptionType.transformTimeout:
        return 'Connection timed out. Please try again.';
      case DioExceptionType.connectionError:
        return 'No internet connection. Please check your network.';
      case DioExceptionType.badResponse:
        final statusCode = error.response?.statusCode;
        return 'Server error (${statusCode ?? 'unknown'}). Please try again.';
      case DioExceptionType.cancel:
        return 'Request was cancelled.';
      case DioExceptionType.badCertificate:
      case DioExceptionType.unknown:
        return error.message ?? 'Network request failed. Please try again.';
    }
  }
}
