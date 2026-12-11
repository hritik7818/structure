import 'package:flutter/material.dart';
import 'package:stucture/app/theme/app_spacing.dart';
import 'package:stucture/shared/widgets/app_text.dart';

class AppLoader extends StatelessWidget {
  const AppLoader({super.key, this.message});

  final String? message;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const CircularProgressIndicator(),
          if (message case final text?) ...[
            const SizedBox(height: AppSpacing.md),
            AppText.caption(text, textAlign: TextAlign.center),
          ],
        ],
      ),
    );
  }
}
