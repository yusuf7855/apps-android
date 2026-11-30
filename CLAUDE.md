# CLAUDE.md — App Factory

Guidance for Claude Code working in this repository. **Talk to the user in Turkish.**

## What this is

This single repo (`yusuf7855/apps-android`) builds **both** the Android and the
iOS apps — Flutter produces both from the same code. There is no separate iOS repo.


A Flutter monorepo for shipping many small iOS/Android apps on one shared core
("portfolio" strategy: many apps × small revenue each). See `README.md` (Turkish)
and `docs/STRATEJI.md` for the business side.

```
packages/app_core/   shared core: theme, widgets, storage, ads, purchases,
                     notifications, analytics, remote config, backup,
                     onboarding/paywall/settings/backup screens, bootstrap
packages/app_ads/    AdMob + UMP + iOS ATT (only for apps that show ads; kids apps must NOT depend on it)
apps/habit/          "Seri / Streak" habit tracker
apps/water/          "Damla / Drop" water tracker
backend/             Dart shelf server + MongoDB (separate package, NOT in the workspace)
tools/               new_app.dart, configure_app.dart, generate_icons.py
docs/                strategy, release checklist, privacy policy, backend docs
```

## Toolchain

- Flutter **3.50.1** / Dart **3.14** (pinned in CI: `.github/workflows/ci.yml`).
- Pub **workspace**: root `pubspec.yaml` lists `packages/app_core` and `apps/*`;
  members use `resolution: workspace`. Run `flutter pub get` at the repo root.
- `backend/` is standalone: `cd backend && dart pub get`.

## Commands

```bash
flutter pub get                                   # root (core + apps)
(cd packages/app_core && flutter analyze && flutter test)
(cd apps/habit && flutter analyze && flutter test)
(cd apps/water && flutter analyze && flutter test)
# Backend tests need a local MongoDB (the cloud environment's setup script installs `mongod`):
mkdir -p /tmp/mongo && mongod --dbpath /tmp/mongo --bind_ip 127.0.0.1 --fork --logpath /tmp/mongod.log
(cd backend && dart analyze && MONGO_TEST_URL=mongodb://127.0.0.1:27017/portfolio_test dart test)

# Localizations (generated files are committed; regenerate after editing .arb)
(cd packages/app_core && flutter gen-l10n)        # → lib/src/l10n/gen/
(cd apps/<app> && flutter gen-l10n)               # → lib/l10n/gen/

# Run / demo
(cd apps/habit && flutter run --dart-define=DEMO_DATA=true)
(cd apps/habit && flutter build web --no-web-resources-cdn --dart-define=DEMO_DATA=true)

# Native config after editing apps/<app>/factory.json
dart run tools/configure_app.dart apps/<app>      # idempotent

# New app
dart run tools/new_app.dart <id> --name "Name" --name-tr "Ad" --org com.x --colors "#hex,#hex" --glyph check|drop
```

Definition of done for any change: `flutter analyze` → "No issues found!" and
all tests green in every package you touched (core changes affect both apps:
run their tests too).

## Architecture rules

- **Material lives in `package:material_ui/material_ui.dart`** (decoupled from
  the framework since Flutter 3.47). Never import `package:flutter/material.dart`.
  Cupertino bits come from `package:cupertino_ui`.
- **Riverpod 3** (`flutter_riverpod` 3.5): `Notifier`/`NotifierProvider`,
  `Provider.family`; `Override` is imported from `package:flutter_riverpod/misc.dart`.
  Core services are created once in `CoreServices.create()` and injected via
  `services.overrides` (see `lib/src/core_services.dart`, `lib/src/providers.dart`).
- **go_router 18**: apps provide their routes (usually a `StatefulShellRoute`);
  core adds `/onboarding`, `/paywall?source=`, `/backup`, `/force-update`.
  Put `/x/new` routes before `/x/:id`.
- **Storage**: on-device DB is **sembast** (document store, works offline and on web).
  Use `DocStore<T>` (`toMap`/`fromMap`, reactive `watchAll`). Small settings go in
  `KvStore` (sync reads). MongoDB is only on the backend (it cannot run on a phone).
  Stores listed in `AppConfig.backupStores` are included in encrypted backups,
  so user data that must survive a phone change belongs in a doc store, not KvStore.
- **Platform plugins behind interfaces** with conditional imports
  (`if (dart.library.io)`): `AdsService`, `PurchaseService`, `NotificationService`.
  Web/tests use Noop/Fake implementations. Keep `google_mobile_ads`,
  `purchases_flutter`, `flutter_local_notifications` imports out of shared code.
