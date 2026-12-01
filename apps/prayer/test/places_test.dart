import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:prayer_app/data/places.dart';
import 'package:prayer_app/data/suggest.dart';
import 'package:prayer_app/state/providers.dart';

import 'support.dart';

void main() {
  final db = CityDatabase.parse(
    File('assets/data/cities.tsv').readAsStringSync(),
  );
  List<String> names(Iterable<Place> places) => [
    for (final p in places) p.name,
  ];

  group('Turkey, province by province', () {
    test('81 provinces with official names, 973 districts', () {
      final provinces = db.turkishProvinces;
      expect(provinces, hasLength(81));
      expect(provinces.map((p) => p.name).toSet(), kTurkishProvinces.toSet());
      expect(provinces.map((p) => p.plate).toSet(), hasLength(81));
      final districts = provinces.fold(0, (n, p) => n + p.districtCount);
      expect(districts, 973);
      // Turkish alphabetical order: Ç after C, I before İ, Ş after S.
      final order = provinces.map((p) => p.name).toList();
      expect(order.first, 'Adana');
      expect(order.indexOf('Çanakkale'), greaterThan(order.indexOf('Bursa')));
      expect(order.indexOf('Çorum'), lessThan(order.indexOf('Denizli')));
      expect(order.indexOf('Iğdır'), lessThan(order.indexOf('İstanbul')));
      expect(order.indexOf('Şanlıurfa'), greaterThan(order.indexOf('Sivas')));
      expect(order.last, 'Zonguldak');
    });

    Province province(String name) =>
        db.turkishProvinces.firstWhere((p) => p.name == name);

    test('a province lists its centre first, then its districts', () {
      final adiyaman = db.districtsOf(province('Adıyaman'));
      expect(names(adiyaman), [
        'Adıyaman',
        'Besni',
        'Çelikhan',
        'Gerger',
        'Gölbaşı',
        'Kâhta',
        'Samsat',
        'Sincik',
        'Tut',
      ]);
      expect(db.kindOf(adiyaman.first), PlaceKind.provinceCentre);
      expect(province('Adıyaman').plate, 2);
      // A metropolitan province: the city, then its 39 districts.
      final istanbul = db.districtsOf(province('İstanbul'));
      expect(istanbul.first.name, 'İstanbul');
      expect(db.kindOf(istanbul.first), PlaceKind.metroCentre);
      expect(istanbul, hasLength(40));
      expect(
        names(istanbul),
        containsAll(['Kadıköy', 'Üsküdar', 'Beşiktaş', 'Esenyurt', 'Şile']),
      );
      for (final p in istanbul) {
        expect(p.zone, 'Europe/Istanbul');
        expect(p.regionIn('tr'), 'İstanbul');
      }
      // Small provinces have all theirs, under Diyanet's spellings.
      expect(names(db.districtsOf(province('Bayburt'))), [
        'Bayburt',
        'Aydıntepe',
        'Demirözü',
      ]);
      expect(
        names(db.districtsOf(province('Hakkâri'))),
        containsAll(['Şemdinli', 'Yüksekova', 'Çukurca', 'Derecik']),
      );
      expect(names(db.districtsOf(province('Hakkâri'))), hasLength(5));
    });

    test('district names are clean', () {
      for (final p in db.turkishProvinces) {
        for (final d in db.districtsOf(p)) {
          expect(d.name, isNot(contains('İlçesi')), reason: d.name);
          expect(d.name, isNot(contains('Merkez ')), reason: d.name);
          expect(d.name, isNot(contains('/')), reason: d.name);
          // Turkish names in every language (no "Chalkedon").
          expect(d.nameIn('de'), anyOf(d.name, d.name.replaceAll('İ', 'I')));
        }
      }
    });

    test('Turkish sort order', () {
      final words = ['Şile', 'Sarıyer', 'Çatalca', 'Cide', 'İzmit', 'Iğdır']
        ..sort(compareTurkish);
      expect(words, ['Cide', 'Çatalca', 'Iğdır', 'İzmit', 'Sarıyer', 'Şile']);
    });
  });

  group('suggestions before typing', () {
    test('Turkey: the biggest provinces\' centres', () {
      final top = db.topCities('TR');
      expect(names(top.take(4)), ['İstanbul', 'Ankara', 'İzmir', 'Bursa']);
      expect(top, hasLength(8));
      expect(top.every((p) => db.kindOf(p).isCentre), isTrue);
    });

    test('elsewhere: one city per metropolitan area', () {
      final de = names(db.topCities('DE'));
      expect(de.first, 'Berlin');
      expect(de, containsAll(['Hamburg', 'Köln']));
      final us = db.topCities('US');
      expect(us.first.name, 'New York City');
      // Brooklyn and Queens are inside New York: not suggested.
      expect(names(us), isNot(contains('Brooklyn')));
      expect(db.topCities('ID').first.name, 'Jakarta');
      expect(db.topCities('ZZ'), isEmpty);
    });

    test('which country: Turkish UI, then the phone\'s region', () {
      expect(suggestionCountry(language: 'tr', localeCountry: 'US'), 'TR');
      expect(suggestionCountry(language: 'en', localeCountry: 'us'), 'US');
      expect(suggestionCountry(language: 'de', zoneCountry: 'AT'), 'AT');
      expect(suggestionCountry(language: 'id'), 'ID');
      expect(suggestionCountry(language: 'en'), 'GB');
      expect(suggestionCountry(language: 'ja'), 'GB');
      expect(db.countryOfZone('Europe/Istanbul'), 'TR');
      expect(db.countryOfZone('Europe/Berlin'), 'DE');
      expect(db.countryOfZone('Mars/Olympus'), isNull);
    });

    test('a Turkish speaker in Germany gets both', () {
      final s = citySuggestions(
        db,
        language: 'tr',
        localeCountry: 'DE',
        zone: 'Europe/Berlin',
      );
      expect(s.country, 'TR');
      expect(s.popular.first.name, 'İstanbul');
      expect(s.nearbyCountry, 'DE');
      expect(s.nearby.first.name, 'Berlin');
      expect(s.turkey, isTrue);
      // English in Turkey: Turkish cities, and the province browser.
      final en = citySuggestions(db, language: 'en', localeCountry: 'TR');
      expect(en.country, 'TR');
      expect(en.turkey, isTrue);
      final fr = citySuggestions(db, language: 'fr', zone: 'Europe/Paris');
      expect(fr.country, 'FR');
      expect(fr.popular.first.name, 'Paris');
      expect(fr.nearby, isEmpty);
      expect(fr.turkey, isFalse);
      // An unknown region falls back to the language's country.
      expect(
        citySuggestions(
          db,
          language: 'de',
          localeCountry: 'XX',
        ).popular.first.name,
        'Berlin',
      );
    });
  });

  testWidgets('setup in Turkish: Turkish cities, then province → district', (
    tester,
  ) async {
    final services = await createServices(tester);
    final clock = FakeClock.istanbul(DateTime(2026, 11, 30), 10, 0);
    final container = await launchApp(
      tester,
      services,
      clock: clock,
      locale: null,
      // An emulator in the US: the Turkish UI still suggests Turkey.
      region: (country: 'US', zone: null),
    );
    expect(find.text('Nerede namaz kılıyorsunuz?'), findsOneWidget);
    expect(find.text('Büyük şehirler'), findsNothing); // flag + label
    expect(find.textContaining('Büyük şehirler'), findsOneWidget);
    expect(find.text('İstanbul'), findsOneWidget);
    expect(find.text('Ankara'), findsOneWidget);
    expect(find.text('New York City'), findsNothing);

    await tap(tester, find.byKey(const ValueKey('browse-turkey')), 16);
    expect(find.text('İl seçin'), findsOneWidget);
    // By plate code.
    await tester.enterText(find.byKey(const ValueKey('browse-search')), '02');
    await pumpFrames(tester, 4);
    expect(find.text('Adıyaman'), findsOneWidget);
    expect(find.text('9 ilçe'), findsOneWidget);
    await tap(tester, find.byKey(const ValueKey('province-2')), 16);
    expect(find.text('İl merkezi'), findsOneWidget);
    await tap(tester, find.text('Kâhta'), 30);

    final place = container.read(profileProvider).place!;
    expect(place.name, 'Kâhta');
    expect(place.regionIn('tr'), 'Adıyaman');
    expect(find.text('İl seçin'), findsNothing);
    expect(find.text('Nerede namaz kılıyorsunuz?'), findsNothing);
    final picked = (await events(
      tester,
      services,
    )).where((e) => e.$1 == 'place_selected').single.$2;
    expect(picked, {'source': 'browse', 'first': true});
    await unmount(tester);
  });
}
