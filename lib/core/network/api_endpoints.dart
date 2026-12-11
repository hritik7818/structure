abstract final class ApiEndpoints {
  static const login = '/auth/login';
  static const register = '/auth/register';
  static const refreshToken = '/auth/refresh';
  static const logout = '/auth/logout';

  static const profile = '/profile';
  static const cart = '/cart';

  static String product(String id) => '/products/$id';
}
