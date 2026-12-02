import 'dart:async';

import 'package:flutter_timezone/flutter_timezone.dart';

import 'log.dart';

/// The phone's IANA time zone ("Europe/Istanbul"), or null where it can't
/// be read (tests, an old browser). A hint of where the user is, e.g. to
/// suggest nearby cities; never needed for anything to work.
Future<String?> deviceTimeZone() async {
  try {
    final info = await FlutterTimezone.getLocalTimezone().timeout(
      const Duration(seconds: 2),
    );
    return info.identifier.isEmpty ? null : info.identifier;
  } catch (e) {
    Log.d('device_zone', e);
    return null;
  }
}
