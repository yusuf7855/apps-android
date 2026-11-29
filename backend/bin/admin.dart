import 'dart:convert';
import 'dart:io';

import 'package:portfolio_backend/portfolio_backend.dart';

/// Admin CLI (talks to MongoDB directly via MONGO_URL).
///
///   dart run bin/admin.dart seed seed/apps.json   # upsert all apps
///   dart run bin/admin.dart apps                  # list apps
///   dart run bin/admin.dart stats habit 14        # DAU / installs / events
Future<void> main(List<String> args) async {
  if (args.isEmpty) {
    stderr.writeln(
      'usage: admin.dart <seed FILE | apps | stats APP_ID [DAYS]>',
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
      default:
        stderr.writeln('unknown command ${args.first}');
        exitCode = 64;
    }
  } finally {
    await store.close();
  }
}
