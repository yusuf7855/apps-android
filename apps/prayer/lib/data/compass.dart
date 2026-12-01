import 'dart:math' as math;

import 'package:flutter/foundation.dart';

/// A sensor vector in the phone's frame: x to the right edge, y to the top
/// edge, z out of the screen (Android's convention; sensors_plus maps iOS
/// to it).
@immutable
class Vec3 {
  const Vec3(this.x, this.y, this.z);

  static const zero = Vec3(0, 0, 0);

  final double x;
  final double y;
  final double z;

  double get length => math.sqrt(x * x + y * y + z * z);

  Vec3 operator +(Vec3 o) => Vec3(x + o.x, y + o.y, z + o.z);
  Vec3 operator -(Vec3 o) => Vec3(x - o.x, y - o.y, z - o.z);
  Vec3 operator *(double k) => Vec3(x * k, y * k, z * k);

  Vec3 cross(Vec3 o) =>
      Vec3(y * o.z - z * o.y, z * o.x - x * o.z, x * o.y - y * o.x);

  /// Moves [alpha] of the way to [next] (a low-pass filter step).
  Vec3 toward(Vec3 next, double alpha) => this + (next - this) * alpha;

  @override
  String toString() =>
      '(${x.toStringAsFixed(1)}, ${y.toStringAsFixed(1)}, ${z.toStringAsFixed(1)})';
}

/// Normalizes an angle to [0, 360).
double normalizeDegrees(double d) => ((d % 360) + 360) % 360;

/// The heading of the phone's top edge, in degrees clockwise from magnetic
/// north, from the accelerometer ([gravity]: pointing up when the phone
/// lies flat, m/s²) and the magnetometer ([magnetic], µT), tilt-
/// compensated like Android's SensorManager.getRotationMatrix. Null when it
/// can't be told (free fall, or the field along gravity).
double? tiltCompensatedHeading(Vec3 gravity, Vec3 magnetic) {
  final g = gravity.length;
  if (g < 1) return null;
  // East = magnetic × gravity; north = gravity × east.
  final east = magnetic.cross(gravity);
  final eastLength = east.length;
  if (eastLength < 0.1) return null;
  final e = east * (1 / eastLength);
  final a = gravity * (1 / g);
  final north = a.cross(e);
  return normalizeDegrees(math.atan2(e.y, north.y) * 180 / math.pi);
}

/// How far to turn from [heading] to face [bearing], in degrees: positive
/// = clockwise (right), within [-180, 180).
double turnTo(double heading, double bearing) =>
    normalizeDegrees(bearing - heading + 180) - 180;

/// How flat the phone lies: 1 flat (screen up or down), 0 upright.
double flatness(Vec3 gravity) {
  final g = gravity.length;
  return g == 0 ? 0 : (gravity.z / g).abs();
}

/// The Earth's field is 22–67 µT everywhere; far outside that, something
/// magnetic is near the phone (or it needs calibrating).
bool fieldLooksDisturbed(Vec3 magnetic) {
  final f = magnetic.length;
  return f < 18 || f > 75;
}

/// Hard-iron correction for raw magnetometers (iOS gives uncalibrated
/// readings, offset by the phone's own magnets): the centre of the readings
/// seen while the phone turns. Android's readings are calibrated already.
class HardIronCalibrator {
  Vec3? _min;
  Vec3? _max;

  /// Spread needed on an axis before its offset is trusted (µT).
  static const minSpread = 30.0;

  void add(Vec3 m) {
    final lo = _min;
    final hi = _max;
    _min = lo == null
        ? m
        : Vec3(math.min(lo.x, m.x), math.min(lo.y, m.y), math.min(lo.z, m.z));
    _max = hi == null
        ? m
        : Vec3(math.max(hi.x, m.x), math.max(hi.y, m.y), math.max(hi.z, m.z));
  }

  double _spread(double lo, double hi) => hi - lo;

  /// Whether the horizontal axes have been swept (the phone turned around).
  bool get ready {
    final lo = _min;
    final hi = _max;
    if (lo == null || hi == null) return false;
    return _spread(lo.x, hi.x) >= minSpread && _spread(lo.y, hi.y) >= minSpread;
  }

  Vec3 get offset {
    final lo = _min;
    final hi = _max;
    if (lo == null || hi == null) return Vec3.zero;
    double centre(double l, double h) =>
        _spread(l, h) >= minSpread ? (l + h) / 2 : 0;
    return Vec3(centre(lo.x, hi.x), centre(lo.y, hi.y), centre(lo.z, hi.z));
  }

  Vec3 correct(Vec3 m) => m - offset;
}
