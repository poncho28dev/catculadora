import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/l10n/l10n.dart';
import '../providers/calculator_controller.dart';
import 'calculator_key_button.dart';

/// Teclado numérico principal 5×4 completamente proporcional (sin tamaños fijos).
class BasicKeypad extends ConsumerWidget {
  const BasicKeypad({required this.spacing, super.key});

  final double spacing;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final controller = ref.read(calculatorControllerProvider.notifier);
    final l10n = context.l10n;

    return Column(
      children: [
        Expanded(
          child: Row(
            children: [
              Expanded(
                child: CalculatorKeyButton(
                  label: 'AC',
                  semanticLabel: l10n.keyClearAll,
                  variant: CalculatorKeyVariant.action,
                  onPressed: controller.clearAll,
                ),
              ),
              SizedBox(width: spacing),
              Expanded(
                child: CalculatorKeyButton(
                  key: const ValueKey('key_smart_parenthesis'),
                  label: '( )',
                  semanticLabel: l10n.keyParenthesis,
                  variant: CalculatorKeyVariant.operatorKey,
                  onPressed: controller.inputSmartParenthesis,
                ),
              ),
              SizedBox(width: spacing),
              Expanded(
                child: CalculatorKeyButton(
                  label: '%',
                  semanticLabel: l10n.keyPercent,
                  variant: CalculatorKeyVariant.operatorKey,
                  onPressed: () => controller.inputPostfix('%'),
                ),
              ),
              SizedBox(width: spacing),
              Expanded(
                child: CalculatorKeyButton(
                  label: '÷',
                  semanticLabel: l10n.keyDivide,
                  variant: CalculatorKeyVariant.operatorKey,
                  onPressed: () => controller.inputOperator('÷'),
                ),
              ),
            ],
          ),
        ),
        SizedBox(height: spacing),
        Expanded(
          child: Row(
            children: [
              Expanded(
                child: CalculatorKeyButton(
                  label: '7',
                  isNumericLabel: true,
                  onPressed: () => controller.inputDigit('7'),
                ),
              ),
              SizedBox(width: spacing),
              Expanded(
                child: CalculatorKeyButton(
                  label: '8',
                  isNumericLabel: true,
                  onPressed: () => controller.inputDigit('8'),
                ),
              ),
              SizedBox(width: spacing),
              Expanded(
                child: CalculatorKeyButton(
                  label: '9',
                  isNumericLabel: true,
                  onPressed: () => controller.inputDigit('9'),
                ),
              ),
              SizedBox(width: spacing),
              Expanded(
                child: CalculatorKeyButton(
                  label: '×',
                  semanticLabel: l10n.keyMultiply,
                  variant: CalculatorKeyVariant.operatorKey,
                  onPressed: () => controller.inputOperator('×'),
                ),
              ),
            ],
          ),
        ),
        SizedBox(height: spacing),
        Expanded(
          child: Row(
            children: [
              Expanded(
                child: CalculatorKeyButton(
                  label: '4',
                  isNumericLabel: true,
                  onPressed: () => controller.inputDigit('4'),
                ),
              ),
              SizedBox(width: spacing),
              Expanded(
                child: CalculatorKeyButton(
                  label: '5',
                  isNumericLabel: true,
                  onPressed: () => controller.inputDigit('5'),
                ),
              ),
              SizedBox(width: spacing),
              Expanded(
                child: CalculatorKeyButton(
                  label: '6',
                  isNumericLabel: true,
                  onPressed: () => controller.inputDigit('6'),
                ),
              ),
              SizedBox(width: spacing),
              Expanded(
                child: CalculatorKeyButton(
                  label: '−',
                  semanticLabel: l10n.keySubtract,
                  variant: CalculatorKeyVariant.operatorKey,
                  onPressed: () => controller.inputOperator('−'),
                ),
              ),
            ],
          ),
        ),
        SizedBox(height: spacing),
        Expanded(
          child: Row(
            children: [
              Expanded(
                child: CalculatorKeyButton(
                  label: '1',
                  isNumericLabel: true,
                  onPressed: () => controller.inputDigit('1'),
                ),
              ),
              SizedBox(width: spacing),
              Expanded(
                child: CalculatorKeyButton(
                  label: '2',
                  isNumericLabel: true,
                  onPressed: () => controller.inputDigit('2'),
                ),
              ),
              SizedBox(width: spacing),
              Expanded(
                child: CalculatorKeyButton(
                  label: '3',
                  isNumericLabel: true,
                  onPressed: () => controller.inputDigit('3'),
                ),
              ),
              SizedBox(width: spacing),
              Expanded(
                child: CalculatorKeyButton(
                  label: '+',
                  semanticLabel: l10n.keyAdd,
                  variant: CalculatorKeyVariant.operatorKey,
                  onPressed: () => controller.inputOperator('+'),
                ),
              ),
            ],
          ),
        ),
        SizedBox(height: spacing),
        Expanded(
          child: Row(
            children: [
              Expanded(
                child: CalculatorKeyButton(
                  label: '.',
                  semanticLabel: l10n.keyDecimal,
                  isNumericLabel: true,
                  onPressed: controller.inputDecimal,
                ),
              ),
              SizedBox(width: spacing),
              Expanded(
                child: CalculatorKeyButton(
                  label: '0',
                  isNumericLabel: true,
                  onPressed: () => controller.inputDigit('0'),
                ),
              ),
              SizedBox(width: spacing),
              Expanded(
                child: CalculatorKeyButton(
                  key: const ValueKey('key_backspace'),
                  label: l10n.keyBackspaceLabel,
                  icon: Icons.backspace_outlined,
                  semanticLabel: l10n.keyBackspaceSemantic,
                  onLongPressHint: l10n.keyClearAll,
                  variant: CalculatorKeyVariant.action,
                  onPressed: controller.deleteLast,
                  onLongPress: controller.clearAll,
                ),
              ),
              SizedBox(width: spacing),
              Expanded(
                child: CalculatorKeyButton(
                  label: '=',
                  semanticLabel: l10n.keyEquals,
                  variant: CalculatorKeyVariant.equals,
                  onPressed: controller.evaluate,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
