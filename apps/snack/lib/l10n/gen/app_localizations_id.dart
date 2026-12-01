// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Indonesian (`id`).
class AppLocalizationsId extends AppLocalizations {
  AppLocalizationsId([String locale = 'id']) : super(locale);

  @override
  String get appTitle => 'Nyam Nyam';

  @override
  String get play => 'Main';

  @override
  String get worldMeadow => 'Padang Cerah';

  @override
  String get worldClouds => 'Awan Permen';

  @override
  String get worldBeach => 'Pantai Cerah';

  @override
  String levelN(int n) {
    return 'Level $n';
  }

  @override
  String starsOf(int count) {
    return '$count dari 3 bintang';
  }

  @override
  String totalStars(int count) {
    return '$count bintang';
  }

  @override
  String get win3 => 'Lezat!';

  @override
  String get win2 => 'Enak!';

  @override
  String get win1 => 'Nyam!';

  @override
  String get oops => 'Ups!';

  @override
  String get tryAgain => 'Coba lagi';

  @override
  String get next => 'Lanjut';

  @override
  String get again => 'Lagi';

  @override
  String get map => 'Peta';

  @override
  String get back => 'Kembali';

  @override
  String get locked => 'Terkunci';

  @override
  String get askGrownUp => 'Tanya orang dewasa';

  @override
  String get parentsTitle => 'Untuk orang tua';

  @override
  String get gateTitle => 'Tanya orang dewasa';

  @override
  String gateBody(String numbers) {
    return 'Masukkan angka ini: $numbers';
  }

  @override
  String get num0 => 'nol';

  @override
  String get num1 => 'satu';

  @override
  String get num2 => 'dua';

  @override
  String get num3 => 'tiga';

  @override
  String get num4 => 'empat';

  @override
  String get num5 => 'lima';

  @override
  String get num6 => 'enam';

  @override
  String get num7 => 'tujuh';

  @override
  String get num8 => 'delapan';

  @override
  String get num9 => 'sembilan';

  @override
  String get unlockTitle => 'Buka semua dunia';

  @override
  String get unlockBody =>
      'Awan Permen dan Pantai Cerah: 24 level lagi dengan balon, jungkat-jungkit, awan peniup, dan gelembung sabun. Sekali bayar: tanpa langganan, tanpa iklan.';

  @override
  String unlockCta(String price) {
    return 'Buka seharga $price';
  }

  @override
  String get unlocked => 'Semua dunia sudah terbuka. Terima kasih!';

  @override
  String get restore => 'Pulihkan pembelian';

  @override
  String get sound => 'Efek suara';

  @override
  String get language => 'Bahasa';

  @override
  String get systemLanguage => 'Bahasa ponsel';

  @override
  String get backup => 'Pindahkan kemajuan ke ponsel baru';

  @override
  String get privacy => 'Kebijakan privasi';

  @override
  String get terms => 'Ketentuan penggunaan';

  @override
  String get noAdsNote =>
      'Tanpa iklan. Tanpa pelacakan. Tanpa akun. Dibuat dengan cinta untuk si kecil.';

  @override
  String get credits => 'Kredit';

  @override
  String get creditsBody =>
      'Gambar 3D: Microsoft Fluent Emoji (Lisensi MIT). Fon: Baloo 2 (SIL Open Font License). Para teman, pemandangan, suara, dan fisikanya dibuat untuk game ini.';

  @override
  String get aboutGame =>
      'Teka-teki fisika yang santai untuk usia 4–8 tahun: potong sulur, pecahkan balon dan gelembung, singkirkan papan, dan tiup awan agar camilan sampai ke teman yang lapar. Tanpa waktu, tanpa nyawa: setiap percobaan boleh.';
}
