/// Lower-cases and strips diacritics so that "kadikoy" finds "Kadıköy",
/// "munchen" finds "München" and "sao paulo" finds "São Paulo". Pure Dart
/// (no Unicode normalization tables on the web), covering the Latin
/// letters of the languages in the city database; apostrophes, hyphens
/// and dots become spaces and runs of spaces collapse.
String fold(String input) {
  final out = StringBuffer();
  var lastSpace = true;
  for (final rune in input.runes) {
    final mapped = _map[rune];
    final String s;
    if (mapped != null) {
      s = mapped;
    } else if (rune >= 0x41 && rune <= 0x5A) {
      s = String.fromCharCode(rune + 32);
    } else if (_separators.contains(rune)) {
      s = ' ';
    } else if (rune >= 0x300 && rune <= 0x36F) {
      s = ''; // combining accents
    } else {
      s = String.fromCharCode(rune).toLowerCase();
    }
    for (final c in s.split('')) {
      if (c == ' ') {
        if (!lastSpace) out.write(' ');
        lastSpace = true;
      } else {
        out.write(c);
        lastSpace = false;
      }
    }
  }
  return out.toString().trimRight();
}

const _separators = {
  0x20, 0x2D, 0x27, 0x2019, 0x2018, 0x60, 0xB4, 0x2E, 0x2C, 0x28, 0x29, //
  0x2F, 0x5F, 0x2BB, 0x2BC, 0x2BF, 0x2BE, 0x2010, 0x2011, 0x2013, 0x2014,
};

final Map<int, String> _map = () {
  const table = <String, String>{
    'a': 'àáâãäåāăąǎȁȃạảấầẩẫậắằẳẵặÀÁÂÃÄÅĀĂĄǍẠẢẤẦẨẪẬẮẰẲẴẶ',
    'ae': 'æÆ',
    'c': 'çćĉċčÇĆĈĊČ',
    'd': 'ďđðĎĐÐ',
    'e': 'èéêëēĕėęěẹẻẽếềểễệÈÉÊËĒĔĖĘĚẸẺẼẾỀỂỄỆ',
    'g': 'ĝğġģǧĜĞĠĢǦ',
    'h': 'ĥħḥĤĦḤ',
    'i': 'ìíîïĩīĭįıǐỉịÌÍÎÏĨĪĬĮİǏỈỊ',
    'j': 'ĵĴ',
    'k': 'ķĶ',
    'l': 'ĺļľŀłĹĻĽĿŁ',
    'n': 'ñńņňŉÑŃŅŇ',
    'o': 'òóôõöøōŏőǒọỏốồổỗộớờởỡợơÒÓÔÕÖØŌŎŐǑỌỎỐỒỔỖỘỚỜỞỠỢƠ',
    'oe': 'œŒ',
    'r': 'ŕŗřŔŖŘ',
    's': 'śŝşšșṣŚŜŞŠȘṢ',
    'ss': 'ß',
    't': 'ţťŧțṭŢŤŦȚṬ',
    'u': 'ùúûüũūŭůűųǔưụủứừửữựÙÚÛÜŨŪŬŮŰŲǓƯỤỦỨỪỬỮỰ',
    'w': 'ŵẁẃẅŴẀẂẄ',
    'y': 'ýÿŷỳỵỷỹÝŸŶỲỴỶỸ',
    'z': 'źżžẓŹŻŽẒ',
  };
  return {
    for (final e in table.entries)
      for (final r in e.value.runes) r: e.key,
  };
}();
