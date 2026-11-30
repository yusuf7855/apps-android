#!/usr/bin/env python3
"""Builds assets/data/verses.json: the curated daily verses and the 30
Ramadan-day verses, in Arabic with three translations.

    python3 -I tool/build_verses.py            # from apps/prayer

Texts come from api.alquran.cloud and are stored exactly as served (one
string per verse; never edited, trimmed or re-joined):
  * ar  quran-uthmani   Tanzil Quran Text (Uthmani), CC BY 3.0, verbatim
                        only, attribution + link to tanzil.net. As served by
                        the API, verse 1 of a surah carries the basmala.
  * tr  tr.yazir        Elmalılı Hamdi Yazır (d. 1942), public domain
  * en  en.pickthall    M. M. Pickthall (1930), public domain
  * id  id.indonesian   Kementerian Agama RI (Indonesian government)

The selection reads well on its own and suits a daily notification:
mercy, hope, patience, gratitude, prayer and remembrance, trust,
forgiveness, good character, knowledge, the Quran, and fasting. Verses
that need their context not to be misread (laws of war, punishments,
polemics) are left out. Reproducible: the same refs give the same file.
"""
import json
import pathlib
import sys
import time
import urllib.request

EDITIONS = ['quran-uthmani', 'tr.yazir', 'en.pickthall', 'id.indonesian']
KEYS = ['ar', 'tr', 'en', 'id']

