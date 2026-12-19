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
    final policy = ref.watch(catMoodPolicyProvider);
    final bus = ref.watch(catReactionBusProvider);

    _cancelAll();
    ref.onDispose(_cancelAll);

    ref.listen<bool>(
      settingsControllerProvider.select((s) => s.professionalMode),
      (_, _) => _syncWithSettings(policy, bus),
    );
    ref.listen<Set<CatMood>>(
      settingsControllerProvider.select((s) => s.effectiveDisabledCatMoods),
      (_, _) => _syncWithSettings(policy, bus),
    );

    _syncWithSettings(policy, bus, updateState: false);

    return CatMood.happy;
  }

  /// Interacción directa del usuario al tocar/acariciar al gato.
  void pet() {
    final settings = ref.read(settingsControllerProvider);
    if (settings.professionalMode ||
        !settings.isCatMoodEnabled(CatMood.playful)) {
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
          .play(CatSoundEffect.catPurr, enabled: settings.catSoundEnabled),
    );
    ref.read(catReactionBusProvider).emit(const CatPetted());
  }

  void _syncWithSettings(
    CatMoodPolicy policy,
    CatReactionBus bus, {
    bool updateState = true,
  }) {
    final settings = ref.read(settingsControllerProvider);
    final disabledMoods = settings.effectiveDisabledCatMoods;
    final anyReactiveEnabled = CatMood.reactiveMoods.any(
      (mood) => policy.isMoodEnabled(mood, disabledMoods),
    );

    if (settings.professionalMode || !anyReactiveEnabled) {
      _cancelAll();
      if (updateState && state != CatMood.happy) {
        state = CatMood.happy;
      }
      return;
    }

    if (updateState && !policy.isMoodEnabled(state, disabledMoods)) {
      _revertTimer?.cancel();
      state = CatMood.happy;
    }

    _subscription ??= bus.stream.listen((event) {
      _handleEvent(event, policy);
    });
    _scheduleInactivityTimer(policy, disabledMoods);
  }

  void _handleEvent(CatReactionEvent event, CatMoodPolicy policy) {
    final settings = ref.read(settingsControllerProvider);
    final disabledMoods = settings.effectiveDisabledCatMoods;
    final transition = policy.nextFor(
      state,
      event,
      disabledMoods: disabledMoods,
    );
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
      _scheduleInactivityTimer(policy, disabledMoods);
    }
  }

  void _scheduleInactivityTimer(
    CatMoodPolicy policy,
    Set<CatMood> disabledMoods,
  ) {
    _inactivityTimer?.cancel();
    if (!policy.isMoodEnabled(CatMood.sleepy, disabledMoods)) {
      return;
    }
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
