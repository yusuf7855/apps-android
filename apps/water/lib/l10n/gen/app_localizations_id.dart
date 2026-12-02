// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Indonesian (`id`).
class AppLocalizationsId extends AppLocalizations {
  AppLocalizationsId([String locale = 'id']) : super(locale);

  @override
  String get appTitle => 'Drop';

  @override
  String get navToday => 'Hari ini';

  @override
  String get navHistory => 'Riwayat';

  @override
  String get navSettings => 'Pengaturan';

  @override
  String get headline => 'Tetap terhidrasi';

  @override
  String ofGoal(String goal) {
    return 'dari $goal';
  }

  @override
  String remaining(String amount) {
    return '$amount lagi';
  }

  @override
  String get goalReached => 'Target tercapai! 🎉';

  @override
  String get goalReachedToast =>
      'Target harian tercapai! Tubuhmu berterima kasih 💧';

  @override
  String get quickAdd => 'Tambah cepat';

  @override
  String get custom => 'Kustom';

  @override
  String get todayLog => 'Catatan hari ini';

  @override
  String get emptyLog =>
      'Belum ada catatan hari ini. Mulai dengan segelas air!';

  @override
  String get entryDeleted => 'Catatan dihapus';

  @override
  String get undo => 'Urungkan';

  @override
  String addAmount(String amount) {
    return 'Tambah $amount';
  }

  @override
  String get drink => 'Minuman';

  @override
  String get drinkWater => 'Air putih';

  @override
  String get drinkTea => 'Teh';

  @override
  String get drinkCoffee => 'Kopi';

  @override
  String get drinkJuice => 'Jus';

  @override
  String get drinkMilk => 'Susu';

  @override
  String get drinkSparkling => 'Air soda';

  @override
  String get lockedDrink => 'Minuman Premium';

  @override
  String get unlockDrinks => 'Tonton iklan: semua minuman selama 24 jam';

  @override
  String get drinksUnlocked => 'Semua minuman terbuka selama 24 jam!';

  @override
  String get cupSizeTitle => 'Ukuran gelas';

  @override
  String get cupSizeHint =>
      'Atur berapa banyak yang dicatat tombol tambah cepat ini.';

  @override
  String get cupSizesReset => 'Kembalikan ukuran bawaan';

  @override
  String get editEntry => 'Ubah catatan';

  @override
  String get entryTime => 'Waktu';

  @override
  String get entryUpdated => 'Catatan diperbarui';

  @override
  String get historyTitle => 'Riwayat';

  @override
  String get lastSevenDays => '7 hari terakhir';

  @override
  String get average => 'Rata-rata harian';

  @override
  String get goalDays => 'Hari target (30 hr)';

  @override
  String get streak => 'Runtunan target';

  @override
  String get bestDay => 'Hari terbaik';

  @override
  String get trendTitle => 'Tren 30 hari';

  @override
  String get unlockStats => 'Buka riwayat lengkap dengan Premium';

  @override
  String days(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count hari',
    );
    return '$_temp0';
  }

  @override
  String get hydrationSection => 'Hidrasi';

  @override
  String get dailyGoal => 'Target harian';

  @override
  String get unit => 'Satuan';

  @override
  String get reminders => 'Pengingat';

  @override
  String remindersSub(int hours, String start, String end) {
    return 'Tiap $hours jam, $start–$end';
  }

  @override
  String get interval => 'Interval';

  @override
  String everyHours(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Setiap $count jam',
      one: 'Setiap jam',
    );
    return '$_temp0';
  }

  @override
  String get startTime => 'Mulai';

  @override
  String get endTime => 'Sampai';

  @override
  String get goalCalcTitle => 'Sesuaikan targetmu';

  @override
  String get goalCalcBody =>
      'Beri tahu berat badanmu, kami akan menyarankan target harian yang sehat.';

  @override
  String get weight => 'Berat badan';

  @override
  String get active => 'Aku rutin berolahraga';

  @override
  String suggested(String amount) {
    return 'Saran: $amount';
  }

  @override
  String get useGoal => 'Pakai target ini';

  @override
  String get setGoal => 'Atur target';

  @override
  String get reminderTitle => 'Drop 💧';

  @override
  String get reminder1 => 'Waktunya minum segelas air.';

  @override
  String get reminder2 =>
      'Tubuhmu akan berterima kasih. Minum beberapa teguk, yuk!';

  @override
  String get reminder3 => 'Tetap fokus: air membantumu berkonsentrasi.';

  @override
  String reminderRemaining(String amount) {
    return '$amount lagi untuk mencapai target hari ini.';
  }

  @override
  String get onboarding1Title => 'Lebih banyak minum, lebih segar';

  @override
  String get onboarding1Body =>
      'Cukup minum meningkatkan energi, fokus, dan suasana hati. Drop membuatnya mudah.';

  @override
  String get onboarding2Title => 'Catat sekali ketuk';

  @override
  String get onboarding2Body =>
      'Tambahkan gelas atau botol favoritmu dengan cepat dan lihat gelombangnya naik.';

  @override
  String get onboarding3Title => 'Pengingat yang lembut';

  @override
  String get onboarding3Body =>
      'Dapatkan pengingat ramah sepanjang hari — tidak pernah setelah targetmu tercapai.';

  @override
  String get paywallF1 => 'Semua jenis minuman';

  @override
  String get paywallF2 => 'Tanpa iklan';

  @override
  String get paywallF3 => 'Riwayat lengkap & tren';

  @override
  String get paywallF4 => 'Dukung pengembang independen';

  @override
  String get quickAddHint => 'Tekan lama gelas untuk mengubah ukurannya';

  @override
  String get paywallF5 => 'Ukuran gelas pilihanmu';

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
  String get reminderWindowInvalid =>
      'Waktu mulai harus sebelum waktu selesai.';

  @override
  String get entryTimeFuture => 'Jam itu belum tiba.';
}
