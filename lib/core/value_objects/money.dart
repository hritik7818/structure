import 'package:stucture/core/failure.dart';
import 'package:stucture/core/result.dart';
import 'package:stucture/core/utils/currency_formatter.dart';

class Money implements Comparable<Money> {
  final int minorUnits;
  final String currency;

  const Money._(this.minorUnits, this.currency);

  static final _currencyRegex = RegExp(r'^[A-Z]{3}$');
  static final _amountRegex = RegExp(r'^\d+(?:\.\d{1,2})?$');

  static Result<Money> create(String input, {String currency = 'INR'}) {
    final normalizedCurrency = currency.trim().toUpperCase();
    if (!_currencyRegex.hasMatch(normalizedCurrency)) {
      return const Err(ValidationFailure('Invalid currency code'));
    }

    final cleaned = input.trim();
    if (cleaned.isEmpty) {
      return const Err(ValidationFailure('Amount is required'));
    }
    if (!_amountRegex.hasMatch(cleaned)) {
      return const Err(ValidationFailure('Enter a valid amount'));
    }

    final parts = cleaned.split('.');
    final major = int.parse(parts[0]);
    final minor = parts.length == 2 ? int.parse(parts[1].padRight(2, '0')) : 0;

    return Success(Money._(major * 100 + minor, normalizedCurrency));
  }

  factory Money.fromMinorUnits(int minorUnits, {String currency = 'INR'}) {
    final normalizedCurrency = currency.trim().toUpperCase();
    if (!_currencyRegex.hasMatch(normalizedCurrency)) {
      throw const FormatException('Invalid currency code');
    }
    if (minorUnits < 0) {
      throw const FormatException('Amount cannot be negative');
    }
    return Money._(minorUnits, normalizedCurrency);
  }

  factory Money.parse(String input, {String currency = 'INR'}) {
    return switch (create(input, currency: currency)) {
      Success(:final data) => data,
      Err(:final failure) => throw FormatException(failure.message),
    };
  }

  factory Money.fromJson(Map<String, dynamic> json) => Money.fromMinorUnits(
    json['minorUnits'] as int,
    currency: json['currency'] as String? ?? 'INR',
  );

  Map<String, dynamic> toJson() => {
    'minorUnits': minorUnits,
    'currency': currency,
  };

  Money operator +(Money other) {
    _assertSameCurrency(other);
    return Money._(minorUnits + other.minorUnits, currency);
  }

  Money operator -(Money other) {
    _assertSameCurrency(other);
    final diff = minorUnits - other.minorUnits;
    if (diff < 0) {
      throw ArgumentError('Resulting Money cannot be negative');
    }
    return Money._(diff, currency);
  }

  @override
  int compareTo(Money other) {
    _assertSameCurrency(other);
    return minorUnits.compareTo(other.minorUnits);
  }

  String format({String locale = 'en_IN'}) =>
      CurrencyFormatter.format(minorUnits / 100, currency: currency, locale: locale);

  void _assertSameCurrency(Money other) {
    if (currency != other.currency) {
      throw ArgumentError(
        'Cannot operate on different currencies: $currency vs ${other.currency}',
      );
    }
  }

  @override
  bool operator ==(Object other) =>
      other is Money &&
      other.minorUnits == minorUnits &&
      other.currency == currency;

  @override
  int get hashCode => Object.hash(minorUnits, currency);

  @override
  String toString() => format();
}
