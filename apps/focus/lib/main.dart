import 'package:app_core/app_core.dart';

import 'config.dart';
import 'l10n/gen/app_localizations.dart';
import 'routes.dart';

Future<void> main() => runFactoryApp(
  config: appConfig,
  routes: appRoutes,
  localizationsDelegates: AppLocalizations.localizationsDelegates,
);
