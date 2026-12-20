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
    this.productInfo = const ProProductInfo(
      productId: ProPolicy.productId,
      storeAvailable: false,
    ),
    this.lastEvent,
  });

  final bool isLoadingProduct;
  final bool isBusy;
  final ProProductInfo productInfo;
  final ProPurchaseEvent? lastEvent;

  ProPurchaseState copyWith({
    bool? isLoadingProduct,
    bool? isBusy,
    ProProductInfo? productInfo,
    ProPurchaseEvent? lastEvent,
    bool clearLastEvent = false,
  }) {
    return ProPurchaseState(
      isLoadingProduct: isLoadingProduct ?? this.isLoadingProduct,
      isBusy: isBusy ?? this.isBusy,
      productInfo: productInfo ?? this.productInfo,
      lastEvent: clearLastEvent ? null : (lastEvent ?? this.lastEvent),
    );
  }
}

final class ProPurchaseController extends Notifier<ProPurchaseState> {
  StreamSubscription<ProPurchaseEvent>? _subscription;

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

  Future<void> loadProduct() async {
    state = state.copyWith(isLoadingProduct: true, clearLastEvent: true);
    final info = await ref.read(proBillingServiceProvider).loadProduct();
    state = state.copyWith(isLoadingProduct: false, productInfo: info);
  }

  Future<void> purchasePro() async {
    if (state.isBusy) return;
    state = state.copyWith(isBusy: true, clearLastEvent: true);
    final started = await ref.read(proBillingServiceProvider).buyPro();
    if (!started) {
      state = state.copyWith(isBusy: false);
    }
  }

  Future<void> restorePurchases() async {
    if (state.isBusy) return;
    state = state.copyWith(isBusy: true, clearLastEvent: true);
    await ref.read(proBillingServiceProvider).restorePurchases();
    if (state.isBusy) {
      state = state.copyWith(isBusy: false);
    }
  }

  void _handleEvent(ProPurchaseEvent event) {
    if (event.type == ProPurchaseEventType.unlocked) {
      ref.read(settingsControllerProvider.notifier).setProUnlocked(true);
    }
    state = state.copyWith(
      isBusy: event.type == ProPurchaseEventType.pending,
      lastEvent: event,
    );
  }
}

final proPurchaseControllerProvider =
    NotifierProvider<ProPurchaseController, ProPurchaseState>(
      ProPurchaseController.new,
    );
