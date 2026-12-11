import 'package:flutter_test/flutter_test.dart';
import 'package:stucture/core/failure.dart';
import 'package:stucture/core/result.dart';
import 'package:stucture/core/value_objects/email.dart';

void main() {
  group('Email.create', () {
    test('normalizes whitespace and casing for valid email', () {
      final result = Email.create('  User@Example.COM  ');

      expect(result, isA<Success<Email>>());
      expect((result as Success<Email>).data.value, 'user@example.com');
    });

    test('returns ValidationFailure when empty', () {
      final result = Email.create('   ');

      expect(result, isA<Err<Email>>());
      expect((result as Err<Email>).failure, isA<ValidationFailure>());
    });

    test('returns ValidationFailure for invalid format', () {
      for (final invalid in ['plain', 'user@', '@example.com', 'a b@c.com']) {
        final result = Email.create(invalid);
        expect(result, isA<Err<Email>>(), reason: 'Expected failure for $invalid');
      }
    });
  });

  group('Email.parse', () {
    test('parses valid email and supports equality', () {
      final a = Email.parse('test@example.com');
      final b = Email.parse('TEST@EXAMPLE.COM');

      expect(a, equals(b));
      expect(a.hashCode, equals(b.hashCode));
      expect(a.toString(), 'test@example.com');
    });

    test('throws FormatException for invalid email', () {
      expect(() => Email.parse('not-an-email'), throwsFormatException);
    });
  });
}
