import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/l10n/l10n.dart';
import '../providers/calculator_controller.dart';
import 'calculator_key_button.dart';

/// Barra proporcional de memoria (`MC`, `MR`, `M+`, `M−`).
class MemoryBar extends ConsumerWidget {
  const MemoryBar({required this.spacing, super.key});

  final double spacing;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final hasMemory = ref.watch(
      calculatorControllerProvider.select((state) => state.hasMemory),
    );
    final controller = ref.read(calculatorControllerProvider.notifier);
    final l10n = context.l10n;

    return Row(
      children: [
        Expanded(
          child: CalculatorKeyButton(
            label: 'MC',
            semanticLabel: l10n.keyMemoryClear,
            semanticSelected: hasMemory,
            variant: CalculatorKeyVariant.memory,
            isActive: hasMemory,
            onPressed: controller.memoryClear,
          ),
        ),
        SizedBox(width: spacing),
        Expanded(
          child: CalculatorKeyButton(
            label: 'MR',
            semanticLabel: l10n.keyMemoryRecall,
            semanticSelected: hasMemory,
            variant: CalculatorKeyVariant.memory,
            isActive: hasMemory,
            onPressed: controller.memoryRecall,
          ),
        ),
        SizedBox(width: spacing),
        Expanded(
          child: CalculatorKeyButton(
            label: 'M+',
            semanticLabel: l10n.keyMemoryAdd,
            variant: CalculatorKeyVariant.memory,
            onPressed: controller.memoryAdd,
          ),
        ),
        SizedBox(width: spacing),
        Expanded(
          child: CalculatorKeyButton(
            label: 'M−',
            semanticLabel: l10n.keyMemorySubtract,
            variant: CalculatorKeyVariant.memory,
            onPressed: controller.memorySubtract,
          ),
        ),
      ],
    );
  }
}
