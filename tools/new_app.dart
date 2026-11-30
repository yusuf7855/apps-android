// Creates a new portfolio app wired to app_core in one command.
//
//   dart run tools/new_app.dart notes --name "Quick Notes" --name-tr "Hızlı Notlar" \
//       --org com.yourcompany --colors "#F97316,#EF4444" --glyph check
//
// Result: apps/notes — a working starter app (list screen with local
// storage, onboarding, paywall, settings, ads slots, backup, analytics,
// tr/en localization, icons, splash, native config, a smoke test).
// Then replace lib/ui/home_page.dart with the app's real feature.
import 'dart:io';

void main(List<String> args) async {
  final opts = _parse(args);
  final id = opts['id']!;
  if (!RegExp(r'^[a-z][a-z0-9]{1,20}$').hasMatch(id)) {
    _fail('app id must be lowercase letters/digits, e.g. "notes"');
  }
  final root = Directory.current.path;
  final dir = '$root/apps/$id';
  if (Directory(dir).existsSync()) _fail('$dir already exists');

  final name = opts['name'] ?? _titleCase(id);
  final nameTr = opts['name-tr'] ?? name;
  final org = opts['org'] ?? 'com.appfactory';
  final colors = (opts['colors'] ?? '#7C5CFF,#E85DFF').split(',');
  final glyph = opts['glyph'] ?? 'check';
  final bundleId = '$org.$id';
  final vars = {
    '__APP_ID__': id,
    '__APP_NAME__': name,
    '__APP_NAME_TR__': nameTr,
    '__BUNDLE_ID__': bundleId,
    '__C1__': colors.first.trim(),
    '__C2__': colors.last.trim(),
    '__C1HEX__': '0xFF${colors.first.trim().replaceFirst('#', '')}',
    '__C2HEX__': '0xFF${colors.last.trim().replaceFirst('#', '')}',
    '__GLYPH__': glyph,
  };

  await _run('flutter', [
    'create',
    '--org',
    org,
    '--platforms',
    'android,ios',
    '--project-name',
    '${id}_app',
    'apps/$id',
  ], root);
  File('$dir/lib/main.dart').deleteSync();
  final testDir = Directory('$dir/test');
  if (testDir.existsSync()) testDir.deleteSync(recursive: true);

  _templates.forEach((path, content) {
    final file = File('$dir/$path');
    file.parent.createSync(recursive: true);
    var out = content;
    vars.forEach((k, v) => out = out.replaceAll(k, v));
    file.writeAsStringSync(out);
  });
  File('$root/packages/app_core/analysis_options.yaml')
      .copySync('$dir/analysis_options.yaml');

  // Register in the pub workspace.
  final rootPubspec = File('$root/pubspec.yaml');
  final pub = rootPubspec.readAsStringSync();
  if (!pub.contains('  - apps/$id\n')) {
    rootPubspec.writeAsStringSync(
      pub.replaceFirst('workspace:\n', 'workspace:\n  - apps/$id\n'),
    );
  }

  await _run('flutter', ['pub', 'get'], root);
  await _run('flutter', ['gen-l10n'], dir);
  await _run('dart', ['format', 'lib', 'test'], dir);
  await _run('dart', ['run', 'tools/configure_app.dart', 'apps/$id'], root);
  final python = await Process.run('python3', [
    'tools/generate_icons.py',
    'apps/$id',
  ], workingDirectory: root);
  if (python.exitCode == 0) {
    await _run('dart', ['run', 'flutter_launcher_icons'], dir);
    await _run('dart', ['run', 'flutter_native_splash:create'], dir);
  } else {
    stdout.writeln(
      '! icons skipped (needs python3 + Pillow): ${python.stderr}',
    );
  }

  stdout.writeln('''

✅ apps/$id created ($bundleId)

Next steps:
  1. cd apps/$id && flutter run
  2. Build the real feature in lib/ui/home_page.dart (+ lib/l10n/*.arb)
  3. Fill AdMob/RevenueCat ids in lib/config.dart and factory.json,
     then: dart run tools/configure_app.dart apps/$id
  4. Add the app to backend/seed/apps.json and run the admin seed
  5. Follow docs/YAYIN_REHBERI.md for the store release
''');
}

Map<String, String> _parse(List<String> args) {
  if (args.isEmpty || args.first.startsWith('-')) {
    _fail(
      'usage: dart run tools/new_app.dart <id> [--name N] [--name-tr N] '
      '[--org com.x] [--colors "#hex,#hex"] [--glyph check|drop|bear|timer|smile|moon|tempo|mosque]',
    );
  }
  final out = <String, String>{'id': args.first};
  for (var i = 1; i < args.length - 1; i += 2) {
    out[args[i].replaceFirst('--', '')] = args[i + 1];
  }
  return out;
}

