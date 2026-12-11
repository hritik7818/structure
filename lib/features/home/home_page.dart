import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:stucture/app/theme/app_spacing.dart';
import 'package:stucture/features/auth/auth_controller.dart';
import 'package:stucture/features/auth/auth_state.dart';
import 'package:stucture/shared/widgets/app_empty_view.dart';
import 'package:stucture/shared/widgets/app_text.dart';
import 'package:stucture/shared/widgets/async_value_widget.dart';

class HomePage extends ConsumerWidget {
  const HomePage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final authAsync = ref.watch(authControllerProvider);

    return Scaffold(
      appBar: AppBar(
        title: const AppText('Home'),
        actions: [
          IconButton(
            onPressed: authAsync.isLoading
                ? null
                : () => ref.read(authControllerProvider.notifier).logout(),
            icon: const Icon(Icons.logout),
            tooltip: 'Sign Out',
          ),
        ],
      ),
      body: AsyncValueWidget<AuthState>(
        value: authAsync,
        onRetry: () => ref.invalidate(authControllerProvider),
        data: (state) {
          final user = state.user;
          if (user == null) {
            return const AppEmptyView(title: 'Not signed in');
          }

          return Center(
            child: Padding(
              padding: const EdgeInsets.all(AppSpacing.lg),
              child: Card(
                child: Padding(
                  padding: const EdgeInsets.all(AppSpacing.lg),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const AppText.title('Signed in as'),
                      const SizedBox(height: AppSpacing.sm),
                      AppText.body('Email: ${user.email}'),
                      const SizedBox(height: AppSpacing.xs),
                      AppText.body('Phone: ${user.phone}'),
                    ],
                  ),
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}
