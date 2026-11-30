#!/usr/bin/env python3
"""Builds assets/data/cities.tsv, the offline city database.

    python3 -I tool/build_cities.py <download dir>      # from apps/prayer

Source: GeoNames (geonames.org), CC BY 4.0 — attribution in the app's
sources screen and in ASSETS.md. Downloads into <download dir> (once):
cities15000.zip, admin1CodesASCII.txt, TR.zip, alternateNamesV2.zip.

Contents:
  * every place in cities15000 (population ≥ 15 000);
  * Turkish districts (ADM2, population ≥ 15 000) that cities15000 lacks,
    e.g. Kadıköy or Beşiktaş: in Turkey people pick their ilçe;
  * names in the app's languages where they differ (Münih, Mekke,
    Londres…), for display and search;
  * admin1 (state/province) names, the IANA zone and the population.

Format (UTF-8, tab separated):
  # comment lines
  @tz   <zone>…                     zone table, referenced by index
  @a1   <cc.code>=<name>[|tr=…]…    admin1 table, referenced by index
  @hl   <cc>…                       countries with land beyond ±45°
  name  names  cc  a1  lat  lng  tz  pop
names = "tr=İstanbul|de=…" (only the ones that differ from name).
"""
import collections
import re
import io
import math
import pathlib
import sys
import urllib.request
import zipfile

LANGS = ['tr', 'en', 'de', 'fr', 'es', 'pt', 'id']
BASE = 'https://download.geonames.org/export/dump/'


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
            'cc': f[8], 'a1': f[10], 'pop': int(f[14] or 0), 'tz': f[17],
        })
    print(f'cities15000: {len(places)}', file=sys.stderr)

    # Turkish districts missing from cities15000.
    tr_by_fold = collections.defaultdict(list)
    for p in places:
        if p['cc'] == 'TR':
            tr_by_fold[fold(p['name'])].append(p)
    added = 0
    for line in read_zip_text(tr_zip, 'TR.txt'):
        f = line.split('\t')
        if f[7] != 'ADM2' or int(f[14] or 0) < 15000:
            continue
        here = (float(f[4]), float(f[5]))
        same = [p for p in tr_by_fold[fold(f[1])] if km((p['lat'], p['lng']), here) < 25]
        if same:
            continue
        places.append({
            'id': f[0], 'name': f[1], 'lat': here[0], 'lng': here[1], 'cc': 'TR',
            'a1': f[10], 'pop': int(f[14]), 'tz': f[17] or 'Europe/Istanbul',
        })
        added += 1
    print(f'Turkish districts added: {added}', file=sys.stderr)

    # admin1 names (+ their geonameids for localized names).
    admin1 = {}
    admin1_ids = {}
    for line in admin1_txt.read_text(encoding='utf-8').splitlines():
        code, name, _ascii, gid = line.split('\t')
        admin1[code] = name
        admin1_ids[gid] = code

    # Localized names from the alternate names table.
    wanted = {p['id'] for p in places} | set(admin1_ids)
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

    zones = sorted({p['tz'] for p in places})
    zone_index = {z: i for i, z in enumerate(zones)}
    a1_codes = sorted({f"{p['cc']}.{p['a1']}" for p in places if f"{p['cc']}.{p['a1']}" in admin1})
    a1_index = {c: i for i, c in enumerate(a1_codes)}
    code_to_gid = {v: k for k, v in admin1_ids.items()}
    high_lat = sorted({p['cc'] for p in places if abs(p['lat']) > 45})

    places.sort(key=lambda p: (-p['pop'], p['name']))
    lines = [
        '# GeoNames (geonames.org) cities15000 + Turkish districts, CC BY 4.0.',
        '# Generated by tool/build_cities.py. Columns: name, names, cc, admin1, lat, lng, zone, population.',
        '@tz\t' + '\t'.join(zones),
    ]
    a1_cells = []
    for code in a1_codes:
        names = localized(code_to_gid.get(code, ''), admin1[code])
        # "Bursa İli" (Bursa province) reads as just "Bursa" next to a city.
        if 'tr' in names:
            names['tr'] = re.sub(r'\s+(İli|ili)$', '', names['tr'])
        cell = f'{code}={admin1[code]}' + ''.join(f'|{k}={v}' for k, v in names.items())
        a1_cells.append(cell.replace('\t', ' '))
    lines.append('@a1\t' + '\t'.join(a1_cells))
    lines.append('@hl\t' + '\t'.join(high_lat))
    for p in places:
        names = localized(p['id'], p['name'])
        a1 = a1_index.get(f"{p['cc']}.{p['a1']}", '')
        lines.append('\t'.join([
            p['name'],
            '|'.join(f'{k}={v}' for k, v in names.items()),
            p['cc'],
            str(a1),
            f"{p['lat']:.4f}".rstrip('0').rstrip('.'),
            f"{p['lng']:.4f}".rstrip('0').rstrip('.'),
            str(zone_index[p['tz']]),
            str(p['pop']),
        ]))
    target = root / 'assets' / 'data' / 'cities.tsv'
    target.write_text('\n'.join(lines) + '\n', encoding='utf-8')
    print(f'{len(places)} places, {len(zones)} zones, {len(a1_codes)} admin1 → {target} '
          f'({target.stat().st_size / 1e6:.2f} MB); high-latitude countries: {len(high_lat)}', file=sys.stderr)


if __name__ == '__main__':
    main()
