import 'package:flutter/foundation.dart';
import 'package:intl/intl.dart';

/// Currencies offered in the picker (ISO 4217): the app's languages first,
/// then the rest of the world roughly by how many people use them.
const kCurrencies = <String>[
  'USD', 'EUR', 'TRY', 'BRL', 'IDR', 'GBP', 'MXN', 'ARS', 'COP', 'CLP', //
  'PEN', 'CAD', 'AUD', 'NZD', 'CHF', 'SEK', 'NOK', 'DKK', 'PLN', 'CZK',
  'HUF', 'RON', 'UAH', 'JPY', 'KRW', 'CNY', 'INR', 'PHP', 'MYR', 'SGD',
  'THB', 'VND', 'ZAR', 'NGN', 'EGP', 'SAR', 'AED', 'MAD',
];

/// A flag for each currency in [kCurrencies] (the picker's only "name":
/// it reads the same in every language).
const kCurrencyFlags = <String, String>{
  'USD': '🇺🇸', 'EUR': '🇪🇺', 'TRY': '🇹🇷', 'BRL': '🇧🇷', 'IDR': '🇮🇩', //
  'GBP': '🇬🇧', 'MXN': '🇲🇽', 'ARS': '🇦🇷', 'COP': '🇨🇴', 'CLP': '🇨🇱',
  'PEN': '🇵🇪', 'CAD': '🇨🇦', 'AUD': '🇦🇺', 'NZD': '🇳🇿', 'CHF': '🇨🇭',
  'SEK': '🇸🇪', 'NOK': '🇳🇴', 'DKK': '🇩🇰', 'PLN': '🇵🇱', 'CZK': '🇨🇿',
  'HUF': '🇭🇺', 'RON': '🇷🇴', 'UAH': '🇺🇦', 'JPY': '🇯🇵', 'KRW': '🇰🇷',
  'CNY': '🇨🇳', 'INR': '🇮🇳', 'PHP': '🇵🇭', 'MYR': '🇲🇾', 'SGD': '🇸🇬',
  'THB': '🇹🇭', 'VND': '🇻🇳', 'ZAR': '🇿🇦', 'NGN': '🇳🇬', 'EGP': '🇪🇬',
  'SAR': '🇸🇦', 'AED': '🇦🇪', 'MAD': '🇲🇦',
};

const kFallbackCurrency = 'USD';

/// Digits after the decimal point for [code] (intl's ISO table: 2 for
/// most, 0 for IDR, JPY, KRW, CLP, COP, HUF, VND…).
int currencyDigits(String code) =>
    NumberFormat.currency(locale: 'en', name: code).decimalDigits ?? 2;

/// 10^[digits]: minor units per whole unit.
int unitScale(int digits) {
  var scale = 1;
  for (var i = 0; i < digits; i++) {
    scale *= 10;
  }
  return scale;
}

/// The currency a new user most likely uses: the device region's (en_GB →
/// GBP, es_MX → MXN, pt_PT → EUR) or else the language's (tr → TRY, de /
/// es / fr → EUR, pt → BRL, id → IDR); USD when neither is offered.
String defaultCurrencyFor(String languageCode, [String? countryCode]) {
  final tags = [
    if (countryCode != null && countryCode.isNotEmpty)
      '${languageCode}_$countryCode',
    languageCode,
  ];
  for (final tag in tags) {
    if (!NumberFormat.localeExists(tag)) continue;
    final code = NumberFormat.simpleCurrency(locale: tag).currencyName;
    if (code != null && kCurrencies.contains(code)) return code;
  }
  return kFallbackCurrency;
}

/// Moves an amount between currencies with different minor units while
/// keeping its face value (12.34 USD → 12 IDR → 12.00 EUR). Used when the
/// user switches currency: amounts are relabelled, never converted.
int rescaleMinor(int amount, int fromDigits, int toDigits) {
  if (fromDigits == toDigits) return amount;
  if (toDigits > fromDigits) {
    return amount * unitScale(toDigits - fromDigits);
  }
  final div = unitScale(fromDigits - toDigits);
  // Half away from zero, in integers.
  final q = amount.abs() ~/ div;
  final r = amount.abs() % div;
  final rounded = r * 2 >= div ? q + 1 : q;
  return amount < 0 ? -rounded : rounded;
}

/// Formats amounts stored in minor units for one currency and UI locale.
class Money {
  Money(this.currency, String locale)
    : digits = currencyDigits(currency),
      _full = NumberFormat.simpleCurrency(locale: locale, name: currency),
      _whole = NumberFormat.simpleCurrency(
        locale: locale,
        name: currency,
        decimalDigits: 0,
      ),
      _compact = NumberFormat.compactSimpleCurrency(
        locale: locale,
        name: currency,
        decimalDigits: 0,
      ),
      _decimal = NumberFormat.decimalPattern(locale);

