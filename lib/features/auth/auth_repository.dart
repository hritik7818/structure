import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:stucture/core/failure.dart';
import 'package:stucture/core/guard.dart';
import 'package:stucture/core/network/api_endpoints.dart';
import 'package:stucture/core/network/dio_client.dart';
import 'package:stucture/core/result.dart';
import 'package:stucture/core/storage/secured_storage.dart';
import 'package:stucture/core/storage/storage_keys.dart';
import 'package:stucture/core/value_objects/email.dart';
import 'package:stucture/core/value_objects/phone_number.dart';
import 'package:stucture/features/auth/user.dart';

final authRepositoryProvider = Provider<AuthRepository>(
  (ref) => AuthRepository(
    ref.watch(dioProvider),
    ref.watch(secureStorageProvider),
  ),
);

class AuthRepository {
  AuthRepository(this._dio, this._storage);

  final Dio _dio;
  final FlutterSecureStorage _storage;

  Future<Result<User>> login({
    required Email email,
    required String password,
  }) => guard(
    () async {
      final res = await _dio.post<dynamic>(
        ApiEndpoints.login,
        data: {'email': email.value, 'password': password},
      );
      return _persistAuthAndParseUser(res.data as Map<String, dynamic>);
    },
    onDioError: (e) => e.response?.statusCode == 401
        ? const InvalidCredentialsFailure()
        : null,
  );

  Future<Result<User>> register({
    required Email email,
    required PhoneNumber phone,
    required String password,
  }) => guard(() async {
    final res = await _dio.post<dynamic>(
      ApiEndpoints.register,
      data: {
        'email': email.value,
        'phone': phone.value,
        'password': password,
      },
    );
    return _persistAuthAndParseUser(res.data as Map<String, dynamic>);
  });

  Future<Result<User?>> restoreSession() async {
    final accessToken = await _storage.read(key: StorageKeys.accessToken);
    if (accessToken == null || accessToken.isEmpty) {
      return const Success(null);
    }

    return guard(() async {
      final res = await _dio.get<dynamic>(ApiEndpoints.profile);
      return User.fromJson(res.data as Map<String, dynamic>);
    });
  }

  Future<Result<void>> logout() async {
    final result = await guard(() => _dio.post<dynamic>(ApiEndpoints.logout));
    await _storage.delete(key: StorageKeys.accessToken);
    await _storage.delete(key: StorageKeys.refreshToken);
    return result;
  }

  Future<User> _persistAuthAndParseUser(Map<String, dynamic> data) async {
    final accessToken = data['accessToken'] as String?;
    final refreshToken = data['refreshToken'] as String?;

    if (accessToken != null && accessToken.isNotEmpty) {
      await _storage.write(key: StorageKeys.accessToken, value: accessToken);
    }
    if (refreshToken != null && refreshToken.isNotEmpty) {
      await _storage.write(key: StorageKeys.refreshToken, value: refreshToken);
    }

    final userMap = data['user'] is Map<String, dynamic>
        ? data['user'] as Map<String, dynamic>
        : data;
    return User.fromJson(userMap);
  }
}
