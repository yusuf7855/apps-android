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

/// The offline city database (assets/data/cities.tsv, built from GeoNames
/// by tool/build_cities.py): search by name in any of the app's languages
/// without diacritics, and the nearest city to a GPS position.
class CityDatabase {
  CityDatabase._(this.places, this._keys, this.highLatitudeCountries);

  final List<Place> places;

  /// Folded names per place ("istanbul|estambul|istambul").
  final List<String> _keys;

  /// Countries with land beyond ±45° (Diyanet's Isha angle, see
  /// DiyanetCalculator).
  final Set<String> highLatitudeCountries;

  static CityDatabase parse(String tsv) {
    var zones = const <String>[];
    var regions = const <(String, Map<String, String>)>[];
    var highLat = <String>{};
    final places = <Place>[];
    final keys = <String>[];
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
      keys.add({fold(f[0]), for (final n in names.values) fold(n)}.join('|'));
    }
    return CityDatabase._(places, keys, highLat);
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
  /// the town).
  Place? nearest(double lat, double lng) {
    final near = <(double, Place)>[];
    for (final p in places) {
      // Cheap reject before the trigonometry.
      if ((p.lat - lat).abs() > 3) continue;
      near.add((distanceKm(lat, lng, p.lat, p.lng), p));
    }
    if (near.isEmpty) {
      for (final p in places) {
        near.add((distanceKm(lat, lng, p.lat, p.lng), p));
      }
    }
    if (near.isEmpty) return null;
    near.sort((a, b) => a.$1.compareTo(b.$1));
    final closest = near.first.$1;
    final reach = closest * 2 > closest + 3 ? closest * 2 : closest + 3;
    var best = near.first.$2;
    for (final (d, p) in near) {
      if (d > reach || d > 25) break;
      if (p.population > best.population) best = p;
    }
    return best;
  }
}
