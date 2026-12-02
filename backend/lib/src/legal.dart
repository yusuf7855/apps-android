import 'dart:convert';

/// Who publishes the apps, from the server environment. Every field is
/// optional: the pages read naturally without them (contact then goes
/// through the store listing).
class LegalInfo {
  const LegalInfo({this.name, this.email, this.serverCountry});

  /// Developer or company name (`LEGAL_NAME`).
  final String? name;

  /// Support / privacy contact address (`LEGAL_EMAIL`).
  final String? email;

  /// Where this server is hosted, in English (`SERVER_COUNTRY`).
  final String? serverCountry;
}

/// Languages the legal pages are written in.
const legalLanguages = ['en', 'tr'];

/// Picks a page language: an explicit one, else the first supported
/// language in `Accept-Language`, else English.
String legalLanguage(String? explicit, String? acceptLanguage) {
  if (explicit != null && legalLanguages.contains(explicit)) return explicit;
  for (final part in (acceptLanguage ?? '').split(',')) {
    final code = part.split(';').first.trim().toLowerCase().split('-').first;
    if (legalLanguages.contains(code)) return code;
  }
  return 'en';
}

/// What an app does with data, from the `legal` object of its document in
/// `seed/apps.json`. Missing flags take the portfolio defaults (ads,
/// analytics, purchases, backup and reminders on; kids, location off).
class AppPrivacy {
  AppPrivacy.fromApp(Map<String, dynamic> app)
    : id = app['_id'] as String? ?? app['id'] as String? ?? '',
      _names = _strings(app['name']),
      _legal = app['legal'] is Map
          ? (app['legal'] as Map).cast<String, dynamic>()
          : const {};

  final String id;
  final Map<String, String> _names;
  final Map<String, dynamic> _legal;

  static Map<String, String> _strings(Object? value) => value is Map
      ? {
          for (final e in value.entries)
            if (e.value is String) '${e.key}': e.value as String,
        }
      : const {};

  bool _flag(String key, bool fallback) =>
      _legal[key] is bool ? _legal[key] as bool : fallback;

  String name(String lang) => _names[lang] ?? _names['en'] ?? id;

  /// What the user records, as a phrase ("your habits and check-ins").
  String? data(String lang) {
    final d = _strings(_legal['data']);
    return d[lang] ?? d['en'];
  }

  bool get kids => _flag('kids', false);
  bool get ads => !kids && _flag('ads', true);
  bool get analytics => !kids && _flag('analytics', true);
  bool get purchases => _flag('purchases', true);
  bool get backup => _flag('backup', !kids);
  bool get notifications => _flag('notifications', true);
  bool get location => _flag('location', false);

  /// Health-like data (mood, sleep…): said explicitly that it is never
  /// used for ads.
  bool get sensitive => _flag('sensitive', false);
}

/// Last time the wording below changed (shown on the pages).
const legalUpdated = '2026-11-30';

String _esc(String s) => const HtmlEscape().convert(s);

/// Turns `[text](url)`-free plain text with `**bold**` into safe HTML.
String _inline(String s) => _esc(
  s,
).replaceAllMapped(RegExp(r'\*\*(.+?)\*\*'), (m) => '<strong>${m[1]}</strong>');

String _page({
  required String lang,
  required String title,
  required String color,
  required String body,
  required String otherLangHref,
  required String otherLangLabel,
}) =>
    '''<!doctype html>
<html lang="$lang">
<head>
<meta charset="utf-8">
<meta name="viewport" content="width=device-width, initial-scale=1">
<meta name="robots" content="index,follow">
<title>${_esc(title)}</title>
<style>
:root { --accent: $color; --fg: #1d1f24; --muted: #5d6470; --bg: #f7f7fa; --card: #fff; --line: #e4e6ec; }
@media (prefers-color-scheme: dark) {
  :root { --fg: #eceef3; --muted: #a3a9b5; --bg: #101216; --card: #181b21; --line: #2a2e37; }
}
* { box-sizing: border-box; }
body { margin: 0; background: var(--bg); color: var(--fg);
  font: 16px/1.6 -apple-system, BlinkMacSystemFont, "Segoe UI", Roboto, sans-serif; }
main { max-width: 720px; margin: 0 auto; padding: 32px 16px 64px; }
header { display: flex; justify-content: space-between; align-items: baseline; gap: 16px; }
h1 { font-size: 1.6rem; line-height: 1.25; margin: 0 0 4px; }
h1::before { content: ""; display: block; width: 40px; height: 4px; border-radius: 2px;
  background: var(--accent); margin-bottom: 16px; }
h2 { font-size: 1.05rem; margin: 28px 0 6px; }
p, li { color: var(--fg); }
.muted { color: var(--muted); font-size: .9rem; }
a { color: var(--accent); }
.card { background: var(--card); border: 1px solid var(--line); border-radius: 14px; padding: 4px 20px 16px; margin-top: 20px; }
</style>
</head>
<body><main>
<header><div><h1>${_esc(title)}</h1></div>
<a href="$otherLangHref" hreflang="${lang == 'tr' ? 'en' : 'tr'}">$otherLangLabel</a></header>
$body
</main></body></html>
''';

