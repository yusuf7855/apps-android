import 'dart:math';
import 'dart:ui';

import 'package:app_core/app_core.dart';

import 'data/models.dart';
import 'data/money.dart';
import 'data/period.dart';
import 'state/providers.dart';

/// `--dart-define=DEMO_DATA=true`: six pay periods of believable spending
/// (rent and bills at the start of each, a weekly grocery run, coffee on
/// most weekdays, fun at the weekend, a few bigger shopping days), the
/// salary as income, a monthly budget, two custom categories and two
/// category limits — in the currency and language of the device. The
/// current period is comfortably under budget, with today's coffee and
/// lunch already logged. For store screenshots and demos.
Future<void> seedBudgetDemo(CoreServices services) async {
  if (services.kv.getBool('demo_seeded')) return;
  final repo = BudgetRepository(services.db);
  final lang = PlatformDispatcher.instance.locale.languageCode;
  final demo = buildDemo(now: DateTime.now(), lang: lang);
  await repo.saveProfile(demo.profile);
  for (final c in demo.categories) {
    await repo.saveCategory(c);
  }
  await repo.entries.putAll({for (final e in demo.entries) e.id: e});
  await services.kv.set('settings_onboarding_done', true);
  await services.kv.set('demo_seeded', true);
}

/// Random seed for [buildDemo], picked so that the current period tells
/// the intended story (comfortably under budget, spending less than at
/// this point last month, a good mix of categories, something today) in
/// every language and on any weekday the screenshots are taken
/// (test/demo_test.dart).
const kDemoSeed = 5;

/// The current period and the five before it.
const kDemoPeriods = 6;

const kDemoGymId = '${kCustomCategoryPrefix}demo-gym';
const kDemoPetsId = '${kCustomCategoryPrefix}demo-pets';

typedef Demo = ({
  BudgetProfile profile,
  List<Category> categories,
  List<Entry> entries,
});

/// The currency a demo in [lang] uses.
String demoCurrency(String lang) => switch (lang) {
  'tr' => 'TRY',
  'de' || 'es' || 'fr' => 'EUR',
  'pt' => 'BRL',
  'id' => 'IDR',
  _ => 'USD',
};

/// Rough local prices: one US dollar of everyday spending in each
/// currency, and the smallest step prices come in.
const _rates = {'USD': 1.0, 'EUR': 0.9, 'BRL': 4.0, 'TRY': 30.0, 'IDR': 6000.0};
const _steps = {
  'USD': 0.05,
  'EUR': 0.05,
  'BRL': 0.05,
  'TRY': 0.5,
  'IDR': 500.0,
};

/// The pay day the demo uses for [today]: the 1st when that puts today in
/// the middle of the month, else the 15th (so the current period is
/// always 9–25 days old).
int demoStartDay(DateTime today) => today.day >= 9 && today.day <= 22 ? 1 : 15;

