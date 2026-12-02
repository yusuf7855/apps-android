// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Turkish (`tr`).
class AppLocalizationsTr extends AppLocalizations {
  AppLocalizationsTr([String locale = 'tr']) : super(locale);

  @override
  String get appTitle => 'Hapır Hupur';

  @override
  String get play => 'Oyna';

  @override
  String get worldMeadow => 'Güneşli Çayır';

  @override
  String get worldClouds => 'Şeker Bulutlar';

  @override
  String get worldBeach => 'Güneşli Kumsal';

  @override
  String levelN(int n) {
    return 'Seviye $n';
  }

  @override
  String starsOf(int count) {
    return '3 yıldızdan $count';
  }

  @override
  String totalStars(int count) {
    return '$count yıldız';
  }

  @override
  String get win3 => 'Nefis!';

  @override
  String get win2 => 'Hapır hupur!';

  @override
  String get win1 => 'Ham!';

  @override
  String get oops => 'Hay aksi!';

  @override
  String get tryAgain => 'Yeniden dene';

  @override
  String get next => 'Sonraki';

  @override
  String get again => 'Tekrar';

  @override
  String get map => 'Harita';

  @override
  String get back => 'Geri';

  @override
  String get locked => 'Kilitli';

  @override
  String get askGrownUp => 'Bir büyüğüne sor';

  @override
  String get parentsTitle => 'Ebeveynler için';

  @override
  String get gateTitle => 'Bir büyüğüne sor';

  @override
  String gateBody(String numbers) {
    return 'Şu sayıları gir: $numbers';
  }

  @override
  String get num0 => 'sıfır';

  @override
  String get num1 => 'bir';

  @override
  String get num2 => 'iki';

  @override
  String get num3 => 'üç';

  @override
  String get num4 => 'dört';

  @override
  String get num5 => 'beş';

  @override
  String get num6 => 'altı';

  @override
  String get num7 => 'yedi';

  @override
  String get num8 => 'sekiz';

  @override
  String get num9 => 'dokuz';

  @override
  String get unlockTitle => 'Tüm dünyaları aç';

  @override
  String get unlockBody =>
      'Şeker Bulutlar ve Güneşli Kumsal: balon, tahterevalli, üfleyen bulut ve sabun köpüğüyle 24 yeni seviye. Tek seferlik ödeme: abonelik yok, reklam yok.';

  @override
  String unlockCta(String price) {
    return '$price ile aç';
  }

  @override
  String get unlocked => 'Tüm dünyalar açık. Teşekkürler!';

  @override
  String get restore => 'Satın alımı geri yükle';

  @override
  String get sound => 'Ses efektleri';

  @override
  String get language => 'Dil';

  @override
  String get systemLanguage => 'Telefonun dili';

  @override
  String get backup => 'İlerlemeyi yeni telefona taşı';

  @override
  String get privacy => 'Gizlilik politikası';

  @override
  String get terms => 'Kullanım koşulları';

  @override
  String get noAdsNote =>
      'Reklam yok. Takip yok. Hesap yok. Minikler için sevgiyle yapıldı.';

  @override
  String get credits => 'Emeği geçenler';

  @override
  String get creditsBody =>
      '3B çizimler: Microsoft Fluent Emoji (MIT Lisansı). Yazı tipi: Baloo 2 (SIL Open Font License). Arkadaşlar, manzaralar, sesler ve fizik bu oyun için yapıldı.';

  @override
  String get aboutGame =>
      '4–8 yaş için sakin bir fizik bulmacası: sarmaşıkları kes, balonları ve köpükleri patlat, tahtaları kaldır, bulutları üflet; atıştırmalık aç arkadaşa ulaşsın. Süre yok, can yok: her deneme olur.';
}
