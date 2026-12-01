// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get appTitle => 'Thrift';

  @override
  String get navHome => 'Home';

  @override
  String get navStats => 'Stats';

  @override
  String get navCategories => 'Categories';

  @override
  String get navSettings => 'Settings';

  @override
  String get homeOverline => 'This month';

  @override
  String get spent => 'Spent';

  @override
  String ofBudget(String amount) {
    return 'of $amount';
  }

  @override
  String ofIncome(String amount) {
    return 'of $amount income';
  }

  @override
  String get left => 'Left';

  @override
  String perDayHint(String amount, int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: '$amount a day for the next $days days',
      one: '$amount left for today',
    );
    return '$_temp0';
  }

  @override
  String overBudget(String amount) {
    return '$amount over budget';
  }

  @override
  String overIncome(String amount) {
    return '$amount over this month\'s income';
  }

  @override
  String get overBudgetHint => 'Try to keep the rest of the month light.';

  @override
  String get fromIncome => 'Counting down from this month\'s income';

  @override
  String get budgetFallback =>
      'No income logged this month: counting down from your budget';

  @override
  String get noBudgetTitle => 'No budget yet';

  @override
  String get noBudgetBody =>
      'Set a monthly budget to see what\'s left each day.';

  @override
  String get setBudget => 'Set budget';

  @override
  String get noIncomeTitle => 'No income this month yet';

  @override
  String get noIncomeBody =>
      'Add this month\'s income to see what\'s left each day.';

  @override
  String get addIncome => 'Add income';

  @override
  String dayOfPeriod(int day, int days) {
    return 'Day $day of $days';
  }

  @override
  String get spentToday => 'Spent today';

  @override
  String get spentThisWeek => 'This week';

  @override
  String get incomeMinusSpent => 'Income − spent';

  @override
  String get incomeThisMonth => 'Income';

  @override
  String get averagePerDay => 'Average per day';

  @override
  String get transactions => 'Transactions';

  @override
  String get today => 'Today';

  @override
  String get yesterday => 'Yesterday';

  @override
  String get emptyTitle => 'Nothing logged yet';

  @override
  String get emptyBody => 'Add your first expense: amount, category, save.';

  @override
  String get addExpense => 'Add expense';

  @override
  String get emptyPeriodBody => 'Nothing logged this month yet.';

  @override
  String get newExpense => 'New expense';

  @override
  String get newIncome => 'New income';

  @override
  String get editEntry => 'Edit entry';

  @override
  String get expense => 'Expense';

  @override
  String get income => 'Income';

  @override
  String get noteHint => 'Add a note';

  @override
  String get deleteEntry => 'Delete entry';

  @override
  String get deleteEntryTitle => 'Delete this entry?';

  @override
  String get deleteEntryBody => 'It will no longer count toward your totals.';

  @override
  String get entryDeleted => 'Entry deleted';

  @override
  String get entryUpdated => 'Entry updated';

  @override
  String entryAdded(String category, String amount) {
    return '$category · $amount added';
  }

  @override
  String get undo => 'Undo';

  @override
  String get keypadBackspace => 'Delete digit';

  @override
  String get pickDay => 'Change day';

  @override
  String get addCategory => 'New';

  @override
  String get discardExpenseTitle => 'Discard this expense?';

  @override
  String get discardIncomeTitle => 'Discard this income?';

  @override
  String get discardChangesTitle => 'Discard your changes?';

  @override
  String get discardBody => 'What you entered won\'t be saved.';

  @override
  String get discard => 'Discard';

  @override
  String get keepEditing => 'Keep editing';

  @override
  String get statsTitle => 'Stats';

  @override
  String get previousPeriod => 'Previous month';

  @override
  String get nextPeriod => 'Next month';

  @override
  String compareLess(String percent) {
    return '$percent less than last month';
  }

  @override
  String compareMore(String percent) {
    return '$percent more than last month';
  }

  @override
  String get compareSame => 'About the same as last month';

  @override
  String get compareSameDays => 'Compared with the same days last month';

  @override
  String get compareNone => 'Nothing to compare with yet';

  @override
  String get statBiggest => 'Biggest category';

  @override
  String get statExpenses => 'Expenses';

  @override
  String get byCategory => 'By category';

  @override
  String get byCategoryEmpty => 'No spending this month.';

  @override
  String get lastMonths => 'Last 6 months';

  @override
  String get chartLegend => 'Dashed line: your monthly budget';

  @override
  String get emptyStatsTitle => 'No numbers yet';

  @override
  String get emptyStatsBody =>
      'Your spending by category and month shows up here once you log a few expenses.';

  @override
  String get statsEmptyCurrentTitle => 'Nothing logged this month yet';

  @override
  String get statsEmptyCurrentBody =>
      'This month\'s numbers show up here as you add expenses.';

  @override
  String get statsEmptyPastTitle => 'Nothing logged that month';

  @override
  String get statsEmptyPastBody => 'Use the arrows to see other months.';

  @override
  String ofLimit(String spent, String limit) {
    return '$spent of $limit';
  }

  @override
  String overLimit(String amount) {
    return '$amount over the limit';
  }

  @override
  String get categoriesTitle => 'Categories';

  @override
  String categorySpent(String amount) {
    return '$amount this month';
  }

  @override
  String get nothingSpent => 'Nothing this month';

  @override
  String get newCategory => 'New category';

  @override
  String get editCategory => 'Edit category';

  @override
  String get categoryNameHint => 'Category name';

  @override
  String get createCategory => 'Create category';

  @override
  String get yourCategories => 'Your categories';

  @override
  String get builtInCategories => 'Built-in';

  @override
  String get noCustomCategories =>
      'Make categories of your own: gym, pets, kids…';

  @override
  String freeCategoriesLeft(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count free custom categories left',
      one: '1 free custom category left',
      zero: 'No free custom categories left',
    );
    return '$_temp0';
  }

  @override
  String deleteCategoryTitle(String name) {
    return 'Delete “$name”?';
  }

  @override
  String get deleteCategoryBody => 'Its expenses stay and count as Other.';

  @override
  String get deleteCategory => 'Delete category';

  @override
  String get categoryDeleted => 'Category deleted';

  @override
  String categoryCreated(String name) {
    return '“$name” added';
  }

  @override
  String get monthlyLimit => 'Monthly limit';

  @override
  String get monthlyLimitSub => 'See when a category runs over';

  @override
  String get noLimit => 'None';

  @override
  String limitTitle(String category) {
    return '$category: monthly limit';
  }

  @override
  String get removeLimit => 'No limit';

  @override
  String get color => 'Color';

  @override
  String get icon => 'Icon';

  @override
  String get catFood => 'Eating out';

  @override
  String get catGroceries => 'Groceries';

  @override
  String get catTransport => 'Transport';

  @override
  String get catHome => 'Home & rent';

  @override
  String get catBills => 'Bills';

  @override
  String get catShopping => 'Shopping';

  @override
  String get catHealth => 'Health';

  @override
  String get catFun => 'Fun';

  @override
  String get catCoffee => 'Coffee';

  @override
  String get catOther => 'Other';

  @override
  String get budgetSection => 'Budget';

  @override
  String get currency => 'Currency';

  @override
  String get currencyNote =>
      'Amounts keep their numbers when you switch: nothing is converted.';

  @override
  String get monthlyBudget => 'Monthly budget';

  @override
  String get monthlyBudgetSub => 'What you plan to spend in a month';

  @override
  String get monthlyBudgetFallbackSub => 'Used in months without income';

  @override
  String get budgetSheetHint =>
      'Everything you plan to spend in a month, rent and bills included.';

  @override
  String get removeBudget => 'No budget';

  @override
  String get none => 'None';

  @override
  String get startDay => 'Month starts on';

  @override
  String get startDaySub => 'Your payday, for example';

  @override
  String startDayValue(int day) {
    return 'Day $day';
  }

  @override
  String get startDayTitle => 'Your month starts on…';

  @override
  String startDayPreview(String range) {
    return 'This month: $range';
  }

  @override
  String get incomeBased => 'Count down from income';

  @override
  String get incomeBasedSub => '“Left” is this month\'s income minus spending';

  @override
  String get reminder => 'Evening reminder';

  @override
  String reminderSub(String time) {
    return 'Every day at $time';
  }

  @override
  String get reminderTime => 'Reminder time';

  @override
  String get reminderBlocked => 'Notifications are blocked for this app';

  @override
  String get reminderNeedsPermission =>
      'The reminder needs notifications. Allow them when your phone asks.';

  @override
  String get notificationsOffTitle => 'Notifications are off';

  @override
  String notificationsOffAndroid(String app) {
    return 'Your phone won\'t ask again. To get the reminder, allow notifications in Settings › Apps › $app › Notifications.';
  }

  @override
  String notificationsOffIos(String app) {
    return 'Your phone won\'t ask again. To get the reminder, allow notifications in Settings › $app › Notifications.';
  }

  @override
  String get reminderTitle => 'Anything spent today? 🐷';

  @override
  String get reminderBody1 => 'Log today\'s expenses in a few taps.';

  @override
  String get reminderBody2 => 'A quick update keeps your month on track.';

  @override
  String get reminderBody3 =>
      'Coffee, lunch, groceries? Add them while you remember.';

  @override
  String get unlock => 'Unlock';

  @override
  String get onboarding1Title => 'Know where your money goes';

  @override
  String get onboarding1Body =>
      'Log what you spend in seconds and see your whole month at a glance.';

  @override
  String get onboarding2Title => 'Three taps, done';

  @override
  String get onboarding2Body =>
      'Type the amount, pick a category, save. Today\'s date is already filled in.';

  @override
  String get onboarding3Title => 'A budget that keeps up';

  @override
  String get onboarding3Body =>
      'Set a monthly budget and your payday: Thrift shows what you can still spend each day.';

  @override
  String get paywallF1 => 'Unlimited custom categories';

  @override
  String get paywallF2 => 'Monthly limits per category';

  @override
  String get paywallF3 => 'No ads';

  @override
  String get paywallF4 => 'Support an independent developer';
}
