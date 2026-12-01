import 'package:flutter/foundation.dart';

import 'places.dart';

/// The country of each app language, when nothing better is known.
const kLanguageCountries = {
  'tr': 'TR',
  'de': 'DE',
  'fr': 'FR',
  'es': 'ES',
  'pt': 'PT',
  'id': 'ID',
  'en': 'GB',
};

/// Which cities the picker offers before anything is typed.
@immutable
class CitySuggestions {
  const CitySuggestions({
    required this.country,
    required this.popular,
    this.nearbyCountry,
    this.nearby = const [],
    this.turkey = false,
  });

  /// Whose biggest cities [popular] are (ISO code).
  final String country;
  final List<Place> popular;

  /// Where the phone's time zone is, when that's another country (a
  /// Turkish speaker in Germany): its biggest cities in [nearby].
  final String? nearbyCountry;
  final List<Place> nearby;

  /// Offer Turkey's province → district browser.
  final bool turkey;
}

/// The country whose cities to suggest: Turkey for a Turkish UI;
/// otherwise the phone's region (its locale), else its time zone's
/// country, else the UI language's country.
String suggestionCountry({
  required String language,
  String? localeCountry,
  String? zoneCountry,
}) {
  if (language == 'tr') return 'TR';
  if (localeCountry != null && localeCountry.length == 2) {
    return localeCountry.toUpperCase();
  }
  return zoneCountry ?? kLanguageCountries[language] ?? 'GB';
}

CitySuggestions citySuggestions(
  CityDatabase db, {
  required String language,
  String? localeCountry,
  String? zone,
  int popular = 8,
  int nearby = 4,
}) {
  final zoneCountry = zone == null ? null : db.countryOfZone(zone);
  var country = suggestionCountry(
    language: language,
    localeCountry: localeCountry,
    zoneCountry: zoneCountry,
  );
  var top = db.topCities(country, limit: popular);
  if (top.isEmpty) {
    // A region the database has no city for (e.g. "001"): the language's.
    country = kLanguageCountries[language] ?? 'GB';
    top = db.topCities(country, limit: popular);
  }
  final elsewhere = zoneCountry != null && zoneCountry != country
      ? zoneCountry
      : null;
  return CitySuggestions(
    country: country,
    popular: top,
    nearbyCountry: elsewhere,
    nearby: elsewhere == null
        ? const []
        : db.topCities(elsewhere, limit: nearby),
    turkey: country == 'TR' || elsewhere == 'TR' || language == 'tr',
  );
}

/// Regional-indicator flag for an ISO country code ("TR" → 🇹🇷).
String flagOf(String cc) => cc.length != 2
    ? ''
    : String.fromCharCodes(cc.toUpperCase().codeUnits.map((c) => c + 127397));
