/// Countries with land (a city of 15 000+) beyond ±45° of latitude — the
/// `@hl` line of assets/data/cities.tsv, kept here so prayer times don't
/// wait for the city database to load (test/data_test.dart checks they
/// agree). Diyanet uses Isha 16° in these countries (see diyanet.dart).
const kHighLatitudeCountries = {
  'AR', 'AT', 'AX', 'BA', 'BE', 'BY', 'CA', 'CH', 'CL', 'CN', 'CZ', 'DE', //
  'DK', 'EE', 'FI', 'FK', 'FO', 'FR', 'GB', 'GG', 'GL', 'GS', 'HR', 'HU',
  'IE', 'IM', 'IS', 'IT', 'JE', 'JP', 'KZ', 'LI', 'LT', 'LU', 'LV', 'MD',
  'MN', 'NL', 'NO', 'NZ', 'PL', 'PM', 'RO', 'RS', 'RU', 'SE', 'SI', 'SJ',
  'SK', 'TF', 'UA', 'US',
};
