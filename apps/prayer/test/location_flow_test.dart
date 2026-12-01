import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:prayer_app/services/location_service.dart';
import 'package:prayer_app/state/locate.dart';
import 'package:prayer_app/state/providers.dart';

import 'support.dart';

/// Answers only when the test says so (the system permission dialog is
/// up in between: the app goes inactive and comes back).
class _SlowLocation extends LocationService {
  Completer<LocationResult>? pending;
  int calls = 0;
  int settingsOpened = 0;

  @override
  Future<LocationResult> current() {
    calls++;
    pending = Completer<LocationResult>();
    return pending!.future;
  }

  @override
  Future<void> openSettings() async => settingsOpened++;
}

/// What Android does around its permission dialog; the answer arrives
/// while the app is still in the background (before onResume).
Future<void> _permissionDialog(
  WidgetTester tester,
  _SlowLocation location,
  LocationResult answer,
) async {
  for (final s in [
    AppLifecycleState.inactive,
    AppLifecycleState.hidden,
    AppLifecycleState.paused,
  ]) {
    tester.binding.handleAppLifecycleStateChanged(s);
    await tester.pump(const Duration(milliseconds: 50));
  }
  location.pending!.complete(answer);
  await tester.pump();
  for (final s in [
    AppLifecycleState.hidden,
    AppLifecycleState.inactive,
    AppLifecycleState.resumed,
  ]) {
    tester.binding.handleAppLifecycleStateChanged(s);
    await tester.pump(const Duration(milliseconds: 50));
  }
}

Future<void> _useMyLocation(WidgetTester tester) async {
  await tester.tap(find.text('Use my location'));
  await tester.pump();
  // Immediate feedback while the system asks.
  expect(find.text('Finding your location…'), findsOneWidget);
}

