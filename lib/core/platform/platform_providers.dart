import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'external_link_service.dart';
import 'haptic_service.dart';
import 'screen_awake_service.dart';
import 'sound_service.dart';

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

final externalLinkServiceProvider = Provider<ExternalLinkService>((ref) {
  return const PlatformExternalLinkService();
});
