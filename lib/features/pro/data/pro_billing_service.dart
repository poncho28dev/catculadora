import 'dart:async';
import 'dart:convert';

import 'package:flutter/services.dart';
import 'package:in_app_purchase/in_app_purchase.dart';
import 'package:in_app_purchase_android/billing_client_wrappers.dart';
import 'package:in_app_purchase_android/in_app_purchase_android.dart';
import 'package:in_app_purchase_platform_interface/in_app_purchase_platform_interface.dart'
    show InAppPurchasePlatform;

import '../domain/pro_policy.dart';
import 'play_entitlement.dart';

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
  revoked,
  pending,
  cancelled,
  nothingToRestore,
  verificationFailed,
  storeUnavailable,
  productNotFound,
  error,
}

final class ProPurchaseEvent {
  const ProPurchaseEvent(this.type, {this.detail});

  final ProPurchaseEventType type;
  final String? detail;
}

/// Resultado de la validación local (100 % offline) de un recibo de compra.
final class ProPurchaseVerification {
  const ProPurchaseVerification.valid() : isValid = true, reason = null;
  const ProPurchaseVerification.invalid(this.reason) : isValid = false;

  final bool isValid;
  final String? reason;
}

/// Contrato desacoplado de facturación para compra única (Google Play Billing).
abstract interface class ProBillingService {
  Stream<ProPurchaseEvent> get events;
  Future<void> initialize();
  Future<ProProductInfo> loadProduct();
  Future<bool> buyPro();
  Future<void> restorePurchases({bool silent = false});
  Future<void> dispose();
}

/// Implementación real sobre Google Play Billing (`package:in_app_purchase`).
///
/// Diseñada para apps 100 % offline (sin `android.permission.INTERNET`, usando
/// únicamente el canal IPC de Google Play Services):
/// - Inicializa `purchaseStream` desde el arranque para no perder compras
///   diferidas (`pending`) ni restauraciones.
/// - Valida la estructura local del recibo (`productId`, `packageName`,
///   `purchaseToken` y `purchaseState == 0`) antes de desbloquear.
/// - Confirma `completePurchase()` (*acknowledge*) con reintento **antes** de
///   emitir [ProPurchaseEventType.unlocked], evitando reembolsos automáticos a
///   los 3 días en Google Play.
/// - Auto-restaura si Google Play reporta `itemAlreadyOwned`.
/// - Emite [ProPurchaseEventType.nothingToRestore] en restauraciones manuales
///   sin compras previas y guarda silencio en sincronizaciones automáticas.
final class PlayBillingProService implements ProBillingService {
  PlayBillingProService({
    InAppPurchase? iap,
    this.confirmPurchase,
    PlayEntitlement? verifier,
    Duration restoreSettleDuration = const Duration(milliseconds: 1500),
    Duration acknowledgeRetryDelay = const Duration(milliseconds: 300),
  }) : _verifier =
           verifier ??
           (PlayEntitlement.endpoint.isEmpty ? null : PlayEntitlement()),
       _iap = iap,
       _restoreSettleDuration = restoreSettleDuration,
       _acknowledgeRetryDelay = acknowledgeRetryDelay;

  final Future<BillingResponse> Function(PurchaseDetails)? confirmPurchase;
  final PlayEntitlement? _verifier;
  int _generation = 0;
  Future<void> _refreshAccess() async {
    final verifier = _verifier;
    if (verifier == null) return;
    final generation = _generation;
    final token = await verifier.current();
    if (token == null) return;
    if (await verifier.check(token) == PlayDecision.revoked &&
        generation == _generation &&
        await verifier.current() == token &&
        generation == _generation) {
      _emit(const ProPurchaseEvent(ProPurchaseEventType.revoked));
    }
  }

  final InAppPurchase? _iap;
  final Duration _restoreSettleDuration;
  final Duration _acknowledgeRetryDelay;
  final StreamController<ProPurchaseEvent> _eventsController =
      StreamController<ProPurchaseEvent>.broadcast();

  StreamSubscription<List<PurchaseDetails>>? _purchaseSubscription;
  ProductDetails? _cachedProduct;
  Timer? _restoreSettleTimer;
  Completer<void>? _manualRestoreCompleter;
  bool _initialized = false;
  bool _restoreMatchedPro = false;
  bool _autoRestoringFromAlreadyOwned = false;
  bool _disposed = false;

  InAppPurchase get _client => _iap ?? InAppPurchase.instance;

  @override
  Stream<ProPurchaseEvent> get events => _eventsController.stream;