# (surah, first ayah, last ayah, themes)
DAILY = [
    (39, 53, 53, ['mercy', 'hope', 'forgiveness']),
    (15, 49, 49, ['mercy', 'forgiveness']),
    (12, 87, 87, ['hope']),
    (94, 5, 6, ['hope', 'patience']),
    (93, 3, 5, ['hope', 'mercy']),
    (65, 3, 3, ['trust']),
    (9, 51, 51, ['trust']),
    (13, 28, 28, ['remembrance']),
    (2, 152, 152, ['remembrance', 'gratitude']),
    (2, 186, 186, ['dua']),
    (40, 60, 60, ['dua']),
    (2, 153, 153, ['patience', 'prayer']),
    (2, 155, 156, ['patience']),
    (16, 127, 127, ['patience']),
    (39, 10, 10, ['patience']),
    (14, 7, 7, ['gratitude']),
    (31, 12, 12, ['gratitude', 'knowledge']),
    (31, 17, 17, ['patience', 'prayer', 'character']),
    (31, 18, 19, ['character']),
    (17, 24, 24, ['family', 'dua']),
    (49, 10, 10, ['character']),
    (49, 13, 13, ['character']),
    (41, 34, 34, ['character']),
    (25, 63, 63, ['character']),
    (3, 134, 134, ['character', 'forgiveness']),
    (2, 263, 263, ['character', 'charity']),
    (2, 261, 261, ['charity']),
    (3, 8, 8, ['dua']),
    (2, 201, 201, ['dua']),
    (25, 74, 74, ['dua', 'family']),
    (14, 40, 41, ['dua', 'prayer', 'family']),
    (20, 25, 28, ['dua']),
    (20, 114, 114, ['knowledge', 'dua']),
    (21, 87, 87, ['dua', 'forgiveness']),
    (21, 83, 83, ['dua', 'patience']),
    (7, 23, 23, ['dua', 'forgiveness']),
    (3, 190, 190, ['remembrance', 'knowledge']),
    (112, 1, 4, ['faith']),
    (103, 1, 3, ['patience', 'character']),
    (113, 1, 5, ['dua']),
    (114, 1, 6, ['dua']),
    (33, 41, 42, ['remembrance']),
    (33, 56, 56, ['remembrance']),
    (62, 9, 9, ['prayer', 'friday']),
    (62, 10, 10, ['remembrance', 'friday']),
    (29, 45, 45, ['prayer', 'remembrance']),
    (20, 14, 14, ['prayer', 'faith']),
    (11, 114, 114, ['prayer', 'forgiveness']),
    (2, 45, 45, ['prayer', 'patience']),
    (23, 1, 2, ['prayer']),
    (8, 2, 2, ['faith', 'trust']),
    (11, 6, 6, ['trust']),
    (6, 59, 59, ['faith']),
    (50, 16, 16, ['faith']),
    (2, 115, 115, ['faith']),
    (55, 13, 13, ['gratitude']),
    (55, 26, 27, ['faith']),
    (59, 22, 22, ['faith']),
    (59, 18, 18, ['character']),
    (3, 185, 185, ['faith']),
    (29, 69, 69, ['hope']),
    (4, 110, 110, ['forgiveness']),
    (3, 135, 135, ['forgiveness']),
    (71, 10, 12, ['forgiveness', 'hope']),
    (24, 22, 22, ['forgiveness', 'character']),
    (42, 40, 40, ['forgiveness', 'character']),
    (42, 43, 43, ['patience', 'forgiveness']),
    (16, 90, 90, ['character']),
    (16, 97, 97, ['hope', 'character']),
    (16, 125, 125, ['character', 'knowledge']),
    (5, 8, 8, ['character']),
    (6, 162, 162, ['faith', 'prayer']),
    (17, 53, 53, ['character']),
    (17, 37, 37, ['character']),
    (3, 92, 92, ['charity']),
    (64, 16, 16, ['charity', 'character']),
    (2, 110, 110, ['prayer', 'charity']),
    (10, 57, 57, ['quran', 'mercy']),
    (17, 82, 82, ['quran', 'mercy']),
    (54, 17, 17, ['quran']),
    (38, 29, 29, ['quran', 'knowledge']),
    (96, 1, 5, ['knowledge', 'quran']),
    (30, 21, 21, ['family', 'mercy']),
    (30, 22, 22, ['faith', 'knowledge']),
    (36, 58, 58, ['mercy', 'hope']),
    (89, 27, 30, ['hope']),
    (10, 62, 62, ['hope', 'faith']),
    (41, 30, 30, ['hope', 'faith']),
    (20, 46, 46, ['trust']),
    (28, 24, 24, ['dua', 'trust']),
    (18, 10, 10, ['dua', 'mercy']),
    (18, 23, 24, ['trust', 'remembrance']),
    (3, 31, 31, ['faith', 'forgiveness']),
    (67, 2, 2, ['faith']),
    (39, 9, 9, ['knowledge', 'prayer']),
    (2, 269, 269, ['knowledge']),
    (7, 199, 199, ['character']),
    (7, 55, 55, ['dua']),
    (7, 205, 205, ['remembrance']),
    (76, 8, 9, ['charity', 'character']),
    (4, 86, 86, ['character']),
    (87, 14, 15, ['prayer', 'remembrance']),
    (91, 9, 10, ['character']),
    (29, 2, 2, ['patience']),
    (21, 35, 35, ['patience', 'faith']),
    (3, 26, 26, ['faith', 'trust']),
    (17, 80, 80, ['dua']),
    (27, 19, 19, ['dua', 'gratitude']),
    (3, 17, 17, ['forgiveness', 'prayer']),
    (51, 17, 18, ['prayer', 'forgiveness']),
    (32, 16, 16, ['prayer', 'dua']),
    (73, 8, 8, ['remembrance', 'prayer']),
    (57, 4, 4, ['faith']),
    (25, 70, 70, ['forgiveness', 'hope']),
    (65, 7, 7, ['charity', 'hope']),
    (35, 2, 2, ['mercy', 'trust']),
    (35, 15, 15, ['faith']),
    (42, 19, 19, ['mercy', 'trust']),
    (40, 44, 44, ['trust']),
    (73, 9, 9, ['trust', 'faith']),
    (25, 58, 58, ['trust', 'remembrance']),
    (6, 160, 160, ['hope', 'character']),
    (99, 7, 8, ['character']),
    (4, 28, 28, ['mercy']),
    (33, 70, 71, ['character', 'forgiveness']),
]

