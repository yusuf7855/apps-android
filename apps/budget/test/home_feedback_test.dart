import 'package:app_core/app_core.dart';
import 'package:budget_app/data/models.dart';
import 'package:budget_app/ui/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'support.dart';

/// A phone with a status bar and gesture navigation.
void _phone(WidgetTester tester, Size logical) {
  tester.view.physicalSize = logical * 3;
  tester.view.devicePixelRatio = 3;
  tester.view.padding = const FakeViewPadding(top: 72, bottom: 48);
  tester.view.viewPadding = const FakeViewPadding(top: 72, bottom: 48);
}

/// Entries earlier today (newest first on Home), [count] of them.
List<Entry> _today(int count) {
  final today = Dates.today();
  return [
    for (var i = 0; i < count; i++)
      Entry(
        id: 'e$i',
        amount: 1000 + i * 100,
        day: today,
        createdAt: today.add(Duration(minutes: i)),
        categoryId: kBuiltInCategories[i % kBuiltInCategories.length].id,
      ),
  ];
}

Rect _fab(WidgetTester tester) =>
    tester.getRect(find.byType(FloatingActionButton));

Finder _tileWith(String amount) =>
    find.ancestor(of: find.text(amount), matching: find.byType(EntryTile));

void main() {
  testWidgets('after saving: a confirmation at the top that lets taps '
      'through, and the new row above the add button', (tester) async {
    final services = await createServices(tester);
    await saveProfile(
      tester,
      services,
      const BudgetProfile(currency: 'USD', budget: 100000),
    );
    await seedEntries(tester, services, _today(3));
    await launchApp(tester, services);
    _phone(tester, const Size(360, 640));
    await pumpFrames(tester, 6);

    await tap(tester, find.text('Add expense'), 16);
    await typeAmount(tester, '7.77');
    await tap(tester, find.text('Coffee'));
    await tester.tap(find.text('Save'));
    await pumpFrames(tester, 10); // about a second: still confirming

    final note = find.text(r'Coffee · $7.77 added');
    expect(note, findsOneWidget);
    // Not a bottom toast: nothing sits over the list's last rows.
    expect(find.byType(SnackBar), findsNothing);
    expect(tester.getRect(note).top, lessThan(120));
    expect(find.byType(SavedFlash), findsOneWidget);

    // The new row is in view, clear of the add button and the note.
    final row = tester.getRect(_tileWith(r'$7.77'));
    expect(row.bottom, lessThanOrEqualTo(_fab(tester).top));
    expect(row.overlaps(tester.getRect(note)), isFalse);

    // And it can be tapped right away, the confirmation still showing.
    await tester.tap(_tileWith(r'$7.77'));
    await pumpFrames(tester, 12);
    expect(find.text('Edit entry'), findsOneWidget);
    await tap(tester, find.byTooltip('Close'), 12);

    // The confirmation goes away by itself.
    await pumpFrames(tester, 30);
    expect(note, findsNothing);
    await unmount(tester);
  });

  for (final size in [const Size(360, 640), const Size(412, 915)]) {
    testWidgets('the end of the list clears the add button ($size)', (
      tester,
    ) async {
      final services = await createServices(tester);
      await seedEntries(tester, services, _today(14));
      await launchApp(tester, services);
      _phone(tester, size);
      await pumpFrames(tester, 6);
      // Lazy slivers grow the scroll extent while scrolling and the
      // platform physics stop at the current end: drag until it holds.
      for (var i = 0; i < 4; i++) {
        await tester.drag(pageScrollable, const Offset(0, -6000));
        await pumpFrames(tester, 8);
        final position = tester.state<ScrollableState>(pageScrollable).position;
        if (position.pixels >= position.maxScrollExtent) break;
      }
      // The oldest entry, last in the list.
      final last = tester.getRect(_tileWith(r'$10'));
      expect(last.bottom, lessThanOrEqualTo(_fab(tester).top));
      await unmount(tester);
    });
  }
}
