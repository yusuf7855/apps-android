// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Indonesian (`id`).
class AppLocalizationsId extends AppLocalizations {
  AppLocalizationsId([String locale = 'id']) : super(locale);

  @override
  String get appTitle => 'Drift';

  @override
  String get navTonight => 'Malam ini';

  @override
  String get navHistory => 'Riwayat';

  @override
  String get navInsights => 'Wawasan';

  @override
  String get navSettings => 'Pengaturan';

  @override
  String get greetingMorning => 'Selamat pagi';

  @override
  String get greetingAfternoon => 'Selamat siang';

  @override
  String get greetingEvening => 'Selamat malam';

  @override
  String get greetingNight => 'Halo, si burung hantu';

  @override
  String get titleAsleep => 'Tidur nyenyak';

  @override
  String hoursShort(int hours) {
    return '$hours jam';
  }

  @override
  String minutesShort(int minutes) {
    return '$minutes mnt';
  }

  @override
  String durationHm(int hours, int minutes) {
    return '$hours jam $minutes mnt';
  }

  @override
  String hoursValue(String value) {
    return '$value jam';
  }

  @override
  String nights(int count) {
    return '$count malam';
  }

  @override
  String get qualityTerrible => 'Buruk sekali';

  @override
  String get qualityPoor => 'Kurang';

  @override
  String get qualityOkay => 'Lumayan';

  @override
  String get qualityGood => 'Baik';

  @override
  String get qualityGreat => 'Hebat';

  @override
  String get tagCaffeine => 'Kafein malam';

  @override
  String get tagScreen => 'Layar di kasur';

  @override
  String get tagExercise => 'Olahraga';

  @override
  String get tagAlcohol => 'Alkohol';

  @override
  String get tagStress => 'Stres';

  @override
  String get tagNap => 'Tidur siang';

  @override
  String get tagNoise => 'Bising';

  @override
  String get targetBedtime => 'Target jam tidur';

  @override
  String get targetWake => 'Target jam bangun';

  @override
  String bedtimeIn(String duration) {
    return 'Jam tidur dalam $duration';
  }

  @override
  String get bedtimeNow => 'Waktunya tidur 🌙';

  @override
  String get pastBedtime => 'Sudah lewat jam tidurmu. Saatnya bersantai 🌙';

  @override
  String get goingToBed => 'Mau tidur';

  @override
  String get logPastNight => 'Catat malam sebelumnya';

  @override
  String get sleepWellToast =>
      'Tidur nyenyak 🌙 Ketuk “Sudah bangun” besok pagi.';

  @override
  String asleepSince(String time) {
    return 'Tidur sejak $time';
  }

  @override
  String percentOfGoal(String percent) {
    return '$percent dari targetmu';
  }

  @override
  String get wentToBed => 'Mulai tidur';

  @override
  String get goalWakeUp => 'Target tercapai pukul';

  @override
  String get wokeUp => 'Sudah bangun';

  @override
  String get tooShortTitle => 'Cepat sekali';

  @override
  String tooShortBody(int minutes) {
    return 'Belum $minutes menit sejak kamu tidur. Buang malam ini?';
  }

  @override
  String get forgotWakeTitle => 'Kapan kamu bangun?';

  @override
  String get goodMorning => 'Selamat pagi! Kamu tidur';

  @override
  String get goalReached => 'Target tercapai';

  @override
  String underGoal(String duration) {
    return '$duration di bawah targetmu';
  }

  @override
  String get howDidYouSleep => 'Bagaimana tidurmu?';

  @override
  String get tagsQuestion => 'Ada yang mungkin berpengaruh?';

  @override
  String get tagsTitle => 'Tag';

  @override
  String get noteHint => 'Tambah catatan…';

  @override
  String get notePrivate => 'Pribadi: jurnal tidurmu tetap di perangkat ini';

  @override
  String get done => 'Selesai';

  @override
  String goalStreakToast(int nights) {
    return '$nights malam berturut-turut mencapai target! 🎉';
  }

  @override
  String get lastNight => 'Tadi malam';

  @override
  String get thisWeek => 'Minggu ini';

  @override
  String goalLine(String duration) {
    return 'Targetmu: $duration per malam';
  }

  @override
  String get logLastNight => 'Catat tadi malam';

