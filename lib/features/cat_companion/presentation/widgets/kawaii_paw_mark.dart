import 'package:flutter/material.dart';

/// Decoración vectorial minimalista de huellita de gato (100 % offline, sin
/// assets externos) que se oculta automáticamente en Modo Profesional.
class KawaiiPawMark extends StatelessWidget {
  const KawaiiPawMark({
    required this.size,
    required this.color,
    this.angle = 0.0,
    super.key,
  });

  final double size;
  final Color color;
  final double angle;

  @override
  Widget build(BuildContext context) {
    return ExcludeSemantics(
      child: IgnorePointer(
        child: Transform.rotate(
          angle: angle,
          child: SizedBox(
            width: size,
            height: size,
            child: CustomPaint(painter: _PawPainter(color: color)),
          ),
        ),
      ),
    );
  }
}

class _PawPainter extends CustomPainter {
  const _PawPainter({required this.color});

  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color
      ..style = PaintingStyle.fill
      ..isAntiAlias = true;

    final w = size.width;
    final h = size.height;

    // Almohadilla principal (óvalo redondeado en la parte inferior)
    canvas.drawOval(
      Rect.fromCenter(
        center: Offset(w * 0.5, h * 0.68),
        width: w * 0.52,
        height: h * 0.38,
      ),
      paint,
    );

    // 4 deditos superiores en arco suave
    final toeSpecs = <({double cx, double cy, double rx, double ry})>[
      (cx: 0.21, cy: 0.45, rx: 0.11, ry: 0.14),
      (cx: 0.40, cy: 0.28, rx: 0.11, ry: 0.15),
      (cx: 0.60, cy: 0.28, rx: 0.11, ry: 0.15),
      (cx: 0.79, cy: 0.45, rx: 0.11, ry: 0.14),
    ];

    for (final toe in toeSpecs) {
      canvas.drawOval(
        Rect.fromCenter(
          center: Offset(w * toe.cx, h * toe.cy),
          width: w * toe.rx * 2,
          height: h * toe.ry * 2,
        ),
        paint,
      );
    }
  }

  @override
  bool shouldRepaint(covariant _PawPainter oldDelegate) {
    return oldDelegate.color != color;
  }
}
