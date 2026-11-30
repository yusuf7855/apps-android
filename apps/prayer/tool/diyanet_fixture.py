#!/usr/bin/env python3
"""Fetches Diyanet's official yearly prayer-time tables for a few cities
into a test fixture (test/fixtures/diyanet_2026.json).

    python3 -I tool/diyanet_fixture.py > test/fixtures/diyanet_2026.json

Run once; the output is committed (times are facts, not text). Each city's
coordinates are its GeoNames centre (cities15000), which is what the app
uses for that city. Source pages:
https://namazvakitleri.diyanet.gov.tr/tr-TR/<id>/<slug> ("Yıllık" tab).
"""
import datetime
import html
import json
import re
import sys
import urllib.request

# (name, Diyanet id, slug, GeoNames lat, lng, IANA zone)
CITIES = [
    ('İstanbul', 9541, 'istanbul', 41.01384, 28.94966, 'Europe/Istanbul'),
    ('Ankara', 9206, 'ankara', 39.91987, 32.85427, 'Europe/Istanbul'),
    ('İzmir', 9560, 'izmir', 38.41273, 27.13838, 'Europe/Istanbul'),
    ('Antalya', 9225, 'antalya', 36.90812, 30.69556, 'Europe/Istanbul'),
    ('Erzurum', 9451, 'erzurum', 39.90861, 41.27694, 'Europe/Istanbul'),
    ('Van', 9930, 'van', 38.49457, 43.38323, 'Europe/Istanbul'),
    ('Berlin', 11002, 'berlin', 52.52437, 13.41053, 'Europe/Berlin'),
    ('Hamburg', 11012, 'hamburg', 53.55073, 9.99302, 'Europe/Berlin'),
    ('Amsterdam', 13976, 'amsterdam', 52.37403, 4.88969, 'Europe/Amsterdam'),
    ('London', 14096, 'londra', 51.50853, -0.12574, 'Europe/London'),
    ('Oslo', 15702, 'oslo', 59.91273, 10.74609, 'Europe/Oslo'),
    ('Paris', 13382, 'paris', 48.85341, 2.3488, 'Europe/Paris'),
    ('Vienna', 11618, 'viyana', 48.20849, 16.37208, 'Europe/Vienna'),
    ('Madrid', 14263, 'madrid', 40.4165, -3.70256, 'Europe/Madrid'),
    ('Baku', 11631, 'baku', 40.37767, 49.89201, 'Asia/Baku'),
    ('New York', 8903, 'new-york', 40.71427, -74.00597, 'America/New_York'),
    ('Cairo', 15474, 'kahire', 30.06263, 31.24967, 'Africa/Cairo'),
    ('Jakarta', 12726, 'jakarta', -6.21462, 106.84513, 'Asia/Jakarta'),
    ('Sydney', 22182, 'sydney', -33.86785, 151.20732, 'Australia/Sydney'),
    ('Brussels', 11915, 'bruksel', 50.85045, 4.34878, 'Europe/Brussels'),
    ('Zürich', 14547, 'zurih', 47.36667, 8.55, 'Europe/Zurich'),
    ('Rome', 14588, 'roma', 41.89193, 12.51133, 'Europe/Rome'),
    ('Sofia', 12237, 'sofya', 42.69751, 23.32415, 'Europe/Sofia'),
    ('Stockholm', 14351, 'stockholm', 59.32938, 18.06871, 'Europe/Stockholm'),
    ('Toronto', 9118, 'toronto', 43.65333, -79.38389, 'America/Toronto'),
]

MONTHS = {
    'Ocak': 1, 'Şubat': 2, 'Mart': 3, 'Nisan': 4, 'Mayıs': 5, 'Haziran': 6,
    'Temmuz': 7, 'Ağustos': 8, 'Eylül': 9, 'Ekim': 10, 'Kasım': 11, 'Aralık': 12,
}


def fetch(city_id, slug):
    url = f'https://namazvakitleri.diyanet.gov.tr/tr-TR/{city_id}/{slug}-icin-namaz-vakti'
    req = urllib.request.Request(url, headers={'User-Agent': 'Mozilla/5.0'})
    with urllib.request.urlopen(req, timeout=60) as r:
        return url, r.read().decode('utf-8')


def yearly_rows(page):
    start = page.index('id="tab-2"')
    end = page.find('</table>', start)
    rows = []
    for tr in re.findall(r'<tr>(.*?)</tr>', page[start:end], re.S):
        cells = [html.unescape(re.sub(r'<[^>]+>', '', c)).strip()
                 for c in re.findall(r'<td[^>]*>(.*?)</td>', tr, re.S)]
        if len(cells) != 8:
            continue
        day, month, year = cells[0].split()[:3]
        date = datetime.date(int(year), MONTHS[month], int(day))
        rows.append([date.isoformat(), *cells[2:8], cells[1]])
    return rows


def main():
    out = {
        '_source': 'Diyanet İşleri Başkanlığı, namazvakitleri.diyanet.gov.tr '
                   '(yearly tables). Columns: date, imsak, güneş, öğle, '
                   'ikindi, akşam, yatsı, Hijri date (Diyanet).',
        '_retrieved': datetime.date.today().isoformat(),
        'cities': [],
    }
    for name, city_id, slug, lat, lng, zone in CITIES:
        url, page = fetch(city_id, slug)
        rows = yearly_rows(page)
        print(f'{name}: {len(rows)} days', file=sys.stderr)
        out['cities'].append({
            'name': name, 'url': url, 'lat': lat, 'lng': lng, 'tz': zone,
            'days': rows,
        })
    json.dump(out, sys.stdout, ensure_ascii=False, separators=(',', ':'))
    sys.stdout.write('\n')


if __name__ == '__main__':
    main()
