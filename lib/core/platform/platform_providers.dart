import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'external_link_service.dart';
import 'haptic_service.dart';
import 'screen_awake_service.dart';
import 'screen_orientation_service.dart';
import 'sound_service.dart';
import 'system_palette_service.dart';

final hapticServiceProvider = Provider<HapticService>((ref) {
  return const PlatformHapticService();
});

final soundServiceProvider = Provider<SoundService>((ref) {
  final service = OfflineSoundService();
  ref.onDispose(service.dispose);
  return service;
});

final screenAwakeServiceProvider = Provider<ScreenAwakeService>((ref) {
  return const PlatformScreenAwakeService();
});

final screenOrientationServiceProvider = Provider<ScreenOrientationService>((
  ref,
) {
  return const PlatformScreenOrientationService();
});

final externalLinkServiceProvider = Provider<ExternalLinkService>((ref) {
  return const PlatformExternalLinkService();
});

final systemPaletteServiceProvider = Provider<SystemPaletteService>((ref) {
  return const PlatformSystemPaletteService();
});

/// Valor inicial precargado de la paleta del sistema (sobrescrito en `main.dart`
/// para evitar cualquier parpadeo de color en el primer frame).
final initialSystemPaletteProvider = Provider<SystemDynamicPalette?>((ref) {
  return null;
});

/// Controlador reactivo de la paleta dinámica del sistema (se actualiza al
/// reanudar la app por si el usuario cambió el fondo de pantalla en Android).
final class SystemDynamicPaletteController
    extends Notifier<SystemDynamicPalette?> {
  @override
  SystemDynamicPalette? build() {
    return ref.watch(initialSystemPaletteProvider);
  }

  Future<void> refresh() async {
    final loaded = await ref.read(systemPaletteServiceProvider).loadPalette();
    if (loaded != state) {
      state = loaded;
    }
  }
}

final systemDynamicPaletteProvider =
    NotifierProvider<SystemDynamicPaletteController, SystemDynamicPalette?>(
      SystemDynamicPaletteController.new,
    );
