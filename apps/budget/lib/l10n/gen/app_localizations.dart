import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

import 'app_localizations_de.dart';
import 'app_localizations_en.dart';
import 'app_localizations_es.dart';
import 'app_localizations_fr.dart';
import 'app_localizations_id.dart';
import 'app_localizations_pt.dart';
import 'app_localizations_tr.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of AppLocalizations
/// returned by `AppLocalizations.of(context)`.
///
/// Applications need to include `AppLocalizations.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'gen/app_localizations.dart';
///
/// return MaterialApp(
///   localizationsDelegates: AppLocalizations.localizationsDelegates,
///   supportedLocales: AppLocalizations.supportedLocales,
///   home: MyApplicationHome(),
/// );
/// ```
///
/// ## Update pubspec.yaml
///
/// Please make sure to update your pubspec.yaml to include the following
/// packages:
///
/// ```yaml
/// dependencies:
///   # Internationalization support.
///   flutter_localizations:
///     sdk: flutter
///   intl: any # Use the pinned version from flutter_localizations
///
///   # Rest of dependencies
/// ```
///
/// ## iOS Applications
///
/// iOS applications define key application metadata, including supported
/// locales, in an Info.plist file that is built into the application bundle.
/// To configure the locales supported by your app, you’ll need to edit this
/// file.
///
/// First, open your project’s ios/Runner.xcworkspace Xcode workspace file.
/// Then, in the Project Navigator, open the Info.plist file under the Runner
/// project’s Runner folder.
///
/// Next, select the Information Property List item, select Add Item from the
/// Editor menu, then select Localizations from the pop-up menu.
///
/// Select and expand the newly-created Localizations item then, for each
/// locale your application supports, add a new item and select the locale
/// you wish to add from the pop-up menu in the Value field. This list should
/// be consistent with the languages listed in the AppLocalizations.supportedLocales
/// property.
abstract class AppLocalizations {
  AppLocalizations(String locale)
    : localeName = intl.Intl.canonicalizedLocale(locale.toString());

  final String localeName;

