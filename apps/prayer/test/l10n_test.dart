import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:material_ui/material_ui.dart' show Locale;
import 'package:prayer_app/data/calc/prayer_times.dart';
import 'package:prayer_app/data/hijri.dart';
import 'package:prayer_app/l10n/gen/app_localizations.dart';
import 'package:prayer_app/services/notification_sync.dart';
import 'package:prayer_app/ui/format.dart';

/// Every language has every message, with the same placeholders, and the
/// lists the UI splits have the right length.
void main() {
  setUpAll(() => initializeDateFormatting());
  const languages = ['en', 'tr', 'de', 'es', 'fr', 'pt', 'id'];
  Map<String, Object?> arb(String lang) =>
      jsonDecode(File('lib/l10n/app_$lang.arb').readAsStringSync())
          as Map<String, Object?>;
  final template = arb('en');
  final keys = template.keys.where((k) => !k.startsWith('@')).toSet();

  // Placeholders, not the words of a plural branch ("=0{Today}").
  Set<String> placeholders(String message) => {
    for (final m in RegExp(r'(?<![=\w])\{(\w+)[,}]').allMatches(message))
      m[1]!,
  };

  test('the app speaks seven languages', () {
    expect(
      AppLocalizations.supportedLocales.map((l) => l.languageCode).toSet(),
      languages.toSet(),
    );
  });

  for (final lang in languages) {
    test('$lang: complete, same placeholders, no leftovers', () {
      final messages = arb(lang);
      final own = messages.keys.where((k) => !k.startsWith('@')).toSet();
      expect(keys.difference(own), isEmpty, reason: 'missing in $lang');
      expect(own.difference(keys), isEmpty, reason: 'unknown in $lang');
      for (final k in keys) {
        final text = messages[k]! as String;
        expect(text.trim(), isNotEmpty, reason: '$lang.$k');
        expect(
          placeholders(text),
          placeholders(template[k]! as String),
          reason: '$lang.$k',
        );
      }
      final l10n = lookupAppLocalizations(Locale(lang));
      expect(l10n.hijriMonths.split('|'), hasLength(12));
      expect(l10n.compassPoints.split('|'), hasLength(8));
      // Plurals render.
      expect(l10n.ramadanInDays(1), isNot(l10n.ramadanInDays(25)));
      expect(l10n.ramadanInDays(25), contains('25'));
    });
  }

  test('religious terms per language', () {
    String names(String lang) {
      final l10n = lookupAppLocalizations(Locale(lang));
      return [for (final p in Prayer.values) prayerName(l10n, p)].join(' ');
    }

    expect(names('tr'), 'İmsak Güneş Öğle İkindi Akşam Yatsı');
    expect(names('id'), 'Subuh Terbit Dzuhur Ashar Maghrib Isya');
    expect(names('en'), 'Fajr Sunrise Dhuhr Asr Maghrib Isha');
    final tr = lookupAppLocalizations(const Locale('tr'));
    expect(formatHijri(tr, const HijriDate(1448, 9, 1)), '1 Ramazan 1448');
    expect(tr.imsakiyeTitle, 'İmsakiye');
  });

  test('notification texts', () {
    final tr = L10nNotificationTexts(l10nFor('tr'), 'tr');
    final t = DateTime(2026, 11, 30, 12, 58);
    expect(
      tr.prayerTitle(Prayer.dhuhr, tr.time(t), 'İstanbul'),
      'Öğle vakti — İstanbul 12:58',
    );
    expect(tr.preAlertTitle(Prayer.maghrib, 15), 'Akşam vaktine 15 dakika');
    final en = L10nNotificationTexts(l10nFor('en'), 'en');
    // A no-break space before AM/PM (CLDR's narrow one isn't in the font).
    expect(en.time(t), '12:58\u00a0PM');
    expect(en.iftarTitle('6:05 PM', 'London'), 'Iftar — London 6:05 PM');
    // Unknown languages fall back to English.
    expect(l10nFor('ja').localeName, 'en');
  });

  test('countdown format', () {
    expect(
      formatCountdown(const Duration(hours: 1, minutes: 2, seconds: 3)),
      '1:02:03',
    );
    expect(formatCountdown(const Duration(minutes: 9, seconds: 5)), '09:05');
    expect(formatCountdown(const Duration(seconds: -4)), '00:00');
  });
}