String _section(String heading, List<String> paragraphs) =>
    '<h2>${_esc(heading)}</h2>\n'
    '${paragraphs.map((p) => '<p>${_inline(p)}</p>').join('\n')}';

/// The privacy policy of [app] in [lang] (`en` or `tr`).
String renderPrivacy(Map<String, dynamic> appDoc, String lang, LegalInfo info) {
  final app = AppPrivacy.fromApp(appDoc);
  final tr = lang == 'tr';
  final name = app.name(lang);
  final data = app.data(lang);
  final who = info.name;
  final email = info.email;
  final sections = <String>[];
  var n = 0;
  void add(String heading, List<String> paragraphs) =>
      sections.add(_section('${++n}. $heading', paragraphs));

  final contact = email != null
      ? (tr
            ? 'Bize **$email** adresinden ulaşabilirsin.'
            : 'You can reach us at **$email**.')
      : (tr
            ? 'Bize uygulamanın mağaza sayfasındaki geliştirici iletişim bilgilerinden ulaşabilirsin.'
            : 'You can reach us through the developer contact details on the app’s store page.');

  final intro = tr
      ? '${who != null ? '$who ("biz")' : 'Geliştirici ("biz")'} tarafından yayımlanan **$name** uygulamasının hangi verileri nasıl işlediğini anlatır. Kısacası: hesap yok, kayıtların cihazında kalır, kimseye satılmaz.'
      : 'This policy explains how **$name**, published by ${who ?? 'its developer'} ("we"), handles data. In short: no account, your entries stay on your device, nothing is sold.';

  add(tr ? 'Hesap gerekmez' : 'No account', [
    tr
        ? 'Uygulama adını, e-postanı ya da telefon numaranı istemez. Giriş yapılmaz.'
        : 'The app never asks for your name, email address or phone number. There is no sign-in.',
  ]);

  add(tr ? 'Verilerin cihazında kalır' : 'Your data stays on your device', [
    tr
        ? 'Uygulamaya girdiklerin${data != null ? ' ($data)' : ''} yalnızca cihazındaki yerel veritabanında saklanır ve bize gönderilmez. Uygulamayı silersen bu veriler de silinir.'
        : 'What you enter${data != null ? ' ($data)' : ''} is stored only in a local database on your device and is not sent to us. Uninstalling the app deletes it.',
    if (app.sensitive)
      tr
          ? 'Bu kayıtlar kişisel ve hassas olabilir; reklam ya da analiz için **hiçbir zaman** kullanılmaz ve üçüncü kişilerle paylaşılmaz.'
          : 'These entries can be personal and sensitive; they are **never** used for ads or analytics and never shared with anyone.',
  ]);

  if (app.kids) {
    add(tr ? 'Çocuklar için tasarlandı' : 'Designed for children', [
      tr
          ? 'Uygulama küçük çocuklar için tasarlanmıştır. **Reklam yoktur, kullanım istatistiği toplanmaz, takip yapılmaz** ve çocuktan hiçbir kişisel bilgi istenmez ya da toplanmaz.'
          : 'The app is designed for young children. It shows **no ads, collects no usage statistics, does no tracking**, and never asks for or collects any personal information from a child.',
      tr
          ? 'Satın almalar, ayarlar ve dış bağlantılar ebeveyn kapısının arkasındadır.'
          : 'Purchases, settings and external links sit behind a parental gate.',
      tr
          ? 'Uygulama, ayarlarını güncellemek için sunucumuzdan küçük bir yapılandırma dosyası indirebilir; bu istekte cihaz ya da kişi tanımlayıcısı gönderilmez ve istek kaydedilmez.'
          : 'The app may download a small settings file from our server; that request carries no device or personal identifier and is not logged.',
    ]);
  }

  if (app.location) {
    add(tr ? 'Konum' : 'Location', [
      tr
          ? 'Konumunu yalnızca sen "Konumumu kullan" dersen ve izin verirsen, bir kez alırız (internet yoksa telefonun GPS\'i ile; hassas konuma izin vermezsen yaklaşık konumla). Bu konum vakitleri hesaplamak için **sadece cihazında** kullanılır, en yakın şehre çevrilir ve bize ya da reklam ağlarına gönderilmez. İstersen konum izni vermeden şehrini listeden seçebilirsin.'
          : 'Only if you tap "Use my location" and allow it, the app reads your location once (with the phone\'s GPS when there is no internet; approximately if you allow only approximate location). It is used **only on your device** to calculate times, snapped to the nearest city, and never sent to us or to ad networks. You can pick your city from the list instead, without location permission.',
    ]);
  }

  if (app.backup) {
    add(tr ? 'Şifreli yedek (isteğe bağlı)' : 'Encrypted backup (optional)', [
      tr
          ? '"Yedekle" dersen verilerin önce cihazında **AES-256-GCM** ile şifrelenir, sonra sunucumuza yüklenir. Anahtar sana gösterilen koddan türetilir ve sunucuya hiç gönderilmez; bu yüzden yedeğinin içeriğini biz göremeyiz. Yedekler 365 gün sonra kendiliğinden silinir. Kodu kaybedersen yedek kurtarılamaz.'
          : 'If you create a backup, your data is encrypted on your device with **AES-256-GCM** before it is uploaded. The key is derived from the code shown to you and never leaves your device, so we cannot read your backup. Backups are deleted automatically after 365 days. A lost code cannot be recovered.',
    ]);
  }

  if (app.analytics) {
    add(tr ? 'Anonim kullanım istatistikleri' : 'Anonymous usage statistics', [
      tr
          ? 'Uygulamayı geliştirmek için rastgele oluşturulmuş bir kurulum kimliğiyle anonim olaylar (ör. "uygulama açıldı"), uygulama sürümü, platform ve dil bilgisi toplarız. Girdiğin kayıtların içeriği, konum ya da IP adresi saklanmaz. Olaylar 180 gün sonra silinir. Ayarlar → Gizlilik bölümünden kapatabilirsin.'
          : 'To improve the app we collect anonymous events (e.g. "app opened") with a random install ID, the app version, platform and language. The content of your entries, your location and your IP address are not stored. Events are deleted after 180 days. You can turn this off in Settings → Privacy.',
    ]);
  }

  if (app.ads) {
    add(tr ? 'Reklamlar (Google AdMob)' : 'Ads (Google AdMob)', [
      tr
          ? 'Ücretsiz sürümde Google AdMob reklamları gösterilir. AdMob reklam kimliği gibi cihaz tanımlayıcılarını ve IP adresinden çıkarılan yaklaşık konumu kullanabilir. Avrupa Ekonomik Alanı, Birleşik Krallık ve İsviçre\'de önce onayın istenir; iOS\'ta takip izni (ATT) sorulur. Tercihlerini Ayarlar → Gizlilik → Reklam gizlilik tercihleri\'nden değiştirebilirsin. Premium sürümde reklam yoktur. Ayrıntılar: https://policies.google.com/technologies/ads'
          : 'The free version shows ads by Google AdMob, which may use device identifiers such as the advertising ID and an approximate location derived from your IP address. In the EEA, the UK and Switzerland you are asked for consent first; on iOS you are asked for tracking permission (ATT). You can change your choices in Settings → Privacy → Ad privacy choices. Premium has no ads. Details: https://policies.google.com/technologies/ads',
    ]);
  }

  if (app.purchases) {
    add(tr ? 'Satın almalar' : 'Purchases', [
      tr
          ? 'Ödemeler App Store / Google Play tarafından işlenir; kart bilgilerin bize ulaşmaz. Satın alımını doğrulamak için RevenueCat anonim bir kullanıcı kimliği ve satın alma kayıtlarını işler: https://www.revenuecat.com/privacy'
          : 'Payments are processed by the App Store / Google Play; we never receive your card details. To verify purchases, RevenueCat processes an anonymous user ID and purchase records: https://www.revenuecat.com/privacy',
    ]);
  }

  if (app.notifications) {
    add(tr ? 'Bildirimler' : 'Notifications', [
      tr
          ? 'Hatırlatıcılar cihazında yerel olarak planlanır; içerikleri sunucuya gönderilmez.'
          : 'Reminders are scheduled locally on your device; their content is never sent to a server.',
    ]);
  }

  add(tr ? 'Hukuki dayanak ve hakların' : 'Legal basis and your rights', [
    tr
        ? 'Verileri KVKK m.5/2(f) ve GDPR m.6(1)(f) (meşru menfaat: hizmeti sunmak ve geliştirmek)${app.ads ? ', reklam kişiselleştirmesi için ise açık rızana (KVKK m.5/1, GDPR m.6(1)(a))' : ''} dayanarak işleriz. Bilgi alma, düzeltme, silme ve itiraz haklarını kullanmak için bize yazabilirsin; 30 gün içinde yanıt veririz. $contact'
        : 'We process data on the basis of legitimate interest (GDPR Art. 6(1)(f), KVKK Art. 5/2(f): providing and improving the app)${app.ads ? ' and, for personalised ads, your consent (GDPR Art. 6(1)(a))' : ''}. To access, correct or delete data or to object, write to us; we answer within 30 days. $contact',
  ]);

  if (app.ads || app.purchases || app.analytics || app.backup) {
    add(tr ? 'Yurt dışına aktarım' : 'International transfers', [
      tr
          ? 'Reklam ve satın alma sağlayıcıları verileri bulunduğun ülke dışındaki sunucularda işleyebilir.${info.serverCountry != null ? ' Kendi sunucumuz ${info.serverCountry} konumundadır.' : ''}'
          : 'Ad and purchase providers may process data outside your country.${info.serverCountry != null ? ' Our own server is located in ${info.serverCountry}.' : ''}',
    ]);
  }

  if (!app.kids) {
    add(tr ? 'Çocuklar' : 'Children', [
      tr
          ? 'Uygulama 13 yaş altındaki çocuklara yönelik değildir.'
          : 'The app is not directed at children under 13.',
    ]);
  }

  add(tr ? 'Değişiklikler' : 'Changes', [
    tr
        ? 'Bu politikayı değiştirirsek yukarıdaki tarihi güncelleriz.'
        : 'If this policy changes, we update the date above.',
  ]);

  final title = tr ? '$name — Gizlilik Politikası' : '$name — Privacy Policy';
  final updated = tr ? 'Son güncelleme' : 'Last updated';
  return _page(
    lang: lang,
    title: title,
    color: _color(appDoc),
    otherLangHref: '/privacy/${app.id}/${tr ? 'en' : 'tr'}',
    otherLangLabel: tr ? 'English' : 'Türkçe',
    body:
        '<p class="muted">$updated: $legalUpdated</p>\n'
        '<p>${_inline(intro)}</p>\n'
        '<div class="card">\n${sections.join('\n')}\n</div>\n'
        '${_footer(app.id, lang)}',
  );
}

