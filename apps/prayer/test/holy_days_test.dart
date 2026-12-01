import 'dart:io';

import 'package:app_core/app_core.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:prayer_app/data/calc/prayer_times.dart';
import 'package:prayer_app/data/hijri.dart';
import 'package:prayer_app/data/holy_days.dart';
import 'package:prayer_app/data/models.dart';
import 'package:prayer_app/data/places.dart';
import 'package:prayer_app/data/scheduler.dart';
import 'package:prayer_app/data/zones.dart';
import 'package:prayer_app/services/notification_sync.dart';
import 'package:prayer_app/state/providers.dart';

import 'support.dart';

void main() {
  setUpAll(() => initializeDateFormatting());
  ensureTimeZones();

  group('Diyanet\'s calendar', () {
    test('every date and weekday as Diyanet lists them', () {
      String row(HolyDay d) =>
          '${d.kind.name} ${Dates.dayKey(d.date)} ${d.date.weekday}';
      expect(kHolyDays.map(row), [
        'threeMonths 20261210 4', // Perşembe
        'regaip 20261210 4',
        'mirac 20270104 1', // Pazartesi
        'berat 20270122 5', // Cuma
        'ramadanStart 20270208 1',
        'qadr 20270305 5',
        'eidFitr 20270309 2', // Salı
        'eidAdha 20270516 7', // Pazar
        'hijriNewYear 20270606 7',
        'ashura 20270615 2',
        'mawlid 20270813 5',
        'threeMonths 20271129 1',
        'regaip 20271202 4',
        'mirac 20271224 5',
      ]);
      final eidAdha = kHolyDays.firstWhere(
        (d) => d.kind == HolyDayKind.eidAdha,
      );
      expect(eidAdha.lastDay, DateTime(2027, 5, 19));
      expect(
        kHolyDays.firstWhere((d) => d.kind == HolyDayKind.eidFitr).lastDay,
        DateTime(2027, 3, 11),
      );
    });

    test('agrees with the Ramadan table', () {
      final r = kRamadans.firstWhere((p) => p.hijriYear == 1448);
      DateTime of(HolyDayKind k) =>
          kHolyDays.firstWhere((d) => d.kind == k).date;
      expect(of(HolyDayKind.ramadanStart), r.start);
      expect(of(HolyDayKind.qadr), r.qadrEvening);
      expect(of(HolyDayKind.eidFitr), r.eid);
      // Umm al-Qura agrees on the months (Diyanet's 1 Muharrem 1449).
      expect(HijriDate.of(of(HolyDayKind.hijriNewYear)).year, 1449);
      expect(HijriDate.of(of(HolyDayKind.hijriNewYear)).month, 1);
    });

    test('what is still to come', () {
      final next = upcomingHolyDays(DateTime(2026, 12, 1));
      expect(next.first.kind, HolyDayKind.threeMonths);
      expect(daysUntil(DateTime(2026, 12, 1), next.first), 9);
      // An Eid counts as today while it lasts.
      final during = upcomingHolyDays(DateTime(2027, 5, 18));
      expect(during.first.kind, HolyDayKind.eidAdha);
      expect(daysUntil(DateTime(2027, 5, 18), during.first), 0);
      expect(upcomingHolyDays(DateTime(2028, 1, 1)), isEmpty);
    });
  });

  group('notifications', () {
    final db = CityDatabase.parse(
      File('assets/data/cities.tsv').readAsStringSync(),
    );
    final calc = PrayerCalculator(
      kIstanbul,
      const CalcSettings(),
      highLatitudeCountries: db.highLatitudeCountries,
    );
    final tr = l10nFor('tr');
    NotificationPlanner planner(NotificationPrefs prefs, {bool ios = false}) =>
        NotificationPlanner(
          calculator: calc,
          prefs: prefs,
          texts: L10nNotificationTexts(tr, 'tr'),
          placeName: 'İstanbul',
          languageCode: 'tr',
          ios: ios,
        );
    // Tuesday 1 December 2026, morning.
    final now = calc.at(DateTime(2026, 12, 1), 8);

    test('a kandil "tonight" before Maghrib, a day "tomorrow"', () {
      final plan = planner(const NotificationPrefs()).plan(now);
      final holy = plan.items.where((i) => i.kind == PlanKind.holyDay).toList();
      expect(holy, hasLength(2));
      final eve = holy.first.notification;
      expect(eve.title, 'Yarın Üç ayların başlangıcı');
      expect(eve.body, 'Recep, Şaban ve Ramazan: üç aylarınız mübarek olsun.');
      final local = calc.local(eve.at);
      expect((local.day, local.hour, local.minute), (9, 20, 0));
      final regaip = holy.last.notification;
      expect(regaip.title, 'Bu gece Regaip Kandili');
      expect(regaip.body, 'Kandiliniz mübarek olsun; dualarınız kabul olsun.');
      final maghrib = calc.day(DateTime(2026, 12, 10))[Prayer.maghrib];
      expect(regaip.at, maghrib.subtract(const Duration(hours: 1)));
      expect(regaip.channel!.id, 'holy_days');
      expect(regaip.payload, 'holy:regaip');
      // Off: none.
      final off = planner(const NotificationPrefs().copyWith(holyDays: false))
          .plan(now);
      expect(off.items.where((i) => i.kind == PlanKind.holyDay), isEmpty);
    });

    test('Eid and the Hijri new year texts', () {
      final texts = L10nNotificationTexts(tr, 'tr');
      HolyDay of(HolyDayKind k) => kHolyDays.firstWhere((d) => d.kind == k);
      expect(
        texts.holyDayTitle(of(HolyDayKind.eidAdha)),
        'Yarın Kurban Bayramı',
      );
      expect(
        texts.holyDayBody(of(HolyDayKind.eidAdha)),
        'Bayramınız şimdiden mübarek olsun.',
      );
      expect(
        texts.holyDayTitle(of(HolyDayKind.hijriNewYear)),
        'Yarın Hicri yılbaşı (1449)',
      );
      expect(texts.holyDayTitle(of(HolyDayKind.qadr)), 'Bu gece Kadir Gecesi');
      final en = L10nNotificationTexts(l10nFor('en'), 'en');
      expect(
        en.holyDayTitle(of(HolyDayKind.berat)),
        'Tonight: Laylat al-Bara\'at',
      );
      expect(en.fridayTitle(), "Jumu'ah Mubarak");
    });

    test('Friday: an hour before Dhuhr, only on Fridays', () {
      final plan = planner(const NotificationPrefs().copyWith(friday: true))
          .plan(now);
      final fridays = plan.items.where((i) => i.kind == PlanKind.friday);
      expect(
        [for (final f in fridays) calc.dateAt(f.at)],
        [DateTime(2026, 12, 4), DateTime(2026, 12, 11)],
      );
      final first = fridays.first.notification;
      final dhuhr = calc.day(DateTime(2026, 12, 4))[Prayer.dhuhr];
      expect(first.at, dhuhr.subtract(const Duration(hours: 1)));
      expect(first.title, 'Hayırlı Cumalar');
      expect(
        first.body,
        'Öğle vakti saat ${L10nNotificationTexts(tr, 'tr').time(calc.local(dhuhr))} '
        '(İstanbul). Cuma namazına hazırlanmak için güzel bir zaman.',
      );
      expect(first.id, PlanIds.friday(DateTime(2026, 12, 4)));
      // Off by default.
      expect(
        planner(const NotificationPrefs())
            .plan(now)
            .items
            .where((i) => i.kind == PlanKind.friday),
        isEmpty,
      );
    });

    test('iOS: everything on still fits in the 64-notification budget', () {
      final prefs = const NotificationPrefs().copyWith(
        friday: true,
        fridayMinutes: 45,
        preAlert: {Prayer.fajr: 15, Prayer.maghrib: 15},
        atTime: {for (final p in Prayer.values) p: true},
      );
      final plan = planner(prefs, ios: true).plan(now);
      expect(
        plan.items.length,
        lessThanOrEqualTo(NotificationService.maxPending),
      );
      final ids = plan.items.map((i) => i.id).toList();
      expect(ids.toSet(), hasLength(ids.length));
      // The first Friday and the kandil within reach are in.
      expect(plan.items.where((i) => i.kind == PlanKind.friday), isNotEmpty);
      final friday = plan.items.firstWhere((i) => i.kind == PlanKind.friday);
      expect(friday.at.isBefore(plan.until!), isTrue);
      // Nothing beyond the last prayer time but the renew reminder's
      // companions; everything in time order.
      for (var i = 1; i < plan.items.length; i++) {
        expect(plan.items[i].at.isBefore(plan.items[i - 1].at), isFalse);
      }
    });
  });

  testWidgets('home shows the next holy day; the page turns on Friday', (
    tester,
  ) async {
    final notifications = FakeNotificationService();
    final services = await createServices(
      tester,
      profile: istanbulProfile(),
      notifications: notifications,
    );
    final clock = FakeClock.istanbul(DateTime(2026, 12, 1), 10, 0);
    final container = await launchApp(tester, services, clock: clock);
    await reveal(tester, find.text('Start of the three holy months'));
    expect(find.text('In 9 days'), findsOneWidget);
    await tap(tester, find.text('Start of the three holy months'), 16);
    expect(find.text('Holy days'), findsWidgets);
    expect(find.text('Laylat al-Raghaib'), findsOneWidget);
    await reveal(tester, find.textContaining('Diyanet'));
    expect(find.textContaining('Diyanet'), findsWidgets);
    await scrollToTop(tester);
    expect(
      notifications.pending.values.any((n) => n.payload == 'friday'),
      isFalse,
    );
    await tap(tester, find.text('Friday reminder'), 16);
    expect(container.read(profileProvider).notifications.friday, isTrue);
    expect(
      notifications.pending.values.any((n) => n.payload == 'friday'),
      isTrue,
    );
    await unmount(tester);
  });
}
