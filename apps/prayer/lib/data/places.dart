import 'package:flutter/foundation.dart';

import 'calc/solar.dart';
import 'fold.dart';

/// A city (or a GPS position named after the nearest city).
@immutable
class Place {
  const Place({
    required this.name,
    required this.country,
    required this.lat,
    required this.lng,
    required this.zone,
    this.names = const {},
    this.region,
    this.regionNames = const {},
    this.population = 0,
    this.fromGps = false,
  });

  /// GeoNames' name (local or English, e.g. "Istanbul", "München").
  final String name;

  /// Names in the app's languages where they differ (tr: İstanbul…).
  final Map<String, String> names;

  /// ISO 3166 country code.
  final String country;

  /// State / province, e.g. "İstanbul" for Kadıköy.
  final String? region;
  final Map<String, String> regionNames;
  final double lat;
  final double lng;

  /// IANA time zone; times are shown in it wherever the phone is.
  final String zone;
  final int population;

  /// Set from "use my location" (coordinates of the device, rounded to
  /// ~1 km, named after the nearest city).
  final bool fromGps;

  String nameIn(String lang) => names[lang] ?? name;

  String? regionIn(String lang) => regionNames[lang] ?? region;

  /// Stable identity (recent cities, favourites of places).
  String get key =>
      '$country:${lat.toStringAsFixed(3)},${lng.toStringAsFixed(3)}';

  Place copyWith({double? lat, double? lng, bool? fromGps}) => Place(
    name: name,
    names: names,
    country: country,
    region: region,
    regionNames: regionNames,
    lat: lat ?? this.lat,
    lng: lng ?? this.lng,
    zone: zone,
    population: population,
    fromGps: fromGps ?? this.fromGps,
  );

  Map<String, Object?> toMap() => {
    'name': name,
    if (names.isNotEmpty) 'names': names,
    'country': country,
    if (region != null) 'region': region,
    if (regionNames.isNotEmpty) 'regionNames': regionNames,
    'lat': lat,
    'lng': lng,
    'zone': zone,
    'population': population,
    if (fromGps) 'fromGps': true,
  };

  static Place? tryParse(Object? json) {
    if (json is! Map) return null;
    final name = json['name'];
    final country = json['country'];
    final lat = json['lat'];
    final lng = json['lng'];
    final zone = json['zone'];
    if (name is! String ||
        country is! String ||
        lat is! num ||
        lng is! num ||
        zone is! String) {
      return null;
    }
    Map<String, String> strings(Object? v) => v is Map
        ? {
            for (final e in v.entries)
              if (e.value is String) '${e.key}': e.value as String,
          }
        : const {};
    return Place(
      name: name,
      names: strings(json['names']),
      country: country,
      region: json['region'] as String?,
      regionNames: strings(json['regionNames']),
      lat: lat.toDouble(),
      lng: lng.toDouble(),
      zone: zone,
      population: (json['population'] as num?)?.toInt() ?? 0,
      fromGps: json['fromGps'] == true,
    );
  }

  @override
  bool operator ==(Object other) =>
      other is Place && other.key == key && other.name == name;

  @override
  int get hashCode => Object.hash(key, name);

  @override
  String toString() => 'Place($name, $country)';
}

/// What a place is, for browsing and suggestions (`kind` column of
/// cities.tsv).
enum PlaceKind {
  other,

  /// A city section (GeoNames PPLX): never suggested on its own.
  section,

  /// A Turkish province's centre that is also a district (merkez ilçe).
  provinceCentre,

  /// The city of a metropolitan province (İstanbul, Ankara…), not itself
  /// a district.
  metroCentre,

  /// Any other Turkish district (ilçe).
  district;

  static PlaceKind parse(String cell) => switch (cell) {
    'x' => section,
    'p' => provinceCentre,
    'c' => metroCentre,
    'd' => district,
    _ => other,
  };

  bool get isCentre => this == provinceCentre || this == metroCentre;
}