  final String currency;
  final int digits;
  final NumberFormat _full;
  final NumberFormat _whole;
  final NumberFormat _compact;
  final NumberFormat _decimal;

  int get scale => unitScale(digits);

  /// The symbol the UI shows (`₺`, `€`, `R$`, `Rp`, `$`…).
  String get symbol => _full.currencySymbol;

  /// Whether the symbol goes before the number in this locale.
  bool get symbolFirst => _full.format(1).trim().startsWith(symbol);

  /// The locale's decimal separator (`.` or `,`).
  String get decimalSeparator => _decimal.symbols.DECIMAL_SEP;

  double toMajor(int minor) => minor / scale;

  /// `₺1.234,50`; whole amounts without decimals (`₺45`) unless
  /// [decimals] is set.
  String format(int minor, {bool decimals = false}) {
    final value = toMajor(minor);
    return !decimals && minor % scale == 0
        ? _whole.format(value)
        : _full.format(value);
  }

  /// Short form for chart labels: `₺12K`, `€950`.
  String compact(int minor) => _compact.format(toMajor(minor).round());

  /// A whole number grouped for the locale (`12.500`).
  String group(int whole) => _decimal.format(whole);
}

/// What the amount keypad has typed so far: digits with at most one `.`,
/// at most [digits] places after it and [maxWholeDigits] before it.
@immutable
class AmountInput {
  const AmountInput(this.digits, [this.text = '']);

  /// An existing amount, ready to edit (`4550` cents → `45.5`).
  factory AmountInput.fromMinor(int minor, int digits) {
    if (minor <= 0) return AmountInput(digits);
    final scale = unitScale(digits);
    final whole = minor ~/ scale;
    final frac = minor % scale;
    if (frac == 0) return AmountInput(digits, '$whole');
    var f = frac.toString().padLeft(digits, '0');
    while (f.endsWith('0')) {
      f = f.substring(0, f.length - 1);
    }
    return AmountInput(digits, '$whole.$f');
  }

  static const maxWholeDigits = 9;

  /// Keys besides `0`–`9`.
  static const decimalKey = '.';
  static const thousandKey = '000';
  static const backspaceKey = '<';

  /// Decimal places of the currency (0 for IDR, JPY…).
  final int digits;
  final String text;

  bool get isEmpty => text.isEmpty;

  String get _whole => text.split('.').first;

  String? get _fraction => text.contains('.') ? text.split('.').last : null;

  /// The typed amount in minor units.
  int get minor {
    if (text.isEmpty) return 0;
    final whole = int.tryParse(_whole) ?? 0;
    final frac = (_fraction ?? '').padRight(digits, '0');
    return whole * unitScale(digits) +
        (digits == 0 ? 0 : int.parse(frac.substring(0, digits)));
  }

  bool get isValid => minor > 0;

  /// The next state after pressing [key]; the same state when the key
  /// can't be used (too many digits, a second separator…).
  AmountInput press(String key) {
    switch (key) {
      case backspaceKey:
        return text.isEmpty
            ? this
            : AmountInput(digits, text.substring(0, text.length - 1));
      case decimalKey:
        if (digits == 0 || text.contains('.')) return this;
        return AmountInput(digits, text.isEmpty ? '0.' : '$text.');
      case thousandKey:
        if (text.isEmpty || minor == 0 || text.contains('.')) return this;
        if (_whole.length + 3 > maxWholeDigits) return this;
        return AmountInput(digits, '${text}000');
    }
    if (key.length != 1 || !'0123456789'.contains(key)) return this;
    final fraction = _fraction;
    if (fraction != null) {
      return fraction.length >= digits
          ? this
          : AmountInput(digits, '$text$key');
    }
    if (text == '0') return AmountInput(digits, key);
    if (_whole.length >= maxWholeDigits) return this;
    return AmountInput(digits, '$text$key');
  }

  /// The typed amount as the keypad shows it: grouped, with the locale's
  /// separator and exactly the decimals typed so far (`1.234,5`).
  String display(Money money) {
    if (text.isEmpty) return '0';
    final whole = money.group(int.tryParse(_whole) ?? 0);
    final fraction = _fraction;
    return fraction == null
        ? whole
        : '$whole${money.decimalSeparator}$fraction';
  }

  @override
  bool operator ==(Object other) =>
      other is AmountInput && other.digits == digits && other.text == text;

  @override
  int get hashCode => Object.hash(digits, text);

  @override
  String toString() => 'AmountInput($text, $digits)';
}
