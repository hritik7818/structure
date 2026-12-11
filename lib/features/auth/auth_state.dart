import 'package:stucture/features/auth/user.dart';

class AuthState {
  final User? user;

  const AuthState({this.user});

  const AuthState.authenticated(User this.user);

  const AuthState.unauthenticated() : user = null;

  bool get isAuthenticated => user != null;

  @override
  bool operator ==(Object other) => other is AuthState && other.user == user;

  @override
  int get hashCode => user.hashCode;

  @override
  String toString() => 'AuthState(user: $user)';
}
