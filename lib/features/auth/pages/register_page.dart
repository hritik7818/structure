import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:stucture/app/router.dart';
import 'package:stucture/app/theme/app_spacing.dart';
import 'package:stucture/core/failure.dart';
import 'package:stucture/core/result.dart';
import 'package:stucture/core/value_objects/email.dart';
import 'package:stucture/core/value_objects/phone_number.dart';
import 'package:stucture/features/auth/auth_controller.dart';
import 'package:stucture/features/auth/auth_state.dart';
import 'package:stucture/shared/extensions/context_extensions.dart';
import 'package:stucture/shared/widgets/app_button.dart';
import 'package:stucture/shared/widgets/app_text.dart';
import 'package:stucture/shared/widgets/app_text_field.dart';

class RegisterPage extends ConsumerStatefulWidget {
  const RegisterPage({super.key});

  @override
  ConsumerState<RegisterPage> createState() => _RegisterPageState();
}

class _RegisterPageState extends ConsumerState<RegisterPage> {
  final _formKey = GlobalKey<FormState>();
  final _emailController = TextEditingController();
  final _phoneController = TextEditingController();
  final _passwordController = TextEditingController();

  @override
  void dispose() {
    _emailController.dispose();
    _phoneController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  void _submit() {
    if (!(_formKey.currentState?.validate() ?? false)) return;

    final emailResult = Email.create(_emailController.text);
    final phoneResult = PhoneNumber.create(_phoneController.text);

    switch ((emailResult, phoneResult)) {
      case (Success(data: final email), Success(data: final phone)):
        ref
            .read(authControllerProvider.notifier)
            .register(
              email: email,
              phone: phone,
              password: _passwordController.text,
            );
      case (Err(:final failure), _):
        context.showSnackBar(failure.message, isError: true);
      case (_, Err(:final failure)):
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
              : 'Unable to register';
          context.showSnackBar(message, isError: true);
        },
      );
    });

    final isLoading = ref.watch(authControllerProvider).isLoading;

    return Scaffold(
      appBar: AppBar(title: const AppText('Create Account')),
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
                    AppTextField.email(controller: _emailController),
                    const SizedBox(height: AppSpacing.md),
                    AppTextField.phone(controller: _phoneController),
                    const SizedBox(height: AppSpacing.md),
                    AppTextField.password(
                      controller: _passwordController,
                      autofillHints: const [AutofillHints.newPassword],
                      onFieldSubmitted: (_) => isLoading ? null : _submit(),
                    ),
                    const SizedBox(height: AppSpacing.lg),
                    AppButton.primary(
                      'Register',
                      isLoading: isLoading,
                      onPressed: _submit,
                    ),
                    const SizedBox(height: 12),
                    AppButton.outline(
                      'Already have an account? Sign In',
                      onPressed: isLoading
                          ? null
                          : () => context.goNamed(AppRoutes.login),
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