/// The demo data for [now]: notes and custom category names in [lang]
/// (English for languages without demo text), amounts in its currency.
Demo buildDemo({
  required DateTime now,
  required String lang,
  int seed = kDemoSeed,
}) {
  final random = Random(seed);
  final today = Dates.today(now);
  final currency = demoCurrency(lang);
  final rate = _rates[currency]!;
  final step = _steps[currency]!;
  final scale = unitScale(currencyDigits(currency));
  final texts = _texts[lang] ?? _texts['en']!;

  int toMinor(double major) => (major * scale).round();

  /// A price of about [usd] dollars, rounded like real prices are.
  int price(double usd) {
    final v = usd * rate;
    final sig = pow(10, (log(v) / ln10).floor() - 2).toDouble();
    final s = max(sig, step);
    return toMinor((v / s).round() * s);
  }

  /// A round monthly figure (rent, salary, budget): two significant digits.
  int round2(double usd) {
    final v = usd * rate;
    final s = pow(10, (log(v) / ln10).floor() - 1).toDouble();
    return toMinor((v / s).round() * s);
  }

  double between(double a, double b) => a + random.nextDouble() * (b - a);

  final startDay = demoStartDay(today);
  final current = BudgetPeriod.of(today, startDay);
  final first = current.shift(-(kDemoPeriods - 1));
  final created = Dates.addDays(first.start, -3);

  final categories = [
    Category(
      id: kDemoGymId,
      emoji: '🏋️',
      color: 0xFF6366F1,
      name: texts['gym'],
      createdAt: created,
    ),
    Category(
      id: kDemoPetsId,
      emoji: '🐶',
      color: 0xFFF59E0B,
      name: texts['pets'],
      createdAt: created.add(const Duration(minutes: 1)),
    ),
  ];

  final profile = BudgetProfile(
    currency: currency,
    budget: round2(3000),
    startDay: startDay,
    limits: {'coffee': round2(95), 'fun': round2(260)},
  );

  final entries = <Entry>[];
  var n = 0;
  void add(
    DateTime day,
    int hour,
    int minute,
    String? category,
    int amount, {
    String? note,
    EntryKind kind = EntryKind.expense,
  }) {
    final at = DateTime(day.year, day.month, day.day, hour, minute);
    // Later today or after it: not logged yet.
    if (at.isAfter(now)) return;
    entries.add(
      Entry(
        id: 'demo-${n++}',
        amount: amount,
        day: day,
        createdAt: at,
        kind: kind,
        categoryId: category,
        note: note ?? '',
      ),
    );
  }

  String? maybeNote(String key, [double p = 0.3]) {
    final list = _notes[lang]?[key] ?? _notes['en']![key]!;
    return random.nextDouble() < p ? list[random.nextInt(list.length)] : null;
  }

  for (var p = first; !p.start.isAfter(today); p = p.next) {
    // Payday: the salary, the rent, then the bills over the next days.
    add(
      p.start,
      9,
      5,
      null,
      round2(3600),
      kind: EntryKind.income,
      note: texts['salary'],
    );
    add(p.start, 10, 12, 'home', round2(1150), note: texts['rent']);
    add(
      Dates.addDays(p.start, 1),
      19,
      40,
      'bills',
      price(45),
      note: texts['internet'],
    );
    add(
      Dates.addDays(p.start, 2),
      8,
      15,
      'bills',
      price(between(48, 78)),
      note: texts['power'],
    );
    add(
      Dates.addDays(p.start, 3),
      12,
      2,
      'bills',
      price(30),
      note: texts['phone'],
    );
    add(
      Dates.addDays(p.start, 2),
      18,
      30,
      kDemoGymId,
      price(39),
      note: texts['gymFee'],
    );
  }

  var day = first.start;
  while (!day.isAfter(today)) {
    final weekend = day.weekday >= DateTime.saturday;
    final isToday = Dates.isSameDay(day, today);
    int minute() => random.nextInt(60);

    if (isToday) {
      // Today: the morning coffee and lunch, whatever day it is.
      add(day, 8, 40, 'coffee', price(4.5), note: maybeNote('coffee', 0.5));
      add(day, 12, 35, 'food', price(between(10, 15)), note: texts['lunch']);
    } else if (!weekend) {
      if (random.nextDouble() < 0.65) {
        add(
          day,
          8,
          minute(),
          'coffee',
          price(between(3.5, 5.5)),
          note: maybeNote('coffee', 0.15),
        );
      }
      if (random.nextDouble() < 0.35) {
        add(
          day,
          12,
          minute(),
          'food',
          price(between(9, 16)),
          note: maybeNote('food', 0.3),
        );
      }
      if (random.nextDouble() < 0.5) {
        add(
          day,
          18,
          minute(),
          'transport',
          price(between(2.5, 6)),
          note: maybeNote('transport', 0.15),
        );
      }
      if (day.weekday == DateTime.wednesday && random.nextDouble() < 0.6) {
        add(
          day,
          19,
          minute(),
          'groceries',
          price(between(12, 25)),
          note: maybeNote('topUp', 0.4),
        );
      }
    } else {
      if (random.nextDouble() < 0.6) {
        add(
          day,
          20,
          minute(),
          'fun',
          price(between(15, 45)),
          note: maybeNote('fun', 0.5),
        );
      }
      if (random.nextDouble() < 0.45) {
        add(
          day,
          13,
          minute(),
          'food',
          price(between(20, 42)),
          note: maybeNote('food', 0.4),
        );
      }
      if (random.nextDouble() < 0.35) {
        add(day, 10, minute(), 'coffee', price(between(3.5, 6)));
      }
      if (random.nextDouble() < 0.2) {
        add(
          day,
          23,
          minute(),
          'transport',
          price(between(12, 20)),
          note: texts['taxi'],
        );
      }
      // The weekly shop, on Saturday or else on Sunday.
      if (day.weekday == DateTime.saturday
          ? random.nextBool()
          : !_hasWeeklyShop(entries, day)) {
        add(
          day,
          11,
          minute(),
          'groceries',
          price(between(55, 95)),
          note: maybeNote('groceries', 0.3),
        );
      }
    }
    if (!isToday) {
      if (random.nextDouble() < 0.07) {
        add(
          day,
          17,
          minute(),
          'shopping',
          price(between(25, 110)),
          note: maybeNote('shopping', 0.6),
        );
      }
      if (random.nextDouble() < 0.035) {
        add(
          day,
          16,
          minute(),
          'health',
          price(between(8, 40)),
          note: maybeNote('health', 0.5),
        );
      }
      if (random.nextDouble() < 0.035) {
        add(
          day,
          15,
          minute(),
          'other',
          price(between(6, 30)),
          note: maybeNote('other', 0.5),
        );
      }
      if (random.nextDouble() < 0.06) {
        add(
          day,
          18,
          minute(),
          kDemoPetsId,
          price(between(18, 40)),
          note: maybeNote('pets', 0.4),
        );
      }
    }
    day = Dates.addDays(day, 1);
  }

  // One bigger shopping day in two of the past periods.
  for (final back in [2, 4]) {
    final p = current.shift(-back);
    final d = Dates.addDays(p.start, 8 + random.nextInt(12));
    add(
      d,
      15,
      20,
      'shopping',
      price(between(150, 220)),
      note: texts['bigShop'],
    );
  }

  entries.sort(compareEntries);
  return (profile: profile, categories: categories, entries: entries);
}

