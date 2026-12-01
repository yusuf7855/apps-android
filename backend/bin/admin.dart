import 'dart:convert';
import 'dart:io';

import 'package:portfolio_backend/portfolio_backend.dart';

/// Admin CLI (talks to MongoDB directly via MONGO_URL).
///
///   dart run bin/admin.dart seed seed/apps.json   # upsert all apps
///   dart run bin/admin.dart apps                  # list apps
///   dart run bin/admin.dart stats habit 14        # DAU / installs / events
///   dart run bin/admin.dart errors all 48         # app_error events, last 48 h
Future<void> main(List<String> args) async {
  if (args.isEmpty) {
    stderr.writeln(
      'usage: admin.dart <seed FILE | apps | stats APP_ID [DAYS] | '
      'errors APP_ID|all [HOURS]>',
    );
    exit(64);
  }
  final url =
      Platform.environment['MONGO_URL'] ??
      'mongodb://127.0.0.1:27017/portfolio';
  final store = await Store.connect(url);
  const encoder = JsonEncoder.withIndent('  ');
  try {
    switch (args.first) {
      case 'seed':
        final file = File(args.length > 1 ? args[1] : 'seed/apps.json');
        final list = jsonDecode(await file.readAsString()) as List;
        for (final raw in list) {
          final m = Map<String, dynamic>.from(raw as Map);
          final id = appIdOf(m['id']);
          await store.upsertApp(id, validateAppDoc(m));
          stdout.writeln('upserted $id');
        }
      case 'apps':
        stdout.writeln(encoder.convert(await store.listApps()));
      case 'stats':
        final appId = appIdOf(args.length > 1 ? args[1] : null);
        final days = args.length > 2 ? int.parse(args[2]) : 14;
        stdout.writeln(encoder.convert(await store.stats(appId, days)));
      case 'errors':
        final which = args.length > 1 ? args[1] : 'all';
        final hours = args.length > 2 ? int.parse(args[2]) : 48;
        final errors = await store.recentErrors(
          appId: which == 'all' ? null : appIdOf(which),
          within: Duration(hours: hours),
        );
        if (errors.isEmpty) stdout.writeln('no app_error events in ${hours}h');
        for (final e in errors) {
          final p = (e['props'] as Map?) ?? const {};
          stdout.writeln(
            '${(e['receivedAt'] as DateTime).toIso8601String()} '
            '${e['appId']} ${e['platform']} v${e['appVersion']}+${e['build']} '
            '${e['locale']} ${p['fatal'] == true ? 'FATAL ' : ''}'
            '${p['type']}: ${p['message']}',
          );
        }
      default:
        stderr.writeln('unknown command ${args.first}');
        exitCode = 64;
    }
  } finally {
    await store.close();
  }
}
