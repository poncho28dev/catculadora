import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/l10n/l10n.dart';
import '../../../../core/math_engine/models/angle_unit.dart';
import '../providers/calculator_controller.dart';
import 'calculator_key_button.dart';

/// Rejilla científica proporcional `3×4` alineada con la barra de memoria y el
/// teclado principal.
///
/// - Fila 1: `DEG`/`RAD`, `INV`, `π`, `e` (los paréntesis ya viven en `( )`).
/// - Filas 2 y 3: `sin`, `cos`, `tan`, `√`, `ln`, `log`, `x^y`, `!`
///   (con `INV` activo: `sin⁻¹`, `cos⁻¹`, `tan⁻¹`, `x²`, `eˣ`, `10ˣ`).
class ScientificKeypad extends ConsumerWidget {
  const ScientificKeypad({required this.spacing, super.key});

  final double spacing;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final angleUnit = ref.watch(
      calculatorControllerProvider.select((state) => state.angleUnit),
    );
    final isInverse = ref.watch(
      calculatorControllerProvider.select((state) => state.isInverseMode),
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
                  key: const ValueKey('key_angle_toggle'),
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
                  key: const ValueKey('key_inverse_toggle'),
                  label: 'INV',
                  semanticLabel: l10n.keyInverseToggle,
                  variant: CalculatorKeyVariant.accentToggle,
                  isActive: isInverse,
                  onPressed: controller.toggleInverseMode,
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
                  key: ValueKey(isInverse ? 'key_asin' : 'key_sin'),
                  label: isInverse ? 'sin⁻¹' : 'sin',
                  labelWidget: isInverse
                      ? const _SuperscriptKeyLabel(base: 'sin', exponent: '-1')
                      : null,
                  semanticLabel: isInverse ? l10n.keyAsin : l10n.keySin,
                  variant: CalculatorKeyVariant.scientific,
                  onPressed: () =>
                      controller.inputFunction(isInverse ? 'asin' : 'sin'),
                ),
              ),
              SizedBox(width: spacing),
              Expanded(
                child: CalculatorKeyButton(
                  key: ValueKey(isInverse ? 'key_acos' : 'key_cos'),
                  label: isInverse ? 'cos⁻¹' : 'cos',
                  labelWidget: isInverse
                      ? const _SuperscriptKeyLabel(base: 'cos', exponent: '-1')
                      : null,
                  semanticLabel: isInverse ? l10n.keyAcos : l10n.keyCos,
                  variant: CalculatorKeyVariant.scientific,
                  onPressed: () =>
                      controller.inputFunction(isInverse ? 'acos' : 'cos'),
                ),
              ),
              SizedBox(width: spacing),
              Expanded(
                child: CalculatorKeyButton(
                  key: ValueKey(isInverse ? 'key_atan' : 'key_tan'),
                  label: isInverse ? 'tan⁻¹' : 'tan',
                  labelWidget: isInverse
                      ? const _SuperscriptKeyLabel(base: 'tan', exponent: '-1')
                      : null,
                  semanticLabel: isInverse ? l10n.keyAtan : l10n.keyTan,
                  variant: CalculatorKeyVariant.scientific,
                  onPressed: () =>
                      controller.inputFunction(isInverse ? 'atan' : 'tan'),
                ),
              ),
              SizedBox(width: spacing),
              Expanded(
                child: CalculatorKeyButton(
                  key: ValueKey(isInverse ? 'key_square' : 'key_sqrt'),
                  label: isInverse ? 'x²' : '√',
                  labelWidget: isInverse
                      ? const _SuperscriptKeyLabel(base: 'x', exponent: '2')
                      : null,
                  semanticLabel: isInverse ? l10n.keySquare : l10n.keySqrt,
                  variant: CalculatorKeyVariant.scientific,
                  onPressed: isInverse
                      ? controller.inputSquare
                      : () => controller.inputFunction('√'),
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
                  key: ValueKey(isInverse ? 'key_exp_e' : 'key_ln'),
                  label: isInverse ? 'eˣ' : 'ln',
                  labelWidget: isInverse
                      ? const _SuperscriptKeyLabel(base: 'e', exponent: 'x')
                      : null,
                  semanticLabel: isInverse ? l10n.keyExpE : l10n.keyLn,
                  variant: CalculatorKeyVariant.scientific,
                  onPressed: isInverse
                      ? () => controller.inputPowerBase('e')
                      : () => controller.inputFunction('ln'),
                ),
              ),
              SizedBox(width: spacing),
              Expanded(
                child: CalculatorKeyButton(
                  key: ValueKey(isInverse ? 'key_pow_10' : 'key_log'),
                  label: isInverse ? '10ˣ' : 'log',
                  labelWidget: isInverse
                      ? const _SuperscriptKeyLabel(base: '10', exponent: 'x')
                      : null,
                  semanticLabel: isInverse ? l10n.keyPow10 : l10n.keyLog,
                  variant: CalculatorKeyVariant.scientific,
                  onPressed: isInverse
                      ? () => controller.inputPowerBase('10')
                      : () => controller.inputFunction('log'),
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

/// Etiqueta matemática con superíndice real en `Nunito` (sin depender de
/// glifos Unicode de superíndice ausentes en la fuente).
class _SuperscriptKeyLabel extends StatelessWidget {
  const _SuperscriptKeyLabel({required this.base, required this.exponent});

  final String base;
  final String exponent;

  @override
  Widget build(BuildContext context) {
    final baseStyle = DefaultTextStyle.of(context).style;
    final expSize = (baseStyle.fontSize ?? 18.5) * 0.64;

    return Row(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(base, maxLines: 1, softWrap: false),
        Transform.translate(
          offset: const Offset(0.5, -2.5),
          child: Text(
            exponent,
            maxLines: 1,
            softWrap: false,
            style: baseStyle.copyWith(fontSize: expSize, height: 1.0),
          ),
        ),
      ],
    );
  }
}
