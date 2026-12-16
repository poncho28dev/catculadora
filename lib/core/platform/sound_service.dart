import 'dart:async';

import 'package:audioplayers/audioplayers.dart';

/// Efectos sonoros 100 % offline reproducibles por Catculador.
enum CatSoundEffect {
  keyTap('audio/key_tap.wav'),
  equalsChime('audio/equals_chime.wav'),
  catPurr('audio/cat_purr.wav'),
  errorSoft('audio/error_soft.wav');

  const CatSoundEffect(this.assetPath);

  final String assetPath;
}

/// Contrato del servicio de audio offline.
abstract interface class SoundService {
  Future<void> play(CatSoundEffect effect, {required bool enabled});
  Future<void> dispose();
}

/// Implementación 100 % offline basada en [AudioPool] por efecto.
///
/// Usa un pool de reproductores pre-cargados en `PlayerMode.mediaPlayer` con
/// `AndroidAudioFocus.none` (sonificación UI sin pausar música de fondo),
/// garantizando que cada pulsación consecutiva de tecla suene siempre de forma
/// fiable, incluso al teclear rápido.
final class OfflineSoundService implements SoundService {
  OfflineSoundService();

  static final AudioContext _uiSoundContext = AudioContext(
    android: const AudioContextAndroid(
      contentType: AndroidContentType.sonification,
      usageType: AndroidUsageType.assistanceSonification,
      audioFocus: AndroidAudioFocus.none,
    ),
  );

  final Map<CatSoundEffect, Future<AudioPool>> _poolFutures =
      <CatSoundEffect, Future<AudioPool>>{};
  var _disposed = false;

  @override
  Future<void> play(CatSoundEffect effect, {required bool enabled}) async {
    if (!enabled || _disposed) {
      return;
    }
    try {
      final pool = await _getOrCreatePool(effect);
      if (_disposed) {
        return;
      }
      await pool.start(volume: _volumeFor(effect));
    } catch (_) {
      // Si el pool falla en algún dispositivo o entorno de pruebas, intenta
      // limpiar la entrada para reintentar limpiamente la próxima vez.
      unawaited(_evictPool(effect));
    }
  }

  Future<AudioPool> _getOrCreatePool(CatSoundEffect effect) {
    return _poolFutures.putIfAbsent(effect, () {
      final isKeyTap = effect == CatSoundEffect.keyTap;
      return AudioPool.create(
        source: AssetSource(effect.assetPath),
        minPlayers: isKeyTap ? 2 : 1,
        maxPlayers: isKeyTap ? 6 : 3,
        audioContext: _uiSoundContext,
      );
    });
  }

  double _volumeFor(CatSoundEffect effect) {
    return switch (effect) {
      CatSoundEffect.keyTap => 0.85,
      CatSoundEffect.equalsChime => 0.9,
      CatSoundEffect.catPurr => 0.95,
      CatSoundEffect.errorSoft => 0.85,
    };
  }

  Future<void> _evictPool(CatSoundEffect effect) async {
    final removed = _poolFutures.remove(effect);
    if (removed == null) {
      return;
    }
    try {
      final pool = await removed;
      await pool.dispose();
    } catch (_) {
      // Ignora errores de limpieza en entornos sin canal de audio.
    }
  }

  @override
  Future<void> dispose() async {
    _disposed = true;
    final futures = _poolFutures.values.toList(growable: false);
    _poolFutures.clear();
    for (final future in futures) {
      try {
        final pool = await future;
        await pool.dispose();
      } catch (_) {
        // Ignora errores de limpieza.
      }
    }
  }
}
