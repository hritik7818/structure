sealed class Failure {
  final String message;

  const Failure(this.message);
}

final class NetworkFailure extends Failure {
  const NetworkFailure() : super('Unable to connect to the network');
}

final class TimeoutFailure extends Failure {
  const TimeoutFailure() : super('Request timed out. Please try again');
}

final class CertificateFailure extends Failure {
  const CertificateFailure() : super('Unable to establish a secure connection');
}

final class CancelledFailure extends Failure {
  const CancelledFailure() : super('Request cancelled');
}

final class BadRequestFailure extends Failure {
  const BadRequestFailure() : super('Invalid request');
}

final class UnauthorizedFailure extends Failure {
  const UnauthorizedFailure() : super('Authentication required');
}

final class ForbiddenFailure extends Failure {
  const ForbiddenFailure() : super('Access denied');
}

final class NotFoundFailure extends Failure {
  const NotFoundFailure() : super('Resource not found');
}

final class ConflictFailure extends Failure {
  const ConflictFailure() : super('Resource conflict');
}

final class ValidationFailure extends Failure {
  const ValidationFailure([super.message = 'Invalid input']);
}

final class RateLimitFailure extends Failure {
  const RateLimitFailure() : super('Too many requests. Please try again later');
}

final class ServerFailure extends Failure {
  const ServerFailure() : super('Server error. Please try again later');
}

final class UnknownFailure extends Failure {
  const UnknownFailure() : super('Something went wrong');
}

final class InvalidCredentialsFailure extends Failure {
  const InvalidCredentialsFailure() : super('Incorrect email or password');
}
