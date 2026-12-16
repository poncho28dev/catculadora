import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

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

    return Row(
      children: [
        Expanded(
          child: CalculatorKeyButton(
            label: 'MC',
            semanticLabel: 'Limpiar memoria',
            variant: CalculatorKeyVariant.memory,
            isActive: hasMemory,
            onPressed: controller.memoryClear,
          ),
        ),
        SizedBox(width: spacing),
        Expanded(
          child: CalculatorKeyButton(
            label: 'MR',
            semanticLabel: 'Recuperar memoria',
            variant: CalculatorKeyVariant.memory,
            isActive: hasMemory,
            onPressed: controller.memoryRecall,
          ),
        ),
        SizedBox(width: spacing),
        Expanded(
          child: CalculatorKeyButton(
            label: 'M+',
            semanticLabel: 'Sumar a memoria',
            variant: CalculatorKeyVariant.memory,
            onPressed: controller.memoryAdd,
          ),
        ),
        SizedBox(width: spacing),
        Expanded(
          child: CalculatorKeyButton(
            label: 'M−',
            semanticLabel: 'Restar de memoria',
            variant: CalculatorKeyVariant.memory,
            onPressed: controller.memorySubtract,
          ),
        ),
      ],
    );
  }
}
