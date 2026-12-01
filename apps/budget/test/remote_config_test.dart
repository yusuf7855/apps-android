import 'package:app_core/app_core.dart';
import 'package:budget_app/config.dart';
import 'package:budget_app/data/models.dart';
import 'package:budget_app/state/providers.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

class _Config extends RemoteConfigNotifier {
  _Config(this.overrides);

  final Map<String, Object?> overrides;

  @override
  RemoteConfig build() => RemoteConfig(
    deepMerge(
      deepMerge(kCoreRemoteDefaults, budgetConfig.remoteDefaults),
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
}) {
  final c = ProviderContainer(
    overrides: [
      remoteConfigProvider.overrideWith(() => _Config(remote)),
      premiumProvider.overrideWith(() => _Premium(premium)),
      // A build with store keys (premium is sold).
      premiumAvailableProvider.overrideWithValue(true),
      customCategoriesProvider.overrideWithValue([
        for (var i = 0; i < custom; i++)
          Category(
            id: '$kCustomCategoryPrefix$i',
            emoji: '🐶',
            color: kCategoryColors.first,
            name: '$i',
          ),
      ]),
      profileProvider.overrideWithValue(
        const BudgetProfile(limits: {'coffee': 9000}),
      ),
    ],
  );
  addTearDown(c.dispose);
  return c;
}

void main() {
  test('config: backups, remote defaults, kids mode off', () {
    expect(budgetConfig.appId, 'budget');
    expect(budgetConfig.kidsMode, isFalse);
    expect(budgetConfig.backupStores, [
      BudgetRepository.storeEntries,
      BudgetRepository.storeCategories,
      BudgetRepository.storeProfile,
    ]);
    expect(budgetConfig.remoteDefaults['budget'], {
      'freeCustomCategories': kDefaultFreeCustomCategories,
    });
  });

  test('three free custom categories by default', () {
    expect(_container().read(freeCustomCategoriesProvider), 3);
    expect(_container(custom: 2).read(canAddCustomCategoryProvider), isTrue);
    expect(_container(custom: 3).read(canAddCustomCategoryProvider), isFalse);
    expect(
      _container(custom: 3, premium: true).read(canAddCustomCategoryProvider),
      isTrue,
    );
  });

  test('the backend can change the free allowance', () {
    final more = _container(
      remote: {
        'budget': {'freeCustomCategories': 5},
      },
      custom: 4,
    );
    expect(more.read(freeCustomCategoriesProvider), 5);
    expect(more.read(canAddCustomCategoryProvider), isTrue);
    final none = _container(
      remote: {
        'budget': {'freeCustomCategories': 0},
      },
    );
    expect(none.read(canAddCustomCategoryProvider), isFalse);
    // Nonsense is clamped.
    expect(
      _container(
        remote: {
          'budget': {'freeCustomCategories': -4},
        },
      ).read(freeCustomCategoriesProvider),
      0,
    );
  });

  test('category limits only count with premium', () {
    expect(_container().read(categoryLimitsProvider), isEmpty);
    expect(_container(premium: true).read(categoryLimitsProvider), {
      'coffee': 9000,
    });
  });

  test('built-ins first, then custom categories', () {
    final c = _container(custom: 2);
    final all = c.read(allCategoriesProvider);
    expect(all, hasLength(kBuiltInCategories.length + 2));
    expect(all.first.id, 'food');
    expect(all.last.isCustom, isTrue);
    expect(c.read(categoryIdsProvider), contains('${kCustomCategoryPrefix}1'));
  });
}
