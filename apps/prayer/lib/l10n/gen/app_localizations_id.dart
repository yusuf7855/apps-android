// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Indonesian (`id`).
class AppLocalizationsId extends AppLocalizations {
  AppLocalizationsId([String locale = 'id']) : super(locale);

  @override
  String get navToday => 'Hari ini';

  @override
  String get navTimes => 'Jadwal';

  @override
  String get navVerses => 'Ayat';

  @override
  String get navSettings => 'Pengaturan';

  @override
  String get onboarding1Title => 'Jadwal sholat selalu bersamamu';

  @override
  String get onboarding1Body =>
      'Dihitung di ponselmu dengan metode yang diikuti komunitasmu — Kemenag, Liga Muslim Dunia, Diyanet, dan lainnya. Tanpa internet, di mana saja.';

  @override
  String get onboarding2Title => 'Jangan lewatkan satu sholat pun';

  @override
  String get onboarding2Body =>
      'Notifikasi lembut tepat waktu, pengingat sebelumnya bila mau, dan setiap hari satu ayat Al-Qur\'an.';

  @override
  String get onboarding3Title => 'Satu ayat setiap hari';

  @override
  String get onboarding3Body =>
      'Setiap pagi, ayat Al-Qur\'an yang berbeda di layar kunci, dalam bahasa Arab beserta artinya — dan di bulan Ramadan, satu ayat untuk setiap harinya.';

  @override
  String get paywallF1 => 'Ayat favorit tanpa batas';

  @override
  String get paywallF2 => 'Hingga tiga ayat sehari';

  @override
  String get paywallF3 => 'Tanpa iklan';

  @override
  String get paywallF4 =>
      'Dukung aplikasi independen — jadwal sholat tetap gratis selamanya';

  @override
  String get prayerFajr => 'Subuh';

  @override
  String get prayerSunrise => 'Terbit';

  @override
  String get prayerDhuhr => 'Dzuhur';

  @override
  String get prayerAsr => 'Ashar';

  @override
  String get prayerMaghrib => 'Maghrib';

  @override
  String get prayerIsha => 'Isya';

  @override
  String get imsakLabel => 'Subuh';

  @override
  String get iftarLabel => 'Berbuka';

  @override
  String get hijriMonths =>
      'Muharram|Safar|Rabiulawal|Rabiulakhir|Jumadilawal|Jumadilakhir|Rajab|Syakban|Ramadan|Syawal|Zulkaidah|Zulhijah';

  @override
  String hijriDate(int day, String month, int year) {
    return '$day $month $year H';
  }

  @override
  String get compassPoints => 'U|TL|T|TG|S|BD|B|BL';

  @override
  String nextPrayerIn(String prayer) {
    return 'Menuju $prayer';
  }

  @override
  String get iftarIn => 'Menuju berbuka';

  @override
  String get imsakIn => 'Sahur berakhir dalam';

  @override
  String atTime(String time) {
    return 'pukul $time';
  }

  @override
  String get changeCity => 'Ganti kota';

  @override
  String get nowBadge => 'sekarang';

  @override
  String get notifyOn => 'Notifikasi aktif';

  @override
  String get notifyOff => 'Notifikasi mati';

  @override
  String notifyOnToast(String prayer) {
    return '$prayer: kamu akan diberi tahu';
  }

  @override
  String notifyOffToast(String prayer) {
    return '$prayer: tanpa notifikasi';
  }

  @override
  String get monthlyTimes => 'Jadwal bulanan';

  @override
  String get highLatitudeNote => 'Subuh dan Isya musim ini adalah perkiraan';

  @override
  String get highLatitudeTitle => 'Waktu sholat di lintang tinggi';

  @override
  String get highLatitudeBody =>
      'Di sini, sekitar pertengahan musim panas, langit tidak pernah benar-benar gelap, sehingga Subuh dan Isya tidak bisa ditentukan dari fajar dan syafak. Keduanya diperkirakan dengan aturan lintang tinggi (Pengaturan). Jika masjid setempat menerbitkan jadwalnya sendiri, ikuti itu — di Pengaturan kamu bisa menggeser setiap waktu beberapa menit.';

