import 'package:flutter/material.dart';
import 'package:stucture/app/theme/app_spacing.dart';
import 'package:stucture/shared/extensions/context_extensions.dart';
import 'package:stucture/shared/widgets/app_button.dart';
import 'package:stucture/shared/widgets/app_text.dart';

class AppEmptyView extends StatelessWidget {
  const AppEmptyView({
    super.key,
    required this.title,
    this.subtitle,
    this.icon = Icons.inbox_outlined,
    this.actionLabel,
    this.onAction,
  });

  final String title;
  final String? subtitle;
  final IconData icon;
  final String? actionLabel;
  final VoidCallback? onAction;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.lg),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, size: 48, color: context.colors.onSurfaceVariant),
            const SizedBox(height: AppSpacing.md),
            AppText.title(title, textAlign: TextAlign.center),
            if (subtitle case final text?) ...[
              const SizedBox(height: AppSpacing.sm),
              AppText.caption(text, textAlign: TextAlign.center),
            ],
            if (actionLabel != null && onAction != null) ...[
              const SizedBox(height: AppSpacing.md),
              AppButton.primary(actionLabel!, onPressed: onAction),
            ],
          ],
        ),
      ),
    );
  }
}
