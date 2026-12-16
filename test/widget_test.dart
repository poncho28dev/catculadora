import 'package:catculador/app/app.dart';
import 'package:catculador/core/platform/platform.dart';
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
  testWidgets(
    'CatculadorApp renderiza la calculadora sin overflow en vertical y horizontal',
    (tester) async {
      addTearDown(tester.view.reset);
      tester.view.devicePixelRatio = 1.0;

      // Compact vertical (360x640)
      tester.view.physicalSize = const Size(360, 640);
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
      expect(find.text('Catculadora'), findsOneWidget);
      expect(find.byKey(const ValueKey('open_converter_button')), findsNothing);
      expect(find.text('Básica'), findsOneWidget);
      expect(tester.takeException(), isNull);

      // Horizontal / Medium (800x360)
      tester.view.physicalSize = const Size(800, 360);
      await tester.pump();
      await tester.pumpAndSettle();
      expect(find.byKey(const ValueKey('two_pane_tab_toggle')), findsOneWidget);
      expect(tester.takeException(), isNull);
    },
  );
}
