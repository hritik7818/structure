import 'package:stucture/core/result.dart';
import 'package:stucture/core/value_objects/email.dart';
import 'package:stucture/core/value_objects/phone_number.dart';

abstract final class Validators {
  static String? requiredField(String? value) {
    if (value == null || value.trim().isEmpty) {
      return 'This field is required';
    }

    return null;
  }

  static String? minLength(String? value, int length) {
    if (value == null || value.length < length) {
      return 'Minimum $length characters required';
    }

    return null;
  }

  static String? email(String? value) => switch (Email.create(value ?? '')) {
    Success() => null,
    Err(:final failure) => failure.message,
  };

  static String? phoneNumber(String? value) =>
      switch (PhoneNumber.create(value ?? '')) {
        Success() => null,
        Err(:final failure) => failure.message,
      };
}