void main() {
  testWidgets('denied, then "don\'t ask again": both explained, never lost', (
    tester,
  ) async {
    final services = await createServices(tester);
    final clock = FakeClock.istanbul(DateTime(2026, 11, 30), 10, 0);
    final location = _SlowLocation();
    await launchApp(tester, services, clock: clock, location: location);
    expect(find.text('Where do you pray?'), findsOneWidget);

    await _useMyLocation(tester);
    await _permissionDialog(
      tester,
      location,
      const LocationResult(LocationOutcome.denied),
    );
    await pumpFrames(tester, 6);
    // In the card: what happened and a way forward.
    expect(find.text("Location wasn't allowed"), findsOneWidget);
    expect(find.text('Try again'), findsOneWidget);

    await tester.tap(find.text('Try again'));
    await tester.pump();
    expect(find.text('Finding your location…'), findsOneWidget);
    await _permissionDialog(
      tester,
      location,
      const LocationResult(LocationOutcome.deniedForever),
    );
    await pumpFrames(tester, 6);
    // A dialog that leads to the settings, and the card says it too.
    expect(find.byType(AlertDialog), findsOneWidget);
    expect(find.text('Location is off for this app'), findsWidgets);
    await tester.tap(
      find.descendant(
        of: find.byType(AlertDialog),
        matching: find.text('Open settings'),
      ),
    );
    await pumpFrames(tester, 4);
    expect(location.settingsOpened, 1);
    expect(location.calls, 2);
    // Back from the settings: it tries again by itself.
    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.inactive);
    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.resumed);
    await tester.pump();
    expect(location.calls, 3);
    expect(find.text('Finding your location…'), findsOneWidget);
    location.pending!.complete(
      const LocationResult(LocationOutcome.found, lat: 40.99, lng: 29.03),
    );
    await pumpFrames(tester, 4);
    // The city it found, a moment to read it, then home.
    expect(find.textContaining('Found: '), findsOneWidget);
    await pumpFrames(tester, 20);
    expect(find.text('Where do you pray?'), findsNothing);
    await unmount(tester);
  });

  testWidgets('no fix: a dialog, then the search field', (tester) async {
    final services = await createServices(tester);
    final clock = FakeClock.istanbul(DateTime(2026, 11, 30), 10, 0);
    final location = FakeLocation(
      const LocationResult(LocationOutcome.notFound),
    );
    await launchApp(tester, services, clock: clock, location: location);
    await tester.tap(find.text('Use my location'));
    await pumpFrames(tester, 6);
    expect(find.byType(AlertDialog), findsOneWidget);
    expect(find.text("Couldn't find your location"), findsWidgets);
    await tester.tap(find.text('Pick from the list'));
    await pumpFrames(tester, 6);
    expect(find.byType(AlertDialog), findsNothing);
    final field = tester.widget<TextField>(
      find.byKey(const ValueKey('city-search')),
    );
    expect(field.focusNode!.hasFocus, isTrue);
    // The card offers another try.
    expect(find.text('Try again'), findsOneWidget);
    await unmount(tester);
  });

  testWidgets('location services off: settings or the list', (tester) async {
    final services = await createServices(tester);
    final clock = FakeClock.istanbul(DateTime(2026, 11, 30), 10, 0);
    final location = FakeLocation(
      const LocationResult(LocationOutcome.disabled),
    );
    await launchApp(tester, services, clock: clock, location: location);
    await tester.tap(find.text('Use my location'));
    await pumpFrames(tester, 6);
    expect(find.text('Location services are off'), findsWidgets);
    await tester.tap(
      find.descendant(
        of: find.byType(AlertDialog),
        matching: find.text('Pick from the list'),
      ),
    );
    await pumpFrames(tester, 6);
    expect(location.settingsOpened, 0);
    await unmount(tester);
  });

  testWidgets('back from settings unchanged: no second dialog; '
      'a stale message clears on resume', (tester) async {
    final services = await createServices(tester);
    final clock = FakeClock.istanbul(DateTime(2026, 11, 30), 10, 0);
    final location = FakeLocation(
      const LocationResult(LocationOutcome.disabled),
    );
    await launchApp(tester, services, clock: clock, location: location);
    await tester.tap(find.text('Use my location'));
    await pumpFrames(tester, 6);
    await tester.tap(
      find.descendant(
        of: find.byType(AlertDialog),
        matching: find.text('Open settings'),
      ),
    );
    await pumpFrames(tester, 6);
    expect(location.settingsOpened, 1);

    // The user comes back without turning location on: the app retries
    // quietly and the card says it, but no dialog pops up again.
    Future<void> background() async {
      for (final s in [
        AppLifecycleState.inactive,
        AppLifecycleState.hidden,
        AppLifecycleState.paused,
        AppLifecycleState.hidden,
        AppLifecycleState.inactive,
        AppLifecycleState.resumed,
      ]) {
        tester.binding.handleAppLifecycleStateChanged(s);
        await tester.pump(const Duration(milliseconds: 50));
      }
      await pumpFrames(tester, 6);
    }

    await background();
    expect(location.calls, 2);
    expect(find.byType(AlertDialog), findsNothing);
    expect(find.text('Location services are off'), findsWidgets);

    // Location turned on elsewhere (quick settings): back in the app the
    // outdated message is gone.
    location.result = const LocationResult(LocationOutcome.unavailable);
    await background();
    expect(find.text('Location services are off'), findsNothing);
    expect(find.text('Use my location'), findsOneWidget);
    await unmount(tester);
  });

  testWidgets('found from the full-screen picker: saved, then it closes', (
    tester,
  ) async {
    final services = await createServices(tester, profile: istanbulProfile());
    final clock = FakeClock.istanbul(DateTime(2026, 11, 30), 10, 0);
    final location = FakeLocation(
      const LocationResult(LocationOutcome.found, lat: 39.92, lng: 32.85),
    );
    final container = await launchApp(
      tester,
      services,
      clock: clock,
      location: location,
    );
    await tap(tester, find.text('Istanbul').first, 16);
    expect(find.text('Choose your city'), findsOneWidget);
    await tester.tap(find.text('Use my location'));
    await pumpFrames(tester, 30);
    final place = container.read(profileProvider).place!;
    expect(place.fromGps, isTrue);
    expect(place.zone, 'Europe/Istanbul');
    expect(place.regionIn('tr'), 'Ankara');
    expect(find.text('Choose your city'), findsNothing);
    final outcomes = (await events(
      tester,
      services,
    )).where((e) => e.$1 == 'location_result').map((e) => e.$2);
    expect(outcomes.single, {'outcome': 'found'});
    await unmount(tester);
  });

  testWidgets('the outcome lives outside the widgets', (tester) async {
    final services = await createServices(tester);
    final clock = FakeClock.istanbul(DateTime(2026, 11, 30), 10, 0);
    final location = _SlowLocation();
    final container = await launchApp(
      tester,
      services,
      clock: clock,
      location: location,
    );
    final sub = container.listen(locateProvider, (_, _) {});
    addTearDown(sub.close);
    unawaited(container.read(locateProvider.notifier).locate());
    await tester.pump();
    expect(container.read(locateProvider).status, LocateStatus.locating);
    // A second tap while it runs does nothing.
    unawaited(container.read(locateProvider.notifier).locate());
    expect(location.calls, 1);
    location.pending!.complete(const LocationResult(LocationOutcome.denied));
    await pumpFrames(tester, 2);
    expect(container.read(locateProvider).status, LocateStatus.denied);
    expect(container.read(locateProvider).attempt, 1);
    await unmount(tester);
  });
}