/// The support page of [app] in [lang] (App Store "Support URL").
String renderSupport(Map<String, dynamic> appDoc, String lang, LegalInfo info) {
  final app = AppPrivacy.fromApp(appDoc);
  final tr = lang == 'tr';
  final name = app.name(lang);
  final email = info.email;
  final faq = <(String, String)>[
    if (app.backup)
      tr
          ? (
              'Telefon değiştiriyorum, verilerimi nasıl taşırım?',
              'Ayarlar → Yedekle ve geri yükle bölümünden şifreli bir yedek oluştur ve sana gösterilen kodu sakla. Yeni telefonda uygulamayı kur, aynı bölümde "Kodla geri yükle"ye dokunup kodu gir.',
            )
          : (
              'I am changing phones. How do I move my data?',
              'Create an encrypted backup in Settings → Backup & restore and keep the code you are shown. On the new phone, install the app, open the same screen, tap "Restore from code" and enter the code.',
            ),
    if (app.purchases)
      tr
          ? (
              'Satın aldığım premium görünmüyor.',
              'Ayarlar → Satın alımları geri yükle\'ye dokun. Aynı Apple / Google hesabıyla giriş yaptığından emin ol.',
            )
          : (
              'My premium purchase is missing.',
              'Tap Settings → Restore purchases and make sure you are signed in with the same Apple / Google account.',
            ),
    if (app.notifications)
      tr
          ? (
              'Bildirimler gelmiyor.',
              'Telefonun ayarlarında uygulamanın bildirim iznini ve pil tasarrufu ayarlarını kontrol et. Bazı Android telefonlar arka plandaki uygulamaları kapatır; uygulamayı pil optimizasyonundan çıkarmak yardımcı olur.',
            )
          : (
              'Notifications don’t arrive.',
              'Check the app’s notification permission and battery-saving settings on your phone. Some Android phones stop background apps; excluding the app from battery optimisation helps.',
            ),
    if (app.ads)
      tr
          ? (
              'Reklamları nasıl kaldırırım?',
              'Premium\'a geçtiğinde tüm reklamlar kalkar. Reklam gizlilik tercihlerini Ayarlar → Gizlilik bölümünden değiştirebilirsin.',
            )
          : (
              'How do I remove ads?',
              'Premium removes all ads. You can change your ad privacy choices in Settings → Privacy.',
            ),
  ];
  final contact = email != null
      ? (tr
            ? 'Sorunu çözemedin mi? <a href="mailto:${_esc(email)}">${_esc(email)}</a> adresine yaz; telefon modelini ve uygulama sürümünü (Ayarlar\'ın en altında) eklersen daha hızlı yardımcı olabiliriz.'
            : 'Still stuck? Write to <a href="mailto:${_esc(email)}">${_esc(email)}</a>; adding your phone model and the app version (bottom of Settings) helps us help you faster.')
      : (tr
            ? 'Sorunu çözemedin mi? Uygulamanın mağaza sayfasındaki geliştirici iletişim bilgilerinden bize yaz.'
            : 'Still stuck? Write to us through the developer contact details on the app’s store page.');
  final body = StringBuffer()
    ..writeln('<div class="card">')
    ..writeAll([
      for (final (q, a) in faq) '<h2>${_esc(q)}</h2>\n<p>${_esc(a)}</p>',
    ], '\n')
    ..writeln('\n</div>')
    ..writeln('<p>$contact</p>')
    ..writeln(_footer(app.id, lang));
  return _page(
    lang: lang,
    title: tr ? '$name — Destek' : '$name — Support',
    color: _color(appDoc),
    otherLangHref: '/support/${app.id}/${tr ? 'en' : 'tr'}',
    otherLangLabel: tr ? 'English' : 'Türkçe',
    body: body.toString(),
  );
}

