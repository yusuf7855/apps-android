import 'package:app_core/app_core.dart';
import 'package:budget_app/data/models.dart';
import 'package:budget_app/data/period.dart';
import 'package:budget_app/ui/stats_page.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';

import 'support.dart';

Entry _spend(DateTime day, int amount, {String category = 'coffee'}) => Entry(
  id: 'e-${Dates.dayKey(day)}-$amount-$category',
  amount: amount,
  day: day,
  createdAt: day.add(const Duration(hours: 8)),
  categoryId: category,
);

/// "15 Nov – 14 Dec", as the stats header shows a payday period.
String _label(BudgetPeriod p) {
  final f = DateFormat.MMMd('en');
  return '${f.format(p.start)} – ${f.format(p.end)}';
}

/// How opaque the ‹ or › arrow is (faded = it can't be used).
double _arrow(WidgetTester tester, String tooltip) => tester
    .widget<AnimatedOpacity>(
      find.ancestor(
        of: find.byTooltip(tooltip),
        matching: find.byType(AnimatedOpacity),
      ),
    )
    .opacity;

void main() {
  group('how far back the stats go', () {
    final current = BudgetPeriod.of(DateTime(2026, 11, 30), 15);

    test('nothing logged: only the current period', () {
      expect(earliestStatsPeriod(const [], current), current);
    });

    test('a year back at least, empty months included', () {
      final entries = [_spend(current.start, 100)];
      expect(earliestStatsPeriod(entries, current), current.shift(-11));
    });

    test('further back while there are entries', () {
      final old = current.shift(-20);
      final entries = [
        _spend(current.start, 100),
        _spend(Dates.addDays(old.start, 3), 100),
        _spend(current.shift(-4).start, 100),
      ];
      expect(earliestStatsPeriod(entries, current), old);
    });
  });

  testWidgets('stats: the arrows walk pay periods, empty ones say so, '
      'and fade at both ends', (tester) async {
    final services = await createServices(tester);
    final current = BudgetPeriod.of(Dates.today(), 15);
    await saveProfile(
      tester,
      services,
      const BudgetProfile(currency: 'USD', startDay: 15),
    );
    await seedEntries(tester, services, [
      _spend(current.start, 5000),
      _spend(current.shift(-2).start, 4200, category: 'groceries'),
    ]);
    await launchApp(tester, services);
    await tester.tap(find.text('Stats'));
    await pumpFrames(tester, 16);

    expect(find.text(_label(current)), findsOneWidget);
    // Nothing after the current period: › is faded and does nothing.
    expect(_arrow(tester, 'Next month'), lessThan(0.5));
    expect(_arrow(tester, 'Previous month'), 1);
    await tap(tester, find.byTooltip('Next month'));
    expect(find.text(_label(current)), findsOneWidget);

    // Back one: an empty month says so (and still shows the chart).
    await tap(tester, find.byTooltip('Previous month'));
    expect(find.text(_label(current.shift(-1))), findsOneWidget);
    expect(find.text('Nothing logged that month'), findsOneWidget);
    expect(find.text('Use the arrows to see other months.'), findsOneWidget);
    expect(find.text('Spent'), findsNothing);
    expect(_arrow(tester, 'Next month'), 1);
    await reveal(tester, find.text('Last 6 months'));
    expect(find.text('Last 6 months'), findsOneWidget);
    await scrollToTop(tester);

    // Back two: that month's numbers.
    await tap(tester, find.byTooltip('Previous month'));
    expect(find.text(_label(current.shift(-2))), findsOneWidget);
    expect(find.text('Nothing logged that month'), findsNothing);
    expect(find.text(r'$42'), findsWidgets);

    // A year back at most when there's nothing older; ‹ fades there.
    for (var i = 2; i < 11; i++) {
      await tap(tester, find.byTooltip('Previous month'), 4);
    }
    expect(find.text(_label(current.shift(-11))), findsOneWidget);
    expect(_arrow(tester, 'Previous month'), lessThan(0.5));
    await tap(tester, find.byTooltip('Previous month'));
    expect(find.text(_label(current.shift(-11))), findsOneWidget);

    // And forward again to the current period.
    for (var i = 0; i < 11; i++) {
      await tap(tester, find.byTooltip('Next month'), 4);
    }
    expect(find.text(_label(current)), findsOneWidget);
    expect(find.text('Spent'), findsOneWidget);
    expect(_arrow(tester, 'Next month'), lessThan(0.5));

    await unmount(tester);
  });

  testWidgets('stats with nothing logged: both arrows faded', (tester) async {
    final services = await createServices(tester);
    await launchApp(tester, services);
    await tester.tap(find.text('Stats'));
    await pumpFrames(tester, 16);
    expect(find.text('No numbers yet'), findsOneWidget);
    expect(_arrow(tester, 'Previous month'), lessThan(0.5));
    expect(_arrow(tester, 'Next month'), lessThan(0.5));
    await unmount(tester);
  });
}
