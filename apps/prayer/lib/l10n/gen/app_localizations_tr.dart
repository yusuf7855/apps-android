// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Turkish (`tr`).
class AppLocalizationsTr extends AppLocalizations {
  AppLocalizationsTr([String locale = 'tr']) : super(locale);

  @override
  String get navToday => 'Bugün';

  @override
  String get navTimes => 'Vakitler';

  @override
  String get navVerses => 'Ayetler';

  @override
  String get navSettings => 'Ayarlar';

  @override
  String get onboarding1Title => 'Namaz vakitleri her an yanınızda';

  @override
  String get onboarding1Body =>
      'Diyanet, Müslüman Dünya Birliği, Kemenag ve diğer yöntemlerle telefonunuzda hesaplanır. İnternet olmadan, dünyanın her yerinde çalışır.';

  @override
  String get onboarding2Title => 'Hiçbir vakti kaçırmayın';

  @override
  String get onboarding2Body =>
      'Vakit girince nazik bir bildirim, isterseniz öncesinde bir hatırlatma ve her gün Kur\'an\'dan bir ayet.';

  @override
  String get onboarding3Title => 'Her gün bir ayet';

  @override
  String get onboarding3Body =>
      'Her sabah kilit ekranınıza Kur\'an\'dan farklı bir ayet gelsin; Arapçası ve mealiyle. Ramazan\'da ise ayın her günü için ayrı bir ayet.';

  @override
  String get paywallF1 => 'Sınırsız favori ayet';

  @override
  String get paywallF2 => 'Günde üç ayete kadar';

  @override
  String get paywallF3 => 'Reklamsız';

  @override
  String get paywallF4 =>
      'Bağımsız bir uygulamaya destek — namaz vakitleri her zaman ücretsiz';

  @override
  String get prayerFajr => 'İmsak';

  @override
  String get prayerSunrise => 'Güneş';

  @override
  String get prayerDhuhr => 'Öğle';

  @override
  String get prayerAsr => 'İkindi';

  @override
  String get prayerMaghrib => 'Akşam';

  @override
  String get prayerIsha => 'Yatsı';

  @override
  String get imsakLabel => 'İmsak';

  @override
  String get iftarLabel => 'İftar';

  @override
  String get hijriMonths =>
      'Muharrem|Safer|Rebiülevvel|Rebiülahir|Cemaziyelevvel|Cemaziyelahir|Recep|Şaban|Ramazan|Şevval|Zilkade|Zilhicce';

  @override
  String hijriDate(int day, String month, int year) {
    return '$day $month $year';
  }

  @override
  String get compassPoints => 'K|KD|D|GD|G|GB|B|KB';

  @override
  String nextPrayerIn(String prayer) {
    return '$prayer vaktine kalan';
  }

  @override
  String get iftarIn => 'İftara kalan';

  @override
  String get imsakIn => 'İmsaka kalan';

  @override
  String atTime(String time) {
    return 'Saat $time';
  }

  @override
  String get changeCity => 'Şehri değiştir';

  @override
  String get nowBadge => 'şimdi';

  @override
  String get notifyOn => 'Bildirim açık';

  @override
  String get notifyOff => 'Bildirim kapalı';

  @override
  String notifyOnToast(String prayer) {
    return '$prayer için bildirim gelecek';
  }

  @override
  String notifyOffToast(String prayer) {
    return '$prayer için bildirim gelmeyecek';
  }

  @override
  String get monthlyTimes => 'Aylık vakitler';

  @override
  String get highLatitudeNote => 'Bu mevsimde imsak ve yatsı tahminidir';

  @override
  String get highLatitudeTitle => 'Yüksek enlemde vakitler';

  @override
  String get highLatitudeBody =>
      'Bu bölgede yaz ortasında gökyüzü tam kararmadığı için imsak ve yatsı tan ve şafak ile belirlenemez; yüksek enlem kuralıyla tahmin edilir (Ayarlar). Yerel caminizin yayımladığı bir takvim varsa onu esas alın; her vakti Ayarlar\'dan birkaç dakika kaydırabilirsiniz.';

  @override
  String get verseOfTheDay => 'Günün ayeti';

