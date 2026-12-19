import 'package:catculador/core/platform/platform.dart';
import 'package:catculador/core/theme/theme.dart';
import 'package:catculador/features/cat_companion/data/cat_asset_registry.dart';
import 'package:catculador/features/cat_companion/domain/entities/cat_mood.dart';
import 'package:catculador/features/cat_companion/domain/services/cat_mood_policy.dart';
import 'package:catculador/features/cat_companion/presentation/providers/cat_companion_providers.dart';
import 'package:catculador/features/settings/presentation/providers/settings_providers.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

final class _FakeHapticService implements HapticService {
  final List<CatHapticType> triggered = <CatHapticType>[];

  @override
  Future<void> trigger(CatHapticType type, {required bool enabled}) async {
    if (enabled) {
      triggered.add(type);
    }
  }
}

final class _FakeSoundService implements SoundService {
  final List<CatSoundEffect> played = <CatSoundEffect>[];

  @override
  Future<void> play(CatSoundEffect effect, {required bool enabled}) async {
    if (enabled) {
      played.add(effect);
    }
  }

  @override
  Future<void> dispose() async {}
}

void main() {
  group('CatMoodPolicy (reglas puras de dominio)', () {
    const policy = CatMoodPolicy();

    test('reacciona a éxito normal, magnitud grande, error y caricia', () {
      expect(
        policy
            .nextFor(
              CatMood.confused,
              const CatCalculationSucceeded(isLargeMagnitude: false),
            )
            .nextMood,
        CatMood.happy,
      );

      final surprised = policy.nextFor(
        CatMood.happy,
        const CatCalculationSucceeded(isLargeMagnitude: true),
      );
      expect(surprised.nextMood, CatMood.surprised);
      expect(surprised.autoRevertAfter, isNotNull);

      expect(
        policy.nextFor(CatMood.happy, const CatCalculationFailed()).nextMood,
        CatMood.confused,
      );

      final playful = policy.nextFor(CatMood.happy, const CatPetted());
      expect(playful.nextMood, CatMood.playful);
      expect(playful.autoRevertAfter, isNotNull);
    });

    test('interacción del usuario despierta de sleepy y limpia confused', () {
      expect(
        policy.nextFor(CatMood.sleepy, const CatUserInteracted()).nextMood,
        CatMood.happy,
      );
      expect(
        policy.nextFor(CatMood.confused, const CatUserInteracted()).nextMood,
        CatMood.happy,
      );
      expect(
        policy.nextFor(CatMood.playful, const CatUserInteracted()).nextMood,
        CatMood.playful,
      );
    });

    test('omite estados desactivados individualmente o en conjunto', () {
      expect(
        policy
            .nextFor(
              CatMood.happy,
              const CatCalculationFailed(),
              disabledMoods: const <CatMood>{CatMood.confused},
            )
            .nextMood,
        CatMood.happy,
      );
      expect(
        policy
            .nextFor(
              CatMood.happy,
              const CatCalculationSucceeded(isLargeMagnitude: true),
              disabledMoods: const <CatMood>{CatMood.surprised},
            )
            .nextMood,
        CatMood.happy,
      );
      expect(
        policy
            .nextFor(
              CatMood.happy,
              const CatPetted(),
              disabledMoods: const <CatMood>{CatMood.playful},
            )
            .nextMood,
        CatMood.happy,
      );
      expect(
        policy
            .nextFor(
              CatMood.happy,
              const CatCalculationFailed(),
              disabledMoods: CatMood.reactiveMoods,
            )
            .nextMood,
        CatMood.happy,
      );
    });
  });

  group('CatCompanionController (desacoplado vía CatReactionBus)', () {
    test(
      'procesa eventos asíncronos, temporizador de sueño y caricia',
      () async {
        final fakeHaptics = _FakeHapticService();
        final fakeSound = _FakeSoundService();
        const fastPolicy = CatMoodPolicy(
          inactivityTimeout: Duration(milliseconds: 80),
          playfulDuration: Duration(milliseconds: 40),
          surprisedDuration: Duration(milliseconds: 40),
        );

        final container = ProviderContainer(
          overrides: [
            catMoodPolicyProvider.overrideWithValue(fastPolicy),
            hapticServiceProvider.overrideWithValue(fakeHaptics),
            soundServiceProvider.overrideWithValue(fakeSound),
          ],
        );
        addTearDown(container.dispose);

        // Habilitar sonido del gato para verificar efecto al acariciar.
        container
            .read(settingsControllerProvider.notifier)
            .setCatSoundEnabled(true);

        expect(container.read(catCompanionControllerProvider), CatMood.happy);

        // Error matemático -> confused.
        container
            .read(catReactionBusProvider)
            .emit(const CatCalculationFailed());
        await Future<void>.delayed(Duration.zero);
        expect(
          container.read(catCompanionControllerProvider),
          CatMood.confused,
        );

        // Caricia -> playful + háptica + sonido, luego vuelve a happy.
        container.read(catCompanionControllerProvider.notifier).pet();
        await Future<void>.delayed(Duration.zero);
        expect(container.read(catCompanionControllerProvider), CatMood.playful);
        expect(fakeHaptics.triggered, contains(CatHapticType.petCat));
        expect(fakeSound.played, contains(CatSoundEffect.catPurr));

        await Future<void>.delayed(const Duration(milliseconds: 55));
        expect(container.read(catCompanionControllerProvider), CatMood.happy);

        // Inactividad -> sleepy.
        await Future<void>.delayed(const Duration(milliseconds: 95));
        expect(container.read(catCompanionControllerProvider), CatMood.sleepy);

        // Modo Profesional suspende timers y mantiene estado base limpio.
        container
            .read(settingsControllerProvider.notifier)
            .setProfessionalMode(true);
        expect(container.read(catCompanionControllerProvider), CatMood.happy);
        await Future<void>.delayed(const Duration(milliseconds: 100));
        expect(container.read(catCompanionControllerProvider), CatMood.happy);
      },
    );

    test(
      'respeta desactivación individual y en conjunto de estados reactivos',
      () async {
        final fakeHaptics = _FakeHapticService();
        final fakeSound = _FakeSoundService();
        const fastPolicy = CatMoodPolicy(
          inactivityTimeout: Duration(milliseconds: 60),
          playfulDuration: Duration(milliseconds: 40),
          surprisedDuration: Duration(milliseconds: 40),
        );

        final container = ProviderContainer(
          overrides: [
            catMoodPolicyProvider.overrideWithValue(fastPolicy),
            hapticServiceProvider.overrideWithValue(fakeHaptics),
            soundServiceProvider.overrideWithValue(fakeSound),
          ],
        );
        addTearDown(container.dispose);

        final settingsNotifier = container.read(
          settingsControllerProvider.notifier,
        );
        settingsNotifier
          ..setCatSoundEnabled(true)
          ..setCatMoodEnabled(CatMood.sleepy, false)
          ..setCatMoodEnabled(CatMood.playful, false);

        // Con sleepy desactivado no se duerme por inactividad.
        expect(container.read(catCompanionControllerProvider), CatMood.happy);
        await Future<void>.delayed(const Duration(milliseconds: 80));
        expect(container.read(catCompanionControllerProvider), CatMood.happy);

        // Con playful desactivado, tocar al gato no dispara estado ni sonido/háptica.
        container.read(catCompanionControllerProvider.notifier).pet();
        await Future<void>.delayed(Duration.zero);
        expect(container.read(catCompanionControllerProvider), CatMood.happy);
        expect(fakeHaptics.triggered, isEmpty);
        expect(fakeSound.played, isEmpty);

        // Confundido sigue activo individualmente.
        container
            .read(catReactionBusProvider)
            .emit(const CatCalculationFailed());
        await Future<void>.delayed(Duration.zero);
        expect(
          container.read(catCompanionControllerProvider),
          CatMood.confused,
        );

        // Desactivar todos en conjunto regresa a happy e ignora futuros eventos.
        settingsNotifier.setAllReactiveCatMoodsEnabled(false);
        expect(container.read(catCompanionControllerProvider), CatMood.happy);

        container
            .read(catReactionBusProvider)
            .emit(const CatCalculationSucceeded(isLargeMagnitude: true));
        await Future<void>.delayed(Duration.zero);
        expect(container.read(catCompanionControllerProvider), CatMood.happy);

        // Reactivar en conjunto vuelve a habilitar todos los estados.
        settingsNotifier.setAllReactiveCatMoodsEnabled(true);
        container
            .read(catReactionBusProvider)
            .emit(const CatCalculationSucceeded(isLargeMagnitude: true));
        await Future<void>.delayed(Duration.zero);
        expect(
          container.read(catCompanionControllerProvider),
          CatMood.surprised,
        );
      },
    );

    test(
      'usa catSoundEnabled de forma independiente de soundEnabled al acariciar',
      () async {
        final fakeHaptics = _FakeHapticService();
        final fakeSound = _FakeSoundService();
        final container = ProviderContainer(
          overrides: [
            hapticServiceProvider.overrideWithValue(fakeHaptics),
            soundServiceProvider.overrideWithValue(fakeSound),
          ],
        );
        addTearDown(container.dispose);

        final settingsNotifier = container.read(
          settingsControllerProvider.notifier,
        );

        // Solo sonido de teclas activo: acariciar al gato NO reproduce maullido.
        settingsNotifier
          ..setSoundEnabled(true)
          ..setCatSoundEnabled(false);
        container.read(catCompanionControllerProvider.notifier).pet();
        await Future<void>.delayed(Duration.zero);
        expect(fakeSound.played, isEmpty);

        // Solo sonido del gato activo: acariciar al gato SÍ reproduce maullido.
        settingsNotifier
          ..setSoundEnabled(false)
          ..setCatSoundEnabled(true);
        container.read(catCompanionControllerProvider.notifier).pet();
        await Future<void>.delayed(Duration.zero);
        expect(fakeSound.played, <CatSoundEffect>[CatSoundEffect.catPurr]);
      },
    );
  });

  group('CatAssetRegistry (SVG fallback con 6 colores de pelaje)', () {
    test(
      'genera SVG válido para los 6 colores de gato y los 5 estados emocionales',
      () {
        const registry = CatAssetRegistry();
        final lightTheme = AppTheme.light(useGoogleFonts: false);

        for (final appearance in CatAppearance.values) {
          final palette = CatAssetRegistry.paletteFor(appearance);
          for (final mood in CatMood.values) {
            final svg = registry.buildFallbackSvg(
              appearance: appearance,
              mood: mood,
              accentColor: lightTheme.colorScheme.primary,
              errorColor: lightTheme.colorScheme.error,
            );
            expect(svg, contains(palette.furHex));
            expect(svg, contains('<svg'));
          }
        }
      },
    );
  });
}