  /// Valida localmente los campos críticos del recibo de compra sin red.
  static ProPurchaseVerification validatePurchase(PurchaseDetails purchase) {
    if (purchase.productID != ProPolicy.productId) {
      return const ProPurchaseVerification.invalid('unexpected_product_id');
    }

    final serverToken = purchase.verificationData.serverVerificationData.trim();
    if (serverToken.isEmpty) {
      return const ProPurchaseVerification.invalid('missing_purchase_token');
    }

    final source = purchase.verificationData.source.trim().toLowerCase();
    final localData = purchase.verificationData.localVerificationData.trim();
    if (source != 'google_play' || localData.isEmpty) {
      return const ProPurchaseVerification.invalid('missing_local_receipt');
    }
    final Object? decoded;
    try {
      decoded = jsonDecode(localData);
    } on FormatException {
      return const ProPurchaseVerification.invalid('malformed_receipt_json');
    }
    if (decoded is! Map<String, dynamic>) {
      return const ProPurchaseVerification.invalid('malformed_receipt_json');
    }
    if (decoded['packageName'] != ProPolicy.androidPackageName) {
      return const ProPurchaseVerification.invalid('package_name_mismatch');
    }
    final ids = decoded['productIds'];
    if ((!decoded.containsKey('productId') &&
            !decoded.containsKey('productIds')) ||
        (decoded.containsKey('productId') &&
            decoded['productId'] != ProPolicy.productId) ||
        (decoded.containsKey('productIds') &&
            (ids is! List ||
                ids.length != 1 ||
                ids.single != ProPolicy.productId))) {
      return const ProPurchaseVerification.invalid('receipt_product_mismatch');
    }
    if (decoded['purchaseToken'] != serverToken) {
      return const ProPurchaseVerification.invalid('purchase_token_mismatch');
    }
    if (decoded['purchaseState'] is! int ||
        decoded['purchaseState'] != 0 ||
        (purchase.status != PurchaseStatus.purchased &&
            purchase.status != PurchaseStatus.restored) ||
        (purchase is GooglePlayPurchaseDetails &&
            purchase.billingClientPurchase.purchaseState !=
                PurchaseStateWrapper.purchased)) {
      return const ProPurchaseVerification.invalid(
        'purchase_not_completed_state',
      );
    }
    return const ProPurchaseVerification.valid();
  }

  @override
  Future<void> initialize() async {
    _ensurePurchaseStreamListening();
  }

  void _ensurePurchaseStreamListening() {
    if (_initialized || _disposed) return;
    _initialized = true;
    try {
      _purchaseSubscription = _client.purchaseStream.listen(
        (purchases) {
          unawaited(
            _onPurchaseUpdates(purchases).catchError((Object error) {
              _completeManualRestore(matched: true);
              _emit(const ProPurchaseEvent(ProPurchaseEventType.error));
            }),
          );
        },
        onError: (Object error) {
          _completeManualRestore(matched: true);
          _emit(ProPurchaseEvent(ProPurchaseEventType.error, detail: '$error'));
        },
      );
    } on MissingPluginException {
      // Silencio seguro en entornos de prueba sin canal nativo de Play Billing.
    } on UnsupportedError {
      // Silencio seguro en plataformas de escritorio sin implementación IAP.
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
    } on UnsupportedError {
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
      final started = await _client.buyNonConsumable(purchaseParam: param);
      if (!started) {
        _emit(
          const ProPurchaseEvent(
            ProPurchaseEventType.error,
            detail: 'billing_flow_not_started',
          ),
        );
      }
      return started;
    } on MissingPluginException {
      _emit(const ProPurchaseEvent(ProPurchaseEventType.storeUnavailable));
      return false;
    } on UnsupportedError {
      _emit(const ProPurchaseEvent(ProPurchaseEventType.storeUnavailable));
      return false;
    } catch (error) {
      if (_isItemAlreadyOwnedText('$error')) {
        await restorePurchases();
        return true;
      }
      _emit(ProPurchaseEvent(ProPurchaseEventType.error, detail: '$error'));
      return false;
    }
  }

  @override
  Future<void> restorePurchases({bool silent = false}) async {
    _ensurePurchaseStreamListening();
    try {
      if (silent) await _refreshAccess();
      final available = await _client.isAvailable();
      if (!available) {
        if (!silent) {
          _emit(const ProPurchaseEvent(ProPurchaseEventType.storeUnavailable));
        }
        return;
      }

      if (silent) {
        await _client.restorePurchases();
        return;
      }

      _cancelRestoreTimer();
      _restoreMatchedPro = false;
      final completer = Completer<void>();
      _manualRestoreCompleter = completer;

      await _client.restorePurchases();

      if (!_restoreMatchedPro && !_disposed && !completer.isCompleted) {
        _restoreSettleTimer = Timer(_restoreSettleDuration, () {
          if (!_restoreMatchedPro && !_disposed) {
            _emit(
              const ProPurchaseEvent(ProPurchaseEventType.nothingToRestore),
            );
          }
          _completeManualRestore(matched: false);
        });
      }

      await completer.future;
    } on MissingPluginException {
      _completeManualRestore(matched: false);
      if (!silent) {
        _emit(const ProPurchaseEvent(ProPurchaseEventType.storeUnavailable));
      }
    } on UnsupportedError {
      _completeManualRestore(matched: false);
      if (!silent) {
        _emit(const ProPurchaseEvent(ProPurchaseEventType.storeUnavailable));
      }
    } catch (error) {
      _completeManualRestore(matched: false);
      if (!silent) {
        _emit(ProPurchaseEvent(ProPurchaseEventType.error, detail: '$error'));
      }
    }
  }

