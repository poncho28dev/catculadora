import 'package:catculador/app/app.dart';
import 'package:catculador/core/math_engine/math_engine.dart';
import 'package:catculador/core/platform/platform.dart';
import 'package:catculador/core/theme/theme.dart';
import 'package:catculador/features/cat_companion/cat_companion.dart';
import 'package:catculador/features/pro/pro.dart';
import 'package:catculador/features/settings/settings.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:shared_preferences/shared_preferences.dart';

final class _FakeSystemPaletteService implements SystemPaletteService {
  int loadCalls = 0;

  @override
  Future<SystemDynamicPalette?> loadPalette() async {
    loadCalls++;
    return const SystemDynamicPalette(
      accent1: Color(0xFF006D77),
      accent2: Color(0xFF83C5BE),
      accent3: Color(0xFFE29578),
    );
  }
}

final class _NoopHapticService implements HapticService {
  @override
  Future<void> trigger(CatHapticType type, {required bool enabled}) async {}
}

final class _RecordingSoundService implements SoundService {
  final List<CatSoundEffect> played = <CatSoundEffect>[];
  bool disposed = false;

  @override
  Future<void> play(CatSoundEffect effect, {required bool enabled}) async {
    if (enabled && !disposed) {
      played.add(effect);
    }
  }

  @override
  Future<void> dispose() async {
    disposed = true;
  }
}

final class _NoopScreenAwakeService implements ScreenAwakeService {
  @override
  Future<void> setKeepScreenOn({required bool enabled}) async {}
}

final class _NoopScreenOrientationService implements ScreenOrientationService {
  @override
  Future<void> setAllowRotation({required bool allowed}) async {}
}

final class _RecordingBillingService implements ProBillingService {
  int initCalls = 0;
  int silentRestoreCalls = 0;

  @override
  Stream<ProPurchaseEvent> get events => const Stream<ProPurchaseEvent>.empty();

  @override
  Future<void> initialize() async {
    initCalls++;
  }

  @override
  Future<ProProductInfo> loadProduct() async => const ProProductInfo(
    productId: ProPolicy.productId,
    storeAvailable: false,
  );

  @override
  Future<bool> buyPro() async => false;

  @override
  Future<void> restorePurchases({bool silent = false}) async {
    if (silent) {
      silentRestoreCalls++;
    }
  }

  @override
  Future<void> dispose() async {}
}

void main() {
  group('Ciclo de vida, Audio independiente y Modo sin conexión', () {
    testWidgets(
      'CatculadorApp refresca paleta Material You al volver de segundo plano (paused -> resumed) sin errores',
      (tester) async {
        final fakePaletteService = _FakeSystemPaletteService();
        final soundService = _RecordingSoundService();
        final billingService = _RecordingBillingService();

        await tester.pumpWidget(
          ProviderScope(
            overrides: [
              systemPaletteServiceProvider.overrideWithValue(
                fakePaletteService,
              ),
              hapticServiceProvider.overrideWithValue(_NoopHapticService()),
              soundServiceProvider.overrideWithValue(soundService),
              proBillingServiceProvider.overrideWithValue(billingService),
              screenAwakeServiceProvider.overrideWithValue(
                _NoopScreenAwakeService(),
              ),
              screenOrientationServiceProvider.overrideWithValue(
                _NoopScreenOrientationService(),
              ),
              settingsRepositoryProvider.overrideWithValue(
                InMemorySettingsRepository(
                  initial: const AppSettings(
                    onboardingCompleted: true,
                    featureTourCompleted: true,
                  ),
                ),
              ),
            ],
            child: const CatculadorApp(),
          ),
        );
        await tester.pumpAndSettle();

        final callsBefore = fakePaletteService.loadCalls;
        tester.binding.handleAppLifecycleStateChanged(
          AppLifecycleState.inactive,
        );
        tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.paused);
        await tester.pump();
        tester.binding.handleAppLifecycleStateChanged(
          AppLifecycleState.resumed,
        );
        await tester.pumpAndSettle();

        expect(fakePaletteService.loadCalls, greaterThan(callsBefore));
        expect(billingService.initCalls, greaterThanOrEqualTo(1));
        expect(billingService.silentRestoreCalls, greaterThanOrEqualTo(1));
        expect(tester.takeException(), isNull);
      },
    );

    test(
      'SharedPreferencesSettingsRepository persiste todos los ajustes y migra el sonido legado a teclas + gato',
      () async {
        // Caso 1: usuario anterior con solo settings.sound_enabled=true -> hereda catSoundEnabled=true.
        SharedPreferences.setMockInitialValues(<String, Object>{
          'settings.sound_enabled': true,
        });
        var prefs = await SharedPreferences.getInstance();
        var repo = SharedPreferencesSettingsRepository(prefs);
        final migrated = repo.load();
        expect(migrated.soundEnabled, isTrue);
        expect(migrated.catSoundEnabled, isTrue);

        // Caso 2: guardado independiente (teclas=true, gato=false) + recarga completa.
        const saved = AppSettings(
          themePreference: AppThemePreference.dark,
          languagePreference: AppLanguagePreference.fr,
          catAppearance: CatAppearance.siameseCat,
          disabledCatMoods: <CatMood>{CatMood.sleepy, CatMood.confused},
          isPro: true,
          keySoundStyle: KeySoundStyle.soft,
          keepScreenOn: true,
          allowRotation: false,
          soundEnabled: true,
          hapticsEnabled: false,
          defaultAngleUnit: AngleUnit.radians,
          numberGroupingStyle: NumberGroupingStyle.spaceComma,
          onboardingCompleted: true,
          featureTourCompleted: true,
        );
        await repo.save(saved);

        prefs = await SharedPreferences.getInstance();
        repo = SharedPreferencesSettingsRepository(prefs);
        expect(repo.load(), equals(saved));
      },
    );

    test(
      'Modo 100 % offline: fuentes sin descarga HTTP y PlayBillingProService se degrada de forma segura sin tienda',
      () async {
        AppTypography.configureOfflineFonts();
        expect(GoogleFonts.config.allowRuntimeFetching, isFalse);

        final billing = PlayBillingProService();
        final info = await billing.loadProduct();
        expect(info.productId, ProPolicy.productId);
        expect(info.storeAvailable, isFalse);
        expect(info.canPurchase, isFalse);

        final events = <ProPurchaseEvent>[];
        final sub = billing.events.listen(events.add);
        addTearDown(sub.cancel);

        final started = await billing.buyPro();
        expect(started, isFalse);
        await billing.restorePurchases();
        await Future<void>.delayed(Duration.zero);

        expect(events, hasLength(2));
        expect(
          events.map((e) => e.type),
          everyElement(
            anyOf(
              ProPurchaseEventType.storeUnavailable,
              ProPurchaseEventType.error,
            ),
          ),
        );
        expect(
          events.map((e) => e.type),
          isNot(contains(ProPurchaseEventType.unlocked)),
        );
        await billing.dispose();
      },
    );
  });
}
