// core/result_x.dart
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:stucture/core/result.dart';

extension ResultX<T> on Result<T> {
  /// Returns the data, or throws the Failure.
  /// Use ONLY at the Riverpod edge (inside build()), never in repositories.
  T getOrThrow() => switch (this) {
    Success(:final data) => data,
    Err(:final failure) => throw failure,
  };
}

extension ResultAsyncX<T> on Result<T> {
  AsyncValue<T> toAsyncValue() => switch (this) {
    Success(:final data) => AsyncData(data),
    Err(:final failure) => AsyncError(failure, StackTrace.current),
  };
}
