// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Indonesian (`id`).
class AppLocalizationsId extends AppLocalizations {
  AppLocalizationsId([String locale = 'id']) : super(locale);

  @override
  String get appTitle => 'Window';

  @override
  String get navTimer => 'Timer';

  @override
  String get navHistory => 'Riwayat';

  @override
  String get navSettings => 'Pengaturan';

  @override
  String get titleFasting => 'Kamu sedang puasa';

  @override
  String get titleEating => 'Jendela makan';

  @override
  String get titleReady => 'Siap berpuasa?';

  @override
  String get changePlan => 'Ganti rencana';

  @override
  String get elapsed => 'Berlalu';

  @override
  String get eatingWindow => 'Jendela makan';

  @override
  String get yourPlan => 'Rencanamu';

  @override
  String get timeToFast => 'Waktunya puasa';

  @override
  String get readyWhenYouAre => 'Mulai kapan pun kamu siap';

  @override
  String nextFastAt(String time) {
    return 'Puasa berikutnya pukul $time';
  }

  @override
  String percentOfGoal(String percent) {
    return '$percent dari target';
  }

  @override
  String get goalReached => 'Target tercapai! 🎉';

  @override
  String get started => 'Mulai';

  @override
  String get goal => 'Target';

  @override
  String get left => 'Sisa';

  @override
  String get extra => 'Tambahan';

  @override
  String get plan => 'Rencana';

  @override
  String get eating => 'Makan';

  @override
  String get streak => 'Runtunan';

  @override
  String get startFast => 'Mulai puasa';

  @override
  String get endFast => 'Akhiri puasa';

  @override
  String get editStart => 'Ubah waktu mulai';

  @override
  String fastStartedToast(String time) {
    return 'Puasa dimulai. Target pukul $time';
  }

  @override
  String fastCompleteToast(String duration) {
    return 'Puasa selesai: $duration. Kerja bagus! 🎉';
  }

  @override
  String fastEndedToast(String duration) {
    return 'Puasa berakhir setelah $duration';
  }

  @override
  String goalReachedToast(String goal) {
    return 'Kamu mencapai target $goal! 🎉';
  }

  @override
  String get endEarlyTitle => 'Akhiri puasa lebih awal?';

  @override
  String endEarlyBody(String elapsed, String goal) {
    return 'Kamu sudah berpuasa $elapsed dari target $goal. Puasa ini akan disimpan sebagai belum tercapai.';
  }

  @override
  String get stagesTitle => 'Tahapan puasa';

  @override
  String stageRange(int from, int to) {
    return '$from–$to jam';
  }

  @override
  String stageFrom(int from) {
    return '$from+ jam';
  }

  @override
  String get stageNow => 'Sekarang';

  @override
  String get stageDigestingTitle => 'Mencerna';

  @override
  String get stageDigestingBody =>
      'Tubuhmu masih sibuk dengan makanan terakhirmu.';

  @override
  String get stageSettlingTitle => 'Penyesuaian';

  @override
  String get stageSettlingBody =>
      'Pencernaan mulai tenang. Rasa lapar bisa datang bergelombang; air, teh, atau kopi hitam bisa membantu.';

  @override
  String get stageFastingTitle => 'Puasa';

  @override
  String get stageFastingBody =>
      'Banyak orang merasa lapar mereda di sekitar waktu ini. Terus minum air.';

  @override
  String get stageDeepTitle => 'Puasa dalam';

  @override
  String get stageDeepBody =>
      'Kamu sudah melewati batas klasik 16 jam. Dengarkan tubuhmu.';

  @override
  String get stageExtendedTitle => 'Puasa panjang';

  @override
  String get stageExtendedBody =>
      'Puasa panjang tidak cocok untuk semua orang. Berhentilah jika kamu merasa tidak enak badan.';

  @override
  String get disclaimer =>
      'Hanya untuk informasi, bukan nasihat medis. Konsultasikan dengan dokter sebelum berpuasa jika kamu hamil atau menyusui, menderita diabetes atau kondisi medis lain, sedang minum obat, atau pernah mengalami gangguan makan.';

  @override
  String get choosePlan => 'Pilih rencanamu';

  @override
  String get planGentle => 'Awal yang ringan';

  @override
  String get planEasy => 'Mudah';

  @override
  String get planPopular => 'Paling populer';

  @override
  String get planIntermediate => 'Menengah';

  @override
  String get planAdvanced => 'Lanjutan';

  @override
  String get planOmad => 'Sekali makan sehari';

  @override
  String get planCustom => 'Kustom';

  @override
  String get planCustomDesc => 'Jam pilihanmu sendiri';

  @override
  String get customPlanTitle => 'Rencana kustom';

  @override
  String get usePlan => 'Gunakan rencana ini';

  @override
  String planChangedToast(String plan) {
    return 'Rencana diganti ke $plan';
  }

  @override
  String fastHoursLabel(int hours) {
    return '$hours jam puasa';
  }

  @override
  String eatHoursLabel(int hours) {
    return '$hours jam makan';
  }

  @override
  String get editStartTitle => 'Ubah waktu mulai';

  @override
  String get editFastTitle => 'Ubah puasa';

  @override
  String get start => 'Mulai';

  @override
  String get end => 'Selesai';

