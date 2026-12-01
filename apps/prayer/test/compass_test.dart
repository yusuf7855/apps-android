import 'dart:async';
import 'dart:math' as math;

import 'package:app_core/app_core.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:prayer_app/data/compass.dart';
import 'package:prayer_app/data/geomag.dart';
import 'package:prayer_app/services/compass_sensors.dart';
import 'package:prayer_app/state/providers.dart';

import 'support.dart';

/// Sensors the test drives.
class FakeCompass implements CompassSensors {
  FakeCompass({this.rawMagnetometer = false});

  final _samples = StreamController<CompassSample>.broadcast();

  @override
  bool get isSupported => true;

  @override
  final bool rawMagnetometer;

  @override
  Stream<CompassSample> samples() => _samples.stream;

  void add(CompassSample s) => _samples.add(s);
}

const _deg = math.pi / 180;

/// What the sensors read for a phone whose top edge points at [heading]
/// (degrees from magnetic north), tilted [pitch] (top edge up) and
/// [roll] degrees, in a field of 20 µT north and 40 µT down.
CompassSample reading(
  double heading, {
  double pitch = 0,
  double roll = 0,
  Vec3 bias = Vec3.zero,
}) {
  // World: east, north, up. Device axes after yaw, then pitch, then roll.
  final h = heading * _deg;
  var x = Vec3(math.cos(h), -math.sin(h), 0);
  var y = Vec3(math.sin(h), math.cos(h), 0);
  var z = const Vec3(0, 0, 1);
  final p = pitch * _deg;
  (y, z) = (
    y * math.cos(p) + z * math.sin(p),
    z * math.cos(p) - y * math.sin(p),
  );
  final r = roll * _deg;
  (x, z) = (
    x * math.cos(r) - z * math.sin(r),
    z * math.cos(r) + x * math.sin(r),
  );
  double dot(Vec3 a, Vec3 b) => a.x * b.x + a.y * b.y + a.z * b.z;
  Vec3 local(Vec3 v) => Vec3(dot(v, x), dot(v, y), dot(v, z));
  return CompassSample(
    local(const Vec3(0, 0, 9.81)),
    local(const Vec3(0, 20, -40)) + bias,
  );
}