  @override
  String ramadanVerseTitle(int day) {
    return 'Ramazan\'ın $day. günü ayeti';
  }

  @override
  String get qiblaTitle => 'Kıble';

  @override
  String qiblaSummary(int degrees, String direction, String km) {
    return '$degrees° $direction · Kâbe\'ye $km km';
  }

  @override
  String qiblaDistance(String km) {
    return 'Kâbe\'ye $km km';
  }

  @override
  String get qiblaHowTo =>
      'Açı, gerçek kuzeyden saat yönünde ölçülür. Bu cihazda pusula bulunamadı; kuzeyi bir pusulayla (ya da güneşle) bulup bu açıya dönün.';

  @override
  String get notifPromptTitle => 'Vakit girince haber verelim mi?';

  @override
  String notifPromptBody(String city) {
    return '$city için her vakit girdiğinde bir bildirim, sabahları da bir ayet. Hepsini Ayarlar\'dan tek tek değiştirebilirsiniz.';
  }

  @override
  String get notifPromptAction => 'Bildirimleri aç';

  @override
  String get notifDeniedToast =>
      'Bildirimler kapalı. Telefonunuzun ayarlarından açabilirsiniz.';

  @override
  String get notNow => 'Şimdi değil';

  @override
  String get exactTitle => 'Her vakit dakikası dakikasına';

  @override
  String get exactBody =>
      'Android, pil tasarrufu için bildirimleri birkaç dakika geciktirebilir. Vakit bildirimlerinin tam zamanında gelmesi için \"Alarmlar ve hatırlatıcılar\" iznini verin.';

  @override
  String get exactAction => 'İzin ver';

  @override
  String ramadanDay(int day) {
    return 'Ramazan\'ın $day. günü';
  }

  @override
  String get ramadanEve => 'Ramazan yarın başlıyor — ilk sahur bu gece';