  @override
  String get logLastNightBody =>
      'Lupa mengetuk? Tambahkan dalam beberapa detik.';

  @override
  String get streakTooltip => 'Malam tercatat berturut-turut';

  @override
  String get newNightTitle => 'Catat malam';

  @override
  String get editNightTitle => 'Edit malam';

  @override
  String get editBedtimeTitle => 'Kapan kamu mulai tidur?';

  @override
  String get wokeUpOn => 'Bangun pada';

  @override
  String get previousDay => 'Hari sebelumnya';

  @override
  String get nextDay => 'Hari berikutnya';

  @override
  String get bedtime => 'Tidur';

  @override
  String get wakeUp => 'Bangun';

  @override
  String asleepFor(String duration) {
    return 'Tidur $duration';
  }

  @override
  String get errorFuture => 'Malam tidak bisa di masa depan.';

  @override
  String errorTooShort(int minutes) {
    return 'Satu malam minimal $minutes menit.';
  }

  @override
  String errorTooLong(int hours) {
    return 'Lebih dari $hours jam. Periksa jamnya.';
  }

  @override
  String get errorOverlap => 'Bertumpang tindih dengan malam lain.';

  @override
  String get deleteNight => 'Hapus malam';

  @override
  String get discardChangesTitle => 'Buang perubahan?';

  @override
  String get discardBody => 'Yang kamu isi tidak akan disimpan.';

  @override
  String get discard => 'Buang';

  @override
  String get keepEditing => 'Lanjut mengisi';

  @override
  String get discardNewNightTitle => 'Buang malam ini?';

  @override
  String get deleteNightTitle => 'Hapus malam ini?';

  @override
  String get deleteNightBody =>
      'Jam, penilaian, tag, dan catatannya akan dihapus.';

  @override
  String get discardNight => 'Buang malam';

  @override
  String get nightSaved => 'Malam disimpan';

  @override
  String get nightUpdated => 'Malam diperbarui';

  @override
  String get nightDeleted => 'Malam dihapus';

  @override
  String get nightDiscarded => 'Malam dibuang';

  @override
  String get undo => 'Urungkan';

  @override
  String get historyTitle => 'Riwayat';

  @override
  String get logNight => 'Catat malam';

  @override
  String get nightsTitle => 'Malam';

  @override
  String weekSummary(String average, int met, int days) {
    return 'Rata-rata $average · target $met dari $days';
  }

  @override
  String get emptyHistoryTitle => 'Belum ada malam';

  @override
  String get emptyHistoryBody =>
      'Ketuk “Mau tidur” malam ini, atau catat malam sebelumnya.';

  @override
  String get insightsTitle => 'Wawasan';

  @override
  String get rangeWeek => '7 hari';

  @override
  String get rangeMonth => '30 hari';

  @override
  String get rangeQuarter => '90 hari';

  @override
  String get statAverage => 'Rata-rata tidur';

  @override
  String get statQuality => 'Rata-rata kualitas';

  @override
  String get statConsistency => 'Konsistensi jam tidur';

  @override
  String get statDebt => 'Utang tidur';

  @override
  String get statStreak => 'Tercatat berturut-turut';

  @override
  String get statGoalMet => 'Malam sesuai target';

  @override
  String plusMinusMinutes(int minutes) {
    return '± $minutes mnt';
  }

  @override
  String get durationTitle => 'Tidur per malam';

  @override
  String get windowTitle => 'Jam tidur & bangun';

  @override
  String usuallyBedWake(String bedtime, String wake) {
    return 'Biasanya $bedtime → $wake';
  }

  @override
  String get affectsTitle => 'Apa yang memengaruhi tidurmu';

  @override
  String affectsSubtitle(int days) {
    return 'Malammu dengan dan tanpa tiap tag ($days hari terakhir)';
  }

  @override
  String get affectsEmpty =>
      'Tambahkan tag ke beberapa malam lagi untuk melihat pola di sini.';

  @override
  String get affectsWorse => 'Malam lebih buruk dengan';

  @override
  String get affectsBetter => 'Malam lebih baik dengan';

  @override
  String get affectsLockedTitle => 'Lihat apa yang memengaruhi tidurmu';

  @override
  String get affectsLockedBody =>
      'Temukan kebiasaan mana yang menyertai malam terbaik dan terburukmu.';

