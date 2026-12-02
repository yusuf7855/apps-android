#!/usr/bin/env python3
"""Builds assets/data/cities.tsv, the offline city database.

    python3 -I tool/build_cities.py <download dir>      # from apps/prayer

Source: GeoNames (geonames.org), CC BY 4.0 — attribution in the app's
sources screen and in ASSETS.md. Downloads into <download dir> (once):
cities15000.zip, admin1CodesASCII.txt, TR.zip, alternateNamesV2.zip.

Contents:
  * every place in cities15000 (population ≥ 15 000);
  * every Turkish district (ilçe: GeoNames ADM2, all of them whatever
    their population) at its town centre, named as Diyanet lists it
    ("Kâhta", not "Kâhta İlçesi"; a province's central district under the
    province's name): in Turkey people pick their il, then their ilçe;
  * the 81 provinces under their official Turkish names;
  * names in the app's languages where they differ (Münih, Mekke,
    Londres…), for display and search;
  * admin1 (state/province) names, the IANA zone and the population.

Format (UTF-8, tab separated):
  # comment lines
  @tz   <zone>…                     zone table, referenced by index
  @a1   <cc.code>=<name>[|tr=…]…    admin1 table, referenced by index
  @hl   <cc>…                       countries with land beyond ±45°
  name  names  cc  a1  lat  lng  tz  pop  [kind]
names = "tr=İstanbul|de=…" (only the ones that differ from name); "~es=…" is a
search-only alias (another name of a Turkish province centre).
kind (optional): p = a Turkish province's centre that is also a district
(merkez ilçe), c = a province's centre that is not a district (the city of
a metropolitan province: İstanbul, Ankara…), d = any other Turkish
district, x = a section of a bigger city (GeoNames PPLX); empty otherwise.
"""
import collections
import io
import math
import pathlib
import re
import sys
import urllib.request
import zipfile

LANGS = ['tr', 'en', 'de', 'fr', 'es', 'pt', 'id']
BASE = 'https://download.geonames.org/export/dump/'

# The 81 provinces in licence-plate order (01 Adana … 81 Düzce); the app has
# the same list (lib/data/places.dart, kTurkishProvinces).
TR_PROVINCES = [
    'Adana', 'Adıyaman', 'Afyonkarahisar', 'Ağrı', 'Amasya', 'Ankara', 'Antalya', 'Artvin', 'Aydın',
    'Balıkesir', 'Bilecik', 'Bingöl', 'Bitlis', 'Bolu', 'Burdur', 'Bursa', 'Çanakkale', 'Çankırı', 'Çorum',
    'Denizli', 'Diyarbakır', 'Edirne', 'Elazığ', 'Erzincan', 'Erzurum', 'Eskişehir', 'Gaziantep', 'Giresun',
    'Gümüşhane', 'Hakkâri', 'Hatay', 'Isparta', 'Mersin', 'İstanbul', 'İzmir', 'Kars', 'Kastamonu', 'Kayseri',
    'Kırklareli', 'Kırşehir', 'Kocaeli', 'Konya', 'Kütahya', 'Malatya', 'Manisa', 'Kahramanmaraş', 'Mardin',
    'Muğla', 'Muş', 'Nevşehir', 'Niğde', 'Ordu', 'Rize', 'Sakarya', 'Samsun', 'Siirt', 'Sinop', 'Sivas',
    'Tekirdağ', 'Tokat', 'Trabzon', 'Tunceli', 'Şanlıurfa', 'Uşak', 'Van', 'Yozgat', 'Zonguldak', 'Aksaray',
    'Bayburt', 'Karaman', 'Kırıkkale', 'Batman', 'Şırnak', 'Bartın', 'Ardahan', 'Iğdır', 'Yalova', 'Karabük',
    'Kilis', 'Osmaniye', 'Düzce',
]
assert len(TR_PROVINCES) == 81

TR_LETTERS = set('çğıöşüâîûÇĞİÖŞÜÂÎÛ')


def download(dir_, name):
    path = dir_ / name
    if not path.exists():
        print(f'downloading {name}…', file=sys.stderr)
        urllib.request.urlretrieve(BASE + name, path)
    return path


def read_zip_text(path, member):
    with zipfile.ZipFile(path) as z:
        with z.open(member) as f:
            for line in io.TextIOWrapper(f, encoding='utf-8'):
                yield line.rstrip('\n')