String _titleCase(String s) => s[0].toUpperCase() + s.substring(1);

Never _fail(String msg) {
  stderr.writeln(msg);
  exit(64);
}

Future<void> _run(String cmd, List<String> args, String cwd) async {
  stdout.writeln('\$ $cmd ${args.join(' ')}');
  final p = await Process.start(
    cmd,
    args,
    workingDirectory: cwd,
    mode: ProcessStartMode.inheritStdio,
  );
  final code = await p.exitCode;
  if (code != 0) _fail('$cmd failed with exit code $code');
}

const _templates = <String, String>{
  'pubspec.yaml': r'''
name: __APP_ID___app
description: "__APP_NAME__ built on app_core."
publish_to: none
version: 1.0.0+1
resolution: workspace

environment:
  sdk: ^3.14.0

dependencies:
  flutter:
    sdk: flutter
  flutter_localizations:
    sdk: flutter
  material_ui: ^1.11.1
  app_core:
    path: ../../packages/app_core
  flutter_riverpod: ^3.5.0
  go_router: ^18.1.4
  flutter_animate: ^4.5.2
  sembast: ^3.10.1
  intl: any
  uuid: ^4.6.0

dev_dependencies:
  flutter_test:
    sdk: flutter
  flutter_lints: ^6.0.0
  flutter_launcher_icons: ^0.14.4
  flutter_native_splash: ^2.4.8

flutter:
  uses-material-design: true
  generate: true
''',
  'l10n.yaml': '''
arb-dir: lib/l10n
template-arb-file: app_en.arb
output-dir: lib/l10n/gen
output-localization-file: app_localizations.dart
output-class: AppLocalizations
nullable-getter: false
''',
  'factory.json': '''
{
  "appId": "__APP_ID__",
  "bundleId": "__BUNDLE_ID__",
  "defaultLocale": "en",
  "displayName": { "en": "__APP_NAME__", "tr": "__APP_NAME_TR__" },
  "admob": {
    "androidAppId": "ca-app-pub-3940256099942544~3347511713",
    "iosAppId": "ca-app-pub-3940256099942544~1458002511"
  },
  "trackingDescription": "Allowing tracking keeps the app free by showing more relevant ads. The app works the same if you decline.",
  "icon": { "glyph": "__GLYPH__", "colors": ["__C1__", "__C2__"] },
  "splash": { "light": "#F6F7FB", "dark": "#0E1015" }
}
''',
  'flutter_launcher_icons.yaml': '''
flutter_launcher_icons:
  android: "ic_launcher"
  ios: true
  image_path: "assets/branding/icon.png"
  remove_alpha_ios: true
  min_sdk_android: 24
  adaptive_icon_background: "assets/branding/icon_background.png"
  adaptive_icon_foreground: "assets/branding/icon_foreground.png"
  adaptive_icon_monochrome: "assets/branding/icon_monochrome.png"
''',
  'flutter_native_splash.yaml': '''
flutter_native_splash:
  color: "#F6F7FB"
  color_dark: "#0E1015"
  image: assets/branding/splash.png
  image_dark: assets/branding/splash.png
  android_12:
    image: assets/branding/splash_android12.png
    image_dark: assets/branding/splash_android12.png
    color: "#F6F7FB"
    color_dark: "#0E1015"
  web: false
''',
  'lib/l10n/app_en.arb': '''
{
  "@@locale": "en",
  "appTitle": "__APP_NAME__",
  "navHome": "Home",
  "navSettings": "Settings",
  "homeTitle": "__APP_NAME__",
  "emptyTitle": "Nothing here yet",
  "emptyBody": "Add your first item to get started.",
  "addItem": "Add item",
  "itemHint": "What do you want to remember?",
  "itemCount": "{count, plural, =1{1 item} other{{count} items}}",
  "@itemCount": { "placeholders": { "count": { "type": "int" } } },
  "onboarding1Title": "Welcome to __APP_NAME__",
  "onboarding1Body": "Describe the main benefit of your app in one sentence.",
  "onboarding2Title": "Simple and fast",
  "onboarding2Body": "Everything you need, nothing you don't.",
  "onboarding3Title": "Private by design",
  "onboarding3Body": "Your data stays on your device. Back it up with a code.",
  "paywallF1": "Unlimited items",
  "paywallF2": "No ads",
  "paywallF3": "All premium features"
}
''',
  'lib/l10n/app_tr.arb': '''
{
  "@@locale": "tr",
  "appTitle": "__APP_NAME_TR__",
  "navHome": "Ana sayfa",
  "navSettings": "Ayarlar",
  "homeTitle": "__APP_NAME_TR__",
  "emptyTitle": "Henüz bir şey yok",
  "emptyBody": "Başlamak için ilk öğeni ekle.",
  "addItem": "Öğe ekle",
  "itemHint": "Neyi hatırlamak istiyorsun?",
  "itemCount": "{count} öğe",
  "@itemCount": { "placeholders": { "count": { "type": "int" } } },
  "onboarding1Title": "__APP_NAME_TR__'ya hoş geldin",
  "onboarding1Body": "Uygulamanın ana faydasını tek cümleyle anlat.",
  "onboarding2Title": "Basit ve hızlı",
  "onboarding2Body": "İhtiyacın olan her şey, fazlası değil.",
  "onboarding3Title": "Gizlilik öncelikli",
  "onboarding3Body": "Verilerin cihazında kalır. Bir kodla yedekleyebilirsin.",
  "paywallF1": "Sınırsız öğe",
  "paywallF2": "Reklamsız",
  "paywallF3": "Tüm premium özellikler"
}
''',
  'lib/main.dart': '''
import 'package:app_core/app_core.dart';

import 'config.dart';
import 'l10n/gen/app_localizations.dart';
import 'routes.dart';

Future<void> main() => runFactoryApp(
  config: appConfig,
  routes: appRoutes,
  localizationsDelegates: AppLocalizations.localizationsDelegates,
);
''',
  'lib/config.dart': '''
import 'package:app_core/app_core.dart';
import 'package:material_ui/material_ui.dart';

import 'l10n/gen/app_localizations.dart';

/// Fill in AdMob unit ids, RevenueCat keys and store links before release.
final appConfig = AppConfig(
  appId: '__APP_ID__',
  appName: '__APP_NAME__',
  seedColor: const Color(__C1HEX__),
  gradient: const [Color(__C1HEX__), Color(__C2HEX__)],
  ads: const AdConfig(),
  purchases: const PurchaseConfig(
    revenueCatAppleKey: String.fromEnvironment('RC_APPLE_KEY'),
    revenueCatGoogleKey: String.fromEnvironment('RC_GOOGLE_KEY'),
  ),
  links: const StoreLinks(
    androidPackage: '__BUNDLE_ID__',
    privacyPolicyUrl: 'https://example.com/__APP_ID__/privacy',
    termsUrl: 'https://example.com/__APP_ID__/terms',
    supportEmail: 'support@example.com',
  ),
  backupStores: const ['items'],
  onboarding: (context) {
    final l10n = AppLocalizations.of(context);
    return [
      OnboardingPageData(emoji: '✨', title: l10n.onboarding1Title, body: l10n.onboarding1Body),
      OnboardingPageData(emoji: '⚡', title: l10n.onboarding2Title, body: l10n.onboarding2Body),
      OnboardingPageData(emoji: '🔒', title: l10n.onboarding3Title, body: l10n.onboarding3Body),
    ];
  },
  paywallFeatures: (context) {
    final l10n = AppLocalizations.of(context);
    return [
      PaywallFeature(Icons.all_inclusive_rounded, l10n.paywallF1),
      PaywallFeature(Icons.block_rounded, l10n.paywallF2),
      PaywallFeature(Icons.workspace_premium_rounded, l10n.paywallF3),
    ];
  },
);
''',
  'lib/routes.dart': '''
import 'package:app_core/app_core.dart';
import 'package:go_router/go_router.dart';

import 'ui/home_page.dart';
import 'ui/home_shell.dart';

final appRoutes = <RouteBase>[
  StatefulShellRoute.indexedStack(
    builder: (context, state, shell) => HomeShell(shell: shell),
    branches: [
      StatefulShellBranch(
        routes: [
          GoRoute(path: '/', pageBuilder: (c, s) => fadeThroughPage(s, const HomePage())),
        ],
      ),
      StatefulShellBranch(
        routes: [
          GoRoute(path: '/settings', pageBuilder: (c, s) => fadeThroughPage(s, const SettingsPage())),
        ],
      ),
    ],
  ),
];
''',
  'lib/ui/home_shell.dart': '''
import 'package:app_core/app_core.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../l10n/gen/app_localizations.dart';

class HomeShell extends ConsumerWidget {
  const HomeShell({super.key, required this.shell});

  final StatefulNavigationShell shell;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    return Scaffold(
      body: shell,
      bottomNavigationBar: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const BannerAdSlot(placement: 'home'),
          NavigationBar(
            selectedIndex: shell.currentIndex,
            onDestinationSelected: (i) {
              Haptics.selection();
              shell.goBranch(i, initialLocation: i == shell.currentIndex);
            },
            destinations: [
              NavigationDestination(
                icon: const Icon(Icons.home_outlined),
                selectedIcon: const Icon(Icons.home_rounded),
                label: l10n.navHome,
              ),
              NavigationDestination(
                icon: const Icon(Icons.settings_outlined),
                selectedIcon: const Icon(Icons.settings_rounded),
                label: l10n.navSettings,
              ),
            ],
          ),
        ],
      ),
    );
  }
}
''',
  'lib/ui/home_page.dart': r'''
import 'package:app_core/app_core.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';
import 'package:sembast/sembast.dart';
import 'package:uuid/uuid.dart';

import '../l10n/gen/app_localizations.dart';

/// Starter feature: a simple list stored in the local document database.
/// Replace it with the app's real feature.
class Item {
  const Item(this.id, this.text, this.createdAt);
  final String id;
  final String text;
  final DateTime createdAt;

  Map<String, Object?> toMap() =>
      {'text': text, 'createdAt': createdAt.millisecondsSinceEpoch};

  static Item fromMap(String id, Map<String, Object?> m) => Item(
    id,
    m['text'] as String? ?? '',
    DateTime.fromMillisecondsSinceEpoch((m['createdAt'] as num?)?.toInt() ?? 0),
  );
}

final itemStoreProvider = Provider<DocStore<Item>>(
  (ref) => DocStore<Item>(
    ref.watch(localDbProvider),
    'items',
    fromMap: Item.fromMap,
    toMap: (i) => i.toMap(),
  ),
);

final itemsProvider = StreamProvider<List<Item>>(
  (ref) => ref
      .watch(itemStoreProvider)
      .watchAll(finder: Finder(sortOrders: [SortOrder('createdAt', false)])),
);

class HomePage extends ConsumerWidget {
  const HomePage({super.key});

  Future<void> _add(BuildContext context, WidgetRef ref) async {
    final l10n = AppLocalizations.of(context);
    final controller = TextEditingController();
    final text = await showAppSheet<String>(
      context,
      builder: (c) => Padding(
        padding: const EdgeInsets.fromLTRB(Space.xl, 0, Space.xl, Space.xl),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: controller,
              autofocus: true,
              decoration: InputDecoration(hintText: l10n.itemHint),
              onSubmitted: (v) => Navigator.of(c).pop(v),
            ),
            const Gap(Space.md),
            GradientButton(
              label: l10n.addItem,
              icon: Icons.add_rounded,
              onPressed: () => Navigator.of(c).pop(controller.text),
            ),
          ],
        ),
      ),
    );
    if (text == null || text.trim().isEmpty) return;
    final id = const Uuid().v4();
    await ref.read(itemStoreProvider).put(id, Item(id, text.trim(), DateTime.now()));
    ref.track('item_added');
    Haptics.success();
    await ref.read(adsServiceProvider).onAction('item_added');
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final items = ref.watch(itemsProvider).value ?? const <Item>[];
    final locale = Localizations.localeOf(context).toLanguageTag();
    return AppPage(
      title: l10n.homeTitle,
      overline: l10n.itemCount(items.length),
      floatingActionButton: FloatingActionButton(
        onPressed: () => _add(context, ref),
        tooltip: l10n.addItem,
        child: const Icon(Icons.add_rounded),
      ),
      slivers: [
        if (items.isEmpty)
          SliverFillRemaining(
            hasScrollBody: false,
            child: EmptyState(
              emoji: '✨',
              title: l10n.emptyTitle,
              message: l10n.emptyBody,
              actionLabel: l10n.addItem,
              onAction: () => _add(context, ref),
            ),
          )
        else
          SliverPadding(
            padding: const EdgeInsets.all(Space.page),
            sliver: SliverList.separated(
              itemCount: items.length,
              separatorBuilder: (_, _) => const Gap(Space.sm),
              itemBuilder: (context, i) => Dismissible(
                key: ValueKey(items[i].id),
                onDismissed: (_) => ref.read(itemStoreProvider).delete(items[i].id),
                child: AppCard(
                  child: Row(
                    children: [
                      IconBubble(
                        icon: Icons.bookmark_rounded,
                        color: Theme.of(context).colorScheme.primary,
                        size: 40,
                      ),
                      const Gap(Space.md),
                      Expanded(child: Text(items[i].text)),
                      Text(
                        DateFormat.MMMd(locale).format(items[i].createdAt),
                        style: Theme.of(context).textTheme.bodySmall,
                      ),
                    ],
                  ),
                ),
              ).animate().fadeIn(delay: Motion.stagger * i).slideY(begin: 0.1),
            ),
          ),
      ],
    );
  }
}
''',
  'test/smoke_test.dart': '''
import 'package:__APP_ID___app/config.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('config is valid', () {
    expect(appConfig.appId, '__APP_ID__');
    expect(appConfig.backupStores, isNotEmpty);
  });
}
''',
};
