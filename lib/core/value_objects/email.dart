// core/value_objects/email.dart
import 'package:stucture/core/failure.dart';
import 'package:stucture/core/result.dart';

class Email {
  final String value;
  const Email._(this.value);

  static final _regex = RegExp(r'^[^\s@]+@[^\s@]+\.[^\s@]+$');

  // For user input: returns Result, never throws
  static Result<Email> create(String input) {
    final cleaned = input.trim().toLowerCase();

    if (cleaned.isEmpty) {
      return const Err(ValidationFailure('Email is required'));
    }
    if (!_regex.hasMatch(cleaned)) {
      return const Err(ValidationFailure('Enter a valid email'));
    }
    return Success(Email._(cleaned));
  }

  // For trusted data (e.g. your own API): throws if invalid
  factory Email.parse(String input) {
    return switch (create(input)) {
      Success(:final data) => data,
      Err(:final failure) => throw FormatException(failure.message),
    };
  }

  @override
  bool operator ==(Object other) => other is Email && other.value == value;

  @override
  int get hashCode => value.hashCode;

  @override
  String toString() => value;
}
