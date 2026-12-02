// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Indonesian (`id`).
class AppLocalizationsId extends AppLocalizations {
  AppLocalizationsId([String locale = 'id']) : super(locale);

  @override
  String get appTitle => 'Hue';

  @override
  String get navToday => 'Hari ini';

  @override
  String get navCalendar => 'Kalender';

  @override
  String get navInsights => 'Wawasan';

  @override
  String get navSettings => 'Pengaturan';

  @override
  String get moodAwful => 'Parah';

  @override
  String get moodBad => 'Buruk';

  @override
  String get moodOkay => 'Biasa';

  @override
  String get moodGood => 'Baik';

  @override
  String get moodGreat => 'Hebat';

  @override
  String get greetingMorning => 'Selamat pagi';

  @override
  String get greetingAfternoon => 'Selamat siang';

  @override
  String get greetingEvening => 'Selamat malam';

  @override
  String get greetingNight => 'Halo, si burung hantu';

  @override
  String get howAreYou => 'Bagaimana perasaanmu?';

  @override
  String get tapToCheckIn => 'Ketuk wajah untuk mencatat';

  @override
  String get reactionGreat => 'Senang mendengarnya! ✨';

  @override
  String get reactionGood => 'Bagus, ikut senang 🙂';

  @override
  String get reactionOkay => 'Terima kasih sudah mencatat';

  @override
  String get reactionLow =>
      'Terima kasih sudah berbagi. Bersikaplah lembut pada dirimu 💛';

  @override
  String savedAt(String time) {
    return 'Tersimpan pukul $time';
  }

  @override
  String get whatsUp => 'Apa saja yang kamu lakukan?';

  @override
  String get noteHint => 'Tambah catatan…';

  @override
  String get notePrivate => 'Privat: jurnalmu tetap di perangkat ini';

  @override
  String get done => 'Selesai';

  @override
  String get thisWeek => 'Minggu ini';

  @override
  String get todayTitle => 'Hari ini';

  @override
  String averageValue(String value) {
    return 'rata-rata $value';
  }

  @override
  String get noEntriesToday => 'Catatanmu hari ini akan muncul di sini.';

  @override
  String get streakTooltip => 'Runtunan catatan';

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
  String milestoneToast(int days) {
    return 'Runtunan $days hari! 🎉';
  }

  @override
  String milestoneGentle(int days) {
    return '$days hari mencatat. Bersikaplah baik pada dirimu hari ini 💛';
  }

  @override
  String get entrySaved => 'Catatan tersimpan';

  @override
  String get entryUpdated => 'Catatan diperbarui';

  @override
  String get entryDeleted => 'Catatan dihapus';

  @override
  String get undo => 'Urungkan';

  @override
  String get newEntryTitle => 'Catatan baru';

  @override
  String get editEntryTitle => 'Edit catatan';

  @override
  String get time => 'Waktu';

  @override
  String get errorFuture => 'Catatan tidak boleh di masa depan.';

  @override
  String get tagsTitle => 'Aktivitas';

  @override
  String get deleteEntry => 'Hapus catatan';

  @override
  String get discardEntryTitle => 'Buang catatan ini?';

  @override
  String get discardChangesTitle => 'Buang perubahan?';

  @override
  String get discardBody => 'Yang kamu isi tidak akan disimpan.';

  @override
  String get discard => 'Buang';

  @override
  String get keepEditing => 'Lanjut mengisi';

  @override
  String get tagSleep => 'Tidur nyenyak';

  @override
  String get tagExercise => 'Olahraga';

  @override
  String get tagNature => 'Alam';

  @override
  String get tagFriends => 'Teman';

  @override
  String get tagFamily => 'Keluarga';

  @override
  String get tagLove => 'Cinta';

  @override
  String get tagWork => 'Kerja';

  @override
  String get tagReading => 'Membaca';

  @override
  String get tagRest => 'Istirahat';

  @override
  String get tagFood => 'Makanan enak';

  @override
  String get tagMusic => 'Musik';

  @override
  String get tagCreative => 'Kreatif';

  @override
  String get tagSelfcare => 'Merawat diri';

  @override
  String get tagUnwell => 'Kurang sehat';

  @override
  String get newTag => 'Baru';

  @override
  String get newTagTitle => 'Aktivitas baru';

  @override
  String get tagNameHint => 'Nama, mis. Yoga';

  @override
  String get createTag => 'Tambah aktivitas';

  @override
  String tagCreated(String name) {
    return '$name ditambahkan';
  }

  @override
  String get manageTags => 'Aktivitas';

  @override
  String get manageTagsSub => 'Sembunyikan bawaan, tambah atau hapus milikmu';

  @override
  String get yourTags => 'Aktivitasmu';

  @override
  String get noCustomTags => 'Kamu belum menambahkan apa pun.';

  @override
  String get builtInTags => 'Bawaan';

