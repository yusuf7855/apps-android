// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Indonesian (`id`).
class AppLocalizationsId extends AppLocalizations {
  AppLocalizationsId([String locale = 'id']) : super(locale);

  @override
  String get appTitle => 'Tempo';

  @override
  String get navTimer => 'Timer';

  @override
  String get navHistory => 'Riwayat';

  @override
  String get navStats => 'Statistik';

  @override
  String get navSettings => 'Pengaturan';

  @override
  String get phaseFocus => 'Fokus';

  @override
  String get phaseShortBreak => 'Istirahat singkat';

  @override
  String get phaseLongBreak => 'Istirahat panjang';

  @override
  String get titleReady => 'Siap fokus?';

  @override
  String get titleFocusing => 'Sedang fokus';

  @override
  String get titleOnBreak => 'Waktunya istirahat';

  @override
  String get titleBreakNext => 'Saatnya istirahat';

  @override
  String get titlePaused => 'Dijeda';

  @override
  String get startFocus => 'Mulai fokus';

  @override
  String get startBreak => 'Mulai istirahat';

  @override
  String get pause => 'Jeda';

  @override
  String get resume => 'Lanjutkan';

  @override
  String get skip => 'Lewati';

  @override
  String get stop => 'Selesai';

  @override
  String get skipBreak => 'Lewati istirahat';

  @override
  String get pausedLabel => 'Dijeda';

  @override
  String endsAt(String time) {
    return 'Selesai pukul $time';
  }

  @override
  String sessionOfSet(int number, int total) {
    return 'Sesi $number dari $total';
  }

  @override
  String setProgress(int done, int total) {
    return '$done dari $total selesai';
  }

  @override
  String get setDone => 'Satu putaran selesai 🎉';

  @override
  String get shortBreakHint =>
      'Berdiri, regangkan badan, lihat ke luar jendela.';

  @override
  String get longBreakHint =>
      'Satu putaran selesai. Istirahatlah dengan benar, kamu layak.';

  @override
  String get stopTitle => 'Akhiri sesi ini?';

  @override
  String get skipTitle => 'Lanjut ke istirahat?';

  @override
  String endEarlyBody(String time) {
    return '$time fokusmu akan disimpan sebagai sesi yang dihentikan lebih awal.';
  }

  @override
  String get endEarlyNothingBody =>
      'Belum sampai semenit, jadi tidak ada yang disimpan.';

  @override
  String savedPartial(String time) {
    return '$time fokus tersimpan';
  }

  @override
  String get focusDoneToast => 'Sesi selesai ✓ Saatnya istirahat.';

  @override
  String focusDoneBreakToast(int minutes) {
    return 'Sesi selesai ✓ Istirahat $minutes menitmu sudah dimulai.';
  }

  @override
  String get breakOverToast => 'Istirahat selesai. Siap untuk sesi berikutnya?';

  @override
  String get backToFocusToast => 'Kembali fokus 💪';

  @override
  String get goalReachedToast => 'Target harian tercapai! 🎉';

  @override
  String get awayTitle => 'Selama kamu pergi';

  @override
  String awayFocusDone(String time, String length) {
    return 'Sesi fokus selesai pukul $time ($length)';
  }

  @override
  String awayBreakDone(String phase, String time) {
    return '$phase selesai pukul $time';
  }

  @override
  String get today => 'Hari ini';

  @override
  String get yesterday => 'Kemarin';

  @override
  String goalProgress(int done, int goal) {
    return '$done dari $goal sesi';
  }

  @override
  String toGoal(int count) {
    return '$count sesi lagi menuju target';
  }

  @override
  String get goalReachedLine => 'Target harian tercapai 🎉';

  @override
  String get focused => 'fokus';

  @override
  String focusedTime(String time) {
    return '$time fokus';
  }

  @override
  String get streakTooltip => 'Hari berturut-turut mencapai target';

  @override
  String days(int count) {
    return '$count hari';
  }

