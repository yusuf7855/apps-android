import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:purchases_flutter/purchases_flutter.dart';

import '../../config/app_config.dart';
import '../../utils/log.dart';
import 'purchase_service.dart';

/// RevenueCat implementation. RevenueCat validates receipts server-side,
/// handles both stores with one API and is free up to $2.5k monthly revenue,
/// which fits a portfolio of many small apps well (one dashboard for all).
class RevenueCatPurchaseService extends BasePurchaseService {
  RevenueCatPurchaseService(super.kv, {required PurchaseConfig config})
    : _config = config;

  final PurchaseConfig _config;
  bool _available = false;

  @override
  bool get isConfigured => _config.keyForPlatform?.isNotEmpty ?? false;

  @override
  bool get isAvailable => _available;

  @override
  Future<void> initialize() async {
    final key = _config.keyForPlatform;
    if (key == null || key.isEmpty) return;
    try {
      await Purchases.setLogLevel(kDebugMode ? LogLevel.debug : LogLevel.error);
      await Purchases.configure(PurchasesConfiguration(key));
      Purchases.addCustomerInfoUpdateListener(
        (info) => unawaited(_apply(info)),
      );
      _available = true;
      // Not awaited: may hit the network. The cached state is used meanwhile.
      unawaited(
        Purchases.getCustomerInfo().then(_apply).catchError((Object e) {
          Log.d('purchases', 'customer info failed: $e');
        }),
      );
    } catch (e, st) {
      Log.e('purchases', e, st);
    }
  }

  Future<void> _apply(CustomerInfo info) =>
      setPremium(info.entitlements.active.containsKey(_config.entitlementId));

  static ProductPeriod _period(PackageType type) => switch (type) {
    PackageType.weekly => ProductPeriod.weekly,
    PackageType.monthly => ProductPeriod.monthly,
    PackageType.annual => ProductPeriod.annual,
    PackageType.lifetime => ProductPeriod.lifetime,
    _ => ProductPeriod.other,
  };

  @override
  Future<List<StoreProductInfo>> loadProducts() async {
    if (!_available) return const [];
    final offerings = await Purchases.getOfferings();
    final packages = offerings.current?.availablePackages ?? const <Package>[];
    return [
      for (final p in packages)
        StoreProductInfo(
          id: p.storeProduct.identifier,
          period: _period(p.packageType),
          priceString: p.storeProduct.priceString,
          price: p.storeProduct.price,
          currencyCode: p.storeProduct.currencyCode,
          raw: p,
        ),
    ];
  }

  @override
  Future<PurchaseOutcome> purchase(StoreProductInfo product) async {
    final package = product.raw;
    if (!_available || package is! Package) return PurchaseOutcome.unavailable;
    try {
      final result = await Purchases.purchase(PurchaseParams.package(package));
      await _apply(result.customerInfo);
      return isPremium ? PurchaseOutcome.success : PurchaseOutcome.failed;
    } on PlatformException catch (e) {
      final code = PurchasesErrorHelper.getErrorCode(e);
      return switch (code) {
        PurchasesErrorCode.purchaseCancelledError => PurchaseOutcome.cancelled,
        PurchasesErrorCode.paymentPendingError => PurchaseOutcome.pending,
        PurchasesErrorCode.productAlreadyPurchasedError =>
          await restore() ? PurchaseOutcome.success : PurchaseOutcome.failed,
        _ => PurchaseOutcome.failed,
      };
    }
  }

  @override
  Future<bool> restore() async {
    if (!_available) return false;
    try {
      await _apply(await Purchases.restorePurchases());
    } catch (e, st) {
      Log.e('purchases', e, st);
    }
    return isPremium;
  }
}