  @override
  String qualityWithWithout(String withValue, String withoutValue) {
    return 'Kualitas $withValue dengan · $withoutValue tanpa';
  }

  @override
  String durationWithWithout(String withValue, String withoutValue) {
    return '$withValue dengan · $withoutValue tanpa';
  }

  @override
  String get unlock => 'Buka';

  @override
  String get emptyInsightsTitle => 'Belum ada malam';

  @override
  String get emptyInsightsBody =>
      'Catat beberapa malam dan polamu akan muncul di sini.';

  @override
  String get disclaimer =>
      'Drift adalah jurnal tidur, bukan perangkat medis. Aplikasi ini tidak mendiagnosis atau mengobati apa pun. Jika kamu khawatir dengan tidurmu, bicarakan dengan dokter.';

  @override
  String get sleepSection => 'Tidur';

  @override
  String get sleepGoal => 'Target tidur';

  @override
  String get sleepGoalSub => 'Berapa lama kamu ingin tidur tiap malam';

  @override
  String get goalHint =>
      'Kebanyakan orang dewasa merasa paling baik dengan 7–9 jam.';

  @override
  String get less => 'Kurangi';

  @override
  String get more => 'Tambah';

  @override
  String get bedtimeReminder => 'Pengingat tidur';

  @override
  String bedtimeReminderSub(int minutes, String time) {
    return '$minutes mnt sebelum jam tidur ($time)';
  }

  @override
  String bedtimeReminderAtSub(String time) {
    return 'Pada jam tidur ($time)';
  }

  @override
  String get reminderLead => 'Ingatkan';

  @override
  String leadMinutes(int minutes) {
    return '$minutes mnt';
  }

  @override
  String get atBedtime => 'Pada jam tidur';

  @override
  String leadBefore(int minutes) {
    return '$minutes mnt sebelumnya';
  }

  @override
  String get morningNudge => 'Pengingat pagi';

  @override
  String morningNudgeSub(String time) {
    return 'Pukul $time jika tadi malam belum dicatat';
  }

  @override
  String get reminderBlocked => 'Notifikasi untuk aplikasi ini nonaktif';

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
  String get notMedicalTitle => 'Bukan perangkat medis';

  @override
  String get notMedicalBody =>
      'Drift adalah jurnal. Jika kamu khawatir dengan tidurmu, bicarakan dengan dokter.';

  @override
  String bedtimeTitle(int minutes) {
    return 'Jam tidur dalam $minutes mnt 🌙';
  }

  @override
  String get bedtimeNowTitle => 'Waktunya tidur 🌙';

  @override
  String bedtimeAt(String time) {
    return 'Lampu padam pukul $time.';
  }

  @override
  String get bedtimeBody1 => 'Saatnya bersantai dan menyimpan ponsel.';

  @override
  String get bedtimeBody2 => 'Redupkan lampu dan cari posisi nyaman.';

  @override
  String get bedtimeBody3 => 'Malam yang tenang membuat tidur lebih baik.';

  @override
  String get morningTitle => 'Selamat pagi ☀️';

  @override
  String get morningBody1 =>
      'Bagaimana tidurmu? Catat tadi malam dalam beberapa detik.';

  @override
  String get morningBody2 =>
      'Ketuk untuk menambahkan tadi malam ke jurnal tidurmu.';

  @override
  String get onboarding1Title => 'Lacak tidur dengan dua ketukan';

  @override
  String get onboarding1Body =>
      '“Mau tidur” di malam hari, “Sudah bangun” di pagi hari. Nilai malammu dan tambahkan yang berpengaruh.';

  @override
  String get onboarding2Title => 'Lihat polamu';

  @override
  String get onboarding2Body =>
      'Grafik mingguan, targetmu, konsistensi, utang tidur, dan apa yang memengaruhi malammu.';

  @override
  String get onboarding3Title => 'Pengingat tidur yang lembut';

  @override
  String get onboarding3Body =>
      'Dorongan untuk bersantai sebelum tidur. Jurnal tidurmu tetap di perangkatmu.';

  @override
  String get paywallF1 => 'Apa yang memengaruhi tidurmu';

  @override
  String get paywallF2 => 'Wawasan 30 dan 90 hari';

  @override
  String get paywallF3 => 'Tren jam tidur selama berbulan-bulan';

  @override
  String get paywallF4 => 'Tanpa iklan';
}
