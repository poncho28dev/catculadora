import 'dart:async';

import 'package:audioplayers/audioplayers.dart';
import 'package:flutter/foundation.dart';

import '../monetization/pro_policy.dart';

/// Efectos sonoros 100 % offline reproducibles por Catculadora.
enum CatSoundEffect {
  keyTap('audio/key_tap.wav'),
  keyTapSoft('audio/key_tap_soft.wav'),
  keyTapMechanical('audio/key_tap_mechanical.wav'),
  keyTapMarimba('audio/key_tap_marimba.wav'),
  equalsChime('audio/equals_chime.wav'),
  catPurr('audio/cat_purr.wav'),
  errorSoft('audio/error_soft.wav');

  const CatSoundEffect(this.assetPath);

  final String assetPath;

  bool get isKeyTapEffect =>
      this == CatSoundEffect.keyTap ||
      this == CatSoundEffect.keyTapSoft ||
      this == CatSoundEffect.keyTapMechanical ||
      this == CatSoundEffect.keyTapMarimba;

  static CatSoundEffect forKeyStyle(KeySoundStyle style) => switch (style) {
    KeySoundStyle.classic => CatSoundEffect.keyTap,
    KeySoundStyle.soft => CatSoundEffect.keyTapSoft,
    KeySoundStyle.mechanical => CatSoundEffect.keyTapMechanical,
    KeySoundStyle.marimba => CatSoundEffect.keyTapMarimba,
  };
}

/// Contrato del servicio de audio offline.
abstract interface class SoundService {
  Future<void> play(CatSoundEffect effect, {required bool enabled});
  Future<void> dispose();
}

/// Los clics breves usan SoundPool en Android. Los demás efectos
/// se reciclan mediante el evento de fin de reproducción de MediaPlayer.
final class OfflineSoundService implements SoundService {
  OfflineSoundService({Future<AudioPool> Function(CatSoundEffect)? createPool})
    : _createPool = createPool ?? _defaultPool;

  final Future<AudioPool> Function(CatSoundEffect) _createPool;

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
    if (!enabled) return;
    final attempts = effect.isKeyTapEffect ? 2 : 1;
    for (var i = 0; i < attempts && !_disposed; i++) {
      final pending = _poolFutures.putIfAbsent(
        effect,
        () => Future.sync(() => _createPool(effect)),
      );
      try {
        final pool = await pending;
        if (_disposed) return;
        final stop = await pool.start(volume: _volumeFor(effect));
        if (pool.playerMode == PlayerMode.lowLatency) {
          // SoundPool no notifica el final. El WAV dura 48 ms.
          unawaited(_returnPlayer(stop));
        }
        return;
      } catch (error) {
        debugPrint('Audio ${effect.name}: $error');
        // Varias pulsaciones pueden compartir la misma carga fallida.
        if (identical(_poolFutures[effect], pending)) {
          unawaited(_evictPool(effect));
        }
      }
    }
  }

  Future<void> _returnPlayer(Future<void> Function() stop) async {
    await Future<void>.delayed(const Duration(milliseconds: 100));
    if (_disposed) return;
    try {
      await stop();
    } catch (error) {
      debugPrint('Error al devolver reproductor: $error');
    }
  }

  static Future<AudioPool> _defaultPool(CatSoundEffect effect) {
    final isKeyTap = effect.isKeyTapEffect;
    return AudioPool.create(
      source: AssetSource(effect.assetPath),
      playerMode: isKeyTap && defaultTargetPlatform == TargetPlatform.android
          ? PlayerMode.lowLatency
          : PlayerMode.mediaPlayer,
      minPlayers: isKeyTap ? 2 : 1,
      maxPlayers: isKeyTap ? 6 : 3,
      audioContext: _uiSoundContext,
    );
  }

  double _volumeFor(CatSoundEffect effect) {
    return switch (effect) {
      CatSoundEffect.keyTap => 0.85,
      CatSoundEffect.keyTapSoft => 0.85,
      CatSoundEffect.keyTapMechanical => 0.85,
      CatSoundEffect.keyTapMarimba => 0.85,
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
