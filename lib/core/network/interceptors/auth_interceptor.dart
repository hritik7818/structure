import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:stucture/core/network/api_endpoints.dart';
import 'package:stucture/core/storage/storage_keys.dart';

/// Increments whenever refresh fails permanently and the session must end.
final sessionExpiredProvider = NotifierProvider<SessionExpiredNotifier, int>(
  SessionExpiredNotifier.new,
);

class SessionExpiredNotifier extends Notifier<int> {
  @override
  int build() => 0;

  void notify() => state++;
}

class AuthInterceptor extends QueuedInterceptor {
  AuthInterceptor({
    required FlutterSecureStorage storage,
    required Dio refreshDio,
    VoidCallback? onSessionExpired,
  }) : _storage = storage,
       _refreshDio = refreshDio,
       _onSessionExpired = onSessionExpired;

  final FlutterSecureStorage _storage;
  final Dio _refreshDio;
  final VoidCallback? _onSessionExpired;

  static const _retriedKey = '_retried';

  bool _isPublicAuthEndpoint(String path) =>
      path == ApiEndpoints.login ||
      path == ApiEndpoints.register ||
      path == ApiEndpoints.refreshToken;

  @override
  Future<void> onRequest(
    RequestOptions options,
    RequestInterceptorHandler handler,
  ) async {
    if (_isPublicAuthEndpoint(options.path) ||
        options.headers.containsKey('Authorization')) {
      handler.next(options);
      return;
    }

    final accessToken = await _storage.read(key: StorageKeys.accessToken);
    if (accessToken != null && accessToken.isNotEmpty) {
      options.headers['Authorization'] = 'Bearer $accessToken';
    }

    handler.next(options);
  }

  @override
  Future<void> onError(
    DioException err,
    ErrorInterceptorHandler handler,
  ) async {
    final statusCode = err.response?.statusCode;
    final options = err.requestOptions;

    if (statusCode != 401 ||
        options.extra[_retriedKey] == true ||
        _isPublicAuthEndpoint(options.path) ||
        options.path == ApiEndpoints.logout) {
      handler.next(err);
      return;
    }

    final storedAccessToken = await _storage.read(key: StorageKeys.accessToken);
    final failedAuthHeader = options.headers['Authorization'] as String?;

    // Another queued request already refreshed the token while this waited.
    if (storedAccessToken != null &&
        storedAccessToken.isNotEmpty &&
        failedAuthHeader != 'Bearer $storedAccessToken') {
      await _retryWithToken(options, storedAccessToken, handler);
      return;
    }

    final refreshToken = await _storage.read(key: StorageKeys.refreshToken);
    if (refreshToken == null || refreshToken.isEmpty) {
      await _expireSession();
      handler.next(err);
      return;
    }

    try {
      final response = await _refreshDio.post<dynamic>(
        ApiEndpoints.refreshToken,
        data: {'refreshToken': refreshToken},
      );

      final data = response.data;
      final newAccessToken = data is Map<String, dynamic>
          ? data['accessToken'] as String?
          : null;
      final newRefreshToken = data is Map<String, dynamic>
          ? data['refreshToken'] as String?
          : null;

      if (newAccessToken == null || newAccessToken.isEmpty) {
        await _expireSession();
        handler.next(err);
        return;
      }

      await _storage.write(key: StorageKeys.accessToken, value: newAccessToken);
      if (newRefreshToken != null && newRefreshToken.isNotEmpty) {
        await _storage.write(
          key: StorageKeys.refreshToken,
          value: newRefreshToken,
        );
      }

      await _retryWithToken(options, newAccessToken, handler);
    } on DioException catch (refreshError) {
      final refreshStatus = refreshError.response?.statusCode;
      if (refreshStatus == 401 || refreshStatus == 403) {
        await _expireSession();
        handler.next(err);
        return;
      }
      handler.next(refreshError);
    }
  }

  Future<void> _retryWithToken(
    RequestOptions options,
    String accessToken,
    ErrorInterceptorHandler handler,
  ) async {
    options.headers['Authorization'] = 'Bearer $accessToken';
    options.extra[_retriedKey] = true;

    try {
      final response = await _refreshDio.fetch<dynamic>(options);
      handler.resolve(response);
    } on DioException catch (retryError) {
      handler.next(retryError);
    }
  }

  Future<void> _expireSession() async {
    await _storage.delete(key: StorageKeys.accessToken);
    await _storage.delete(key: StorageKeys.refreshToken);
    _onSessionExpired?.call();
  }
}
