import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:stucture/core/failure.dart';
import 'package:stucture/core/guard.dart';
import 'package:stucture/core/result.dart';

void main() {
  group('guard', () {
    test('returns Success when action completes', () async {
      final result = await guard(() async => 42);

      expect(result, isA<Success<int>>());
      expect((result as Success<int>).data, 42);
    });

    test('maps DioException with DioErrorMapper by default', () async {
      final options = RequestOptions(path: '/test');
      final dioException = DioException(
        requestOptions: options,
        type: DioExceptionType.connectionError,
      );

      final result = await guard<void>(() async => throw dioException);

      expect(result, isA<Err<void>>());
      expect((result as Err<void>).failure, isA<NetworkFailure>());
    });

    test('uses onDioError override when provided and falls back when null', () async {
      final options = RequestOptions(path: '/auth/login');
      DioException makeResponseError(int statusCode) => DioException(
        requestOptions: options,
        type: DioExceptionType.badResponse,
        response: Response(requestOptions: options, statusCode: statusCode),
      );

      final overridden = await guard<void>(
        () async => throw makeResponseError(401),
        onDioError: (e) => e.response?.statusCode == 401
            ? const InvalidCredentialsFailure()
            : null,
      );

      final fallback = await guard<void>(
        () async => throw makeResponseError(500),
        onDioError: (e) => e.response?.statusCode == 401
            ? const InvalidCredentialsFailure()
            : null,
      );

      expect((overridden as Err<void>).failure, isA<InvalidCredentialsFailure>());
      expect((fallback as Err<void>).failure, isA<ServerFailure>());
    });

    test('returns UnknownFailure for unexpected non-Dio exceptions', () async {
      final result = await guard<void>(() async => throw StateError('boom'));

      expect(result, isA<Err<void>>());
      expect((result as Err<void>).failure, isA<UnknownFailure>());
    });
  });
}
