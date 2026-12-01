// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Indonesian (`id`).
class AppLocalizationsId extends AppLocalizations {
  AppLocalizationsId([String locale = 'id']) : super(locale);

  @override
  String get appTitle => 'Streak';

  @override
  String get navToday => 'Hari ini';

  @override
  String get navStats => 'Statistik';

  @override
  String get navSettings => 'Pengaturan';

  @override
  String get greetingMorning => 'Selamat pagi';

  @override
  String get greetingAfternoon => 'Selamat siang';

  @override
  String get greetingEvening => 'Selamat malam';

  @override
  String get greetingNight => 'Selamat malam';

  @override
  String todayProgress(int done, int total) {
    return '$done dari $total selesai';
  }

  @override
  String get todayAllDone => 'Hari yang sempurna! 🎉';

  @override
  String get todayKeepGoing => 'Terus semangat, kamu hebat!';

  @override
  String get todayStart => 'Setiap runtunan dimulai dari satu centang.';

  @override
  String get todayNothingScheduled =>
      'Tidak ada kebiasaan terjadwal di hari ini.';

  @override
  String get restDay => 'Hari istirahat';

  @override
  String streakDays(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Runtunan $count hari',
      zero: 'Belum ada runtunan',
    );
    return '$_temp0';
  }

  @override
  String goalProgress(int count, int goal) {
    return '$count/$goal hari ini';
  }

  @override
  String markDone(String name) {
    return 'Tandai $name selesai';
  }

  @override
  String get emptyTitle => 'Tanam kebiasaan pertamamu';

  @override
  String get emptyBody =>
      'Langkah kecil setiap hari membawa hasil besar. Mulai dari satu saja.';

  @override
  String get addHabit => 'Tambah kebiasaan';

  @override
  String get newHabit => 'Kebiasaan baru';

  @override
  String get editHabit => 'Ubah kebiasaan';

  @override
  String get habitName => 'Nama';

  @override
  String get habitNameHint => 'mis. Baca 10 halaman';

  @override
  String get nameRequired => 'Beri nama kebiasaanmu';

  @override
  String get templates => 'Mulai cepat';

  @override
  String get icon => 'Ikon';

  @override
  String get color => 'Warna';

  @override
  String get lockedColor => 'Warna Premium';

  @override
  String get frequency => 'Frekuensi';

  @override
  String get everyDay => 'Setiap hari';

  @override
  String get specificDays => 'Hari tertentu';

  @override
  String get pickAtLeastOneDay => 'Pilih minimal satu hari';

  @override
  String get dailyGoal => 'Target harian';

  @override
  String timesPerDay(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count kali sehari',
      one: 'Sekali sehari',
    );
    return '$_temp0';
  }

  @override
  String get reminder => 'Pengingat';

  @override
  String get reminderOff => 'Mati';

  @override
  String get deleteHabit => 'Hapus kebiasaan';

  @override
  String get deleteConfirm =>
      'Kebiasaan ini beserta seluruh riwayatnya akan dihapus.';

  @override
  String get archive => 'Arsipkan';

  @override
  String get unarchive => 'Pulihkan';

  @override
  String get archived => 'Kebiasaan yang diarsipkan';

  @override
  String get archivedEmpty => 'Belum ada kebiasaan yang diarsipkan.';

  @override
  String get details => 'Detail';

  @override
  String get habitsSection => 'Kebiasaan';

  @override
  String get reorderHabits => 'Urutkan kebiasaan';

  @override
  String get reorderHint => 'Seret untuk mengubah urutan di layar Hari ini.';

  @override
  String get limitTitle => 'Kamu sudah mencapai batas gratis';

  @override
  String limitBody(int limit) {
    return 'Paket gratis mencakup $limit kebiasaan aktif. Upgrade ke Premium untuk kebiasaan tanpa batas, atau tonton iklan singkat untuk membuka satu slot lagi.';
  }

  @override
  String get limitPremium => 'Tanpa batas';

  @override
  String get limitWatchAd => 'Tonton iklan: +1 slot';

  @override
  String get slotUnlocked => 'Slot baru terbuka!';

  @override
  String get currentStreak => 'Runtunan saat ini';

  @override
  String get bestStreak => 'Runtunan terbaik';

  @override
  String get successRate => 'Keberhasilan 30 hari';

  @override
  String get totalDone => 'Total selesai';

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
  String get history => 'Riwayat';

  @override
  String get bestDays => 'Hari terkuatmu';

  @override
  String get less => 'Sedikit';

  @override
  String get more => 'Banyak';

  @override
  String get statsTitle => 'Statistik';

  @override
  String get lastSevenDays => '7 hari terakhir';

  @override
  String get consistency => 'Paling konsisten';

  @override
  String get statToday => 'Hari ini';

  @override
  String get statWeek => 'Minggu ini';

  @override
  String get statLongest => 'Runtunan terpanjang';

  @override
  String get statTotal => 'Selesai';

  @override
  String get trendTitle => 'Tren 30 hari';

  @override
  String get unlockStats => 'Buka statistik lengkap dengan Premium';

  @override
  String milestone(int count) {
    return '🔥 Runtunan $count hari! Pertahankan!';
  }

  @override
  String get dayComplete => 'Semua beres hari ini! 🎉';

  @override
  String get undo => 'Urungkan';

  @override
  String get progressReset => 'Progres diatur ulang';

  @override
  String get reminderBody =>
      'Saatnya menjalankan kebiasaanmu. Jaga runtunanmu!';

  @override
  String get eveningTitle => 'Jangan putuskan runtunanmu 🔥';

  @override
  String eveningBodyToday(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Masih ada $count kebiasaan yang menunggumu hari ini.',
    );
    return '$_temp0';
  }

  @override
  String get eveningBodyGeneric =>
      'Luangkan waktu sebentar untuk kebiasaan hari ini.';

  @override
  String get eveningReminder => 'Pengingat malam';

  @override
  String get eveningReminderSub =>
      'Diingatkan jika masih ada kebiasaan yang belum selesai';

  @override
  String get onboarding1Title => 'Bangun kebiasaan yang melekat';

  @override
  String get onboarding1Body =>
      'Centang kebiasaan harian dalam hitungan detik dan lihat runtunanmu terus bertambah.';

  @override
  String get onboarding2Title => 'Jangan lewatkan satu hari pun';

  @override
  String get onboarding2Body =>
      'Pengingat pintar menyapamu di waktu yang tepat, dan hanya saat diperlukan.';

  @override
  String get onboarding3Title => 'Lihat sejauh mana kemajuanmu';

  @override
  String get onboarding3Body =>
      'Statistik dan peta panas yang indah mengubah kemajuanmu jadi motivasi.';

  @override
  String get paywallF1 => 'Kebiasaan tanpa batas';

  @override
  String get paywallF2 => 'Bebas iklan selamanya';

  @override
  String get paywallF3 => 'Statistik & tren lengkap';

  @override
  String get paywallF4 => 'Semua warna terbuka';

  @override
  String get tplWater => 'Minum air';

  @override
  String get tplRead => 'Baca 10 halaman';

  @override
  String get tplWalk => 'Jalan kaki 30 menit';

  @override
  String get tplMeditate => 'Meditasi';

  @override
  String get tplWakeUp => 'Bangun pagi';

  @override
  String get tplStretch => 'Peregangan';

  @override
  String get tplJournal => 'Menulis jurnal';

  @override
  String get tplNoPhone => 'Tanpa ponsel sebelum tidur';

  @override
  String get tplVitamins => 'Minum vitamin';

  @override
  String get tplLanguage => 'Latihan bahasa';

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
  String get discardHabitTitle => 'Buang kebiasaan ini?';

  @override
  String get discardChangesTitle => 'Buang perubahan?';

  @override
  String get discardBody => 'Yang kamu isi tidak akan disimpan.';

  @override
  String get discard => 'Buang';

  @override
  String get keepEditing => 'Lanjut mengisi';

  @override
  String get habitDeleted => 'Kebiasaan dihapus';

  @override
  String get habitArchived => 'Kebiasaan diarsipkan';

  @override
  String get backToToday => 'Kembali ke hari ini';
}
