import 'package:flutter/material.dart';

import '../../../../core/l10n/l10n.dart';

/// Banner compacto y accesible que aparece cuando el usuario previsualiza una
/// función de **Catculadora Pro** (pelaje, sonido o formato) antes de comprar.
class ProPreviewBanner extends StatelessWidget {
  const ProPreviewBanner({
    required this.title,
    required this.onUnlock,
    this.unlockButtonKey,
    super.key,
  });

  final String title;
  final VoidCallback onUnlock;
  final Key? unlockButtonKey;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final l10n = context.l10n;

    return Semantics(
      container: true,
      liveRegion: true,
      child: Container(
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: colorScheme.surfaceContainerLowest,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(
            color: colorScheme.primary.withValues(alpha: 0.55),
          ),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                ExcludeSemantics(
                  child: Icon(
                    Icons.visibility_outlined,
                    size: 18,
                    color: colorScheme.primary,
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    title,
                    style: theme.textTheme.bodyMedium?.copyWith(
                      color: colorScheme.onSurface,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 10),
            FilledButton.icon(
              key: unlockButtonKey,
              style: FilledButton.styleFrom(minimumSize: const Size(48, 48)),
              onPressed: onUnlock,
              icon: const Icon(Icons.workspace_premium_rounded, size: 18),
              label: Text(l10n.proPreviewUnlockButton),
            ),
          ],
        ),
      ),
    );
  }
}
