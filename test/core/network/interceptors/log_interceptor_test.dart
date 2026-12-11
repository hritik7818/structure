import 'dart:convert';
import 'dart:typed_data';

import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:stucture/core/network/interceptors/log_interceptor.dart';

class _StubHttpClientAdapter implements HttpClientAdapter {
  _StubHttpClientAdapter(this._handler);

  final Future<ResponseBody> Function(RequestOptions options) _handler;

  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<Uint8List>? requestStream,
    Future<void>? cancelFuture,
  ) => _handler(options);

  @override
  void close({bool force = false}) {}
}

void main() {
  test('logs request and response with elapsed time and redacted body', () async {
    final infoLogs = <String>[];
    final errorLogs = <String>[];

    final dio = Dio(BaseOptions(baseUrl: 'https://api.example.com'))
      ..httpClientAdapter = _StubHttpClientAdapter((options) async {
        return ResponseBody.fromString(
          jsonEncode({'accessToken': 'secret-token', 'user': 'alice'}),
          200,
          headers: const {
            Headers.contentTypeHeader: [Headers.jsonContentType],
          },
        );
      })
      ..interceptors.add(
        AppLogInterceptor(
          enabled: true,
          logRequestBody: true,
          logResponseBody: true,
          onInfo: infoLogs.add,
          onErrorLog: (message, {error, stackTrace}) => errorLogs.add(message),
        ),
      );

    await dio.post<dynamic>(
      '/auth/login',
      data: {'email': 'a@b.com', 'password': 'secret'},
    );

    expect(infoLogs, hasLength(2));
    expect(infoLogs[0], contains('--> POST https://api.example.com/auth/login'));
    expect(infoLogs[0], contains('password: ***'));
    expect(infoLogs[0], isNot(contains('secret')));
    expect(infoLogs[1], contains('<-- 200 POST https://api.example.com/auth/login'));
    expect(infoLogs[1], contains('ms)'));
    expect(infoLogs[1], contains('accessToken: ***'));
    expect(errorLogs, isEmpty);
  });

  test('logs error when request fails', () async {
    final infoLogs = <String>[];
    final errorLogs = <String>[];

    final dio = Dio(BaseOptions(baseUrl: 'https://api.example.com'))
      ..httpClientAdapter = _StubHttpClientAdapter((options) async {
        return ResponseBody.fromString('fail', 500);
      })
      ..interceptors.add(
        AppLogInterceptor(
          enabled: true,
          onInfo: infoLogs.add,
          onErrorLog: (message, {error, stackTrace}) => errorLogs.add(message),
        ),
      );

    await expectLater(dio.get<dynamic>('/profile'), throwsA(isA<DioException>()));

    expect(infoLogs, hasLength(1));
    expect(errorLogs, hasLength(1));
    expect(errorLogs.single, contains('xxx 500 GET https://api.example.com/profile'));
  });

  test('does not log when disabled', () async {
    final infoLogs = <String>[];
    final errorLogs = <String>[];

    final dio = Dio(BaseOptions(baseUrl: 'https://api.example.com'))
      ..httpClientAdapter = _StubHttpClientAdapter((options) async {
        return ResponseBody.fromString('ok', 200);
      })
      ..interceptors.add(
        AppLogInterceptor(
          enabled: false,
          onInfo: infoLogs.add,
          onErrorLog: (message, {error, stackTrace}) => errorLogs.add(message),
        ),
      );

    await dio.get<dynamic>('/profile');

    expect(infoLogs, isEmpty);
    expect(errorLogs, isEmpty);
  });
}
