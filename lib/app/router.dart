import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:stucture/features/auth/auth_controller.dart';
import 'package:stucture/features/auth/pages/login_page.dart';
import 'package:stucture/features/auth/pages/register_page.dart';
import 'package:stucture/features/home/home_page.dart';
import 'package:stucture/shared/widgets/app_button.dart';
import 'package:stucture/shared/widgets/app_text.dart';

abstract final class AppRoutes {
  static const home = 'home';
  static const login = 'login';
  static const register = 'register';
}

class _RouterRefreshNotifier extends ChangeNotifier {
  void refresh() => notifyListeners();
}

final routerProvider = Provider<GoRouter>((ref) {
  final refreshNotifier = _RouterRefreshNotifier();
  ref.listen(authControllerProvider, (_, _) => refreshNotifier.refresh());

  final router = GoRouter(
    initialLocation: '/login',
    refreshListenable: refreshNotifier,
    redirect: (context, state) {
      final authAsync = ref.read(authControllerProvider);
      if (authAsync.isLoading && !authAsync.hasValue) {
        return null;
      }

      final isAuthenticated = authAsync.asData?.value.isAuthenticated ?? false;
      final location = state.matchedLocation;
      final isAuthRoute = location == '/login' || location == '/register';

      if (!isAuthenticated && !isAuthRoute) {
        return '/login';
      }
      if (isAuthenticated && (isAuthRoute || location == '/')) {
        return '/home';
      }
      return null;
    },
    routes: [
      GoRoute(path: '/', redirect: (_, _) => '/home'),
      GoRoute(
        path: '/login',
        name: AppRoutes.login,
        builder: (context, state) => const LoginPage(),
      ),
      GoRoute(
        path: '/register',
        name: AppRoutes.register,
        builder: (context, state) => const RegisterPage(),
      ),
      GoRoute(
        path: '/home',
        name: AppRoutes.home,
        builder: (context, state) => const HomePage(),
      ),
    ],
    errorBuilder: (context, state) => Scaffold(
      appBar: AppBar(title: const AppText('Page Not Found')),
      body: Center(
        child: AppButton.primary(
          'Go to Login',
          onPressed: () => context.goNamed(AppRoutes.login),
        ),
      ),
    ),
  );

  ref.onDispose(() {
    refreshNotifier.dispose();
    router.dispose();
  });

  return router;
});
