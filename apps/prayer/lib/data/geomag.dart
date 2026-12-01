import 'dart:math' as math;

/// Magnetic declination from the World Magnetic Model 2025 (NOAA NCEI /
/// British Geological Survey; a work of the U.S. government, public
/// domain), valid 2025.0–2030.0: how far a compass needle points away from
/// true north. A phone's magnetometer finds magnetic north; the Qibla
/// bearing is from true north, so the compass adds this angle (about +6°
/// in Istanbul, +1° in London, −13° in Los Angeles).
///
/// Coefficients: WMM2025.COF (degree and order 12: n, m, g, h in nT and
/// their yearly change). Checked against NOAA's WMM2025 test values
/// (test/compass_test.dart).
abstract final class Geomag {
  static const epoch = 2025.0;

  /// Declination in degrees (east positive) at [lat], [lng] (degrees,
  /// geodetic WGS84), [heightKm] above the ellipsoid, at decimal year
  /// [year] (e.g. 2026.92).
  static double declination(
    double lat,
    double lng, {
    double heightKm = 0,
    required double year,
  }) {
    final (x, y, _) = field(lat, lng, heightKm: heightKm, year: year);
    return math.atan2(y, x) * 180 / math.pi;
  }

  /// The decimal year of [date] (2026-12-01 → 2026.92).
  static double decimalYear(DateTime date) {
    final start = DateTime.utc(date.year);
    final end = DateTime.utc(date.year + 1);
    final at = DateTime.utc(date.year, date.month, date.day);
    return date.year +
        at.difference(start).inHours / end.difference(start).inHours;
  }

  /// North, east and down components (nT) of the main field.
  static (double, double, double) field(
    double lat,
    double lng, {
    double heightKm = 0,
    required double year,
  }) {
    const deg = math.pi / 180;
    // WGS84 geodetic → geocentric spherical.
    const a = 6378.137;
    const f = 1 / 298.257223563;
    const e2 = f * (2 - f);
    final phi = lat * deg;
    final lambda = lng * deg;
    final sinPhi = math.sin(phi);
    final rc = a / math.sqrt(1 - e2 * sinPhi * sinPhi);
    final p = (rc + heightKm) * math.cos(phi);
    final z = (rc * (1 - e2) + heightKm) * sinPhi;
    final r = math.sqrt(p * p + z * z);
    final phiC = math.asin(z / r);
    // Colatitude for the Legendre functions.
    final theta = math.pi / 2 - phiC;
    final cosT = math.cos(theta);
    final sinT = math.sin(theta);

    const maxN = 12;
    // Unnormalized associated Legendre P(n, m)(cos θ) and dP/dθ.
    final pnm = List.generate(maxN + 1, (_) => List.filled(maxN + 1, 0.0));
    final dp = List.generate(maxN + 1, (_) => List.filled(maxN + 1, 0.0));
    pnm[0][0] = 1;
    for (var n = 1; n <= maxN; n++) {
      for (var m = 0; m <= n; m++) {
        if (n == m) {
          pnm[n][n] = (2 * n - 1) * sinT * pnm[n - 1][n - 1];
          dp[n][n] =
              (2 * n - 1) *
              (cosT * pnm[n - 1][n - 1] + sinT * dp[n - 1][n - 1]);
        } else {
          final p2 = n >= 2 && m <= n - 2 ? pnm[n - 2][m] : 0.0;
          final d2 = n >= 2 && m <= n - 2 ? dp[n - 2][m] : 0.0;
          pnm[n][m] =
              ((2 * n - 1) * cosT * pnm[n - 1][m] - (n + m - 1) * p2) / (n - m);
          dp[n][m] =
              ((2 * n - 1) * (cosT * dp[n - 1][m] - sinT * pnm[n - 1][m]) -
                  (n + m - 1) * d2) /
              (n - m);
        }
      }
    }
    double factorial(int k) {
      var out = 1.0;
      for (var i = 2; i <= k; i++) {
        out *= i;
      }
      return out;
    }

    const ref = 6371.2; // geomagnetic reference radius, km
    final dt = year - epoch;
    var bTheta = 0.0;
    var bPhi = 0.0;
    var bR = 0.0;
    for (final (n, m, g0, h0, gDot, hDot) in _coefficients) {
      final g = g0 + dt * gDot;
      final h = h0 + dt * hDot;
      // Schmidt semi-normalization.
      final s = math.sqrt(
        (m == 0 ? 1 : 2) * factorial(n - m) / factorial(n + m),
      );
      final pn = pnm[n][m] * s;
      final dpn = dp[n][m] * s;
      final ratio = math.pow(ref / r, n + 2).toDouble();
      final cosM = math.cos(m * lambda);
      final sinM = math.sin(m * lambda);
      final gh = g * cosM + h * sinM;
      bR += (n + 1) * ratio * gh * pn;
      bTheta -= ratio * gh * dpn;
      bPhi += ratio * m * (g * sinM - h * cosM) * pn;
    }
    bPhi /= sinT == 0 ? 1e-12 : sinT;
    // Spherical (north = −Bθ, east = Bφ, down = −Br) → geodetic.
    final xs = -bTheta;
    final ys = bPhi;
    final zs = -bR;
    final psi = phiC - phi;
    final x = xs * math.cos(psi) - zs * math.sin(psi);
    final zz = xs * math.sin(psi) + zs * math.cos(psi);
    return (x, ys, zz);
  }

