// ignore_for_file: avoid_print

import 'package:dio/dio.dart';

class ApiManager {
  final Dio dio;

  ApiManager()
    : dio = Dio(
        BaseOptions(
          baseUrl: 'https://mp3quran.net/api/v3/',
          connectTimeout: const Duration(seconds: 10),
          receiveTimeout: const Duration(seconds: 10),
          sendTimeout: const Duration(seconds: 10),
          headers: {
            'Content-Type': 'application/json',
            'Accept': 'application/json',
          },
        ),
      ) {
    // Add interceptors for logging and error handling
    dio.interceptors.add(
      InterceptorsWrapper(
        onRequest: (options, handler) {
          print('🚀 Sending ${options.method} request to: ${options.uri}');
          return handler.next(options);
        },
        onResponse: (response, handler) {
          print('✅ Received response: ${response.statusCode}');
          return handler.next(response);
        },
        onError: (DioException error, handler) {
          print('❌ Error: ${error.message}');
          return handler.next(error);
        },
      ),
    );
  }

  // Generic GET method
  Future<Response> get(
    String path, {
    Map<String, dynamic>? queryParameters,
    Options? options,
  }) async {
    try {
      return await dio.get(
        path,
        queryParameters: queryParameters,
        options: options,
      );
    } on DioException catch (e) {
      _handleError(e);
      rethrow;
    }
  }

  // Generic POST method
  Future<Response> post(
    String path, {
    dynamic data,
    Map<String, dynamic>? queryParameters,
    Options? options,
  }) async {
    try {
      return await dio.post(
        path,
        data: data,
        queryParameters: queryParameters,
        options: options,
      );
    } on DioException catch (e) {
      _handleError(e);
      rethrow;
    }
  }

  // Generic PUT method
  Future<Response> put(
    String path, {
    dynamic data,
    Map<String, dynamic>? queryParameters,
    Options? options,
  }) async {
    try {
      return await dio.put(
        path,
        data: data,
        queryParameters: queryParameters,
        options: options,
      );
    } on DioException catch (e) {
      _handleError(e);
      rethrow;
    }
  }

  // Generic DELETE method
  Future<Response> delete(
    String path, {
    dynamic data,
    Map<String, dynamic>? queryParameters,
    Options? options,
  }) async {
    try {
      return await dio.delete(
        path,
        data: data,
        queryParameters: queryParameters,
        options: options,
      );
    } on DioException catch (e) {
      _handleError(e);
      rethrow;
    }
  }

  // Error handling method
  void _handleError(DioException e) {
    switch (e.type) {
      case DioExceptionType.connectionTimeout:
        print('Connection timeout');
        break;
      case DioExceptionType.sendTimeout:
        print('Send timeout');
        break;
      case DioExceptionType.receiveTimeout:
        print('Receive timeout');
        break;
      case DioExceptionType.badCertificate:
        print('Bad certificate');
        break;
      case DioExceptionType.badResponse:
        print('Bad response: ${e.response?.statusCode}');
        break;
      case DioExceptionType.cancel:
        print('Request cancelled');
        break;
      case DioExceptionType.connectionError:
        print('Connection error');
        break;
      case DioExceptionType.unknown:
        print('Unknown error: ${e.message}');
        break;
    }
  }

  // Method to update headers (useful for authentication)
  void updateHeaders(Map<String, dynamic> newHeaders) {
    dio.options.headers.addAll(newHeaders);
  }

  // Method to clear specific headers
  void removeHeader(String key) {
    dio.options.headers.remove(key);
  }

  // Method to clear all headers
  void clearHeaders() {
    dio.options.headers.clear();
  }
}

// Singleton instance for easy access
final apiManager = ApiManager();
