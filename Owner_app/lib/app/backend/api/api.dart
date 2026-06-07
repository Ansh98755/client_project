import 'dart:io';
import 'package:dio/dio.dart' as dio_lib;
import 'package:flutter/foundation.dart';
import 'package:get/get.dart';
import 'package:image_picker/image_picker.dart';
import 'package:owner/app/backend/api/exceptions.dart';
import 'package:owner/app/backend/api/interceptors/auth_interceptor.dart';
import 'package:owner/app/backend/api/interceptors/error_interceptor.dart';
import 'package:owner/app/backend/api/interceptors/logging_interceptor.dart';

class ApiService extends GetxService {
  final String appBaseUrl;
  static const String connectionIssue = 'Connection failed!';

  late final dio_lib.Dio _dio;

  ApiService({required this.appBaseUrl});

  @override
  void onInit() {
    _dio = dio_lib.Dio(
      dio_lib.BaseOptions(
        baseUrl: appBaseUrl.endsWith('/') ? appBaseUrl : '$appBaseUrl/',
        connectTimeout: const Duration(seconds: 30),
        receiveTimeout: const Duration(seconds: 30),
        headers: {'Content-Type': 'application/json'},
      ),
    );
    _dio.interceptors.add(AuthInterceptor());
    if (kDebugMode) {
      _dio.interceptors.add(LoggingInterceptor());
    }
    _dio.interceptors.add(ErrorInterceptor());
    super.onInit();
  }

  Future<Response> getPublic(String uri) async {
    try {
      final res = await _dio.get(uri);
      return _toGetxResponse(res);
    } catch (e) {
      return _handleError(e);
    }
  }

  Future<Response> getPrivate(String uri, String token) async {
    try {
      final res = await _dio.get(
        uri,
        options: dio_lib.Options(headers: {'Authorization': 'Bearer $token'}),
      );
      return _toGetxResponse(res);
    } catch (e) {
      return _handleError(e);
    }
  }

  Future<Response> postPublic(String uri, dynamic body, {Map<String, String>? headers}) async {
    try {
      final res = await _dio.post(uri, data: body);
      return _toGetxResponse(res);
    } catch (e) {
      return _handleError(e);
    }
  }

  Future<Response> postPrivate(String uri, dynamic body, String token) async {
    try {
      final res = await _dio.post(
        uri,
        data: body,
        options: dio_lib.Options(headers: {'Authorization': 'Bearer $token'}),
      );
      return _toGetxResponse(res);
    } catch (e) {
      return _handleError(e);
    }
  }

  Future<Response> logout(String uri, String token) async {
    try {
      final res = await _dio.post(
        uri,
        options: dio_lib.Options(headers: {'Authorization': 'Bearer $token'}),
      );
      return _toGetxResponse(res);
    } catch (e) {
      return _handleError(e);
    }
  }

  Future<Response> uploadFiles(String uri, List<MultipartBody> multipartBody) async {
    try {
      final formData = dio_lib.FormData();
      for (final part in multipartBody) {
        final file = File(part.file.path);
        formData.files.add(MapEntry(
          part.key,
          await dio_lib.MultipartFile.fromFile(
            file.path,
            filename: file.path.split('/').last,
          ),
        ));
      }
      final res = await _dio.post(
        uri,
        data: formData,
        options: dio_lib.Options(contentType: 'multipart/form-data'),
      );
      return _toGetxResponse(res);
    } catch (e) {
      return _handleError(e);
    }
  }

  Future<Response> uploadFilesPrivate(
      String uri, List<MultipartBody> multipartBody, String token) async {
    try {
      final formData = dio_lib.FormData();
      for (final part in multipartBody) {
        final file = File(part.file.path);
        formData.files.add(MapEntry(
          part.key,
          await dio_lib.MultipartFile.fromFile(
            file.path,
            filename: file.path.split('/').last,
          ),
        ));
      }
      final res = await _dio.post(
        uri,
        data: formData,
        options: dio_lib.Options(
          contentType: 'multipart/form-data',
          headers: {'Authorization': 'Bearer $token'},
        ),
      );
      return _toGetxResponse(res);
    } catch (e) {
      return _handleError(e);
    }
  }

  // ── Helpers ──────────────────────────────────────────────────────────────

  Response _toGetxResponse(dio_lib.Response dioResponse) {
    final headers = dioResponse.headers.map.map(
      (key, values) => MapEntry(key, values.join(', ')),
    );
    return Response(
      body: dioResponse.data,
      bodyString: dioResponse.data?.toString(),
      headers: headers,
      statusCode: dioResponse.statusCode,
      statusText: dioResponse.statusMessage,
    );
  }

  Response _handleError(Object e) {
    if (e is dio_lib.DioException) {
      if (e.error is ApiException) {
        final ex = e.error as ApiException;
        return Response(statusCode: ex.statusCode ?? 0, statusText: ex.message);
      }
      // Fallback: map directly in case the interceptor didn't fire
      final ex = ErrorInterceptor.mapDioException(e);
      return Response(statusCode: ex.statusCode ?? 0, statusText: ex.message);
    }
    return const Response(statusCode: 1, statusText: connectionIssue);
  }
}

class MultipartBody {
  String key;
  XFile file;
  MultipartBody(this.key, this.file);
}