  @override
  String durationOfGoal(String duration, String goal) {
    return '$duration dari $goal';
  }

  @override
  String get completed => 'Tercapai';

  @override
  String get notCompleted => 'Belum tercapai';

  @override
  String get errorEndBeforeStart => 'Waktu selesai harus setelah waktu mulai.';

  @override
  String get errorFuture => 'Waktu tidak boleh di masa depan.';

  @override
  String get errorOverlap => 'Bertabrakan dengan puasa lain.';

  @override
  String get deleteFast => 'Hapus puasa';

  @override
  String get discardFast => 'Batalkan puasa ini';

  @override
  String get deleteFastTitle => 'Hapus puasa ini?';

  @override
  String get deleteFastBody => 'Puasa ini akan dihapus dari riwayatmu.';

  @override
  String get discardFastBody => 'Timer berhenti dan puasa ini tidak disimpan.';

  @override
  String get fastDeleted => 'Puasa dihapus';

  @override
  String get fastUpdated => 'Puasa diperbarui';

  @override
  String get undo => 'Urungkan';

  @override
  String get historyTitle => 'Riwayat';

  @override
  String get rangeWeek => '7 hari';

  @override
  String get rangeMonth => '30 hari';

  @override
  String get rangeQuarter => '90 hari';

  @override
  String get rangeAll => 'Semua';

  @override
  String get statStreak => 'Runtunan saat ini';

  @override
  String get statLongest => 'Puasa terlama';

  @override
  String get statAverage => 'Rata-rata puasa';

  @override
  String get statSuccess => 'Target tercapai';

  @override
  String get lastSevenDays => '7 hari terakhir';

  @override
  String get lastThirtyDays => '30 hari terakhir';

  @override
  String get fastsTitle => 'Puasamu';

  @override
  String get emptyHistoryTitle => 'Belum ada puasa';

  @override
  String get emptyHistoryBody =>
      'Selesaikan puasa pertamamu dan puasa itu akan muncul di sini.';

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
  String hoursValue(String hours) {
    return '$hours jam';
  }

  @override
  String get fastingSection => 'Puasa';

  @override
  String get notifyComplete => 'Notifikasi puasa selesai';

  @override
  String get notifyCompleteSub => 'Saat kamu mencapai target';

  @override
  String get notifyHalfway => 'Semangat di tengah jalan';

  @override
  String get notifyHalfwaySub => 'Dorongan kecil di tengah puasa';

  @override
  String get notifyStart => 'Pengingat waktu puasa';

  @override
  String get notifyStartSub => 'Saat jendela makanmu berakhir';

  @override
  String get notifCompleteTitle => 'Puasa selesai 🎉';

  @override
  String notifCompleteBody(String goal) {
    return 'Kamu mencapai target $goal. Akhiri puasamu kapan pun kamu siap.';
  }

  @override
  String get notifHalfwayTitle => 'Sudah setengah jalan 💪';

  @override
  String notifHalfwayBody(String done, String left) {
    return '$done terlewati, tinggal $left. Kamu pasti bisa.';
  }

  @override
  String get notifStartTitle => 'Waktunya mulai puasa';

  @override
  String notifStartBody(String plan) {
    return 'Jendela makan $plan kamu sudah berakhir. Ketuk untuk memulai timer.';
  }

  @override
  String get onboarding1Title => 'Puasa jadi mudah';

  @override
  String get onboarding1Body =>
      'Mulai puasa dengan sekali ketuk dan lihat cincin progresmu terisi.';

  @override
  String get onboarding2Title => 'Temukan jendelamu';

  @override
  String get onboarding2Body =>
      '13:11, 16:8, 18:6, atau sekali makan sehari. Ganti rencana kapan saja.';

  @override
  String get onboarding3Title => 'Pengingat yang lembut';

  @override
  String get onboarding3Body =>
      'Kami akan memberi tahu saat puasamu selesai. Datamu tetap di perangkatmu.';

  @override
  String get paywallF1 => 'Semua rencana: 18:6, 20:4, dan OMAD';

  @override
  String get paywallF2 => 'Jam puasa kustom';

  @override
  String get paywallF3 => 'Riwayat dan statistik lengkap';

  @override
  String get paywallF4 => 'Tanpa iklan';

  @override
  String get reminderBlocked => 'Notifikasi untuk aplikasi ini diblokir';

  @override
  String get reminderNeedsPermission =>
      'Peringatan puasa butuh notifikasi. Izinkan saat ponselmu bertanya.';

  @override
  String get notificationsOffTitle => 'Notifikasi nonaktif';

  @override
  String notificationsOffAndroid(String app) {
    return 'Ponselmu tidak akan bertanya lagi. Untuk menerima peringatan puasa, izinkan notifikasi di Setelan › Aplikasi › $app › Notifikasi.';
  }

  @override
  String notificationsOffIos(String app) {
    return 'Ponselmu tidak akan bertanya lagi. Untuk menerima peringatan puasa, izinkan notifikasi di Pengaturan › $app › Notifikasi.';
  }

  @override
  String fastStartedNoAlerts(String time) {
    return 'Puasa dimulai. Notifikasi nonaktif, jadi tidak ada peringatan pukul $time.';
  }
}
