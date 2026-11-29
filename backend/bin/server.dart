import 'dart:async';
import 'dart:io';

import 'package:portfolio_backend/portfolio_backend.dart';
import 'package:shelf/shelf_io.dart' as io;

Future<void> main() async {
  final config = ServerConfig.fromEnv();
  final store = await _connectWithRetry(config);
  final server = await io.serve(
    buildHandler(store, config),
    InternetAddress.anyIPv4,
    config.port,
  );
  server.autoCompress = true;
  stdout.writeln('portfolio backend listening on :${server.port}');

  Future<void> shutdown(ProcessSignal signal) async {
    stdout.writeln('received $signal, shutting down');
    await server.close();
    await store.close();
    exit(0);
  }

  ProcessSignal.sigterm.watch().listen(shutdown);
  ProcessSignal.sigint.watch().listen(shutdown);
}

/// MongoDB may still be starting (docker compose), so retry for ~1 minute.
Future<Store> _connectWithRetry(ServerConfig config) async {
  for (var attempt = 1; ; attempt++) {
    try {
      return await Store.connect(
        config.mongoUrl,
        eventRetentionDays: config.eventRetentionDays,
        backupRetentionDays: config.backupRetentionDays,
      );
    } catch (e) {
      if (attempt >= 20) rethrow;
      stderr.writeln('mongo not ready (attempt $attempt): $e');
      await Future<void>.delayed(const Duration(seconds: 3));
    }
  }
}
