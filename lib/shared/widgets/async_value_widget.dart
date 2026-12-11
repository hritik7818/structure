import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:stucture/core/failure.dart';
import 'package:stucture/shared/widgets/app_error_view.dart';
import 'package:stucture/shared/widgets/app_loader.dart';

class AsyncValueWidget<T> extends StatelessWidget {
  const AsyncValueWidget({
    super.key,
    required this.value,
    required this.data,
    this.onRetry,
  });

  final AsyncValue<T> value;
  final Widget Function(T data) data;
  final VoidCallback? onRetry;

  @override
  Widget build(BuildContext context) {
    return value.when(
      data: data,
      loading: () => const AppLoader(),
      error: (error, _) {
        final message = error is Failure
            ? error.message
            : 'Something went wrong';
        return AppErrorView(message: message, onRetry: onRetry);
      },
    );
  }
}
