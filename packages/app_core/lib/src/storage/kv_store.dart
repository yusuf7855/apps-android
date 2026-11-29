import 'package:sembast/sembast.dart';

/// Small key-value store for settings and counters.
///
/// All values are loaded into memory on open so reads are synchronous (no
/// flicker on startup, e.g. the theme is known before the first frame).
class KvStore {
  KvStore._(this._db, this._cache);

  static final _store = StoreRef<String, Object>('kv');

  final Database _db;
  final Map<String, Object> _cache;

  static Future<KvStore> open(Database db) async {
    final records = await _store.find(db);
    return KvStore._(db, {for (final r in records) r.key: r.value});
  }

  bool contains(String key) => _cache.containsKey(key);

  String? getString(String key) {
    final v = _cache[key];
    return v is String ? v : null;
  }

  int? getInt(String key) {
    final v = _cache[key];
    return v is int ? v : (v is num ? v.toInt() : null);
  }

  double? getDouble(String key) {
    final v = _cache[key];
    return v is num ? v.toDouble() : null;
  }

  bool getBool(String key, {bool fallback = false}) {
    final v = _cache[key];
    return v is bool ? v : fallback;
  }

  DateTime? getDate(String key) {
    final v = getInt(key);
    return v == null ? null : DateTime.fromMillisecondsSinceEpoch(v);
  }

  Map<String, Object?>? getMap(String key) {
    final v = _cache[key];
    return v is Map ? Map<String, Object?>.from(v) : null;
  }

  List<Object?>? getList(String key) {
    final v = _cache[key];
    return v is List ? List<Object?>.from(v) : null;
  }

  /// Stores [value]; `null` removes the key.
  Future<void> set(String key, Object? value) async {
    if (value == null) return remove(key);
    final stored = value is DateTime ? value.millisecondsSinceEpoch : value;
    _cache[key] = stored;
    await _store.record(key).put(_db, stored);
  }

  Future<int> increment(String key, [int by = 1]) async {
    final next = (getInt(key) ?? 0) + by;
    await set(key, next);
    return next;
  }

  Future<void> remove(String key) async {
    _cache.remove(key);
    await _store.record(key).delete(_db);
  }
}
