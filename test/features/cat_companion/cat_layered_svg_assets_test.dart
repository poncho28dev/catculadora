import 'dart:io';

import 'package:catculador/features/cat_companion/data/cat_asset_registry.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('SVG por capas listos para Rive Editor (Gato Negro y Gato Blanco)', () {
    const requiredLayerIds = <String>[
      'cat_root',
      'tail',
      'body',
      'head_group',
      'ear_left',
      'ear_right',
      'head_base',
      'cheeks',
      'whiskers_left',
      'whiskers_right',
      'nose',
      'eyes_happy',
      'eyes_confused',
      'eyes_sleepy',
      'eyes_surprised',
      'eyes_playful',
      'mouth_happy',
      'mouth_confused',
      'mouth_surprised',
      'badges',
      'badge_heart',
      'badge_exclamation',
      'badge_question',
      'badge_zzz',
    ];

    test(
      'cat_black_layered.svg contiene todas las capas y paleta Gato Negro',
      () {
        final file = File(CatAssetRegistry.blackCatLayeredSvgPath);
        expect(file.existsSync(), isTrue);

        final content = file.readAsStringSync();
        expect(content, contains('viewBox="0 0 256 256"'));
        expect(content, isNot(contains('<text')));
        expect(content, contains('#241E1B'));
        expect(content, contains('#F6C667'));
        expect(content, contains('#F2B5A7'));

        for (final id in requiredLayerIds) {
          expect(content, contains('id="$id"'), reason: 'Falta capa $id');
        }
      },
    );

    test(
      'cat_white_layered.svg contiene todas las capas y paleta Gato Blanco',
      () {
        final file = File(CatAssetRegistry.whiteCatLayeredSvgPath);
        expect(file.existsSync(), isTrue);

        final content = file.readAsStringSync();
        expect(content, contains('viewBox="0 0 256 256"'));
        expect(content, isNot(contains('<text')));
        expect(content, contains('#F4F0FF'));
        expect(content, contains('#9674CC'));
        expect(content, contains('#E5B8D9'));

        for (final id in requiredLayerIds) {
          expect(content, contains('id="$id"'), reason: 'Falta capa $id');
        }
      },
    );
  });
}
