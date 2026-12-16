import 'dart:ui';

import '../../../core/theme/cat_theme_extension.dart';
import '../domain/entities/cat_mood.dart';

/// Paleta de pelaje y rasgos para cada color de gato seleccionable.
final class CatCoatPalette {
  const CatCoatPalette({
    required this.furHex,
    required this.strokeHex,
    required this.innerEarHex,
    required this.eyeHex,
    required this.pupilHex,
    required this.blushHex,
    required this.swatchColor,
    this.leftEarOuterHex,
    this.rightEarOuterHex,
    this.stripeHex,
    this.maskHex,
  });

  final String furHex;
  final String strokeHex;
  final String innerEarHex;
  final String eyeHex;
  final String pupilHex;
  final String blushHex;
  final Color swatchColor;
  final String? leftEarOuterHex;
  final String? rightEarOuterHex;
  final String? stripeHex;
  final String? maskHex;
}

/// Registro vectorial ligero de la mascota con 6 colores de pelaje y
/// 5 estados emocionales reactivos (100 % SVG offline sin binarios nativos).
final class CatAssetRegistry {
  const CatAssetRegistry();

  static const String blackCatLayeredSvgPath =
      'assets/svg/cat_black_layered.svg';
  static const String whiteCatLayeredSvgPath =
      'assets/svg/cat_white_layered.svg';

  /// Paleta visual dedicada para cada uno de los 6 colores de gato.
  static CatCoatPalette paletteFor(CatAppearance appearance) {
    return switch (appearance) {
      CatAppearance.blackCat => const CatCoatPalette(
        furHex: '#241E1B',
        strokeHex: '#4E433D',
        innerEarHex: '#F2B5A7',
        eyeHex: '#F6C667',
        pupilHex: '#1A1412',
        blushHex: '#E89D8C',
        swatchColor: Color(0xFF241E1B),
      ),
      CatAppearance.whiteCat => const CatCoatPalette(
        furHex: '#F4F0FF',
        strokeHex: '#B8AED1',
        innerEarHex: '#E5B8D9',
        eyeHex: '#9674CC',
        pupilHex: '#23212D',
        blushHex: '#D5A8E0',
        swatchColor: Color(0xFFF4F0FF),
      ),
      CatAppearance.orangeCat => const CatCoatPalette(
        furHex: '#F09B4B',
        strokeHex: '#B86B27',
        innerEarHex: '#FFD2C2',
        eyeHex: '#356E5B',
        pupilHex: '#1A2E27',
        blushHex: '#E87664',
        swatchColor: Color(0xFFF09B4B),
        stripeHex: '#C77226',
      ),
      CatAppearance.grayCat => const CatCoatPalette(
        furHex: '#8C92A4',
        strokeHex: '#5E6476',
        innerEarHex: '#F0BAC4',
        eyeHex: '#F5C754',
        pupilHex: '#262933',
        blushHex: '#E598A8',
        swatchColor: Color(0xFF8C92A4),
      ),
      CatAppearance.siameseCat => const CatCoatPalette(
        furHex: '#F3E4CE',
        strokeHex: '#8C7263',
        innerEarHex: '#C49A8A',
        eyeHex: '#4E9CE6',
        pupilHex: '#1D334D',
        blushHex: '#E8A89A',
        swatchColor: Color(0xFFE7CEAE),
        leftEarOuterHex: '#5C4338',
        rightEarOuterHex: '#5C4338',
        maskHex: '#6B4F43',
      ),
      CatAppearance.calicoCat => const CatCoatPalette(
        furHex: '#FFF7EE',
        strokeHex: '#B8A898',
        innerEarHex: '#F2B5A7',
        eyeHex: '#5F9E5B',
        pupilHex: '#233322',
        blushHex: '#F0A6A0',
        swatchColor: Color(0xFFEC9447),
        leftEarOuterHex: '#EC9447',
        rightEarOuterHex: '#322925',
      ),
    };
  }

