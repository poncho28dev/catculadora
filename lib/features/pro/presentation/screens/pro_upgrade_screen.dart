import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/l10n/l10n.dart';
import '../../../../core/theme/theme.dart';
import '../../../cat_companion/presentation/widgets/cat_avatar_widget.dart';
import '../../../settings/presentation/providers/settings_providers.dart';
import '../../data/pro_billing_service.dart';
import '../../domain/pro_policy.dart';
import '../providers/pro_providers.dart';

/// Abre la pantalla de compra única **Catculadora Pro**.
Future<void> openProUpgradeScreen(
  BuildContext context, {
  ProFeature? highlightedFeature,
}) {
  return Navigator.of(context).push<void>(
    MaterialPageRoute<void>(
      builder: (_) => ProUpgradeScreen(highlightedFeature: highlightedFeature),
    ),
  );
}

/// Pantalla dedicada a la actualización única vitalicia **Catculadora Pro**
/// (sin anuncios ni suscripciones, con botón de restaurar compras).
class ProUpgradeScreen extends ConsumerStatefulWidget {
  const ProUpgradeScreen({this.highlightedFeature, super.key});

  final ProFeature? highlightedFeature;

  @override
  ConsumerState<ProUpgradeScreen> createState() => _ProUpgradeScreenState();
}

