import 'http_utils.dart';

final appIdPattern = RegExp(r'^[a-z][a-z0-9_-]{1,31}$');
final installIdPattern = RegExp(r'^[0-9a-fA-F-]{8,64}$');
final eventNamePattern = RegExp(r'^[a-z][a-z0-9_]{0,39}$');
final propKeyPattern = RegExp(r'^[a-zA-Z][a-zA-Z0-9_]{0,39}$');
final backupIdPattern = RegExp(r'^[0-9a-f]{64}$');
final base64Pattern = RegExp(r'^[A-Za-z0-9+/]+={0,2}$');
const platforms = {'ios', 'android', 'web'};

T field<T>(Map<String, dynamic> body, String key) {
  final v = body[key];
  if (v is T) return v;
  throw ApiError(400, 'invalid "$key"');
}

String appIdOf(Object? value) {
  if (value is String && appIdPattern.hasMatch(value)) return value;
  throw ApiError(400, 'invalid appId');
}

String shortString(Object? value, String name, {int max = 32}) {
  if (value is String && value.length <= max) return value;
  throw ApiError(400, 'invalid "$name"');
}

/// Validates and normalizes one analytics batch.
List<Map<String, dynamic>> validateEvents(Object? raw, {DateTime? now}) {
  if (raw is! List || raw.isEmpty || raw.length > 100) {
    throw ApiError(400, 'events must be a list of 1-100 items');
  }
  final current = (now ?? DateTime.now()).toUtc();
  final out = <Map<String, dynamic>>[];
  for (final e in raw) {
    if (e is! Map) throw ApiError(400, 'invalid event');
    final name = e['name'];
    if (name is! String || !eventNamePattern.hasMatch(name)) {
      throw ApiError(400, 'invalid event name');
    }
    final props = <String, Object>{};
    final rawProps = e['props'];
    if (rawProps is Map) {
      if (rawProps.length > 20) throw ApiError(400, 'too many props');
      rawProps.forEach((k, v) {
        if (k is! String || !propKeyPattern.hasMatch(k)) {
          throw ApiError(400, 'invalid prop key');
        }
        if (v is num || v is bool) {
          props[k] = v as Object;
        } else if (v is String) {
          props[k] = v.length > 100 ? v.substring(0, 100) : v;
        }
      });
    }
    // Client clocks are unreliable: keep plausible timestamps only.
    var ts = current;
    final rawTs = e['ts'];
    if (rawTs is int) {
      final t = DateTime.fromMillisecondsSinceEpoch(rawTs, isUtc: true);
      if (t.isAfter(current.subtract(const Duration(days: 30))) &&
          t.isBefore(current.add(const Duration(hours: 24)))) {
        ts = t;
      }
    }
    out.add({'name': name, 'props': props, 'ts': ts});
  }
  return out;
}

/// Whitelists the fields of an app document written by admins.
Map<String, dynamic> validateAppDoc(Map<String, dynamic> body) {
  Map<String, String> strings(Object? v, String name) {
    if (v == null) return {};
    if (v is! Map) throw ApiError(400, 'invalid "$name"');
    return {
      for (final e in v.entries)
        if (e.key is String && e.value is String)
          e.key as String: e.value as String,
    };
  }

  final config = body['config'] ?? <String, dynamic>{};
  if (config is! Map) throw ApiError(400, 'invalid "config"');
  final legal = body['legal'] ?? <String, dynamic>{};
  if (legal is! Map) throw ApiError(400, 'invalid "legal"');
  return {
    'name': strings(body['name'], 'name'),
    'tagline': strings(body['tagline'], 'tagline'),
    'iconUrl': body['iconUrl'] is String ? body['iconUrl'] : null,
    'iosAppId': body['iosAppId']?.toString(),
    'androidPackage': body['androidPackage'] is String
        ? body['androidPackage']
        : null,
    'color': body['color'] is String ? body['color'] : null,
    'active': body['active'] != false,
    'promote': body['promote'] != false,
    'order': body['order'] is int ? body['order'] : 100,
    'config': config,
    // What the privacy/terms/support pages say about this app (legal.dart).
    'legal': {
      for (final flag in legalFlags)
        if (legal[flag] is bool) flag: legal[flag],
      for (final text in ['data', 'disclaimer'])
        if (legal[text] != null) text: strings(legal[text], 'legal.$text'),
    },
  };
}

/// On/off facts an app's legal pages depend on (see `AppPrivacy`).
const legalFlags = [
  'kids',
  'ads',
  'analytics',
  'purchases',
  'backup',
  'notifications',
  'location',
  'sensitive',
];