def km(a, b):
    lat1, lng1, lat2, lng2 = map(math.radians, (a[0], a[1], b[0], b[1]))
    h = math.sin((lat2 - lat1) / 2) ** 2 + math.cos(lat1) * math.cos(lat2) * math.sin((lng2 - lng1) / 2) ** 2
    return 6371 * 2 * math.asin(math.sqrt(h))


FOLD = str.maketrans({
    'ı': 'i', 'İ': 'i', 'ş': 's', 'Ş': 's', 'ğ': 'g', 'Ğ': 'g', 'ü': 'u', 'Ü': 'u',
    'ö': 'o', 'Ö': 'o', 'ç': 'c', 'Ç': 'c', 'â': 'a', 'î': 'i', 'û': 'u',
})


def fold(s):
    import unicodedata
    s = s.translate(FOLD).lower()
    s = unicodedata.normalize('NFKD', s)
    return ''.join(c for c in s if not unicodedata.combining(c))


# GeoNames quirks, spelled as on the official list of districts.
TR_RENAME = {
    'Şemdinni': 'Şemdinli',
    'Şebin Karahisar': 'Şebinkarahisar',
    'Marmara Ereğlisi': 'Marmaraereğlisi',
}
# GeoNames ADM2 entries that are not districts.
TR_NOT_DISTRICTS = {'Doski Aşireti Bölgesi'}


def clean_district(name):
    """'Kâhta İlçesi' → 'Kâhta', 'Siirt Merkez' → 'Siirt',
    'Muradiye / Berkri' → 'Muradiye'."""
    name = re.sub(r'\s+(İlçesi|Ilcesi|ilçesi|District)$', '', name.strip())
    name = re.sub(r'\s*/.*$', '', name)
    name = re.sub(r'\s+Merkez$', '', name)
    return TR_RENAME.get(name, name)


def best_spelling(names):
    """Of spellings of one name, the one with Turkish letters ('Beypazarı'
    over 'Beypazari')."""
    names = [n for n in names if n]
    return max(names, key=lambda n: sum(c in TR_LETTERS for c in n)) if names else None


