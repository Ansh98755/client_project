import 'package:dio/dio.dart';
import 'package:get/get.dart';
import 'package:owner/app/helper/shared_pref.dart';

/// Automatically injects the Bearer token for any request that doesn't
/// already have an Authorization header.
class AuthInterceptor extends Interceptor {
  @override
  void onRequest(RequestOptions options, RequestInterceptorHandler handler) {
    if (!options.headers.containsKey('Authorization')) {
      final token = Get.find<SharedPreferencesManager>().getString('token');
      if (token != null && token.isNotEmpty) {
        options.headers['Authorization'] = 'Bearer $token';
      }
    }
    handler.next(options);
  }
}