/// Whether the weekend before [sunday] already has its grocery run.
bool _hasWeeklyShop(List<Entry> entries, DateTime sunday) {
  final saturday = Dates.dayKey(Dates.addDays(sunday, -1));
  return entries.any(
    (e) => e.categoryId == 'groceries' && e.dayKey == saturday,
  );
}

const _texts = <String, Map<String, String>>{
  'en': {
    'gym': 'Gym',
    'pets': 'Pets',
    'salary': 'Salary',
    'rent': 'Rent',
    'internet': 'Internet',
    'power': 'Electricity',
    'phone': 'Phone plan',
    'gymFee': 'Membership',
    'lunch': 'Lunch with the team',
    'taxi': 'Taxi home',
    'bigShop': 'Winter jacket',
  },
  'tr': {
    'gym': 'Spor salonu',
    'pets': 'Evcil hayvan',
    'salary': 'Maaş',
    'rent': 'Kira',
    'internet': 'İnternet',
    'power': 'Elektrik',
    'phone': 'Telefon faturası',
    'gymFee': 'Üyelik',
    'lunch': 'Ekiple öğle yemeği',
    'taxi': 'Eve taksi',
    'bigShop': 'Kışlık mont',
  },
  'de': {
    'gym': 'Fitnessstudio',
    'pets': 'Haustier',
    'salary': 'Gehalt',
    'rent': 'Miete',
    'internet': 'Internet',
    'power': 'Strom',
    'phone': 'Handyvertrag',
    'gymFee': 'Mitgliedschaft',
    'lunch': 'Mittagessen mit dem Team',
    'taxi': 'Taxi nach Hause',
    'bigShop': 'Winterjacke',
  },
  'es': {
    'gym': 'Gimnasio',
    'pets': 'Mascota',
    'salary': 'Nómina',
    'rent': 'Alquiler',
    'internet': 'Internet',
    'power': 'Luz',
    'phone': 'Tarifa móvil',
    'gymFee': 'Cuota',
    'lunch': 'Comida con el equipo',
    'taxi': 'Taxi a casa',
    'bigShop': 'Abrigo de invierno',
  },
  'fr': {
    'gym': 'Salle de sport',
    'pets': 'Animaux',
    'salary': 'Salaire',
    'rent': 'Loyer',
    'internet': 'Internet',
    'power': 'Électricité',
    'phone': 'Forfait mobile',
    'gymFee': 'Abonnement',
    'lunch': "Déjeuner avec l'équipe",
    'taxi': 'Taxi pour rentrer',
    'bigShop': "Manteau d'hiver",
  },
  'pt': {
    'gym': 'Academia',
    'pets': 'Pet',
    'salary': 'Salário',
    'rent': 'Aluguel',
    'internet': 'Internet',
    'power': 'Luz',
    'phone': 'Plano de celular',
    'gymFee': 'Mensalidade',
    'lunch': 'Almoço com a equipe',
    'taxi': 'Táxi para casa',
    'bigShop': 'Casaco de inverno',
  },
  'id': {
    'gym': 'Gym',
    'pets': 'Hewan peliharaan',
    'salary': 'Gaji',
    'rent': 'Sewa',
    'internet': 'Internet',
    'power': 'Listrik',
    'phone': 'Paket ponsel',
    'gymFee': 'Iuran bulanan',
    'lunch': 'Makan siang bareng tim',
    'taxi': 'Taksi pulang',
    'bigShop': 'Jaket musim dingin',
  },
};