class _ProUpgradeScreenState extends ConsumerState<ProUpgradeScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      unawaited(ref.read(proPurchaseControllerProvider.notifier).loadProduct());
    });
  }

  @override
  Widget build(BuildContext context) {
    final isPro = ref.watch(settingsControllerProvider.select((s) => s.isPro));
    final professionalMode = ref.watch(
      settingsControllerProvider.select((s) => s.professionalMode),
    );
    final purchaseState = ref.watch(proPurchaseControllerProvider);
    final purchaseController = ref.read(proPurchaseControllerProvider.notifier);
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final catTheme = context.catTheme;
    final l10n = context.l10n;

    final statusMessage = _statusMessageFor(l10n, purchaseState.lastEvent);
    final features =
        <({ProFeature feature, IconData icon, String title, String desc})>[
          (
            feature: ProFeature.extraCatCoats,
            icon: Icons.pets_rounded,
            title: l10n.proFeatureCoatsTitle,
            desc: l10n.proFeatureCoatsDesc,
          ),
          (
            feature: ProFeature.catMoodControls,
            icon: Icons.tune_rounded,
            title: l10n.proFeatureMoodsTitle,
            desc: l10n.proFeatureMoodsDesc,
          ),
          (
            feature: ProFeature.keySoundStyles,
            icon: Icons.music_note_rounded,
            title: l10n.proFeatureSoundsTitle,
            desc: l10n.proFeatureSoundsDesc,
          ),
          (
            feature: ProFeature.numberGroupingStyles,
            icon: Icons.format_list_numbered_rounded,
            title: l10n.proFeatureFormattingTitle,
            desc: l10n.proFeatureFormattingDesc,
          ),
          (
            feature: ProFeature.keepScreenOn,
            icon: Icons.light_mode_outlined,
            title: l10n.proFeatureScreenAwakeTitle,
            desc: l10n.proFeatureScreenAwakeDesc,
          ),
        ];

    final buyLabel = purchaseState.productInfo.priceLabel != null
        ? l10n.proBuyButtonWithPrice(purchaseState.productInfo.priceLabel!)
        : l10n.proBuyButtonDefault;

    return PopScope(
      child: Scaffold(
        appBar: AppBar(title: Text(l10n.proScreenTitle)),
        body: SafeArea(
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 720),
              child: ListView(
                padding: const EdgeInsets.all(16),
                children: [
                  Card(
                    child: Padding(
                      padding: const EdgeInsets.all(20),
                      child: Column(
                        children: [
                          Container(
                            width: 88,
                            height: 88,
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              color: catTheme.displaySurface,
                              border: Border.all(
                                color: colorScheme.primary.withValues(
                                  alpha: 0.45,
                                ),
                                width: 2,
                              ),
                            ),
                            padding: const EdgeInsets.all(10),
                            child: professionalMode
                                ? ExcludeSemantics(
                                    child: Icon(
                                      Icons.workspace_premium_rounded,
                                      size: 42,
                                      color: colorScheme.primary,
                                    ),
                                  )
                                : const CatAvatarWidget(),
                          ),
                          const SizedBox(height: 12),
                          Semantics(
                            header: true,
                            child: Text(
                              isPro
                                  ? l10n.proActiveBannerTitle
                                  : l10n.proScreenTitle,
                              textAlign: TextAlign.center,
                              style: theme.textTheme.headlineSmall?.copyWith(
                                fontWeight: FontWeight.w800,
                              ),
                            ),
                          ),
                          const SizedBox(height: 6),
                          Text(
                            isPro
                                ? l10n.proActiveBannerSubtitle
                                : l10n.proHeroSubtitle,
                            textAlign: TextAlign.center,
                            style: theme.textTheme.bodyMedium?.copyWith(
                              color: colorScheme.onSurfaceVariant,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 14),
                  Card(
                    clipBehavior: Clip.antiAlias,
                    child: Column(
                      children: [
                        for (var i = 0; i < features.length; i++) ...[
                          _ProFeatureRow(
                            icon: features[i].icon,
                            title: features[i].title,
                            description: features[i].desc,
                            highlighted:
                                !isPro &&
                                widget.highlightedFeature ==
                                    features[i].feature,
                            unlocked: isPro,
                          ),
                          if (i < features.length - 1) const Divider(height: 1),
                        ],
                      ],
                    ),
                  ),
                  if (statusMessage != null) ...[
                    const SizedBox(height: 12),
                    Semantics(
                      container: true,
                      liveRegion: true,
                      child: Container(
                        key: const ValueKey('pro_status_banner'),
                        padding: const EdgeInsets.symmetric(
                          horizontal: 14,
                          vertical: 10,
                        ),
                        decoration: BoxDecoration(
                          color:
                              purchaseState.lastEvent?.type ==
                                  ProPurchaseEventType.unlocked
                              ? colorScheme.primary.withValues(alpha: 0.14)
                              : colorScheme.surfaceContainerHigh,
                          borderRadius: BorderRadius.circular(14),
                          border: Border.all(
                            color: colorScheme.primary.withValues(alpha: 0.55),
                          ),
                        ),
                        child: Text(
                          statusMessage,
                          textAlign: TextAlign.center,
                          style: theme.textTheme.bodyMedium?.copyWith(
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                    ),
                  ],
                  if (!isPro) ...[
                    const SizedBox(height: 16),
                    FilledButton.icon(
                      key: const ValueKey('pro_buy_button'),
                      onPressed: purchaseState.isBusy
                          ? null
                          : purchaseController.purchasePro,
                      icon: purchaseState.isBusy && !purchaseState.isRestoring
                          ? const SizedBox(
                              width: 18,
                              height: 18,
                              child: CircularProgressIndicator(strokeWidth: 2),
                            )
                          : const Icon(Icons.workspace_premium_rounded),
                      label: Padding(
                        padding: const EdgeInsets.symmetric(vertical: 12),
                        child: Text(buyLabel, textAlign: TextAlign.center),
                      ),
                    ),
                    const SizedBox(height: 10),
                    OutlinedButton.icon(
                      key: const ValueKey('pro_restore_button'),
                      onPressed: purchaseState.isBusy
                          ? null
                          : purchaseController.restorePurchases,
                      icon: purchaseState.isRestoring
                          ? const SizedBox(
                              width: 16,
                              height: 16,
                              child: CircularProgressIndicator(strokeWidth: 2),
                            )
                          : const Icon(Icons.restore_rounded, size: 18),
                      label: Text(l10n.proRestoreButton),
                    ),
                    const SizedBox(height: 10),
                    Text(
                      l10n.proOneTimeNote,
                      textAlign: TextAlign.center,
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: colorScheme.onSurfaceVariant,
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  String? _statusMessageFor(AppLocalizations l10n, ProPurchaseEvent? event) {
    if (event == null) return null;
    return switch (event.type) {
      ProPurchaseEventType.unlocked => l10n.proPurchaseUnlocked,
      ProPurchaseEventType.pending => l10n.proPurchasePending,
      ProPurchaseEventType.cancelled => l10n.proPurchaseCancelled,
      ProPurchaseEventType.revoked ||
      ProPurchaseEventType.nothingToRestore => l10n.proNothingToRestore,
      ProPurchaseEventType.verificationFailed => l10n.proVerificationFailed,
      ProPurchaseEventType.storeUnavailable => l10n.proStoreUnavailable,
      ProPurchaseEventType.productNotFound => l10n.proProductNotFound,
      ProPurchaseEventType.error => l10n.proPurchaseError,
    };
  }
}

class _ProFeatureRow extends StatelessWidget {
  const _ProFeatureRow({
    required this.icon,
    required this.title,
    required this.description,
    required this.highlighted,
    required this.unlocked,
  });

  final IconData icon;
  final String title;
  final String description;
  final bool highlighted;
  final bool unlocked;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return Container(
      color: highlighted ? colorScheme.primary.withValues(alpha: 0.08) : null,
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          ExcludeSemantics(
            child: Container(
              width: 36,
              height: 36,
              decoration: BoxDecoration(
                color: colorScheme.primary.withValues(alpha: 0.14),
                borderRadius: BorderRadius.circular(10),
              ),
              child: Icon(icon, size: 20, color: colorScheme.primary),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: theme.textTheme.titleSmall?.copyWith(
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  description,
                  style: theme.textTheme.bodyMedium?.copyWith(
                    color: colorScheme.onSurfaceVariant,
                  ),
                ),
              ],
            ),
          ),
          if (unlocked) ...[
            const SizedBox(width: 8),
            Icon(
              Icons.check_circle_rounded,
              size: 20,
              color: colorScheme.primary,
              semanticLabel: context.l10n.semanticsProUnlocked,
            ),
          ],
        ],
      ),
    );
  }
}