  /// Genera el SVG vectorial minimalista-kawaii para cualquiera de los 6
  /// colores de gato y sus 5 estados emocionales reactivos.
  String buildFallbackSvg({
    required CatAppearance appearance,
    required CatMood mood,
    required Color accentColor,
    required Color errorColor,
    CatThemeExtension? theme,
  }) {
    final coat = paletteFor(appearance);
    final fur = coat.furHex;
    final leftEarOuter = coat.leftEarOuterHex ?? fur;
    final rightEarOuter = coat.rightEarOuterHex ?? fur;
    final innerEar = coat.innerEarHex;
    final eye = coat.eyeHex;
    final blush = coat.blushHex;
    final pupil = coat.pupilHex;
    final strokeSoft = coat.strokeHex;
    final accent = _toHex(accentColor);
    final error = _toHex(errorColor);

    final coatMarkings = switch (appearance) {
      CatAppearance.orangeCat =>
        '''
        <path d="M44 33 L46 40 M50 31 L50 40 M56 33 L54 40" stroke="${coat.stripeHex}" stroke-width="2.4" stroke-linecap="round" />
      ''',
      CatAppearance.siameseCat =>
        '''
        <ellipse cx="50" cy="59" rx="14" ry="9" fill="${coat.maskHex}" opacity="0.22" />
      ''',
      CatAppearance.calicoCat =>
        '''
        <path d="M24 44 C26 36 34 32 42 33 C37 40 31 45 24 47 Z" fill="#EC9447" opacity="0.88" />
        <path d="M76 44 C74 36 66 32 58 33 C63 40 69 45 76 47 Z" fill="#322925" opacity="0.88" />
      ''',
      _ => '',
    };

    final faceDetails = switch (mood) {
      CatMood.happy =>
        '''
        <circle cx="38" cy="54" r="4.6" fill="$eye" />
        <circle cx="39.4" cy="52.6" r="1.6" fill="#FFFFFF" />
        <circle cx="62" cy="54" r="4.6" fill="$eye" />
        <circle cx="63.4" cy="52.6" r="1.6" fill="#FFFFFF" />
        <path d="M44 62 Q47 66 50 62 Q53 66 56 62" fill="none" stroke="$innerEar" stroke-width="2.4" stroke-linecap="round" />
      ''',
      CatMood.playful =>
        '''
        <path d="M33 54 Q38 48 43 54" fill="none" stroke="$eye" stroke-width="3" stroke-linecap="round" />
        <path d="M57 54 Q62 48 67 54" fill="none" stroke="$eye" stroke-width="3" stroke-linecap="round" />
        <path d="M43 61 Q50 69 57 61" fill="none" stroke="$innerEar" stroke-width="2.6" stroke-linecap="round" />
        <path d="M81 26 C81 23 85 21 87 24 C89 21 93 23 93 26 C93 30 87 34 87 34 C87 34 81 30 81 26 Z" fill="$accent" />
      ''',
      CatMood.surprised =>
        '''
        <circle cx="38" cy="53" r="6" fill="$eye" />
        <circle cx="38" cy="53" r="2.8" fill="$pupil" />
        <circle cx="39.8" cy="51" r="1.4" fill="#FFFFFF" />
        <circle cx="62" cy="53" r="6" fill="$eye" />
        <circle cx="62" cy="53" r="2.8" fill="$pupil" />
        <circle cx="63.8" cy="51" r="1.4" fill="#FFFFFF" />
        <ellipse cx="50" cy="64" rx="3.4" ry="4.2" fill="$innerEar" />
        <path d="M86 18 L86 28" stroke="$accent" stroke-width="3.2" stroke-linecap="round" />
        <circle cx="86" cy="34" r="2" fill="$accent" />
      ''',
      CatMood.confused =>
        '''
        <circle cx="38" cy="54" r="4.8" fill="$eye" />
        <circle cx="38" cy="54" r="2.1" fill="$pupil" />
        <path d="M57 52 L67 56" stroke="$eye" stroke-width="2.8" stroke-linecap="round" />
        <path d="M57 56 L67 52" stroke="$eye" stroke-width="2.8" stroke-linecap="round" />
        <path d="M44 64 Q47 61 50 64 Q53 67 56 64" fill="none" stroke="$innerEar" stroke-width="2.4" stroke-linecap="round" />
        <text x="80" y="31" font-family="sans-serif" font-size="16" font-weight="700" fill="$error">?</text>
      ''',
      CatMood.sleepy =>
        '''
        <path d="M33 55 Q38 59 43 55" fill="none" stroke="$eye" stroke-width="2.8" stroke-linecap="round" />
        <path d="M57 55 Q62 59 67 55" fill="none" stroke="$eye" stroke-width="2.8" stroke-linecap="round" />
        <path d="M46 63 Q50 65 54 63" fill="none" stroke="$innerEar" stroke-width="2.2" stroke-linecap="round" />
        <text x="74" y="29" font-family="sans-serif" font-size="12" font-weight="700" fill="$accent">zZ</text>
      ''',
    };

    final tiltGroupStart = mood == CatMood.confused
        ? '<g transform="rotate(-5 50 56)">'
        : '<g>';

    return '''
<svg viewBox="0 0 100 100" xmlns="http://www.w3.org/2000/svg">
  $tiltGroupStart
    <!-- Orejas -->
    <path d="M23 44 L20 18 L42 30 Z" fill="$leftEarOuter" stroke="$strokeSoft" stroke-width="1.8" stroke-linejoin="round" />
    <path d="M77 44 L80 18 L58 30 Z" fill="$rightEarOuter" stroke="$strokeSoft" stroke-width="1.8" stroke-linejoin="round" />
    <path d="M26 39 L24.5 24 L37 32 Z" fill="$innerEar" />
    <path d="M74 39 L75.5 24 L63 32 Z" fill="$innerEar" />

    <!-- Cabeza minimalista-kawaii -->
    <ellipse cx="50" cy="56" rx="31" ry="27" fill="$fur" stroke="$strokeSoft" stroke-width="1.8" />

    <!-- Marcas de pelaje (atigrado / siamés / calicó) -->
    $coatMarkings

    <!-- Mejillas sonrojadas -->
    <ellipse cx="30" cy="61" rx="4.8" ry="2.8" fill="$blush" opacity="0.55" />
    <ellipse cx="70" cy="61" rx="4.8" ry="2.8" fill="$blush" opacity="0.55" />

    <!-- Bigotes suaves -->
    <line x1="15" y1="56" x2="26" y2="57" stroke="$strokeSoft" stroke-width="1.8" stroke-linecap="round" />
    <line x1="16" y1="62" x2="26" y2="61" stroke="$strokeSoft" stroke-width="1.8" stroke-linecap="round" />
    <line x1="85" y1="56" x2="74" y2="57" stroke="$strokeSoft" stroke-width="1.8" stroke-linecap="round" />
    <line x1="84" y1="62" x2="74" y2="61" stroke="$strokeSoft" stroke-width="1.8" stroke-linecap="round" />

    <!-- Nariz -->
    <polygon points="47.5,58.5 52.5,58.5 50,61" fill="$innerEar" />

    <!-- Expresión reactiva -->
    $faceDetails
  </g>
</svg>
''';
  }

  String _toHex(Color color) {
    final argb = color.toARGB32();
    final rgb = argb & 0x00FFFFFF;
    return '#${rgb.toRadixString(16).padLeft(6, '0').toUpperCase()}';
  }
}
