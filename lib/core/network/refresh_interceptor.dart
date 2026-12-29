import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import 'package:health192_patient/core/config/env.dart';
import 'package:health192_patient/core/constants/api_endpoints.dart';
import 'package:health192_patient/core/security/secure_token_storage.dart';

class RefreshInterceptor extends Interceptor {
  final SecureTokenStorage tokenStorage;
  final Dio refreshDio;
  final VoidCallback onLogoutRequired;

  bool _isRefreshing = false;
  final List<void Function(String newAccessToken)> _refreshSubscribers = [];

  RefreshInterceptor({
    required this.tokenStorage,
    required this.refreshDio,
    required this.onLogoutRequired,
  });

  @override
  Future<void> onError(DioException err, ErrorInterceptorHandler handler) async {
    final path = err.requestOptions.path;
    final isAuthEndpoint = path.contains(ApiEndpoints.refreshToken) ||
        path.contains(ApiEndpoints.logout) ||
        path.contains(ApiEndpoints.sendOtp) ||
        path.contains(ApiEndpoints.verifyOtp);

    if (err.response?.statusCode == 401 && !isAuthEndpoint) {
      final refreshToken = await tokenStorage.getRefreshToken();
      if (refreshToken == null || refreshToken.isEmpty) {
        await tokenStorage.clearAllTokens();
        onLogoutRequired();
        return handler.next(err);
      }

      if (_isRefreshing) {
        _refreshSubscribers.add((newAccessToken) async {
          err.requestOptions.headers['Authorization'] = 'Bearer $newAccessToken';
          try {
            final response = await refreshDio.fetch(err.requestOptions);
            handler.resolve(response);
          } on DioException catch (e) {
            handler.reject(e);
          }
        });
        return;
      }

      _isRefreshing = true;

      try {
        final response = await refreshDio.post(
          '${Env.apiBaseUrl}${ApiEndpoints.refreshToken}',
          data: {'refresh': refreshToken},
        );

        if (response.statusCode == 200 && response.data != null) {
          final newAccessToken = response.data['access'] as String;
          final newRefreshToken = response.data['refresh'] as String?;

          tokenStorage.setAccessToken(newAccessToken);
          if (newRefreshToken != null) {
            await tokenStorage.saveRefreshToken(newRefreshToken);
          }

          _isRefreshing = false;
          _onRefreshSuccess(newAccessToken);

          err.requestOptions.headers['Authorization'] = 'Bearer $newAccessToken';
          final retriedResponse = await refreshDio.fetch(err.requestOptions);
          return handler.resolve(retriedResponse);
        }
      } catch (e) {
        _isRefreshing = false;
        _refreshSubscribers.clear();
        await tokenStorage.clearAllTokens();
        onLogoutRequired();
        return handler.next(err);
      }
    }

    return handler.next(err);
  }

  void _onRefreshSuccess(String newAccessToken) {
    for (var callback in _refreshSubscribers) {
      callback(newAccessToken);
    }
    _refreshSubscribers.clear();
  }
}
