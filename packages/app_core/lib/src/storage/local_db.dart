import 'package:sembast/sembast.dart';

import 'db_factory_io.dart'
    if (dart.library.js_interop) 'db_factory_web.dart'
    as platform;

/// The on-device document database (sembast: a NoSQL, MongoDB-like store
/// that keeps JSON documents in named stores, works offline and on all
/// platforms). Every app gets its own database file named after its appId.
///
/// MongoDB itself cannot run inside a phone; the backend uses MongoDB and the
/// document shape here maps 1:1 to it, which keeps backup/sync trivial.
class LocalDb {
  LocalDb(this.database);

  final Database database;

  static Future<LocalDb> open(String appId, {DatabaseFactory? factory}) async {
    final name = '$appId.db';
    final db = factory != null
        ? await factory.openDatabase(name)
        : await platform.openPlatformDatabase(name);
    return LocalDb(db);
  }

  /// A string-keyed store of JSON documents.
  StoreRef<String, Map<String, Object?>> docs(String name) =>
      stringMapStoreFactory.store(name);

  Future<void> close() => database.close();
}