void main() {
  group('World Magnetic Model 2025', () {
    // NOAA's WMM2025_TestValues.txt: year, height (km), lat, lng, D (°),
    // X, Y, Z (nT).
    const values = [
      (
        2025.0,
        28.0,
        89.0,
        -121.0,
        -99.77,
        -255.388723,
        -1482.460628,
        56194.288771,
      ),
      (
        2025.0,
        48.0,
        80.0,
        -96.0,
        -29.91,
        1875.982280,
        -1079.269389,
        55623.044051,
      ),
      (2025.0, 54.0, 82.0, 87.0, 54.89, 1324.336929, 1883.428620, 56740.772059),
      (2025.0, 65.0, 43.0, 93.0, 0.50, 24299.852822, 210.517066, 50037.923998),
      (
        2025.0,
        51.0,
        -33.0,
        109.0,
        -5.49,
        21737.778822,
        -2090.274098,
        -52710.003920,
      ),
      (
        2025.0,
        39.0,
        -59.0,
        -8.0,
        -15.75,
        14358.095523,
        -4049.107540,
        -24389.086374,
      ),
      (
        2025.0,
        3.0,
        -50.0,
        -103.0,
        27.96,
        19526.532799,
        10362.990980,
        -31437.562789,
      ),
      (
        2025.0,
        94.0,
        -29.0,
        -110.0,
        15.74,
        23275.471080,
        6559.046509,
        -19063.605287,
      ),
      (
        2025.0,
        66.0,
        14.0,
        143.0,
        -0.19,
        35003.441364,
        -116.624818,
        7966.315182,
      ),
      (2025.0, 18.0, 0.0, 21.0, 1.29, 29274.811882, 659.800118, -14316.722540),
      (
        2025.5,
        6.0,
        -36.0,
        -137.0,
        20.28,
        23781.930678,
        8786.698927,
        -32577.518648,
      ),
      (2025.5, 63.0, 26.0, 81.0, 0.51, 34802.613433, 308.431881, 30332.056989),
      (
        2025.5,
        69.0,
        38.0,
        -144.0,
        12.93,
        22510.804524,
        5167.636206,
        35525.990264,
      ),
      (
        2026.0,
        74.0,
        -57.0,
        3.0,
        -22.51,
        13268.119649,
        -5498.179626,
        -23576.062921,
      ),
      (
        2026.0,
        46.0,
        -24.0,
        -122.0,
        14.01,
        25846.118652,
        6448.863284,
        -18080.399376,
      ),
    ];
    for (final (year, h, lat, lng, d, x, y, z) in values) {
      test('$year at $lat, $lng', () {
        final (fx, fy, fz) = Geomag.field(lat, lng, heightKm: h, year: year);
        expect(fx, closeTo(x, 0.5));
        expect(fy, closeTo(y, 0.5));
        expect(fz, closeTo(z, 0.5));
        expect(
          Geomag.declination(lat, lng, heightKm: h, year: year),
          closeTo(d, 0.01),
        );
      });
    }

    test('around the app\'s cities', () {
      double at(double lat, double lng) =>
          Geomag.declination(lat, lng, year: 2026.92);
      expect(at(41.01, 28.95), inInclusiveRange(5.5, 7.0)); // İstanbul
      expect(at(51.51, -0.13), inInclusiveRange(0.0, 2.0)); // London
      expect(at(-6.21, 106.85), inInclusiveRange(0.0, 1.5)); // Jakarta
      expect(
        Geomag.decimalYear(DateTime(2026, 12, 1)),
        closeTo(2026.915, 0.002),
      );
    });
  });

  group('compass math', () {
    test('flat phone: heading of the top edge', () {
      for (final h in [0.0, 45, 90, 154, 180, 271, 359]) {
        final s = reading(h.toDouble());
        expect(
          tiltCompensatedHeading(s.gravity, s.magnetic),
          closeTo(h, 0.01),
          reason: '$h',
        );
      }
    });

    test('tilted phone: the same heading (tilt-compensated)', () {
      for (final (h, p, r) in [
        (154.0, 30.0, 0.0),
        (154.0, -25.0, 15.0),
        (10.0, 0.0, 40.0),
        (300.0, 50.0, -20.0),
      ]) {
        final s = reading(h, pitch: p, roll: r);
        expect(
          tiltCompensatedHeading(s.gravity, s.magnetic),
          closeTo(h, 0.01),
          reason: '$h pitch $p roll $r',
        );
      }
      expect(flatness(reading(0).gravity), closeTo(1, 1e-9));
      expect(flatness(reading(0, pitch: 70).gravity), lessThan(0.55));
      // Free fall: no heading.
      expect(tiltCompensatedHeading(Vec3.zero, const Vec3(0, 20, -40)), isNull);
    });

    test('which way to turn, the short way round', () {
      expect(turnTo(350, 10), closeTo(20, 1e-9));
      expect(turnTo(10, 350), closeTo(-20, 1e-9));
      expect(turnTo(100, 154), closeTo(54, 1e-9));
      expect(turnTo(154, 154), 0);
      expect(turnTo(0, 180), -180);
    });

    test('raw magnetometer: hard-iron offset found by turning', () {
      const bias = Vec3(25, -40, 8);
      final iron = HardIronCalibrator();
      expect(iron.ready, isFalse);
      for (var h = 0; h < 360; h += 15) {
        iron.add(reading(h.toDouble(), bias: bias).magnetic);
      }
      expect(iron.ready, isTrue);
      expect(iron.offset.x, closeTo(25, 1));
      expect(iron.offset.y, closeTo(-40, 1));
      final s = reading(154, bias: bias);
      expect(
        tiltCompensatedHeading(s.gravity, iron.correct(s.magnetic)),
        closeTo(154, 2),
      );
      expect(fieldLooksDisturbed(s.magnetic - bias), isFalse);
      expect(fieldLooksDisturbed(const Vec3(150, 0, 0)), isTrue);
    });
  });

  testWidgets('live compass: turn hints, then aligned with a haptic', (
    tester,
  ) async {
    final services = await createServices(tester, profile: istanbulProfile());
    final clock = FakeClock.istanbul(DateTime(2026, 11, 30), 10, 0);
    final compass = FakeCompass();
    final container = await launchApp(
      tester,
      services,
      clock: clock,
      compass: compass,
    );
    container.read(routerProvider).push('/qibla').ignore();
    await pumpFrames(tester, 8);
    expect(find.text('Starting the compass…'), findsOneWidget);
    final calc = container.read(calculatorProvider)!;
    final declination = Geomag.declination(
      calc.place.lat,
      calc.place.lng,
      year: Geomag.decimalYear(clock.now),
    );
    // Facing magnetic north: the Qibla (~152° true) is to the right.
    for (var i = 0; i < 30; i++) {
      compass.add(reading(0));
      await tester.pump(const Duration(milliseconds: 30));
    }
    final right = (calc.qibla - declination).round();
    expect(find.text('Turn $right° to the right'), findsOneWidget);
    expect(
      find.textContaining('Qibla at ${calc.qibla.round()}°'),
      findsOneWidget,
    );
    // Turn to the Qibla (magnetic = true − declination).
    final haptics = <MethodCall>[];
    tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
      SystemChannels.platform,
      (call) async {
        haptics.add(call);
        return null;
      },
    );
    for (var i = 0; i < 60; i++) {
      compass.add(reading(calc.qibla - declination));
      await tester.pump(const Duration(milliseconds: 30));
    }
    expect(find.text("You're facing the Qibla"), findsOneWidget);
    expect(
      haptics.where((c) => c.method == 'HapticFeedback.vibrate'),
      isNotEmpty,
    );
    await unmount(tester);
  });

  testWidgets('no compass: the bearing on a still dial', (tester) async {
    final services = await createServices(tester, profile: istanbulProfile());
    final clock = FakeClock.istanbul(DateTime(2026, 11, 30), 10, 0);
    final container = await launchApp(tester, services, clock: clock);
    container.read(routerProvider).push('/qibla').ignore();
    await pumpFrames(tester, 8);
    final calc = container.read(calculatorProvider)!;
    expect(find.text('${calc.qibla.round()}° SE'), findsOneWidget);
    expect(find.textContaining('No compass was found'), findsOneWidget);
    await unmount(tester);
  });
}
