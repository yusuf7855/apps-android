import 'package:app_core/app_core.dart';
import 'package:budget_app/data/models.dart';
import 'package:budget_app/l10n/gen/app_localizations.dart';
import 'package:budget_app/state/providers.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'support.dart';

const _languages = ['en', 'tr', 'de', 'es', 'fr', 'pt', 'id'];

void main() {
  test('budget and income labels differ in every language', () {
    for (final lang in _languages) {
      final l10n = lookupAppLocalizations(Locale(lang));
      expect(l10n.ofIncome('X'), isNot(l10n.ofBudget('X')), reason: lang);
      expect(l10n.overIncome('X'), isNot(l10n.overBudget('X')), reason: lang);
      expect(
        l10n.monthlyBudgetFallbackSub,
        isNot(l10n.monthlyBudgetSub),
        reason: lang,
      );
    }
    // Turkish says "Gelir", never "Bütçe", for the income.
    final tr = lookupAppLocalizations(const Locale('tr'));
    expect(tr.ofIncome('₺999.999.999'), 'Gelir: ₺999.999.999');
    expect(tr.ofBudget('₺100'), 'Bütçe: ₺100');
  });

  test('the status knows what it counts down from', () {
    const p = BudgetProfile(budget: 10000, incomeBased: true);
    expect(countsFromIncome(p, 50000), isTrue);
    expect(countsFromIncome(p, 0), isFalse); // the budget stands in
    expect(countsFromIncome(p.copyWith(incomeBased: false), 50000), isFalse);
    final s = budgetStatus(
      base: budgetBase(p, 50000),
      spent: 0,
      daysLeft: 10,
      scale: 100,
      fromIncome: countsFromIncome(p, 50000),
    );
    expect((s.base, s.fromIncome), (50000, true));
  });

  testWidgets('counting down from income with no income yet: the budget '
      'stands in and says so', (tester) async {
    final services = await createServices(tester);
    await saveProfile(
      tester,
      services,
      const BudgetProfile(currency: 'USD', budget: 30000, incomeBased: true),
    );
    final container = await launchApp(tester, services);
    expect(container.read(budgetStatusProvider).fromIncome, isFalse);
    expect(find.text(r'of $300'), findsOneWidget);
    expect(
      find.text('No income logged this month: counting down from your budget'),
      findsOneWidget,
    );
    await unmount(tester);
  });

  testWidgets('counting down from income without income or budget: the card '
      'asks for this month\'s income', (tester) async {
    final services = await createServices(tester);
    await saveProfile(
      tester,
      services,
      const BudgetProfile(currency: 'USD', incomeBased: true),
    );
    final container = await launchApp(tester, services);
    expect(find.text('No income this month yet'), findsOneWidget);
    expect(find.text('No budget yet'), findsNothing);
    await tap(tester, find.text('Add income'), 16);
    expect(find.text('New income'), findsOneWidget);
    await typeAmount(tester, '2000');
    await tap(tester, find.text('Save'), 20);
    expect(container.read(budgetStatusProvider).base, 200000);
    expect(container.read(budgetStatusProvider).fromIncome, isTrue);
    await scrollToTop(tester);
    expect(find.text(r'of $2,000 income'), findsOneWidget);
    await unmount(tester);
  });

  testWidgets('income logged, counting down from the budget: Home shows '
      'the income and what is left of it', (tester) async {
    final services = await createServices(tester);
    final today = Dates.today();
    await saveProfile(
      tester,
      services,
      const BudgetProfile(currency: 'USD', budget: 50000),
    );
    await seedEntries(tester, services, [
      Entry(
        id: 'pay',
        amount: 200000,
        day: today,
        createdAt: today,
        kind: EntryKind.income,
      ),
      Entry(
        id: 'rent',
        amount: 120000,
        day: today,
        createdAt: today,
        categoryId: 'home',
      ),
    ]);
    final container = await launchApp(tester, services);
    expect(find.text('Income − spent'), findsOneWidget);
    expect(find.text(r'$800'), findsOneWidget);
    expect(find.text(r'$2,000'), findsOneWidget);
    // Counting down from income, the card says all that already.
    await saveProfile(
      tester,
      services,
      const BudgetProfile(currency: 'USD', budget: 50000, incomeBased: true),
    );
    await pumpFrames(tester, 6);
    expect(container.read(budgetStatusProvider).fromIncome, isTrue);
    expect(find.text('Income − spent'), findsNothing);
    await unmount(tester);
  });
}
