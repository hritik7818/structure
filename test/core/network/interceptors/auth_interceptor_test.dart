import 'dart:convert';
import 'dart:typed_data';

import 'package:dio/dio.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:stucture/core/network/api_endpoints.dart';
import 'package:stucture/core/network/interceptors/auth_interceptor.dart';
import 'package:stucture/core/storage/storage_keys.dart';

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

ResponseBody _jsonBody(Map<String, dynamic> data, {int statusCode = 200}) =>
    ResponseBody.fromString(
      jsonEncode(data),
      statusCode,
      headers: const {
        Headers.contentTypeHeader: [Headers.jsonContentType],
      },
    );

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late FlutterSecureStorage storage;
  late Dio dio;
  late Dio refreshDio;
  var sessionExpiredCount = 0;

  void setupWithHandler(
    Future<ResponseBody> Function(RequestOptions options) handler,
  ) {
    final adapter = _StubHttpClientAdapter(handler);
    final baseOptions = BaseOptions(baseUrl: 'https://api.example.com');
    dio = Dio(baseOptions)..httpClientAdapter = adapter;
    refreshDio = Dio(baseOptions)..httpClientAdapter = adapter;
    dio.interceptors.add(
      AuthInterceptor(
        storage: storage,
        refreshDio: refreshDio,
        onSessionExpired: () => sessionExpiredCount++,
      ),
    );
  }

  setUp(() {
    sessionExpiredCount = 0;
    FlutterSecureStorage.setMockInitialValues({});
    storage = const FlutterSecureStorage();
  });

  test('attaches Bearer token for protected endpoints and skips login', () async {
    await storage.write(key: StorageKeys.accessToken, value: 'token-123');
    final capturedAuth = <String, String?>{};

    setupWithHandler((options) async {
      capturedAuth[options.path] = options.headers['Authorization'] as String?;
      return _jsonBody({'ok': true});
    });

    await dio.post<dynamic>(ApiEndpoints.login);
    await dio.get<dynamic>(ApiEndpoints.profile);

    expect(capturedAuth[ApiEndpoints.login], isNull);
    expect(capturedAuth[ApiEndpoints.profile], 'Bearer token-123');
  });

  test('refreshes expired token on 401 and retries original request', () async {
    await storage.write(key: StorageKeys.accessToken, value: 'expired-token');
    await storage.write(key: StorageKeys.refreshToken, value: 'refresh-1');

    var profileCalls = 0;
    setupWithHandler((options) async {
      if (options.path == ApiEndpoints.refreshToken) {
        return _jsonBody({
          'accessToken': 'fresh-token',
          'refreshToken': 'refresh-2',
        });
      }

      if (options.path == ApiEndpoints.profile) {
        profileCalls++;
        if (options.headers['Authorization'] == 'Bearer expired-token') {
          return _jsonBody({'message': 'expired'}, statusCode: 401);
        }
        return _jsonBody({'id': '1'});
      }

      return _jsonBody({}, statusCode: 404);
    });

    final response = await dio.get<Map<String, dynamic>>(ApiEndpoints.profile);

    expect(profileCalls, 2);
    expect(response.data, {'id': '1'});
    expect(await storage.read(key: StorageKeys.accessToken), 'fresh-token');
    expect(await storage.read(key: StorageKeys.refreshToken), 'refresh-2');
    expect(sessionExpiredCount, 0);
  });

  test('clears tokens and notifies when refresh returns 401', () async {
    await storage.write(key: StorageKeys.accessToken, value: 'expired-token');
    await storage.write(key: StorageKeys.refreshToken, value: 'bad-refresh');

    setupWithHandler((options) async {
      return _jsonBody({'message': 'unauthorized'}, statusCode: 401);
    });

    await expectLater(
      dio.get<dynamic>(ApiEndpoints.profile),
      throwsA(isA<DioException>()),
    );

    expect(await storage.read(key: StorageKeys.accessToken), isNull);
    expect(await storage.read(key: StorageKeys.refreshToken), isNull);
    expect(sessionExpiredCount, 1);
  });
}
