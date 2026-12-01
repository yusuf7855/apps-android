import 'dart:async';

import 'package:flutter/foundation.dart';

import '../../storage/kv_store.dart';

enum ProductPeriod { weekly, monthly, annual, lifetime, other }

enum PurchaseOutcome { success, cancelled, pending, failed, unavailable }

@immutable
class StoreProductInfo {
  const StoreProductInfo({
    required this.id,
    required this.period,
    required this.priceString,
    required this.price,
    required this.currencyCode,
    this.raw,
  });

  final String id;
  final ProductPeriod period;

  /// Localized price as provided by the store, e.g. `₺399,99`.
  final String priceString;
  final double price;
  final String currencyCode;

  /// Underlying store/SDK object.
  final Object? raw;

  /// Price normalized to one week (for "only ₺7,69 / week" hints).
  double? get weeklyPrice => switch (period) {
    ProductPeriod.weekly => price,
    ProductPeriod.monthly => price * 12 / 52,
    ProductPeriod.annual => price / 52,
    _ => null,
  };
}

/// In-app purchase abstraction (premium entitlement only: every portfolio
/// app sells the same thing: "remove ads + unlock everything").
abstract class PurchaseService {
  /// Whether this build sells premium at all: false when the store SDK has
  /// no key for this platform (e.g. a release built without
  /// `RC_GOOGLE_KEY`/`RC_APPLE_KEY`). The UI then shows no premium entry
  /// point anywhere and unlocks premium features
  /// (`premiumAvailableProvider`, `premiumUnlockedProvider`).
  bool get isConfigured;

  /// False while the store/SDK can't be used right now (not configured, or
  /// it failed to start).
  bool get isAvailable;

  bool get isPremium;

  Stream<bool> get premiumChanges;

  Future<void> initialize();

  Future<List<StoreProductInfo>> loadProducts();

  Future<PurchaseOutcome> purchase(StoreProductInfo product);

  /// Returns whether premium is active after restoring.
  Future<bool> restore();

  /// Debug builds only: force premium on/off to test both experiences.
  Future<void> debugSetPremium(bool value);
}

/// Shared premium-state handling: the last known state is cached locally so
/// premium users never see an ad flash before the store responds.
abstract class BasePurchaseService implements PurchaseService {
  BasePurchaseService(this.kv) {
    _premium = kv.getBool(_cacheKey);
  }

  static const _cacheKey = 'premium_cached';
  static const _debugKey = 'premium_debug';

  final KvStore kv;
  final _changes = StreamController<bool>.broadcast();
  bool _premium = false;

  bool get _debugPremium => kDebugMode && kv.getBool(_debugKey);

  /// Store screenshots show the full app: `DEMO_DATA=true` plus
  /// `DEMO_PREMIUM=true` (both are needed, so a store build never has it).
  static const _demoPremium =
      bool.fromEnvironment('DEMO_DATA') && bool.fromEnvironment('DEMO_PREMIUM');

  @override
  bool get isPremium => _premium || _debugPremium || _demoPremium;

  @override
  Stream<bool> get premiumChanges => _changes.stream;

  @protected
  Future<void> setPremium(bool value) async {
    final before = isPremium;
    _premium = value;
    if (before != isPremium) _changes.add(isPremium);
    await kv.set(_cacheKey, value);
  }

  @override
  Future<void> debugSetPremium(bool value) async {
    if (!kDebugMode) return;
    final before = isPremium;
    await kv.set(_debugKey, value);
    if (before != isPremium) _changes.add(isPremium);
  }
}

/// Store simulator used on web, in tests and in debug builds without
/// RevenueCat keys. Never grants premium in store builds (only debug builds
/// and `--dart-define=DEMO_DATA=true` demo/screenshot builds).
class FakePurchaseService extends BasePurchaseService {
  /// [configured] overrides whether the simulator "sells" premium (tests of
  /// a build without store keys); by default only debug and demo builds do.
  FakePurchaseService(super.kv, {this.simulateDelay = true, bool? configured})
    : _configured = configured ?? (kDebugMode || _demo);

  final bool simulateDelay;
  final bool _configured;

  static const _demo = bool.fromEnvironment('DEMO_DATA');

  @override
  bool get isConfigured => _configured;

  @override
  bool get isAvailable => _configured;

  @override
  Future<void> initialize() async {}

  Future<void> _delay() async {
    if (simulateDelay) {
      await Future<void>.delayed(const Duration(milliseconds: 700));
    }
  }

  @override
  Future<List<StoreProductInfo>> loadProducts() async {
    if (!isAvailable) return const [];
    await _delay();
    return const [
      StoreProductInfo(
        id: 'premium_weekly',
        period: ProductPeriod.weekly,
        priceString: '₺49,99',
        price: 49.99,
        currencyCode: 'TRY',
      ),
      StoreProductInfo(
        id: 'premium_annual',
        period: ProductPeriod.annual,
        priceString: '₺399,99',
        price: 399.99,
        currencyCode: 'TRY',
      ),
      StoreProductInfo(
        id: 'premium_lifetime',
        period: ProductPeriod.lifetime,
        priceString: '₺599,99',
        price: 599.99,
        currencyCode: 'TRY',
      ),
    ];
  }

  @override
  Future<PurchaseOutcome> purchase(StoreProductInfo product) async {
    if (!isAvailable) return PurchaseOutcome.unavailable;
    await _delay();
    await setPremium(true);
    return PurchaseOutcome.success;
  }

  @override
  Future<bool> restore() async {
    await _delay();
    return isPremium;
  }
}