  @override
  String sessions(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count sesi',
      zero: 'Belum ada sesi',
    );
    return '$_temp0';
  }

  @override
  String minutesShort(int minutes) {
    return '$minutes mnt';
  }

  @override
  String hoursShort(int hours) {
    return '$hours jam';
  }

  @override
  String durationHm(int hours, int minutes) {
    return '$hours jam $minutes mnt';
  }

  @override
  String get whatAreYouWorkingOn => 'Sedang mengerjakan apa?';

  @override
  String get noLabel => 'Tanpa label';

  @override
  String get addLabel => 'Tambah label';

  @override
  String get labelWork => 'Kerja';

  @override
  String get labelStudy => 'Belajar';

  @override
  String get labelReading => 'Membaca';

  @override
  String get labelWriting => 'Menulis';

  @override
  String get labelCode => 'Koding';

  @override
  String get labelCreative => 'Kreatif';

  @override
  String get newLabel => 'Baru';

  @override
  String get newLabelTitle => 'Label baru';

  @override
  String get labelNameHint => 'mis. Skripsi, Bahasa Inggris, Gitar';

  @override
  String get createLabel => 'Buat label';

  @override
  String labelCreated(String name) {
    return 'Label “$name” ditambahkan';
  }

  @override
  String get manageLabels => 'Label';

  @override
  String labelsSub(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Bawaan + $count milikmu',
      zero: 'Label bawaan, tambahkan milikmu',
    );
    return '$_temp0';
  }

  @override
  String get yourLabels => 'Label milikmu';

  @override
  String get builtInLabels => 'Bawaan';

  @override
  String get noCustomLabels => 'Kamu belum menambahkan apa pun.';

  @override
  String freeLabelsLeft(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count label kustom lagi gratis',
      zero: 'Label kustom gratis sudah habis. Tanpa batas dengan Premium.',
    );
    return '$_temp0';
  }

  @override
  String deleteLabelTitle(String name) {
    return 'Hapus “$name”?';
  }

  @override
  String get deleteLabelBody =>
      'Sesinya tetap menyimpan waktu dan tampil tanpa label.';

  @override
  String get labelDeleted => 'Label dihapus';

  @override
  String get undo => 'Urungkan';

  @override
  String get historyTitle => 'Riwayat';

  @override
  String get addSession => 'Tambah sesi';

  @override
  String get emptyHistoryTitle => 'Belum ada sesi';

  @override
  String get emptyHistoryBody =>
      'Sesi fokus yang selesai muncul di sini. Fokus tanpa ponsel? Tambahkan secara manual.';

  @override
  String get partial => 'Dihentikan awal';

  @override
  String get manualTag => 'Ditambahkan';

  @override
  String get editSessionTitle => 'Ubah sesi';

  @override
  String get newSessionTitle => 'Tambah sesi';

  @override
  String get newSessionHint => 'Fokus tanpa ponsel? Catat di sini.';

  @override
  String get startedAt => 'Mulai pukul';

  @override
  String get lengthLabel => 'Durasi';

  @override
  String get less => 'Kurangi';

  @override
  String get more => 'Tambah';

  @override
  String get previousDay => 'Hari sebelumnya';

  @override
  String get nextDay => 'Hari berikutnya';

  @override
  String get sessionUpdated => 'Sesi diperbarui';

  @override
  String get sessionAdded => 'Sesi ditambahkan';

  @override
  String get sessionDeleted => 'Sesi dihapus';

  @override
  String get deleteSession => 'Hapus sesi';

  @override
  String get deleteSessionTitle => 'Hapus sesi ini?';

  @override
  String get deleteSessionBody =>
      'Waktu fokusnya akan dihapus dari statistikmu.';

  @override
  String get errorFuture => 'Itu di masa depan.';

  @override
  String errorTooShort(int minutes) {
    return 'Sesi minimal $minutes menit.';
  }

  @override
  String errorTooLong(int hours) {
    return 'Sesi maksimal $hours jam.';
  }

  @override
  String get errorOverlap => 'Bertabrakan dengan sesi lain.';

  @override
  String get statsTitle => 'Statistik';

  @override
  String get rangeWeek => '7 hari';

  @override
  String get rangeMonth => '30 hari';

  @override
  String get rangeQuarter => '90 hari';

  @override
  String get statToday => 'Fokus hari ini';

  @override
  String get statTodaySessions => 'Sesi hari ini';

  @override
  String get statStreak => 'Runtunan target';

  @override
  String get statGoalDays => 'Hari capai target';

  @override
  String get statTotal => 'Total fokus';

  @override
  String get statAverage => 'Rata-rata harian';

  @override
  String get chartSessions => 'Sesi per hari';

  @override
  String chartLegend(int goal) {
    return 'Garis putus-putus: target $goal sesi per hari';
  }

  @override
  String chartLegendWeekly(int goal) {
    return 'Rata-rata mingguan · garis putus-putus: target $goal sesi per hari';
  }

  @override
  String get byLabelTitle => 'Fokus per label';

  @override
  String get byLabelEmpty => 'Belum ada fokus di rentang ini.';

  @override
  String get bestHoursTitle => 'Jam terbaikmu';

  @override
  String bestHoursLine(String from, String to) {
    return 'Kamu paling banyak fokus antara $from dan $to.';
  }

  @override
  String get bestHoursEmpty =>
      'Selesaikan beberapa sesi untuk melihat jam terbaikmu.';

  @override
  String get bestHoursLockedTitle => 'Temukan jam terbaikmu';

  @override
  String get bestHoursLockedBody =>
      'Lihat jam berapa kamu paling banyak fokus, selama 90 hari terakhir.';

  @override
  String get unlock => 'Buka';

  @override
  String get emptyStatsTitle => 'Belum ada statistik';

  @override
  String get emptyStatsBody =>
      'Selesaikan sesi fokus pertamamu untuk melihat minggumu.';

  @override
  String get timerSection => 'Timer';

  @override
  String get durations => 'Durasi sesi';

  @override
  String get durationsSub =>
      'Fokus · istirahat singkat · istirahat panjang (mnt)';

  @override
  String longBreakNote(int count) {
    return 'Istirahat panjang datang setiap $count sesi fokus.';
  }

  @override
  String get resetDurations => 'Kembali ke 25 / 5 / 15';

  @override
  String get dailyGoal => 'Target harian';

  @override
  String get dailyGoalSub => 'Sesi fokus per hari';

  @override
  String get goalHint =>
      'Empat sesi berarti satu pagi kerja mendalam yang mantap.';

  @override
  String goalAbout(String time) {
    return 'Sekitar $time fokus';
  }

  @override
  String get autoStartBreaks => 'Mulai istirahat otomatis';

  @override
  String get autoStartBreaksSub => 'Istirahat dimulai begitu sesi selesai.';

  @override
  String get autoStartFocus => 'Mulai fokus otomatis';

  @override
  String get autoStartFocusSub =>
      'Sesi berikutnya dimulai saat istirahat selesai, selama aplikasi terbuka.';

  @override
  String get alerts => 'Notifikasi sesi';

  @override
  String get alertsSub =>
      'Notifikasi saat sesi atau istirahat selesai, bahkan saat aplikasi ditutup.';

  @override
  String get alertsBlocked => 'Notifikasi untuk aplikasi ini nonaktif';

  @override
  String get alertsNeedPermission =>
      'Notifikasi sesi butuh izin notifikasi. Izinkan saat ponselmu bertanya.';

  @override
  String get notificationsOffTitle => 'Notifikasi nonaktif';

  @override
  String notificationsOffAndroid(String app) {
    return 'Ponselmu tidak akan bertanya lagi. Untuk menerima notifikasi sesi, izinkan notifikasi di Setelan › Aplikasi › $app › Notifikasi.';
  }

  @override
  String notificationsOffIos(String app) {
    return 'Ponselmu tidak akan bertanya lagi. Untuk menerima notifikasi sesi, izinkan notifikasi di Pengaturan › $app › Notifikasi.';
  }

  @override
  String get silentSessionHint =>
      'Notifikasi nonaktif: tidak ada pemberitahuan saat waktu habis.';

  @override
  String get allowNotifications => 'Izinkan';

  @override
  String get alertFocusDoneTitle => 'Sesi fokus selesai ✓';

  @override
  String get alertGoalTitle => 'Target harian tercapai! 🎉';

  @override
  String alertProgress(int done, int goal) {
    return '$done dari $goal hari ini.';
  }

  @override
  String alertSessionsToday(int count) {
    return '$count sesi hari ini.';
  }

  @override
  String alertBreakStarted(int minutes) {
    return 'Istirahat $minutes menitmu sudah dimulai.';
  }

  @override
  String alertBreakNext(int minutes) {
    return 'Saatnya istirahat $minutes menit.';
  }

  @override
  String alertLongBreakStarted(int minutes) {
    return 'Satu putaran selesai: nikmati istirahat $minutes menit.';
  }

  @override
  String alertLongBreakNext(int minutes) {
    return 'Satu putaran selesai: saatnya istirahat $minutes menit.';
  }

  @override
  String get alertBreakDoneTitle => 'Istirahat selesai';

  @override
  String get alertBreakDoneBody => 'Siap untuk sesi fokus berikutnya?';

  @override
  String get onboarding1Title => 'Fokus dalam sprint singkat';

  @override
  String get onboarding1Body =>
      '25 menit fokus, lalu istirahat singkat. Sederhana, dan berhasil.';

  @override
  String get onboarding2Title => 'Lihat ke mana waktumu pergi';

  @override
  String get onboarding2Body =>
      'Beri label pada sesi, pasang target harian, dan jaga runtunanmu.';

  @override
  String get onboarding3Title => 'Kami kabari saat waktunya';

  @override
  String get onboarding3Body =>
      'Notifikasi lembut saat sesi atau istirahat selesai, bahkan saat aplikasi ditutup.';

  @override
  String get paywallF1 => 'Durasi fokus dan istirahat sesukamu';

  @override
  String get paywallF2 => 'Label kustom tanpa batas';

  @override
  String get paywallF3 => 'Statistik 30 dan 90 hari + jam terbaikmu';

  @override
  String get paywallF4 => 'Tanpa iklan';
}