  static AppLocalizations of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations)!;
  }

  static const LocalizationsDelegate<AppLocalizations> delegate =
      _AppLocalizationsDelegate();

  /// A list of this localizations delegate along with the default localizations
  /// delegates.
  ///
  /// Returns a list of localizations delegates containing this delegate along with
  /// GlobalMaterialLocalizations.delegate, GlobalCupertinoLocalizations.delegate,
  /// and GlobalWidgetsLocalizations.delegate.
  ///
  /// Additional delegates can be added by appending to this list in
  /// MaterialApp. This list does not have to be used at all if a custom list
  /// of delegates is preferred or required.
  static const List<LocalizationsDelegate<dynamic>> localizationsDelegates =
      <LocalizationsDelegate<dynamic>>[
        delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
      ];

  /// A list of this localizations delegate's supported locales.
  static const List<Locale> supportedLocales = <Locale>[
    Locale('de'),
    Locale('en'),
    Locale('es'),
    Locale('fr'),
    Locale('id'),
    Locale('pt'),
    Locale('tr'),
  ];

  /// No description provided for @appTitle.
  ///
  /// In en, this message translates to:
  /// **'Thrift'**
  String get appTitle;

  /// No description provided for @navHome.
  ///
  /// In en, this message translates to:
  /// **'Home'**
  String get navHome;

  /// No description provided for @navStats.
  ///
  /// In en, this message translates to:
  /// **'Stats'**
  String get navStats;

  /// No description provided for @navCategories.
  ///
  /// In en, this message translates to:
  /// **'Categories'**
  String get navCategories;

  /// No description provided for @navSettings.
  ///
  /// In en, this message translates to:
  /// **'Settings'**
  String get navSettings;

  /// No description provided for @homeOverline.
  ///
  /// In en, this message translates to:
  /// **'This month'**
  String get homeOverline;

  /// No description provided for @spent.
  ///
  /// In en, this message translates to:
  /// **'Spent'**
  String get spent;

  /// No description provided for @ofBudget.
  ///
  /// In en, this message translates to:
  /// **'of {amount}'**
  String ofBudget(String amount);

  /// No description provided for @ofIncome.
  ///
  /// In en, this message translates to:
  /// **'of {amount} income'**
  String ofIncome(String amount);

  /// No description provided for @left.
  ///
  /// In en, this message translates to:
  /// **'Left'**
  String get left;

  /// No description provided for @perDayHint.
  ///
  /// In en, this message translates to:
  /// **'{days, plural, =1{{amount} left for today} other{{amount} a day for the next {days} days}}'**
  String perDayHint(String amount, int days);

  /// No description provided for @overBudget.
  ///
  /// In en, this message translates to:
  /// **'{amount} over budget'**
  String overBudget(String amount);

  /// No description provided for @overIncome.
  ///
  /// In en, this message translates to:
  /// **'{amount} over this month\'s income'**
  String overIncome(String amount);

  /// No description provided for @overBudgetHint.
  ///
  /// In en, this message translates to:
  /// **'Try to keep the rest of the month light.'**
  String get overBudgetHint;

  /// No description provided for @fromIncome.
  ///
  /// In en, this message translates to:
  /// **'Counting down from this month\'s income'**
  String get fromIncome;

  /// No description provided for @budgetFallback.
  ///
  /// In en, this message translates to:
  /// **'No income logged this month: counting down from your budget'**
  String get budgetFallback;

  /// No description provided for @noBudgetTitle.
  ///
  /// In en, this message translates to:
  /// **'No budget yet'**
  String get noBudgetTitle;

  /// No description provided for @noBudgetBody.
  ///
  /// In en, this message translates to:
  /// **'Set a monthly budget to see what\'s left each day.'**
  String get noBudgetBody;

  /// No description provided for @setBudget.
  ///
  /// In en, this message translates to:
  /// **'Set budget'**
  String get setBudget;

  /// No description provided for @noIncomeTitle.
  ///
  /// In en, this message translates to:
  /// **'No income this month yet'**
  String get noIncomeTitle;

  /// No description provided for @noIncomeBody.
  ///
  /// In en, this message translates to:
  /// **'Add this month\'s income to see what\'s left each day.'**
  String get noIncomeBody;

  /// No description provided for @addIncome.
  ///
  /// In en, this message translates to:
  /// **'Add income'**
  String get addIncome;

  /// No description provided for @dayOfPeriod.
  ///
  /// In en, this message translates to:
  /// **'Day {day} of {days}'**
  String dayOfPeriod(int day, int days);

  /// No description provided for @spentToday.
  ///
  /// In en, this message translates to:
  /// **'Spent today'**
  String get spentToday;

  /// No description provided for @spentThisWeek.
  ///
  /// In en, this message translates to:
  /// **'This week'**
  String get spentThisWeek;

  /// No description provided for @incomeMinusSpent.
  ///
  /// In en, this message translates to:
  /// **'Income − spent'**
  String get incomeMinusSpent;

  /// No description provided for @incomeThisMonth.
  ///
  /// In en, this message translates to:
  /// **'Income'**
  String get incomeThisMonth;

  /// No description provided for @averagePerDay.
  ///
  /// In en, this message translates to:
  /// **'Average per day'**
  String get averagePerDay;

  /// No description provided for @transactions.
  ///
  /// In en, this message translates to:
  /// **'Transactions'**
  String get transactions;

  /// No description provided for @today.
  ///
  /// In en, this message translates to:
  /// **'Today'**
  String get today;

  /// No description provided for @yesterday.
  ///
  /// In en, this message translates to:
  /// **'Yesterday'**
  String get yesterday;

  /// No description provided for @emptyTitle.
  ///
  /// In en, this message translates to:
  /// **'Nothing logged yet'**
  String get emptyTitle;

  /// No description provided for @emptyBody.
  ///
  /// In en, this message translates to:
  /// **'Add your first expense: amount, category, save.'**
  String get emptyBody;

  /// No description provided for @addExpense.
  ///
  /// In en, this message translates to:
  /// **'Add expense'**
  String get addExpense;

  /// No description provided for @emptyPeriodBody.
  ///
  /// In en, this message translates to:
  /// **'Nothing logged this month yet.'**
  String get emptyPeriodBody;

  /// No description provided for @newExpense.
  ///
  /// In en, this message translates to:
  /// **'New expense'**
  String get newExpense;

  /// No description provided for @newIncome.
  ///
  /// In en, this message translates to:
  /// **'New income'**
  String get newIncome;

  /// No description provided for @editEntry.
  ///
  /// In en, this message translates to:
  /// **'Edit entry'**
  String get editEntry;

  /// No description provided for @expense.
  ///
  /// In en, this message translates to:
  /// **'Expense'**
  String get expense;

  /// No description provided for @income.
  ///
  /// In en, this message translates to:
  /// **'Income'**
  String get income;

  /// No description provided for @noteHint.
  ///
  /// In en, this message translates to:
  /// **'Add a note'**
  String get noteHint;

  /// No description provided for @deleteEntry.
  ///
  /// In en, this message translates to:
  /// **'Delete entry'**
  String get deleteEntry;

  /// No description provided for @deleteEntryTitle.
  ///
  /// In en, this message translates to:
  /// **'Delete this entry?'**
  String get deleteEntryTitle;

  /// No description provided for @deleteEntryBody.
  ///
  /// In en, this message translates to:
  /// **'It will no longer count toward your totals.'**
  String get deleteEntryBody;

  /// No description provided for @entryDeleted.
  ///
  /// In en, this message translates to:
  /// **'Entry deleted'**
  String get entryDeleted;

  /// No description provided for @entryUpdated.
  ///
  /// In en, this message translates to:
  /// **'Entry updated'**
  String get entryUpdated;

  /// No description provided for @entryAdded.
  ///
  /// In en, this message translates to:
  /// **'{category} · {amount} added'**
  String entryAdded(String category, String amount);

  /// No description provided for @undo.
  ///
  /// In en, this message translates to:
  /// **'Undo'**
  String get undo;

  /// No description provided for @keypadBackspace.
  ///
  /// In en, this message translates to:
  /// **'Delete digit'**
  String get keypadBackspace;

  /// No description provided for @pickDay.
  ///
  /// In en, this message translates to:
  /// **'Change day'**
  String get pickDay;

  /// No description provided for @addCategory.
  ///
  /// In en, this message translates to:
  /// **'New'**
  String get addCategory;

  /// No description provided for @discardExpenseTitle.
  ///
  /// In en, this message translates to:
  /// **'Discard this expense?'**
  String get discardExpenseTitle;

  /// No description provided for @discardIncomeTitle.
  ///
  /// In en, this message translates to:
  /// **'Discard this income?'**
  String get discardIncomeTitle;

  /// No description provided for @discardChangesTitle.
  ///
  /// In en, this message translates to:
  /// **'Discard your changes?'**
  String get discardChangesTitle;

  /// No description provided for @discardBody.
  ///
  /// In en, this message translates to:
  /// **'What you entered won\'t be saved.'**
  String get discardBody;

  /// No description provided for @discard.
  ///
  /// In en, this message translates to:
  /// **'Discard'**
  String get discard;

  /// No description provided for @keepEditing.
  ///
  /// In en, this message translates to:
  /// **'Keep editing'**
  String get keepEditing;

  /// No description provided for @statsTitle.
  ///
  /// In en, this message translates to:
  /// **'Stats'**
  String get statsTitle;

  /// No description provided for @previousPeriod.
  ///
  /// In en, this message translates to:
  /// **'Previous month'**
  String get previousPeriod;

  /// No description provided for @nextPeriod.
  ///
  /// In en, this message translates to:
  /// **'Next month'**
  String get nextPeriod;

  /// No description provided for @compareLess.
  ///
  /// In en, this message translates to:
  /// **'{percent} less than last month'**
  String compareLess(String percent);

  /// No description provided for @compareMore.
  ///
  /// In en, this message translates to:
  /// **'{percent} more than last month'**
  String compareMore(String percent);

  /// No description provided for @compareSame.
  ///
  /// In en, this message translates to:
  /// **'About the same as last month'**
  String get compareSame;

  /// No description provided for @compareSameDays.
  ///
  /// In en, this message translates to:
  /// **'Compared with the same days last month'**
  String get compareSameDays;

  /// No description provided for @compareNone.
  ///
  /// In en, this message translates to:
  /// **'Nothing to compare with yet'**
  String get compareNone;

  /// No description provided for @statBiggest.
  ///
  /// In en, this message translates to:
  /// **'Biggest category'**
  String get statBiggest;

  /// No description provided for @statExpenses.
  ///
  /// In en, this message translates to:
  /// **'Expenses'**
  String get statExpenses;

  /// No description provided for @byCategory.
  ///
  /// In en, this message translates to:
  /// **'By category'**
  String get byCategory;

  /// No description provided for @byCategoryEmpty.
  ///
  /// In en, this message translates to:
  /// **'No spending this month.'**
  String get byCategoryEmpty;

  /// No description provided for @lastMonths.
  ///
  /// In en, this message translates to:
  /// **'Last 6 months'**
  String get lastMonths;

  /// No description provided for @chartLegend.
  ///
  /// In en, this message translates to:
  /// **'Dashed line: your monthly budget'**
  String get chartLegend;

  /// No description provided for @emptyStatsTitle.
  ///
  /// In en, this message translates to:
  /// **'No numbers yet'**
  String get emptyStatsTitle;

  /// No description provided for @emptyStatsBody.
  ///
  /// In en, this message translates to:
  /// **'Your spending by category and month shows up here once you log a few expenses.'**
  String get emptyStatsBody;

  /// No description provided for @statsEmptyCurrentTitle.
  ///
  /// In en, this message translates to:
  /// **'Nothing logged this month yet'**
  String get statsEmptyCurrentTitle;

  /// No description provided for @statsEmptyCurrentBody.
  ///
  /// In en, this message translates to:
  /// **'This month\'s numbers show up here as you add expenses.'**
  String get statsEmptyCurrentBody;

  /// No description provided for @statsEmptyPastTitle.
  ///
  /// In en, this message translates to:
  /// **'Nothing logged that month'**
  String get statsEmptyPastTitle;

  /// No description provided for @statsEmptyPastBody.
  ///
  /// In en, this message translates to:
  /// **'Use the arrows to see other months.'**
  String get statsEmptyPastBody;

  /// No description provided for @ofLimit.
  ///
  /// In en, this message translates to:
  /// **'{spent} of {limit}'**
  String ofLimit(String spent, String limit);

  /// No description provided for @overLimit.
  ///
  /// In en, this message translates to:
  /// **'{amount} over the limit'**
  String overLimit(String amount);

  /// No description provided for @categoriesTitle.
  ///
  /// In en, this message translates to:
  /// **'Categories'**
  String get categoriesTitle;

  /// No description provided for @categorySpent.
  ///
  /// In en, this message translates to:
  /// **'{amount} this month'**
  String categorySpent(String amount);

  /// No description provided for @nothingSpent.
  ///
  /// In en, this message translates to:
  /// **'Nothing this month'**
  String get nothingSpent;

  /// No description provided for @newCategory.
  ///
  /// In en, this message translates to:
  /// **'New category'**
  String get newCategory;

  /// No description provided for @editCategory.
  ///
  /// In en, this message translates to:
  /// **'Edit category'**
  String get editCategory;

  /// No description provided for @categoryNameHint.
  ///
  /// In en, this message translates to:
  /// **'Category name'**
  String get categoryNameHint;

  /// No description provided for @createCategory.
  ///
  /// In en, this message translates to:
  /// **'Create category'**
  String get createCategory;

  /// No description provided for @yourCategories.
  ///
  /// In en, this message translates to:
  /// **'Your categories'**
  String get yourCategories;

  /// No description provided for @builtInCategories.
  ///
  /// In en, this message translates to:
  /// **'Built-in'**
  String get builtInCategories;

  /// No description provided for @noCustomCategories.
  ///
  /// In en, this message translates to:
  /// **'Make categories of your own: gym, pets, kids…'**
  String get noCustomCategories;

  /// No description provided for @freeCategoriesLeft.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =0{No free custom categories left} =1{1 free custom category left} other{{count} free custom categories left}}'**
  String freeCategoriesLeft(int count);

  /// No description provided for @deleteCategoryTitle.
  ///
  /// In en, this message translates to:
  /// **'Delete “{name}”?'**
  String deleteCategoryTitle(String name);

  /// No description provided for @deleteCategoryBody.
  ///
  /// In en, this message translates to:
  /// **'Its expenses stay and count as Other.'**
  String get deleteCategoryBody;

  /// No description provided for @deleteCategory.
  ///
  /// In en, this message translates to:
  /// **'Delete category'**
  String get deleteCategory;

  /// No description provided for @categoryDeleted.
  ///
  /// In en, this message translates to:
  /// **'Category deleted'**
  String get categoryDeleted;

  /// No description provided for @categoryCreated.
  ///
  /// In en, this message translates to:
  /// **'“{name}” added'**
  String categoryCreated(String name);

  /// No description provided for @monthlyLimit.
  ///
  /// In en, this message translates to:
  /// **'Monthly limit'**
  String get monthlyLimit;

  /// No description provided for @monthlyLimitSub.
  ///
  /// In en, this message translates to:
  /// **'See when a category runs over'**
  String get monthlyLimitSub;

  /// No description provided for @noLimit.
  ///
  /// In en, this message translates to:
  /// **'None'**
  String get noLimit;

  /// No description provided for @limitTitle.
  ///
  /// In en, this message translates to:
  /// **'{category}: monthly limit'**
  String limitTitle(String category);

  /// No description provided for @removeLimit.
  ///
  /// In en, this message translates to:
  /// **'No limit'**
  String get removeLimit;

  /// No description provided for @color.
  ///
  /// In en, this message translates to:
  /// **'Color'**
  String get color;

  /// No description provided for @icon.
  ///
  /// In en, this message translates to:
  /// **'Icon'**
  String get icon;

  /// No description provided for @catFood.
  ///
  /// In en, this message translates to:
  /// **'Eating out'**
  String get catFood;

  /// No description provided for @catGroceries.
  ///
  /// In en, this message translates to:
  /// **'Groceries'**
  String get catGroceries;

  /// No description provided for @catTransport.
  ///
  /// In en, this message translates to:
  /// **'Transport'**
  String get catTransport;

  /// No description provided for @catHome.
  ///
  /// In en, this message translates to:
  /// **'Home & rent'**
  String get catHome;

  /// No description provided for @catBills.
  ///
  /// In en, this message translates to:
  /// **'Bills'**
  String get catBills;

  /// No description provided for @catShopping.
  ///
  /// In en, this message translates to:
  /// **'Shopping'**
  String get catShopping;

  /// No description provided for @catHealth.
  ///
  /// In en, this message translates to:
  /// **'Health'**
  String get catHealth;

  /// No description provided for @catFun.
  ///
  /// In en, this message translates to:
  /// **'Fun'**
  String get catFun;

  /// No description provided for @catCoffee.
  ///
  /// In en, this message translates to:
  /// **'Coffee'**
  String get catCoffee;

  /// No description provided for @catOther.
  ///
  /// In en, this message translates to:
  /// **'Other'**
  String get catOther;

  /// No description provided for @budgetSection.
  ///
  /// In en, this message translates to:
  /// **'Budget'**
  String get budgetSection;

  /// No description provided for @currency.
  ///
  /// In en, this message translates to:
  /// **'Currency'**
  String get currency;

  /// No description provided for @currencyNote.
  ///
  /// In en, this message translates to:
  /// **'Amounts keep their numbers when you switch: nothing is converted.'**
  String get currencyNote;

  /// No description provided for @monthlyBudget.
  ///
  /// In en, this message translates to:
  /// **'Monthly budget'**
  String get monthlyBudget;

  /// No description provided for @monthlyBudgetSub.
  ///
  /// In en, this message translates to:
  /// **'What you plan to spend in a month'**
  String get monthlyBudgetSub;

  /// No description provided for @monthlyBudgetFallbackSub.
  ///
  /// In en, this message translates to:
  /// **'Used in months without income'**
  String get monthlyBudgetFallbackSub;

  /// No description provided for @budgetSheetHint.
  ///
  /// In en, this message translates to:
  /// **'Everything you plan to spend in a month, rent and bills included.'**
  String get budgetSheetHint;

  /// No description provided for @removeBudget.
  ///
  /// In en, this message translates to:
  /// **'No budget'**
  String get removeBudget;

  /// No description provided for @none.
  ///
  /// In en, this message translates to:
  /// **'None'**
  String get none;

  /// No description provided for @startDay.
  ///
  /// In en, this message translates to:
  /// **'Month starts on'**
  String get startDay;

  /// No description provided for @startDaySub.
  ///
  /// In en, this message translates to:
  /// **'Your payday, for example'**
  String get startDaySub;

  /// No description provided for @startDayValue.
  ///
  /// In en, this message translates to:
  /// **'Day {day}'**
  String startDayValue(int day);

  /// No description provided for @startDayTitle.
  ///
  /// In en, this message translates to:
  /// **'Your month starts on…'**
  String get startDayTitle;

  /// No description provided for @startDayPreview.
  ///
  /// In en, this message translates to:
  /// **'This month: {range}'**
  String startDayPreview(String range);

  /// No description provided for @incomeBased.
  ///
  /// In en, this message translates to:
  /// **'Count down from income'**
  String get incomeBased;

  /// No description provided for @incomeBasedSub.
  ///
  /// In en, this message translates to:
  /// **'“Left” is this month\'s income minus spending'**
  String get incomeBasedSub;

  /// No description provided for @reminder.
  ///
  /// In en, this message translates to:
  /// **'Evening reminder'**
  String get reminder;

  /// No description provided for @reminderSub.
  ///
  /// In en, this message translates to:
  /// **'Every day at {time}'**
  String reminderSub(String time);

  /// No description provided for @reminderTime.
  ///
  /// In en, this message translates to:
  /// **'Reminder time'**
  String get reminderTime;

  /// No description provided for @reminderBlocked.
  ///
  /// In en, this message translates to:
  /// **'Notifications are blocked for this app'**
  String get reminderBlocked;

  /// No description provided for @reminderNeedsPermission.
  ///
  /// In en, this message translates to:
  /// **'The reminder needs notifications. Allow them when your phone asks.'**
  String get reminderNeedsPermission;

  /// No description provided for @notificationsOffTitle.
  ///
  /// In en, this message translates to:
  /// **'Notifications are off'**
  String get notificationsOffTitle;

  /// No description provided for @notificationsOffAndroid.
  ///
  /// In en, this message translates to:
  /// **'Your phone won\'t ask again. To get the reminder, allow notifications in Settings › Apps › {app} › Notifications.'**
  String notificationsOffAndroid(String app);

  /// No description provided for @notificationsOffIos.
  ///
  /// In en, this message translates to:
  /// **'Your phone won\'t ask again. To get the reminder, allow notifications in Settings › {app} › Notifications.'**
  String notificationsOffIos(String app);

  /// No description provided for @reminderTitle.
  ///
  /// In en, this message translates to:
  /// **'Anything spent today? 🐷'**
  String get reminderTitle;

  /// No description provided for @reminderBody1.
  ///
  /// In en, this message translates to:
  /// **'Log today\'s expenses in a few taps.'**
  String get reminderBody1;

  /// No description provided for @reminderBody2.
  ///
  /// In en, this message translates to:
  /// **'A quick update keeps your month on track.'**
  String get reminderBody2;

  /// No description provided for @reminderBody3.
  ///
  /// In en, this message translates to:
  /// **'Coffee, lunch, groceries? Add them while you remember.'**
  String get reminderBody3;

  /// No description provided for @unlock.
  ///
  /// In en, this message translates to:
  /// **'Unlock'**
  String get unlock;

  /// No description provided for @onboarding1Title.
  ///
  /// In en, this message translates to:
  /// **'Know where your money goes'**
  String get onboarding1Title;

  /// No description provided for @onboarding1Body.
  ///
  /// In en, this message translates to:
  /// **'Log what you spend in seconds and see your whole month at a glance.'**
  String get onboarding1Body;

  /// No description provided for @onboarding2Title.
  ///
  /// In en, this message translates to:
  /// **'Three taps, done'**
  String get onboarding2Title;

  /// No description provided for @onboarding2Body.
  ///
  /// In en, this message translates to:
  /// **'Type the amount, pick a category, save. Today\'s date is already filled in.'**
  String get onboarding2Body;

  /// No description provided for @onboarding3Title.
  ///
  /// In en, this message translates to:
  /// **'A budget that keeps up'**
  String get onboarding3Title;

  /// No description provided for @onboarding3Body.
  ///
  /// In en, this message translates to:
  /// **'Set a monthly budget and your payday: Thrift shows what you can still spend each day.'**
  String get onboarding3Body;

  /// No description provided for @paywallF1.
  ///
  /// In en, this message translates to:
  /// **'Unlimited custom categories'**
  String get paywallF1;

  /// No description provided for @paywallF2.
  ///
  /// In en, this message translates to:
  /// **'Monthly limits per category'**
  String get paywallF2;

  /// No description provided for @paywallF3.
  ///
  /// In en, this message translates to:
  /// **'No ads'**
  String get paywallF3;

  /// No description provided for @paywallF4.
  ///
  /// In en, this message translates to:
  /// **'Support an independent developer'**
  String get paywallF4;
}

class _AppLocalizationsDelegate
    extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();

  @override
  Future<AppLocalizations> load(Locale locale) {
    return SynchronousFuture<AppLocalizations>(lookupAppLocalizations(locale));
  }

  @override
  bool isSupported(Locale locale) => <String>[
    'de',
    'en',
    'es',
    'fr',
    'id',
    'pt',
    'tr',
  ].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'de':
      return AppLocalizationsDe();
    case 'en':
      return AppLocalizationsEn();
    case 'es':
      return AppLocalizationsEs();
    case 'fr':
      return AppLocalizationsFr();
    case 'id':
      return AppLocalizationsId();
    case 'pt':
      return AppLocalizationsPt();
    case 'tr':
      return AppLocalizationsTr();
  }

  throw FlutterError(
    'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.',
  );
}