/// The 81 provinces of Turkey in licence-plate order (01 Adana … 81
/// Düzce), named as tool/build_cities.py names them.
const kTurkishProvinces = [
  'Adana', 'Adıyaman', 'Afyonkarahisar', 'Ağrı', 'Amasya', 'Ankara', //
  'Antalya', 'Artvin', 'Aydın', 'Balıkesir', 'Bilecik', 'Bingöl', 'Bitlis',
  'Bolu', 'Burdur', 'Bursa', 'Çanakkale', 'Çankırı', 'Çorum', 'Denizli',
  'Diyarbakır', 'Edirne', 'Elazığ', 'Erzincan', 'Erzurum', 'Eskişehir',
  'Gaziantep', 'Giresun', 'Gümüşhane', 'Hakkâri', 'Hatay', 'Isparta',
  'Mersin', 'İstanbul', 'İzmir', 'Kars', 'Kastamonu', 'Kayseri',
  'Kırklareli', 'Kırşehir', 'Kocaeli', 'Konya', 'Kütahya', 'Malatya',
  'Manisa', 'Kahramanmaraş', 'Mardin', 'Muğla', 'Muş', 'Nevşehir', 'Niğde',
  'Ordu', 'Rize', 'Sakarya', 'Samsun', 'Siirt', 'Sinop', 'Sivas', 'Tekirdağ',
  'Tokat', 'Trabzon', 'Tunceli', 'Şanlıurfa', 'Uşak', 'Van', 'Yozgat',
  'Zonguldak', 'Aksaray', 'Bayburt', 'Karaman', 'Kırıkkale', 'Batman',
  'Şırnak', 'Bartın', 'Ardahan', 'Iğdır', 'Yalova', 'Karabük', 'Kilis',
  'Osmaniye', 'Düzce',
];

/// Sorts the way a Turkish reader expects (Ç after C, Ğ after G, I before
/// İ, Ö after O, Ş after S, Ü after U); â, î, û as a, i, u.
String turkishSortKey(String s) {
  const alphabet = 'abcçdefgğhıijklmnoöprsştuüvwxyz';
  final out = StringBuffer();
  for (final ch in s.split('')) {
    var c = switch (ch) {
      'I' => 'ı',
      'İ' => 'i',
      'Â' || 'â' => 'a',
      'Î' || 'î' => 'i',
      'Û' || 'û' => 'u',
      _ => ch.toLowerCase(),
    };
    final i = alphabet.indexOf(c);
    if (i >= 0) c = String.fromCharCode(0x41 + i);
    out.write(c);
  }
  return out.toString();
}

int compareTurkish(String a, String b) =>
    turkishSortKey(a).compareTo(turkishSortKey(b));

/// A Turkish province (il), for browsing its districts.
@immutable
class Province {
  const Province({
    required this.region,
    required this.name,
    required this.plate,
    required this.districtCount,
    required this.population,
  });

  /// Index into the database's admin1 table.
  final int region;
  final String name;

  /// Licence-plate code (1–81), 0 if unknown.
  final int plate;
  final int districtCount;

  /// Sum over its districts (ranks the suggestions).
  final int population;

  @override
  bool operator ==(Object other) => other is Province && other.region == region;

  @override
  int get hashCode => region.hashCode;

  @override
  String toString() => 'Province($plate $name)';
}

/// The offline city database (assets/data/cities.tsv, built from GeoNames
/// by tool/build_cities.py): search by name in any of the app's languages
/// without diacritics, the nearest city to a GPS position, Turkey's
/// provinces and districts, and the biggest cities of a country.
class CityDatabase {
  CityDatabase._(
    this.places,
    this._keys,
    this.highLatitudeCountries,
    this._regionOf,
    this._kinds,
    this._regionNames,
  );

  final List<Place> places;

  /// Folded names per place ("istanbul|estambul|istambul").
  final List<String> _keys;

  /// Countries with land beyond ±45° (Diyanet's Isha angle, see
  /// DiyanetCalculator).
  final Set<String> highLatitudeCountries;

  /// Per place: its admin1 index (-1 = none) and its kind.
  final List<int> _regionOf;
  final List<PlaceKind> _kinds;

