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
  static String? _currentBaseUrl;

  static String get currentBaseUrl => _currentBaseUrl ?? AppConstants.baseUrl;

  static Dio create({String? userAgent, String? cookie}) {
    final headers = <String, String>{
      'User-Agent': userAgent ?? AppConstants.defaultUserAgent,
    };
    if (cookie != null && cookie.isNotEmpty) {
      headers['Cookie'] = cookie;
    }

    final dio = Dio(BaseOptions(
      baseUrl: currentBaseUrl,
      connectTimeout: const Duration(seconds: 15),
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
      // 如果连接失败，尝试其他镜像站点
      if (e.type == DioExceptionType.connectionError ||
          e.type == DioExceptionType.connectionTimeout) {
        return await _tryMirrors(dio, path, queryParameters: queryParameters);
      }
      throw _handleDioError(e);
    }
  }

  static Future<Response> _tryMirrors(Dio originalDio, String path,
      {Map<String, dynamic>? queryParameters}) async {
    for (final mirror in AppConstants.mirrorSites) {
      if (mirror == currentBaseUrl) continue;
      
      try {
        if (kDebugMode) {
          print('Trying mirror: $mirror');
        }
        
        final mirrorDio = Dio(BaseOptions(
          baseUrl: mirror,
          connectTimeout: const Duration(seconds: 10),
          receiveTimeout: const Duration(seconds: 30),
          headers: originalDio.options.headers,
        ));
        
        final response = await mirrorDio.get(path, queryParameters: queryParameters);
        
        // 成功连接，更新当前使用的站点
        _currentBaseUrl = mirror;
        if (kDebugMode) {
          print('Connected to mirror: $mirror');
        }
        
        return response;
      } catch (e) {
        if (kDebugMode) {
          print('Mirror $mirror failed: $e');
        }
        continue;
      }
    }
    
    throw const NetworkError(message: 'All mirror sites are unavailable. Please check your network or use a VPN.');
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
