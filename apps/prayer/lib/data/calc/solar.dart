import 'dart:math' as math;

double _rad(double d) => d * math.pi / 180;
double _deg(double r) => r * 180 / math.pi;

/// The sun's declination (degrees) and the equation of time (minutes) at
/// one instant (NOAA / Meeus low-precision formulas, good to a few
/// arc-seconds for the 21st century).
({double declination, double equationOfTime}) sunAt(DateTime instant) {
  final jd = instant.millisecondsSinceEpoch / 86400000.0 + 2440587.5;
  final t = (jd - 2451545.0) / 36525.0;
  final l0 = (280.46646 + t * (36000.76983 + t * 0.0003032)) % 360;
  final m = 357.52911 + t * (35999.05029 - 0.0001537 * t);
  final e = 0.016708634 - t * (0.000042037 + 0.0000001267 * t);
  final c =
      math.sin(_rad(m)) * (1.914602 - t * (0.004817 + 0.000014 * t)) +
      math.sin(_rad(2 * m)) * (0.019993 - 0.000101 * t) +
      math.sin(_rad(3 * m)) * 0.000289;
  final omega = 125.04 - 1934.136 * t;
  final lambda = l0 + c - 0.00569 - 0.00478 * math.sin(_rad(omega));
  final eps0 =
      23 +
      (26 + (21.448 - t * (46.815 + t * (0.00059 - t * 0.001813))) / 60) / 60;
  final eps = eps0 + 0.00256 * math.cos(_rad(omega));
  final declination = _deg(
    math.asin(math.sin(_rad(eps)) * math.sin(_rad(lambda))),
  );
  final y = math.pow(math.tan(_rad(eps / 2)), 2).toDouble();
  final eot =
      4 *
      _deg(
        y * math.sin(2 * _rad(l0)) -
            2 * e * math.sin(_rad(m)) +
            4 * e * y * math.sin(_rad(m)) * math.cos(2 * _rad(l0)) -
            0.5 * y * y * math.sin(4 * _rad(l0)) -
            1.25 * e * e * math.sin(2 * _rad(m)),
      );
  return (declination: declination, equationOfTime: eot);
}

/// Hours between solar noon and the moment the sun's centre is at
/// [altitude] degrees, or `null` when it never gets there that day.
double? hourAngle(double altitude, double latitude, double declination) {
  final x =
      (math.sin(_rad(altitude)) -
          math.sin(_rad(latitude)) * math.sin(_rad(declination))) /
      (math.cos(_rad(latitude)) * math.cos(_rad(declination)));
  if (x.isNaN || x < -1 || x > 1) return null;
  return _deg(math.acos(x)) / 15;
}

/// The sun's altitude when an object's shadow is [shadow] times its length
/// plus the noon shadow (Asr: 1 = standard, 2 = Hanafi).
double asrAltitude(int shadow, double latitude, double declination) => _deg(
  math.atan(1 / (shadow + math.tan(_rad((latitude - declination).abs())))),
);

/// The sun's lowest altitude of the day (at the lower culmination).
double lowestAltitude(double latitude, double declination) =>
    latitude >= 0 ? latitude + declination - 90 : -latitude - declination - 90;

/// Great-circle distance in kilometres.
double distanceKm(double lat1, double lng1, double lat2, double lng2) {
  final p1 = _rad(lat1);
  final p2 = _rad(lat2);
  final dp = _rad(lat2 - lat1);
  final dl = _rad(lng2 - lng1);
  final h =
      math.pow(math.sin(dp / 2), 2) +
      math.cos(p1) * math.cos(p2) * math.pow(math.sin(dl / 2), 2);
  return 6371.0088 * 2 * math.asin(math.sqrt(h.toDouble()).clamp(0.0, 1.0));
}
