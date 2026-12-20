import 'dart:async';

import 'package:flutter/services.dart';
import 'package:in_app_purchase/in_app_purchase.dart';

import '../domain/pro_policy.dart';

/// Metadatos del producto único **Catculadora Pro** consultados en Google Play.
final class ProProductInfo {
  const ProProductInfo({
    required this.productId,
    required this.storeAvailable,
    this.priceLabel,
  });

  final String productId;
  final bool storeAvailable;
  final String? priceLabel;

  bool get canPurchase => storeAvailable && priceLabel != null;
}

enum ProPurchaseEventType {
  unlocked,
  pending,
  cancelled,
  storeUnavailable,
  productNotFound,
  error,
}

final class ProPurchaseEvent {
  const ProPurchaseEvent(this.type, {this.detail});

  final ProPurchaseEventType type;
  final String? detail;
}

/// Contrato desacoplado de facturación para compra única (Google Play Billing).
abstract interface class ProBillingService {
  Stream<ProPurchaseEvent> get events;
  Future<ProProductInfo> loadProduct();
  Future<bool> buyPro();
  Future<void> restorePurchases();
  Future<void> dispose();
}

/// Implementación real sobre Google Play Billing (`package:in_app_purchase`).
///
/// Gestiona de forma segura el modo offline y entornos sin Play Store (pruebas,
/// emuladores sin Google Play) sin lanzar excepciones hacia la UI.
final class PlayBillingProService implements ProBillingService {
  PlayBillingProService({InAppPurchase? iap}) : _iap = iap;

  final InAppPurchase? _iap;
  final StreamController<ProPurchaseEvent> _eventsController =
      StreamController<ProPurchaseEvent>.broadcast();

  StreamSubscription<List<PurchaseDetails>>? _purchaseSubscription;
  ProductDetails? _cachedProduct;
  bool _initialized = false;

  InAppPurchase get _client => _iap ?? InAppPurchase.instance;

  @override
  Stream<ProPurchaseEvent> get events => _eventsController.stream;

  void _ensurePurchaseStreamListening() {
    if (_initialized) return;
    _initialized = true;
    try {
      _purchaseSubscription = _client.purchaseStream.listen(
        _onPurchaseUpdates,
        onError: (Object error) {
          _emit(ProPurchaseEvent(ProPurchaseEventType.error, detail: '$error'));
        },
      );
    } on MissingPluginException {
      // Silencio seguro en entornos de prueba sin canal nativo de Play Billing.
    } catch (_) {
      // Evita propagar errores de plataforma al iniciar.
    }
  }

  @override
  Future<ProProductInfo> loadProduct() async {
    _ensurePurchaseStreamListening();
    try {
      final available = await _client.isAvailable();
      if (!available) {
        return const ProProductInfo(
          productId: ProPolicy.productId,
          storeAvailable: false,
        );
      }

      final response = await _client.queryProductDetails(<String>{
        ProPolicy.productId,
      });
      if (response.error != null || response.productDetails.isEmpty) {
        return const ProProductInfo(
          productId: ProPolicy.productId,
          storeAvailable: true,
        );
      }

      final details = response.productDetails.first;
      _cachedProduct = details;
      return ProProductInfo(
        productId: details.id,
        storeAvailable: true,
        priceLabel: details.price,
      );
    } on MissingPluginException {
      return const ProProductInfo(
        productId: ProPolicy.productId,
        storeAvailable: false,
      );
    } catch (_) {
      return const ProProductInfo(
        productId: ProPolicy.productId,
        storeAvailable: false,
      );
    }
  }

  @override
  Future<bool> buyPro() async {
    _ensurePurchaseStreamListening();
    try {
      final available = await _client.isAvailable();
      if (!available) {
        _emit(const ProPurchaseEvent(ProPurchaseEventType.storeUnavailable));
        return false;
      }

      var details = _cachedProduct;
      if (details == null) {
        final response = await _client.queryProductDetails(<String>{
          ProPolicy.productId,
        });
        if (response.productDetails.isNotEmpty) {
          details = response.productDetails.first;
          _cachedProduct = details;
        }
      }

      if (details == null) {
        _emit(const ProPurchaseEvent(ProPurchaseEventType.productNotFound));
        return false;
      }

      final param = PurchaseParam(productDetails: details);
      return await _client.buyNonConsumable(purchaseParam: param);
    } on MissingPluginException {
      _emit(const ProPurchaseEvent(ProPurchaseEventType.storeUnavailable));
      return false;
    } catch (error) {
      _emit(ProPurchaseEvent(ProPurchaseEventType.error, detail: '$error'));
      return false;
    }
  }

  @override
  Future<void> restorePurchases() async {
    _ensurePurchaseStreamListening();
    try {
      final available = await _client.isAvailable();
      if (!available) {
        _emit(const ProPurchaseEvent(ProPurchaseEventType.storeUnavailable));
        return;
      }
      await _client.restorePurchases();
    } on MissingPluginException {
      _emit(const ProPurchaseEvent(ProPurchaseEventType.storeUnavailable));
    } catch (error) {
      _emit(ProPurchaseEvent(ProPurchaseEventType.error, detail: '$error'));
    }
  }

  Future<void> _onPurchaseUpdates(List<PurchaseDetails> purchases) async {
    for (final purchase in purchases) {
      if (purchase.productID != ProPolicy.productId) {
        continue;
      }
      switch (purchase.status) {
        case PurchaseStatus.pending:
          _emit(const ProPurchaseEvent(ProPurchaseEventType.pending));
        case PurchaseStatus.purchased:
        case PurchaseStatus.restored:
          _emit(const ProPurchaseEvent(ProPurchaseEventType.unlocked));
        case PurchaseStatus.canceled:
          _emit(const ProPurchaseEvent(ProPurchaseEventType.cancelled));
        case PurchaseStatus.error:
          _emit(
            ProPurchaseEvent(
              ProPurchaseEventType.error,
              detail: purchase.error?.message,
            ),
          );
      }

      if (purchase.pendingCompletePurchase) {
        try {
          await _client.completePurchase(purchase);
        } catch (_) {
          // Google Play reintentará completar si falló de forma transitoria.
        }
      }
    }
  }

  void _emit(ProPurchaseEvent event) {
    if (!_eventsController.isClosed) {
      _eventsController.add(event);
    }
  }

  @override
  Future<void> dispose() async {
    await _purchaseSubscription?.cancel();
    _purchaseSubscription = null;
    await _eventsController.close();
  }
}
