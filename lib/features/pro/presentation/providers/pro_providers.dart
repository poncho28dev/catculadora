import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../settings/presentation/providers/settings_providers.dart';
import '../../data/pro_billing_service.dart';
import '../../domain/pro_policy.dart';

final proBillingServiceProvider = Provider<ProBillingService>((ref) {
  final service = PlayBillingProService();
  ref.onDispose(() {
    unawaited(service.dispose());
  });
  return service;
});

final class ProPurchaseState {
  const ProPurchaseState({
    this.isLoadingProduct = false,
    this.isBusy = false,
    this.isRestoring = false,
    this.productInfo = const ProProductInfo(
      productId: ProPolicy.productId,
      storeAvailable: false,
    ),
    this.lastEvent,
  });

  final bool isLoadingProduct;
  final bool isBusy;
  final bool isRestoring;
  final ProProductInfo productInfo;
  final ProPurchaseEvent? lastEvent;

  ProPurchaseState copyWith({
    bool? isLoadingProduct,
    bool? isBusy,
    bool? isRestoring,
    ProProductInfo? productInfo,
    ProPurchaseEvent? lastEvent,
    bool clearLastEvent = false,
  }) {
    return ProPurchaseState(
      isLoadingProduct: isLoadingProduct ?? this.isLoadingProduct,
      isBusy: isBusy ?? this.isBusy,
      isRestoring: isRestoring ?? this.isRestoring,
      productInfo: productInfo ?? this.productInfo,
      lastEvent: clearLastEvent ? null : (lastEvent ?? this.lastEvent),
    );
  }
}

final class ProPurchaseController extends Notifier<ProPurchaseState> {
  static const Duration _lifecycleSyncCooldown = Duration(seconds: 15);

  StreamSubscription<ProPurchaseEvent>? _subscription;
  DateTime? _lastLifecycleSyncAt;

  @override
  ProPurchaseState build() {
    final service = ref.watch(proBillingServiceProvider);
    unawaited(_subscription?.cancel());
    _subscription = service.events.listen(_handleEvent);
    ref.onDispose(() {
      unawaited(_subscription?.cancel());
      _subscription = null;
    });
    return const ProPurchaseState();
  }

  /// Inicializa el listener de Play Billing al arranque y sincroniza compras
  /// pendientes o reinstaladas de forma silenciosa (100 % segura sin red).
  Future<void> syncOnLifecycle({bool force = false}) async {
    final service = ref.read(proBillingServiceProvider);
    await service.initialize();

    final now = DateTime.now();
    if (!force &&
        _lastLifecycleSyncAt != null &&
        now.difference(_lastLifecycleSyncAt!) < _lifecycleSyncCooldown) {
      return;
    }
    _lastLifecycleSyncAt = now;

    // Play vuelve a entregar compras sin confirmar tras reiniciar.
    await service.restorePurchases(silent: true);
  }

  Future<void> loadProduct() async {
    final preservePending =
        state.lastEvent?.type == ProPurchaseEventType.pending;
    state = state.copyWith(
      isLoadingProduct: true,
      clearLastEvent: !preservePending,
    );
    final info = await ref.read(proBillingServiceProvider).loadProduct();
    state = state.copyWith(isLoadingProduct: false, productInfo: info);
  }

  Future<void> purchasePro() async {
    if (state.isBusy) return;
    state = state.copyWith(
      isBusy: true,
      isRestoring: false,
      clearLastEvent: true,
    );
    final started = await ref.read(proBillingServiceProvider).buyPro();
    if (!started && state.isBusy) {
      state = state.copyWith(isBusy: false, isRestoring: false);
    }
  }

  Future<void> restorePurchases() async {
    if (state.isBusy) return;
    state = state.copyWith(
      isBusy: true,
      isRestoring: true,
      clearLastEvent: true,
    );
    await ref.read(proBillingServiceProvider).restorePurchases();
    if (state.isBusy || state.isRestoring) {
      state = state.copyWith(isBusy: false, isRestoring: false);
    }
  }

  void _handleEvent(ProPurchaseEvent event) {
    final wasAlreadyPro = ref.read(settingsControllerProvider).isPro;
    if (event.type == ProPurchaseEventType.unlocked) {
      ref.read(settingsControllerProvider.notifier).setProUnlocked(true);
      // En sincronizaciones silenciosas (arranque / resumed), no repetir el
      // banner de desbloqueo si el usuario ya tenía Pro activo.
      if (wasAlreadyPro && !state.isBusy) {
        return;
      }
    }
    // Incluso en estado `pending` liberamos `isBusy` para que el usuario no
    // quede bloqueado y pueda volver a comprobar/restaurar tras completar el pago.
    state = state.copyWith(isBusy: false, isRestoring: false, lastEvent: event);
  }
}

final proPurchaseControllerProvider =
    NotifierProvider<ProPurchaseController, ProPurchaseState>(
      ProPurchaseController.new,
    );
