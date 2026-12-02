import 'dart:async';

import 'package:app_core/app_core.dart';
import 'package:flutter_test/flutter_test.dart';

import 'support.dart';

void main() {
  Future<void> openThemes(WidgetTester tester, {required bool payments}) async {
    final services = await createServices(tester);
    final container = await launchApp(
      tester,
      services,
      overrides: [premiumAvailableProvider.overrideWithValue(payments)],
    );
    unawaited(container.read(routerProvider).push('/themes'));
    await pumpFrames(tester, 16);
  }

  testWidgets('without payments the themes page never mentions Premium', (
    tester,
  ) async {
    await openThemes(tester, payments: false);
    expect(find.textContaining('Light and dark follow your phone'), findsOne);
    expect(find.textContaining('Premium'), findsNothing);
    await unmount(tester);
  });

  testWidgets('with payments, not owned: the bead themes say Premium', (
    tester,
  ) async {
    await openThemes(tester, payments: true);
    expect(
      find.textContaining('The bead themes come with Premium.'),
      findsOneWidget,
    );
    await unmount(tester);
  });
}
