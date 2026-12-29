import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import 'package:health192_patient/core/config/env.dart';
import 'package:health192_patient/core/network/auth_interceptor.dart';
import 'package:health192_patient/core/network/error_interceptor.dart';
import 'package:health192_patient/core/network/refresh_interceptor.dart';
import 'package:health192_patient/core/security/secure_token_storage.dart';

class DioClient {
  late final Dio dio;

  DioClient({
    required SecureTokenStorage tokenStorage,
    required VoidCallback onLogoutRequired,
  }) {
    dio = Dio(
      BaseOptions(
        baseUrl: Env.apiBaseUrl,
        connectTimeout: Duration(milliseconds: Env.connectTimeoutMs),
        receiveTimeout: Duration(milliseconds: Env.receiveTimeoutMs),
        headers: {
          'Content-Type': 'application/json',
          'Accept': 'application/json',
        },
      ),
    );

    dio.interceptors.add(AuthInterceptor(tokenStorage));
    dio.interceptors.add(RefreshInterceptor(
      tokenStorage: tokenStorage,
      refreshDio: Dio(BaseOptions(baseUrl: Env.apiBaseUrl)),
      onLogoutRequired: onLogoutRequired,
    ));
    dio.interceptors.add(ErrorInterceptor());

    if (Env.enableLogs) {
      dio.interceptors.add(LogInterceptor(
        request: true,
        requestHeader: true,
        requestBody: true,
        responseHeader: true,
        responseBody: true,
        error: true,
      ));
    }
  }
}