  @override
  String get verseOfTheDay => 'Ayat hari ini';

  @override
  String ramadanVerseTitle(int day) {
    return 'Ayat hari ke-$day Ramadan';
  }

  @override
  String get qiblaTitle => 'Kiblat';

  @override
  String qiblaSummary(int degrees, String direction, String km) {
    return '$degrees° $direction · $km km ke Ka\'bah';
  }

  @override
  String qiblaDistance(String km) {
    return '$km km ke Ka\'bah';
  }

  @override
  String get qiblaHowTo =>
      'Sudut diukur searah jarum jam dari utara sejati. Perangkat ini tidak punya kompas: temukan utara dengan kompas (atau matahari), lalu hadaplah sudut ini.';

  @override
  String get notifPromptTitle => 'Mau diberi tahu saat waktu sholat tiba?';

  @override
  String notifPromptBody(String city) {
    return 'Notifikasi setiap kali waktu sholat masuk di $city, dan satu ayat di pagi hari. Semuanya bisa diatur satu per satu di Pengaturan.';
  }

  @override
  String get notifPromptAction => 'Aktifkan notifikasi';

  @override
  String get notifDeniedToast =>
      'Notifikasi mati. Kamu bisa mengaktifkannya di pengaturan ponsel.';

  @override
  String get notNow => 'Nanti saja';

  @override
  String get exactTitle => 'Tepat waktu, setiap saat';

  @override
  String get exactBody =>
      'Android bisa menunda notifikasi beberapa menit untuk menghemat baterai. Izinkan \"Alarm & pengingat\" agar waktu sholat datang tepat waktu.';

  @override
  String get exactAction => 'Izinkan';

  @override
  String ramadanDay(int day) {
    return 'Hari ke-$day Ramadan';
  }

  @override
  String get ramadanEve => 'Ramadan dimulai besok — sahur pertama malam ini';

