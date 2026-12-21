import 'dart:async';

import 'package:catculador/app/app.dart';
import 'package:catculador/core/platform/platform.dart';
import 'package:catculador/core/theme/theme.dart';
import 'package:catculador/features/history/data/history_repository_impl.dart';
import 'package:catculador/features/history/presentation/providers/history_providers.dart';
import 'package:catculador/features/pro/pro.dart';
import 'package:catculador/features/settings/data/settings_repository_impl.dart';
import 'package:catculador/features/settings/domain/entities/app_language_preference.dart';
import 'package:catculador/features/settings/domain/entities/app_settings.dart';
import 'package:catculador/features/settings/domain/entities/number_grouping_style.dart';
import 'package:catculador/features/settings/presentation/providers/settings_providers.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

final class _NoopHapticService implements HapticService {
  @override
  Future<void> trigger(CatHapticType type, {required bool enabled}) async {}
}

final class _RecordingSoundService implements SoundService {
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

final class _FakeScreenAwakeService implements ScreenAwakeService {
  final List<bool> calls = <bool>[];

  @override
  Future<void> setKeepScreenOn({required bool enabled}) async {
    calls.add(enabled);
  }
}

final class _NoopScreenOrientationService implements ScreenOrientationService {
  @override
  Future<void> setAllowRotation({required bool allowed}) async {}
}

final class _FakeProBillingService implements ProBillingService {
  _FakeProBillingService({this.hasOwnedPurchase = false});

  final StreamController<ProPurchaseEvent> _controller =
      StreamController<ProPurchaseEvent>.broadcast();

  bool hasOwnedPurchase;
  bool initialized = false;
  bool buyCalled = false;
  bool restoreCalled = false;
  int silentRestoreCalls = 0;

  @override
  Stream<ProPurchaseEvent> get events => _controller.stream;

  @override
  Future<void> initialize() async {
    initialized = true;
  }

  @override
  Future<ProProductInfo> loadProduct() async {
    return const ProProductInfo(
      productId: ProPolicy.productId,
      storeAvailable: true,
      priceLabel: r'$2.99',
    );
  }

  @override
  Future<bool> buyPro() async {
    buyCalled = true;
    hasOwnedPurchase = true;
    _controller.add(const ProPurchaseEvent(ProPurchaseEventType.unlocked));
    return true;
  }

  @override
  Future<void> restorePurchases({bool silent = false}) async {
    if (silent) {
      silentRestoreCalls++;
      if (hasOwnedPurchase) {
        _controller.add(const ProPurchaseEvent(ProPurchaseEventType.unlocked));
      }
      return;
    }
    restoreCalled = true;
    if (hasOwnedPurchase) {
      _controller.add(const ProPurchaseEvent(ProPurchaseEventType.unlocked));
    } else {
      _controller.add(
        const ProPurchaseEvent(ProPurchaseEventType.nothingToRestore),
      );
    }
  }