  /// Admin1 names by index.
  final List<String> _regionNames;

  static CityDatabase parse(String tsv) {
    var zones = const <String>[];
    var regions = const <(String, Map<String, String>)>[];
    var highLat = <String>{};
    final places = <Place>[];
    final keys = <String>[];
    final regionOf = <int>[];
    final kinds = <PlaceKind>[];
    Map<String, String> pairs(String cell) {
      if (cell.isEmpty) return const {};
      final out = <String, String>{};
      for (final part in cell.split('|')) {
        final i = part.indexOf('=');
        if (i > 0) out[part.substring(0, i)] = part.substring(i + 1);
      }
      return out;
    }

    for (final line in tsv.split('\n')) {
      if (line.isEmpty || line.startsWith('#')) continue;
      final f = line.split('\t');
      if (f.first == '@tz') {
        zones = f.sublist(1);
        continue;
      }
      if (f.first == '@a1') {
        regions = [
          for (final cell in f.sublist(1))
            () {
              final parts = cell.split('|');
              final head = parts.first;
              final name = head.substring(head.indexOf('=') + 1);
              return (name, pairs(parts.skip(1).join('|')));
            }(),
        ];
        continue;
      }
      if (f.first == '@hl') {
        highLat = f.sublist(1).toSet();
        continue;
      }
      if (f.length < 8) continue;
      final names = pairs(f[1]);
      final a1 = int.tryParse(f[3]);
      final region = a1 == null ? null : regions[a1];
      places.add(
        Place(
          name: f[0],
          names: names,
          country: f[2],
          region: region?.$1,
          regionNames: region?.$2 ?? const {},
          lat: double.parse(f[4]),
          lng: double.parse(f[5]),
          zone: zones[int.parse(f[6])],
          population: int.parse(f[7]),
        ),
      );
      regionOf.add(a1 ?? -1);
      kinds.add(PlaceKind.parse(f.length > 8 ? f[8] : ''));
      keys.add({fold(f[0]), for (final n in names.values) fold(n)}.join('|'));
    }
    return CityDatabase._(places, keys, highLat, regionOf, kinds, [
      for (final r in regions) r.$1,
    ]);
  }

  /// Turkey's 81 provinces, in Turkish alphabetical order.
  late final List<Province> turkishProvinces = () {
    final count = <int, int>{};
    final population = <int, int>{};
    for (var i = 0; i < places.length; i++) {
      final region = _regionOf[i];
      if (places[i].country != 'TR' || region < 0) continue;
      switch (_kinds[i]) {
        case PlaceKind.district || PlaceKind.provinceCentre:
          count.update(region, (n) => n + 1, ifAbsent: () => 1);
          population.update(
            region,
            (n) => n + places[i].population,
            ifAbsent: () => places[i].population,
          );
        case PlaceKind.metroCentre:
          count.putIfAbsent(region, () => 0);
        case PlaceKind.other || PlaceKind.section:
          break;
      }
    }
    return [
      for (final e in count.entries)
        Province(
          region: e.key,
          name: _regionNames[e.key],
          plate: kTurkishProvinces.indexOf(_regionNames[e.key]) + 1,
          districtCount: e.value,
          population: population[e.key] ?? 0,
        ),
    ]..sort((a, b) => compareTurkish(a.name, b.name));
  }();

  /// A province's places: its centre first, then every district (ilçe) in
  /// Turkish alphabetical order.
  List<Place> districtsOf(Province province) {
    final centre = <Place>[];
    final districts = <Place>[];
    for (var i = 0; i < places.length; i++) {
      if (_regionOf[i] != province.region) continue;
      switch (_kinds[i]) {
        case PlaceKind.provinceCentre || PlaceKind.metroCentre:
          centre.add(places[i]);
        case PlaceKind.district:
          districts.add(places[i]);
        case PlaceKind.other || PlaceKind.section:
          break;
      }
    }
    districts.sort((a, b) => compareTurkish(a.name, b.name));
    return [...centre, ...districts];
  }

