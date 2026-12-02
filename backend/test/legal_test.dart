import 'dart:convert';
import 'dart:io';

import 'package:portfolio_backend/portfolio_backend.dart';
import 'package:test/test.dart';

void main() {
  final seed = [
    for (final a
        in jsonDecode(File('seed/apps.json').readAsStringSync()) as List)
      {...(a as Map<String, dynamic>), '_id': a['id']},
  ];
  Map<String, dynamic> app(String id) => seed.firstWhere((a) => a['_id'] == id);
  const none = LegalInfo();
  const full = LegalInfo(
    name: 'Example Apps',
    email: 'help@example.org',
    serverCountry: 'Germany',
  );
  final renderers = {
    'privacy': renderPrivacy,
    'terms': renderTerms,
    'support': renderSupport,
  };

  test('every app has privacy, terms and support pages in every language', () {
    for (final a in seed) {
      for (final lang in legalLanguages) {
        for (final MapEntry(key: page, value: render) in renderers.entries) {
          final html = render(a, lang, none);
          final name = (a['name'] as Map)[lang] as String;
          final where = '${a['_id']} $page $lang';
          expect(html, startsWith('<!doctype html>'), reason: where);
          expect(html, contains('<html lang="$lang">'), reason: where);
          expect(html, contains(name), reason: where);
          // No template placeholders like [EMAIL] / [ŞİRKET] left.
          expect(
            RegExp(r'\[[A-ZÇĞİÖŞÜ _/]{3,}\]').hasMatch(html),
            isFalse,
            reason: where,
          );
          expect(html, isNot(contains('example.com')), reason: where);
          // Links to the other pages of the same app.
          expect(html, contains('/privacy/${a['_id']}/$lang'), reason: where);
          expect(html, contains('/support/${a['_id']}/$lang'), reason: where);
        }
      }
    }
  });

  test('the kids app promises no ads, statistics or tracking', () {
    final en = renderPrivacy(app('kids'), 'en', none);
    expect(en, contains('Designed for children'));
    expect(en, isNot(contains('AdMob')));
    expect(en, isNot(contains('Anonymous usage statistics')));
    expect(en, isNot(contains('Encrypted backup')));
    expect(en, isNot(contains('not directed at children')));
    final tr = renderPrivacy(app('kids'), 'tr', none);
    expect(tr, contains('Reklam yoktur'));
    expect(
      renderSupport(app('kids'), 'en', none),
      isNot(contains('remove ads')),
    );
  });

  test('a kids app with backups: no ads, but the backup is disclosed', () {
    final en = renderPrivacy(app('snack'), 'en', none);
    expect(en, contains('Designed for children'));
    expect(en, isNot(contains('AdMob')));
    expect(en, isNot(contains('Anonymous usage statistics')));
    expect(en, contains('Encrypted backup'));
    expect(en, contains('game progress and settings'));
    expect(renderPrivacy(app('snack'), 'tr', none), contains('Reklam yoktur'));
  });

  test('ad-supported apps disclose AdMob, statistics and backups', () {
    final html = renderPrivacy(app('habit'), 'en', none);
    expect(html, contains('AdMob'));
    expect(html, contains('Anonymous usage statistics'));
    expect(html, contains('AES-256-GCM'));
    expect(html, contains('your habits and check-ins'));
    expect(html, isNot(contains('Location')));
  });

  test('sensitive apps say entries are never used for ads', () {
    for (final id in ['mood', 'sleep', 'fasting']) {
      expect(
        renderPrivacy(app(id), 'en', none),
        contains('never</strong> used for ads'),
        reason: id,
      );
    }
    expect(
      renderPrivacy(app('focus'), 'en', none),
      isNot(contains('never</strong> used for ads')),
    );
  });

  test('location section only when an app uses location', () {
    final withLocation = {
      ...app('habit'),
      'legal': {'location': true},
    };
    expect(renderPrivacy(withLocation, 'tr', none), contains('Konum'));
    expect(
      renderPrivacy(withLocation, 'en', none),
      contains('only on your device'),
    );
  });

  test('terms explain auto-renewal and show app disclaimers', () {
    final terms = renderTerms(app('mood'), 'en', none);
    expect(terms, contains('renews automatically'));
    expect(terms, contains('stdeula'));
    expect(terms, contains('not a medical or psychological service'));
    expect(
      renderTerms(app('focus'), 'tr', none),
      contains('kendiliğinden yenilenir'),
    );
  });

  test('publisher details appear when configured', () {
    final html = renderPrivacy(app('habit'), 'en', full);
    expect(html, contains('Example Apps'));
    expect(html, contains('help@example.org'));
    expect(html, contains('located in Germany'));
    final bare = renderPrivacy(app('habit'), 'en', none);
    expect(bare, contains('store page'));
    expect(bare, isNot(contains('located in')));
    expect(
      renderSupport(app('water'), 'tr', full),
      contains('mailto:help@example.org'),
    );
  });

  test('app data is escaped', () {
    final evil = {
      ...app('habit'),
      'name': {'en': '<script>x</script>', 'tr': 'a&b'},
      'color': 'red;}</style><script>',
    };
    final html = renderPrivacy(evil, 'en', none);
    expect(html, isNot(contains('<script>')));
    expect(html, contains('&lt;script&gt;'));
    expect(html, contains('--accent: #7C5CFF'));
  });

  test('the app validator keeps legal facts and drops anything else', () {
    final doc = validateAppDoc({
      'id': 'x',
      'legal': {
        'kids': true,
        'location': 'yes',
        'evil': true,
        'data': {'en': 'stuff', 'tr': 5},
        'disclaimer': {'en': 'careful'},
      },
    });
    expect(doc['legal'], {
      'kids': true,
      'data': {'en': 'stuff'},
      'disclaimer': {'en': 'careful'},
    });
    expect(validateAppDoc({'id': 'y'})['legal'], isEmpty);
    expect(
      () => validateAppDoc({'id': 'z', 'legal': 'no'}),
      throwsA(isA<ApiError>()),
    );
  });

  test('page language: explicit, then Accept-Language, then English', () {
    expect(legalLanguage('tr', 'en'), 'tr');
    expect(legalLanguage(null, 'tr-TR,tr;q=0.9,en;q=0.8'), 'tr');
    expect(legalLanguage(null, 'de-DE,de;q=0.9,en;q=0.5'), 'en');
    expect(legalLanguage(null, 'de-DE'), 'en');
    expect(legalLanguage(null, null), 'en');
    expect(legalLanguage('xx', 'tr'), 'tr');
  });
}
