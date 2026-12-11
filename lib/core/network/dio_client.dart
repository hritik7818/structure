import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:stucture/core/network/interceptors/auth_interceptor.dart';
import 'package:stucture/core/network/interceptors/log_interceptor.dart';
import 'package:stucture/core/storage/secured_storage.dart';

final dioProvider = Provider<Dio>((ref) {
  const baseUrl = String.fromEnvironment('API_BASE_URL');

  if (baseUrl.isEmpty) {
    throw StateError('API_BASE_URL is not configured');
  }

  final baseOptions = BaseOptions(
    baseUrl: baseUrl,
    connectTimeout: const Duration(seconds: 15),
    receiveTimeout: const Duration(seconds: 30),
    sendTimeout: const Duration(seconds: 30),
    headers: const {'Accept': 'application/json'},
    responseType: ResponseType.json,
  );

  final dio = Dio(baseOptions);
  final refreshDio = Dio(baseOptions);

  dio.interceptors.add(
    AuthInterceptor(
      storage: ref.watch(secureStorageProvider),
      refreshDio: refreshDio,
      onSessionExpired: () => ref.read(sessionExpiredProvider.notifier).notify(),
    ),
  );

  if (kDebugMode) {
    dio.interceptors.add(AppLogInterceptor());
  }

  ref.onDispose(() {
    dio.close(force: true);
    refreshDio.close(force: true);
  });

  return dio;
});