  @override
  Future<void> dispose() => _controller.close();
}

void main() {
  group('Catculadora Pro (Freemium pago único)', () {
    testWidgets(
      'deja historial ilimitado/búsqueda y Gato negro gratis, bloquea las 5 funciones Pro y desbloquea tras la compra única',
      (tester) async {
        addTearDown(tester.view.reset);
        tester.view.devicePixelRatio = 1.0;
        tester.view.physicalSize = const Size(390, 844);

        final settingsRepo = InMemorySettingsRepository(
          initial: const AppSettings(
            languagePreference: AppLanguagePreference.es,
            onboardingCompleted: true,
            featureTourCompleted: true,
          ),
        );
        final historyRepo = InMemoryHistoryRepository();
        for (var i = 1; i <= 12; i++) {
          await historyRepo.saveEntry(
            expression: '$i+1',
            result: '${i + 1}',
            angleUnitCode: 'DEG',
          );
        }

        final fakeBilling = _FakeProBillingService();
        final fakeSound = _RecordingSoundService();
        final fakeScreenAwake = _FakeScreenAwakeService();

        await tester.pumpWidget(
          ProviderScope(
            overrides: [
              settingsRepositoryProvider.overrideWithValue(settingsRepo),
              historyRepositoryProvider.overrideWithValue(historyRepo),
              proBillingServiceProvider.overrideWithValue(fakeBilling),
              hapticServiceProvider.overrideWithValue(_NoopHapticService()),
              soundServiceProvider.overrideWithValue(fakeSound),
              screenAwakeServiceProvider.overrideWithValue(fakeScreenAwake),
              screenOrientationServiceProvider.overrideWithValue(
                _NoopScreenOrientationService(),
              ),
            ],
            child: const CatculadorApp(),
          ),
        );
        await tester.pumpAndSettle();

        final container = ProviderScope.containerOf(
          tester.element(find.byType(CatculadorApp)),
        );
        expect(container.read(settingsControllerProvider).isPro, isFalse);

        // 1. Historial gratuito: ilimitado y con búsqueda activa (sin candado Pro).
        await tester.tap(find.byKey(const ValueKey('open_history_button')));
        await tester.pumpAndSettle();
        expect(
          find.byKey(const ValueKey('history_search_field')),
          findsOneWidget,
        );
        expect(
          find.byKey(const ValueKey('history_pro_search_gate')),
          findsNothing,
        );
        expect(
          find.byKey(const ValueKey('history_free_limit_banner')),
          findsNothing,
        );
        await tester.scrollUntilVisible(
          find.text('1+1'),
          250,
          scrollable: find.byType(Scrollable).last,
        );
        expect(find.text('1+1'), findsOneWidget);
        await tester.tap(find.byType(BackButton));
        await tester.pumpAndSettle();

        // 2. Mascota y Color: solo Gato negro es gratis; Blanco y Naranja muestran vista previa en vivo antes de abrir Pro.
        await tester.tap(find.byKey(const ValueKey('open_settings_button')));
        await tester.pumpAndSettle();
        await tester.tap(find.byKey(const ValueKey('settings_nav_cat')));
        await tester.pumpAndSettle();

        expect(
          container.read(settingsControllerProvider).catAppearance,
          CatAppearance.blackCat,
        );

        await tester.tap(find.byKey(const ValueKey('cat_color_whiteCat')));
        await tester.pumpAndSettle();
        expect(
          find.byKey(const ValueKey('cat_pro_preview_banner')),
          findsOneWidget,
        );
        expect(find.text('Vista previa: Gato blanco'), findsAtLeastNWidgets(1));
        expect(
          container.read(settingsControllerProvider).catAppearance,
          CatAppearance.blackCat,
        );

        await tester.tap(find.byKey(const ValueKey('cat_color_orangeCat')));
        await tester.pumpAndSettle();
        expect(
          find.text('Vista previa: Gato naranja'),
          findsAtLeastNWidgets(1),
        );
        expect(
          container.read(settingsControllerProvider).catAppearance,
          CatAppearance.blackCat,
        );

        final unlockCatBtn = find.byKey(
          const ValueKey('cat_pro_preview_unlock_button'),
        );
        await tester.ensureVisible(unlockCatBtn);
        await tester.pumpAndSettle();
        await tester.tap(unlockCatBtn);
        await tester.pumpAndSettle();
        expect(find.byType(ProUpgradeScreen), findsOneWidget);
        await tester.tap(find.byType(BackButton));
        await tester.pumpAndSettle();

        // Control de estados bloqueado en gratis -> abre Pro.
        final toggleAll = find.byKey(const ValueKey('cat_moods_toggle_all'));
        await tester.scrollUntilVisible(
          toggleAll,
          200,
          scrollable: find.byType(Scrollable).last,
        );
        await tester.ensureVisible(toggleAll);
        await tester.pumpAndSettle();
        await tester.tap(toggleAll);
        await tester.pumpAndSettle();
        expect(find.byType(ProUpgradeScreen), findsOneWidget);
        await tester.tap(find.byType(BackButton));
        await tester.pumpAndSettle();
        await tester.tap(find.byType(BackButton));
        await tester.pumpAndSettle();

        // 3. Sonido y Vibración: Clásico gratis, Mecánico reproduce muestra en vivo y muestra banner Pro.
        await tester.tap(find.byKey(const ValueKey('settings_nav_audio')));
        await tester.pumpAndSettle();
        await tester.tap(
          find.byKey(const ValueKey('key_sound_style_mechanical')),
        );
        await tester.pumpAndSettle();
        expect(fakeSound.played, contains(CatSoundEffect.keyTapMechanical));
        expect(
          find.byKey(const ValueKey('sound_pro_preview_banner')),
          findsOneWidget,
        );
        expect(
          container.read(settingsControllerProvider).effectiveKeySoundStyle,
          KeySoundStyle.classic,
        );
        final unlockSoundBtn = find.byKey(
          const ValueKey('sound_pro_preview_unlock_button'),
        );
        await tester.ensureVisible(unlockSoundBtn);
        await tester.pumpAndSettle();
        await tester.tap(unlockSoundBtn);
        await tester.pumpAndSettle();
        expect(find.byType(ProUpgradeScreen), findsOneWidget);
        await tester.tap(find.byType(BackButton));
        await tester.pumpAndSettle();
        await tester.tap(find.byType(BackButton));
        await tester.pumpAndSettle();

        // 4. Cálculo y Formato: dotComma actualiza muestra en vivo y ofrece desbloquear en Pro.
        await tester.tap(
          find.byKey(const ValueKey('settings_nav_calculation')),
        );
        await tester.pumpAndSettle();
        final dotComma = find.byKey(const ValueKey('grouping_style_dotComma'));
        await tester.ensureVisible(dotComma);
        await tester.pumpAndSettle();
        await tester.tap(dotComma);
        await tester.pumpAndSettle();
        expect(find.text('1.234.567,89'), findsOneWidget);
        expect(
          find.byKey(const ValueKey('format_pro_preview_banner')),
          findsOneWidget,
        );
        expect(
          container
              .read(settingsControllerProvider)
              .effectiveNumberGroupingStyle,
          NumberGroupingStyle.commaDot,
        );
        final unlockFormatBtn = find.byKey(
          const ValueKey('format_pro_preview_unlock_button'),
        );
        await tester.ensureVisible(unlockFormatBtn);
        await tester.pumpAndSettle();
        await tester.tap(unlockFormatBtn);
        await tester.pumpAndSettle();
        expect(find.byType(ProUpgradeScreen), findsOneWidget);
        await tester.tap(find.byType(BackButton));
        await tester.pumpAndSettle();
        await tester.tap(find.byType(BackButton));
        await tester.pumpAndSettle();

        // 5. Apariencia y Pantalla: Mantener pantalla encendida bloqueado -> abre Pro y compra.
        await tester.tap(find.byKey(const ValueKey('settings_nav_appearance')));
        await tester.pumpAndSettle();
        final keepAwake = find.byKey(
          const ValueKey('settings_keep_screen_on_switch'),
        );
        await tester.scrollUntilVisible(
          keepAwake,
          200,
          scrollable: find.byType(Scrollable).last,
        );
        await tester.ensureVisible(keepAwake);
        await tester.pumpAndSettle();
        await tester.tap(keepAwake);
        await tester.pumpAndSettle();
        expect(find.byType(ProUpgradeScreen), findsOneWidget);
        expect(
          container.read(settingsControllerProvider).effectiveKeepScreenOn,
          isFalse,
        );

        // Ejecutar compra única desde ProUpgradeScreen.
        final buyButton = find.byKey(const ValueKey('pro_buy_button'));
        await tester.scrollUntilVisible(
          buyButton,
          200,
          scrollable: find.byType(Scrollable).last,
        );
        await tester.ensureVisible(buyButton);
        await tester.pumpAndSettle();
        await tester.tap(buyButton);
        await tester.pumpAndSettle();

        expect(fakeBilling.buyCalled, isTrue);
        expect(container.read(settingsControllerProvider).isPro, isTrue);
        final activeBanner = find.text('¡Catculadora Pro activo!');
        await tester.scrollUntilVisible(
          activeBanner,
          -220,
          scrollable: find.byType(Scrollable).last,
        );
        expect(activeBanner, findsOneWidget);

        // Volver a Apariencia y activar Mantener pantalla encendida (ya desbloqueado).
        await tester.tap(find.byType(BackButton));
        await tester.pumpAndSettle();
        await tester.ensureVisible(keepAwake);
        await tester.pumpAndSettle();
        await tester.tap(keepAwake);
        await tester.pumpAndSettle();
        expect(
          container.read(settingsControllerProvider).effectiveKeepScreenOn,
          isTrue,
        );
        expect(fakeScreenAwake.calls.last, isTrue);

        // Probar cambio de sonido de teclas (ya desbloqueado) + vista previa.
        await tester.tap(find.byType(BackButton));
        await tester.pumpAndSettle();
        await tester.tap(find.byKey(const ValueKey('settings_nav_audio')));
        await tester.pumpAndSettle();
        await tester.tap(
          find.byKey(const ValueKey('key_sound_style_mechanical')),
        );
        await tester.pumpAndSettle();
        expect(
          container.read(settingsControllerProvider).effectiveKeySoundStyle,
          KeySoundStyle.mechanical,
        );
        expect(fakeSound.played, contains(CatSoundEffect.keyTapMechanical));

        expect(tester.takeException(), isNull);
      },
    );

    testWidgets(
      'restaura compras correctamente y ProUpgradeScreen no tiene overflow en 360x640 con TextScaler 1.5x',
      (tester) async {
        addTearDown(tester.view.reset);
        tester.view.devicePixelRatio = 1.0;
        tester.view.physicalSize = const Size(360, 640);

        final settingsRepo = InMemorySettingsRepository(
          initial: const AppSettings(
            languagePreference: AppLanguagePreference.es,
            onboardingCompleted: true,
            featureTourCompleted: true,
          ),
        );
        final fakeBilling = _FakeProBillingService(hasOwnedPurchase: true);

        await tester.pumpWidget(
          ProviderScope(
            overrides: [
              settingsRepositoryProvider.overrideWithValue(settingsRepo),
              proBillingServiceProvider.overrideWithValue(fakeBilling),
              hapticServiceProvider.overrideWithValue(_NoopHapticService()),
              soundServiceProvider.overrideWithValue(_RecordingSoundService()),
              screenAwakeServiceProvider.overrideWithValue(
                _FakeScreenAwakeService(),
              ),
              screenOrientationServiceProvider.overrideWithValue(
                _NoopScreenOrientationService(),
              ),
            ],
            child: MaterialApp(
              theme: AppTheme.light(useGoogleFonts: false),
              builder: (context, child) => MediaQuery(
                data: MediaQuery.of(
                  context,
                ).copyWith(textScaler: const TextScaler.linear(1.5)),
                child: child!,
              ),
              home: const ProUpgradeScreen(
                highlightedFeature: ProFeature.keySoundStyles,
              ),
            ),
          ),
        );
        await tester.pumpAndSettle();

        final restoreButton = find.byKey(const ValueKey('pro_restore_button'));
        await tester.scrollUntilVisible(
          restoreButton,
          220,
          scrollable: find.byType(Scrollable).first,
        );
        await tester.tap(restoreButton);
        await tester.pumpAndSettle();

        expect(fakeBilling.restoreCalled, isTrue);
        expect(settingsRepo.load().isPro, isTrue);
        expect(tester.takeException(), isNull);
      },
    );

    test(
      'debugForcePro habilita Pro en debug sin contaminar SharedPreferences',
      () async {
        SharedPreferences.setMockInitialValues(<String, Object>{});
        final prefs = await SharedPreferences.getInstance();

        final debugRepo = SharedPreferencesSettingsRepository(
          prefs,
          debugForcePro: true,
        );
        final loadedPro = debugRepo.load();
        expect(loadedPro.isPro, isTrue);

        // Guardar cambios mientras DEBUG_PRO está activo no debe fijar isPro en disco.
        await debugRepo.save(
          loadedPro.copyWith(catAppearance: CatAppearance.orangeCat),
        );

        final normalRepo = SharedPreferencesSettingsRepository(prefs);
        final loadedNormal = normalRepo.load();
        expect(loadedNormal.isPro, isFalse);
        expect(loadedNormal.catAppearance, CatAppearance.blackCat);
      },
    );

    testWidgets(
      'CalculatorHeader muestra marca bicolor Cat+culadora, insignia PRO solo en Pro y estilo sobrio en Modo Profesional',
      (tester) async {
        addTearDown(tester.view.reset);
        tester.view.devicePixelRatio = 1.0;
        tester.view.physicalSize = const Size(360, 640);

        final settingsRepo = InMemorySettingsRepository(
          initial: const AppSettings(
            languagePreference: AppLanguagePreference.es,
            onboardingCompleted: true,
            featureTourCompleted: true,
          ),
        );

        await tester.pumpWidget(
          ProviderScope(
            overrides: [
              settingsRepositoryProvider.overrideWithValue(settingsRepo),
              historyRepositoryProvider.overrideWithValue(
                InMemoryHistoryRepository(),
              ),
              proBillingServiceProvider.overrideWithValue(
                _FakeProBillingService(),
              ),
              hapticServiceProvider.overrideWithValue(_NoopHapticService()),
              soundServiceProvider.overrideWithValue(_RecordingSoundService()),
              screenAwakeServiceProvider.overrideWithValue(
                _FakeScreenAwakeService(),
              ),
              screenOrientationServiceProvider.overrideWithValue(
                _NoopScreenOrientationService(),
              ),
            ],
            child: const CatculadorApp(),
          ),
        );
        await tester.pumpAndSettle();

        final container = ProviderScope.containerOf(
          tester.element(find.byType(CatculadorApp)),
        );

        // Gratis + normal: sin insignia PRO y con prefijo "Cat" en color primario.
        expect(find.byKey(const ValueKey('header_pro_badge')), findsNothing);
        final freeTitle = tester.widget<Text>(
          find.byKey(const ValueKey('header_brand_title')),
        );
        final freeSpans = freeTitle.textSpan! as TextSpan;
        expect(freeSpans.children, hasLength(2));
        expect((freeSpans.children![0] as TextSpan).text, 'Cat');
        expect((freeSpans.children![1] as TextSpan).text, 'culadora');
        expect(
          (freeSpans.children![0] as TextSpan).style?.color,
          Theme.of(
            tester.element(find.byKey(const ValueKey('header_brand_title'))),
          ).colorScheme.primary,
        );

        // Activar Pro -> aparece insignia PRO junto al título.
        container
            .read(settingsControllerProvider.notifier)
            .setProUnlocked(true);
        await tester.pumpAndSettle();
        expect(find.byKey(const ValueKey('header_pro_badge')), findsOneWidget);

        // Modo Profesional -> título monocromo sobrio conservando insignia PRO.
        container
            .read(settingsControllerProvider.notifier)
            .setProfessionalMode(true);
        await tester.pumpAndSettle();
        final proModeTitle = tester.widget<Text>(
          find.byKey(const ValueKey('header_brand_title')),
        );
        expect(proModeTitle.data, 'Catculadora');
        expect(proModeTitle.textSpan, isNull);
        expect(find.byKey(const ValueKey('header_pro_badge')), findsOneWidget);
        expect(tester.takeException(), isNull);
      },
    );
  });
}
