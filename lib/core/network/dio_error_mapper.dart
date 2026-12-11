import 'package:dio/dio.dart';
import 'package:stucture/core/failure.dart';

abstract final class DioErrorMapper {
  static Failure map(DioException error) {
    return switch (error.type) {
      DioExceptionType.connectionTimeout ||
      DioExceptionType.sendTimeout ||
      DioExceptionType.receiveTimeout => const TimeoutFailure(),

      DioExceptionType.connectionError => const NetworkFailure(),

      DioExceptionType.badCertificate => const CertificateFailure(),

      DioExceptionType.cancel => const CancelledFailure(),

      DioExceptionType.badResponse => _mapStatusCode(
        error.response?.statusCode,
      ),

      _ => const UnknownFailure(),
    };
  }

  static Failure _mapStatusCode(int? statusCode) {
    if (statusCode == null) {
      return const UnknownFailure();
    }
    return switch (statusCode) {
      400 => const BadRequestFailure(),
      401 => const UnauthorizedFailure(),
      403 => const ForbiddenFailure(),
      404 => const NotFoundFailure(),
      409 => const ConflictFailure(),
      422 => const ValidationFailure(),
      429 => const RateLimitFailure(),
      >= 500 && <= 599 => const ServerFailure(),
      _ => const UnknownFailure(),
    };
  }
}