  /// WMM2025: (n, m, g, h, ġ, ḣ).
  static const _coefficients = <(int, int, double, double, double, double)>[
    (1, 0, -29351.8, 0.0, 12.0, 0.0),
    (1, 1, -1410.8, 4545.4, 9.7, -21.5),
    (2, 0, -2556.6, 0.0, -11.6, 0.0),
    (2, 1, 2951.1, -3133.6, -5.2, -27.7),
    (2, 2, 1649.3, -815.1, -8.0, -12.1),
    (3, 0, 1361.0, 0.0, -1.3, 0.0),
    (3, 1, -2404.1, -56.6, -4.2, 4.0),
    (3, 2, 1243.8, 237.5, 0.4, -0.3),
    (3, 3, 453.6, -549.5, -15.6, -4.1),
    (4, 0, 895.0, 0.0, -1.6, 0.0),
    (4, 1, 799.5, 278.6, -2.4, -1.1),
    (4, 2, 55.7, -133.9, -6.0, 4.1),
    (4, 3, -281.1, 212.0, 5.6, 1.6),
    (4, 4, 12.1, -375.6, -7.0, -4.4),
    (5, 0, -233.2, 0.0, 0.6, 0.0),
    (5, 1, 368.9, 45.4, 1.4, -0.5),
    (5, 2, 187.2, 220.2, 0.0, 2.2),
    (5, 3, -138.7, -122.9, 0.6, 0.4),
    (5, 4, -142.0, 43.0, 2.2, 1.7),
    (5, 5, 20.9, 106.1, 0.9, 1.9),
    (6, 0, 64.4, 0.0, -0.2, 0.0),
    (6, 1, 63.8, -18.4, -0.4, 0.3),
    (6, 2, 76.9, 16.8, 0.9, -1.6),
    (6, 3, -115.7, 48.8, 1.2, -0.4),
    (6, 4, -40.9, -59.8, -0.9, 0.9),
    (6, 5, 14.9, 10.9, 0.3, 0.7),
    (6, 6, -60.7, 72.7, 0.9, 0.9),
    (7, 0, 79.5, 0.0, -0.0, 0.0),
    (7, 1, -77.0, -48.9, -0.1, 0.6),
    (7, 2, -8.8, -14.4, -0.1, 0.5),
    (7, 3, 59.3, -1.0, 0.5, -0.8),
    (7, 4, 15.8, 23.4, -0.1, 0.0),
    (7, 5, 2.5, -7.4, -0.8, -1.0),
    (7, 6, -11.1, -25.1, -0.8, 0.6),
    (7, 7, 14.2, -2.3, 0.8, -0.2),
    (8, 0, 23.2, 0.0, -0.1, 0.0),
    (8, 1, 10.8, 7.1, 0.2, -0.2),
    (8, 2, -17.5, -12.6, 0.0, 0.5),
    (8, 3, 2.0, 11.4, 0.5, -0.4),
    (8, 4, -21.7, -9.7, -0.1, 0.4),
    (8, 5, 16.9, 12.7, 0.3, -0.5),
    (8, 6, 15.0, 0.7, 0.2, -0.6),
    (8, 7, -16.8, -5.2, -0.0, 0.3),
    (8, 8, 0.9, 3.9, 0.2, 0.2),
    (9, 0, 4.6, 0.0, -0.0, 0.0),
    (9, 1, 7.8, -24.8, -0.1, -0.3),
    (9, 2, 3.0, 12.2, 0.1, 0.3),
    (9, 3, -0.2, 8.3, 0.3, -0.3),
    (9, 4, -2.5, -3.3, -0.3, 0.3),
    (9, 5, -13.1, -5.2, 0.0, 0.2),
    (9, 6, 2.4, 7.2, 0.3, -0.1),
    (9, 7, 8.6, -0.6, -0.1, -0.2),
    (9, 8, -8.7, 0.8, 0.1, 0.4),
    (9, 9, -12.9, 10.0, -0.1, 0.1),
    (10, 0, -1.3, 0.0, 0.1, 0.0),
    (10, 1, -6.4, 3.3, 0.0, 0.0),
    (10, 2, 0.2, 0.0, 0.1, -0.0),
    (10, 3, 2.0, 2.4, 0.1, -0.2),
    (10, 4, -1.0, 5.3, -0.0, 0.1),
    (10, 5, -0.6, -9.1, -0.3, -0.1),
    (10, 6, -0.9, 0.4, 0.0, 0.1),
    (10, 7, 1.5, -4.2, -0.1, 0.0),
    (10, 8, 0.9, -3.8, -0.1, -0.1),
    (10, 9, -2.7, 0.9, -0.0, 0.2),
    (10, 10, -3.9, -9.1, -0.0, -0.0),
    (11, 0, 2.9, 0.0, 0.0, 0.0),
    (11, 1, -1.5, 0.0, -0.0, -0.0),
    (11, 2, -2.5, 2.9, 0.0, 0.1),
    (11, 3, 2.4, -0.6, 0.0, -0.0),
    (11, 4, -0.6, 0.2, 0.0, 0.1),
    (11, 5, -0.1, 0.5, -0.1, -0.0),
    (11, 6, -0.6, -0.3, 0.0, -0.0),
    (11, 7, -0.1, -1.2, -0.0, 0.1),
    (11, 8, 1.1, -1.7, -0.1, -0.0),
    (11, 9, -1.0, -2.9, -0.1, 0.0),
    (11, 10, -0.2, -1.8, -0.1, 0.0),
    (11, 11, 2.6, -2.3, -0.1, 0.0),
    (12, 0, -2.0, 0.0, 0.0, 0.0),
    (12, 1, -0.2, -1.3, 0.0, -0.0),
    (12, 2, 0.3, 0.7, -0.0, 0.0),
    (12, 3, 1.2, 1.0, -0.0, -0.1),
    (12, 4, -1.3, -1.4, -0.0, 0.1),
    (12, 5, 0.6, -0.0, -0.0, -0.0),
    (12, 6, 0.6, 0.6, 0.1, -0.0),
    (12, 7, 0.5, -0.1, -0.0, -0.0),
    (12, 8, -0.1, 0.8, 0.0, 0.0),
    (12, 9, -0.4, 0.1, 0.0, -0.0),
    (12, 10, -0.2, -1.0, -0.1, -0.0),
    (12, 11, -1.3, 0.1, -0.0, 0.0),
    (12, 12, -0.7, 0.2, -0.1, -0.1),
  ];
}
