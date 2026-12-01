import 'package:app_core/app_core.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:focus_app/config.dart';
import 'package:focus_app/data/models.dart';
import 'package:focus_app/state/providers.dart';

class _Config extends RemoteConfigNotifier {
  _Config(this.overrides);

  final Map<String, Object?> overrides;

  @override
  RemoteConfig build() => RemoteConfig(
    deepMerge(
      deepMerge(kCoreRemoteDefaults, focusConfig.remoteDefaults),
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
  int customLabels = 0,
}) {
  final c = ProviderContainer(
    overrides: [
      remoteConfigProvider.overrideWith(() => _Config(remote)),
      premiumProvider.overrideWith(() => _Premium(premium)),
      // A build with store keys (premium is sold).
      premiumAvailableProvider.overrideWithValue(true),
      customLabelsProvider.overrideWithValue([
        for (var i = 0; i < customLabels; i++)
          FocusLabel(id: '$kCustomLabelPrefix$i', emoji: '🎯', name: '$i'),
      ]),
    ],
  );
  addTearDown(c.dispose);
  return c;
}

void main() {
  test('config: backups, remote defaults', () {
    expect(focusConfig.appId, 'focus');
    expect(focusConfig.backupStores, [
      FocusRepository.storeSessions,
      FocusRepository.storeLabels,
      FocusRepository.storeProfile,
    ]);
    expect(focusConfig.remoteDefaults['focus'], {
      'freeCustomLabels': 2,
      'freeHistoryDays': 7,
      'freeBestHours': false,
    });
  });

  test('defaults: the week and two custom labels are free', () {
    expect(_container().read(freeCustomLabelsProvider), 2);
    expect(_container(customLabels: 1).read(canAddCustomLabelProvider), isTrue);
    expect(
      _container(customLabels: 2).read(canAddCustomLabelProvider),
      isFalse,
    );
    final c = _container();
    expect(c.read(freeHistoryDaysProvider), kDefaultFreeHistoryDays);
    expect(c.read(rangeUnlockedProvider(StatsRange.week)), isTrue);
    expect(c.read(rangeUnlockedProvider(StatsRange.month)), isFalse);
    expect(c.read(rangeUnlockedProvider(StatsRange.quarter)), isFalse);
    expect(c.read(bestHoursUnlockedProvider), isFalse);
    expect(c.read(customDurationsProvider), isFalse);
  });

  test('focus.* knobs open things up from the server', () {
    final c = _container(
      remote: {
        'focus': {
          'freeCustomLabels': 5,
          'freeHistoryDays': 30,
          'freeBestHours': true,
        },
      },
      customLabels: 4,
    );
    expect(c.read(canAddCustomLabelProvider), isTrue);
    expect(c.read(rangeUnlockedProvider(StatsRange.month)), isTrue);
    expect(c.read(rangeUnlockedProvider(StatsRange.quarter)), isFalse);
    expect(c.read(bestHoursUnlockedProvider), isTrue);
  });

  test('premium unlocks everything', () {
    final c = _container(premium: true, customLabels: 10);
    for (final r in StatsRange.values) {
      expect(c.read(rangeUnlockedProvider(r)), isTrue);
    }
    expect(c.read(bestHoursUnlockedProvider), isTrue);
    expect(c.read(canAddCustomLabelProvider), isTrue);
    expect(c.read(customDurationsProvider), isTrue);
  });
}
