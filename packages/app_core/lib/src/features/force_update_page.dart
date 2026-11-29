import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:url_launcher/url_launcher.dart';

import '../l10n/gen/core_localizations.dart';
import '../providers.dart';
import '../theme/app_theme.dart';
import '../theme/tokens.dart';
import '../widgets/aurora_background.dart';
import '../widgets/buttons.dart';

/// Shown when the backend says this build is no longer supported
/// (`minBuild` in remote config). Lets you retire broken versions.
class ForceUpdatePage extends ConsumerWidget {
  const ForceUpdatePage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = CoreLocalizations.of(context);
    final theme = Theme.of(context);
    final url = ref.watch(appConfigProvider).links.storeUrl;
    return PopScope(
      canPop: false,
      child: Scaffold(
        body: AuroraBackground(
          intensity: 1.5,
          child: SafeArea(
            child: Padding(
              padding: const EdgeInsets.all(Space.xl),
              child: Column(
                children: [
                  const Spacer(),
                  Container(
                    width: 120,
                    height: 120,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      gradient: BrandTheme.of(context).linearGradient,
                    ),
                    child: const Icon(
                      Icons.system_update_rounded,
                      color: Colors.white,
                      size: 56,
                    ),
                  ),
                  const Gap(Space.xl),
                  Text(
                    l10n.updateTitle,
                    style: theme.textTheme.headlineSmall,
                    textAlign: TextAlign.center,
                  ),
                  const Gap(Space.sm),
                  Text(
                    l10n.updateBody,
                    style: theme.textTheme.bodyLarge?.copyWith(
                      color: theme.colorScheme.onSurfaceVariant,
                    ),
                    textAlign: TextAlign.center,
                  ),
                  const Spacer(),
                  GradientButton(
                    label: l10n.updateAction,
                    onPressed: url == null
                        ? null
                        : () => launchUrl(
                            Uri.parse(url),
                            mode: LaunchMode.externalApplication,
                          ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
