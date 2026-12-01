import 'package:app_core/app_core.dart';
import 'package:budget_app/data/models.dart';
import 'package:budget_app/state/providers.dart';
import 'package:budget_app/ui/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'support.dart';

/// The system back button (Android) or back gesture.
Future<void> _back(WidgetTester tester) async {
  await tester.binding.handlePopRoute();
  await pumpFrames(tester, 12);
}

void main() {
  testWidgets('back on the add screen asks before throwing away what was '
      'typed, and only then', (tester) async {
    final services = await createServices(tester);
    final container = await launchApp(tester, services);

    // Nothing typed: back just closes.
    await tap(tester, find.text('Add expense'), 16);
    expect(find.text('New expense'), findsOneWidget);
    await _back(tester);
    expect(find.text('New expense'), findsNothing);
    expect(find.text('Discard this expense?'), findsNothing);

    // An amount: back asks; "Keep editing" keeps it.
    await tap(tester, find.text('Add expense'), 16);
    await typeAmount(tester, '12');
    await _back(tester);
    expect(find.text('Discard this expense?'), findsOneWidget);
    expect(find.text("What you entered won't be saved."), findsOneWidget);
    await tap(tester, find.text('Keep editing'), 12);
    expect(find.text('New expense'), findsOneWidget);
    expect(find.textContaining('12', findRichText: true), findsWidgets);

    // The close button asks too; "Discard" leaves without saving.
    await tap(tester, find.byTooltip('Close'), 12);
    expect(find.text('Discard this expense?'), findsOneWidget);
    await tap(tester, find.text('Discard'), 16);
    expect(find.text('New expense'), findsNothing);
    expect(container.read(allEntriesProvider), isEmpty);
    expect(await eventProps(tester, services, 'entry_discarded'), [
      {'new': true},
    ]);

    // A note alone counts as something typed; income says income.
    await tap(tester, find.text('Add expense'), 16);
    await tap(tester, find.text('Income'));
    await tester.enterText(find.byType(TextField), 'Bonus');
    await pumpFrames(tester, 4);
    await _back(tester);
    expect(find.text('Discard this income?'), findsOneWidget);
    await tap(tester, find.text('Discard'), 16);
    expect(find.text('New income'), findsNothing);

    // Saving never asks.
    await tap(tester, find.text('Add expense'), 16);
    await typeAmount(tester, '7');
    await tap(tester, find.text('Save'), 20);
    expect(find.text('Discard this expense?'), findsNothing);
    expect(container.read(allEntriesProvider), hasLength(1));

    await unmount(tester);
  });

  testWidgets('editing: back closes when nothing changed, asks when '
      'something did', (tester) async {
    final services = await createServices(tester);
    final today = Dates.today();
    await seedEntries(tester, services, [
      Entry(
        id: 'e1',
        amount: 1250,
        day: today,
        createdAt: today,
        categoryId: 'coffee',
        note: 'Latte',
      ),
    ]);
    final container = await launchApp(tester, services);

    await tap(tester, find.byType(EntryTile).first, 16);
    expect(find.text('Edit entry'), findsOneWidget);
    await _back(tester);
    expect(find.text('Edit entry'), findsNothing);
    expect(find.text('Discard your changes?'), findsNothing);

    // Another category is a change.
    await tap(tester, find.byType(EntryTile).first, 16);
    await tap(tester, find.text('Groceries'));
    await _back(tester);
    expect(find.text('Discard your changes?'), findsOneWidget);
    await tap(tester, find.text('Discard'), 16);
    expect(find.text('Edit entry'), findsNothing);
    expect(container.read(allEntriesProvider).single.categoryId, 'coffee');

    await unmount(tester);
  });
}