  @override
  String freeTagsLeft(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count aktivitas kustom lagi gratis',
      zero: 'Jatah aktivitas kustom gratis habis. Tanpa batas dengan Premium.',
    );
    return '$_temp0';
  }

  @override
  String deleteTagTitle(String name) {
    return 'Hapus “$name”?';
  }

  @override
  String get deleteTagBody =>
      'Aktivitas ini hilang dari catatanmu. Suasana hati dan catatanmu tetap ada.';

  @override
  String get tagDeleted => 'Aktivitas dihapus';

  @override
  String get calendarTitle => 'Kalender';

  @override
  String get viewMonth => 'Bulan';

  @override
  String get viewYear => 'Tahun';

  @override
  String get previousMonth => 'Sebelumnya';

  @override
  String get nextMonth => 'Berikutnya';

  @override
  String get monthEntriesTitle => 'Catatan bulan ini';

  @override
  String get noEntriesMonth => 'Belum ada catatan bulan ini.';

  @override
  String get monthAverage => 'Rata-rata bulan';

  @override
  String get daysLogged => 'Hari tercatat';

  @override
  String daysLoggedCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count hari tercatat',
    );
    return '$_temp0';
  }

  @override
  String get lockedMonthTitle => 'Lihat setiap bulan berwarna';

  @override
  String get lockedMonthBody =>
      'Catatanmu aman dan ada di daftar di bawah. Premium menampilkan semuanya di kalender.';

  @override
  String get lockedYearBody =>
      'Premium menampilkan setahun penuh dalam piksel.';

  @override
  String get unlock => 'Buka';

  @override
  String get dayEmpty => 'Tidak ada catatan di hari ini.';

  @override
  String checkIns(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count catatan',
    );
    return '$_temp0';
  }

  @override
  String get addForDay => 'Tambah catatan';

  @override
  String get insightsTitle => 'Wawasan';

  @override
  String get rangeMonth => '30 hari';

  @override
  String get rangeQuarter => '90 hari';

  @override
  String get rangeYear => 'Tahun';

  @override
  String get statStreak => 'Runtunan saat ini';

  @override
  String get statBestStreak => 'Runtunan terbaik';

  @override
  String get statCheckIns => 'Catatan';

  @override
  String get statAverage => 'Rata-rata suasana hati';

  @override
  String get trendTitle => 'Suasana hati dari waktu ke waktu';

  @override
  String get weekdayTitle => 'Per hari';

  @override
  String get distributionTitle => 'Sebaran suasana hati';

  @override
  String get liftsTitle => 'Yang membuatmu lebih baik';

  @override
  String get liftsSubtitle =>
      'Rata-rata suasana hatimu dengan dan tanpa tiap aktivitas';

  @override
  String get liftsEmpty =>
      'Tambahkan aktivitas ke beberapa catatan lagi untuk melihat polanya.';

  @override
  String get lowsTitle => 'Sering di hari yang berat';

  @override
  String get liftsLockedTitle => 'Temukan yang membuatmu lebih baik';

  @override
  String get liftsLockedBody =>
      'Lihat aktivitas apa yang menyertai hari-hari baikmu.';

  @override
  String withVsWithout(String withValue, String withoutValue) {
    return '$withValue dengan · $withoutValue tanpa';
  }

  @override
  String get emptyInsightsTitle => 'Belum ada catatan';

  @override
  String get emptyInsightsBody =>
      'Catat beberapa hari dan polamu akan muncul di sini.';

  @override
  String get disclaimer =>
      'Hue adalah jurnal pribadi, bukan alat medis atau kesehatan mental. Jika kamu sedang kesulitan, bicaralah dengan orang yang kamu percaya atau tenaga kesehatan profesional.';

  @override
  String get journalSection => 'Jurnal';

  @override
  String get reminder => 'Pengingat harian';

  @override
  String reminderSub(String time) {
    return 'Pengingat lembut pukul $time';
  }

  @override
  String get reminderTime => 'Waktu pengingat';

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
  String get notMedicalTitle => 'Bukan alat medis';

  @override
  String get notMedicalBody =>
      'Jika kamu sedang kesulitan, bicaralah dengan orang yang kamu percaya atau seorang profesional.';

  @override
  String get reminderTitle => 'Bagaimana perasaanmu? 🌤️';

  @override
  String get reminderBody1 => 'Luangkan sepuluh detik untuk menyapa dirimu.';

  @override
  String get reminderBody2 => 'Catatan singkat menjaga runtunanmu.';

  @override
  String get reminderBody3 => 'Bagaimana harimu? Tambahkan ke jurnalmu.';

  @override
  String get onboarding1Title => 'Kenali perasaanmu';

  @override
  String get onboarding1Body =>
      'Catat dengan sekali ketuk. Tambahkan aktivitas dan catatan jika mau.';

  @override
  String get onboarding2Title => 'Lihat polamu';

  @override
  String get onboarding2Body =>
      'Hari-harimu berwarna, grafik mingguan, dan apa yang membuatmu lebih baik.';

  @override
  String get onboarding3Title => 'Privat sejak awal';

  @override
  String get onboarding3Body =>
      'Jurnalmu tetap di perangkatmu. Pengingat harian yang lembut membantumu konsisten.';

  @override
  String get paywallF1 => 'Seluruh riwayat berwarna + setahun dalam piksel';

  @override
  String get paywallF2 => 'Yang membuatmu lebih baik';

  @override
  String get paywallF3 => 'Tren 90 hari dan tahunan';

  @override
  String get paywallF4 => 'Aktivitas kustom tanpa batas';

  @override
  String get paywallF5 => 'Tanpa iklan';
}
