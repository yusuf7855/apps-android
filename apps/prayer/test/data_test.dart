import 'dart:convert';
import 'dart:io';

import 'package:app_core/app_core.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:prayer_app/config.dart';
import 'package:prayer_app/data/fold.dart';
import 'package:prayer_app/data/hijri.dart';
import 'package:prayer_app/data/places.dart';
import 'package:prayer_app/data/verses.dart';
import 'package:prayer_app/state/providers.dart';

void main() {
  test('remote defaults: no full-screen ads, no launch paywall', () {
    final remote = RemoteConfig(
      deepMerge(kCoreRemoteDefaults, appConfig.remoteDefaults),
    );
    expect(remote.ads.banner, isTrue);
    expect(remote.ads.interstitial, isFalse);
    expect(remote.ads.appOpen, isFalse);
    expect(remote.paywallLaunchEveryNSessions, 0);
    expect(appConfig.showPaywallAfterOnboarding, isFalse);
    expect(appConfig.kidsMode, isFalse);
    // Turkish first, and the name on the home screen per language.
    expect(appConfig.defaultLocale?.languageCode, 'tr');
    expect(appConfig.nameFor('tr'), 'Vakit');
    expect(appConfig.nameFor('en'), 'Salah');
    expect(
      (remote.raw['prayer']! as Map)['freeFavorites'],
      kDefaultFreeFavorites,
    );
  });

  group('Hijri and Ramadan', () {
    test('today in Umm al-Qura, and the user adjustment', () {
      final today = DateTime(2026, 11, 30);
      expect(HijriDate.of(today), const HijriDate(1448, 6, 20));
      // Diyanet says 21 Cemaziyelahir: a +1 adjustment shows that.
      expect(HijriDate.of(today, adjustment: 1), const HijriDate(1448, 6, 21));
      expect(HijriDate.of(today, adjustment: -2), const HijriDate(1448, 6, 18));
    });

    test('Ramadan 1448: 8 Feb – 8 Mar 2027, Eid 9 Mar, Qadr 5 Mar', () {
      final p = kRamadans.firstWhere((r) => r.hijriYear == 1448);
      expect(p.approximate, isFalse);
      expect(p.start, DateTime(2027, 2, 8));
      expect(p.start.weekday, DateTime.monday);
      expect(p.eid, DateTime(2027, 3, 9));
      expect(p.eid.weekday, DateTime.tuesday);
      expect(p.days, 29);
      expect(p.lastDay, DateTime(2027, 3, 8));
      expect(p.qadrEvening, DateTime(2027, 3, 5));
      expect(p.qadrEvening.weekday, DateTime.friday);
      expect(p.dates, hasLength(29));
      expect(p.dates.first, p.start);
      // Umm al-Qura agrees on 1448.
      expect(HijriDate.of(p.start), const HijriDate(1448, 9, 1));
      expect(HijriDate.of(p.eid), const HijriDate(1448, 10, 1));
    });

    test('the table is in order and only the future years are estimates', () {
      for (var i = 1; i < kRamadans.length; i++) {
        expect(kRamadans[i].start.isAfter(kRamadans[i - 1].eid), isTrue);
        expect(kRamadans[i].hijriYear, kRamadans[i - 1].hijriYear + 1);
      }
      for (final p in kRamadans) {
        expect(p.days, inInclusiveRange(29, 30));
        expect(p.approximate, p.hijriYear > 1448);
        if (p.approximate) {
          expect(HijriDate.of(p.start).month, 9);
          expect(HijriDate.of(p.start).day, 1);
        }
      }
    });

    test('status through the season', () {
      RamadanStatus at(int m, int d, [int y = 2027]) =>
          RamadanStatus.at(DateTime(y, m, d));
      final today = at(11, 30, 2026);
      expect(today.isRamadan, isFalse);
      expect(today.daysUntil, 70);
      expect(today.showCountdown, isFalse);
      expect(at(12, 10, 2026).showCountdown, isTrue);
      expect(at(2, 7).daysUntil, 1);
      expect(at(2, 7).isEve, isTrue);
      expect(at(2, 8).isRamadan, isTrue);
      expect(at(2, 8).day, 1);
      expect(at(2, 19).day, 12);
      expect(at(3, 5).isQadrEvening, isTrue);
      expect(at(3, 6).day, 27);
      expect(at(3, 8).day, 29);
      expect(at(3, 9).isRamadan, isFalse);
      expect(at(3, 9).isEid, isTrue);
      expect(at(3, 11).isEid, isTrue);
      // After Eid: the next one (1449, approximate).
      final after = at(3, 12);
      expect(after.isEid, isFalse);
      expect(after.period!.hijriYear, 1449);
      expect(after.period!.approximate, isTrue);
      expect(RamadanStatus.at(DateTime(2031, 1, 1)).period, isNull);
    });
  });

  group('city search', () {
    final db = CityDatabase.parse(
      File('assets/data/cities.tsv').readAsStringSync(),
    );

    test('the database: size, zones, admin regions, attribution', () {
      expect(db.places.length, greaterThan(30000));
      final head = File('assets/data/cities.tsv').readAsLinesSync().first;
      expect(head, contains('GeoNames'));
      expect(head, contains('CC BY 4.0'));
      expect(File('assets/data/cities.tsv').lengthSync(), lessThan(2200000));
      // Biggest first.
      expect(
        db.places.first.population,
        greaterThanOrEqualTo(db.places[100].population),
      );
    });

    test('diacritics and Turkish letters do not matter', () {
      expect(fold('Kadıköy'), 'kadikoy');
      expect(fold('İSTANBUL'), 'istanbul');
      expect(fold('Şanlıurfa'), 'sanliurfa');
      expect(fold('São Paulo'), 'sao paulo');
      expect(fold('Xi’an'), 'xi an');
      expect(fold('Saint-Étienne'), 'saint etienne');
      expect(fold('Düsseldorf'), 'dusseldorf');
      final kadikoy = db.search('kadikoy').first;
      expect(kadikoy.name, 'Kadıköy');
      expect(kadikoy.country, 'TR');
      expect(kadikoy.regionIn('tr'), 'İstanbul');
      expect(db.search('uskudar').first.name, 'Üsküdar');
      expect(db.search('sanliurfa').first.country, 'TR');
    });

    test('names in other languages find the city', () {
      final london = db.search('londra').first;
      expect(london.name, 'London');
      expect(london.country, 'GB');
      expect(london.nameIn('tr'), 'Londra');
      final mecca = db.search('mekke').first;
      expect(mecca.country, 'SA');
      expect(mecca.nameIn('tr'), 'Mekke');
      expect(db.search('münih').first.nameIn('de'), 'München');
      expect(db.search('istanbul').first.nameIn('tr'), 'İstanbul');
      expect(db.search('istanbul').first.zone, 'Europe/Istanbul');
    });

    test('bigger cities first; word prefixes match too', () {
      final results = db.search('london');
      expect(results.first.country, 'GB'); // before London, Ontario
      expect(results.any((p) => p.country == 'CA'), isTrue);
      expect(db.search('new york').first.country, 'US');
      expect(db.search('york').any((p) => p.country == 'US'), isTrue);
      expect(db.search(''), isEmpty);
      expect(db.search('  '), isEmpty);
      expect(db.search('zzzzqqq'), isEmpty);
    });

    test('the nearest city names a GPS fix', () {
      final near = db.nearest(40.985, 29.06)!; // Kadıköy
      expect(near.country, 'TR');
      expect(near.zone, 'Europe/Istanbul');
      // In Turkey: the district, as Diyanet lists it.
      expect(near.name, 'Kadıköy');
      expect(near.regionIn('tr'), 'İstanbul');
      expect(db.nearest(41.02, 28.935)!.name, 'Fatih');
      expect(db.nearest(39.93, 32.86)!.regionIn('tr'), 'Ankara');
      // In a district of a big city: the city's name.
      expect(db.nearest(52.52, 13.40)!.name, 'Berlin');
      // In a town: the town.
      expect(db.nearest(40.66, 29.27)!.name, 'Yalova');
    });

    test('places survive a round trip', () {
      final p = db.search('kadikoy').first.copyWith(fromGps: true);
      expect(Place.tryParse(p.toMap()), p);
      expect(Place.tryParse(p.toMap())!.fromGps, isTrue);
      expect(Place.tryParse(null), isNull);
      expect(Place.tryParse(const {'name': 'x'}), isNull);
    });
  });

  group('verses', () {
    final text = File('assets/data/verses.json').readAsStringSync();
    final book = VerseBook.parse(text);

    test('about 120 daily verses and one for every day of Ramadan', () {
      expect(book.daily.length, inInclusiveRange(115, 135));
      expect(book.ramadan, hasLength(30));
      expect(
        book.daily.map((v) => v.ref).toSet(),
        hasLength(book.daily.length),
      );
    });

    test('every entry: Arabic and three meals, verse by verse', () {
      for (final v in [...book.daily, ...book.ramadan]) {
        final n = v.to - v.from + 1;
        expect(n, inInclusiveRange(1, 6), reason: v.ref);
        expect(v.arabic, hasLength(n), reason: v.ref);
        for (final t in v.arabic) {
          expect(t.trim(), isNotEmpty, reason: v.ref);
          expect(RegExp('[؀-ۿ]').hasMatch(t), isTrue, reason: v.ref);
        }
        for (final lang in MealLanguage.values) {
          expect(v.meals[lang], hasLength(n), reason: '${v.ref} ${lang.name}');
          for (final t in v.meals[lang]!) {
            expect(t.trim(), isNotEmpty, reason: '${v.ref} ${lang.name}');
          }
        }
        expect(v.themes, isNotEmpty, reason: v.ref);
        expect(book.surahName(v.surah, 'tr'), isNot('${v.surah}'));
        expect(book.surahArabic(v.surah), isNotEmpty);
      }
    });

    test('short enough for a notification', () {
      for (final v in book.daily) {
        expect(
          v.meal(MealLanguage.tr).length,
          lessThanOrEqualTo(320),
          reason: v.ref,
        );
        expect(
          v.meal(MealLanguage.en).length,
          lessThanOrEqualTo(320),
          reason: v.ref,
        );
        // Indonesian runs about a quarter longer.
        expect(
          v.meal(MealLanguage.id).length,
          lessThanOrEqualTo(400),
          reason: v.ref,
        );
      }
      for (final v in book.ramadan) {
        // 2:185, the verse of Ramadan itself, is the one long exception.
        final limit = v.ref == '2:185' ? 800 : 400;
        for (final l in MealLanguage.values) {
          expect(v.meal(l).length, lessThanOrEqualTo(limit), reason: v.ref);
        }
      }
    });

    test('the sources and licences are recorded in the asset', () {
      final json = jsonDecode(text) as Map<String, Object?>;
      final source = json['_source']! as Map;
      expect(source['ar'], contains('Tanzil'));
      expect(source['ar'], contains('CC BY 3.0'));
      expect(source['tr'], contains('Elmalılı'));
      expect(source['en'], contains('Pickthall'));
      expect(source['id'], contains('Kementerian Agama'));
    });

    test('Ramadan verses: fasting first, the Night of Power on day 27', () {
      expect(book.ramadanDay(1).ref, '2:183');
      expect(book.ramadanDay(2).ref, '2:185');
      expect(book.ramadanDay(27).ref, '97:1-5');
      expect(book.ramadanDay(30).ref, book.ramadan.last.ref);
    });

    test('verse of the day: same for everyone, no repeats in a day', () {
      final d = DateTime(2027, 2, 20);
      expect(book.forDay(d).ref, book.forDay(DateTime(2027, 2, 20, 18)).ref);
      final slots = {for (var s = 0; s < 3; s++) book.forDay(d, slot: s).ref};
      expect(slots, hasLength(3));
      // The rotation covers every verse.
      final seen = <String>{};
      for (var i = 0; i < book.daily.length; i++) {
        seen.add(book.forDay(Dates.addDays(d, i)).ref);
      }
      expect(seen, hasLength(book.daily.length));
      expect(book.byRef('2:186'), isNotNull);
      expect(book.byRef('9:999'), isNull);
      expect(book.reference(book.byRef('2:186')!, 'tr'), 'Bakara 2:186');
      expect(book.reference(book.byRef('2:186')!, 'id'), 'Al-Baqarah 2:186');
    });

    test('meal language follows the app language by default', () {
      expect(MealLanguageX.defaultFor('tr'), MealLanguage.tr);
      expect(MealLanguageX.defaultFor('id'), MealLanguage.id);
      for (final l in ['en', 'de', 'fr', 'es', 'pt']) {
        expect(MealLanguageX.defaultFor(l), MealLanguage.en);
      }
    });
  });
}
