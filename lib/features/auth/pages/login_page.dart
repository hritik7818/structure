import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:stucture/app/router.dart';
import 'package:stucture/app/theme/app_spacing.dart';
import 'package:stucture/core/failure.dart';
import 'package:stucture/core/result.dart';
import 'package:stucture/core/value_objects/email.dart';
import 'package:stucture/features/auth/auth_controller.dart';
import 'package:stucture/features/auth/auth_state.dart';
import 'package:stucture/shared/extensions/context_extensions.dart';
import 'package:stucture/shared/widgets/app_button.dart';
import 'package:stucture/shared/widgets/app_text.dart';
import 'package:stucture/shared/widgets/app_text_field.dart';

class LoginPage extends ConsumerStatefulWidget {
  const LoginPage({super.key});

  @override
  ConsumerState<LoginPage> createState() => _LoginPageState();
}

class _LoginPageState extends ConsumerState<LoginPage> {
  final _formKey = GlobalKey<FormState>();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  void _submit() {
    if (!(_formKey.currentState?.validate() ?? false)) return;

    switch (Email.create(_emailController.text)) {
      case Success(:final data):
        ref
            .read(authControllerProvider.notifier)
            .login(email: data, password: _passwordController.text);
      case Err(:final failure):
        context.showSnackBar(failure.message, isError: true);
    }
  }

  @override
  Widget build(BuildContext context) {
    ref.listen<AsyncValue<AuthState>>(authControllerProvider, (_, next) {
      next.whenOrNull(
        error: (error, _) {
          final message = error is Failure
              ? error.message
              : 'Unable to sign in';
          context.showSnackBar(message, isError: true);
        },
      );
    });

    final isLoading = ref.watch(authControllerProvider).isLoading;

    return Scaffold(
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(AppSpacing.lg),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 400),
              child: Form(
                key: _formKey,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    const AppText.heading('Welcome Back'),
                    const SizedBox(height: AppSpacing.sm),
                    const AppText.caption('Login to your account'),
                    const SizedBox(height: AppSpacing.xl),
                    AppTextField.email(controller: _emailController),
                    const SizedBox(height: AppSpacing.md),
                    AppTextField.password(
                      controller: _passwordController,
                      onFieldSubmitted: (_) => isLoading ? null : _submit(),
                    ),
                    const SizedBox(height: AppSpacing.lg),
                    AppButton.primary(
                      'Login',
                      isLoading: isLoading,
                      onPressed: _submit,
                    ),
                    const SizedBox(height: 12),
                    AppButton.outline(
                      'Create Account',
                      onPressed: isLoading
                          ? null
                          : () => context.goNamed(AppRoutes.register),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
