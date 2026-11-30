import 'package:timezone/data/latest_all.dart' as tzdata;
import 'package:timezone/timezone.dart' as tz;

bool _loaded = false;

/// Loads the IANA zone database once (all zones: a city can be anywhere).
void ensureTimeZones() {
  if (_loaded) return;
  try {
    tz.getLocation('Europe/Istanbul');
    _loaded = true;
    return;
  } catch (_) {}
  tzdata.initializeTimeZones();
  _loaded = true;
}
