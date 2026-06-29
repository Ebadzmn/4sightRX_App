import 'dart:io';

import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';

import 'api_endpoints.dart';
import 'api_interceptor.dart';
import 'network_exception.dart';
import '../services/storage_service.dart';

/// Central Dio-based network caller.
class ApiClient {
  ApiClient._() : _dio = buildDio();

  // ── Singleton ──────────────────────────────────────────────────────────────
  static final ApiClient instance = ApiClient._();

  final Dio _dio;

  // ══════════════════════════════════════════════════════════════════════════
  // HTTP METHODS
  // ══════════════════════════════════════════════════════════════════════════

  /// GET request.
  Future<Response<dynamic>> get(
    String url, {
    Map<String, dynamic>? query,
    Options? options,
  }) async {
    try {
      return await _dio.get(url, queryParameters: query, options: options);
    } on DioException catch (e) {
      throw NetworkException.fromDioError(e);
    }
  }

  /// POST request.
  Future<Response<dynamic>> post(
    String url, {
    dynamic body,
    Map<String, dynamic>? query,
    Options? options,
  }) async {
    try {
      return await _dio.post(
        url,
        data: body,
        queryParameters: query,
        options: options,
      );
    } on DioException catch (e) {
      throw NetworkException.fromDioError(e);
    }
  }

  /// PUT request.
  Future<Response<dynamic>> put(
    String url, {
    dynamic body,
    Map<String, dynamic>? query,
    Options? options,
  }) async {
    try {
      return await _dio.put(
        url,
        data: body,
        queryParameters: query,
        options: options,
      );
    } on DioException catch (e) {
      throw NetworkException.fromDioError(e);
    }
  }

  /// PATCH request.
  Future<Response<dynamic>> patch(
    String url, {
    dynamic body,
    Map<String, dynamic>? query,
    Options? options,
  }) async {
    try {
      return await _dio.patch(
        url,
        data: body,
        queryParameters: query,
        options: options,
      );
    } on DioException catch (e) {
      throw NetworkException.fromDioError(e);
    }
  }

  /// DELETE request.
  Future<Response<dynamic>> delete(
    String url, {
    dynamic body,
    Map<String, dynamic>? query,
    Options? options,
  }) async {
    try {
      return await _dio.delete(
        url,
        data: body,
        queryParameters: query,
        options: options,
      );
    } on DioException catch (e) {
      throw NetworkException.fromDioError(e);
    }
  }

  /// Download a file to disk.
  Future<void> download(
    String url,
    String savePath, {
    ProgressCallback? onReceiveProgress,
  }) async {
    try {
      await _dio.download(url, savePath, onReceiveProgress: onReceiveProgress);
    } on DioException catch (e) {
      throw NetworkException.fromDioError(e);
    }
  }

  // ══════════════════════════════════════════════════════════════════════════
  // MULTIPART / FILE UPLOAD
  // ══════════════════════════════════════════════════════════════════════════

  /// POST with multipart form-data.
  Future<Response<dynamic>> postMultipart(
    String url, {
    Map<String, dynamic>? fields,
    Map<String, dynamic>? files, // Changed from Map<String, File>?
    Map<String, dynamic>? query,
  }) async {
    try {
      final formData = FormData();

      if (fields != null) {
        fields.forEach((key, value) {
          formData.fields.add(MapEntry(key, value.toString()));
        });
      }

      if (files != null) {
        for (final entry in files.entries) {
          final value = entry.value;
          if (value is File) {
            formData.files.add(
              MapEntry(
                entry.key,
                await MultipartFile.fromFile(
                  value.path,
                  filename: value.uri.pathSegments.last,
                ),
              ),
            );
          } else if (value is List<File>) {
            for (final f in value) {
              formData.files.add(
                MapEntry(
                  entry.key,
                  await MultipartFile.fromFile(
                    f.path,
                    filename: f.uri.pathSegments.last,
                  ),
                ),
              );
            }
          }
        }
      }

      return await _dio.post(
        url,
        data: formData,
        queryParameters: query,
        options: Options(headers: {'Content-Type': 'multipart/form-data'}),
      );
    } on DioException catch (e) {
      throw NetworkException.fromDioError(e);
    }
  }

  /// PATCH with multipart form-data.
  Future<Response<dynamic>> patchMultipart(
    String url, {
    Map<String, dynamic>? fields,
    Map<String, File>? files,
    Map<String, dynamic>? query,
  }) async {
    try {
      final formMap = <String, dynamic>{};

      if (fields != null) {
        formMap.addAll(fields);
      }

      if (files != null) {
        for (final entry in files.entries) {
          formMap[entry.key] = await MultipartFile.fromFile(
            entry.value.path,
            filename: entry.value.uri.pathSegments.last,
          );
        }
      }

      final formData = FormData.fromMap(formMap);

      return await _dio.patch(
        url,
        data: formData,
        queryParameters: query,
        options: Options(headers: {'Content-Type': 'multipart/form-data'}),
      );
    } on DioException catch (e) {
      throw NetworkException.fromDioError(e);
    }
  }

  // ══════════════════════════════════════════════════════════════════════════
  // HELPERS
  // ══════════════════════════════════════════════════════════════════════════

  /// Manually override the auth token (e.g. right after login).
  void setToken(String token) {
    _dio.options.headers['Authorization'] = 'Bearer $token';
  }

  /// Remove the auth token (e.g. on logout).
  void clearToken() {
    _dio.options.headers.remove('Authorization');
  }

  /// Add a custom base-level interceptor at runtime.
  void addInterceptor(Interceptor interceptor) {
    _dio.interceptors.add(interceptor);
  }
}

/// Dedicated function to build the Dio client.
Dio buildDio() {
  final dio = Dio(
    BaseOptions(
      baseUrl: ApiEndpoints.baseUrl,
      connectTimeout: const Duration(seconds: 120),
      receiveTimeout: const Duration(seconds: 120),
      headers: {
        'Accept': 'application/json',
        'Content-Type': 'application/json',
      },
    ),
  );

  final storageService = StorageService();
  dio.interceptors.add(AuthInterceptor(storageService));

  if (kDebugMode) {
    dio.interceptors.add(
      LogInterceptor(
        requestHeader: true,
        requestBody: true,
        responseHeader: true,
        responseBody: true,
      ),
    );
  }

  return dio;
}