  @override
  String ramadanInDays(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: 'Ramadan $days hari lagi',
      one: 'Ramadan besok',
    );
    return '$_temp0';
  }

  @override
  String ramadanStarts(String date) {
    return 'Puasa pertama: $date. Sahur pada malam sebelumnya.';
  }

  @override
  String get ramadanApproximate =>
      'Perkiraan tanggal — bisa bergeser sehari setelah diumumkan';

  @override
  String get qadrTonight => 'Malam ini Lailatul Qadar';

  @override
  String get qadrNight => 'Malam ini: Lailatul Qadar';

  @override
  String get iftarDuaTitle => 'Doa berbuka puasa';

  @override
  String get iftarDuaTransliteration =>
      'Allāhumma laka ṣumtu wa bika āmantu wa ʿalayka tawakkaltu wa ʿalā rizqika afṭartu.';

  @override
  String get iftarDuaMeaning =>
      'Ya Allah, untuk-Mu aku berpuasa, kepada-Mu aku beriman, kepada-Mu aku berserah diri, dan dengan rezeki-Mu aku berbuka.';

  @override
  String get eidTitle => 'Selamat Hari Raya Idulfitri';

  @override
  String get eidBody =>
      'Taqabbalallahu minna wa minkum. Semoga Allah menerima puasa dan doamu. Mohon maaf lahir dan batin.';

  @override
  String get imsakiyeTitle => 'Imsakiyah';

  @override
  String imsakiyeYear(int year) {
    return 'Ramadan $year';
  }

  @override
  String get thisMonth => 'Bulan ini';

  @override
  String imsakiyeSummary(String start, String eid) {
    return 'Puasa pertama $start · Idulfitri $eid';
  }

  @override
  String get imsakiyeFooter =>
      'Berhenti makan saat Subuh dan berbuka saat Maghrib. Banyak masjid menganjurkan imsak 10 menit sebelum Subuh. Jadwal mengikuti metode perhitungan dan penyesuaianmu.';

  @override
  String get colDay => 'Hari';

  @override
  String get colHijri => 'Hijriah';

  @override
  String get colSunrise => 'Terbit';

  @override
  String get setupTitle => 'Di mana kamu sholat?';

  @override
  String get setupBody =>
      'Pilih kotamu untuk melihat jadwal sholatnya. Dihitung di ponselmu — tanpa akun, tanpa pelacakan lokasi.';

  @override
  String get cityPickerTitle => 'Pilih kotamu';

  @override
  String get citySearchHint => 'Cari kota atau kecamatan';

  @override
  String get useMyLocation => 'Gunakan lokasiku';

  @override
  String get useMyLocationHint =>
      'Sekali, perkiraan saja — hanya untuk menemukan kotamu';

  @override
  String get recentCities => 'Terakhir';

  @override
  String get popularCities => 'Kota besar';

  @override
  String get searchResults => 'Hasil';

  @override
  String noCityFound(String query) {
    return 'Tidak ada tempat bernama \"$query\". Coba kota besar terdekat.';
  }

  @override
  String get locationDenied =>
      'Coba lagi, atau pilih kotamu dari daftar di bawah.';

  @override
  String get locationOffTitle => 'Layanan lokasi mati';

  @override
  String get locationDisabledBody =>
      'Layanan lokasi di ponsel ini mati. Nyalakan di pengaturan, atau cukup pilih kotamu dari daftar.';

  @override
  String get locationDeniedForeverBody =>
      'Akses lokasi dimatikan untuk aplikasi ini. Kamu bisa mengizinkannya di pengaturan, atau cukup pilih kotamu dari daftar.';

  @override
  String get locationFailed =>
      'Ponselmu belum bisa mendapatkan lokasi. Pilih kotamu dari daftar saja, cuma sebentar.';

  @override
  String get openSettings => 'Buka pengaturan';

  @override
  String get versesTitle => 'Ayat';

  @override
  String get favoritesTab => 'Tersimpan';

  @override
  String get allVersesTab => 'Semua';

  @override
  String favoritesCount(int count, int max) {
    return '$count dari $max tersimpan';
  }

  @override
  String get favoritesUnlimited => 'Tanpa batas';

  @override
  String get favoritesEmptyTitle => 'Belum ada ayat tersimpan';

  @override
  String get favoritesEmptyBody =>
      'Ketuk ikon hati pada ayat untuk menyimpannya di sini.';

  @override
  String favoritesLimit(int max) {
    return 'Kamu bisa menyimpan $max ayat secara gratis.';
  }

  @override
  String get themeAll => 'Semua';

  @override
  String get themeMercy => 'Rahmat';

  @override
  String get themeHope => 'Harapan';

  @override
  String get themePatience => 'Sabar';

  @override
  String get themeGratitude => 'Syukur';

  @override
  String get themeDua => 'Doa';

  @override
  String get themeRemembrance => 'Zikir';

  @override
  String get themePrayer => 'Sholat';

  @override
  String get themeTrust => 'Tawakal';

  @override
  String get themeForgiveness => 'Ampunan';

  @override
  String get themeCharacter => 'Akhlak mulia';

  @override
  String get themeFamily => 'Keluarga';

  @override
  String get themeQuran => 'Al-Qur\'an';

  @override
  String relatedVerses(String theme) {
    return 'Ayat lainnya: $theme';
  }

  @override
  String get verseTitle => 'Ayat';

  @override
  String get verseFavorite => 'Simpan';

  @override
  String get verseUnfavorite => 'Hapus dari tersimpan';

  @override
  String get verseSaved => 'Tersimpan';

  @override
  String get verseCopy => 'Salin';

  @override
  String get verseCopied => 'Disalin';

  @override
  String get verseShare => 'Bagikan';

  @override
  String get verseSourceNote =>
      'Arab: Teks Al-Qur\'an Tanzil (Utsmani, tanzil.net, CC BY 3.0). Terjemahan: Elmalılı Hamdi Yazır (Turki), M. M. Pickthall (Inggris), Kemenag RI (Indonesia).';

  @override
  String shareSources(String translator) {
    return 'Arab: Tanzil.net · Terjemahan: $translator';
  }

  @override
  String get translatorYazir => 'Elmalılı Hamdi Yazır';

  @override
  String get translatorPickthall => 'M. M. Pickthall';

  @override
  String get translatorKemenag => 'Kemenag RI';

  @override
  String get settingsTimes => 'Jadwal sholat';

  @override
  String get settingsCity => 'Kota';

  @override
  String get settingsCityNone => 'Belum dipilih';

  @override
  String get settingsMethod => 'Metode perhitungan';

  @override
  String get methodHint =>
      'Sudut Subuh / Isya. Pilih yang diikuti masjid atau komunitasmu.';

  @override
  String get settingsAsr => 'Ashar';

  @override
  String get madhabStandard => 'Standar (Syafi\'i, Maliki, Hanbali)';

  @override
  String get madhabHanafi => 'Hanafi (Ashar lebih akhir)';

  @override
  String get settingsHighLatitude => 'Aturan lintang tinggi';

  @override
  String get highLatAuto => 'Otomatis';

  @override
  String get highLatMiddle => 'Tengah malam';

  @override
  String get highLatSeventh => 'Sepertujuh malam';

  @override
  String get highLatAngle => 'Sudut senja';

  @override
  String get settingsAdjustments => 'Penyesuaian menit';

  @override
  String get settingsAdjustmentsNone => 'Tidak ada';

  @override
  String get adjustmentsHint =>
      'Geser suatu waktu hingga 10 menit, misalnya agar sama dengan masjid setempat. Notifikasi ikut menyesuaikan.';

  @override
  String get adjustLess => 'Satu menit lebih awal';

  @override
  String get adjustMore => 'Satu menit lebih lambat';

  @override
  String get adjustReset => 'Atur ulang semua';

  @override
  String get settingsHijri => 'Tanggal Hijriah';

  @override
  String get hijriHint =>
      'Tanggal Hijriah mengikuti kalender Ummul Qura. Jika di negaramu hilal terlihat sehari lebih awal atau lambat, sesuaikan di sini.';

  @override
  String get hijriNoAdjustment => 'Ummul Qura';

  @override
  String hijriDays(String days) {
    return '$days hari';
  }

  @override
  String get settingsMeal => 'Bahasa terjemahan';

  @override
  String get mealHint =>
      'Teks Arab selalu ditampilkan; pilih terjemahan di bawahnya.';

  @override
  String get mealTr => 'Türkçe';

  @override
  String get mealEn => 'English';

  @override
  String get mealId => 'Bahasa Indonesia';

  @override
  String get settingsMore => 'Lainnya';

  @override
  String get settingsNotifications => 'Notifikasi';

  @override
  String get settingsNotificationsSubtitle =>
      'Waktu sholat, pengingat, ayat hari ini, Ramadan';

  @override
  String get sourcesTitle => 'Sumber & lisensi';

  @override
  String get sourcesSubtitle =>
      'Teks Al-Qur\'an, terjemahan, kota, perhitungan';

  @override
  String get methodDiyanet => 'Diyanet (Turki)';

  @override
  String get methodMwl => 'Liga Muslim Dunia';

  @override
  String get methodIsna => 'ISNA (Amerika Utara)';

  @override
  String get methodEgypt => 'Otoritas Survei Mesir';

  @override
  String get methodKarachi => 'Karachi (Ilmu-ilmu Islam)';

  @override
  String get methodUmmAlQura => 'Ummul Qura (Makkah)';

  @override
  String get methodKemenag => 'Kemenag RI';

  @override
  String get methodSingapore => 'MUIS / JAKIM (Singapura, Malaysia)';

  @override
  String get methodUoif => 'UOIF (Prancis, 12°)';

  @override
  String get methodMoonsighting => 'Moonsighting Committee';

  @override
  String get methodDubai => 'Dubai (UEA)';

  @override
  String get methodQatar => 'Qatar';

  @override
  String get methodKuwait => 'Kuwait';

  @override
  String get methodGulf => 'Kawasan Teluk';

  @override
  String get methodJordan => 'Yordania';

  @override
  String get methodMorocco => 'Maroko';

  @override
  String get methodTunisia => 'Tunisia';

  @override
  String get methodAlgeria => 'Aljazair';

  @override
  String get methodRussia => 'Rusia (DUM)';

  @override
  String get methodPortugal => 'Portugal (CIL)';

  @override
  String get methodTehran => 'Teheran (Geofisika)';

  @override
  String get notifPrayerTimes => 'Waktu sholat';

  @override
  String get notifBefore => 'Sebelum';

  @override
  String get notifBeforeNone => 'Tanpa pengingat';

  @override
  String minutesBefore(int minutes) {
    return '$minutes menit sebelum';
  }

  @override
  String minutesShort(int minutes) {
    return '$minutes mnt';
  }

  @override
  String get notifSound => 'Suara';

  @override
  String get notifSoundHint => 'Saat waktu sholat';

  @override
  String get soundSystem => 'Suara ponsel';

  @override
  String get soundChime => 'Lonceng lembut';

  @override
  String get soundSilent => 'Senyap';

  @override
  String get notifVerse => 'Ayat harian';

  @override
  String get notifVerseDaily => 'Ayat hari ini';

  @override
  String get notifVerseHint => 'Arab dan terjemahan, ketuk untuk membaca';

  @override
  String notifVerseSlot(int number) {
    return 'Ayat $number';
  }

  @override
  String get notifVerseExtra => 'Satu ayat lagi';

  @override
  String get notifRamadan => 'Ramadan';

  @override
  String get notifSahur => 'Alarm sahur';

  @override
  String notifSahurHint(int minutes) {
    return '$minutes menit sebelum Subuh';
  }

  @override
  String get notifSahurBefore => 'Berapa lama sebelumnya';

  @override
  String get notifIftar => 'Berbuka';

  @override
  String get notifIftarHint => 'Saat waktu berbuka tiba';

  @override
  String get notifEid => 'Ucapan Idulfitri';

  @override
  String get notifOffBanner =>
      'Notifikasi aplikasi ini mati, jadi tidak ada yang akan masuk.';

  @override
  String notifUntil(String date) {
    return 'Notifikasi terjadwal hingga $date.';
  }

  @override
  String get notifIosHint =>
      'iPhone hanya menyimpan sejumlah notifikasi ke depan; buka aplikasi sesekali agar terus berlanjut.';

  @override
  String notifPrayerTitle(String prayer, String city, String time) {
    return '$prayer — $city $time';
  }

  @override
  String get notifBodyFajr => 'Sudah masuk waktu sholat Subuh.';

  @override
  String get notifBodySunrise =>
      'Matahari telah terbit; waktu Subuh telah berakhir.';

  @override
  String get notifBodyPrayer => 'Sudah masuk waktu sholat.';

  @override
  String notifPreAlertTitle(String prayer, int minutes) {
    return '$prayer $minutes menit lagi';
  }

  @override
  String notifPreAlertBody(String city, String time) {
    return '$city · $time';
  }

  @override
  String get notifSahurTitle => 'Waktunya sahur';

  @override
  String notifSahurBody(int minutes, String time, String city) {
    return '$minutes menit lagi menuju Subuh pukul $time ($city).';
  }

  @override
  String notifIftarTitle(String city, String time) {
    return 'Berbuka — $city $time';
  }

  @override
  String get notifIftarBody => 'Semoga puasamu diterima.';

  @override
  String notifVerseTitle(String reference) {
    return 'Ayat hari ini · $reference';
  }

  @override
  String get notifRenewTitle => 'Tetap dapatkan notifikasi sholat';

  @override
  String notifRenewBody(String until) {
    return 'Terjadwal hingga $until. Buka aplikasi untuk menjadwalkan hari-hari berikutnya.';
  }

  @override
  String get channelPrayer => 'Waktu sholat';

  @override
  String get channelPrayerDescription => 'Saat setiap waktu sholat masuk';

  @override
  String get channelReminder => 'Pengingat sebelum sholat';

  @override
  String get channelReminderDescription =>
      'Beberapa menit sebelum waktu sholat';

  @override
  String get channelRamadan => 'Ramadan';

  @override
  String get channelRamadanDescription => 'Sahur, berbuka, dan Idulfitri';

  @override
  String get channelVerse => 'Ayat harian';

  @override
  String get channelVerseDescription => 'Satu ayat Al-Qur\'an setiap hari';

  @override
  String get srcTanzil => 'Teks Al-Qur\'an — Proyek Tanzil';

  @override
  String get srcTanzilBody =>
      'Teks Al-Qur\'an Tanzil (Utsmani), © 2007–2026 Proyek Tanzil, CC BY 3.0. Ditampilkan apa adanya, tidak pernah diubah.';

  @override
  String get srcMeals => 'Terjemahan';

  @override
  String get srcMealsBody =>
      'Turki: Elmalılı Hamdi Yazır (domain publik). Inggris: Mohammed Marmaduke Pickthall, 1930 (domain publik). Indonesia: Kementerian Agama Republik Indonesia. Melalui api.alquran.cloud.';

  @override
  String get srcTimes => 'Astronomi waktu sholat';

  @override
  String get srcTimesBody =>
      'Adhan (adhan-js dari Batoul Apps, MIT; adhan_dart, MIT), diuji dengan waktu rujukannya. Metode Diyanet dihitung oleh aplikasi ini sendiri.';

  @override
  String get srcDiyanet => 'Jadwal resmi Diyanet';

  @override
  String get srcDiyanetBody =>
      'Metode Diyanet diuji dengan jadwal resmi 2026 dari Kepresidenan Urusan Agama Turki untuk 25 kota (±1 menit).';

  @override
  String get srcHijri => 'Kalender Hijriah';

  @override
  String get srcHijriBody =>
      'Kalender Ummul Qura (paket hijri, BSD-2). Tanggal Ramadan 1448 sesuai pengumuman Diyanet.';

  @override
  String get srcGeonames => 'Kota — GeoNames';

  @override
  String get srcGeonamesBody =>
      'Nama kota, koordinat, dan zona waktu dari GeoNames (geonames.org), berlisensi CC BY 4.0.';

  @override
  String get srcFont => 'Huruf Arab — Amiri Quran';

  @override
  String get srcFontBody =>
      '© The Amiri Project Authors, SIL Open Font License 1.1.';

  @override
  String get srcSound => 'Suara notifikasi';

  @override
  String get srcSoundBody =>
      'Lonceng lembut disintesis khusus untuk aplikasi ini; bukan rekaman pihak lain.';

  @override
  String get srcAllLicenses => 'Semua lisensi sumber terbuka';

  @override
  String get locating => 'Mencari lokasimu…';

  @override
  String get locatingHint => 'Bisa butuh beberapa detik';

  @override
  String locationFound(String place) {
    return 'Ditemukan: $place';
  }

  @override
  String get locationFoundHint => 'Menyiapkan jadwal sholatmu…';

  @override
  String get locationDeniedTitle => 'Lokasi tidak diizinkan';

  @override
  String get locationBlockedTitle => 'Lokasi dimatikan untuk aplikasi ini';

  @override
  String get locationNotFoundTitle => 'Lokasi tidak ditemukan';

  @override
  String get pickFromList => 'Pilih dari daftar';

  @override
  String get browseTurkeyTitle => 'Turki per provinsi dan distrik';

  @override
  String browseTurkeyBody(int count) {
    return '81 provinsi · $count distrik';
  }

  @override
  String get provincesTitle => 'Pilih provinsi';

  @override
  String get provinceSearchHint => 'Provinsi atau nomor plat';

  @override
  String districtCount(int count) {
    return '$count distrik';
  }

  @override
  String get districtSearchHint => 'Cari distrik';

  @override
  String get provinceCentre => 'Ibu kota provinsi';

  @override
  String get cityCentre => 'Pusat kota';

  @override
  String get nearbyCities => 'Di wilayahmu';

  @override
  String noDistrictFound(String query) {
    return 'Tidak ada yang cocok dengan \"$query\".';
  }

  @override
  String get qiblaLiveHowTo =>
      'Pegang ponselmu mendatar dan berputarlah perlahan sampai Ka\'bah mencapai penanda di atas. Ponsel bergetar lembut saat kamu menghadap kiblat.';

  @override
  String qiblaTurnRight(int degrees) {
    return 'Putar $degrees° ke kanan';
  }

  @override
  String qiblaTurnLeft(int degrees) {
    return 'Putar $degrees° ke kiri';
  }

  @override
  String get qiblaAligned => 'Kamu menghadap kiblat';

  @override
  String get qiblaWaiting => 'Menyalakan kompas…';

  @override
  String qiblaAngle(int degrees, String direction) {
    return 'Kiblat $degrees° ($direction)';
  }

  @override
  String get qiblaCalibrate =>
      'Kalibrasi kompas: gerakkan ponselmu membentuk angka 8 beberapa kali.';

  @override
  String get qiblaDisturbed =>
      'Mungkin ada logam atau magnet di dekatmu (casing, meja, mobil). Menjauhlah sedikit.';

  @override
  String get qiblaHoldFlat => 'Pegang ponselmu mendatar.';

  @override
  String qiblaDeclination(String degrees) {
    return 'Deklinasi magnetik di sini ($degrees°) sudah diperhitungkan.';
  }

  @override
  String get holyThreeMonths => 'Awal tiga bulan mulia';

  @override
  String get holyRegaip => 'Malam Raghaib';

  @override
  String get holyMirac => 'Malam Isra Mi\'raj';

  @override
  String get holyBerat => 'Malam Nisfu Syakban';

  @override
  String get holyRamadanStart => 'Hari pertama Ramadan';

  @override
  String get holyQadr => 'Lailatul Qadar';

  @override
  String get holyEidFitr => 'Idulfitri';

  @override
  String get holyEidAdha => 'Iduladha';

  @override
  String holyHijriNewYear(int year) {
    return 'Tahun Baru Islam $year';
  }

  @override
  String get holyAshura => 'Hari Asyura';

  @override
  String get holyMawlid => 'Malam Maulid Nabi';

  @override
  String holyTonightTitle(String name) {
    return 'Malam ini: $name';
  }

  @override
  String holyTomorrowTitle(String name) {
    return 'Besok: $name';
  }

  @override
  String get holyNightBody =>
      'Semoga malam ini penuh berkah dan doamu dikabulkan.';

  @override
  String get holyQadrBody =>
      'Lebih baik dari seribu bulan. Semoga doamu dikabulkan.';

  @override
  String get holyEidBody => 'Selamat hari raya, mohon maaf lahir dan batin.';

  @override
  String get holyRamadanBody => 'Sahur pertama malam ini. Marhaban ya Ramadan!';

  @override
  String get holyThreeMonthsBody =>
      'Rajab, Syakban, dan Ramadan: semoga penuh berkah.';

  @override
  String get holyDayBody => 'Semoga membawa kebaikan.';

  @override
  String get fridayTitle => 'Jumat Berkah';

  @override
  String fridayBody(String time, String city) {
    return 'Dzuhur pukul $time ($city): saat yang baik untuk bersiap sholat Jumat.';
  }

  @override
  String get channelHolyDays => 'Hari besar dan Jumat';

  @override
  String get channelHolyDaysDescription =>
      'Malam mulia, hari raya, dan pengingat Jumat';

  @override
  String get holyDaysTitle => 'Hari besar Islam';

  @override
  String get holyDaysSubtitle => 'Malam mulia, hari raya, Tahun Baru Islam';

  @override
  String holyIn(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: '$days hari lagi',
      one: 'Besok',
      zero: 'Hari ini',
    );
    return '$_temp0';
  }

  @override
  String get holyTonight => 'Malam ini';

  @override
  String holyNightOf(String date) {
    return '$date, malam';
  }

  @override
  String get holyDaysSource =>
      'Tanggal menurut kalender keagamaan Diyanet (Kepresidenan Urusan Agama Turki). Pengumuman setempat bisa berbeda sehari.';

  @override
  String get holyDaysEmpty =>
      'Itu saja di kalender saat ini. Pembaruan akan membawa tahun berikutnya.';

  @override
  String get holyDaysNotify => 'Ingatkan malam mulia dan hari raya';

  @override
  String get holyDaysNotifyHint =>
      'Sebelum Maghrib di malam mulia; sehari sebelum hari raya atau hari besar';

  @override
  String get fridayNotify => 'Pengingat Jumat';

  @override
  String fridayNotifyHint(int minutes) {
    return 'Setiap Jumat, $minutes menit sebelum Dzuhur';
  }

  @override
  String get holyDaysAll => 'Semua hari besar';
}
