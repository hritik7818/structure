import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:stucture/core/failure.dart';
import 'package:stucture/core/network/interceptors/auth_interceptor.dart';
import 'package:stucture/core/result.dart';
import 'package:stucture/core/value_objects/email.dart';
import 'package:stucture/core/value_objects/phone_number.dart';
import 'package:stucture/features/auth/auth_controller.dart';
import 'package:stucture/features/auth/auth_repository.dart';
import 'package:stucture/features/auth/user.dart';

class _FakeAuthRepository implements AuthRepository {
  Result<User?> restoreResult = const Success(null);
  Result<User> loginResult = Success(
    User(
      id: '1',
      email: Email.parse('user@example.com'),
      phone: PhoneNumber.parse('+919876543210'),
    ),
  );
  Result<User> registerResult = Success(
    User(
      id: '2',
      email: Email.parse('new@example.com'),
      phone: PhoneNumber.parse('+14155552671'),
    ),
  );
  Result<void> logoutResult = const Success(null);

  @override
  Future<Result<User?>> restoreSession() async => restoreResult;

  @override
  Future<Result<User>> login({
    required Email email,
    required String password,
  }) async => loginResult;

  @override
  Future<Result<User>> register({
    required Email email,
    required PhoneNumber phone,
    required String password,
  }) async => registerResult;

  @override
  Future<Result<void>> logout() async => logoutResult;
}

void main() {
  late _FakeAuthRepository fakeRepository;
  late ProviderContainer container;

  setUp(() {
    fakeRepository = _FakeAuthRepository();
    container = ProviderContainer(
      overrides: [authRepositoryProvider.overrideWithValue(fakeRepository)],
    );
  });

  tearDown(() => container.dispose());

  test('build resolves to unauthenticated when no session exists', () async {
    final state = await container.read(authControllerProvider.future);

    expect(state.isAuthenticated, isFalse);
    expect(state.user, isNull);
  });

  test('login transitions state to authenticated on Success', () async {
    await container.read(authControllerProvider.future);

    await container
        .read(authControllerProvider.notifier)
        .login(email: Email.parse('user@example.com'), password: 'secret');

    final state = container.read(authControllerProvider);
    expect(state.requireValue.isAuthenticated, isTrue);
    expect(state.requireValue.user?.id, '1');
  });

  test('login surfaces Failure in AsyncError on Err', () async {
    await container.read(authControllerProvider.future);
    fakeRepository.loginResult = const Err(InvalidCredentialsFailure());

    await container
        .read(authControllerProvider.notifier)
        .login(email: Email.parse('user@example.com'), password: 'wrong');

    final state = container.read(authControllerProvider);
    expect(state.hasError, isTrue);
    expect(state.error, isA<InvalidCredentialsFailure>());
  });

  test('register and logout update auth state', () async {
    await container.read(authControllerProvider.future);

    await container
        .read(authControllerProvider.notifier)
        .register(
          email: Email.parse('new@example.com'),
          phone: PhoneNumber.parse('+14155552671'),
          password: 'password123',
        );
    expect(container.read(authControllerProvider).requireValue.user?.id, '2');

    await container.read(authControllerProvider.notifier).logout();
    expect(
      container.read(authControllerProvider).requireValue.isAuthenticated,
      isFalse,
    );
  });

  test('sessionExpiredProvider resets authenticated state', () async {
    final user = User(
      id: '1',
      email: Email.parse('user@example.com'),
      phone: PhoneNumber.parse('+919876543210'),
    );
    fakeRepository.restoreResult = Success(user);

    final initial = await container.read(authControllerProvider.future);
    expect(initial.isAuthenticated, isTrue);

    container.read(sessionExpiredProvider.notifier).notify();

    final state = container.read(authControllerProvider);
    expect(state.requireValue.isAuthenticated, isFalse);
  });
}
