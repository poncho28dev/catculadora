import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/l10n/l10n.dart';
import '../../../../core/math_engine/models/angle_unit.dart';
import '../providers/calculator_controller.dart';
import 'calculator_key_button.dart';

/// Rejilla científica proporcional con todas las funciones requeridas:
/// `DEG`/`RAD`, `sin`, `cos`, `tan`, `ln`, `log`, `√`, `x^y`, `!`, `π`, `e`, `(`, `)`.
class ScientificKeypad extends ConsumerWidget {
  const ScientificKeypad({required this.spacing, super.key});

  final double spacing;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final angleUnit = ref.watch(
      calculatorControllerProvider.select((state) => state.angleUnit),
    );
    final controller = ref.read(calculatorControllerProvider.notifier);
    final l10n = context.l10n;

    return Column(
      children: [
        Expanded(
          child: Row(
            children: [
              Expanded(
                child: CalculatorKeyButton(
                  label: angleUnit.label,
                  semanticLabel: angleUnit == AngleUnit.degrees
                      ? l10n.keyAngleDegToRad
                      : l10n.keyAngleRadToDeg,
                  variant: CalculatorKeyVariant.accentToggle,
                  isActive: true,
                  onPressed: controller.toggleAngleUnit,
                ),
              ),
              SizedBox(width: spacing),
              Expanded(
                child: CalculatorKeyButton(
                  label: '(',
                  semanticLabel: l10n.keyOpenParen,
                  variant: CalculatorKeyVariant.scientific,
                  onPressed: () => controller.inputParenthesis('('),
                ),
              ),
              SizedBox(width: spacing),
              Expanded(
                child: CalculatorKeyButton(
                  label: ')',
                  semanticLabel: l10n.keyCloseParen,
                  variant: CalculatorKeyVariant.scientific,
                  onPressed: () => controller.inputParenthesis(')'),
                ),
              ),
              SizedBox(width: spacing),
              Expanded(
                child: CalculatorKeyButton(
                  label: 'π',
                  semanticLabel: l10n.keyPi,
                  variant: CalculatorKeyVariant.scientific,
                  onPressed: () => controller.inputConstant('π'),
                ),
              ),
              SizedBox(width: spacing),
              Expanded(
                child: CalculatorKeyButton(
                  label: 'e',
                  semanticLabel: l10n.keyEuler,
                  variant: CalculatorKeyVariant.scientific,
                  onPressed: () => controller.inputConstant('e'),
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
                  label: 'sin',
                  semanticLabel: l10n.keySin,
                  variant: CalculatorKeyVariant.scientific,
                  onPressed: () => controller.inputFunction('sin'),
                ),
              ),
              SizedBox(width: spacing),
              Expanded(
                child: CalculatorKeyButton(
                  label: 'cos',
                  semanticLabel: l10n.keyCos,
                  variant: CalculatorKeyVariant.scientific,
                  onPressed: () => controller.inputFunction('cos'),
                ),
              ),
              SizedBox(width: spacing),
              Expanded(
                child: CalculatorKeyButton(
                  label: 'tan',
                  semanticLabel: l10n.keyTan,
                  variant: CalculatorKeyVariant.scientific,
                  onPressed: () => controller.inputFunction('tan'),
                ),
              ),
              SizedBox(width: spacing),
              Expanded(
                child: CalculatorKeyButton(
                  label: '√',
                  semanticLabel: l10n.keySqrt,
                  variant: CalculatorKeyVariant.scientific,
                  onPressed: () => controller.inputFunction('√'),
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
                  label: 'ln',
                  semanticLabel: l10n.keyLn,
                  variant: CalculatorKeyVariant.scientific,
                  onPressed: () => controller.inputFunction('ln'),
                ),
              ),
              SizedBox(width: spacing),
              Expanded(
                child: CalculatorKeyButton(
                  label: 'log',
                  semanticLabel: l10n.keyLog,
                  variant: CalculatorKeyVariant.scientific,
                  onPressed: () => controller.inputFunction('log'),
                ),
              ),
              SizedBox(width: spacing),
              Expanded(
                child: CalculatorKeyButton(
                  label: 'x^y',
                  semanticLabel: l10n.keyPower,
                  variant: CalculatorKeyVariant.scientific,
                  onPressed: () => controller.inputOperator('^'),
                ),
              ),
              SizedBox(width: spacing),
              Expanded(
                child: CalculatorKeyButton(
                  label: '!',
                  semanticLabel: l10n.keyFactorial,
                  variant: CalculatorKeyVariant.scientific,
                  onPressed: () => controller.inputPostfix('!'),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
