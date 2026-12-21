import 'dart:async';
import 'dart:convert';

import 'package:catculador/features/pro/data/play_entitlement.dart';
import 'package:catculador/features/pro/pro.dart';
import 'package:catculador/features/settings/data/settings_repository_impl.dart';
import 'package:catculador/features/settings/domain/entities/app_settings.dart';
import 'package:catculador/features/settings/presentation/providers/settings_providers.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:in_app_purchase/in_app_purchase.dart';
import 'package:in_app_purchase_android/billing_client_wrappers.dart'
    show BillingResponse;

final class _FakeInAppPurchase implements InAppPurchase {
  final StreamController<List<PurchaseDetails>> purchaseController =
      StreamController<List<PurchaseDetails>>.broadcast();

  bool available = true;
  bool buyStartsFlow = true;
  int completeCalls = 0;
  int completeFailuresRemaining = 0;
  int restoreCalls = 0;
  List<PurchaseDetails> Function()? onRestore;

  @override
  Stream<List<PurchaseDetails>> get purchaseStream => purchaseController.stream;

  @override
  Future<bool> isAvailable() async => available;

  @override
  Future<ProductDetailsResponse> queryProductDetails(
    Set<String> identifiers,
  ) async {
    return ProductDetailsResponse(
      productDetails: <ProductDetails>[
        ProductDetails(
          id: ProPolicy.productId,
          title: 'Catculadora Pro',
          description: 'Pago único vitalicio',
          price: r'$2.99',
          rawPrice: 2.99,
          currencyCode: 'USD',
        ),
      ],
      notFoundIDs: const <String>[],
    );
  }

  @override
  Future<bool> buyNonConsumable({required PurchaseParam purchaseParam}) async {
    return buyStartsFlow;
  }

  @override
  Future<bool> buyConsumable({
    required PurchaseParam purchaseParam,
    bool autoConsume = true,
  }) async {
    return false;
  }

  @override
  Future<void> completePurchase(PurchaseDetails purchase) async {
    completeCalls++;
    if (completeFailuresRemaining > 0) {
      completeFailuresRemaining--;
      throw StateError('transient_billing_disconnect');
    }
  }

  @override
  Future<void> restorePurchases({String? applicationUserName}) async {
    restoreCalls++;
    final restored = onRestore?.call();
    if (restored != null && restored.isNotEmpty) {
      purchaseController.add(restored);
    }
  }

  @override
  Future<String> countryCode() async => 'MX';

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);

  Future<void> dispose() => purchaseController.close();
}

PurchaseDetails _buildGooglePlayPurchase({
  String productId = ProPolicy.productId,
  String packageName = ProPolicy.androidPackageName,
  String token = 'tok_valid_catculadora_pro_001',
  int purchaseState = 0,
  PurchaseStatus status = PurchaseStatus.purchased,
  bool pendingCompletePurchase = true,
  String? rawLocalDataOverride,
  IAPError? error,
}) {
  final receiptJson =
      rawLocalDataOverride ??
      jsonEncode(<String, Object>{
        'packageName': packageName,
        'productId': productId,
        'purchaseToken': token,
        'purchaseState': purchaseState,
      });
  final details = PurchaseDetails(
    purchaseID: 'GPA.1234-5678-9012-34567',
    productID: productId,
    verificationData: PurchaseVerificationData(
      localVerificationData: receiptJson,
      serverVerificationData: token,
      source: 'google_play',
    ),
    transactionDate: '1735000000000',
    status: status,
  )..pendingCompletePurchase = pendingCompletePurchase;
  if (error != null) {
    details.error = error;
  }
  return details;
}

class _Verifier implements PlayEntitlement {
  String? token;
  PlayDecision answer = PlayDecision.active;
  @override
  Future<void> remember(String value) async {
    token = value;
  }

  @override
  Future<String?> current() async => token;
  @override
  Future<PlayDecision> check(String value) async => answer;
}

