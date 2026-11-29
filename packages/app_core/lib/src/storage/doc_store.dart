import 'package:sembast/sembast.dart';

import 'local_db.dart';

/// Typed repository over one sembast store of JSON documents.
///
/// Apps define a model with `toMap`/`fromMap` and get reactive queries for
/// free: every `watch*` stream re-emits whenever the store changes, so the UI
/// never needs manual refreshes (including after a backup restore).
class DocStore<T> {
  DocStore(this._db, String name, {required this.fromMap, required this.toMap})
    : store = _db.docs(name);

  final LocalDb _db;
  final StoreRef<String, Map<String, Object?>> store;
  final T Function(String id, Map<String, Object?> map) fromMap;
  final Map<String, Object?> Function(T value) toMap;

  Database get _database => _db.database;

  Future<T?> get(String id) async {
    final map = await store.record(id).get(_database);
    return map == null ? null : fromMap(id, map);
  }

  Future<List<T>> getAll({Finder? finder}) async {
    final snaps = await store.find(_database, finder: finder);
    return [for (final s in snaps) fromMap(s.key, s.value)];
  }

  Stream<List<T>> watchAll({Finder? finder}) => store
      .query(finder: finder)
      .onSnapshots(_database)
      .map((snaps) => [for (final s in snaps) fromMap(s.key, s.value)]);

  Stream<T?> watch(String id) => store
      .record(id)
      .onSnapshot(_database)
      .map((s) => s == null ? null : fromMap(s.key, s.value));

  Future<void> put(String id, T value) =>
      store.record(id).put(_database, toMap(value));

  Future<void> putAll(Map<String, T> values) =>
      _database.transaction((txn) async {
        for (final e in values.entries) {
          await store.record(e.key).put(txn, toMap(e.value));
        }
      });

  Future<void> delete(String id) => store.record(id).delete(_database);

  Future<int> deleteWhere(Filter filter) =>
      store.delete(_database, finder: Finder(filter: filter));

  Future<int> count({Filter? filter}) => store.count(_database, filter: filter);
}
