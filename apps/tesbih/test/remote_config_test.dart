import 'dart:async';

import 'package:app_core/app_core.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:tesbih_app/config.dart';
import 'package:tesbih_app/data/days.dart';
import 'package:tesbih_app/data/dhikr.dart';
import 'package:tesbih_app/data/palettes.dart';
import 'package:tesbih_app/data/profile.dart';
import 'package:tesbih_app/services/reminders.dart';
import 'package:tesbih_app/state/providers.dart';

import 'support.dart';

class _Config extends RemoteConfigNotifier {
  _Config(this.overrides);

  final Map<String, Object?> overrides;

  @override
  RemoteConfig build() => RemoteConfig(
    deepMerge(
      deepMerge(kCoreRemoteDefaults, tesbihConfig.remoteDefaults),
      overrides,
    ),
  );
}

class _Premium extends PremiumNotifier {
  _Premium(this.value);

  final bool value;

  @override
  bool build() => value;
}

ProviderContainer _container({
  Map<String, Object?> remote = const {},
  bool premium = false,
  int custom = 0,
  TesbihPalette palette = TesbihPalette.classic,
}) {
  final c = ProviderContainer(
    overrides: [
      remoteConfigProvider.overrideWith(() => _Config(remote)),
      premiumProvider.overrideWith(() => _Premium(premium)),
      // A build with store keys (premium is sold).
      premiumAvailableProvider.overrideWithValue(true),
      customDhikrProvider.overrideWithValue([
        for (var i = 0; i < custom; i++)
          Dhikr(id: '$kCustomDhikrPrefix$i', name: '$i'),
      ]),
      profileProvider.overrideWithValue(TesbihProfile(palette: palette)),
    ],
  );
  addTearDown(c.dispose);
  return c;
}

void main() {
  test('config: backups, remote defaults, no full-screen ads', () {
    expect(tesbihConfig.appId, 'tesbih');
    expect(tesbihConfig.kidsMode, isFalse);
    expect(tesbihConfig.backupStores, [
      TesbihRepository.storeDays,
      TesbihRepository.storeDhikr,
      TesbihRepository.storeProfile,
    ]);
    expect(tesbihConfig.links.privacyPolicyUrl, endsWith('/privacy/tesbih'));
    final remote = RemoteConfig(
      deepMerge(kCoreRemoteDefaults, tesbihConfig.remoteDefaults),
    );
    expect(remote.value<num>('tesbih.freeCustomDhikr', 0), 3);
    expect(remote.value<num>('tesbih.freeHistoryDays', 0), 7);
    // Banners may show (list and stats only); interstitials and app-open
    // ads never, even if the backend only tunes their frequency.
    final ads = RemoteConfig(
      deepMerge(deepMerge(kCoreRemoteDefaults, tesbihConfig.remoteDefaults), {
        'ads': {'interstitialEveryN': 3},
      }),
    ).ads;
    expect(ads.banner, isTrue);
    expect(ads.interstitial, isFalse);
    expect(ads.appOpen, isFalse);
  });

  test('custom dhikr: three free, the backend can change that', () {
    expect(_container(custom: 2).read(canAddCustomDhikrProvider), isTrue);
    expect(_container(custom: 3).read(canAddCustomDhikrProvider), isFalse);
    expect(
      _container(custom: 3, premium: true).read(canAddCustomDhikrProvider),
      isTrue,
    );
    final generous = _container(
      custom: 3,
      remote: {
        'tesbih': {'freeCustomDhikr': 5},
      },
    );
    expect(generous.read(freeCustomDhikrProvider), 5);
    expect(generous.read(canAddCustomDhikrProvider), isTrue);
  });

  test('history: a week free, 30 days with premium or a remote change', () {
    final free = _container();
    expect(free.read(freeHistoryDaysProvider), 7);
    expect(free.read(rangeUnlockedProvider(StatsRange.week)), isTrue);
    expect(free.read(rangeUnlockedProvider(StatsRange.month)), isFalse);
    expect(
      _container(premium: true).read(rangeUnlockedProvider(StatsRange.month)),
      isTrue,
    );
    final month = _container(
      remote: {
        'tesbih': {'freeHistoryDays': 30},
      },
    );
    expect(month.read(rangeUnlockedProvider(StatsRange.month)), isTrue);
  });

  test('bead themes need premium; classic stays free', () {
    expect(
      _container(palette: TesbihPalette.rose).read(paletteProvider),
      TesbihPalette.classic,
    );
    expect(
      _container(
        palette: TesbihPalette.rose,
        premium: true,
      ).read(paletteProvider),
      TesbihPalette.rose,
    );
    expect(TesbihPalette.values.where((p) => p.free), [TesbihPalette.classic]);
    expect(tesbihConfig.gradient, TesbihPalette.classic.gradient);
  });

  group('daily reminder', () {
    TestWidgetsFlutterBinding.ensureInitialized();

    Future<void> settle() =>
        Future<void>.delayed(const Duration(milliseconds: 650));

    test('scheduled daily at the chosen time, cancelled when off', () async {
      final notifications = RecordingNotifications();
      final s = await openServices(notifications: notifications);
      final repo = TesbihRepository(s.db);
      await repo.saveProfile(
        const TesbihProfile(reminderOn: true, reminderMinutes: 5 * 60 + 45),
      );
      final c = containerFor(s);
      c.listen(reminderSyncProvider, (_, _) {});
      await settle();
      final r = notifications.daily[kReminderId]!;
      expect((r.hour, r.minute), (5, 45));
      expect(r.title, 'Tasbih');
      expect(r.body, 'Your dhikr for today is waiting');

      // In Turkish after a language change.
      await c.read(settingsProvider.notifier).setLocale('tr');
      await settle();
      expect(notifications.daily[kReminderId]!.title, 'Tesbih');
      expect(
        notifications.daily[kReminderId]!.body,
        'Bugünkü zikrin seni bekliyor',
      );

      await repo.saveProfile(const TesbihProfile());
      await settle();
      expect(notifications.daily, isEmpty);
    });

    test('off by default: nothing is scheduled', () async {
      final notifications = RecordingNotifications();
      final s = await openServices(notifications: notifications);
      final c = containerFor(s);
      c.listen(reminderSyncProvider, (_, _) {});
      await settle();
      unawaited(c.read(tallyWriterProvider).flush());
      expect(notifications.daily, isEmpty);
      expect(c.read(profileProvider).reminderOn, isFalse);
    });
  });
}
