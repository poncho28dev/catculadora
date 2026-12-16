import 'dart:io';
import 'dart:typed_data';

import 'package:catculador/core/platform/sound_service.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('Assets de audio 100 % offline (RIFF/WAVE PCM 16-bit 44.1 kHz)', () {
    for (final effect in CatSoundEffect.values) {
      test('${effect.name} existe y tiene cabecera WAV PCM válida', () {
        final file = File('assets/${effect.assetPath}');
        expect(
          file.existsSync(),
          isTrue,
          reason: 'Falta el archivo de audio en assets/${effect.assetPath}',
        );

        final bytes = file.readAsBytesSync();
        expect(bytes.length, greaterThan(44));

        final header = ByteData.sublistView(bytes);
        final riff = String.fromCharCodes(bytes.sublist(0, 4));
        final wave = String.fromCharCodes(bytes.sublist(8, 12));
        final audioFormat = header.getUint16(20, Endian.little);
        final numChannels = header.getUint16(22, Endian.little);
        final sampleRate = header.getUint32(24, Endian.little);
        final bitsPerSample = header.getUint16(34, Endian.little);

        expect(riff, 'RIFF');
        expect(wave, 'WAVE');
        expect(audioFormat, 1, reason: 'Debe ser PCM sin compresión');
        expect(numChannels, 1, reason: 'Debe ser mono');
        expect(sampleRate, 44100);
        expect(bitsPerSample, 16);
      });
    }
  });
}