const _notes = <String, Map<String, List<String>>>{
  'en': {
    'coffee': ['Flat white', 'Latte to go', 'Coffee with Ana'],
    'food': ['Ramen', 'Pizza night', 'Burrito bowl', 'Brunch'],
    'transport': ['Metro', 'Bus pass top-up', 'Train'],
    'groceries': ['Weekly shop', 'Farmers market'],
    'topUp': ['Milk and bread', 'Fruit and veg'],
    'fun': ['Cinema', 'Concert tickets', 'Bowling', 'Board game café'],
    'shopping': ['Sneakers', 'Gift for Mom', 'Books', 'New headphones'],
    'health': ['Pharmacy', 'Vitamins', 'Dentist'],
    'other': ['Haircut', 'Laundry', 'Post office'],
    'pets': ['Dog food', 'Vet check-up', 'New toy'],
  },
  'tr': {
    'coffee': ['Flat white', 'Yanıma latte', 'Ayşe ile kahve'],
    'food': ['Ramen', 'Pizza akşamı', 'Dürüm', 'Kahvaltı'],
    'transport': ['Metro', 'İstanbulkart dolum', 'Marmaray'],
    'groceries': ['Haftalık alışveriş', 'Semt pazarı'],
    'topUp': ['Süt ve ekmek', 'Meyve sebze'],
    'fun': ['Sinema', 'Konser bileti', 'Bowling', 'Kutu oyunu kafe'],
    'shopping': ['Spor ayakkabı', 'Anneme hediye', 'Kitaplar', 'Kulaklık'],
    'health': ['Eczane', 'Vitamin', 'Diş hekimi'],
    'other': ['Berber', 'Kuru temizleme', 'Kargo'],
    'pets': ['Mama', 'Veteriner', 'Yeni oyuncak'],
  },
  'de': {
    'coffee': ['Flat White', 'Latte to go', 'Kaffee mit Lena'],
    'food': ['Ramen', 'Pizzaabend', 'Burrito-Bowl', 'Brunch'],
    'transport': ['U-Bahn', 'Monatskarte aufgeladen', 'Zug'],
    'groceries': ['Wocheneinkauf', 'Wochenmarkt'],
    'topUp': ['Milch und Brot', 'Obst und Gemüse'],
    'fun': ['Kino', 'Konzertkarten', 'Bowling', 'Spieleabend im Café'],
    'shopping': ['Sneaker', 'Geschenk für Mama', 'Bücher', 'Kopfhörer'],
    'health': ['Apotheke', 'Vitamine', 'Zahnarzt'],
    'other': ['Friseur', 'Reinigung', 'Post'],
    'pets': ['Hundefutter', 'Tierarzt', 'Neues Spielzeug'],
  },
  'es': {
    'coffee': ['Flat white', 'Café para llevar', 'Café con Lucía'],
    'food': ['Ramen', 'Noche de pizza', 'Tacos', 'Brunch'],
    'transport': ['Metro', 'Recarga del abono', 'Tren'],
    'groceries': ['Compra semanal', 'Mercado'],
    'topUp': ['Leche y pan', 'Fruta y verdura'],
    'fun': ['Cine', 'Entradas de concierto', 'Bolos', 'Café de juegos'],
    'shopping': ['Zapatillas', 'Regalo para mamá', 'Libros', 'Auriculares'],
    'health': ['Farmacia', 'Vitaminas', 'Dentista'],
    'other': ['Peluquería', 'Tintorería', 'Correos'],
    'pets': ['Pienso', 'Veterinario', 'Juguete nuevo'],
  },
  'fr': {
    'coffee': ['Flat white', 'Latte à emporter', 'Café avec Léa'],
    'food': ['Ramen', 'Soirée pizza', 'Bowl burrito', 'Brunch'],
    'transport': ['Métro', 'Recharge Navigo', 'Train'],
    'groceries': ['Courses de la semaine', 'Marché'],
    'topUp': ['Lait et pain', 'Fruits et légumes'],
    'fun': ['Cinéma', 'Places de concert', 'Bowling', 'Bar à jeux'],
    'shopping': ['Baskets', 'Cadeau pour maman', 'Livres', 'Casque audio'],
    'health': ['Pharmacie', 'Vitamines', 'Dentiste'],
    'other': ['Coiffeur', 'Pressing', 'La Poste'],
    'pets': ['Croquettes', 'Vétérinaire', 'Nouveau jouet'],
  },
  'pt': {
    'coffee': ['Flat white', 'Café para viagem', 'Café com a Ana'],
    'food': ['Lámen', 'Noite da pizza', 'Açaí', 'Brunch'],
    'transport': ['Metrô', 'Recarga do cartão', 'Trem'],
    'groceries': ['Compras da semana', 'Feira'],
    'topUp': ['Leite e pão', 'Hortifrúti'],
    'fun': ['Cinema', 'Ingressos do show', 'Boliche', 'Barzinho'],
    'shopping': ['Tênis', 'Presente para a mãe', 'Livros', 'Fone novo'],
    'health': ['Farmácia', 'Vitaminas', 'Dentista'],
    'other': ['Cabeleireiro', 'Lavanderia', 'Correios'],
    'pets': ['Ração', 'Veterinário', 'Brinquedo novo'],
  },
  'id': {
    'coffee': ['Kopi susu', 'Latte dibawa pulang', 'Ngopi bareng Sari'],
    'food': ['Ramen', 'Malam pizza', 'Nasi padang', 'Brunch'],
    'transport': ['MRT', 'Isi saldo e-money', 'KRL'],
    'groceries': ['Belanja mingguan', 'Pasar'],
    'topUp': ['Susu dan roti', 'Buah dan sayur'],
    'fun': ['Bioskop', 'Tiket konser', 'Bowling', 'Kafe board game'],
    'shopping': ['Sepatu', 'Kado untuk Ibu', 'Buku', 'Headphone baru'],
    'health': ['Apotek', 'Vitamin', 'Dokter gigi'],
    'other': ['Potong rambut', 'Laundry', 'Kantor pos'],
    'pets': ['Makanan anjing', 'Dokter hewan', 'Mainan baru'],
  },
};
