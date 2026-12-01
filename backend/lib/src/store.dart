import 'package:mongo_dart/mongo_dart.dart';

/// All MongoDB access. Collections:
///
/// * `apps`     — one document per portfolio app (`_id` = appId): store ids,
///                names, cross-promo info and the remote `config` object.
/// * `events`   — analytics events (TTL: [eventRetentionDays]).
/// * `dau`      — one row per app/day/install, for cheap DAU queries.
/// * `installs` — first/last seen per install, for retention (TTL on
///                lastSeen, so inactive installs disappear automatically).
/// * `backups`  — end-to-end encrypted backup blobs keyed by a hash of the
///                user's code (TTL on expiresAt).
class Store {
  Store(
    this.db, {
    this.eventRetentionDays = 180,
    this.backupRetentionDays = 365,
  });

  final Db db;
  final int eventRetentionDays;
  final int backupRetentionDays;

  static const duplicateKey = 11000;

  /// mongo_dart reports write errors in the result instead of throwing;
  /// never let one pass silently.
  static void check(Object result, {Set<int> ignore = const {}}) {
    final errors = <({int? code, String? message})>[
      if (result is WriteResult && result.writeError != null)
        (code: result.writeError!.code, message: result.writeError!.errmsg),
      if (result is BulkWriteResult)
        for (final e in result.writeErrors) (code: e.code, message: e.errmsg),
    ];
    for (final e in errors) {
      if (!ignore.contains(e.code)) {
        throw StoreWriteError(e.code, e.message ?? 'write failed');
      }
    }
  }

  DbCollection get apps => db.collection('apps');
  DbCollection get events => db.collection('events');
  DbCollection get dau => db.collection('dau');
  DbCollection get installs => db.collection('installs');
  DbCollection get backups => db.collection('backups');

  static Future<Store> connect(
    String url, {
    int eventRetentionDays = 180,
    int backupRetentionDays = 365,
  }) async {
    final db = await Db.create(url);
    await db.open();
    final store = Store(
      db,
      eventRetentionDays: eventRetentionDays,
      backupRetentionDays: backupRetentionDays,
    );
    await store.ensureIndexes();
    return store;
  }

  Future<void> close() => db.close();

  Future<bool> ping() async {
    try {
      final res = await db.runCommand({'ping': 1});
      return res['ok'] == 1 || res['ok'] == 1.0;
    } catch (_) {
      return false;
    }
  }

  /// Idempotent: safe to run on every start.
  Future<void> ensureIndexes() async {
    Future<void> create(
      String collection,
      List<Map<String, Object>> indexes,
    ) async {
      await db.runCommand({'createIndexes': collection, 'indexes': indexes});
    }

    const day = 24 * 3600;
    await create('events', [
      {
        'key': {'appId': 1, 'ts': -1},
        'name': 'app_ts',
      },
      {
        'key': {'appId': 1, 'name': 1, 'ts': -1},
        'name': 'app_name_ts',
      },
      {
        'key': {'receivedAt': 1},
        'name': 'ttl_received',
        'expireAfterSeconds': eventRetentionDays * day,
      },
    ]);
    await create('dau', [
      {
        'key': {'appId': 1, 'day': 1, 'installId': 1},
        'name': 'app_day_install',
        'unique': true,
      },
      {
        'key': {'createdAt': 1},
        'name': 'ttl_created',
        'expireAfterSeconds': 400 * day,
      },
    ]);
    await create('installs', [
      {
        'key': {'appId': 1, 'firstSeen': 1},
        'name': 'app_first',
      },
      {
        'key': {'lastSeen': 1},
        'name': 'ttl_last',
        'expireAfterSeconds': 400 * day,
      },
    ]);
    await create('backups', [
      {
        'key': {'appId': 1},
        'name': 'app',
      },
      {
        'key': {'expiresAt': 1},
        'name': 'ttl_expires',
        'expireAfterSeconds': 0,
      },
    ]);
  }

  // ------------------------------------------------------------------ apps

  Future<Map<String, dynamic>?> findApp(String appId) =>
      apps.findOne(where.eq('_id', appId));

  Future<List<Map<String, dynamic>>> listApps({bool activeOnly = false}) => apps
      .find(
        (activeOnly ? where.eq('active', true) : where)
            .sortBy('order')
            .sortBy('_id'),
      )
      .toList();

  Future<void> upsertApp(String appId, Map<String, dynamic> doc) async {
    await apps.replaceOne(where.eq('_id', appId), {
      ...doc,
      '_id': appId,
      'updatedAt': DateTime.now().toUtc(),
    }, upsert: true);
  }

  // ---------------------------------------------------------------- events