# One per day of Ramadan (day 27 follows the Night of Power).
RAMADAN = [
    (2, 183, 183, ['fasting']),
    (2, 185, 185, ['fasting', 'quran']),
    (2, 186, 186, ['fasting', 'dua']),
    (44, 3, 4, ['quran']),
    (76, 8, 9, ['charity']),
    (2, 261, 261, ['charity']),
    (3, 133, 134, ['forgiveness', 'character']),
    (3, 191, 191, ['remembrance']),
    (39, 53, 53, ['mercy', 'forgiveness']),
    (2, 152, 152, ['remembrance', 'gratitude']),
    (13, 28, 28, ['remembrance']),
    (50, 16, 16, ['faith']),
    (40, 60, 60, ['dua']),
    (7, 23, 23, ['dua', 'forgiveness']),
    (3, 8, 8, ['dua']),
    (25, 74, 74, ['dua', 'family']),
    (14, 40, 41, ['dua', 'prayer']),
    (2, 201, 201, ['dua']),
    (112, 1, 4, ['faith']),
    (103, 1, 3, ['patience']),
    (17, 24, 24, ['family', 'dua']),
    (10, 57, 57, ['quran']),
    (16, 97, 97, ['hope']),
    (94, 5, 8, ['hope', 'patience']),
    (2, 110, 110, ['prayer', 'charity']),
    (29, 45, 45, ['prayer', 'remembrance']),
    (97, 1, 5, ['quran', 'qadr']),
    (51, 17, 18, ['prayer', 'forgiveness']),
    (39, 10, 10, ['patience', 'fasting']),
    (14, 7, 7, ['gratitude']),
]

API = 'https://api.alquran.cloud/v1/surah/{}/editions/' + ','.join(EDITIONS)

# Surah names as Turkish and Indonesian readers know them (the API's
# English transliteration is used for the other languages).
SURAH_TR = (
    'Fâtiha Bakara Âl-i_İmrân Nisâ Mâide En\'âm A\'râf Enfâl Tevbe Yûnus Hûd '
    'Yûsuf Ra\'d İbrâhîm Hicr Nahl İsrâ Kehf Meryem Tâhâ Enbiyâ Hac Mü\'minûn '
    'Nûr Furkân Şuarâ Neml Kasas Ankebût Rûm Lokmân Secde Ahzâb Sebe\' Fâtır '
    'Yâsîn Sâffât Sâd Zümer Mü\'min Fussilet Şûrâ Zuhruf Duhân Câsiye Ahkâf '
    'Muhammed Fetih Hucurât Kâf Zâriyât Tûr Necm Kamer Rahmân Vâkıa Hadîd '
    'Mücâdele Haşr Mümtehine Saf Cuma Münâfikûn Teğâbün Talâk Tahrîm Mülk '
    'Kalem Hâkka Meâric Nûh Cin Müzzemmil Müddessir Kıyâme İnsân Mürselât '
    'Nebe\' Nâziât Abese Tekvîr İnfitâr Mutaffifîn İnşikâk Bürûc Târık A\'lâ '
    'Gâşiye Fecr Beled Şems Leyl Duhâ İnşirâh Tîn Alak Kadir Beyyine Zilzâl '
    'Âdiyât Kâria Tekâsür Asr Hümeze Fîl Kureyş Mâûn Kevser Kâfirûn Nasr '
    'Tebbet İhlâs Felak Nâs'
).split(' ')
SURAH_ID = (
    'Al-Fatihah Al-Baqarah Ali_\'Imran An-Nisa\' Al-Ma\'idah Al-An\'am Al-A\'raf '
    'Al-Anfal At-Taubah Yunus Hud Yusuf Ar-Ra\'d Ibrahim Al-Hijr An-Nahl '
    'Al-Isra\' Al-Kahf Maryam Taha Al-Anbiya\' Al-Hajj Al-Mu\'minun An-Nur '
    'Al-Furqan Asy-Syu\'ara\' An-Naml Al-Qasas Al-\'Ankabut Ar-Rum Luqman '
    'As-Sajdah Al-Ahzab Saba\' Fatir Yasin As-Saffat Sad Az-Zumar Gafir '
    'Fussilat Asy-Syura Az-Zukhruf Ad-Dukhan Al-Jasiyah Al-Ahqaf Muhammad '
    'Al-Fath Al-Hujurat Qaf Az-Zariyat At-Tur An-Najm Al-Qamar Ar-Rahman '
    'Al-Waqi\'ah Al-Hadid Al-Mujadilah Al-Hasyr Al-Mumtahanah As-Saff '
    'Al-Jumu\'ah Al-Munafiqun At-Tagabun At-Talaq At-Tahrim Al-Mulk Al-Qalam '
    'Al-Haqqah Al-Ma\'arij Nuh Al-Jinn Al-Muzzammil Al-Muddassir Al-Qiyamah '
    'Al-Insan Al-Mursalat An-Naba\' An-Nazi\'at \'Abasa At-Takwir Al-Infitar '
    'Al-Mutaffifin Al-Insyiqaq Al-Buruj At-Tariq Al-A\'la Al-Gasyiyah Al-Fajr '
    'Al-Balad Asy-Syams Al-Lail Ad-Duha Asy-Syarh At-Tin Al-\'Alaq Al-Qadr '
    'Al-Bayyinah Az-Zalzalah Al-\'Adiyat Al-Qari\'ah At-Takasur Al-\'Asr '
    'Al-Humazah Al-Fil Quraisy Al-Ma\'un Al-Kausar Al-Kafirun An-Nasr Al-Lahab '
    'Al-Ikhlas Al-Falaq An-Nas'
).split(' ')
SURAH_TR = [n.replace('_', ' ') for n in SURAH_TR]
SURAH_ID = [n.replace('_', ' ') for n in SURAH_ID]
assert len(SURAH_TR) == 114 and len(SURAH_ID) == 114


