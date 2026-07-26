import 'package:flutter_party/shared/currency_rates.dart';
import 'package:flutter_party/user/providers/currency_provider.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('Currency conversion', () {
    test('the base currency is returned unchanged', () {
      expect(fromShekels(4500, 'ILS'), 4500);
      expect(toShekels(4500, 'ILS'), 4500);
    });

    test('leaving the base currency divides by the rate', () {
      // ₪3,050 at 3.05 shekels per dollar is $1,000.
      expect(fromShekels(3050, 'USD'), closeTo(1000, 0.001));
      expect(fromShekels(4310, 'JOD'), closeTo(1000, 0.001));
      expect(fromShekels(3470, 'EUR'), closeTo(1000, 0.001));
    });

    test('returning to the base currency multiplies by the rate', () {
      expect(toShekels(1000, 'USD'), closeTo(3050, 0.001));
      expect(toShekels(1000, 'JOD'), closeTo(4310, 0.001));
      expect(toShekels(1000, 'EUR'), closeTo(3470, 0.001));
    });

    test('a round trip preserves the amount', () {
      for (final code in supportedCurrencyCodes) {
        expect(toShekels(fromShekels(4500, code), code), closeTo(4500, 0.001));
      }
    });

    test('currency codes are matched case- and whitespace-insensitively', () {
      expect(fromShekels(3050, '  usd '), closeTo(1000, 0.001));
    });

    test('an unknown currency falls back to the base amount, not a wrong scale', () {
      expect(fromShekels(4500, 'XYZ'), 4500);
      expect(toShekels(4500, ''), 4500);
    });

    test('every supported currency has a rate', () {
      for (final code in supportedCurrencyCodes) {
        expect(shekelsPerUnit.containsKey(code), isTrue, reason: '$code has no rate');
      }
    });

    test('the base currency is supported and anchored at 1.0', () {
      expect(supportedCurrencyCodes, contains(baseCurrencyCode));
      expect(shekelsPerUnit[baseCurrencyCode], 1.0);
    });
  });

  group('Price field seeding', () {
    test('a null price seeds an empty field', () {
      expect(priceFieldText(null, 'USD'), '');
    });

    test('a round converted price drops the decimal point', () {
      expect(priceFieldText(3050, 'USD'), '1000');
      expect(priceFieldText(4500, 'ILS'), '4500');
    });

    test('an uneven conversion keeps at most two decimals', () {
      // 4500 / 3.05 = 1475.409836…
      expect(priceFieldText(4500, 'USD'), '1475.41');
    });
  });
}
