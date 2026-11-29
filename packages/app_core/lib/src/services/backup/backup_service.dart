import 'dart:convert';

import 'package:cryptography/cryptography.dart';
import 'package:sembast/sembast.dart';

import '../../storage/local_db.dart';
import '../api_client.dart';
import 'backup_crypto.dart';

enum BackupError { unavailable, invalidCode, notFound, network, corrupt }

class BackupException implements Exception {
  BackupException(this.error);
  final BackupError error;

  @override
  String toString() => 'BackupException($error)';
}

/// Code-based, end-to-end encrypted cloud backup.
///
/// The user gets a code like `7K2M-Q9TX-4HZD-W1PB`. Entering it on a new
/// phone restores everything. Solves the #1 reason for 1-star reviews in
/// tracker apps ("changed phone, lost all my data") without accounts.
class BackupService {
  BackupService({
    required LocalDb db,
    required ApiClient api,
    required String appId,
    required List<String> stores,
  }) : _db = db,
       _api = api,
       _appId = appId,
       _stores = stores;

  static const formatVersion = 1;

  final LocalDb _db;
  final ApiClient _api;
  final String _appId;
  final List<String> _stores;

  bool get isAvailable => _api.isEnabled && _stores.isNotEmpty;

  Future<Map<String, Object?>> exportData() async {
    final stores = <String, Object?>{};
    for (final name in _stores) {
      final records = await _db.docs(name).find(_db.database);
      stores[name] = [
        for (final r in records) {'k': r.key, 'v': r.value},
      ];
    }
    return {
      'v': formatVersion,
      'appId': _appId,
      'exportedAt': DateTime.now().toUtc().toIso8601String(),
      'stores': stores,
    };
  }

  /// Replaces the configured stores with [data] in one transaction, so a
  /// failed restore never leaves half-imported data behind.
  Future<void> importData(Map<String, Object?> data) async {
    if (data['v'] != formatVersion || data['appId'] != _appId) {
      throw BackupException(BackupError.corrupt);
    }
    final stores = data['stores'];
    if (stores is! Map) throw BackupException(BackupError.corrupt);
    await _db.database.transaction((txn) async {
      for (final name in _stores) {
        final store = _db.docs(name);
        await store.delete(txn);
        final records = stores[name];
        if (records is! List) continue;
        for (final r in records) {
          if (r is Map && r['k'] is String && r['v'] is Map) {
            await store
                .record(r['k'] as String)
                .put(txn, Map<String, Object?>.from(r['v'] as Map));
          }
        }
      }
    });
  }

  /// Uploads an encrypted snapshot and returns the formatted code.
  Future<String> createBackup() async {
    if (!isAvailable) throw BackupException(BackupError.unavailable);
    final code = BackupCode.generate();
    final payload = await BackupCrypto.encrypt(
      _appId,
      code,
      jsonEncode(await exportData()),
    );
    try {
      await _api.postJson('/v1/backups', {
        'appId': _appId,
        'id': await BackupCrypto.lookupId(_appId, code),
        'payload': payload,
      });
    } on ApiException {
      throw BackupException(BackupError.network);
    }
    return BackupCode.format(code);
  }

  Future<void> restore(String input) async {
    if (!isAvailable) throw BackupException(BackupError.unavailable);
    final code = BackupCode.normalize(input);
    if (code == null) throw BackupException(BackupError.invalidCode);
    Object? res;
    try {
      final id = await BackupCrypto.lookupId(_appId, code);
      res = await _api.getJson('/v1/backups/$id', query: {'appId': _appId});
    } on ApiException catch (e) {
      throw BackupException(
        e.isNotFound ? BackupError.notFound : BackupError.network,
      );
    }
    if (res is! Map || res['payload'] is! String) {
      throw BackupException(BackupError.corrupt);
    }
    try {
      final clear = await BackupCrypto.decrypt(
        _appId,
        code,
        res['payload'] as String,
      );
      await importData(Map<String, Object?>.from(jsonDecode(clear) as Map));
    } on SecretBoxAuthenticationError {
      throw BackupException(BackupError.invalidCode);
    } on FormatException {
      throw BackupException(BackupError.corrupt);
    }
  }
}
