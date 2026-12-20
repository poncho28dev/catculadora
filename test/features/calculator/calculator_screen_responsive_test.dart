import 'package:catculador/app/app.dart';
import 'package:catculador/core/platform/platform.dart';
import 'package:catculador/features/cat_companion/domain/entities/cat_mood.dart';
import 'package:catculador/features/cat_companion/presentation/providers/cat_companion_providers.dart';
import 'package:catculador/features/cat_companion/presentation/widgets/cat_avatar_widget.dart';
import 'package:catculador/features/cat_companion/presentation/widgets/kawaii_paw_mark.dart';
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
  Widget buildTestApp({double textScaleFactor = 1.0}) {
    return ProviderScope(
      overrides: [
        hapticServiceProvider.overrideWithValue(_NoopHapticService()),
        soundServiceProvider.overrideWithValue(_NoopSoundService()),
      ],
      child: MediaQuery(
        data: MediaQueryData(textScaler: TextScaler.linear(textScaleFactor)),
        child: const CatculadorApp(),
      ),
    );
  }

  group('Matriz de pantallas 100 % Responsive (0 overflows)', () {
    final screenMatrix = <({String name, Size size, bool expectTwoPane})>[
      (
        name: 'Teléfono pequeño vertical (360x640 - Compact)',
        size: const Size(360, 640),
        expectTwoPane: false,
      ),
      (
        name: 'Teléfono estándar vertical (412x915 - Compact)',
        size: const Size(412, 915),
        expectTwoPane: false,
      ),
      (
        name: 'Teléfono horizontal (800x360 - Medium + shortHeight)',
        size: const Size(800, 360),
        expectTwoPane: true,
      ),
      (
        name: 'Plegable / Tablet vertical (720x960 - Medium)',
        size: const Size(720, 960),
        expectTwoPane: true,
      ),
      (
        name: 'Tablet horizontal (1280x800 - Expanded)',
        size: const Size(1280, 800),
        expectTwoPane: true,
      ),
    ];

    for (final entry in screenMatrix) {
      testWidgets('sin overflow en ${entry.name}', (tester) async {
        addTearDown(tester.view.reset);
        tester.view.devicePixelRatio = 1.0;
        tester.view.physicalSize = entry.size;

        await tester.pumpWidget(buildTestApp());
        await tester.pumpAndSettle();

        expect(find.byType(CatAvatarWidget), findsOneWidget);
        expect(find.text('='), findsOneWidget);
        expect(find.text('AC'), findsOneWidget);

        if (entry.expectTwoPane) {
          // En dos paneles las teclas científicas están disponibles de inmediato.
          expect(
            find.byKey(const ValueKey('two_pane_tab_toggle')),
            findsOneWidget,
          );
          expect(find.text('sin'), findsOneWidget);

          // Alterna al panel de historial rápido sin overflows.
          await tester.tap(find.byKey(const ValueKey('two_pane_tab_toggle')));
          await tester.pumpAndSettle();
          expect(
            find.text('Tus cálculos recientes aparecerán aquí'),
            findsOneWidget,
          );
        } else {
          // En vertical alterna fluido a modo científico 3x4 con INV (sin paréntesis duplicados).
          await tester.tap(find.text('Básica'));
          await tester.pumpAndSettle();
          expect(find.text('Científica'), findsOneWidget);
          expect(find.text('sin'), findsOneWidget);
          expect(find.text('INV'), findsOneWidget);
          expect(find.text('DEG'), findsAtLeastNWidgets(1));
          expect(find.text('('), findsNothing);
          expect(find.text(')'), findsNothing);

          // Activar INV cambia a funciones inversas (sin⁻¹, x², eˣ, 10ˣ).
          await tester.tap(find.byKey(const ValueKey('key_inverse_toggle')));
          await tester.pumpAndSettle();
          expect(find.byKey(const ValueKey('key_asin')), findsOneWidget);
          expect(find.byKey(const ValueKey('key_square')), findsOneWidget);
          expect(find.byKey(const ValueKey('key_exp_e')), findsOneWidget);
          expect(find.byKey(const ValueKey('key_pow_10')), findsOneWidget);
        }

        expect(tester.takeException(), isNull);
      });
    }

    testWidgets('soporta TextScaler 1.5x en pantalla compacta sin overflow', (
      tester,
    ) async {
      addTearDown(tester.view.reset);
      tester.view.devicePixelRatio = 1.0;
      tester.view.physicalSize = const Size(360, 640);

      await tester.pumpWidget(buildTestApp(textScaleFactor: 1.5));
      await tester.pumpAndSettle();

      await tester.tap(find.text('Básica'));
      await tester.pumpAndSettle();

      expect(tester.takeException(), isNull);
    });
  });

  group('Interacciones E2E: cálculo, mascota, Modo Profesional y tema', () {
    testWidgets('calcula 7 + 8 = 15, acaricia al gato y activa Modo Profesional', (
      tester,
    ) async {
      addTearDown(tester.view.reset);
      tester.view.devicePixelRatio = 1.0;
      tester.view.physicalSize = const Size(412, 915);

      await tester.pumpWidget(buildTestApp());
      await tester.pumpAndSettle();

      // Realizar cálculo en pantalla.
      await tester.tap(find.text('7'));
      await tester.pump();
      await tester.tap(find.text('+'));
      await tester.pump();
      await tester.tap(find.text('8'));
      await tester.pump();
      await tester.tap(find.text('='));
      await tester.pumpAndSettle();

      expect(find.text('15'), findsOneWidget);

      // Acariciar la mascota -> CatMood.playful.
      final container = ProviderScope.containerOf(
        tester.element(find.byType(CatAvatarWidget)),
      );
      await tester.tap(find.byType(CatAvatarWidget));
      await tester.pump();
      expect(container.read(catCompanionControllerProvider), CatMood.playful);

      // Antes de Modo Profesional existe la mascota y la marca de agua del display
      // (sin huella en el botón "=").
      expect(find.byType(KawaiiPawMark), findsOneWidget);

      // Abrir Ajustes -> Mascota y Color, activar Modo Profesional y volver -> oculta mascota y decoraciones.
      await tester.tap(find.byKey(const ValueKey('open_settings_button')));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const ValueKey('settings_nav_cat')));
      await tester.pumpAndSettle();
      final proSwitch = find.byKey(
        const ValueKey('settings_professional_mode_switch'),
      );
      await tester.ensureVisible(proSwitch);
      await tester.pumpAndSettle();
      await tester.tap(proSwitch);
      await tester.pumpAndSettle();
      await tester.tap(find.byType(BackButton));
      await tester.pumpAndSettle();
      await tester.tap(find.byType(BackButton));
      await tester.pumpAndSettle();
      expect(find.byType(CatAvatarWidget), findsNothing);
      expect(find.byType(KawaiiPawMark), findsNothing);
      expect(tester.takeException(), isNull);
    });
  });
}