  Future<void> _onPurchaseUpdates(List<PurchaseDetails> purchases) async {
    for (final purchase in purchases) {
      if (purchase.productID != ProPolicy.productId) {
        continue;
      }

      _completeManualRestore(matched: true);

      switch (purchase.status) {
        case PurchaseStatus.pending:
          _emit(const ProPurchaseEvent(ProPurchaseEventType.pending));

        case PurchaseStatus.purchased:
        case PurchaseStatus.restored:
          final verification = validatePurchase(purchase);
          if (!verification.isValid) {
            _emit(
              ProPurchaseEvent(
                ProPurchaseEventType.verificationFailed,
                detail: verification.reason,
              ),
            );
            continue;
          }

          final verifier = _verifier;
          final token = purchase.verificationData.serverVerificationData;
          if (verifier != null) {
            final decision = await verifier.check(token);
            if (decision != PlayDecision.active) {
              if (decision == PlayDecision.revoked &&
                  await verifier.current() == token) {
                _emit(const ProPurchaseEvent(ProPurchaseEventType.revoked));
              } else {
                _emit(
                  const ProPurchaseEvent(
                    ProPurchaseEventType.verificationFailed,
                  ),
                );
              }
              continue;
            }
          }
          if (purchase.pendingCompletePurchase) {
            final acknowledged = await _acknowledgeWithRetry(purchase);
            if (!acknowledged) {
              _emit(
                const ProPurchaseEvent(
                  ProPurchaseEventType.error,
                  detail: 'acknowledge_failed',
                ),
              );
              continue;
            }
          }

          _generation++;
          await verifier?.remember(token);
          _emit(const ProPurchaseEvent(ProPurchaseEventType.unlocked));

        case PurchaseStatus.canceled:
          _emit(const ProPurchaseEvent(ProPurchaseEventType.cancelled));

        case PurchaseStatus.error:
          if (_isItemAlreadyOwnedError(purchase.error) &&
              !_autoRestoringFromAlreadyOwned) {
            _autoRestoringFromAlreadyOwned = true;
            try {
              await restorePurchases();
            } finally {
              _autoRestoringFromAlreadyOwned = false;
            }
            continue;
          }
          _emit(
            ProPurchaseEvent(
              ProPurchaseEventType.error,
              detail: purchase.error?.message,
            ),
          );
      }
    }
  }

  Future<bool> _acknowledgeWithRetry(PurchaseDetails purchase) async {
    for (var attempt = 0; attempt < 2; attempt++) {
      try {
        final confirm = confirmPurchase;
        if (confirm != null) {
          if (await confirm(purchase) == BillingResponse.ok) return true;
        } else if (purchase is GooglePlayPurchaseDetails) {
          final platform = InAppPurchasePlatform.instance;
          if (platform is! InAppPurchaseAndroidPlatform) return false;
          final result = await platform.completePurchase(purchase);
          if (result.responseCode == BillingResponse.ok) return true;
        } else if (_iap != null) {
          await _client.completePurchase(purchase);
          return true;
        } else {
          return false;
        }
      } catch (_) {
        // También reintentamos errores de transporte.
      }
      if (attempt == 0 && !_disposed) {
        await Future<void>.delayed(_acknowledgeRetryDelay);
      }
    }
    return false;
  }

  bool _isItemAlreadyOwnedError(IAPError? error) {
    if (error == null) return false;
    return _isItemAlreadyOwnedText(
      '${error.code} ${error.message} ${error.details}',
    );
  }

  bool _isItemAlreadyOwnedText(String raw) {
    final normalized = raw.toLowerCase();
    return normalized.contains('itemalreadyowned') ||
        normalized.contains('item_already_owned') ||
        normalized.contains('already owned');
  }

  void _completeManualRestore({required bool matched}) {
    if (matched) {
      _restoreMatchedPro = true;
    }
    _cancelRestoreTimer();
    final completer = _manualRestoreCompleter;
    _manualRestoreCompleter = null;
    if (completer != null && !completer.isCompleted) {
      completer.complete();
    }
  }

  void _cancelRestoreTimer() {
    _restoreSettleTimer?.cancel();
    _restoreSettleTimer = null;
  }

  void _emit(ProPurchaseEvent event) {
    if (!_eventsController.isClosed) {
      _eventsController.add(event);
    }
  }

  @override
  Future<void> dispose() async {
    _disposed = true;
    _completeManualRestore(matched: false);
    await _purchaseSubscription?.cancel();
    _purchaseSubscription = null;
    await _eventsController.close();
  }
}
