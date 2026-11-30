// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Indonesian (`id`).
class AppLocalizationsId extends AppLocalizations {
  AppLocalizationsId([String locale = 'id']) : super(locale);

  @override
  String get appTitle => 'Poffy';

  @override
  String get hubGreeting => 'Ayo bermain!';

  @override
  String get gameMemory => 'Memori';

  @override
  String get gameMemorySub => 'Temukan pasangannya';

  @override
  String get gameBalloons => 'Pecahkan Balon';

  @override
  String get gameBalloonsSub => 'Belajar warna';

  @override
  String get gameFeed => 'Beri Makan Hewan';

  @override
  String get gameFeedSub => 'Siapa makan apa?';

  @override
  String level(int n) {
    return 'Level $n';
  }

  @override
  String get great => 'Hebat!';

  @override
  String get amazing => 'Luar biasa!';

  @override
  String get wellDone => 'Bagus sekali!';

  @override
  String get playAgain => 'Lagi';

  @override
  String get next => 'Berikutnya';

  @override
  String get home => 'Beranda';

  @override
  String popColor(String color) {
    String _temp0 = intl.Intl.selectLogic(color, {
      'red': 'Pecahkan balon merah!',
      'blue': 'Pecahkan balon biru!',
      'yellow': 'Pecahkan balon kuning!',
      'green': 'Pecahkan balon hijau!',
      'purple': 'Pecahkan balon ungu!',
      'orange': 'Pecahkan balon oranye!',
      'pink': 'Pecahkan balon merah muda!',
      'other': 'Pecahkan balonnya!',
    });
    return '$_temp0';
  }

  @override
  String thisIsColor(String color) {
    String _temp0 = intl.Intl.selectLogic(color, {
      'red': 'Ini merah!',
      'blue': 'Ini biru!',
      'yellow': 'Ini kuning!',
      'green': 'Ini hijau!',
      'purple': 'Ini ungu!',
      'orange': 'Ini oranye!',
      'pink': 'Ini merah muda!',
      'other': 'Lihat warna ini!',
    });
    return '$_temp0';
  }

  @override
  String feedPrompt(String animal) {
    String _temp0 = intl.Intl.selectLogic(animal, {
      'rabbit': 'Kelinci makan apa?',
      'dog': 'Anjing makan apa?',
      'monkey': 'Monyet makan apa?',
      'cat': 'Kucing makan apa?',
      'bear': 'Beruang makan apa?',
      'panda': 'Panda makan apa?',
      'mouse': 'Tikus makan apa?',
      'chick': 'Anak ayam makan apa?',
      'horse': 'Kuda makan apa?',
      'elephant': 'Gajah makan apa?',
      'squirrel': 'Tupai makan apa?',
      'cow': 'Sapi makan apa?',
      'other': 'Makan apa?',
    });
    return '$_temp0';
  }

  @override
  String get yum => 'Enak!';

  @override
  String get notThat => 'Hmm, bukan yang itu!';

  @override
  String get parentsTitle => 'Untuk orang tua';

  @override
  String get gateTitle => 'Tanya orang dewasa';

  @override
  String gateBody(String numbers) {
    return 'Masukkan angka ini: $numbers';
  }

  @override
  String get unlockTitle => 'Buka semua permainan';

  @override
  String get unlockBody =>
      'Semua level, semua hewan, dan semua warna. Sekali bayar: tanpa langganan, tanpa iklan.';

  @override
  String unlockCta(String price) {
    return 'Buka seharga $price';
  }

  @override
  String get unlocked => 'Semua sudah terbuka. Terima kasih!';

  @override
  String get restore => 'Pulihkan pembelian';

  @override
  String get sound => 'Efek suara';

  @override
  String get voice => 'Suara narasi';

  @override
  String get language => 'Bahasa';

  @override
  String get privacy => 'Kebijakan privasi';

  @override
  String get noAdsNote =>
      'Tanpa iklan. Tanpa pengumpulan data. Dibuat dengan cinta untuk si kecil.';

  @override
  String get locked => 'Minta orang dewasa membuka lebih banyak';

  @override
  String get moreSoon => 'Orang dewasa membuka level baru di area orang tua.';

  @override
  String get animal_lion => 'Singa';

  @override
  String get animal_cat => 'Kucing';

  @override
  String get animal_dog => 'Anjing';

  @override
  String get animal_rabbit => 'Kelinci';

  @override
  String get animal_bear => 'Beruang';

  @override
  String get animal_panda => 'Panda';

  @override
  String get animal_monkey => 'Monyet';

  @override
  String get animal_frog => 'Katak';

  @override
  String get animal_cow => 'Sapi';

  @override
  String get animal_fox => 'Rubah';

  @override
  String get animal_tiger => 'Harimau';

  @override
  String get animal_koala => 'Koala';

  @override
  String get animal_chick => 'Anak ayam';

  @override
  String get animal_penguin => 'Penguin';

  @override
  String get animal_elephant => 'Gajah';

  @override
  String get animal_unicorn => 'Unicorn';

  @override
  String get animal_owl => 'Burung hantu';

  @override
  String get animal_hamster => 'Hamster';

  @override
  String get animal_mouse => 'Tikus';

  @override
  String get animal_horse => 'Kuda';

  @override
  String get animal_giraffe => 'Jerapah';

  @override
  String get animal_zebra => 'Zebra';

  @override
  String get animal_turtle => 'Kura-kura';

  @override
  String get animal_octopus => 'Gurita';

  @override
  String get animal_whale => 'Paus';

  @override
  String get animal_bee => 'Lebah';

  @override
  String get animal_butterfly => 'Kupu-kupu';

  @override
  String get animal_ladybug => 'Kepik';

  @override
  String get animal_squirrel => 'Tupai';

  @override
  String get color_red => 'merah';

  @override
  String get color_blue => 'biru';

  @override
  String get color_yellow => 'kuning';

  @override
  String get color_green => 'hijau';

  @override
  String get color_purple => 'ungu';

  @override
  String get color_orange => 'oranye';

  @override
  String get color_pink => 'merah muda';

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
  String get gameCount => 'Ayo Berhitung';

  @override
  String get gameCountSub => 'Belajar angka';

  @override
  String countPrompt(String item) {
    String _temp0 = intl.Intl.selectLogic(item, {
      'apple': 'Ada berapa apel?',
      'strawberry': 'Ada berapa stroberi?',
      'cookie': 'Ada berapa kue?',
      'fish': 'Ada berapa ikan?',
      'chick': 'Ada berapa anak ayam?',
      'ladybug': 'Ada berapa kepik?',
      'blossom': 'Ada berapa bunga?',
      'star': 'Ada berapa bintang?',
      'balloon': 'Ada berapa balon?',
      'other': 'Ada berapa?',
    });
    return '$_temp0';
  }

  @override
  String get countAgain => 'Ayo hitung lagi!';

  @override
  String get countHint => 'Ketuk untuk menghitung';

  @override
  String get num10 => 'sepuluh';

  @override
  String get item_apple => 'apel';

  @override
  String get item_strawberry => 'stroberi';

  @override
  String get item_cookie => 'kue';

  @override
  String get item_fish => 'ikan';

  @override
  String get item_chick => 'anak ayam';

  @override
  String get item_ladybug => 'kepik';

  @override
  String get item_blossom => 'bunga';

  @override
  String get item_star => 'bintang';

  @override
  String get item_balloon => 'balon';
}