  /// The kind of [place] (one of [places]).
  PlaceKind kindOf(Place place) {
    final i = places.indexOf(place);
    return i < 0 ? PlaceKind.other : _kinds[i];
  }

  /// The biggest cities of [country] (ISO code), suggested before anything
  /// is typed. Turkey: the province centres, biggest province first.
  /// Elsewhere: by population, one per metropolitan area (nothing within
  /// 30 km of a bigger one; never a city section).
  List<Place> topCities(String country, {int limit = 8}) {
    if (country == 'TR') {
      final provinces = [...turkishProvinces]
        ..sort((a, b) => b.population.compareTo(a.population));
      return [for (final p in provinces.take(limit)) districtsOf(p).first];
    }
    final picked = <Place>[];
    for (var i = 0; i < places.length && picked.length < limit; i++) {
      final p = places[i];
      if (p.country != country || _kinds[i] == PlaceKind.section) continue;
      if (picked.any((q) => distanceKm(p.lat, p.lng, q.lat, q.lng) < 30)) {
        continue;
      }
      picked.add(p);
    }
    return picked;
  }

  /// The country most of a time zone's places are in ("Europe/Istanbul"
  /// → TR), or null for an unknown zone.
  String? countryOfZone(String zone) {
    final count = <String, int>{};
    for (final p in places) {
      if (p.zone == zone) {
        count.update(p.country, (n) => n + 1, ifAbsent: () => 1);
      }
    }
    if (count.isEmpty) return null;
    return count.entries.reduce((a, b) => b.value > a.value ? b : a).key;
  }

  /// Places whose name (in any language) starts with [query], or has a
  /// word that does, ignoring case and diacritics. Exact matches first,
  /// then by population.
  List<Place> search(String query, {int limit = 40}) {
    final q = fold(query);
    if (q.isEmpty) return const [];
    final scored = <(int, int)>[];
    for (var i = 0; i < _keys.length; i++) {
      final key = _keys[i];
      var score = -1;
      for (final name in key.split('|')) {
        final s = name == q
            ? 3
            : name.startsWith(q)
            ? 2
            : (name.contains(' $q') ? 1 : -1);
        if (s > score) score = s;
      }
      if (score >= 0) scored.add((score, i));
    }
    scored.sort((a, b) {
      final byScore = b.$1.compareTo(a.$1);
      if (byScore != 0) return byScore;
      return places[b.$2].population.compareTo(places[a.$2].population);
    });
    return [for (final s in scored.take(limit)) places[s.$2]];
  }

  /// The place to name a GPS fix after: the biggest one about as close as
  /// the nearest (a fix in Berlin-Mitte says "Berlin", one in a town says
  /// the town). In Turkey the district (ilçe) itself, as on Diyanet's
  /// list: a fix in Kadıköy says "Kadıköy", not "İstanbul".
  Place? nearest(double lat, double lng) {
    final near = <(double, int)>[];
    for (var i = 0; i < places.length; i++) {
      final p = places[i];
      // Cheap reject before the trigonometry.
      if ((p.lat - lat).abs() > 3) continue;
      near.add((distanceKm(lat, lng, p.lat, p.lng), i));
    }
    if (near.isEmpty) {
      for (var i = 0; i < places.length; i++) {
        final p = places[i];
        near.add((distanceKm(lat, lng, p.lat, p.lng), i));
      }
    }
    if (near.isEmpty) return null;
    near.sort((a, b) => a.$1.compareTo(b.$1));
    if (places[near.first.$2].country == 'TR') {
      final district = near
          .where(
            (n) => switch (_kinds[n.$2]) {
              PlaceKind.district || PlaceKind.provinceCentre => true,
              _ => false,
            },
          )
          .firstOrNull;
      if (district != null && district.$1 < 40) return places[district.$2];
    }
    final closest = near.first.$1;
    final reach = closest * 2 > closest + 3 ? closest * 2 : closest + 3;
    var best = places[near.first.$2];
    for (final (d, i) in near) {
      if (d > reach || d > 25) break;
      if (places[i].population > best.population) best = places[i];
    }
    return best;
  }
}