def fetch_surah(n, cache):
    path = cache / f'{n}.json'
    if not path.exists():
        req = urllib.request.Request(API.format(n), headers={'User-Agent': 'app-factory-build'})
        for attempt in range(5):
            try:
                with urllib.request.urlopen(req, timeout=60) as r:
                    path.write_bytes(r.read())
                break
            except Exception as e:  # noqa: BLE001
                print(f'retry {n}: {e}', file=sys.stderr)
                time.sleep(2 + attempt * 3)
        time.sleep(0.3)
    data = json.loads(path.read_text())['data']
    by_edition = {e['edition']['identifier']: e for e in data}
    return by_edition


def entry(item, surahs):
    s, a, b, themes = item
    eds = surahs[s]
    out = {'ref': f'{s}:{a}' if a == b else f'{s}:{a}-{b}', 's': s, 'a': a, 'b': b}
    for key, ed in zip(KEYS, EDITIONS):
        ayahs = eds[ed]['ayahs']
        assert len(ayahs) >= b, (s, b)
        texts = []
        for n in range(a, b + 1):
            ay = ayahs[n - 1]
            assert ay['numberInSurah'] == n
            texts.append(ay['text'])
        out[key] = texts
    out['themes'] = themes
    return out


def main():
    root = pathlib.Path(__file__).resolve().parent.parent
    cache = pathlib.Path(sys.argv[1]) if len(sys.argv) > 1 else root / 'build' / 'verse_cache'
    cache.mkdir(parents=True, exist_ok=True)
    needed = sorted({i[0] for i in DAILY + RAMADAN})
    surahs = {n: fetch_surah(n, cache) for n in needed}
    names = {n: {
        'ar': surahs[n]['quran-uthmani']['name'],
        'en': surahs[n]['quran-uthmani']['englishName'],
        'tr': SURAH_TR[n - 1],
        'id': SURAH_ID[n - 1],
    } for n in needed}
    refs = [f'{i[0]}:{i[1]}-{i[2]}' for i in DAILY]
    assert len(refs) == len(set(refs)), 'duplicate daily verse'
    assert len(RAMADAN) == 30
    out = {
        '_source': {
            'ar': 'Tanzil Quran Text (Uthmani), tanzil.net, CC BY 3.0 (verbatim)',
            'tr': 'Elmalılı Hamdi Yazır (public domain)',
            'en': 'Mohammed Marmaduke Pickthall, 1930 (public domain)',
            'id': 'Kementerian Agama Republik Indonesia',
            'via': 'api.alquran.cloud, editions ' + ', '.join(EDITIONS),
            'tool': 'tool/build_verses.py',
        },
        'surahs': {str(n): names[n] for n in needed},
        'daily': [entry(i, surahs) for i in DAILY],
        'ramadan': [entry(i, surahs) for i in RAMADAN],
    }
    target = root / 'assets' / 'data' / 'verses.json'
    target.write_text(json.dumps(out, ensure_ascii=False, indent=0) + '\n', encoding='utf-8')
    longest = max((sum(len(t) for t in e[k]), e['ref'], k) for e in out['daily'] for k in ('tr', 'en', 'id'))
    print(f'{len(out["daily"])} daily + {len(out["ramadan"])} ramadan verses → {target}; longest meal {longest}')


if __name__ == '__main__':
    main()
