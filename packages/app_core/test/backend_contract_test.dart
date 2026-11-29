// Contract test: the real app_core clients against a running backend.
//
//   PORTFOLIO_API=http://127.0.0.1:8080 flutter test test/backend_contract_test.dart
//
// Skipped when PORTFOLIO_API is not set. The backend must have the `habit`
// app seeded (dart run bin/admin.dart seed seed/apps.json).
import 'dart:io';

import 'package:app_core/app_core.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sembast/sembast_memory.dart';

void main() {
  final base = Platform.environment['PORTFOLIO_API'];
  final skip = base == null ? 'PORTFOLIO_API not set' : null;
  const info = PlatformInfo(
    platform: 'android',
    version: '1.0.0',
    buildNumber: 7,
    osVersion: 'contract',
    deviceModel: 'contract',
  );

  Future<(LocalDb, KvStore, ApiClient)> setup() async {
    final db = LocalDb(
      await newDatabaseFactoryMemory().openDatabase('contract.db'),
    );
    final kv = await KvStore.open(db.database);
    final api = ApiClient(baseUrl: base!, appId: 'habit', info: info);
    return (db, kv, api);
  }

  test('remote config + portfolio', skip: skip, () async {
    final (_, kv, api) = await setup();
    final rc = RemoteConfigService(
      kv: kv,
      api: api,
      info: info,
      appDefaults: const {
        'habit': {'freeLimit': 99},
      },
    );
    expect(rc.current.value('habit.freeLimit', 0), 99);
    await rc.refresh(force: true);
    expect(rc.current.value('habit.freeLimit', 0), 4);
    expect(rc.current.portfolio.map((a) => a.id), contains('water'));
    // Cached for the next cold start.
    final again = RemoteConfigService(
      kv: kv,
      api: api,
      info: info,
      appDefaults: const {},
    );
    expect(again.current.value('habit.freeLimit', 0), 4);
  });

  test('analytics batches are accepted', skip: skip, () async {
    final (db, _, api) = await setup();
    final analytics = AnalyticsService(
      db: db.database,
      api: api,
      info: info,
      installId: '6f1c2a54-1111-4c3d-9e2f-1234567890ab',
      locale: () => 'tr-TR',
      enabled: () => true,
    );
    await analytics.log('contract_test', {'n': 1, 'flag': true});
    await analytics.log('checkin', {'goal': 2});
    await analytics.flush();
    expect(await analytics.pendingCount(), 0);
  });

  test('encrypted backup roundtrip through the server', skip: skip, () async {
    final (db, _, api) = await setup();
    final backup = BackupService(
      db: db,
      api: api,
      appId: 'habit',
      stores: ['habits', 'logs'],
    );
    await db.docs('habits').record('h1').put(db.database, {'name': 'Kitap'});
    await db.docs('logs').record('h1|20261129').put(db.database, {
      'h': 'h1',
      'd': '20261129',
      'c': 1,
    });
    final code = await backup.createBackup();
    expect(code, matches(RegExp(r'^[0-9A-Z]{4}(-[0-9A-Z]{4}){3}$')));

    final (fresh, _, _) = await setup();
    final restoreSide = BackupService(
      db: fresh,
      api: api,
      appId: 'habit',
      stores: ['habits', 'logs'],
    );
    await restoreSide.restore(code);
    final habit = await fresh.docs('habits').record('h1').get(fresh.database);
    expect(habit?['name'], 'Kitap');

    await expectLater(
      restoreSide.restore('ZZZZ-ZZZZ-ZZZZ-ZZZZ'),
      throwsA(
        isA<BackupException>().having(
          (e) => e.error,
          'error',
          BackupError.notFound,
        ),
      ),
    );
  });
}
