import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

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

    return Column(
      children: [
        Expanded(
          child: Row(
            children: [
              Expanded(
                child: CalculatorKeyButton(
                  label: angleUnit.label,
                  semanticLabel: angleUnit == AngleUnit.degrees
                      ? 'Modo grados, tocar para cambiar a radianes'
                      : 'Modo radianes, tocar para cambiar a grados',
                  variant: CalculatorKeyVariant.accentToggle,
                  isActive: true,
                  onPressed: controller.toggleAngleUnit,
                ),
              ),
              SizedBox(width: spacing),
              Expanded(
                child: CalculatorKeyButton(
                  label: '(',
                  semanticLabel: 'Abrir paréntesis',
                  variant: CalculatorKeyVariant.scientific,
                  onPressed: () => controller.inputParenthesis('('),
                ),
              ),
              SizedBox(width: spacing),
              Expanded(
                child: CalculatorKeyButton(
                  label: ')',
                  semanticLabel: 'Cerrar paréntesis',
                  variant: CalculatorKeyVariant.scientific,
                  onPressed: () => controller.inputParenthesis(')'),
                ),
              ),
              SizedBox(width: spacing),
              Expanded(
                child: CalculatorKeyButton(
                  label: 'π',
                  semanticLabel: 'Pi',
                  variant: CalculatorKeyVariant.scientific,
                  onPressed: () => controller.inputConstant('π'),
                ),
              ),
              SizedBox(width: spacing),
              Expanded(
                child: CalculatorKeyButton(
                  label: 'e',
                  semanticLabel: 'Constante de Euler',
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
                  semanticLabel: 'Seno',
                  variant: CalculatorKeyVariant.scientific,
                  onPressed: () => controller.inputFunction('sin'),
                ),
              ),
              SizedBox(width: spacing),
              Expanded(
                child: CalculatorKeyButton(
                  label: 'cos',
                  semanticLabel: 'Coseno',
                  variant: CalculatorKeyVariant.scientific,
                  onPressed: () => controller.inputFunction('cos'),
                ),
              ),
              SizedBox(width: spacing),
              Expanded(
                child: CalculatorKeyButton(
                  label: 'tan',
                  semanticLabel: 'Tangente',
                  variant: CalculatorKeyVariant.scientific,
                  onPressed: () => controller.inputFunction('tan'),
                ),
              ),
              SizedBox(width: spacing),
              Expanded(
                child: CalculatorKeyButton(
                  label: '√',
                  semanticLabel: 'Raíz cuadrada',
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
                  semanticLabel: 'Logaritmo natural',
                  variant: CalculatorKeyVariant.scientific,
                  onPressed: () => controller.inputFunction('ln'),
                ),
              ),
              SizedBox(width: spacing),
              Expanded(
                child: CalculatorKeyButton(
                  label: 'log',
                  semanticLabel: 'Logaritmo base diez',
                  variant: CalculatorKeyVariant.scientific,
                  onPressed: () => controller.inputFunction('log'),
                ),
              ),
              SizedBox(width: spacing),
              Expanded(
                child: CalculatorKeyButton(
                  label: 'x^y',
                  semanticLabel: 'Potencia',
                  variant: CalculatorKeyVariant.scientific,
                  onPressed: () => controller.inputOperator('^'),
                ),
              ),
              SizedBox(width: spacing),
              Expanded(
                child: CalculatorKeyButton(
                  label: '!',
                  semanticLabel: 'Factorial',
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
