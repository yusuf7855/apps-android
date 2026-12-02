import 'dart:async';

import 'package:app_core/app_core.dart';
import 'package:budget_app/data/models.dart';
import 'package:budget_app/state/providers.dart';
import 'package:budget_app/ui/keypad.dart';
import 'package:budget_app/ui/widgets.dart';
import 'package:budget_app/ui/home_page.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import 'support.dart';

/// A 360 × 640 phone with a status bar and gesture navigation.
void _smallPhone(WidgetTester tester) {
  tester.view.physicalSize = const Size(1080, 1920);
  tester.view.devicePixelRatio = 3;
  tester.view.padding = const FakeViewPadding(top: 72, bottom: 48);
  tester.view.viewPadding = const FakeViewPadding(top: 72, bottom: 48);
}

Future<CoreServices> _withCustomCategories(WidgetTester tester) async {
  final services = await createServices(tester);
  await tester.runAsync(() async {
    final repo = BudgetRepository(services.db);
    for (final (i, name) in ['Gym', 'Pets', 'Kids'].indexed) {
      await repo.addCategory(
        emoji: kCategoryEmojis[i],
        name: name,
        color: kCategoryColors[i],
      );
    }
  });
  return services;
}

void main() {
  for (final textScale in [1.0, 1.3]) {
    testWidgets('add screen on a 360 × 640 phone, text × $textScale: every '
        'category reachable, nothing under the keypad or the title', (
      tester,
    ) async {
      final services = await _withCustomCategories(tester);
      tester.platformDispatcher.textScaleFactorTestValue = textScale;
      addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
      final container = await launchApp(tester, services);
      _smallPhone(tester);
      await pumpFrames(tester, 4);
      await tap(tester, find.text('Add expense'), 16);
      expect(find.text('New expense'), findsOneWidget);
      expect(tester.takeException(), isNull);

      final title = tester.getRect(find.text('New expense'));
      final keypad = tester.getRect(find.byType(AmountKeypad));
      final strip = tester.getRect(
        find.byKey(const ValueKey('category-strip')),
      );
      Rect toggle() => tester.getRect(find.byType(SegmentedButton<EntryKind>));

      // The whole form fits: nothing to scroll, nothing cut off.
      final form = tester.state<ScrollableState>(
        find
            .descendant(
              of: find.byKey(const ValueKey('entry-form')),
              matching: find.byType(Scrollable),
            )
            .first,
      );
      expect(form.position.maxScrollExtent, 0);
      expect(toggle().top, greaterThanOrEqualTo(title.bottom));
      expect(strip.bottom, lessThanOrEqualTo(keypad.top));

      // Trying to scroll it anyway never pushes the toggle over the title.
      await tester.drag(
        find.byType(SegmentedButton<EntryKind>),
        const Offset(0, -300),
      );
      await pumpFrames(tester, 4);
      expect(toggle().top, greaterThanOrEqualTo(title.bottom));

      // Every category (and "New") can be brought fully into view above
      // the keypad by swiping the strip, and picked.
      final chips = find.descendant(
        of: find.byKey(const ValueKey('category-strip')),
        matching: find.byType(CategoryChip),
      );
      expect(chips, findsNWidgets(kBuiltInCategories.length + 3 + 1));
      final picked = <String>{};
      for (var i = 0; i < chips.evaluate().length; i++) {
        final chip = chips.at(i);
        await tester.ensureVisible(chip);
        await pumpFrames(tester, 2);
        final r = tester.getRect(chip);
        expect(r.left, greaterThanOrEqualTo(0), reason: '$i');
        expect(r.right, lessThanOrEqualTo(360), reason: '$i');
        expect(r.top, greaterThanOrEqualTo(title.bottom), reason: '$i');
        expect(r.bottom, lessThanOrEqualTo(keypad.top), reason: '$i');
        final key = tester.widget<CategoryChip>(chip).key;
        if (key == const ValueKey('add')) continue;
        await tester.tap(chip);
        await pumpFrames(tester, 2);
        picked.add(
          tester.widget<CategoryChip>(chips.at(i)).selected
              ? tester.widget<CategoryChip>(chips.at(i)).label
              : '',
        );
      }
      expect(picked, containsAll(['Gym', 'Pets', 'Kids', 'Coffee', 'Other']));
      expect(picked, isNot(contains('')));
      // "New" too: the free custom categories are used up.
      await tester.ensureVisible(find.byKey(const ValueKey('add')));
      await pumpFrames(tester, 2);
      await tap(tester, find.byKey(const ValueKey('add')), 16);
      expect(find.text('Unlock Premium'), findsOneWidget);
      expect(container.read(customCategoriesProvider), hasLength(3));
      expect(tester.takeException(), isNull);

      await unmount(tester);
    });
  }

  testWidgets('editing an entry in a rarely used category scrolls its chip '
      'into view', (tester) async {
    final services = await _withCustomCategories(tester);
    final today = Dates.today();
    // Every built-in category in recent use; "Kids" last used long ago,
    // so it sits at the far end of the strip.
    await seedEntries(tester, services, [
      for (final (i, c) in kBuiltInCategories.indexed)
        Entry(
          id: 'b$i',
          amount: 300,
          day: today,
          createdAt: today.add(Duration(minutes: i)),
          categoryId: c.id,
        ),
    ]);
    final container = await launchApp(tester, services);
    // The strip's last category (a custom one nobody used lately).
    final rare = container.read(categoriesByUseProvider).last;
    expect(rare.isCustom, isTrue);
    await seedEntries(tester, services, [
      Entry(
        id: 'rare',
        amount: 4200,
        day: Dates.addDays(today, -90),
        createdAt: Dates.addDays(today, -90),
        categoryId: rare.id,
      ),
    ]);
    _smallPhone(tester);
    await pumpFrames(tester, 8);
    expect(container.read(categoriesByUseProvider).last, rare);
    // Its editor, as opened from the stats of that month.
    unawaited(
      GoRouter.of(tester.element(find.byType(HomePage))).push('/entry/rare'),
    );
    await pumpFrames(tester, 16);
    expect(find.text('Edit entry'), findsOneWidget);
    final rareChip = find.descendant(
      of: find.byKey(const ValueKey('category-strip')),
      matching: find.text(rare.name!),
    );
    final chip = tester.getRect(rareChip);
    expect(chip.left, greaterThanOrEqualTo(0));
    expect(chip.right, lessThanOrEqualTo(360));
    expect(
      tester
          .widget<CategoryChip>(
            find.ancestor(of: rareChip, matching: find.byType(CategoryChip)),
          )
          .selected,
      isTrue,
    );
    await unmount(tester);
  });
}
