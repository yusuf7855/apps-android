import 'package:app_core/app_core.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:url_launcher/url_launcher.dart';

import '../l10n/gen/app_localizations.dart';
import 'widgets.dart';

/// Where the times, the Quran texts, the cities and the sounds come from,
/// with their licences (several of them require this attribution).
class SourcesPage extends ConsumerWidget {
  const SourcesPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final config = ref.watch(appConfigProvider);
    final items = [
      (
        Icons.menu_book_rounded,
        l10n.srcTanzil,
        l10n.srcTanzilBody,
        'https://tanzil.net',
      ),
      (Icons.translate_rounded, l10n.srcMeals, l10n.srcMealsBody, null),
      (
        Icons.calculate_rounded,
        l10n.srcTimes,
        l10n.srcTimesBody,
        'https://github.com/batoulapps/adhan-js',
      ),
      (
        Icons.verified_rounded,
        l10n.srcDiyanet,
        l10n.srcDiyanetBody,
        'https://namazvakitleri.diyanet.gov.tr',
      ),
      (Icons.calendar_month_rounded, l10n.srcHijri, l10n.srcHijriBody, null),
      (
        Icons.location_city_rounded,
        l10n.srcGeonames,
        l10n.srcGeonamesBody,
        'https://www.geonames.org',
      ),
      (
        Icons.font_download_rounded,
        l10n.srcFont,
        l10n.srcFontBody,
        'https://github.com/aliftype/amiri',
      ),
      (Icons.music_note_rounded, l10n.srcSound, l10n.srcSoundBody, null),
    ];
    return SecondaryPage(
      title: l10n.sourcesTitle,
      placement: 'sources',
      slivers: [
        SliverPadding(
          padding: const EdgeInsets.symmetric(horizontal: Space.page),
          sliver: SliverList.list(
            children: [
              for (final (icon, title, body, url) in items)
                Padding(
                  padding: const EdgeInsets.only(bottom: Space.sm),
                  child: AppCard(
                    onTap: url == null
                        ? null
                        : () => launchUrl(
                            Uri.parse(url),
                            mode: LaunchMode.externalApplication,
                          ),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        IconBubble(icon: icon, color: kGoldDeep, size: 40),
                        const Gap(Space.md),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                title,
                                style: Theme.of(context).textTheme.titleSmall,
                              ),
                              const Gap(Space.xxs),
                              Text(
                                body,
                                style: Theme.of(context).textTheme.bodySmall,
                              ),
                              if (url != null)
                                Text(
                                  url.replaceFirst('https://', ''),
                                  style: Theme.of(context).textTheme.labelSmall
                                      ?.copyWith(
                                        color: Theme.of(context)
                                            .colorScheme
                                            .primary,
                                      ),
                                ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              const Gap(Space.sm),
              OutlinedButton.icon(
                onPressed: () => showLicensePage(
                  context: context,
                  applicationName: config.appName,
                ),
                icon: const Icon(Icons.gavel_rounded),
                label: Text(l10n.srcAllLicenses),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
