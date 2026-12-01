// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Indonesian (`id`).
class AppLocalizationsId extends AppLocalizations {
  AppLocalizationsId([String locale = 'id']) : super(locale);

  @override
  String get appTitle => 'Thrift';

  @override
  String get navHome => 'Beranda';

  @override
  String get navStats => 'Statistik';

  @override
  String get navCategories => 'Kategori';

  @override
  String get navSettings => 'Setelan';

  @override
  String get homeOverline => 'Bulan ini';

  @override
  String get spent => 'Terpakai';

  @override
  String ofBudget(String amount) {
    return 'dari $amount';
  }

  @override
  String ofIncome(String amount) {
    return 'dari pemasukan $amount';
  }

  @override
  String get left => 'Sisa';

  @override
  String perDayHint(String amount, int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: '$amount per hari untuk $days hari ke depan',
      one: 'Sisa $amount untuk hari ini',
    );
    return '$_temp0';
  }

  @override
  String overBudget(String amount) {
    return '$amount melebihi anggaran';
  }

  @override
  String overIncome(String amount) {
    return '$amount melebihi pemasukan bulan ini';
  }

  @override
  String get overBudgetHint => 'Coba berhemat sampai akhir bulan.';

  @override
  String get fromIncome => 'Dihitung dari pemasukan bulan ini';

  @override
  String get budgetFallback =>
      'Belum ada pemasukan bulan ini: dihitung dari anggaranmu';

  @override
  String get noBudgetTitle => 'Belum ada anggaran';

  @override
  String get noBudgetBody =>
      'Tetapkan anggaran bulanan untuk melihat sisa uangmu setiap hari.';

  @override
  String get setBudget => 'Atur anggaran';

  @override
  String get noIncomeTitle => 'Belum ada pemasukan bulan ini';

  @override
  String get noIncomeBody =>
      'Tambahkan pemasukan bulan ini untuk melihat sisa uangmu setiap hari.';

  @override
  String get addIncome => 'Tambah pemasukan';

  @override
  String dayOfPeriod(int day, int days) {
    return 'Hari $day dari $days';
  }

  @override
  String get spentToday => 'Terpakai hari ini';

  @override
  String get spentThisWeek => 'Minggu ini';

  @override
  String get incomeMinusSpent => 'Pemasukan − pengeluaran';

  @override
  String get incomeThisMonth => 'Pemasukan';

  @override
  String get averagePerDay => 'Rata-rata per hari';

  @override
  String get transactions => 'Transaksi';

  @override
  String get today => 'Hari ini';

  @override
  String get yesterday => 'Kemarin';

  @override
  String get emptyTitle => 'Belum ada catatan';

  @override
  String get emptyBody =>
      'Tambahkan pengeluaran pertamamu: jumlah, kategori, simpan.';

  @override
  String get addExpense => 'Tambah pengeluaran';

  @override
  String get emptyPeriodBody => 'Belum ada catatan bulan ini.';

  @override
  String get newExpense => 'Pengeluaran baru';

  @override
  String get newIncome => 'Pemasukan baru';

  @override
  String get editEntry => 'Ubah catatan';

  @override
  String get expense => 'Pengeluaran';

  @override
  String get income => 'Pemasukan';

  @override
  String get noteHint => 'Tambahkan catatan';

  @override
  String get deleteEntry => 'Hapus catatan';

  @override
  String get deleteEntryTitle => 'Hapus catatan ini?';

  @override
  String get deleteEntryBody => 'Catatan ini tidak akan dihitung lagi.';

  @override
  String get entryDeleted => 'Catatan dihapus';

  @override
  String get entryUpdated => 'Catatan diperbarui';

  @override
  String entryAdded(String category, String amount) {
    return '$category · $amount ditambahkan';
  }

  @override
  String get undo => 'Urungkan';

  @override
  String get keypadBackspace => 'Hapus angka';

  @override
  String get pickDay => 'Ganti hari';

  @override
  String get addCategory => 'Baru';

  @override
  String get discardExpenseTitle => 'Buang pengeluaran ini?';

  @override
  String get discardIncomeTitle => 'Buang pemasukan ini?';

  @override
  String get discardChangesTitle => 'Buang perubahan?';

  @override
  String get discardBody => 'Yang kamu isi tidak akan disimpan.';

  @override
  String get discard => 'Buang';

  @override
  String get keepEditing => 'Lanjut mengisi';

  @override
  String get statsTitle => 'Statistik';

  @override
  String get previousPeriod => 'Bulan sebelumnya';

  @override
  String get nextPeriod => 'Bulan berikutnya';

  @override
  String compareLess(String percent) {
    return '$percent lebih sedikit dari bulan lalu';
  }

  @override
  String compareMore(String percent) {
    return '$percent lebih banyak dari bulan lalu';
  }

  @override
  String get compareSame => 'Kurang lebih sama dengan bulan lalu';

  @override
  String get compareSameDays => 'Dibandingkan dengan hari yang sama bulan lalu';

  @override
  String get compareNone => 'Belum ada bulan untuk dibandingkan';

  @override
  String get statBiggest => 'Kategori terbesar';

  @override
  String get statExpenses => 'Pengeluaran';

  @override
  String get byCategory => 'Per kategori';

  @override
  String get byCategoryEmpty => 'Tidak ada pengeluaran bulan ini.';

  @override
  String get lastMonths => '6 bulan terakhir';

  @override
  String get chartLegend => 'Garis putus-putus: anggaran bulananmu';

  @override
  String get emptyStatsTitle => 'Belum ada angka';

  @override
  String get emptyStatsBody =>
      'Catat beberapa pengeluaran, lalu lihat kategori dan bulananmu di sini.';

  @override
  String get statsEmptyCurrentTitle => 'Belum ada catatan bulan ini';

  @override
  String get statsEmptyCurrentBody =>
      'Angka bulan ini muncul di sini saat kamu menambah pengeluaran.';

  @override
  String get statsEmptyPastTitle => 'Tidak ada catatan bulan itu';

  @override
  String get statsEmptyPastBody => 'Pakai panah untuk melihat bulan lain.';

  @override
  String ofLimit(String spent, String limit) {
    return '$spent dari $limit';
  }

  @override
  String overLimit(String amount) {
    return '$amount melebihi batas';
  }

  @override
  String get categoriesTitle => 'Kategori';

  @override
  String categorySpent(String amount) {
    return '$amount bulan ini';
  }

  @override
  String get nothingSpent => 'Belum ada bulan ini';

  @override
  String get newCategory => 'Kategori baru';

  @override
  String get editCategory => 'Ubah kategori';

  @override
  String get categoryNameHint => 'Nama kategori';

  @override
  String get createCategory => 'Buat kategori';

  @override
  String get yourCategories => 'Kategorimu';

  @override
  String get builtInCategories => 'Bawaan';

  @override
  String get noCustomCategories =>
      'Buat kategorimu sendiri: gym, hewan peliharaan, anak…';

  @override
  String freeCategoriesLeft(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Sisa $count kategori sendiri gratis',
      zero: 'Tidak ada lagi kategori gratis',
    );
    return '$_temp0';
  }

  @override
  String deleteCategoryTitle(String name) {
    return 'Hapus “$name”?';
  }

  @override
  String get deleteCategoryBody =>
      'Pengeluarannya tetap ada dan masuk ke Lainnya.';

  @override
  String get deleteCategory => 'Hapus kategori';

  @override
  String get categoryDeleted => 'Kategori dihapus';

  @override
  String categoryCreated(String name) {
    return '“$name” ditambahkan';
  }

  @override
  String get monthlyLimit => 'Batas bulanan';

  @override
  String get monthlyLimitSub => 'Lihat saat kategori melewati batas';

  @override
  String get noLimit => 'Tidak ada';

  @override
  String limitTitle(String category) {
    return '$category: batas bulanan';
  }

  @override
  String get removeLimit => 'Tanpa batas';

  @override
  String get color => 'Warna';

  @override
  String get icon => 'Ikon';

  @override
  String get catFood => 'Makan di luar';

  @override
  String get catGroceries => 'Belanja dapur';

  @override
  String get catTransport => 'Transportasi';

  @override
  String get catHome => 'Rumah & sewa';

  @override
  String get catBills => 'Tagihan';

  @override
  String get catShopping => 'Belanja';

  @override
  String get catHealth => 'Kesehatan';

  @override
  String get catFun => 'Hiburan';

  @override
  String get catCoffee => 'Kopi';

  @override
  String get catOther => 'Lainnya';

  @override
  String get budgetSection => 'Anggaran';

  @override
  String get currency => 'Mata uang';

  @override
  String get currencyNote =>
      'Saat diganti, angkanya tetap sama: tidak ada konversi.';

  @override
  String get monthlyBudget => 'Anggaran bulanan';

  @override
  String get monthlyBudgetSub => 'Yang ingin kamu belanjakan sebulan';

  @override
  String get monthlyBudgetFallbackSub => 'Dipakai di bulan tanpa pemasukan';

  @override
  String get budgetSheetHint =>
      'Semua yang ingin kamu belanjakan sebulan, termasuk sewa dan tagihan.';

  @override
  String get removeBudget => 'Tanpa anggaran';

  @override
  String get none => 'Tidak ada';

  @override
  String get startDay => 'Bulan dimulai tanggal';

  @override
  String get startDaySub => 'Misalnya tanggal gajian';

  @override
  String startDayValue(int day) {
    return 'Tanggal $day';
  }

  @override
  String get startDayTitle => 'Bulanmu dimulai tanggal…';

  @override
  String startDayPreview(String range) {
    return 'Bulan ini: $range';
  }

  @override
  String get incomeBased => 'Hitung dari pemasukan';

  @override
  String get incomeBasedSub =>
      '“Sisa” = pemasukan bulan ini dikurangi pengeluaran';

  @override
  String get reminder => 'Pengingat malam';

  @override
  String reminderSub(String time) {
    return 'Setiap hari pukul $time';
  }

  @override
  String get reminderTime => 'Waktu pengingat';

  @override
  String get reminderBlocked => 'Notifikasi untuk aplikasi ini diblokir';

  @override
  String get reminderNeedsPermission =>
      'Pengingat butuh notifikasi. Izinkan saat ponselmu bertanya.';

  @override
  String get notificationsOffTitle => 'Notifikasi nonaktif';

  @override
  String notificationsOffAndroid(String app) {
    return 'Ponselmu tidak akan bertanya lagi. Untuk menerima pengingat, izinkan notifikasi di Setelan › Aplikasi › $app › Notifikasi.';
  }

  @override
  String notificationsOffIos(String app) {
    return 'Ponselmu tidak akan bertanya lagi. Untuk menerima pengingat, izinkan notifikasi di Pengaturan › $app › Notifikasi.';
  }

  @override
  String get reminderTitle => 'Ada pengeluaran hari ini? 🐷';

  @override
  String get reminderBody1 =>
      'Catat pengeluaran hari ini dengan beberapa ketukan.';

  @override
  String get reminderBody2 =>
      'Update singkat menjaga bulanmu tetap terkendali.';

  @override
  String get reminderBody3 => 'Kopi, makan siang, belanja? Catat selagi ingat.';

  @override
  String get unlock => 'Buka';

  @override
  String get onboarding1Title => 'Tahu ke mana uangmu pergi';

  @override
  String get onboarding1Body =>
      'Catat pengeluaran dalam hitungan detik dan lihat sebulan penuh sekilas.';

  @override
  String get onboarding2Title => 'Tiga ketukan, beres';

  @override
  String get onboarding2Body =>
      'Ketik jumlah, pilih kategori, simpan. Tanggal hari ini sudah terisi.';

  @override
  String get onboarding3Title => 'Anggaran yang mengikuti ritmemu';

  @override
  String get onboarding3Body =>
      'Tetapkan anggaran bulanan dan tanggal gajian: Thrift menunjukkan berapa yang masih bisa kamu belanjakan per hari.';

  @override
  String get paywallF1 => 'Kategori sendiri tanpa batas';

  @override
  String get paywallF2 => 'Batas bulanan per kategori';

  @override
  String get paywallF3 => 'Tanpa iklan';

  @override
  String get paywallF4 => 'Dukung pengembang independen';
}
