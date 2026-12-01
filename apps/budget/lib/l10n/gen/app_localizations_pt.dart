// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Portuguese (`pt`).
class AppLocalizationsPt extends AppLocalizations {
  AppLocalizationsPt([String locale = 'pt']) : super(locale);

  @override
  String get appTitle => 'Thrift';

  @override
  String get navHome => 'Início';

  @override
  String get navStats => 'Estatísticas';

  @override
  String get navCategories => 'Categorias';

  @override
  String get navSettings => 'Ajustes';

  @override
  String get homeOverline => 'Este mês';

  @override
  String get spent => 'Gasto';

  @override
  String ofBudget(String amount) {
    return 'de $amount';
  }

  @override
  String ofIncome(String amount) {
    return 'de $amount de renda';
  }

  @override
  String get left => 'Disponível';

  @override
  String perDayHint(String amount, int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: '$amount por dia nos próximos $days dias',
      one: 'Restam $amount para hoje',
    );
    return '$_temp0';
  }

  @override
  String overBudget(String amount) {
    return '$amount acima do orçamento';
  }

  @override
  String overIncome(String amount) {
    return '$amount acima da renda do mês';
  }

  @override
  String get overBudgetHint => 'Tente pegar leve no resto do mês.';

  @override
  String get fromIncome => 'Contando a partir da renda deste mês';

  @override
  String get budgetFallback =>
      'Nenhuma renda neste mês: contando a partir do seu orçamento';

  @override
  String get noBudgetTitle => 'Ainda sem orçamento';

  @override
  String get noBudgetBody =>
      'Defina um orçamento mensal para ver quanto sobra a cada dia.';

  @override
  String get setBudget => 'Definir orçamento';

  @override
  String get noIncomeTitle => 'Ainda sem renda neste mês';

  @override
  String get noIncomeBody =>
      'Adicione a renda do mês para ver quanto sobra a cada dia.';

  @override
  String get addIncome => 'Adicionar receita';

  @override
  String dayOfPeriod(int day, int days) {
    return 'Dia $day de $days';
  }

  @override
  String get spentToday => 'Gasto hoje';

  @override
  String get spentThisWeek => 'Esta semana';

  @override
  String get incomeMinusSpent => 'Receita − gastos';

  @override
  String get incomeThisMonth => 'Renda';

  @override
  String get averagePerDay => 'Média por dia';

  @override
  String get transactions => 'Lançamentos';

  @override
  String get today => 'Hoje';

  @override
  String get yesterday => 'Ontem';

  @override
  String get emptyTitle => 'Nada registrado ainda';

  @override
  String get emptyBody =>
      'Adicione seu primeiro gasto: valor, categoria e salvar.';

  @override
  String get addExpense => 'Adicionar gasto';

  @override
  String get emptyPeriodBody => 'Nada registrado neste mês ainda.';

  @override
  String get newExpense => 'Novo gasto';

  @override
  String get newIncome => 'Nova receita';

  @override
  String get editEntry => 'Editar lançamento';

  @override
  String get expense => 'Gasto';

  @override
  String get income => 'Receita';

  @override
  String get noteHint => 'Adicionar uma nota';

  @override
  String get deleteEntry => 'Excluir lançamento';

  @override
  String get deleteEntryTitle => 'Excluir este lançamento?';

  @override
  String get deleteEntryBody => 'Ele não vai mais contar nos seus totais.';

  @override
  String get entryDeleted => 'Lançamento excluído';

  @override
  String get entryUpdated => 'Lançamento atualizado';

  @override
  String entryAdded(String category, String amount) {
    return '$category · $amount adicionado';
  }

  @override
  String get undo => 'Desfazer';

  @override
  String get keypadBackspace => 'Apagar dígito';

  @override
  String get pickDay => 'Mudar dia';

  @override
  String get addCategory => 'Nova';

  @override
  String get discardExpenseTitle => 'Descartar este gasto?';

  @override
  String get discardIncomeTitle => 'Descartar esta receita?';

  @override
  String get discardChangesTitle => 'Descartar as alterações?';

  @override
  String get discardBody => 'O que você digitou não será salvo.';

  @override
  String get discard => 'Descartar';

  @override
  String get keepEditing => 'Continuar editando';

  @override
  String get statsTitle => 'Estatísticas';

  @override
  String get previousPeriod => 'Mês anterior';

  @override
  String get nextPeriod => 'Próximo mês';

  @override
  String compareLess(String percent) {
    return '$percent a menos que no mês passado';
  }

  @override
  String compareMore(String percent) {
    return '$percent a mais que no mês passado';
  }

  @override
  String get compareSame => 'Quase igual ao mês passado';

  @override
  String get compareSameDays => 'Comparado aos mesmos dias do mês passado';

  @override
  String get compareNone => 'Ainda não há um mês para comparar';

  @override
  String get statBiggest => 'Maior categoria';

  @override
  String get statExpenses => 'Gastos';

  @override
  String get byCategory => 'Por categoria';

  @override
  String get byCategoryEmpty => 'Nenhum gasto neste mês.';

  @override
  String get lastMonths => 'Últimos 6 meses';

  @override
  String get chartLegend => 'Linha tracejada: seu orçamento mensal';

  @override
  String get emptyStatsTitle => 'Ainda sem números';

  @override
  String get emptyStatsBody =>
      'Registre alguns gastos para ver aqui suas categorias e meses.';

  @override
  String get statsEmptyCurrentTitle => 'Nada registrado neste mês ainda';

  @override
  String get statsEmptyCurrentBody =>
      'Os números deste mês aparecem aqui conforme você adiciona gastos.';

  @override
  String get statsEmptyPastTitle => 'Nada registrado naquele mês';

  @override
  String get statsEmptyPastBody => 'Use as setas para ver outros meses.';

  @override
  String ofLimit(String spent, String limit) {
    return '$spent de $limit';
  }

  @override
  String overLimit(String amount) {
    return '$amount acima do limite';
  }

  @override
  String get categoriesTitle => 'Categorias';

  @override
  String categorySpent(String amount) {
    return '$amount neste mês';
  }

  @override
  String get nothingSpent => 'Nada neste mês';

  @override
  String get newCategory => 'Nova categoria';

  @override
  String get editCategory => 'Editar categoria';

  @override
  String get categoryNameHint => 'Nome da categoria';

  @override
  String get createCategory => 'Criar categoria';

  @override
  String get yourCategories => 'Suas categorias';

  @override
  String get builtInCategories => 'Padrão';

  @override
  String get noCustomCategories =>
      'Crie suas próprias categorias: academia, pet, filhos…';

  @override
  String freeCategoriesLeft(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Restam $count categorias próprias grátis',
      one: 'Resta 1 categoria própria grátis',
      zero: 'Nenhuma categoria própria grátis restante',
    );
    return '$_temp0';
  }

  @override
  String deleteCategoryTitle(String name) {
    return 'Excluir “$name”?';
  }

  @override
  String get deleteCategoryBody =>
      'Os gastos dela continuam e contam como Outros.';

  @override
  String get deleteCategory => 'Excluir categoria';

  @override
  String get categoryDeleted => 'Categoria excluída';

  @override
  String categoryCreated(String name) {
    return '“$name” adicionada';
  }

  @override
  String get monthlyLimit => 'Limite mensal';

  @override
  String get monthlyLimitSub => 'Veja quando uma categoria estoura';

  @override
  String get noLimit => 'Nenhum';

  @override
  String limitTitle(String category) {
    return '$category: limite mensal';
  }

  @override
  String get removeLimit => 'Sem limite';

  @override
  String get color => 'Cor';

  @override
  String get icon => 'Ícone';

  @override
  String get catFood => 'Comer fora';

  @override
  String get catGroceries => 'Mercado';

  @override
  String get catTransport => 'Transporte';

  @override
  String get catHome => 'Casa e aluguel';

  @override
  String get catBills => 'Contas';

  @override
  String get catShopping => 'Compras';

  @override
  String get catHealth => 'Saúde';

  @override
  String get catFun => 'Lazer';

  @override
  String get catCoffee => 'Café';

  @override
  String get catOther => 'Outros';

  @override
  String get budgetSection => 'Orçamento';

  @override
  String get currency => 'Moeda';

  @override
  String get currencyNote =>
      'Ao trocar, os valores continuam os mesmos: nada é convertido.';

  @override
  String get monthlyBudget => 'Orçamento mensal';

  @override
  String get monthlyBudgetSub => 'Quanto você pretende gastar no mês';

  @override
  String get monthlyBudgetFallbackSub => 'Usado em meses sem renda';

  @override
  String get budgetSheetHint =>
      'Tudo o que você pretende gastar no mês, aluguel e contas incluídos.';

  @override
  String get removeBudget => 'Sem orçamento';

  @override
  String get none => 'Nenhum';

  @override
  String get startDay => 'O mês começa no dia';

  @override
  String get startDaySub => 'O dia do pagamento, por exemplo';

  @override
  String startDayValue(int day) {
    return 'Dia $day';
  }

  @override
  String get startDayTitle => 'Seu mês começa no dia…';

  @override
  String startDayPreview(String range) {
    return 'Este mês: $range';
  }

  @override
  String get incomeBased => 'Contar a partir da renda';

  @override
  String get incomeBasedSub => '“Disponível” é a renda do mês menos os gastos';

  @override
  String get reminder => 'Lembrete da noite';

  @override
  String reminderSub(String time) {
    return 'Todos os dias às $time';
  }

  @override
  String get reminderTime => 'Horário do lembrete';

  @override
  String get reminderBlocked => 'As notificações deste app estão bloqueadas';

  @override
  String get reminderNeedsPermission =>
      'O lembrete precisa de notificações. Permita quando o celular perguntar.';

  @override
  String get notificationsOffTitle => 'Notificações desativadas';

  @override
  String notificationsOffAndroid(String app) {
    return 'Seu celular não vai perguntar de novo. Para receber o lembrete, permita as notificações em Configurações › Apps › $app › Notificações.';
  }

  @override
  String notificationsOffIos(String app) {
    return 'Seu celular não vai perguntar de novo. Para receber o lembrete, permita as notificações em Ajustes › $app › Notificações.';
  }

  @override
  String get reminderTitle => 'Gastou algo hoje? 🐷';

  @override
  String get reminderBody1 => 'Registre os gastos de hoje em poucos toques.';

  @override
  String get reminderBody2 =>
      'Uma atualização rápida mantém seu mês nos trilhos.';

  @override
  String get reminderBody3 => 'Café, almoço, mercado? Anote enquanto lembra.';

  @override
  String get unlock => 'Desbloquear';

  @override
  String get onboarding1Title => 'Saiba para onde vai seu dinheiro';

  @override
  String get onboarding1Body =>
      'Registre seus gastos em segundos e veja o mês inteiro num relance.';

  @override
  String get onboarding2Title => 'Três toques e pronto';

  @override
  String get onboarding2Body =>
      'Digite o valor, escolha a categoria e salve. A data de hoje já vem preenchida.';

  @override
  String get onboarding3Title => 'Um orçamento no seu ritmo';

  @override
  String get onboarding3Body =>
      'Defina o orçamento mensal e o dia do pagamento: o Thrift mostra quanto você ainda pode gastar por dia.';

  @override
  String get paywallF1 => 'Categorias próprias ilimitadas';

  @override
  String get paywallF2 => 'Limites mensais por categoria';

  @override
  String get paywallF3 => 'Sem anúncios';

  @override
  String get paywallF4 => 'Apoie um desenvolvedor independente';
}
