import 'dart:io';

import 'legal.dart';

/// Runtime configuration from environment variables.
class ServerConfig {
  ServerConfig({
    required this.mongoUrl,
    required this.port,
    required this.adminToken,
    this.trustProxy = false,
    this.corsOrigin,
    this.eventRetentionDays = 180,
    this.backupRetentionDays = 365,
    this.legal = const LegalInfo(),
  });

  factory ServerConfig.fromEnv([Map<String, String>? env]) {
    final e = env ?? Platform.environment;
    final token = e['ADMIN_TOKEN'] ?? '';
    if (token.length < 24) {
      throw StateError(
        'ADMIN_TOKEN must be set to a random string of at least 24 chars '
        '(e.g. `openssl rand -hex 32`).',
      );
    }
    return ServerConfig(
      mongoUrl: e['MONGO_URL'] ?? 'mongodb://127.0.0.1:27017/portfolio',
      port: int.tryParse(e['PORT'] ?? '') ?? 8080,
      adminToken: token,
      trustProxy: e['TRUST_PROXY'] == 'true',
      corsOrigin: (e['CORS_ORIGIN']?.isEmpty ?? true) ? null : e['CORS_ORIGIN'],
      eventRetentionDays: int.tryParse(e['EVENT_RETENTION_DAYS'] ?? '') ?? 180,
      backupRetentionDays:
          int.tryParse(e['BACKUP_RETENTION_DAYS'] ?? '') ?? 365,
      legal: LegalInfo(
        name: _nonEmpty(e['LEGAL_NAME']),
        email: _nonEmpty(e['LEGAL_EMAIL']),
        serverCountry: _nonEmpty(e['SERVER_COUNTRY']),
      ),
    );
  }

  final String mongoUrl;
  final int port;
  final String adminToken;

  /// Read the client IP from X-Forwarded-For (only behind a reverse proxy).
  final bool trustProxy;

  /// Allowed browser origin (only needed for web previews).
  final String? corsOrigin;
  final int eventRetentionDays;
  final int backupRetentionDays;

  /// Publisher details for the privacy, terms and support pages.
  final LegalInfo legal;
}

String? _nonEmpty(String? s) =>
    (s == null || s.trim().isEmpty) ? null : s.trim();
