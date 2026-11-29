import 'dart:async';

import 'package:sembast/sembast.dart';

import '../utils/log.dart';
import 'api_client.dart';
import 'platform_info.dart';

/// Privacy-friendly, self-hosted analytics.
///
/// Events are queued in the local database (so nothing is lost offline or
/// when the app is killed) and sent in batches to the portfolio backend,
/// which stores them in MongoDB. Only a random install id is sent: no
/// names, emails, advertising ids or IP addresses are stored.
class AnalyticsService {
  AnalyticsService({
    required Database db,
    required ApiClient api,
    required PlatformInfo info,
    required String installId,
    required String Function() locale,
    required bool Function() enabled,
    this.maxQueue = 500,
    this.batchSize = 100,
  }) : _db = db,
       _api = api,
       _info = info,
       _installId = installId,
       _locale = locale,
       _enabled = enabled;

  static final _queue = intMapStoreFactory.store('analytics_queue');
  static final _namePattern = RegExp(r'^[a-z][a-z0-9_]{0,39}$');

  final Database _db;
  final ApiClient _api;
  final PlatformInfo _info;
  final String _installId;
  final String Function() _locale;
  final bool Function() _enabled;
  final int maxQueue;
  final int batchSize;

  Timer? _timer;
  bool _flushing = false;
  int _sinceFlush = 0;

  void start({Duration interval = const Duration(seconds: 60)}) {
    _timer?.cancel();
    _timer = Timer.periodic(interval, (_) => flush());
  }

  void dispose() => _timer?.cancel();

  /// Records an event. [name] must be snake_case; props are flattened to
  /// primitives and long strings are truncated.
  Future<void> log(String name, [Map<String, Object?> props = const {}]) async {
    if (!_enabled()) return;
    if (!_namePattern.hasMatch(name)) {
      Log.d('analytics', 'invalid event name "$name" dropped');
      return;
    }
    final clean = <String, Object>{};
    for (final e in props.entries.take(20)) {
      final v = e.value;
      if (v == null) continue;
      if (v is num || v is bool) {
        clean[e.key] = v;
      } else {
        final s = v.toString();
        clean[e.key] = s.length > 100 ? s.substring(0, 100) : s;
      }
    }
    Log.d('analytics', '$name $clean');
    try {
      await _queue.add(_db, {
        'n': name,
        'p': clean,
        't': DateTime.now().toUtc().millisecondsSinceEpoch,
      });
      await _trim();
    } catch (e, st) {
      Log.e('analytics', e, st);
    }
    if (++_sinceFlush >= 20) unawaited(flush());
  }

  Future<void> _trim() async {
    final count = await _queue.count(_db);
    if (count <= maxQueue) return;
    final oldest = await _queue.findKeys(
      _db,
      finder: Finder(
        sortOrders: [SortOrder(Field.key)],
        limit: count - maxQueue,
      ),
    );
    await _queue.records(oldest).delete(_db);
  }

  Future<int> pendingCount() => _queue.count(_db);

  /// Sends queued events. Safe to call often; only one flush runs at a time.
  Future<void> flush() async {
    if (_flushing) return;
    if (!_enabled()) {
      await _queue.delete(_db);
      return;
    }
    if (!_api.isEnabled) return;
    _flushing = true;
    _sinceFlush = 0;
    try {
      while (true) {
        final batch = await _queue.find(
          _db,
          finder: Finder(sortOrders: [SortOrder(Field.key)], limit: batchSize),
        );
        if (batch.isEmpty) break;
        await _api.postJson('/v1/events', {
          'appId': _api.appId,
          'installId': _installId,
          'platform': _info.platform,
          'appVersion': _info.version,
          'build': _info.buildNumber,
          'locale': _locale(),
          'events': [
            for (final r in batch)
              {'name': r.value['n'], 'props': r.value['p'], 'ts': r.value['t']},
          ],
        });
        await _queue.records(batch.map((r) => r.key)).delete(_db);
        if (batch.length < batchSize) break;
      }
    } on ApiException catch (e) {
      // 4xx (other than rate limiting) means the batch itself is bad: drop it
      // instead of retrying forever.
      if (e.statusCode >= 400 && e.statusCode < 500 && e.statusCode != 429) {
        await _queue.delete(_db);
      }
      Log.d('analytics', 'flush failed: $e');
    } catch (e, st) {
      Log.e('analytics', e, st);
    } finally {
      _flushing = false;
    }
  }
}
