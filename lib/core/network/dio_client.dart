import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:flutter_open_lib/core/constants/app_constants.dart';
import 'package:flutter_open_lib/core/errors/app_error.dart';
import 'package:flutter_open_lib/features/settings/domain/usecases/manage_settings.dart';

final dioProvider = Provider<Dio>((ref) {
  final settings = ref.watch(manageSettingsProvider);
  return DioClient.create(
    userAgent: settings.getUserAgent(),
    cookie: settings.getCookie(),
  );
});

class DioClient {
  static final Connectivity _connectivity = Connectivity();

  static Dio create({String? userAgent, String? cookie}) {
    final headers = <String, String>{
      'User-Agent': userAgent ?? AppConstants.defaultUserAgent,
    };
    if (cookie != null && cookie.isNotEmpty) {
      headers['Cookie'] = cookie;
    }

    final dio = Dio(BaseOptions(
      baseUrl: AppConstants.baseUrl,
      connectTimeout: const Duration(seconds: 30),
      receiveTimeout: const Duration(seconds: 30),
      headers: headers,
    ));

    if (kDebugMode) {
      dio.interceptors.add(LogInterceptor(
        requestBody: true,
        responseBody: true,
      ));
    }

    return dio;
  }

  static Future<Response> get(Dio dio, String path,
      {Map<String, dynamic>? queryParameters}) async {
    try {
      final connectivity = await _connectivity.checkConnectivity();
      if (connectivity.contains(ConnectivityResult.none)) {
        throw const NetworkError(message: 'No internet connection');
      }
      return await dio.get(path, queryParameters: queryParameters);
    } on DioException catch (e) {
      throw _handleDioError(e);
    }
  }

  static AppError _handleDioError(DioException error) {
    switch (error.type) {
      case DioExceptionType.connectionTimeout:
      case DioExceptionType.sendTimeout:
      case DioExceptionType.receiveTimeout:
        return const NetworkError(message: 'Connection timeout');
      case DioExceptionType.connectionError:
        return const NetworkError(message: 'No internet connection');
      case DioExceptionType.badResponse:
        return NetworkError(
            message: 'Server error: ${error.response?.statusCode}');
      default:
        return NetworkError(message: 'Network error: ${error.message}');
    }
  }
}