def turkey(tr_zip, places, alt_tr):
    """Every ilçe at its town centre and the province centres, with kinds.
    Returns (places, {admin1 code: official province name})."""
    adm1, adm2, towns = {}, [], []
    for line in read_zip_text(tr_zip, 'TR.txt'):
        f = line.split('\t')
        if f[7] == 'ADM1':
            adm1[f[10]] = f[1]
        elif f[7] == 'ADM2':
            adm2.append(f)
        elif f[6] == 'P':
            towns.append(f)
    # GeoNames province names ("Bursa Province", "Canakkale") → official.
    official = {fold(n): n for n in TR_PROVINCES}
    province = {}
    for code, name in adm1.items():
        key = fold(re.sub(r'\s+(Province|İli|ili)$', '', name))
        assert key in official, f'unknown province {name}'
        province[code] = official[key]
    assert len(set(province.values())) == 81, 'not all 81 provinces'

    rank = {'PPLC': 0, 'PPLA': 1, 'PPLA2': 2, 'PPL': 3, 'PPLX': 4}
    by_fold = collections.defaultdict(list)  # (a1, folded name) → towns
    for t in towns:
        by_fold[(t[10], fold(clean_district(t[1])))].append(t)
    capital = {t[10]: t for t in towns if t[7] in ('PPLA', 'PPLC')}
    assert len(capital) == 81, 'a province without its centre'

    districts = []  # (place, is the province's central district)
    for f in adm2:
        if f[1] in TR_NOT_DISTRICTS:
            continue
        a1 = f[10]
        il = province[a1]
        base = clean_district(f[1])
        here = (float(f[4]), float(f[5]))
        merkez = f[1].endswith(' Merkez') or not base or fold(base) == fold(il)
        if merkez:
            seat = capital[a1]
            name = il
        else:
            # The district's town: same name, same province, nearby.
            near = [t for t in by_fold[(a1, fold(base))]
                    if t[7] in rank and km((float(t[4]), float(t[5])), here) < 40]
            near.sort(key=lambda t: (rank[t[7]], km((float(t[4]), float(t[5])), here)))
            seat = near[0] if near else None
            spellings = [base, clean_district(alt_tr.get(f[0], ''))]
            if seat:
                spellings += [seat[1], alt_tr.get(seat[0], '')]
            name = best_spelling([n for n in spellings if fold(n) == fold(base)])
        src = seat or f
        districts.append(({
            'id': src[0], 'name': name, 'lat': float(src[4]), 'lng': float(src[5]), 'cc': 'TR',
            'a1': a1, 'pop': max(int(f[14] or 0), int(src[14] or 0)),
            'tz': src[17] or 'Europe/Istanbul', 'fcode': src[7],
        }, merkez))

    # Into cities15000: a district's town already there becomes the
    # district; other spellings of it nearby are dropped.
    tr_places = [p for p in places if p['cc'] == 'TR']
    others = [p for p in places if p['cc'] != 'TR']
    by_id = {p['id']: p for p in tr_places}
    out, taken = [], set()
    for d, merkez in districts:
        if d['id'] in taken:
            continue  # two ADM2 on one town (rare GeoNames duplicates)
        p = by_id.get(d['id'])
        if p is not None:
            p.update(name=d['name'], pop=max(p['pop'], d['pop']))
            d = p
        d['kind'] = 'p' if merkez else 'd'
        d['district'] = True
        taken.add(d['id'])
        out.append(d)
    names = collections.defaultdict(list)
    for d in out:
        names[(d['a1'], fold(d['name']))].append(d)
    metro = 0
    for a1, t in capital.items():
        if t[0] in taken:
            # The centre is a district of its own (Adapazarı, İzmit…).
            for d in out:
                if d['id'] == t[0]:
                    d['kind'] = 'p'
            continue
        # A metropolitan province's city (İstanbul): not a district itself.
        p = by_id.get(t[0]) or {
            'id': t[0], 'name': t[1], 'lat': float(t[4]), 'lng': float(t[5]), 'cc': 'TR', 'a1': a1,
            'pop': int(t[14] or 0), 'tz': t[17] or 'Europe/Istanbul', 'fcode': t[7],
        }
        p['kind'] = 'c'
        taken.add(p['id'])
        out.append(p)
        metro += 1
    dropped = 0
    for p in tr_places:
        if p['id'] in taken:
            continue
        twins = names.get((p['a1'], fold(clean_district(p['name']))), [])
        if any(km((p['lat'], p['lng']), (d['lat'], d['lng'])) < 25 for d in twins):
            dropped += 1
            continue
        out.append(p)
    print(f'Turkey: {sum(1 for p in out if p.get("district"))} districts, {metro} metropolitan centres, '
          f'{dropped} duplicates dropped, {len(out)} places', file=sys.stderr)
    return others + out, province


