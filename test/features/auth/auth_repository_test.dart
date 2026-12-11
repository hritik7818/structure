import 'dart:convert';
import 'dart:typed_data';

import 'package:dio/dio.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:stucture/core/failure.dart';
import 'package:stucture/core/network/api_endpoints.dart';
import 'package:stucture/core/result.dart';
import 'package:stucture/core/storage/storage_keys.dart';
import 'package:stucture/core/value_objects/email.dart';
import 'package:stucture/core/value_objects/phone_number.dart';
import 'package:stucture/features/auth/auth_repository.dart';
import 'package:stucture/features/auth/user.dart';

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
  late AuthRepository repository;

  setUp(() {
    FlutterSecureStorage.setMockInitialValues({});
    storage = const FlutterSecureStorage();
    dio = Dio(BaseOptions(baseUrl: 'https://api.example.com'));
    repository = AuthRepository(dio, storage);
  });

  test('login returns Success<User> and persists tokens', () async {
    dio.httpClientAdapter = _StubHttpClientAdapter((options) async {
      expect(options.path, ApiEndpoints.login);
      return _jsonBody({
        'accessToken': 'access-1',
        'refreshToken': 'refresh-1',
        'user': {
          'id': 'user-1',
          'email': 'test@example.com',
          'phone': '+919876543210',
        },
      });
    });

    final result = await repository.login(
      email: Email.parse('test@example.com'),
      password: 'password123',
    );

    expect(result, isA<Success<User>>());
    final user = (result as Success<User>).data;
    expect(user.id, 'user-1');
    expect(user.email.value, 'test@example.com');
    expect(await storage.read(key: StorageKeys.accessToken), 'access-1');
    expect(await storage.read(key: StorageKeys.refreshToken), 'refresh-1');
  });

  test('login maps 401 to InvalidCredentialsFailure', () async {
    dio.httpClientAdapter = _StubHttpClientAdapter((options) async {
      return _jsonBody({'message': 'Invalid credentials'}, statusCode: 401);
    });

    final result = await repository.login(
      email: Email.parse('test@example.com'),
      password: 'wrong-password',
    );

    expect(result, isA<Err<User>>());
    expect((result as Err<User>).failure, isA<InvalidCredentialsFailure>());
  });

  test('register returns Success<User>', () async {
    dio.httpClientAdapter = _StubHttpClientAdapter((options) async {
      expect(options.path, ApiEndpoints.register);
      return _jsonBody({
        'accessToken': 'access-reg',
        'user': {
          'id': 'user-2',
          'email': 'new@example.com',
          'phone': '+14155552671',
        },
      });
    });

    final result = await repository.register(
      email: Email.parse('new@example.com'),
      phone: PhoneNumber.parse('+14155552671'),
      password: 'password123',
    );

    expect(result, isA<Success<User>>());
    expect((result as Success<User>).data.id, 'user-2');
    expect(await storage.read(key: StorageKeys.accessToken), 'access-reg');
  });

  test('restoreSession returns Success(null) without stored token', () async {
    final result = await repository.restoreSession();

    expect(result, isA<Success<User?>>());
    expect((result as Success<User?>).data, isNull);
  });

  test('logout clears stored tokens even when request fails', () async {
    await storage.write(key: StorageKeys.accessToken, value: 'access-1');
    await storage.write(key: StorageKeys.refreshToken, value: 'refresh-1');

    dio.httpClientAdapter = _StubHttpClientAdapter((options) async {
      throw DioException(
        requestOptions: options,
        type: DioExceptionType.connectionError,
      );
    });

    final result = await repository.logout();

    expect(result, isA<Err<void>>());
    expect(await storage.read(key: StorageKeys.accessToken), isNull);
    expect(await storage.read(key: StorageKeys.refreshToken), isNull);
  });
}
