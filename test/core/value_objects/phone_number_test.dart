import 'package:flutter_test/flutter_test.dart';
import 'package:stucture/core/failure.dart';
import 'package:stucture/core/result.dart';
import 'package:stucture/core/value_objects/phone_number.dart';

void main() {
  group('PhoneNumber.create', () {
    test('strips separators and keeps E.164 value', () {
      final result = PhoneNumber.create('+91 987-654 (3210)');

      expect(result, isA<Success<PhoneNumber>>());
      expect((result as Success<PhoneNumber>).data.value, '+919876543210');
    });

    test('returns ValidationFailure when empty', () {
      final result = PhoneNumber.create('   ');

      expect(result, isA<Err<PhoneNumber>>());
      expect((result as Err<PhoneNumber>).failure, isA<ValidationFailure>());
    });

    test('returns ValidationFailure when missing country code or invalid', () {
      for (final invalid in ['9876543210', '+012345678', '+1234', '+1234567890123456']) {
        final result = PhoneNumber.create(invalid);
        expect(
          result,
          isA<Err<PhoneNumber>>(),
          reason: 'Expected failure for $invalid',
        );
      }
    });
  });

  group('PhoneNumber.parse', () {
    test('parses valid phone number and supports equality', () {
      final a = PhoneNumber.parse('+14155552671');
      final b = PhoneNumber.parse('+1 (415) 555-2671');

      expect(a, equals(b));
      expect(a.toString(), '+14155552671');
    });

    test('throws FormatException for invalid phone number', () {
      expect(() => PhoneNumber.parse('9876543210'), throwsFormatException);
    });
  });
}
