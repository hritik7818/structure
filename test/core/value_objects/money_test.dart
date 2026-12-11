import 'package:flutter_test/flutter_test.dart';
import 'package:stucture/core/failure.dart';
import 'package:stucture/core/result.dart';
import 'package:stucture/core/value_objects/money.dart';

void main() {
  group('Money.create', () {
    test('parses integer and decimal amounts into minor units', () {
      final whole = Money.create(' 42 ', currency: 'usd');
      final oneDecimal = Money.create('12.5');
      final twoDecimals = Money.create('199.05');

      expect((whole as Success<Money>).data.minorUnits, 4200);
      expect(whole.data.currency, 'USD');
      expect((oneDecimal as Success<Money>).data.minorUnits, 1250);
      expect((twoDecimals as Success<Money>).data.minorUnits, 19905);
    });

    test('returns ValidationFailure on empty, invalid, or negative input', () {
      for (final invalid in ['', '  ', '-10', '12.345', 'abc']) {
        final result = Money.create(invalid);
        expect(result, isA<Err<Money>>(), reason: 'Expected Err for "$invalid"');
        expect((result as Err<Money>).failure, isA<ValidationFailure>());
      }
    });

    test('returns ValidationFailure for invalid currency code', () {
      final result = Money.create('10.00', currency: 'IN');

      expect(result, isA<Err<Money>>());
      expect((result as Err<Money>).failure, isA<ValidationFailure>());
    });
  });

  group('Money operations and serialization', () {
    test('supports addition, subtraction, comparison, and json roundtrip', () {
      final a = Money.fromMinorUnits(1500, currency: 'INR');
      final b = Money.parse('5.50', currency: 'INR');

      expect((a + b).minorUnits, 2050);
      expect((a - b).minorUnits, 950);
      expect(a.compareTo(b), greaterThan(0));

      final roundtrip = Money.fromJson(a.toJson());
      expect(roundtrip, equals(a));
    });

    test('throws ArgumentError when mixing currencies or subtracting below zero', () {
      final inr = Money.fromMinorUnits(500, currency: 'INR');
      final usd = Money.fromMinorUnits(500, currency: 'USD');
      final biggerInr = Money.fromMinorUnits(1000, currency: 'INR');

      expect(() => inr + usd, throwsArgumentError);
      expect(() => inr - usd, throwsArgumentError);
      expect(() => inr.compareTo(usd), throwsArgumentError);
      expect(() => inr - biggerInr, throwsArgumentError);
    });
  });
}
