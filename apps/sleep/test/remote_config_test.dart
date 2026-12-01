import 'package:app_core/app_core.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sleep_app/config.dart';
import 'package:sleep_app/data/models.dart';
import 'package:sleep_app/state/providers.dart';

class _Config extends RemoteConfigNotifier {
  _Config(this.overrides);

  final Map<String, Object?> overrides;

  @override
  RemoteConfig build() => RemoteConfig(
    deepMerge(
      deepMerge(kCoreRemoteDefaults, sleepConfig.remoteDefaults),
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
}) {
  final c = ProviderContainer(
    overrides: [
      remoteConfigProvider.overrideWith(() => _Config(remote)),
      premiumProvider.overrideWith(() => _Premium(premium)),
      // A build with store keys (premium is sold).
      premiumAvailableProvider.overrideWithValue(true),
    ],
  );
  addTearDown(c.dispose);
  return c;
}

void main() {
  test('defaults: the week is free, longer ranges and impacts premium', () {
    final c = _container();
    expect(c.read(freeHistoryDaysProvider), kDefaultFreeHistoryDays);
    expect(c.read(rangeUnlockedProvider(InsightRange.week)), isTrue);
    expect(c.read(rangeUnlockedProvider(InsightRange.month)), isFalse);
    expect(c.read(rangeUnlockedProvider(InsightRange.quarter)), isFalse);
    expect(c.read(impactsUnlockedProvider), isFalse);
  });

  test('sleep.freeHistoryDays and sleep.freeImpacts open things up', () {
    final c = _container(
      remote: {
        'sleep': {'freeHistoryDays': 30, 'freeImpacts': true},
      },
    );
    expect(c.read(freeHistoryDaysProvider), 30);
    expect(c.read(rangeUnlockedProvider(InsightRange.month)), isTrue);
    expect(c.read(rangeUnlockedProvider(InsightRange.quarter)), isFalse);
    expect(c.read(impactsUnlockedProvider), isTrue);
  });

  test('premium unlocks everything', () {
    final c = _container(premium: true);
    for (final r in InsightRange.values) {
      expect(c.read(rangeUnlockedProvider(r)), isTrue);
    }
    expect(c.read(impactsUnlockedProvider), isTrue);
  });
}
