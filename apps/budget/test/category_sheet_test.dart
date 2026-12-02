import 'package:app_core/app_core.dart';
import 'package:budget_app/data/models.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'support.dart';

/// The cells of a grid, row by row (each row left to right).
List<List<Rect>> _rows(WidgetTester tester, String key) {
  final cells = find.descendant(
    of: find.byKey(ValueKey(key)),
    matching: find.byType(Pressable),
  );
  final rects = [
    for (var i = 0; i < cells.evaluate().length; i++)
      tester.getRect(cells.at(i)),
  ];
  final rows = <double, List<Rect>>{};
  for (final r in rects) {
    (rows[r.top.roundToDouble()] ??= []).add(r);
  }
  final keys = rows.keys.toList()..sort();
  return [
    for (final k in keys) rows[k]!..sort((a, b) => a.left.compareTo(b.left)),
  ];
}

void main() {
  for (final width in [360.0, 393.0, 411.0, 600.0]) {
    testWidgets('new category: icons and colours sit in a grid whose last '
        'row starts at the left (${width.round()} wide)', (tester) async {
      final services = await createServices(tester);
      await launchApp(tester, services);
      tester.view.physicalSize = Size(width * 3, 2400);
      await pumpFrames(tester, 4);
      await tester.tap(find.text('Categories'));
      await pumpFrames(tester, 12);
      await tap(tester, find.text('New category').last, 16);
      expect(find.text('Create category'), findsOneWidget);

      for (final (key, count) in [
        ('emoji-grid', kCategoryEmojis.length),
        ('color-grid', kCategoryColors.length),
      ]) {
        final rows = _rows(tester, key);
        expect(rows.expand((r) => r), hasLength(count), reason: key);
        final columns = [for (final r in rows.first) r.left.round()];
        for (final (i, row) in rows.indexed) {
          // Same columns as the first row, from the left edge on.
          expect(
            [for (final r in row) r.left.round()],
            columns.take(row.length),
            reason: '$key row $i',
          );
        }
        final grid = tester.getRect(find.byKey(ValueKey(key)));
        expect(rows.first.first.left, closeTo(grid.left, 0.5), reason: key);
        expect(rows.first.last.right, closeTo(grid.right, 1), reason: key);
      }
      expect(tester.takeException(), isNull);
      await unmount(tester);
    });
  }
}
