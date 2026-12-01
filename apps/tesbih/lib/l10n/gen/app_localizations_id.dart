// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Indonesian (`id`).
class AppLocalizationsId extends AppLocalizations {
  AppLocalizationsId([String locale = 'id']) : super(locale);

  @override
  String get appTitle => 'Tasbih';

  @override
  String get navCounter => 'Tasbih';

  @override
  String get navDhikr => 'Dzikir';

  @override
  String get navStats => 'Statistik';

  @override
  String get navSettings => 'Pengaturan';

  @override
  String get today => 'Hari ini';

  @override
  String get yesterday => 'Kemarin';

  @override
  String todayOfGoal(String count, String goal) {
    return '$count / $goal';
  }

  @override
  String streakChip(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count hari beruntun',
    );
    return '$_temp0';
  }

  @override
  String ramadanDay(int day) {
    return 'Hari ke-$day Ramadan';
  }

  @override
  String get changeDhikr => 'Ganti dzikir';

  @override
  String get chooseDhikr => 'Pilih dzikir';

  @override
  String get tapHint => 'Ketuk di mana saja di sini untuk menghitung';

  @override
  String get tapAreaLabel => 'Hitung';

  @override
  String roundLabel(int round) {
    return 'Putaran $round';
  }

  @override
  String get targetReached => 'Target tercapai · Semoga Allah menerimanya';

  @override
  String get undoTooltip => 'Batalkan hitungan terakhir';

  @override
  String get reset => 'Atur ulang';

  @override
  String resetTitle(String name) {
    return 'Mulai $name dari nol?';
  }

  @override
  String get resetBody =>
      'Yang kamu hitung hari ini tetap tercatat di statistik.';

  @override
  String targetChip(String target) {
    return 'Target $target';
  }

  @override
  String get targetTitle => 'Target';

  @override
  String get targetBody =>
      'Satu putaran selesai di target, lalu hitungan berlanjut ke putaran berikutnya.';

  @override
  String get endless => 'Tanpa target';

  @override
  String get endlessBody => 'Terus menghitung, per putaran 33.';

  @override
  String get customTarget => 'Lainnya';

  @override
  String get customTargetHint => '1 sampai 9999';

  @override
  String get numberTooLow => 'Minimal 1';

  @override
  String numberTooHigh(String max) {
    return 'Maksimal $max';
  }

  @override
  String get guidedShort => 'Setelah salat';

  @override
  String get guidedTitle => 'Dzikir setelah salat';

  @override
  String get guidedSubtitle =>
      'Subhanallah, Alhamdulillah, dan Allahu Akbar masing-masing 33 kali, lalu kalimat penutup';

  @override
  String guidedStep(int step, int steps) {
    return '$step dari $steps';
  }

  @override
  String get guidedClosing => 'Untuk menggenapkan seratus';

  @override
  String get guidedAccept => 'Semoga Allah menerimanya';

  @override
  String get guidedAgain => 'Mulai lagi';

  @override
  String get dhikrTitle => 'Dzikir';

  @override
  String get presetsSection => 'Dzikir';

  @override
  String get customSection => 'Dzikirmu sendiri';

  @override
  String get counting => 'Sedang dihitung';

  @override
  String countToday(String count) {
    return '$count hari ini';
  }

  @override
  String get ramadanTitle => 'Dzikir Ramadan';

  @override
  String get ramadanBody =>
      'Doa untuk malam-malam Ramadan, terutama Lailatul Qadar.';

  @override
  String get countThis => 'Hitung ini';

  @override
  String get addCustom => 'Tambah dzikirmu sendiri';

  @override
  String customFreeLeft(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Sisa $count dzikir gratis',
      zero: 'Jatah dzikir gratis sudah habis',
    );
    return '$_temp0';
  }

  @override
  String get customEmptyBody =>
      'Tambahkan dzikirmu sendiri: nama, teks Arabnya jika mau, dan target.';

  @override
  String get newDhikr => 'Dzikir baru';

  @override
  String get editDhikr => 'Ubah dzikir';

  @override
  String get dhikrName => 'Nama';

  @override
  String get dhikrNameHint => 'mis. Ya Lathif';

  @override
  String get dhikrArabic => 'Teks Arab (opsional)';

  @override
  String get dhikrArabicHint => 'Teks Arab';

  @override
  String get deleteDhikr => 'Hapus dzikir';

  @override
  String deleteDhikrTitle(String name) {
    return 'Hapus “$name”?';
  }

  @override
  String get deleteDhikrBody =>
      'Yang sudah kamu hitung tetap tercatat di statistik.';

  @override
  String dhikrAdded(String name) {
    return '$name ditambahkan';
  }

  @override
  String get dhikrDeleted => 'Dzikir dihapus';

  @override
  String get undo => 'Urungkan';

  @override
  String get statsTitle => 'Statistik';

  @override
  String goalLeft(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count lagi menuju target harian',
    );
    return '$_temp0';
  }

  @override
  String get goalReached => 'Target harian tercapai';

  @override
  String get goalReachedToast =>
      'Target harian tercapai · Semoga Allah menerimanya';

  @override
  String get streakTile => 'Hari beruntun';

  @override
  String get bestStreakTile => 'Rekor beruntun';

  @override
  String get lifetimeTile => 'Total semua';

  @override
  String get rangeTotal => 'Total';

  @override
  String get dailyAverage => 'Rata-rata harian';

  @override
  String get activeDays => 'Hari berdzikir';

  @override
  String get bestDay => 'Hari terbaik';

  @override
  String daysCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count hari',
    );
    return '$_temp0';
  }

  @override
  String get rangeWeek => '7 hari';

  @override
  String get rangeMonth => '30 hari';

  @override
  String get chartLegend => 'Garis putus-putus: target harianmu';

  @override
  String get byDhikr => 'Per dzikir';

  @override
  String get otherDhikr => 'Dzikir yang dihapus';

  @override
  String get history => 'Riwayat';

  @override
  String get historyLockedTitle => 'Seluruh riwayat ada di Premium';

  @override
  String historyLockedBody(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: 'Versi gratis menampilkan $days hari terakhir.',
      one: 'Versi gratis hanya menampilkan hari ini.',
    );
    return '$_temp0';
  }

  @override
  String get rangeLockedBody => 'Statistik 30 hari tersedia dengan Premium.';

  @override
  String get emptyStatsTitle => 'Belum ada hitungan';

  @override
  String get emptyStatsBody =>
      'Hari-hari, rangkaian beruntun, dan totalmu akan muncul di sini setelah kamu mulai menghitung.';

  @override
  String get themesTitle => 'Tema tasbih';

  @override
  String get themesBody => 'Terang dan gelap mengikuti ponselmu.';

  @override
  String get themesPremiumNote => 'Tema tasbih tersedia dengan Premium.';

  @override
  String get themeInUse => 'Dipakai';

  @override
  String get paletteClassic => 'Emas mawar';

  @override
  String get paletteOlive => 'Kayu zaitun';

  @override
  String get paletteNight => 'Malam';

  @override
  String get paletteRose => 'Mawar';

  @override
  String get paletteEmerald => 'Zamrud';

  @override
  String get tesbihSection => 'Tasbih';

  @override
  String get dailyGoal => 'Target harian';

  @override
  String get dailyGoalSub => 'Cincin di penghitung terisi menuju target';

  @override
  String get goalBody => 'Setiap hitungan dijumlahkan, apa pun dzikirnya.';

  @override
  String get themeSetting => 'Tema tasbih';

  @override
  String get clickSound => 'Suara klik';

  @override
  String get clickSoundSub => 'Klik lembut di setiap hitungan';

  @override
  String get reminder => 'Pengingat harian';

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
  String get reminderTitle => 'Tasbih';

  @override
  String get reminderBody => 'Dzikirmu hari ini sedang menunggumu';

  @override
  String get onboarding1Title => 'Berdzikir dengan tenang';

  @override
  String get onboarding1Body =>
      'Ketuk di mana saja di bagian bawah layar: getaran lembut di setiap hitungan, getaran lebih tegas di akhir setiap putaran.';

  @override
  String get onboarding2Title => 'Dzikir setelah salat';

  @override
  String get onboarding2Body =>
      '33 Subhanallah, 33 Alhamdulillah, 33 Allahu Akbar: berlanjut dengan sendirinya.';

  @override
  String get onboarding3Title => 'Sedikit setiap hari';

  @override
  String get onboarding3Body =>
      'Target harian, hari beruntunmu, dan jika mau, pengingat yang lembut.';

  @override
  String get paywallF1 => 'Tema tasbih: kayu zaitun, malam, mawar, zamrud';

  @override
  String get paywallF2 => 'Dzikir sendiri tanpa batas';

  @override
  String get paywallF3 => 'Seluruh riwayat dan statistik 30 hari';

  @override
  String get paywallF4 => 'Tanpa iklan';

  @override
  String get dhikrSubhanallah => 'Subhanallah';

  @override
  String get dhikrSubhanallahMeaning => 'Maha Suci Allah';

  @override
  String get dhikrAlhamdulillah => 'Alhamdulillah';

  @override
  String get dhikrAlhamdulillahMeaning => 'Segala puji bagi Allah';

  @override
  String get dhikrAllahuakbar => 'Allahu Akbar';

  @override
  String get dhikrAllahuakbarMeaning => 'Allah Maha Besar';

  @override
  String get dhikrTahlil => 'La ilaha illallah';

  @override
  String get dhikrTahlilMeaning => 'Tiada Tuhan selain Allah';

  @override
  String get dhikrIstighfar => 'Astaghfirullah';

  @override
  String get dhikrIstighfarMeaning => 'Aku memohon ampun kepada Allah';

  @override
  String get dhikrSalawat => 'Allahumma shalli \'ala sayyidina Muhammad';

  @override
  String get dhikrSalawatMeaning =>
      'Ya Allah, limpahkanlah shalawat kepada junjungan kami Nabi Muhammad';

  @override
  String get dhikrHawqala => 'La haula wa la quwwata illa billah';

  @override
  String get dhikrHawqalaMeaning =>
      'Tiada daya dan kekuatan kecuali dengan pertolongan Allah';

  @override
  String get dhikrBihamdihi => 'Subhanallahi wa bihamdihi';

  @override
  String get dhikrBihamdihiMeaning =>
      'Maha Suci Allah dan segala puji bagi-Nya';

  @override
  String get dhikrAzim => 'Subhanallahil \'azhim';

  @override
  String get dhikrAzimMeaning => 'Maha Suci Allah Yang Maha Agung';

  @override
  String get dhikrHasbunallah => 'Hasbunallah wa ni\'mal wakil';

  @override
  String get dhikrHasbunallahMeaning =>
      'Cukuplah Allah bagi kami, dan Dia sebaik-baik pelindung';

  @override
  String get dhikrRahman => 'Ya Rahman, ya Rahim';

  @override
  String get dhikrRahmanMeaning =>
      'Wahai Yang Maha Pengasih, wahai Yang Maha Penyayang';

  @override
  String get dhikrAfw =>
      'Allahumma innaka \'afuwwun tuhibbul \'afwa fa\'fu \'anni';

  @override
  String get dhikrAfwMeaning =>
      'Ya Allah, sesungguhnya Engkau Maha Pemaaf dan menyukai maaf, maka maafkanlah aku';

  @override
  String get closingTehlil =>
      'La ilaha illallahu wahdahu la syarika lah, lahul mulku wa lahul hamdu wa huwa \'ala kulli syai\'in qadir';

  @override
  String get closingTehlilMeaning =>
      'Tiada Tuhan selain Allah, Yang Maha Esa, tiada sekutu bagi-Nya. Milik-Nya kerajaan dan bagi-Nya segala puji, dan Dia Maha Kuasa atas segala sesuatu.';
}