void main() {
  test('rechaza campos ausentes y tipos incorrectos', () {
    final valid =
        jsonDecode(
              _buildGooglePlayPurchase().verificationData.localVerificationData,
            )
            as Map<String, dynamic>;
    for (final key in valid.keys) {
      for (final data in [
        Map.of(valid)..remove(key),
        {...valid, key: false},
      ]) {
        expect(
          PlayBillingProService.validatePurchase(
            _buildGooglePlayPurchase(rawLocalDataOverride: jsonEncode(data)),
          ).isValid,
          isFalse,
        );
      }
    }
  });
  test('respuesta de error sin excepción y reintento tras reiniciar', () async {
    final iap = _FakeInAppPurchase()
      ..onRestore = () => [_buildGooglePlayPurchase()];
    addTearDown(iap.dispose);
    for (final code in [BillingResponse.error, BillingResponse.ok]) {
      var attempts = 0;
      final service = PlayBillingProService(
        iap: iap,
        acknowledgeRetryDelay: Duration.zero,
        confirmPurchase: (p) async {
          attempts++;
          return code;
        },
      );
      final event = service.events.first;
      await service.restorePurchases(silent: true);
      expect(
        (await event).type,
        code == BillingResponse.ok
            ? ProPurchaseEventType.unlocked
            : ProPurchaseEventType.error,
      );
      expect(attempts, code == BillingResponse.ok ? 1 : 2);
      await service.dispose();
    }
  });
  test(
    'conserva Pro offline y retira solo una revocación verificada',
    () async {
      final iap = _FakeInAppPurchase()
        ..onRestore = () => [_buildGooglePlayPurchase()];
      final verifier = _Verifier();
      final service = PlayBillingProService(iap: iap, verifier: verifier);
      final container = ProviderContainer(
        overrides: [
          proBillingServiceProvider.overrideWithValue(service),
          settingsRepositoryProvider.overrideWithValue(
            InMemorySettingsRepository(initial: const AppSettings()),
          ),
        ],
      );
      addTearDown(() async {
        container.dispose();
        await service.dispose();
        await iap.dispose();
      });
      final ctrl = container.read(proPurchaseControllerProvider.notifier);
      final granted = service.events.first;
      await ctrl.syncOnLifecycle(force: true);
      await granted;
      expect(container.read(settingsControllerProvider).isPro, isTrue);
      iap
        ..available = false
        ..onRestore = null;
      verifier.answer = PlayDecision.unknown;
      await ctrl.syncOnLifecycle(force: true);
      expect(container.read(settingsControllerProvider).isPro, isTrue);
      verifier.answer = PlayDecision.revoked;
      final revoked = service.events.first;
      await ctrl.syncOnLifecycle(force: true);
      expect((await revoked).type, ProPurchaseEventType.revoked);
      expect(container.read(settingsControllerProvider).isPro, isFalse);
    },
  );
  group('PlayBillingProService: validación offline, acknowledge y restauración', () {
    test(
      'valida recibo de Google Play, confirma completePurchase antes de desbloquear y reintenta fallos transitorios',
      () async {
        final fakeIap = _FakeInAppPurchase()..completeFailuresRemaining = 1;
        final service = PlayBillingProService(
          iap: fakeIap,
          restoreSettleDuration: const Duration(milliseconds: 20),
          acknowledgeRetryDelay: Duration.zero,
        );
        addTearDown(() async {
          await service.dispose();
          await fakeIap.dispose();
        });

        final events = <ProPurchaseEvent>[];
        final sub = service.events.listen(events.add);
        addTearDown(sub.cancel);

        await service.initialize();
        fakeIap.purchaseController.add(<PurchaseDetails>[
          _buildGooglePlayPurchase(),
        ]);
        await Future<void>.delayed(const Duration(milliseconds: 30));

        expect(fakeIap.completeCalls, 2);
        expect(events.map((e) => e.type), <ProPurchaseEventType>[
          ProPurchaseEventType.unlocked,
        ]);
      },
    );

    test(
      'NO desbloquea si completePurchase falla de forma persistente (evita reembolso automático a los 3 días)',
      () async {
        final fakeIap = _FakeInAppPurchase()..completeFailuresRemaining = 5;
        final service = PlayBillingProService(
          iap: fakeIap,
          restoreSettleDuration: const Duration(milliseconds: 20),
          acknowledgeRetryDelay: Duration.zero,
        );
        addTearDown(() async {
          await service.dispose();
          await fakeIap.dispose();
        });

        final events = <ProPurchaseEvent>[];
        final sub = service.events.listen(events.add);
        addTearDown(sub.cancel);

        await service.initialize();
        fakeIap.purchaseController.add(<PurchaseDetails>[
          _buildGooglePlayPurchase(),
        ]);
        await Future<void>.delayed(const Duration(milliseconds: 30));

        expect(fakeIap.completeCalls, 2);
        expect(events.map((e) => e.type), <ProPurchaseEventType>[
          ProPurchaseEventType.error,
        ]);
        expect(events.single.detail, 'acknowledge_failed');
      },
    );

    test(
      'rechaza recibos manipulados, de otro paquete, JSON corrupto o purchaseState != 0 sin hacer acknowledge',
      () async {
        final fakeIap = _FakeInAppPurchase();
        final service = PlayBillingProService(
          iap: fakeIap,
          restoreSettleDuration: const Duration(milliseconds: 20),
          acknowledgeRetryDelay: Duration.zero,
        );
        addTearDown(() async {
          await service.dispose();
          await fakeIap.dispose();
        });

        final events = <ProPurchaseEvent>[];
        final sub = service.events.listen(events.add);
        addTearDown(sub.cancel);

        await service.initialize();
        fakeIap.purchaseController.add(<PurchaseDetails>[
          // Otro packageName
          _buildGooglePlayPurchase(packageName: 'com.fake.pirate.app'),
          // purchaseState = 2 (PENDING disfrazado de purchased)
          _buildGooglePlayPurchase(purchaseState: 2),
          // JSON corrupto
          _buildGooglePlayPurchase(rawLocalDataOverride: 'not-json'),
          // Token vacío
          _buildGooglePlayPurchase(token: ''),
        ]);
        await Future<void>.delayed(const Duration(milliseconds: 30));

        expect(fakeIap.completeCalls, 0);
        expect(events, hasLength(4));
        expect(
          events.map((e) => e.type),
          everyElement(ProPurchaseEventType.verificationFailed),
        );
      },
    );

    test(
      'restauración manual sin compras emite nothingToRestore; restauración silenciosa no molesta ni falla offline',
      () async {
        final fakeIap = _FakeInAppPurchase();
        final service = PlayBillingProService(
          iap: fakeIap,
          restoreSettleDuration: const Duration(milliseconds: 20),
          acknowledgeRetryDelay: Duration.zero,
        );
        addTearDown(() async {
          await service.dispose();
          await fakeIap.dispose();
        });

        final events = <ProPurchaseEvent>[];
        final sub = service.events.listen(events.add);
        addTearDown(sub.cancel);

        // 1. Restauración manual vacía -> feedback explícito nothingToRestore.
        await service.restorePurchases();
        expect(events.map((e) => e.type), <ProPurchaseEventType>[
          ProPurchaseEventType.nothingToRestore,
        ]);

        // 2. Restauración silenciosa con tienda offline -> cero eventos.
        events.clear();
        fakeIap.available = false;
        await service.restorePurchases(silent: true);
        expect(events, isEmpty);
      },
    );

    test(
      'auto-restaura cuando Google Play reporta itemAlreadyOwned y maneja pending -> purchased sin bloquear botones',
      () async {
        final fakeIap = _FakeInAppPurchase();
        fakeIap.onRestore = () => <PurchaseDetails>[
          _buildGooglePlayPurchase(
            status: PurchaseStatus.restored,
            pendingCompletePurchase: false,
          ),
        ];

        final service = PlayBillingProService(
          iap: fakeIap,
          restoreSettleDuration: const Duration(milliseconds: 20),
          acknowledgeRetryDelay: Duration.zero,
        );
        final settingsRepo = InMemorySettingsRepository(
          initial: const AppSettings(),
        );
        final container = ProviderContainer(
          overrides: [
            settingsRepositoryProvider.overrideWithValue(settingsRepo),
            proBillingServiceProvider.overrideWithValue(service),
          ],
        );
        addTearDown(() async {
          container.dispose();
          await fakeIap.dispose();
        });

        final controller = container.read(
          proPurchaseControllerProvider.notifier,
        );
        await controller.syncOnLifecycle(force: true);
        await Future<void>.delayed(const Duration(milliseconds: 20));
        expect(container.read(settingsControllerProvider).isPro, isTrue);

        // Reiniciar a no-Pro para probar flujo pending + itemAlreadyOwned.
        container
            .read(settingsControllerProvider.notifier)
            .setProUnlocked(false);

        fakeIap.purchaseController.add(<PurchaseDetails>[
          _buildGooglePlayPurchase(
            status: PurchaseStatus.pending,
            pendingCompletePurchase: false,
          ),
        ]);
        await Future<void>.delayed(const Duration(milliseconds: 20));
        final pendingState = container.read(proPurchaseControllerProvider);
        expect(pendingState.lastEvent?.type, ProPurchaseEventType.pending);
        // No bloquea los botones mientras el pago está pendiente en Play Store.
        expect(pendingState.isBusy, isFalse);
        expect(container.read(settingsControllerProvider).isPro, isFalse);

        // Error itemAlreadyOwned -> dispara restorePurchases automáticamente y desbloquea.
        fakeIap.purchaseController.add(<PurchaseDetails>[
          _buildGooglePlayPurchase(
            status: PurchaseStatus.error,
            pendingCompletePurchase: false,
            error: IAPError(
              source: 'google_play',
              code: 'purchase_error',
              message: 'BillingResponse.itemAlreadyOwned',
            ),
          ),
        ]);
        await Future<void>.delayed(const Duration(milliseconds: 40));

        expect(container.read(settingsControllerProvider).isPro, isTrue);
        expect(
          container.read(proPurchaseControllerProvider).lastEvent?.type,
          ProPurchaseEventType.unlocked,
        );
      },
    );
  });
}