  @override
  String ramadanInDays(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: 'Ramazan\'a $days gün',
      one: 'Ramazan yarın',
    );
    return '$_temp0';
  }

  @override
  String ramadanStarts(String date) {
    return 'İlk oruç: $date. Sahur önceki gece.';
  }

  @override
  String get ramadanApproximate =>
      'Tahmini tarih — ilan edilince bir gün kayabilir';

  @override
  String get qadrTonight => 'Bu gece Kadir Gecesi';

  @override
  String get qadrNight => 'Bu gece Kadir Gecesi';

  @override
  String get iftarDuaTitle => 'İftar duası';

  @override
  String get iftarDuaTransliteration =>
      'Allâhümme leke sumtü ve bike âmentü ve aleyke tevekkeltü ve alâ rızkıke eftartü.';

  @override
  String get iftarDuaMeaning =>
      'Allah\'ım! Senin rızan için oruç tuttum, sana inandım, sana güvendim ve senin rızkınla orucumu açtım.';

  @override
  String get eidTitle => 'Bayramınız mübarek olsun';

  @override
  String get eidBody =>
      'Allah oruçlarınızı ve dualarınızı kabul etsin. Sevdiklerinizle nice bayramlara.';

  @override
  String get imsakiyeTitle => 'İmsakiye';

  @override
  String imsakiyeYear(int year) {
    return 'Ramazan $year';
  }

  @override
  String get thisMonth => 'Bu ay';

  @override
  String imsakiyeSummary(String start, String eid) {
    return 'İlk oruç $start · Bayram $eid';
  }

  @override
  String get imsakiyeFooter =>
      'İmsak sütunundaki vakitte yemeyi bırakın, iftar vaktinde orucunuzu açın. Vakitler seçtiğiniz hesaplama yöntemine ve ayarlarınıza göredir.';

  @override
  String get colDay => 'Gün';

  @override
  String get colHijri => 'Hicri';

  @override
  String get colSunrise => 'Güneş';

  @override
  String get setupTitle => 'Nerede namaz kılıyorsunuz?';

  @override
  String get setupBody =>
      'Vakitleri görmek için şehrinizi seçin. Hesaplama telefonunuzda yapılır — hesap yok, konum takibi yok.';

  @override
  String get cityPickerTitle => 'Şehrinizi seçin';

  @override
  String get citySearchHint => 'Şehir ya da ilçe ara';

  @override
  String get useMyLocation => 'Konumumu kullan';

  @override
  String get useMyLocationHint =>
      'Bir kez, yaklaşık olarak — yalnızca şehrinizi bulmak için';

  @override
  String get recentCities => 'Son seçilenler';

  @override
  String get popularCities => 'Büyük şehirler';

  @override
  String get searchResults => 'Sonuçlar';

  @override
  String noCityFound(String query) {
    return '\"$query\" adında bir yer yok. Yakındaki büyük bir şehri deneyin.';
  }

  @override
  String get locationDenied =>
      'Tekrar deneyebilir ya da şehrinizi aşağıdaki listeden seçebilirsiniz.';

  @override
  String get locationOffTitle => 'Konum servisi kapalı';

  @override
  String get locationDisabledBody =>
      'Telefonunuzun konum servisi kapalı. Ayarlar\'dan açabilir ya da şehrinizi listeden seçebilirsiniz.';

  @override
  String get locationDeniedForeverBody =>
      'Bu uygulamanın konum izni kapalı. Ayarlar\'dan izin verebilir ya da şehrinizi listeden seçebilirsiniz.';

  @override
  String get locationFailed =>
      'Telefonunuz şu an konum bilgisi alamadı. Şehrinizi listeden seçmeniz yeterli, bir dakikanızı bile almaz.';

  @override
  String get openSettings => 'Ayarları aç';

  @override
  String get versesTitle => 'Ayetler';

  @override
  String get favoritesTab => 'Kaydedilenler';

  @override
  String get allVersesTab => 'Tümü';

  @override
  String favoritesCount(int count, int max) {
    return '$count/$max kaydedildi';
  }

  @override
  String get favoritesUnlimited => 'Sınırsız';

  @override
  String get favoritesEmptyTitle => 'Henüz kaydedilen ayet yok';

  @override
  String get favoritesEmptyBody =>
      'Bir ayetteki kalbe dokunun, burada saklansın.';

  @override
  String favoritesLimit(int max) {
    return 'Ücretsiz olarak $max ayet kaydedebilirsiniz.';
  }

  @override
  String get themeAll => 'Tümü';

  @override
  String get themeMercy => 'Rahmet';

  @override
  String get themeHope => 'Ümit';

  @override
  String get themePatience => 'Sabır';

  @override
  String get themeGratitude => 'Şükür';

  @override
  String get themeDua => 'Dua';

  @override
  String get themeRemembrance => 'Zikir';

  @override
  String get themePrayer => 'Namaz';

  @override
  String get themeTrust => 'Tevekkül';

  @override
  String get themeForgiveness => 'Bağışlanma';

  @override
  String get themeCharacter => 'Güzel ahlak';

  @override
  String get themeFamily => 'Aile';

  @override
  String get themeQuran => 'Kur\'an';

  @override
  String relatedVerses(String theme) {
    return 'Diğer ayetler: $theme';
  }

  @override
  String get verseTitle => 'Ayet';

  @override
  String get verseFavorite => 'Kaydet';

  @override
  String get verseUnfavorite => 'Kaydedilenlerden çıkar';

  @override
  String get verseSaved => 'Kaydedildi';

  @override
  String get verseCopy => 'Kopyala';

  @override
  String get verseCopied => 'Kopyalandı';

  @override
  String get verseShare => 'Paylaş';

  @override
  String get verseSourceNote =>
      'Arapça: Tanzil Kur\'an Metni (Osmanî, tanzil.net, CC BY 3.0). Mealler: Elmalılı Hamdi Yazır (Türkçe), M. M. Pickthall (İngilizce), Kemenag RI (Endonezce).';

  @override
  String shareSources(String translator) {
    return 'Arapça: Tanzil.net · Meal: $translator';
  }

  @override
  String get translatorYazir => 'Elmalılı Hamdi Yazır';

  @override
  String get translatorPickthall => 'M. M. Pickthall';

  @override
  String get translatorKemenag => 'Kemenag RI';

  @override
  String get settingsTimes => 'Namaz vakitleri';

  @override
  String get settingsCity => 'Şehir';

  @override
  String get settingsCityNone => 'Seçilmedi';

  @override
  String get settingsMethod => 'Hesaplama yöntemi';

  @override
  String get methodHint =>
      'İmsak / yatsı açıları. Caminizin ya da cemaatinizin uyduğunu seçin.';

  @override
  String get settingsAsr => 'İkindi';

  @override
  String get madhabStandard => 'Asr-ı evvel (Şâfiî, Mâlikî, Hanbelî)';

  @override
  String get madhabHanafi => 'Asr-ı sânî (Hanefî, daha geç)';

  @override
  String get settingsHighLatitude => 'Yüksek enlem kuralı';

  @override
  String get highLatAuto => 'Otomatik';

  @override
  String get highLatMiddle => 'Gecenin yarısı';

  @override
  String get highLatSeventh => 'Gecenin yedide biri';

  @override
  String get highLatAngle => 'Şafak açısı';

  @override
  String get settingsAdjustments => 'Dakika ayarları';

  @override
  String get settingsAdjustmentsNone => 'Yok';

  @override
  String get adjustmentsHint =>
      'Bir vakti en fazla 10 dakika kaydırın, örneğin mahallenizdeki camiye uymak için. Bildirimler de buna göre gelir.';

  @override
  String get adjustLess => 'Bir dakika erken';

  @override
  String get adjustMore => 'Bir dakika geç';

  @override
  String get adjustReset => 'Tümünü sıfırla';

  @override
  String get settingsHijri => 'Hicri tarih';

  @override
  String get hijriHint =>
      'Hicri tarih Ümmü\'l-Kurâ takvimine göredir. Ülkenizde ay bir gün önce ya da sonra görülüyorsa buradan ayarlayın.';

  @override
  String get hijriNoAdjustment => 'Ümmü\'l-Kurâ';

  @override
  String hijriDays(String days) {
    return '$days gün';
  }

  @override
  String get settingsMeal => 'Meal dili';

  @override
  String get mealHint =>
      'Arapça metin her zaman gösterilir; altındaki meali seçin.';

  @override
  String get mealTr => 'Türkçe';

  @override
  String get mealEn => 'English';

  @override
  String get mealId => 'Bahasa Indonesia';

  @override
  String get settingsMore => 'Diğer';

  @override
  String get settingsNotifications => 'Bildirimler';

  @override
  String get settingsNotificationsSubtitle =>
      'Vakitler, hatırlatmalar, günün ayeti, Ramazan';

  @override
  String get sourcesTitle => 'Kaynaklar ve lisanslar';

  @override
  String get sourcesSubtitle => 'Kur\'an metni, mealler, şehirler, hesaplama';

  @override
  String get methodDiyanet => 'Diyanet İşleri Başkanlığı';

  @override
  String get methodMwl => 'Müslüman Dünya Birliği';

  @override
  String get methodIsna => 'ISNA (Kuzey Amerika)';

  @override
  String get methodEgypt => 'Mısır Genel Ölçüm Kurumu';

  @override
  String get methodKarachi => 'Karaçi İslami İlimler Üniversitesi';

  @override
  String get methodUmmAlQura => 'Ümmü\'l-Kurâ (Mekke)';

  @override
  String get methodKemenag => 'Kemenag (Endonezya)';

  @override
  String get methodSingapore => 'MUIS / JAKIM (Singapur, Malezya)';

  @override
  String get methodUoif => 'UOIF (Fransa, 12°)';

  @override
  String get methodMoonsighting => 'Moonsighting Committee';

  @override
  String get methodDubai => 'Dubai (BAE)';

  @override
  String get methodQatar => 'Katar';

  @override
  String get methodKuwait => 'Kuveyt';

  @override
  String get methodGulf => 'Körfez bölgesi';

  @override
  String get methodJordan => 'Ürdün';

  @override
  String get methodMorocco => 'Fas';

  @override
  String get methodTunisia => 'Tunus';

  @override
  String get methodAlgeria => 'Cezayir';

  @override
  String get methodRussia => 'Rusya (DUM)';

  @override
  String get methodPortugal => 'Portekiz (CIL)';

  @override
  String get methodTehran => 'Tahran (Jeofizik)';

  @override
  String get notifPrayerTimes => 'Namaz vakitleri';

  @override
  String get notifBefore => 'Önce';

  @override
  String get notifBeforeNone => 'Hatırlatma yok';

  @override
  String minutesBefore(int minutes) {
    return '$minutes dk önce';
  }

  @override
  String minutesShort(int minutes) {
    return '$minutes dk';
  }

  @override
  String get notifSound => 'Ses';

  @override
  String get notifSoundHint => 'Vakit girince';

  @override
  String get soundSystem => 'Telefonun sesi';

  @override
  String get soundChime => 'Yumuşak çan';

  @override
  String get soundSilent => 'Sessiz';

  @override
  String get notifVerse => 'Günün ayeti';

  @override
  String get notifVerseDaily => 'Günün ayeti';

  @override
  String get notifVerseHint => 'Arapçası ve meali, okumak için dokunun';

  @override
  String notifVerseSlot(int number) {
    return '$number. ayet';
  }

  @override
  String get notifVerseExtra => 'Bir ayet daha';

  @override
  String get notifRamadan => 'Ramazan';

  @override
  String get notifSahur => 'Sahur alarmı';

  @override
  String notifSahurHint(int minutes) {
    return 'İmsaktan $minutes dakika önce';
  }

  @override
  String get notifSahurBefore => 'Ne kadar önce';

  @override
  String get notifIftar => 'İftar';

  @override
  String get notifIftarHint => 'Oruç açma vakti gelince';

  @override
  String get notifEid => 'Bayram tebriği';

  @override
  String get notifOffBanner =>
      'Bu uygulamanın bildirimleri kapalı, hiçbir bildirim gelmeyecek.';

  @override
  String notifUntil(String date) {
    return 'Bildirimler $date tarihine kadar ayarlı.';
  }

  @override
  String get notifIosHint =>
      'iPhone ileriye dönük sınırlı sayıda bildirim tutar; devam etmeleri için uygulamayı ara sıra açın.';

  @override
  String notifPrayerTitle(String prayer, String city, String time) {
    return '$prayer vakti — $city $time';
  }

  @override
  String get notifBodyFajr => 'Sabah namazının vakti girdi.';

  @override
  String get notifBodySunrise => 'Güneş doğdu; sabah namazının vakti çıktı.';

  @override
  String get notifBodyPrayer => 'Namaz vakti girdi.';

  @override
  String notifPreAlertTitle(String prayer, int minutes) {
    return '$prayer vaktine $minutes dakika';
  }

  @override
  String notifPreAlertBody(String city, String time) {
    return '$city · $time';
  }

  @override
  String get notifSahurTitle => 'Sahur vakti';

  @override
  String notifSahurBody(int minutes, String time, String city) {
    return 'İmsaka $minutes dakika kaldı; $city için imsak saat $time. Hayırlı sahurlar!';
  }

  @override
  String notifIftarTitle(String city, String time) {
    return 'İftar vakti — $city $time';
  }

  @override
  String get notifIftarBody => 'Allah kabul etsin. Hayırlı iftarlar!';

  @override
  String notifVerseTitle(String reference) {
    return 'Günün ayeti · $reference';
  }

  @override
  String get notifRenewTitle => 'Vakit bildirimleri devam etsin';

  @override
  String notifRenewBody(String until) {
    return 'Bildirimler $until tarihine kadar ayarlı. Devam etmeleri için uygulamayı bir kez açmanız yeterli.';
  }

  @override
  String get channelPrayer => 'Namaz vakitleri';

  @override
  String get channelPrayerDescription => 'Her vakit girdiğinde';

  @override
  String get channelReminder => 'Vakit öncesi hatırlatmalar';

  @override
  String get channelReminderDescription => 'Vakitten birkaç dakika önce';

  @override
  String get channelRamadan => 'Ramazan';

  @override
  String get channelRamadanDescription => 'Sahur, iftar ve bayram';

  @override
  String get channelVerse => 'Günün ayeti';

  @override
  String get channelVerseDescription => 'Her gün Kur\'an\'dan bir ayet';

  @override
  String get srcTanzil => 'Kur\'an metni — Tanzil Projesi';

  @override
  String get srcTanzilBody =>
      'Tanzil Kur\'an Metni (Osmanî), © 2007–2026 Tanzil Projesi, CC BY 3.0. Olduğu gibi gösterilir, hiçbir şekilde değiştirilmez.';

  @override
  String get srcMeals => 'Mealler';

  @override
  String get srcMealsBody =>
      'Türkçe: Elmalılı Hamdi Yazır (kamu malı). İngilizce: Mohammed Marmaduke Pickthall, 1930 (kamu malı). Endonezce: Kementerian Agama Republik Indonesia. api.alquran.cloud üzerinden.';

  @override
  String get srcTimes => 'Vakit hesabı';

  @override
  String get srcTimesBody =>
      'Adhan (Batoul Apps\'in adhan-js\'i, MIT; adhan_dart, MIT), referans vakitleriyle doğrulanmıştır. Diyanet yöntemi uygulamanın kendisi tarafından hesaplanır.';

  @override
  String get srcDiyanet => 'Diyanet vakit cetvelleri';

  @override
  String get srcDiyanetBody =>
      'Diyanet yöntemi, Diyanet İşleri Başkanlığı\'nın 25 şehir için resmî 2026 cetvelleriyle test edilmiştir (±1 dakika).';

  @override
  String get srcHijri => 'Hicri takvim';

  @override
  String get srcHijriBody =>
      'Ümmü\'l-Kurâ takvimi (hijri paketi, BSD-2). 1448 Ramazanı tarihleri Diyanet\'in ilanına göre.';

  @override
  String get srcGeonames => 'Şehirler — GeoNames';

  @override
  String get srcGeonamesBody =>
      'Şehir adları, koordinatlar ve saat dilimleri GeoNames\'ten (geonames.org), CC BY 4.0 lisansıyla.';

  @override
  String get srcFont => 'Arapça yazı tipi — Amiri Quran';

  @override
  String get srcFontBody =>
      '© The Amiri Project Authors, SIL Open Font License 1.1.';

  @override
  String get srcSound => 'Bildirim çanı';

  @override
  String get srcSoundBody =>
      'Yumuşak çan sesi bu uygulama için sentezlenmiştir; başkasına ait bir kayıt değildir.';

  @override
  String get srcAllLicenses => 'Tüm açık kaynak lisansları';

  @override
  String get locating => 'Konumunuz bulunuyor…';

  @override
  String get locatingHint => 'Birkaç saniye sürebilir';

  @override
  String locationFound(String place) {
    return 'Bulundu: $place';
  }

  @override
  String get locationFoundHint => 'Vakitleriniz hazırlanıyor…';

  @override
  String get locationDeniedTitle => 'Konum izni verilmedi';

  @override
  String get locationBlockedTitle => 'Konum izni kapalı';

  @override
  String get locationNotFoundTitle => 'Konum bulunamadı';

  @override
  String get pickFromList => 'Listeden seç';

  @override
  String get browseTurkeyTitle => 'İl ve ilçe seçin';

  @override
  String browseTurkeyBody(int count) {
    return '81 il · $count ilçe';
  }

  @override
  String get provincesTitle => 'İl seçin';

  @override
  String get provinceSearchHint => 'İl adı ya da plaka kodu';

  @override
  String districtCount(int count) {
    return '$count ilçe';
  }

  @override
  String get districtSearchHint => 'İlçe ara';

  @override
  String get provinceCentre => 'İl merkezi';

  @override
  String get cityCentre => 'Şehir merkezi';

  @override
  String get nearbyCities => 'Bulunduğunuz bölgede';

  @override
  String noDistrictFound(String query) {
    return '\"$query\" ile eşleşen bir yer yok.';
  }

  @override
  String get qiblaLiveHowTo =>
      'Telefonu yere paralel tutun ve Kâbe simgesi üstteki işarete gelene kadar yavaşça dönün. Kıbleye döndüğünüzde telefon hafifçe titrer.';

  @override
  String qiblaTurnRight(int degrees) {
    return '$degrees° sağa dönün';
  }

  @override
  String qiblaTurnLeft(int degrees) {
    return '$degrees° sola dönün';
  }

  @override
  String get qiblaAligned => 'Kıbleye dönüksünüz';

  @override
  String get qiblaWaiting => 'Pusula hazırlanıyor…';

  @override
  String qiblaAngle(int degrees, String direction) {
    return 'Kıble açısı $degrees° ($direction)';
  }

  @override
  String get qiblaCalibrate =>
      'Pusulayı kalibre edin: telefonu havada birkaç kez 8 çizer gibi hareket ettirin.';

  @override
  String get qiblaDisturbed =>
      'Yakında metal ya da mıknatıs olabilir (kılıf, masa, araç). Biraz uzaklaşın.';

  @override
  String get qiblaHoldFlat => 'Telefonu yere paralel tutun.';

  @override
  String qiblaDeclination(String degrees) {
    return 'Buradaki manyetik sapma ($degrees°) hesaba katılır.';
  }

  @override
  String get holyThreeMonths => 'Üç ayların başlangıcı';

  @override
  String get holyRegaip => 'Regaip Kandili';

  @override
  String get holyMirac => 'Miraç Kandili';

  @override
  String get holyBerat => 'Berat Kandili';

  @override
  String get holyRamadanStart => 'Ramazan\'ın ilk günü';

  @override
  String get holyQadr => 'Kadir Gecesi';

  @override
  String get holyEidFitr => 'Ramazan Bayramı';

  @override
  String get holyEidAdha => 'Kurban Bayramı';

  @override
  String holyHijriNewYear(int year) {
    return 'Hicri yılbaşı ($year)';
  }

  @override
  String get holyAshura => 'Aşure Günü';

  @override
  String get holyMawlid => 'Mevlid Kandili';

  @override
  String holyTonightTitle(String name) {
    return 'Bu gece $name';
  }

  @override
  String holyTomorrowTitle(String name) {
    return 'Yarın $name';
  }

  @override
  String get holyNightBody =>
      'Kandiliniz mübarek olsun; dualarınız kabul olsun.';

  @override
  String get holyQadrBody => 'Bin aydan hayırlı gece. Dualarınız kabul olsun.';

  @override
  String get holyEidBody => 'Bayramınız şimdiden mübarek olsun.';

  @override
  String get holyRamadanBody => 'İlk sahur bu gece. Hayırlı Ramazanlar!';

  @override
  String get holyThreeMonthsBody =>
      'Recep, Şaban ve Ramazan: üç aylarınız mübarek olsun.';

  @override
  String get holyDayBody => 'Hayırlara vesile olsun.';

  @override
  String get fridayTitle => 'Hayırlı Cumalar';

  @override
  String fridayBody(String time, String city) {
    return 'Öğle vakti saat $time ($city). Cuma namazına hazırlanmak için güzel bir zaman.';
  }

  @override
  String get channelHolyDays => 'Dini günler ve Cuma';

  @override
  String get channelHolyDaysDescription =>
      'Kandiller, bayramlar ve Cuma hatırlatması';

  @override
  String get holyDaysTitle => 'Dini günler';

  @override
  String get holyDaysSubtitle => 'Kandiller, bayramlar, Hicri yılbaşı';

  @override
  String holyIn(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: '$days gün sonra',
      one: 'Yarın',
      zero: 'Bugün',
    );
    return '$_temp0';
  }

  @override
  String get holyTonight => 'Bu gece';

  @override
  String holyNightOf(String date) {
    return '$date akşamı';
  }

  @override
  String get holyDaysSource =>
      'Tarihler Diyanet İşleri Başkanlığı\'nın dini günler takvimine göredir.';

  @override
  String get holyDaysEmpty =>
      'Takvimdeki günler bu kadar. Gelecek yılınkiler bir güncellemeyle gelecek.';

  @override
  String get holyDaysNotify => 'Kandil ve bayramları hatırlat';

  @override
  String get holyDaysNotifyHint =>
      'Kandil gecelerinde akşam ezanından önce; bayram ve özel günlerde bir akşam önceden';

  @override
  String get fridayNotify => 'Cuma hatırlatması';

  @override
  String fridayNotifyHint(int minutes) {
    return 'Cuma günleri öğleden $minutes dakika önce';
  }

  @override
  String get holyDaysAll => 'Tüm dini günler';
}
