import 'package:flutter/services.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:share_plus/share_plus.dart';

import '../l10n/gen/core_localizations.dart';
import '../providers.dart';
import '../services/backup/backup_service.dart';
import '../theme/app_theme.dart';
import '../theme/tokens.dart';
import '../utils/haptics.dart';
import '../widgets/app_page.dart';
import '../widgets/buttons.dart';
import '../widgets/feedback.dart';
import '../widgets/surfaces.dart';

class BackupPage extends ConsumerStatefulWidget {
  const BackupPage({super.key});

  @override
  ConsumerState<BackupPage> createState() => _BackupPageState();
}

class _BackupPageState extends ConsumerState<BackupPage> {
  final _codeController = TextEditingController();
  String? _code;
  bool _creating = false;
  bool _restoring = false;

  @override
  void dispose() {
    _codeController.dispose();
    super.dispose();
  }

  String _errorText(CoreLocalizations l10n, BackupError error) =>
      switch (error) {
        BackupError.invalidCode => l10n.backupInvalidCode,
        BackupError.notFound => l10n.backupNotFound,
        BackupError.network => l10n.commonNoConnection,
        BackupError.unavailable => l10n.backupUnavailable,
        BackupError.corrupt => l10n.commonSomethingWentWrong,
      };

  Future<void> _create(CoreLocalizations l10n) async {
    setState(() => _creating = true);
    try {
      final code = await ref.read(backupServiceProvider).createBackup();
      ref.track('backup_created');
      Haptics.success();
      if (mounted) setState(() => _code = code);
    } on BackupException catch (e) {
      if (mounted) showToast(context, _errorText(l10n, e.error));
    } finally {
      if (mounted) setState(() => _creating = false);
    }
  }

  Future<void> _restore(CoreLocalizations l10n) async {
    final confirmed = await showConfirmDialog(
      context,
      title: l10n.backupRestoreConfirmTitle,
      message: l10n.backupRestoreConfirmBody,
      confirmLabel: l10n.backupRestoreAction,
      destructive: true,
    );
    if (!confirmed || !mounted) return;
    setState(() => _restoring = true);
    try {
      await ref.read(backupServiceProvider).restore(_codeController.text);
      ref.read(dataRestoredProvider.notifier).bump();
      ref.track('backup_restored');
      Haptics.success();
      if (mounted) {
        showToast(
          context,
          l10n.backupRestoreSuccess,
          icon: Icons.check_rounded,
        );
        _codeController.clear();
      }
    } on BackupException catch (e) {
      ref.track('backup_restore_failed', {'error': e.error.name});
      if (mounted) showToast(context, _errorText(l10n, e.error));
    } finally {
      if (mounted) setState(() => _restoring = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = CoreLocalizations.of(context);
    final theme = Theme.of(context);
    final brand = BrandTheme.of(context);
    return AppPage(
      title: l10n.backupTitle,
      leading: CircleIconButton(
        icon: Icons.arrow_back_rounded,
        tooltip: MaterialLocalizations.of(context).backButtonTooltip,
        onPressed: () => Navigator.of(context).maybePop(),
      ),
      slivers: [
        SliverPadding(
          padding: const EdgeInsets.symmetric(horizontal: Space.page),
          sliver: SliverList.list(
            children: [
              const Gap(Space.sm),
              Text(
                l10n.backupIntro,
                style: theme.textTheme.bodyMedium?.copyWith(
                  color: theme.colorScheme.onSurfaceVariant,
                ),
              ),
              const Gap(Space.lg),
              AppCard(
                padding: const EdgeInsets.all(Space.lg),
                child: AnimatedSize(
                  duration: Motion.normal,
                  curve: Motion.standard,
                  child: _code == null
                      ? GradientButton(
                          label: l10n.backupCreate,
                          icon: Icons.cloud_upload_rounded,
                          loading: _creating,
                          onPressed: () => _create(l10n),
                        )
                      : Column(
                          children: [
                            Icon(
                              Icons.verified_rounded,
                              color: brand.success,
                              size: 40,
                            ).animate().scaleXY(
                              begin: 0.4,
                              curve: Curves.elasticOut,
                              duration: 700.ms,
                            ),
                            const Gap(Space.xs),
                            Text(
                              l10n.backupCreated,
                              style: theme.textTheme.titleMedium,
                            ),
                            const Gap(Space.md),
                            SelectableText(
                              _code!,
                              textAlign: TextAlign.center,
                              style: theme.textTheme.headlineSmall?.copyWith(
                                fontFamily: 'monospace',
                                letterSpacing: 1.5,
                              ),
                            ),
                            const Gap(Space.sm),
                            Text(
                              l10n.backupCodeHint,
                              textAlign: TextAlign.center,
                              style: theme.textTheme.bodySmall,
                            ),
                            const Gap(Space.md),
                            Row(
                              children: [
                                Expanded(
                                  child: OutlinedButton.icon(
                                    onPressed: () async {
                                      await Clipboard.setData(
                                        ClipboardData(text: _code!),
                                      );
                                      if (context.mounted) {
                                        showToast(context, l10n.backupCopied);
                                      }
                                    },
                                    icon: const Icon(Icons.copy_rounded),
                                    label: Text(l10n.commonCopy),
                                  ),
                                ),
                                const Gap(Space.sm),
                                Expanded(
                                  child: OutlinedButton.icon(
                                    onPressed: () => SharePlus.instance.share(
                                      ShareParams(text: _code!),
                                    ),
                                    icon: const Icon(Icons.ios_share_rounded),
                                    label: Text(l10n.commonShare),
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                ),
              ),
              SectionHeader(l10n.backupRestoreTitle),
              AppCard(
                padding: const EdgeInsets.all(Space.lg),
                child: Column(
                  children: [
                    TextField(
                      controller: _codeController,
                      textCapitalization: TextCapitalization.characters,
                      autocorrect: false,
                      enableSuggestions: false,
                      textAlign: TextAlign.center,
                      style: theme.textTheme.titleMedium?.copyWith(
                        fontFamily: 'monospace',
                        letterSpacing: 1.2,
                      ),
                      inputFormatters: [
                        FilteringTextInputFormatter.allow(
                          RegExp('[0-9A-Za-z-]'),
                        ),
                        LengthLimitingTextInputFormatter(19),
                      ],
                      decoration: InputDecoration(
                        hintText: l10n.backupRestoreHint,
                      ),
                      onChanged: (_) => setState(() {}),
                    ),
                    const Gap(Space.md),
                    GradientButton(
                      label: l10n.backupRestoreAction,
                      icon: Icons.cloud_download_rounded,
                      loading: _restoring,
                      onPressed: _codeController.text.trim().length >= 16
                          ? () => _restore(l10n)
                          : null,
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
