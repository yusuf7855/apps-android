import '../../config/app_config.dart';
import '../../storage/kv_store.dart';
import 'purchase_service.dart';

PurchaseService createPlatformPurchaseService(KvStore kv, AppConfig config) =>
    FakePurchaseService(kv);