def main():
    root = pathlib.Path(__file__).resolve().parent.parent
    dl = pathlib.Path(sys.argv[1])
    dl.mkdir(parents=True, exist_ok=True)
    cities_zip = download(dl, 'cities15000.zip')
    admin1_txt = download(dl, 'admin1CodesASCII.txt')
    tr_zip = download(dl, 'TR.zip')
    alt_zip = download(dl, 'alternateNamesV2.zip')

    places = []  # dicts
    for line in read_zip_text(cities_zip, 'cities15000.txt'):
        f = line.split('\t')
        places.append({
            'id': f[0], 'name': f[1], 'lat': float(f[4]), 'lng': float(f[5]),
            'cc': f[8], 'a1': f[10], 'pop': int(f[14] or 0), 'tz': f[17], 'fcode': f[7],
        })
    print(f'cities15000: {len(places)}', file=sys.stderr)

    # admin1 names (+ their geonameids for localized names).
    admin1 = {}
    admin1_ids = {}
    for line in admin1_txt.read_text(encoding='utf-8').splitlines():
        code, name, _ascii, gid = line.split('\t')
        admin1[code] = name
        admin1_ids[gid] = code

    # Turkish districts and towns: their Turkish spellings are wanted too.
    tr_ids = set()
    for line in read_zip_text(tr_zip, 'TR.txt'):
        f = line.split('\t')
        if f[7] == 'ADM2' or f[6] == 'P':
            tr_ids.add(f[0])

    # Localized names from the alternate names table.
    wanted = {p['id'] for p in places} | set(admin1_ids) | tr_ids
    best = {}  # (gid, lang) → (score, name)
    for line in read_zip_text(alt_zip, 'alternateNamesV2.txt'):
        f = line.split('\t')
        gid, lang = f[1], f[2]
        if lang not in LANGS or gid not in wanted:
            continue
        name = f[3]
        preferred, short, colloquial, historic = (x == '1' for x in f[4:8])
        if colloquial or historic or not name or len(name) > 40:
            continue
        score = (2 if preferred else 0) + (0 if short else 1)
        key = (gid, lang)
        if key not in best or score > best[key][0]:
            best[key] = (score, name)

    def localized(gid, base):
        out = {}
        for lang in LANGS:
            hit = best.get((gid, lang))
            if hit and hit[1] != base:
                out[lang] = hit[1]
        return out

    alt_tr = {gid: name for (gid, lang), (_, name) in best.items() if lang == 'tr' and gid in tr_ids}
    places, tr_province = turkey(tr_zip, places, alt_tr)

    zones = sorted({p['tz'] for p in places})
    zone_index = {z: i for i, z in enumerate(zones)}
    a1_codes = sorted({f"{p['cc']}.{p['a1']}" for p in places if f"{p['cc']}.{p['a1']}" in admin1})
    a1_index = {c: i for i, c in enumerate(a1_codes)}
    code_to_gid = {v: k for k, v in admin1_ids.items()}
    high_lat = sorted({p['cc'] for p in places if abs(p['lat']) > 45})

    places.sort(key=lambda p: (-p['pop'], p['name']))
    lines = [
        '# GeoNames (geonames.org) cities15000 + every Turkish district, CC BY 4.0.',
        '# Generated by tool/build_cities.py. Columns: name, names, cc, admin1, lat, lng, zone, population, kind.',
        '@tz\t' + '\t'.join(zones),
    ]
    a1_cells = []
    for code in a1_codes:
        names = localized(code_to_gid.get(code, ''), admin1[code])
        # "Bursa İli" (Bursa province) reads as just "Bursa" next to a city.
        if 'tr' in names:
            names['tr'] = re.sub(r'\s+(İli|ili)$', '', names['tr'])
        base = admin1[code]
        if code.startswith('TR.'):
            # Turkish provinces by their official names, in every language.
            base, names = tr_province[code.split('.')[1]], {}
        cell = f'{code}={base}' + ''.join(f'|{k}={v}' for k, v in names.items())
        a1_cells.append(cell.replace('\t', ' '))
    lines.append('@a1\t' + '\t'.join(a1_cells))
    lines.append('@hl\t' + '\t'.join(high_lat))
    for p in places:
        names = localized(p['id'], p['name'])
        if p.get('kind') in ('p', 'c', 'd'):
            # Turkish districts and province centres go by their Turkish
            # names in every language ("Kadıköy", not "Chalkedon";
            # "Şanlıurfa", not "Sanliurfa"), except a capital İ written I
            # elsewhere ("Istanbul", "Izmir").
            turkish = names.get('tr', p['name']) if p['kind'] == 'c' else p['name']
            if p['name'] != turkish:
                names.setdefault('en', p['name'])
            p['name'] = turkish
            dotless = turkish.replace('İ', 'I')
            # Other names of a province centre ("Estambul", "Esmirna") are
            # still found by search: "~es=Estambul" is an alias, not shown.
            aliases = {f'~{k}': v for k, v in names.items()
                       if p['kind'] != 'd' and k != 'tr' and v != dotless
                       and fold(v) != fold(turkish)}
            names = {k: v for k, v in names.items()
                     if k != 'tr' and v != turkish and v == dotless}
            names.update(aliases)
        a1 = a1_index.get(f"{p['cc']}.{p['a1']}", '')
        kind = p.get('kind') or ('x' if p.get('fcode') == 'PPLX' else '')
        cells = [
            p['name'],
            '|'.join(f'{k}={v}' for k, v in names.items()),
            p['cc'],
            str(a1),
            f"{p['lat']:.4f}".rstrip('0').rstrip('.'),
            f"{p['lng']:.4f}".rstrip('0').rstrip('.'),
            str(zone_index[p['tz']]),
            str(p['pop']),
        ]
        if kind:
            cells.append(kind)
        lines.append('\t'.join(cells))
    target = root / 'assets' / 'data' / 'cities.tsv'
    target.write_text('\n'.join(lines) + '\n', encoding='utf-8')
    print(f'{len(places)} places, {len(zones)} zones, {len(a1_codes)} admin1 → {target} '
          f'({target.stat().st_size / 1e6:.2f} MB); high-latitude countries: {len(high_lat)}', file=sys.stderr)


if __name__ == '__main__':
    main()
