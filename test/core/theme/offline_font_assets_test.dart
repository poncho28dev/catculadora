import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

void main() {
  group('Fuentes empaquetadas 100 % offline (Nunito + JetBrains Mono)', () {
    const expectedFonts = <String>[
      'assets/google_fonts/Nunito-Regular.ttf',
      'assets/google_fonts/Nunito-Medium.ttf',
      'assets/google_fonts/Nunito-SemiBold.ttf',
      'assets/google_fonts/Nunito-Bold.ttf',
      'assets/google_fonts/Nunito-ExtraBold.ttf',
      'assets/google_fonts/JetBrainsMono-Medium.ttf',
      'assets/google_fonts/JetBrainsMono-SemiBold.ttf',
      'assets/google_fonts/JetBrainsMono-Bold.ttf',
    ];

    for (final path in expectedFonts) {
      test('$path existe y tiene firma TrueType/OpenType válida', () {
        final file = File(path);
        expect(file.existsSync(), isTrue, reason: 'Falta la fuente $path');

        final bytes = file.readAsBytesSync();
        expect(bytes.length, greaterThan(10000));

        // TrueType: 0x00 0x01 0x00 0x00 | OpenType: 'OTTO'
        final isTrueType =
            bytes[0] == 0x00 &&
            bytes[1] == 0x01 &&
            bytes[2] == 0x00 &&
            bytes[3] == 0x00;
        final isOpenType = String.fromCharCodes(bytes.sublist(0, 4)) == 'OTTO';

        expect(
          isTrueType || isOpenType,
          isTrue,
          reason: '$path no tiene una firma TrueType/OpenType válida',
        );
      });
    }
  });
}