  Future<void> ingestEvents({
    required String appId,
    required String installId,
    required String platform,
    required String appVersion,
    required int build,
    required String locale,
    required List<Map<String, dynamic>> batch,
  }) async {
    if (batch.isEmpty) return;
    final now = DateTime.now().toUtc();
    final inserted = await events.insertMany([
      for (final e in batch)
        {
          'appId': appId,
          'installId': installId,
          'platform': platform,
          'appVersion': appVersion,
          'build': build,
          'locale': locale,
          'name': e['name'],
          'props': e['props'],
          'ts': e['ts'],
          'receivedAt': now,
        },
    ]);
    check(inserted);

    final days = <String>{for (final e in batch) dayKey(e['ts'] as DateTime)};
    final dauResult = await dau.bulkWrite([
      for (final d in days)
        {
          'updateOne': {
            'filter': {'appId': appId, 'day': d, 'installId': installId},
            'update': {
              r'$setOnInsert': {'createdAt': now, 'platform': platform},
            },
            'upsert': true,
          },
        },
    ], ordered: false);
    // Concurrent upserts can race on the unique index: harmless.
    check(dauResult, ignore: {duplicateKey});

    final firstTs = batch
        .map((e) => e['ts'] as DateTime)
        .reduce((a, b) => a.isBefore(b) ? a : b);
    await installs.updateOne(where.eq('_id', '$appId:$installId'), {
      r'$setOnInsert': {
        'appId': appId,
        'installId': installId,
        'firstSeen': firstTs,
      },
      r'$set': {
        'lastSeen': now,
        'platform': platform,
        'appVersion': appVersion,
        'locale': locale,
      },
    }, upsert: true);
  }

  static String dayKey(DateTime t) {
    final u = t.toUtc();
    return '${u.year.toString().padLeft(4, '0')}-'
        '${u.month.toString().padLeft(2, '0')}-'
        '${u.day.toString().padLeft(2, '0')}';
  }

  // --------------------------------------------------------------- backups

  /// Returns false if a backup with this id already exists.
  Future<bool> createBackup({
    required String id,
    required String appId,
    required String payload,
  }) async {
    final now = DateTime.now().toUtc();
    final result = await backups.insertOne({
      '_id': id,
      'appId': appId,
      'payload': payload,
      'size': payload.length,
      'createdAt': now,
      'expiresAt': now.add(Duration(days: backupRetentionDays)),
    });
    if (result.writeError?.code == duplicateKey) return false;
    check(result);
    return true;
  }

  Future<Map<String, dynamic>?> findBackup(String id, String appId) =>
      backups.findOne(where.eq('_id', id).eq('appId', appId));

  // ----------------------------------------------------------------- stats

  /// Per-day DAU and new installs for the last [days] days, plus top events.
  /// The latest `app_error` events (what the apps report for exceptions
  /// they caught), newest first; all apps when [appId] is null.
  Future<List<Map<String, dynamic>>> recentErrors({
    String? appId,
    required Duration within,
    int limit = 40,
  }) {
    final since = DateTime.now().toUtc().subtract(within);
    var q = where
        .eq('name', 'app_error')
        .gte('receivedAt', since)
        .sortBy('receivedAt', descending: true)
        .limit(limit);
    if (appId != null) q = q.eq('appId', appId);
    return events.find(q).toList();
  }

  Future<Map<String, Object?>> stats(String appId, int days) async {
    final now = DateTime.now().toUtc();
    final since = DateTime.utc(now.year, now.month, now.day - days + 1);
    final sinceKey = dayKey(since);

    final dauRows = await dau.aggregateToStream([
      {
        r'$match': {
          'appId': appId,
          'day': {r'$gte': sinceKey},
        },
      },
      {
        r'$group': {
          '_id': r'$day',
          'users': {r'$sum': 1},
        },
      },
      {
        r'$sort': {'_id': 1},
      },
    ]).toList();

    final newRows = await installs.aggregateToStream([
      {
        r'$match': {
          'appId': appId,
          'firstSeen': {r'$gte': since},
        },
      },
      {
        r'$group': {
          '_id': {
            r'$dateToString': {'format': '%Y-%m-%d', 'date': r'$firstSeen'},
          },
          'installs': {r'$sum': 1},
        },
      },
    ]).toList();

    final topEvents = await events.aggregateToStream([
      {
        r'$match': {
          'appId': appId,
          'ts': {r'$gte': since},
        },
      },
      {
        r'$group': {
          '_id': r'$name',
          'count': {r'$sum': 1},
        },
      },
      {
        r'$sort': {'count': -1},
      },
      {r'$limit': 15},
    ]).toList();

    final newByDay = {for (final r in newRows) r['_id']: r['installs']};
    return {
      'appId': appId,
      'days': [
        for (final r in dauRows)
          {
            'day': r['_id'],
            'dau': r['users'],
            'newInstalls': newByDay[r['_id']] ?? 0,
          },
      ],
      'topEvents': [
        for (final r in topEvents) {'name': r['_id'], 'count': r['count']},
      ],
      'totalInstalls': await installs.count(where.eq('appId', appId)),
    };
  }
}

class StoreWriteError implements Exception {
  StoreWriteError(this.code, this.message);
  final int? code;
  final String message;

  @override
  String toString() => 'StoreWriteError($code): $message';
}