- **Ads are opt-in**: apps pass `adsBuilder: admobAds` (package:app_ads) to
  `runFactoryApp`. `AppConfig.kidsMode: true` = no ads, no analytics, no review
  prompts, no onboarding/launch paywall; purchases, settings and external links
  must sit behind a parental gate. Kids apps set `"ads": false` in `factory.json`
  so no AdMob id / ATT text / SKAdNetwork ids are written to the native projects.
- **Dates**: always use `Dates` helpers (`addDays` rebuilds from components; never
  `Duration(days: n)` across days because of DST). Day keys are `yyyyMMdd`.
- **Design system**: spacing/radii/motion tokens in `theme/tokens.dart`
  (`Space`, `Radii`, `Motion`, `Gap`); use `AppPage`, `AppCard`, `GradientButton`,
  `Pressable`, `ProgressRing`, `AnimatedCount`, `AnimatedBarChart`, `EmptyState`,
  `ConfettiOverlay`, `showAppSheet`, `showToast`. Brand colors via `BrandTheme.of(context)`.
- **All user-facing strings** go through ARB files (en = template, tr required).
  Use `NumberFormat.percentPattern(locale)` for percents (`%50` in Turkish, `50%` in English).
- **Analytics**: `ref.track('snake_case_event', {...})`; no PII ever.
- **Monetization knobs** are remote config (`kCoreRemoteDefaults` + `AppConfig.remoteDefaults`),
  read with `ref.watch(remoteConfigProvider).value('path.to.key', fallback)`.
  Interstitials only via `ads.onAction(placement)` at natural breaks (never on the
  core repetitive action). Every ad slot must disappear for premium (`premiumProvider`).

## Testing gotchas

- The UI has endless ambient animations (aurora background, wave, floating emoji):
  **never `pumpAndSettle`**; pump fixed durations.
- sembast does real async I/O: in widget tests wrap waits in
  `tester.runAsync(() => Future.delayed(...))` between pumps (see `_pump` in
  `apps/habit/test/app_flow_test.dart`).
- Build services for tests with `CoreServices.create(config, dbFactory: newDatabaseFactoryMemory(),
  platformInfo: ..., ads: NoopAdsService(), notifications: NoopNotificationService(), startTimers: false)`.
- `package:flutter_test` and `package:sembast` both export `Finder`: import sembast `as sb` in tests.
- Contract tests against a live backend: `PORTFOLIO_API=http://127.0.0.1:8080 flutter test test/backend_contract_test.dart`
  (in `packages/app_core`; skipped otherwise).

## Android / iOS notes

- `tools/configure_app.dart` owns native config (applicationId, minSdk 24,
  `compileSdk = maxOf(flutter.compileSdkVersion, 37)`, desugaring, INTERNET in the
  main manifest, notification receivers, AdMob app id, `res/raw/keep.xml` that keeps
  `ic_stat_notify` from being stripped by resource shrinking, iOS Info.plist keys).
  Change native config through `factory.json` + this tool, not by hand.
- Release signing reads `android/key.properties` (never commit it or keystores).
- iOS builds need macOS/Xcode (`flutter build ipa`).
- Debug builds always use Google's test ad units; `--dart-define=FORCE_TEST_ADS=true`
  forces them in release (for tryout builds).

## Backend

`backend/` — shelf + mongo_dart. mongo_dart reports write errors in the result
instead of throwing: always pass write results through `Store.check(...)`.
Run locally with `docker compose up -d` (see `docs/BACKEND.md`). Never expose
MongoDB publicly; admin endpoints use `ADMIN_TOKEN`.

## Server deploy

The production server is set up by `deploy/server-setup.sh`, run by
`.github/workflows/deploy-backend.yml`. A cloud session cannot SSH out, so it starts
a run by pushing a commit to the `server-deploy` branch (message tag `[deploy:report]`,
`[deploy:install]`, `[deploy:all]`, `[deploy:cleanup-report]`, `[deploy:cleanup]` or
`[deploy:trash]` with a `trash-ids: …` line; default report) and reads the job log via
`gh api repos/<owner>/<repo>/actions/jobs/<id>/logs`. The full report in the log is
encrypted to `deploy/report.pub`; a new session generates its own key pair
(`openssl genpkey -algorithm RSA -pkeyopt rsa_keygen_bits:4096`), keeps the private
key in its scratchpad and commits the new public key. The server is shared with other
sites (nginx, pm2, docker): never restart or reconfigure what isn't ours.

## Git

Commit messages in English, imperative. Don't commit `.env`, `key.properties`,
keystores, `build/`, `dist/`.
