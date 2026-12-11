import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:stucture/core/network/interceptors/auth_interceptor.dart';
import 'package:stucture/core/result.dart';
import 'package:stucture/core/value_objects/email.dart';
import 'package:stucture/core/value_objects/phone_number.dart';
import 'package:stucture/features/auth/auth_repository.dart';
import 'package:stucture/features/auth/auth_state.dart';
import 'package:stucture/features/auth/user.dart';

final authControllerProvider =
    AsyncNotifierProvider<AuthController, AuthState>(AuthController.new);

class AuthController extends AsyncNotifier<AuthState> {
  @override
  Future<AuthState> build() async {
    ref.listen(sessionExpiredProvider, (previous, next) {
      if (previous != next) {
        state = const AsyncData(AuthState.unauthenticated());
      }
    });

    final result = await ref.watch(authRepositoryProvider).restoreSession();
    return switch (result) {
      Success(:final data) =>
        data == null
            ? const AuthState.unauthenticated()
            : AuthState.authenticated(data),
      Err(:final failure) => throw failure,
    };
  }

  Future<void> login({
    required Email email,
    required String password,
  }) => _authenticate(
    () => ref
        .read(authRepositoryProvider)
        .login(email: email, password: password),
  );

  Future<void> register({
    required Email email,
    required PhoneNumber phone,
    required String password,
  }) => _authenticate(
    () => ref
        .read(authRepositoryProvider)
        .register(email: email, phone: phone, password: password),
  );

  Future<void> logout() async {
    state = const AsyncLoading();
    final result = await ref.read(authRepositoryProvider).logout();
    if (!ref.mounted) return;

    state = switch (result) {
      Success() => const AsyncData(AuthState.unauthenticated()),
      Err(:final failure) => AsyncError(failure, StackTrace.current),
    };
  }

  Future<void> _authenticate(Future<Result<User>> Function() action) async {
    state = const AsyncLoading();
    final result = await action();
    if (!ref.mounted) return;

    state = switch (result) {
      Success(:final data) => AsyncData(AuthState.authenticated(data)),
      Err(:final failure) => AsyncError(failure, StackTrace.current),
    };
  }
}
