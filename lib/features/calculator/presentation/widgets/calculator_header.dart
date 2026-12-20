import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/l10n/l10n.dart';
import '../../../cat_companion/presentation/widgets/cat_avatar_widget.dart';
import '../../../settings/presentation/providers/settings_providers.dart';

/// Cabecera adaptativa de la calculadora.
///
/// Coloca el gato interactivo y el nombre de la app a la izquierda, separados
/// claramente de los íconos de navegación agrupados al extremo derecho.
class CalculatorHeader extends ConsumerWidget {
  const CalculatorHeader({
    this.trailingAction,
    this.onOpenHistory,
    this.onOpenSettings,
    this.catAnchorKey,
    this.actionsAnchorKey,
    super.key,
  });

  final Widget? trailingAction;
  final VoidCallback? onOpenHistory;
  final VoidCallback? onOpenSettings;
  final GlobalKey? catAnchorKey;
  final GlobalKey? actionsAnchorKey;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final professionalMode = ref.watch(
      settingsControllerProvider.select((s) => s.professionalMode),
    );
    final theme = Theme.of(context);
    final l10n = context.l10n;

    return LayoutBuilder(
      builder: (context, constraints) {
        final isNarrow = constraints.maxWidth < 330;
        final showBrandTitle = trailingAction == null
            ? constraints.maxWidth >= 300
            : constraints.maxWidth >= 380;
        final maxByWidth = constraints.maxWidth * 0.24;
        final maxByHeight = constraints.maxHeight.isFinite
            ? constraints.maxHeight
            : 76.0;
        final avatarMaxExtent = math
            .min(maxByHeight, maxByWidth)
            .clamp(48.0, 82.0);
        final iconSize = isNarrow ? 22.0 : 25.0;
        const iconExtent = 48.0;

        return Row(
          children: [
            // Bloque izquierdo: Mascota + Nombre de la app
            if (!professionalMode)
              ConstrainedBox(
                key: catAnchorKey,
                constraints: BoxConstraints(
                  maxWidth: avatarMaxExtent,
                  maxHeight: avatarMaxExtent,
                ),
                child: const CatAvatarWidget(
                  key: ValueKey('cat_avatar_header'),
                  compact: true,
                ),
              ),
            if (!professionalMode) const SizedBox(width: 8),
            if (showBrandTitle)
              Flexible(
                child: FittedBox(
                  fit: BoxFit.scaleDown,
                  alignment: Alignment.centerLeft,
                  child: Semantics(
                    header: true,
                    child: Text(
                      l10n.appTitle,
                      maxLines: 1,
                      softWrap: false,
                      style: theme.textTheme.titleLarge?.copyWith(
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ),
                ),
              ),
            // Separación clara entre el nombre de la app y los botones superiores
            const Spacer(),
            const SizedBox(width: 8),
            // Bloque derecho: Acciones e íconos superiores
            if (trailingAction != null)
              Flexible(
                child: FittedBox(fit: BoxFit.scaleDown, child: trailingAction!),
              ),
            if (onOpenHistory != null || onOpenSettings != null)
              Row(
                key: actionsAnchorKey,
                mainAxisSize: MainAxisSize.min,
                children: [
                  if (onOpenHistory != null)
                    _HeaderIconButton(
                      key: const ValueKey('open_history_button'),
                      tooltip: l10n.historyTooltip,
                      icon: Icons.history_rounded,
                      iconSize: iconSize,
                      minExtent: iconExtent,
                      onPressed: onOpenHistory!,
                    ),
                  if (onOpenSettings != null)
                    _HeaderIconButton(
                      key: const ValueKey('open_settings_button'),
                      tooltip: l10n.navSettings,
                      icon: Icons.settings_outlined,
                      iconSize: iconSize,
                      minExtent: iconExtent,
                      onPressed: onOpenSettings!,
                    ),
                ],
              ),
          ],
        );
      },
    );
  }
}

class _HeaderIconButton extends StatelessWidget {
  const _HeaderIconButton({
    required this.tooltip,
    required this.icon,
    required this.iconSize,
    required this.minExtent,
    required this.onPressed,
    super.key,
  });

  final String tooltip;
  final IconData icon;
  final double iconSize;
  final double minExtent;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    return IconButton(
      padding: const EdgeInsets.all(8),
      constraints: BoxConstraints(minWidth: minExtent, minHeight: minExtent),
      tooltip: tooltip,
      icon: Icon(icon, size: iconSize),
      onPressed: onPressed,
    );
  }
}
