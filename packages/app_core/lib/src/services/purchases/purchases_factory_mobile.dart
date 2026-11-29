import 'package:flutter/foundation.dart';

import '../../config/app_config.dart';
import '../../storage/kv_store.dart';
import 'purchase_service.dart';
import 'revenuecat_purchase_service.dart';

/// Uses RevenueCat when keys are configured; otherwise the store simulator
/// in debug builds (so the paywall can be designed before store setup).
PurchaseService createPlatformPurchaseService(KvStore kv, AppConfig config) {
  final key = config.purchases.keyForPlatform;
  if ((key == null || key.isEmpty) && kDebugMode) {
    return FakePurchaseService(kv);
  }
  return RevenueCatPurchaseService(kv, config: config.purchases);
}
