import 'package:catculador/core/responsive/responsive.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('WindowSizeClass y WindowMetrics (LayoutBuilder breakpoints)', () {
    test('clasifica Compact (< 600), Medium (600-840) y Expanded (> 840)', () {
      expect(WindowSizeClass.fromWidth(360), WindowSizeClass.compact);
      expect(WindowSizeClass.fromWidth(599.9), WindowSizeClass.compact);
      expect(WindowSizeClass.fromWidth(600), WindowSizeClass.medium);
      expect(WindowSizeClass.fromWidth(840), WindowSizeClass.medium);
      expect(WindowSizeClass.fromWidth(840.1), WindowSizeClass.expanded);
      expect(WindowSizeClass.fromWidth(1280), WindowSizeClass.expanded);
    });

    test(
      'activa distribución de dos paneles en landscape, plegables y tablets',
      () {
        final portraitPhone = WindowMetrics.fromConstraints(
          const BoxConstraints(maxWidth: 412, maxHeight: 915),
        );
        expect(portraitPhone.sizeClass, WindowSizeClass.compact);
        expect(portraitPhone.isShortHeight, isFalse);
        expect(portraitPhone.useTwoPaneLayout, isFalse);

        final shortLandscapePhone = WindowMetrics.fromConstraints(
          const BoxConstraints(maxWidth: 580, maxHeight: 360),
        );
        expect(shortLandscapePhone.isShortHeight, isTrue);
        expect(shortLandscapePhone.useTwoPaneLayout, isTrue);

        final foldableOrTablet = WindowMetrics.fromConstraints(
          const BoxConstraints(maxWidth: 720, maxHeight: 960),
        );
        expect(foldableOrTablet.sizeClass, WindowSizeClass.medium);
        expect(foldableOrTablet.useTwoPaneLayout, isTrue);

        final largeTablet = WindowMetrics.fromConstraints(
          const BoxConstraints(maxWidth: 1280, maxHeight: 800),
        );
        expect(largeTablet.sizeClass, WindowSizeClass.expanded);
        expect(largeTablet.useTwoPaneLayout, isTrue);
      },
    );
  });
}