String _color(Map<String, dynamic> app) {
  final c = app['color'];
  return c is String && RegExp(r'^#[0-9A-Fa-f]{6}$').hasMatch(c)
      ? c
      : '#7C5CFF';
}

/// The terms of use of [app] in [lang] (paywall "Terms" link; App Store
/// "EULA" for auto-renewable subscriptions).
String renderTerms(Map<String, dynamic> appDoc, String lang, LegalInfo info) {
  final app = AppPrivacy.fromApp(appDoc);
  final tr = lang == 'tr';
  final name = app.name(lang);
  final legal = appDoc['legal'] is Map ? appDoc['legal'] as Map : const {};
  final disclaimer = legal['disclaimer'] is Map
      ? ((legal['disclaimer'] as Map)[lang] ??
            (legal['disclaimer'] as Map)['en'])
      : null;
  final sections = <String>[];
  var n = 0;
  void add(String heading, List<String> paragraphs) =>
      sections.add(_section('${++n}. $heading', paragraphs));

  add(tr ? 'Kapsam' : 'Scope', [
    tr
        ? 'Bu koşullar **$name** uygulamasını kullanımını düzenler. iOS\'ta ayrıca Apple\'ın standart Lisanslı Uygulama Son Kullanıcı Lisans Sözleşmesi (EULA) geçerlidir: https://www.apple.com/legal/internet-services/itunes/dev/stdeula/'
        : 'These terms govern your use of **$name**. On iOS, Apple’s standard Licensed Application End User License Agreement (EULA) also applies: https://www.apple.com/legal/internet-services/itunes/dev/stdeula/',
  ]);
  if (disclaimer is String && disclaimer.isNotEmpty) {
    add(tr ? 'Önemli not' : 'Important', [disclaimer]);
  }
  if (app.purchases) {
    add(tr ? 'Premium ve abonelikler' : 'Premium and subscriptions', [
      tr
          ? 'Premium; aylık ya da yıllık otomatik yenilenen abonelik veya tek seferlik ömür boyu satın alma olarak sunulabilir. Fiyat ve süre satın almadan önce gösterilir. Ödeme, onayladığında Apple / Google hesabından alınır.'
          : 'Premium may be offered as a monthly or yearly auto-renewing subscription or as a one-time lifetime purchase. The price and period are shown before you buy. Payment is charged to your Apple / Google account when you confirm.',
      tr
          ? 'Abonelik, dönem bitmeden en az 24 saat önce iptal edilmezse kendiliğinden yenilenir ve yenileme ücreti dönemin bitiminden önceki 24 saat içinde alınır. Aboneliğini App Store / Google Play hesap ayarlarından yönetebilir ve iptal edebilirsin; iptal, mevcut dönemin sonunda geçerli olur. Ücretsiz deneme sunulursa, deneme bitmeden iptal etmezsen abonelik ücretli olarak başlar.'
          : 'A subscription renews automatically unless cancelled at least 24 hours before the end of the current period, and the renewal is charged within 24 hours before the period ends. You can manage and cancel it in your App Store / Google Play account settings; cancellation takes effect at the end of the current period. If a free trial is offered, the paid subscription starts unless you cancel before the trial ends.',
      tr
          ? 'İadeler Apple / Google\'ın iade kurallarına tabidir.'
          : 'Refunds are handled under Apple’s / Google’s refund policies.',
    ]);
  }
  add(tr ? 'Kullanım' : 'Use', [
    tr
        ? 'Uygulamayı kişisel ve yasal amaçlarla kullanabilirsin. Uygulamayı tersine mühendislikle çözmek, kopyalamak ya da kötüye kullanmak yasaktır. Girdiğin içerik sana aittir.'
        : 'You may use the app for personal, lawful purposes. Reverse engineering, copying or abusing the app is not allowed. The content you enter belongs to you.',
  ]);
  add(tr ? 'Sorumluluk' : 'Liability', [
    tr
        ? 'Uygulama "olduğu gibi" sunulur. Doğru ve kesintisiz çalışması için özen gösteririz ancak hatasız olacağını garanti edemeyiz. Yasaların izin verdiği ölçüde, uygulamanın kullanımından doğan dolaylı zararlardan sorumlu değiliz. Önemli verilerin için yedek almanı öneririz.'
        : 'The app is provided "as is". We take care to keep it accurate and available but cannot guarantee it is error-free. To the extent permitted by law, we are not liable for indirect damages arising from its use. We recommend backing up data that matters to you.',
  ]);
  add(tr ? 'Gizlilik' : 'Privacy', [
    tr
        ? 'Verilerini nasıl işlediğimizi aşağıdaki Gizlilik Politikası anlatır.'
        : 'How we handle data is described in the Privacy Policy linked below.',
  ]);
  add(tr ? 'Değişiklikler ve iletişim' : 'Changes and contact', [
    tr
        ? 'Bu koşulları değiştirirsek yukarıdaki tarihi güncelleriz. ${info.email != null ? 'Sorular için: **${info.email}**' : 'Sorular için uygulamanın mağaza sayfasındaki geliştirici iletişim bilgilerini kullanabilirsin.'}'
        : 'If these terms change, we update the date above. ${info.email != null ? 'Questions: **${info.email}**' : 'For questions, use the developer contact details on the app’s store page.'}',
  ]);

  return _page(
    lang: lang,
    title: tr ? '$name — Kullanım Koşulları' : '$name — Terms of Use',
    color: _color(appDoc),
    otherLangHref: '/terms/${app.id}/${tr ? 'en' : 'tr'}',
    otherLangLabel: tr ? 'English' : 'Türkçe',
    body:
        '<p class="muted">${tr ? 'Son güncelleme' : 'Last updated'}: $legalUpdated</p>\n'
        '<div class="card">\n${sections.join('\n')}\n</div>\n'
        '${_footer(app.id, lang)}',
  );
}

String _footer(String appId, String lang) {
  final tr = lang == 'tr';
  return '<p class="muted">'
      '<a href="/privacy/$appId/$lang">${tr ? 'Gizlilik Politikası' : 'Privacy Policy'}</a> · '
      '<a href="/terms/$appId/$lang">${tr ? 'Kullanım Koşulları' : 'Terms of Use'}</a> · '
      '<a href="/support/$appId/$lang">${tr ? 'Destek' : 'Support'}</a></p>';
}
