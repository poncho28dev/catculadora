import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/platform/haptic_service.dart';
import '../../../../core/platform/platform_providers.dart';
import '../../../../core/platform/sound_service.dart';
import '../../../settings/presentation/providers/settings_providers.dart';
import '../../data/cat_asset_registry.dart';
import '../../domain/entities/cat_mood.dart';
import '../../domain/services/cat_mood_policy.dart';

/// Bus de eventos reactivo y no bloqueante (`fire-and-forget`) que desacopla
/// completamente la calculadora y el motor matemático de la mascota.
final class CatReactionBus {
  final StreamController<CatReactionEvent> _controller =
      StreamController<CatReactionEvent>.broadcast();

  Stream<CatReactionEvent> get stream => _controller.stream;

  void emit(CatReactionEvent event) {
    if (!_controller.isClosed) {
      _controller.add(event);
    }
  }

  Future<void> dispose() => _controller.close();
}

final catMoodPolicyProvider = Provider<CatMoodPolicy>((ref) {
  return const CatMoodPolicy();
});

final catAssetRegistryProvider = Provider<CatAssetRegistry>((ref) {
  return const CatAssetRegistry();
});

final catReactionBusProvider = Provider<CatReactionBus>((ref) {
  final bus = CatReactionBus();
  ref.onDispose(() {
    unawaited(bus.dispose());
  });
  return bus;
});

/// Controlador de estado emocional de la mascota.
///
/// Escucha [catReactionBusProvider] de forma asíncrona y gestiona el
/// temporizador de inactividad (`sleepy`) y retornos a `happy`. En Modo
/// Profesional suspende timers para consumir cero recursos en segundo plano.
final class CatCompanionController extends Notifier<CatMood> {
  StreamSubscription<CatReactionEvent>? _subscription;
  Timer? _inactivityTimer;
  Timer? _revertTimer;

  @override
  CatMood build() {
    final isProfessionalMode = ref.watch(
      settingsControllerProvider.select(
        (settings) => settings.professionalMode,
      ),
    );
    final policy = ref.watch(catMoodPolicyProvider);
    final bus = ref.watch(catReactionBusProvider);

    _cancelAll();
    ref.onDispose(_cancelAll);

    if (isProfessionalMode) {
      return CatMood.happy;
    }

    _subscription = bus.stream.listen((event) {
      _handleEvent(event, policy);
    });
    _scheduleInactivityTimer(policy);

    return CatMood.happy;
  }

  /// Interacción directa del usuario al tocar/acariciar al gato.
  void pet() {
    final settings = ref.read(settingsControllerProvider);
    if (settings.professionalMode) {
      return;
    }

    unawaited(
      ref
          .read(hapticServiceProvider)
          .trigger(CatHapticType.petCat, enabled: settings.hapticsEnabled),
    );
    unawaited(
      ref
          .read(soundServiceProvider)
          .play(CatSoundEffect.catPurr, enabled: settings.soundEnabled),
    );
    ref.read(catReactionBusProvider).emit(const CatPetted());
  }

  void _handleEvent(CatReactionEvent event, CatMoodPolicy policy) {
    final transition = policy.nextFor(state, event);
    state = transition.nextMood;

    _revertTimer?.cancel();
    if (transition.autoRevertAfter != null) {
      _revertTimer = Timer(transition.autoRevertAfter!, () {
        if (state == transition.nextMood) {
          state = CatMood.happy;
        }
      });
    }

    if (transition.resetSleepTimer) {
      _scheduleInactivityTimer(policy);
    }
  }

  void _scheduleInactivityTimer(CatMoodPolicy policy) {
    _inactivityTimer?.cancel();
    _inactivityTimer = Timer(policy.inactivityTimeout, () {
      state = CatMood.sleepy;
    });
  }

  void _cancelAll() {
    unawaited(_subscription?.cancel());
    _subscription = null;
    _inactivityTimer?.cancel();
    _inactivityTimer = null;
    _revertTimer?.cancel();
    _revertTimer = null;
  }
}

final catCompanionControllerProvider =
    NotifierProvider<CatCompanionController, CatMood>(
      CatCompanionController.new,
    );
