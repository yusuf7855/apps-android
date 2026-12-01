import 'package:app_core/app_core.dart';
import 'package:budget_app/data/models.dart';
import 'package:budget_app/data/money.dart';
import 'package:budget_app/data/period.dart';
import 'package:budget_app/demo.dart';
import 'package:budget_app/l10n/gen/app_localizations.dart';
import 'package:budget_app/services/budget_reminders.dart';
import 'package:budget_app/state/providers.dart';
import 'package:budget_app/ui/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';

import 'support.dart';

final _en = lookupAppLocalizations(const Locale('en'));
final _usd = Money('USD', 'en');

Entry _spend(DateTime day, int amount, {String category = 'coffee'}) => Entry(
  id: 'e-${Dates.dayKey(day)}-$amount-$category',
  amount: amount,
  day: day,
  createdAt: day.add(const Duration(hours: 8)),
  categoryId: category,
);

void main() {
  testWidgets('onboarding → paywall → home; allowing alerts turns the '
      'evening reminder on', (tester) async {
    final notifications = RecordingNotifications();
    final services = await createServices(
      tester,
      notifications: notifications,
      firstRun: true,
    );
    final container = await launchApp(tester, services);

    expect(find.text('Know where your money goes'), findsOneWidget);
    await tap(tester, find.text('Continue'), 12);
    expect(find.text('Three taps, done'), findsOneWidget);
    await tap(tester, find.text('Continue'), 12);
    expect(find.text('A budget that keeps up'), findsOneWidget);
    await tap(tester, find.text('Get started'), 20);
    // The soft paywall, with this app's features.
    expect(find.text('Unlock Premium'), findsOneWidget);
    expect(find.text('Unlimited custom categories'), findsOneWidget);
    expect(find.text('Monthly limits per category'), findsOneWidget);
    await tester.tap(find.byTooltip('Close'));
    await pumpFrames(tester, 20);

    expect(find.text('Nothing logged yet'), findsOneWidget);
    expect(container.read(profileProvider).reminderOn, isTrue);
    await pumpFrames(tester, 8);
    expect(notifications.scheduled, isNotEmpty);
    expect(await eventProps(tester, services, 'reminder_toggle'), [
      {'on': true, 'source': 'onboarding'},
    ]);

    await unmount(tester);
  });

  testWidgets('add an expense in three taps and see the totals', (
    tester,
  ) async {
    final services = await createServices(tester);
    final container = await launchApp(tester, services);
    final today = Dates.today();

    expect(find.text('This month'), findsOneWidget);
    expect(find.text(DateFormat.yMMMM('en').format(today)), findsOneWidget);
    expect(find.text('Nothing logged yet'), findsOneWidget);
    expect(find.text('No budget yet'), findsOneWidget);

    // FAB, amount, category, save.
    await tap(tester, find.text('Add expense'), 16);
    expect(find.text('New expense'), findsOneWidget);
    await typeAmount(tester, '12.5');
    expect(find.textContaining('12.5', findRichText: true), findsOneWidget);
    await tap(tester, find.text('Coffee'));
    await tap(tester, find.text('Save'), 20);

    final first = container.read(allEntriesProvider).single;
    expect(first.amount, 1250);
    expect(first.categoryId, 'coffee');
    expect(first.day, today);
    expect(first.isExpense, isTrue);
    // The device's currency is pinned on the first save.
    expect(container.read(profileProvider).currency, 'USD');
    expect(find.text(r'Coffee · $12.50 added'), findsOneWidget);
    expect(find.text('Transactions'), findsOneWidget);
    expect(find.byType(EntryTile), findsOneWidget);
    expect(await eventProps(tester, services, 'entry_added'), [
      {
        'kind': 'expense',
        'category': 'coffee',
        'has_note': false,
        'backdated': false,
      },
    ]);

    // The next one really is three taps: the last category is picked.
    await tap(tester, find.text('Add expense'), 16);
    await typeAmount(tester, '4');
    await tap(tester, find.text('Save'), 20);
    expect(
      container.read(allEntriesProvider).map((e) => (e.categoryId, e.amount)),
      [('coffee', 400), ('coffee', 1250)],
    );
    expect(container.read(spentTodayProvider), 1650);
    expect(find.text(r'$16.50'), findsWidgets);

    // A monthly budget from the home card.
    await tap(tester, find.text('Set budget'), 16);
    expect(find.text('Monthly budget'), findsOneWidget);
    await typeAmount(tester, '300');
    await tap(tester, find.text('Save').last, 20);
    expect(container.read(profileProvider).budget, 30000);
    expect(find.text(r'of $300'), findsOneWidget);
    final status = container.read(budgetStatusProvider);
    expect(status.remaining, 30000 - 1650);
    expect(
      find.text(_en.perDayHint(_usd.format(status.perDay), status.daysLeft)),
      findsOneWidget,
    );

    // Edit the latest: 4 → 20.
    await tap(tester, find.byType(EntryTile).first, 16);
    expect(find.text('Edit entry'), findsOneWidget);
    expect(find.text('4'), findsWidgets);
    await typeAmount(tester, '<20');
    await tap(tester, find.text('Save'), 20);
    expect(find.text('Entry updated'), findsOneWidget);
    expect(container.read(spentTodayProvider), 3250);
    expect(
      (await eventProps(tester, services, 'entry_edited')).single,
      containsPair('category', 'coffee'),
    );

    // Delete it, then undo.
    await tap(tester, find.byType(EntryTile).first, 16);
    await tap(tester, find.byTooltip('Delete entry'));
    expect(find.text('Delete this entry?'), findsOneWidget);
    await tap(tester, find.text('Delete'), 20);
    expect(find.text('Entry deleted'), findsOneWidget);
    expect(container.read(allEntriesProvider), hasLength(1));
    await tap(tester, find.text('Undo'), 12);
    expect(container.read(allEntriesProvider), hasLength(2));
    expect(container.read(spentTodayProvider), 3250);

    await unmount(tester);
  });

  testWidgets('income, counting down from it, going over budget', (
    tester,
  ) async {
    final services = await createServices(tester);
    await saveProfile(
      tester,
      services,
      const BudgetProfile(currency: 'USD', budget: 50000),
    );
    final container = await launchApp(tester, services);

    await tap(tester, find.text('Add expense'), 16);
    await tap(tester, find.text('Income'));
    expect(find.text('New income'), findsOneWidget);
    // No categories for income.
    expect(find.text('Coffee'), findsNothing);
    await typeAmount(tester, '1000');
    await tap(tester, find.text('Save'), 20);
    final income = container.read(allEntriesProvider).single;
    expect(income.isIncome, isTrue);
    expect(income.amount, 100000);
    expect(income.categoryId, isNull);
    expect(find.text(r'Income · $1,000 added'), findsOneWidget);
    expect(container.read(currentTotalsProvider).income, 100000);
    expect(find.text(r'+$1,000'), findsWidgets);

    // Settings: "left" counts down from income; the budget only stands
    // in for months without any.
    await tester.tap(find.text('Settings'));
    await pumpFrames(tester, 16);
    expect(find.text('What you plan to spend in a month'), findsOneWidget);
    await tap(tester, find.text('Count down from income'));
    expect(container.read(profileProvider).incomeBased, isTrue);
    expect(find.text('Used in months without income'), findsOneWidget);
    expect(find.text('What you plan to spend in a month'), findsNothing);
    await tester.tap(find.text('Home'));
    await pumpFrames(tester, 16);
    await scrollToTop(tester);
    // The number is the income, and the label says so (never "budget").
    expect(find.text(r'of $1,000 income'), findsOneWidget);
    expect(find.text(r'of $500'), findsNothing);
    expect(find.text("Counting down from this month's income"), findsOneWidget);
    // The stats too: the income, not the old budget, and no budget line.
    await tester.tap(find.text('Stats'));
    await pumpFrames(tester, 16);
    expect(find.text(r'of $1,000 income'), findsOneWidget);
    expect(find.text(r'of $500'), findsNothing);
    await reveal(tester, find.text('Last 6 months'));
    expect(find.text('Dashed line: your monthly budget'), findsNothing);
    await tester.tap(find.text('Home'));
    await pumpFrames(tester, 16);

    // Spend more than that: over the income, gracefully.
    await tap(tester, find.text('Add expense'), 16);
    await typeAmount(tester, '1200');
    await tap(tester, find.text('Save'), 20);
    await scrollToTop(tester);
    expect(container.read(budgetStatusProvider).over, isTrue);
    expect(find.text(r"$200 over this month's income"), findsOneWidget);
    expect(find.text(r'$200 over budget'), findsNothing);
    expect(
      find.text('Try to keep the rest of the month light.'),
      findsOneWidget,
    );

    // Off again: back to the budget, labelled as such everywhere.
    await tester.tap(find.text('Settings'));
    await pumpFrames(tester, 16);
    await tap(tester, find.text('Count down from income'));
    expect(container.read(profileProvider).incomeBased, isFalse);
    await tester.tap(find.text('Home'));
    await pumpFrames(tester, 16);
    await scrollToTop(tester);
    expect(find.text(r'of $500'), findsOneWidget);
    expect(find.text(r'$700 over budget'), findsOneWidget);
    await tester.tap(find.text('Stats'));
    await pumpFrames(tester, 16);
    await scrollToTop(tester);
    expect(find.text(r'of $500'), findsOneWidget);
    await reveal(tester, find.text('Dashed line: your monthly budget'));
    expect(find.text('Dashed line: your monthly budget'), findsOneWidget);

    await unmount(tester);
  });

  testWidgets('three custom categories free, then the paywall; limits', (
    tester,
  ) async {
    final services = await createServices(tester);
    final container = await launchApp(tester, services);

    Future<void> expectPaywall() async {
      expect(find.text('Unlock Premium'), findsOneWidget);
      await tester.tap(find.byTooltip('Close'));
      await pumpFrames(tester, 20);
    }

    await tester.tap(find.text('Categories'));
    await pumpFrames(tester, 16);
    expect(
      find.text('Make categories of your own: gym, pets, kids…'),
      findsOneWidget,
    );
    expect(find.text('3 free custom categories left'), findsOneWidget);

    for (final name in ['Gym', 'Pets', 'Kids']) {
      await tap(tester, find.text('New category').last, 16);
      await tester.enterText(find.byType(TextField), name);
      await pumpFrames(tester, 2);
      await tap(tester, find.text('Create category'), 16);
      expect(find.text('“$name” added'), findsOneWidget);
    }
    expect(container.read(customCategoriesProvider).map((c) => c.name), [
      'Gym',
      'Pets',
      'Kids',
    ]);
    expect(find.text('No free custom categories left'), findsOneWidget);
    expect(
      await eventProps(tester, services, 'category_created'),
      hasLength(3),
    );

    // A fourth: premium.
    await tap(tester, find.text('New category').last, 20);
    await expectPaywall();
    // Also from the add screen's "New" chip.
    await tester.tap(find.text('Home'));
    await pumpFrames(tester, 12);
    await tap(tester, find.text('Add expense'), 16);
    expect(find.text('Kids'), findsOneWidget); // custom ones are offered
    await tap(tester, find.text('New'), 20);
    await expectPaywall();
    await tap(tester, find.byTooltip('Close'), 16);

    // Monthly limits are premium.
    await tester.tap(find.text('Categories'));
    await pumpFrames(tester, 12);
    await tap(tester, find.text('Coffee'), 16);
    expect(find.text('Monthly limit'), findsOneWidget);
    expect(find.text('PRO'), findsOneWidget);
    await tap(tester, find.text('Monthly limit'), 20);
    await expectPaywall();
    await tap(tester, find.text('Done'), 12);

    await tester.runAsync(() => services.purchases.debugSetPremium(true));
    await pumpFrames(tester, 4);
    expect(container.read(canAddCustomCategoryProvider), isTrue);
    await tap(tester, find.text('Coffee'), 16);
    await tap(tester, find.text('Monthly limit'), 16);
    expect(find.text('Coffee: monthly limit'), findsOneWidget);
    await typeAmount(tester, '50');
    await tap(tester, find.text('Save').last, 16);
    expect(container.read(profileProvider).limits, {'coffee': 5000});
    expect(find.text(r'$50'), findsOneWidget);
    await tap(tester, find.text('Done'), 12);

    // Over the limit shows on the row.
    await seedEntries(tester, services, [_spend(Dates.today(), 6000)]);
    await pumpFrames(tester, 8);
    expect(find.text(r'$10 over the limit'), findsOneWidget);

    // Delete a custom category, then undo.
    await scrollToTop(tester);
    await tap(tester, find.text('Gym'), 16);
    expect(find.text('Edit category'), findsOneWidget);
    await tap(tester, find.text('Delete category'));
    expect(find.text('Delete “Gym”?'), findsOneWidget);
    await tap(tester, find.text('Delete'), 20);
    expect(find.text('Category deleted'), findsOneWidget);
    expect(container.read(customCategoriesProvider), hasLength(2));
    await tap(tester, find.text('Undo'), 12);
    expect(container.read(customCategoriesProvider), hasLength(3));

    await unmount(tester);
  });

  testWidgets('stats: totals, comparison, months; an ad slot on leaving', (
    tester,
  ) async {
    final ads = RecordingAds();
    final services = await createServices(tester, ads: ads);
    final period = BudgetPeriod.of(Dates.today(), 1);
    final prev = period.previous;
    await saveProfile(
      tester,
      services,
      const BudgetProfile(currency: 'USD', budget: 100000),
    );
    await seedEntries(tester, services, [
      _spend(period.start, 5000),
      _spend(period.start, 3000, category: 'groceries'),
      _spend(prev.start, 12000),
      _spend(prev.start, 4000, category: 'groceries'),
      _spend(prev.end, 70000, category: 'home'),
    ]);
    final container = await launchApp(tester, services);

    await tester.tap(find.text('Stats'));
    await pumpFrames(tester, 20);
    expect(await eventProps(tester, services, 'stats_open'), hasLength(1));
    expect(
      find.text(DateFormat.yMMMM('en').format(period.start)),
      findsWidgets,
    );
    expect(find.text(r'$80'), findsWidgets); // spent this month
    // 80 against the first days of last month (160): half.
    expect(find.text('50% less than last month'), findsOneWidget);
    expect(find.text('Compared with the same days last month'), findsOneWidget);
    expect(find.text('By category'), findsOneWidget);
    expect(find.text('63%'), findsWidgets); // coffee 50 of 80
    await reveal(tester, find.text('Last 6 months'));
    expect(find.text('Last 6 months'), findsOneWidget);

    // Back a month: whole periods.
    await scrollToTop(tester);
    await tap(tester, find.byTooltip('Previous month'), 16);
    expect(find.text(DateFormat.yMMMM('en').format(prev.start)), findsWidgets);
    expect(find.text(r'$860'), findsWidgets);
    expect(find.text('Nothing to compare with yet'), findsOneWidget);
    expect(
      container.read(periodTotalsProvider(prev)).biggest?.categoryId,
      'home',
    );

    // Leaving the stats is a natural break for an interstitial.
    expect(ads.actions, isEmpty);
    await tester.tap(find.text('Home'));
    await pumpFrames(tester, 12);
    expect(ads.actions, ['stats_leave']);

    await unmount(tester);
  });

  testWidgets('settings: currency, payday, evening reminder', (tester) async {
    final notifications = RecordingNotifications();
    final services = await createServices(tester, notifications: notifications);
    await seedEntries(tester, services, [
      _spend(Dates.addDays(Dates.today(), -1), 1250),
    ]);
    await saveProfile(
      tester,
      services,
      const BudgetProfile(currency: 'USD', budget: 250050),
    );
    final container = await launchApp(tester, services);
    await tester.tap(find.text('Settings'));
    await pumpFrames(tester, 16);
    expect(find.text('🇺🇸 USD'), findsOneWidget);

    // Rupiah: amounts keep their face value, without decimals.
    await tap(tester, find.text('Currency'), 16);
    await tap(tester, find.text('IDR'), 20);
    expect(container.read(profileProvider).currency, 'IDR');
    expect(container.read(profileProvider).budget, 2501);
    expect(container.read(allEntriesProvider).single.amount, 13);
    expect(find.text('🇮🇩 IDR'), findsOneWidget);
    expect(await eventProps(tester, services, 'currency_changed'), [
      {'currency': 'IDR'},
    ]);

    // Payday on the 15th.
    await tap(tester, find.text('Month starts on'), 16);
    await tap(tester, find.text('15'));
    final payday = BudgetPeriod.of(Dates.today(), 15);
    final f = DateFormat.MMMd('en');
    final range = '${f.format(payday.start)} – ${f.format(payday.end)}';
    expect(find.text('This month: $range'), findsOneWidget);
    await tap(tester, find.text('Save'), 16);
    expect(container.read(profileProvider).startDay, 15);
    expect(container.read(currentPeriodProvider), payday);
    expect(find.text('Day 15'), findsOneWidget);

    // The evening reminder.
    expect(await pending(tester, services), isEmpty);
    await tap(tester, find.text('Evening reminder'), 12);
    expect(container.read(profileProvider).reminderOn, isTrue);
    expect(find.text('Reminder time'), findsOneWidget);
    await pumpFrames(tester, 8);
    final plan = planReminders(
      profile: container.read(profileProvider),
      now: DateTime.now(),
      loggedToday: false,
    );
    expect(notifications.scheduled.values.toList()..sort(), plan);
    // Logging something today drops today's reminder.
    await tester.tap(find.text('Home'));
    await pumpFrames(tester, 12);
    await tap(tester, find.text('Add expense'), 16);
    await typeAmount(tester, '25000');
    await tap(tester, find.text('Save'), 20);
    expect(container.read(allEntriesProvider).first.amount, 25000);
    await pumpFrames(tester, 8);
    expect(
      notifications.scheduled.values.toList()..sort(),
      planReminders(
        profile: container.read(profileProvider),
        now: DateTime.now(),
        loggedToday: true,
      ),
    );

    await unmount(tester);
  });

  testWidgets('demo data on a small phone, large text, German: no overflow', (
    tester,
  ) async {
    final services = await createServices(tester);
    await tester.runAsync(() async {
      await seedBudgetDemo(services);
      await services.kv.set('settings_locale', 'de');
      await services.purchases.debugSetPremium(true);
    });
    tester.platformDispatcher.textScaleFactorTestValue = 1.3;
    addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
    final container = await launchApp(tester, services);
    tester.view.physicalSize = const Size(1080, 1920); // 360 × 640
    await pumpFrames(tester, 6);
    // Six months of entries, comfortably under budget.
    expect(container.read(allEntriesProvider).length, greaterThan(300));
    expect(container.read(budgetStatusProvider).over, isFalse);
    expect(container.read(customCategoriesProvider), hasLength(2));

    final scrollable = find.byWidgetPredicate(
      (w) => w is Scrollable && w.axisDirection == AxisDirection.down,
    );
    Future<void> scrollThrough() async {
      for (var i = 0; i < 8; i++) {
        await tester.drag(scrollable.first, const Offset(0, -500));
        await pumpFrames(tester, 3);
      }
    }

    Future<void> scrollBack() async {
      await tester.drag(scrollable.first, const Offset(0, 6000));
      await pumpFrames(tester, 6);
    }

    await scrollThrough();
    await scrollBack();
    for (final tab in ['Statistik', 'Kategorien', 'Optionen']) {
      await tester.tap(find.text(tab).last);
      await pumpFrames(tester, 16);
      await scrollThrough();
      await scrollBack();
    }
    // A category sheet with its limit, the payday and currency sheets.
    await tester.tap(find.text('Kategorien').last);
    await pumpFrames(tester, 12);
    await tap(tester, find.text('Kaffee'), 16);
    expect(find.text('Monatslimit'), findsOneWidget);
    await tester.tapAt(const Offset(180, 20));
    await pumpFrames(tester, 12);
    await tester.tap(find.text('Optionen').last);
    await pumpFrames(tester, 12);
    await tap(tester, find.text('Monat beginnt am'), 16);
    expect(find.text('Dein Monat beginnt am…'), findsOneWidget);
    await tester.tapAt(const Offset(180, 20));
    await pumpFrames(tester, 12);
    // The add screen, with the keypad.
    await tester.tap(find.text('Start').last);
    await pumpFrames(tester, 12);
    await tap(tester, find.text('Ausgabe erfassen'), 16);
    expect(find.text('Neue Ausgabe'), findsOneWidget);
    await typeAmount(tester, '1234,5');
    expect(find.textContaining('1.234,5', findRichText: true), findsOneWidget);
    await scrollThrough();
    // Closing with an amount typed asks first.
    await tap(tester, find.byTooltip('Schließen'), 16);
    expect(find.text('Diese Ausgabe verwerfen?'), findsOneWidget);
    await tap(tester, find.text('Verwerfen'), 16);
    // An entry being edited.
    await tap(tester, find.byType(EntryTile).first, 16);
    expect(find.text('Eintrag bearbeiten'), findsOneWidget);

    await unmount(tester);
  });
}
