import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import 'package:stucture/core/utils/logger.dart';

class AppLogInterceptor extends Interceptor {
  AppLogInterceptor({
    this.enabled = kDebugMode,
    this.logRequestBody = false,
    this.logResponseBody = false,
    void Function(String message)? onInfo,
    void Function(String message, {Object? error, StackTrace? stackTrace})?
    onErrorLog,
  }) : _onInfo = onInfo ?? AppLogger.info,
       _onErrorLog = onErrorLog ?? AppLogger.error;

  final bool enabled;
  final bool logRequestBody;
  final bool logResponseBody;
  final void Function(String message) _onInfo;
  final void Function(String message, {Object? error, StackTrace? stackTrace})
  _onErrorLog;

  static const _startTimeKey = '_logStartTimeMs';
  static const _sensitiveKeys = {
    'password',
    'token',
    'accesstoken',
    'refreshtoken',
    'authorization',
  };

  @override
  void onRequest(RequestOptions options, RequestInterceptorHandler handler) {
    if (enabled) {
      options.extra[_startTimeKey] = DateTime.now().millisecondsSinceEpoch;
      final buffer = StringBuffer('--> ${options.method} ${options.uri}');
      if (logRequestBody && options.data != null) {
        buffer.write(' | body: ${_sanitize(options.data)}');
      }
      _onInfo(buffer.toString());
    }
    handler.next(options);
  }

  @override
  void onResponse(
    Response<dynamic> response,
    ResponseInterceptorHandler handler,
  ) {
    if (enabled) {
      final elapsed = _elapsedSuffix(response.requestOptions);
      final buffer = StringBuffer(
        '<-- ${response.statusCode} ${response.requestOptions.method} '
        '${response.requestOptions.uri}$elapsed',
      );
      if (logResponseBody && response.data != null) {
        buffer.write(' | body: ${_sanitize(response.data)}');
      }
      _onInfo(buffer.toString());
    }
    handler.next(response);
  }

  @override
  void onError(DioException err, ErrorInterceptorHandler handler) {
    if (enabled) {
      final elapsed = _elapsedSuffix(err.requestOptions);
      final status = err.response?.statusCode?.toString() ?? err.type.name;
      _onErrorLog(
        'xxx $status ${err.requestOptions.method} '
        '${err.requestOptions.uri}$elapsed',
        error: err.message ?? err,
        stackTrace: err.stackTrace,
      );
    }
    handler.next(err);
  }

  String _elapsedSuffix(RequestOptions options) {
    final startedAt = options.extra[_startTimeKey];
    if (startedAt is! int) return '';
    final elapsedMs = DateTime.now().millisecondsSinceEpoch - startedAt;
    return ' (${elapsedMs}ms)';
  }

  Object? _sanitize(Object? value) {
    if (value is Map) {
      return value.map(
        (key, val) => MapEntry(
          key,
          _sensitiveKeys.contains(key.toString().toLowerCase())
              ? '***'
              : _sanitize(val),
        ),
      );
    }
    if (value is List) {
      return value.map(_sanitize).toList();
    }
    return value;
  }
}
