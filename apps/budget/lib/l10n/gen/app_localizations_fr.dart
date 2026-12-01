// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for French (`fr`).
class AppLocalizationsFr extends AppLocalizations {
  AppLocalizationsFr([String locale = 'fr']) : super(locale);

  @override
  String get appTitle => 'Thrift';

  @override
  String get navHome => 'Accueil';

  @override
  String get navStats => 'Stats';

  @override
  String get navCategories => 'Catégories';

  @override
  String get navSettings => 'Réglages';

  @override
  String get homeOverline => 'Ce mois-ci';

  @override
  String get spent => 'Dépensé';

  @override
  String ofBudget(String amount) {
    return 'sur $amount';
  }

  @override
  String ofIncome(String amount) {
    return 'sur $amount de revenus';
  }

  @override
  String get left => 'Reste';

  @override
  String perDayHint(String amount, int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: '$amount par jour pour les $days prochains jours',
      one: 'Il reste $amount pour aujourd\'hui',
    );
    return '$_temp0';
  }

  @override
  String overBudget(String amount) {
    return '$amount au-dessus du budget';
  }

  @override
  String overIncome(String amount) {
    return '$amount au-dessus des revenus du mois';
  }

  @override
  String get overBudgetHint => 'Essaie de rester léger le reste du mois.';

  @override
  String get fromIncome => 'Calculé à partir des revenus du mois';

  @override
  String get budgetFallback =>
      'Aucun revenu noté ce mois-ci : calculé à partir de ton budget';

  @override
  String get noBudgetTitle => 'Pas encore de budget';

  @override
  String get noBudgetBody =>
      'Fixe un budget mensuel pour voir ce qu\'il te reste chaque jour.';

  @override
  String get setBudget => 'Fixer un budget';

  @override
  String get noIncomeTitle => 'Pas encore de revenu ce mois-ci';

  @override
  String get noIncomeBody =>
      'Ajoute les revenus du mois pour voir ce qu\'il te reste chaque jour.';

  @override
  String get addIncome => 'Ajouter un revenu';

  @override
  String dayOfPeriod(int day, int days) {
    return 'Jour $day sur $days';
  }

  @override
  String get spentToday => 'Dépensé aujourd\'hui';

  @override
  String get spentThisWeek => 'Cette semaine';

  @override
  String get incomeMinusSpent => 'Revenus − dépenses';

  @override
  String get incomeThisMonth => 'Revenus';

  @override
  String get averagePerDay => 'Moyenne par jour';

  @override
  String get transactions => 'Opérations';

  @override
  String get today => 'Aujourd\'hui';

  @override
  String get yesterday => 'Hier';

  @override
  String get emptyTitle => 'Rien de noté pour l\'instant';

  @override
  String get emptyBody =>
      'Ajoute ta première dépense : montant, catégorie, enregistrer.';

  @override
  String get addExpense => 'Ajouter une dépense';

  @override
  String get emptyPeriodBody => 'Rien de noté ce mois-ci pour l\'instant.';

  @override
  String get newExpense => 'Nouvelle dépense';

  @override
  String get newIncome => 'Nouveau revenu';

  @override
  String get editEntry => 'Modifier l\'opération';

  @override
  String get expense => 'Dépense';

  @override
  String get income => 'Revenu';

  @override
  String get noteHint => 'Ajouter une note';

  @override
  String get deleteEntry => 'Supprimer l\'opération';

  @override
  String get deleteEntryTitle => 'Supprimer cette opération ?';

  @override
  String get deleteEntryBody => 'Elle ne comptera plus dans tes totaux.';

  @override
  String get entryDeleted => 'Opération supprimée';

  @override
  String get entryUpdated => 'Opération modifiée';

  @override
  String entryAdded(String category, String amount) {
    return '$category · $amount ajouté';
  }

  @override
  String get undo => 'Annuler';

  @override
  String get keypadBackspace => 'Effacer un chiffre';

  @override
  String get pickDay => 'Changer de jour';

  @override
  String get addCategory => 'Nouvelle';

  @override
  String get discardExpenseTitle => 'Abandonner cette dépense ?';

  @override
  String get discardIncomeTitle => 'Abandonner ce revenu ?';

  @override
  String get discardChangesTitle => 'Abandonner les modifications ?';

  @override
  String get discardBody => 'Ce que tu as saisi ne sera pas enregistré.';

  @override
  String get discard => 'Abandonner';

  @override
  String get keepEditing => 'Continuer la saisie';

  @override
  String get statsTitle => 'Statistiques';

  @override
  String get previousPeriod => 'Mois précédent';

  @override
  String get nextPeriod => 'Mois suivant';

  @override
  String compareLess(String percent) {
    return '$percent de moins que le mois dernier';
  }

  @override
  String compareMore(String percent) {
    return '$percent de plus que le mois dernier';
  }

  @override
  String get compareSame => 'À peu près comme le mois dernier';

  @override
  String get compareSameDays => 'Comparé aux mêmes jours du mois dernier';

  @override
  String get compareNone => 'Pas encore de mois à comparer';

  @override
  String get statBiggest => 'Plus grosse catégorie';

  @override
  String get statExpenses => 'Dépenses';

  @override
  String get byCategory => 'Par catégorie';

  @override
  String get byCategoryEmpty => 'Aucune dépense ce mois-ci.';

  @override
  String get lastMonths => '6 derniers mois';

  @override
  String get chartLegend => 'Pointillés : ton budget mensuel';

  @override
  String get emptyStatsTitle => 'Pas encore de chiffres';

  @override
  String get emptyStatsBody =>
      'Ajoute quelques dépenses pour voir ici tes catégories et tes mois.';

  @override
  String get statsEmptyCurrentTitle => 'Rien de noté ce mois-ci';

  @override
  String get statsEmptyCurrentBody =>
      'Les chiffres du mois apparaissent ici dès que tu ajoutes des dépenses.';

  @override
  String get statsEmptyPastTitle => 'Rien de noté ce mois-là';

  @override
  String get statsEmptyPastBody =>
      'Utilise les flèches pour voir d\'autres mois.';

  @override
  String ofLimit(String spent, String limit) {
    return '$spent sur $limit';
  }

  @override
  String overLimit(String amount) {
    return '$amount au-dessus de la limite';
  }

  @override
  String get categoriesTitle => 'Catégories';

  @override
  String categorySpent(String amount) {
    return '$amount ce mois-ci';
  }

  @override
  String get nothingSpent => 'Rien ce mois-ci';

  @override
  String get newCategory => 'Nouvelle catégorie';

  @override
  String get editCategory => 'Modifier la catégorie';

  @override
  String get categoryNameHint => 'Nom de la catégorie';

  @override
  String get createCategory => 'Créer la catégorie';

  @override
  String get yourCategories => 'Tes catégories';

  @override
  String get builtInCategories => 'Par défaut';

  @override
  String get noCustomCategories =>
      'Crée tes propres catégories : sport, animaux, enfants…';

  @override
  String freeCategoriesLeft(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Encore $count catégories perso gratuites',
      one: 'Encore 1 catégorie perso gratuite',
      zero: 'Plus de catégorie perso gratuite',
    );
    return '$_temp0';
  }

  @override
  String deleteCategoryTitle(String name) {
    return 'Supprimer « $name » ?';
  }

  @override
  String get deleteCategoryBody =>
      'Ses dépenses restent et comptent dans Autres.';

  @override
  String get deleteCategory => 'Supprimer la catégorie';

  @override
  String get categoryDeleted => 'Catégorie supprimée';

  @override
  String categoryCreated(String name) {
    return '« $name » ajoutée';
  }

  @override
  String get monthlyLimit => 'Limite mensuelle';

  @override
  String get monthlyLimitSub => 'Vois quand une catégorie dépasse';

  @override
  String get noLimit => 'Aucune';

  @override
  String limitTitle(String category) {
    return '$category : limite mensuelle';
  }

  @override
  String get removeLimit => 'Pas de limite';

  @override
  String get color => 'Couleur';

  @override
  String get icon => 'Icône';

  @override
  String get catFood => 'Restos';

  @override
  String get catGroceries => 'Courses';

  @override
  String get catTransport => 'Transports';

  @override
  String get catHome => 'Logement';

  @override
  String get catBills => 'Factures';

  @override
  String get catShopping => 'Shopping';

  @override
  String get catHealth => 'Santé';

  @override
  String get catFun => 'Loisirs';

  @override
  String get catCoffee => 'Café';

  @override
  String get catOther => 'Autres';

  @override
  String get budgetSection => 'Budget';

  @override
  String get currency => 'Devise';

  @override
  String get currencyNote =>
      'En changeant de devise, les montants restent les mêmes : rien n\'est converti.';

  @override
  String get monthlyBudget => 'Budget mensuel';

  @override
  String get monthlyBudgetSub => 'Ce que tu prévois de dépenser par mois';

  @override
  String get monthlyBudgetFallbackSub => 'Utilisé les mois sans revenu';

  @override
  String get budgetSheetHint =>
      'Tout ce que tu prévois de dépenser en un mois, loyer et factures compris.';

  @override
  String get removeBudget => 'Pas de budget';

  @override
  String get none => 'Aucun';

  @override
  String get startDay => 'Le mois commence le';

  @override
  String get startDaySub => 'Ton jour de paie, par exemple';

  @override
  String startDayValue(int day) {
    return 'Le $day';
  }

  @override
  String get startDayTitle => 'Ton mois commence le…';

  @override
  String startDayPreview(String range) {
    return 'Ce mois-ci : $range';
  }

  @override
  String get incomeBased => 'Partir des revenus';

  @override
  String get incomeBasedSub => '« Reste » = revenus du mois moins dépenses';

  @override
  String get reminder => 'Rappel du soir';

  @override
  String reminderSub(String time) {
    return 'Chaque jour à $time';
  }

  @override
  String get reminderTime => 'Heure du rappel';

  @override
  String get reminderBlocked => 'Les notifications de cette app sont bloquées';

  @override
  String get reminderNeedsPermission =>
      'Le rappel a besoin des notifications. Autorise-les quand ton téléphone le demande.';

  @override
  String get notificationsOffTitle => 'Notifications désactivées';

  @override
  String notificationsOffAndroid(String app) {
    return 'Ton téléphone ne le demandera plus. Pour recevoir le rappel, autorise les notifications dans Paramètres › Applications › $app › Notifications.';
  }

  @override
  String notificationsOffIos(String app) {
    return 'Ton téléphone ne le demandera plus. Pour recevoir le rappel, autorise les notifications dans Réglages › $app › Notifications.';
  }

  @override
  String get reminderTitle => 'Des dépenses aujourd\'hui ? 🐷';

  @override
  String get reminderBody1 => 'Note les dépenses du jour en quelques touches.';

  @override
  String get reminderBody2 => 'Un petit point garde ton mois sur les rails.';

  @override
  String get reminderBody3 =>
      'Café, déjeuner, courses ? Ajoute-les tant que tu t\'en souviens.';

  @override
  String get unlock => 'Débloquer';

  @override
  String get onboarding1Title => 'Sache où va ton argent';

  @override
  String get onboarding1Body =>
      'Note tes dépenses en quelques secondes et vois tout ton mois d\'un coup d\'œil.';

  @override
  String get onboarding2Title => 'Trois touches, c\'est fait';

  @override
  String get onboarding2Body =>
      'Tape le montant, choisis la catégorie, enregistre. La date du jour est déjà remplie.';

  @override
  String get onboarding3Title => 'Un budget qui suit le rythme';

  @override
  String get onboarding3Body =>
      'Fixe un budget mensuel et ton jour de paie : Thrift te montre ce que tu peux encore dépenser chaque jour.';

  @override
  String get paywallF1 => 'Catégories perso illimitées';

  @override
  String get paywallF2 => 'Limites mensuelles par catégorie';

  @override
  String get paywallF3 => 'Sans publicité';

  @override
  String get paywallF4 => 'Soutiens un développeur indépendant';
}
