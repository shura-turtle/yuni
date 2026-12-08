import 'package:flutter/material.dart';

/// Transparent kinetic dual-blade 'Y' + gold spark logo matching the Yuni web mark.
class YuniLogo extends StatelessWidget {
  final double size;

  const YuniLogo({super.key, this.size = 30});

  @override
  Widget build(BuildContext context) {
    return CustomPaint(
      size: Size.square(size),
      painter: const _YuniLogoPainter(),
    );
  }
}

class _YuniLogoPainter extends CustomPainter {
  const _YuniLogoPainter();

  @override
  void paint(Canvas canvas, Size size) {
    final s = size.width / 64.0;
    canvas.save();
    canvas.scale(s, s);

    // Left emerald blade
    final leftPath = Path()
      ..moveTo(12, 13)
      ..cubicTo(22, 13, 29, 20, 34, 33)
      ..lineTo(26, 55)
      ..cubicTo(22, 43, 18, 26, 12, 13)
      ..close();

    final leftPaint = Paint()
      ..shader = const LinearGradient(
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
        colors: [Color(0xFF10B981), Color(0xFF047857)],
      ).createShader(const Rect.fromLTWH(12, 12, 28, 44));
    canvas.drawPath(leftPath, leftPaint);

    // Right amber-to-emerald blade
    final rightPath = Path()
      ..moveTo(52, 10)
      ..cubicTo(44, 12, 37, 20, 32, 33)
      ..lineTo(26, 55)
      ..cubicTo(36, 44, 46, 28, 52, 10)
      ..close();

    final rightPaint = Paint()
      ..shader = const LinearGradient(
        begin: Alignment.topRight,
        end: Alignment.bottomLeft,
        colors: [Color(0xFFF59E0B), Color(0xFF10B981)],
      ).createShader(const Rect.fromLTWH(26, 10, 26, 45));
    canvas.drawPath(rightPath, rightPaint);

    // Gold spark orb
    canvas.drawCircle(
      const Offset(48, 48),
      5,
      Paint()..color = const Color(0xFFF59E0B),
    );

    canvas.restore();
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
