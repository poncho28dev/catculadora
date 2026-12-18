import 'package:catculador/app/app.dart';
import 'package:catculador/core/platform/platform.dart';
import 'package:catculador/core/theme/theme.dart';
import 'package:catculador/features/onboarding/onboarding.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

final class _NoopHapticService implements HapticService {
  @override
  Future<void> trigger(CatHapticType type, {required bool enabled}) async {}
}

final class _NoopSoundService implements SoundService {
  @override
  Future<void> play(CatSoundEffect effect, {required bool enabled}) async {}

  @override
  Future<void> dispose() async {}
}

void main() {
  group('Símbolo de borrar en teclado (en lugar de DEL)', () {
    testWidgets(
      'muestra Icons.backspace_outlined en vez de DEL y borra el último dígito',
      (tester) async {
        addTearDown(tester.view.reset);
        tester.view.devicePixelRatio = 1.0;
        tester.view.physicalSize = const Size(390, 844);

        await tester.pumpWidget(
          ProviderScope(
            overrides: [
              hapticServiceProvider.overrideWithValue(_NoopHapticService()),
              soundServiceProvider.overrideWithValue(_NoopSoundService()),
            ],
            child: const CatculadorApp(),
          ),
        );
        await tester.pumpAndSettle();

        expect(find.text('DEL'), findsNothing);
        expect(find.byIcon(Icons.backspace_outlined), findsOneWidget);
        expect(
          find.byKey(const ValueKey('key_smart_parenthesis')),
          findsOneWidget,
        );

        // Orden de fila inferior: [.] [0] [⌫] [=]
        final dotX = tester.getCenter(find.text('.')).dx;
        final zeroX = tester.getCenter(find.text('0').last).dx;
        final backX = tester
            .getCenter(find.byKey(const ValueKey('key_backspace')))
            .dx;
        final eqX = tester.getCenter(find.text('=')).dx;
        expect(dotX, lessThan(zeroX));
        expect(zeroX, lessThan(backX));
        expect(backX, lessThan(eqX));

        await tester.tap(find.text('7'));
        await tester.tap(find.text('8'));
        await tester.pumpAndSettle();
        expect(find.text('78'), findsOneWidget);

        await tester.tap(find.byKey(const ValueKey('key_backspace')));
        await tester.pumpAndSettle();
        expect(find.text('78'), findsNothing);
        expect(find.text('7'), findsWidgets);

        // Probar botón inteligente ( ) en teclado básico: (2+3)×4 = 20
        await tester.tap(find.text('AC'));
        await tester.tap(find.byKey(const ValueKey('key_smart_parenthesis')));
        await tester.tap(find.text('2'));
        await tester.tap(find.text('+'));
        await tester.tap(find.text('3'));
        await tester.tap(find.byKey(const ValueKey('key_smart_parenthesis')));
        await tester.tap(find.text('×'));
        await tester.tap(find.text('4'));
        await tester.tap(find.text('='));
        await tester.pumpAndSettle();
        expect(find.text('20'), findsOneWidget);
        expect(tester.takeException(), isNull);
      },
    );
  });

  group('MemoryGuideScreen (guía interactiva de memoria + práctica libre)', () {
    testWidgets(
      'abre desde Ajustes, guía los 5 pasos interactivos y permite práctica libre',
      (tester) async {
        addTearDown(tester.view.reset);
        tester.view.devicePixelRatio = 1.0;
        tester.view.physicalSize = const Size(390, 844);

        await tester.pumpWidget(
          ProviderScope(
            overrides: [
              hapticServiceProvider.overrideWithValue(_NoopHapticService()),
              soundServiceProvider.overrideWithValue(_NoopSoundService()),
            ],
            child: const CatculadorApp(),
          ),
        );
        await tester.pumpAndSettle();

        // Abrir Ajustes -> Guía interactiva de memoria
        await tester.tap(find.byKey(const ValueKey('open_settings_button')));
        await tester.pumpAndSettle();

        final guideTile = find.byKey(const ValueKey('settings_memory_guide'));
        await tester.scrollUntilVisible(
          guideTile,
          200,
          scrollable: find.byType(Scrollable).first,
        );
        await tester.ensureVisible(guideTile);
        await tester.pumpAndSettle();
        await tester.tap(guideTile);
        await tester.pumpAndSettle();

        expect(find.byType(MemoryGuideScreen), findsOneWidget);
        expect(find.text('Paso 1 de 5'), findsOneWidget);
        expect(find.text('M = 0'), findsOneWidget);

        // Pulsar una tecla incorrecta muestra pista amable sin avanzar
        await tester.tap(find.byKey(const ValueKey('guide_key_memoryClear')));
        await tester.pumpAndSettle();
        expect(
          find.textContaining('En este paso prueba pulsar M+'),
          findsOneWidget,
        );
        expect(find.text('M = 0'), findsOneWidget);

        // Paso 1: M+ (0 -> 100)
        await tester.tap(find.byKey(const ValueKey('guide_key_memoryAdd')));
        await tester.pumpAndSettle();
        expect(find.text('M = 100'), findsOneWidget);
        await tester.tap(find.byKey(const ValueKey('memory_guide_next_step')));
        await tester.pumpAndSettle();

        // Paso 2: M+ (100 -> 125)
        expect(find.text('Paso 2 de 5'), findsOneWidget);
        await tester.tap(find.byKey(const ValueKey('guide_key_memoryAdd')));
        await tester.pumpAndSettle();
        expect(find.text('M = 125'), findsOneWidget);
        await tester.tap(find.byKey(const ValueKey('memory_guide_next_step')));
        await tester.pumpAndSettle();

        // Paso 3: M− (125 -> 110)
        expect(find.text('Paso 3 de 5'), findsOneWidget);
        await tester.tap(
          find.byKey(const ValueKey('guide_key_memorySubtract')),
        );
        await tester.pumpAndSettle();
        expect(find.text('M = 110'), findsOneWidget);
        await tester.tap(find.byKey(const ValueKey('memory_guide_next_step')));
        await tester.pumpAndSettle();

        // Paso 4: MR (pantalla 0 -> 110)
        expect(find.text('Paso 4 de 5'), findsOneWidget);
        await tester.tap(find.byKey(const ValueKey('guide_key_memoryRecall')));
        await tester.pumpAndSettle();
        expect(
          find.byKey(const ValueKey('memory_guide_screen_110')),
          findsOneWidget,
        );
        await tester.tap(find.byKey(const ValueKey('memory_guide_next_step')));
        await tester.pumpAndSettle();

        // Paso 5: MC (110 -> 0)
        expect(find.text('Paso 5 de 5'), findsOneWidget);
        await tester.tap(find.byKey(const ValueKey('guide_key_memoryClear')));
        await tester.pumpAndSettle();
        expect(find.text('M = 0'), findsOneWidget);
        await tester.tap(find.byKey(const ValueKey('memory_guide_next_step')));
        await tester.pumpAndSettle();

        // Pantalla de resumen completado
        expect(
          find.byKey(const ValueKey('memory_guide_completed_card')),
          findsOneWidget,
        );
        expect(find.text('¡Ya dominas la memoria!'), findsOneWidget);

        // Entrar a Práctica libre y probar M+, M−, MR, MC
        await tester.tap(
          find.byKey(const ValueKey('memory_guide_free_button')),
        );
        await tester.pumpAndSettle();

        await tester.tap(find.byKey(const ValueKey('free_set_100')));
        await tester.pumpAndSettle();
        await tester.tap(find.byKey(const ValueKey('guide_key_memoryAdd')));
        await tester.pumpAndSettle();
        expect(find.text('M = 100'), findsOneWidget);

        await tester.tap(find.byKey(const ValueKey('free_set_10')));
        await tester.pumpAndSettle();
        await tester.tap(
          find.byKey(const ValueKey('guide_key_memorySubtract')),
        );
        await tester.pumpAndSettle();
        expect(find.text('M = 90'), findsOneWidget);

        await tester.tap(find.byKey(const ValueKey('free_set_0')));
        await tester.pumpAndSettle();
        await tester.tap(find.byKey(const ValueKey('guide_key_memoryRecall')));
        await tester.pumpAndSettle();
        expect(
          find.byKey(const ValueKey('memory_guide_screen_90')),
          findsOneWidget,
        );

        await tester.tap(find.byKey(const ValueKey('guide_key_memoryClear')));
        await tester.pumpAndSettle();
        expect(find.text('M = 0'), findsOneWidget);
        expect(tester.takeException(), isNull);
      },
    );

    final viewports = <({String name, Size size, double textScale})>[
      (name: 'Compact 360x640', size: const Size(360, 640), textScale: 1.0),
      (
        name: 'Compact 360x640 TextScaler 1.5x',
        size: const Size(360, 640),
        textScale: 1.5,
      ),
      (name: 'Horizontal 800x360', size: const Size(800, 360), textScale: 1.0),
      (name: 'Tablet 1280x800', size: const Size(1280, 800), textScale: 1.0),
    ];

    for (final vp in viewports) {
      testWidgets('sin overflow en ${vp.name}', (tester) async {
        addTearDown(tester.view.reset);
        tester.view.devicePixelRatio = 1.0;
        tester.view.physicalSize = vp.size;

        await tester.pumpWidget(
          ProviderScope(
            overrides: [
              hapticServiceProvider.overrideWithValue(_NoopHapticService()),
              soundServiceProvider.overrideWithValue(_NoopSoundService()),
            ],
            child: MaterialApp(
              theme: AppTheme.light(useGoogleFonts: false),
              home: MediaQuery(
                data: MediaQueryData(
                  size: vp.size,
                  textScaler: TextScaler.linear(vp.textScale),
                ),
                child: const MemoryGuideScreen(),
              ),
            ),
          ),
        );
        await tester.pumpAndSettle();
        expect(tester.takeException(), isNull);
      });
    }
  });
}
