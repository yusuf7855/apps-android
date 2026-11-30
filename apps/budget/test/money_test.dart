import 'package:budget_app/data/money.dart';
import 'package:flutter_test/flutter_test.dart';

/// Formatted text with no-break spaces made plain (intl uses U+00A0).
String plain(String s) => s.replaceAll(' ', ' ').replaceAll(' ', ' ');

AmountInput type(AmountInput input, String keys) {
  var out = input;
  for (final k in keys.split('')) {
    out = out.press(k == '<' ? AmountInput.backspaceKey : k);
  }
  return out;
}

void main() {
  group('currencies', () {
    test('decimal digits come from the ISO table', () {
      expect(currencyDigits('USD'), 2);
      expect(currencyDigits('TRY'), 2);
      expect(currencyDigits('EUR'), 2);
      expect(currencyDigits('BRL'), 2);
      expect(currencyDigits('IDR'), 0);
      expect(currencyDigits('JPY'), 0);
      expect(currencyDigits('KRW'), 0);
      expect(currencyDigits('CLP'), 0);
      expect(currencyDigits('VND'), 0);
      expect(unitScale(2), 100);
      expect(unitScale(0), 1);
    });

    test('every offered currency has a flag and formats', () {
      expect(kCurrencies.toSet(), hasLength(kCurrencies.length));
      for (final code in kCurrencies) {
        expect(kCurrencyFlags[code], isNotNull, reason: code);
        expect(Money(code, 'en').format(1234), isNotEmpty);
      }
    });

    test('default currency from the device locale', () {
      expect(defaultCurrencyFor('tr'), 'TRY');
      expect(defaultCurrencyFor('tr', 'TR'), 'TRY');
      expect(defaultCurrencyFor('de'), 'EUR');
      expect(defaultCurrencyFor('de', 'DE'), 'EUR');
      expect(defaultCurrencyFor('es'), 'EUR');
      expect(defaultCurrencyFor('fr'), 'EUR');
      expect(defaultCurrencyFor('pt'), 'BRL');
      expect(defaultCurrencyFor('pt', 'BR'), 'BRL');
      expect(defaultCurrencyFor('id'), 'IDR');
      expect(defaultCurrencyFor('en'), 'USD');
      expect(defaultCurrencyFor('en', 'US'), 'USD');
      // The region wins over the language.
      expect(defaultCurrencyFor('en', 'GB'), 'GBP');
      expect(defaultCurrencyFor('es', 'MX'), 'MXN');
      expect(defaultCurrencyFor('pt', 'PT'), 'EUR');
      expect(defaultCurrencyFor('de', 'CH'), 'CHF');
      // Unknown locales and currencies we don't offer: USD.
      expect(defaultCurrencyFor('xx'), 'USD');
      expect(defaultCurrencyFor('en', 'ZZ'), 'USD');
    });

    test('switching currency keeps face values', () {
      expect(rescaleMinor(1234, 2, 2), 1234);
      expect(rescaleMinor(1234, 2, 0), 12); // 12.34 → 12
      expect(rescaleMinor(1250, 2, 0), 13); // 12.50 → 13
      expect(rescaleMinor(1249, 2, 0), 12);
      expect(rescaleMinor(-1250, 2, 0), -13);
      expect(rescaleMinor(12, 0, 2), 1200); // 12 → 12.00
      expect(rescaleMinor(50000, 0, 2), 5000000);
      expect(rescaleMinor(0, 2, 0), 0);
    });
  });

  group('formatting', () {
    test('Turkish lira in Turkish', () {
      final m = Money('TRY', 'tr');
      expect(plain(m.format(123450)), '₺1.234,50');
      expect(plain(m.format(4500)), '₺45');
      expect(plain(m.format(4500, decimals: true)), '₺45,00');
      expect(m.symbol, '₺');
      expect(m.symbolFirst, isTrue);
      expect(m.decimalSeparator, ',');
    });

    test('euro in German and French: the symbol goes after', () {
      final de = Money('EUR', 'de');
      expect(plain(de.format(123450)), '1.234,50 €');
      expect(de.symbolFirst, isFalse);
      final fr = Money('EUR', 'fr');
      expect(plain(fr.format(99)), '0,99 €');
      expect(fr.symbolFirst, isFalse);
    });

    test('dollars in English, reais in Portuguese', () {
      expect(plain(Money('USD', 'en').format(123450)), r'$1,234.50');
      expect(plain(Money('USD', 'en').format(5)), r'$0.05');
      expect(plain(Money('BRL', 'pt').format(123450)), r'R$ 1.234,50');
    });

    test('rupiah has no decimals', () {
      final m = Money('IDR', 'id');
      expect(m.digits, 0);
      expect(m.scale, 1);
      expect(plain(m.format(25000)), 'Rp25.000');
      expect(plain(m.format(1500000)), 'Rp1.500.000');
      expect(plain(m.format(25000, decimals: true)), 'Rp25.000');
    });

    test('compact labels for charts', () {
      expect(plain(Money('USD', 'en').compact(250000)), r'$2.5K');
      expect(plain(Money('USD', 'en').compact(95000)), r'$950');
      expect(Money('IDR', 'id').compact(18000000), contains('18'));
      expect(Money('TRY', 'tr').compact(9000000), contains('90'));
    });
  });

  group('amount keypad', () {
    test('digits and decimals in minor units', () {
      final usd = const AmountInput(2);
      expect(usd.isEmpty, isTrue);
      expect(usd.minor, 0);
      expect(usd.isValid, isFalse);
      expect(type(usd, '45').minor, 4500);
      expect(type(usd, '4.5').minor, 450);
      expect(type(usd, '4.50').minor, 450);
      expect(type(usd, '4.05').minor, 405);
      expect(type(usd, '.5').text, '0.5');
      expect(type(usd, '.5').minor, 50);
      expect(type(usd, '1234.99').minor, 123499);
      expect(type(usd, '12.').minor, 1200);
      expect(type(usd, '12.').isValid, isTrue);
      expect(type(usd, '0.0').isValid, isFalse);
    });

    test('rejects what the currency cannot hold', () {
      final usd = const AmountInput(2);
      // A third decimal, a second separator.
      expect(type(usd, '4.555').text, '4.55');
      expect(type(usd, '4..5').text, '4.5');
      expect(type(usd, '4.5.').text, '4.5');
      // Leading zeros collapse.
      expect(type(usd, '007').text, '7');
      expect(type(usd, '0.07').minor, 7);
      // At most nine whole digits.
      expect(type(usd, '1234567890').text, '123456789');
      // Unknown keys do nothing.
      expect(usd.press('x'), usd);
    });

    test('currencies without decimals: no separator, a 000 key', () {
      final idr = const AmountInput(0);
      expect(type(idr, '25.5').text, '255');
      expect(type(idr, '25').press(AmountInput.thousandKey).minor, 25000);
      expect(
        type(
          idr,
          '25',
        ).press(AmountInput.thousandKey).press(AmountInput.thousandKey).minor,
        25000000,
      );
      // Not on an empty or zero amount, nor past nine digits.
      expect(idr.press(AmountInput.thousandKey), idr);
      expect(type(idr, '0').press(AmountInput.thousandKey).text, '0');
      expect(
        type(idr, '1234567').press(AmountInput.thousandKey).text,
        '1234567',
      );
      // 000 after a decimal point makes no sense for USD either.
      expect(type(const AmountInput(2), '1.').press('000').text, '1.');
    });

    test('backspace', () {
      final usd = type(const AmountInput(2), '12.5');
      expect(type(usd, '<').text, '12.');
      expect(type(usd, '<<').text, '12');
      expect(type(usd, '<<<<<<').text, '');
      expect(type(usd, '<<<<<<').minor, 0);
    });

    test('editing starts from the stored amount', () {
      expect(AmountInput.fromMinor(4550, 2).text, '45.5');
      expect(AmountInput.fromMinor(4505, 2).text, '45.05');
      expect(AmountInput.fromMinor(4500, 2).text, '45');
      expect(AmountInput.fromMinor(7, 2).text, '0.07');
      expect(AmountInput.fromMinor(25000, 0).text, '25000');
      expect(AmountInput.fromMinor(0, 2).isEmpty, isTrue);
      for (final minor in [1, 99, 100, 101, 4550, 123456789]) {
        expect(AmountInput.fromMinor(minor, 2).minor, minor);
        expect(AmountInput.fromMinor(minor, 0).minor, minor);
      }
    });

    test('what the keypad shows, per locale', () {
      final tr = Money('TRY', 'tr');
      expect(type(const AmountInput(2), '1234.5').display(tr), '1.234,5');
      expect(type(const AmountInput(2), '1234.').display(tr), '1.234,');
      expect(const AmountInput(2).display(tr), '0');
      final en = Money('USD', 'en');
      expect(type(const AmountInput(2), '1234.05').display(en), '1,234.05');
      final id = Money('IDR', 'id');
      expect(
        type(const AmountInput(0), '25').press('000').display(id),
        '25.000',
      );
    });
  });
}
