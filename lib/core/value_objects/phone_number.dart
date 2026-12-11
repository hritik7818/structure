// core/value_objects/phone_number.dart
import 'package:stucture/core/failure.dart';
import 'package:stucture/core/result.dart';

class PhoneNumber {
  final String value; // stored in E.164 format: +919876543210
  const PhoneNumber._(this.value);

  static final _separators = RegExp(r'[\s\-()]');
  static final _e164 = RegExp(r'^\+[1-9]\d{7,14}$');

  // For user input: returns Result, never throws
  static Result<PhoneNumber> create(String input) {
    final cleaned = input.replaceAll(_separators, '');

    if (cleaned.isEmpty) {
      return const Err(ValidationFailure('Phone number is required'));
    }
    if (!_e164.hasMatch(cleaned)) {
      return const Err(
        ValidationFailure('Enter a valid phone number with country code'),
      );
    }
    return Success(PhoneNumber._(cleaned));
  }

  // For trusted data (e.g. your own API): throws if invalid
  factory PhoneNumber.parse(String input) {
    return switch (create(input)) {
      Success(:final data) => data,
      Err(:final failure) => throw FormatException(failure.message),
    };
  }

  @override
  bool operator ==(Object other) =>
      other is PhoneNumber && other.value == value;

  @override
  int get hashCode => value.hashCode;

  @override
  String toString() => value;
}
