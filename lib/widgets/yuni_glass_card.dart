import 'dart:math' as math;
import 'dart:ui';

import 'package:flutter/material.dart';

/// Shared calm liquid-glass backdrop, frosted glass card, and pixel-art sprite
/// painters used across Profile, View Profile, and Wallet screens.
class YuniLiquidGlassCard extends StatelessWidget {
  final Widget child;
  final EdgeInsetsGeometry padding;
  final double borderRadius;
  final bool showPixels;
  final List<Color>? tintColors;

  const YuniLiquidGlassCard({
    super.key,
    required this.child,
    this.padding = const EdgeInsets.all(18),
    this.borderRadius = 24,
    this.showPixels = true,
    this.tintColors,
  });

  @override
  Widget build(BuildContext context) {
    final colors = tintColors ??
        [
          Colors.white.withValues(alpha: 0.78),
          const Color(0xFFE0F7FA).withValues(alpha: 0.68),
          const Color(0xFFECFDF5).withValues(alpha: 0.74),
        ];

    return Container(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(borderRadius),
        boxShadow: [
          BoxShadow(
            color: const Color(0xFF0F766E).withValues(alpha: 0.10),
            blurRadius: 24,
            offset: const Offset(0, 10),
          ),
          BoxShadow(
            color: Colors.white.withValues(alpha: 0.65),
            blurRadius: 10,
            offset: const Offset(0, -2),
          ),
        ],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(borderRadius),
        child: BackdropFilter(
          filter: ImageFilter.blur(sigmaX: 16, sigmaY: 16),
          child: Container(
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(borderRadius),
              gradient: LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: colors,
              ),
              border: Border.all(
                color: Colors.white.withValues(alpha: 0.85),
                width: 1.3,
              ),
            ),
            child: Stack(
              children: [
                if (showPixels)
                  const Positioned.fill(
                    child: IgnorePointer(
                      child: CustomPaint(
                        painter: YuniPixelSpritesPainter(opacity: 0.55),
                      ),
                    ),
                  ),
                Padding(padding: padding, child: child),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// Calm silky liquid-wave aura + scattered pixel sprites for page backgrounds.
class YuniLiquidBackdropPainter extends CustomPainter {
  final bool brightWhite;

  const YuniLiquidBackdropPainter({this.brightWhite = false});

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;

    final baseRect = Offset.zero & size;
    canvas.drawRect(
      baseRect,
      Paint()
        ..shader = LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: brightWhite
              ? const [
                  Color(0xFFFAFFFE),
                  Color(0xFFF0FDFA),
                  Color(0xFFF5FAFF),
                ]
              : const [
                  Color(0xFFE6F7F4),
                  Color(0xFFE0F2FE),
                  Color(0xFFF8FAFC),
                ],
        ).createShader(baseRect),
    );

    // Soft silky liquid ribbon waves
    void drawWave(List<Offset> pts, Color color) {
      final path = Path()..moveTo(pts[0].dx, pts[0].dy);
      path.cubicTo(pts[1].dx, pts[1].dy, pts[2].dx, pts[2].dy, pts[3].dx, pts[3].dy);
      path.lineTo(w, h);
      path.lineTo(0, h);
      path.close();
      canvas.drawPath(path, Paint()..color = color);
    }

    drawWave(
      [
        Offset(0, h * 0.14),
        Offset(w * 0.30, h * 0.04),
        Offset(w * 0.68, h * 0.24),
        Offset(w, h * 0.12),
      ],
      const Color(0xFF99F6E4).withValues(alpha: brightWhite ? 0.14 : 0.22),
    );
    drawWave(
      [
        Offset(0, h * 0.48),
        Offset(w * 0.35, h * 0.58),
        Offset(w * 0.72, h * 0.38),
        Offset(w, h * 0.52),
      ],
      const Color(0xFFBAE6FD).withValues(alpha: brightWhite ? 0.16 : 0.25),
    );

    const YuniPixelSpritesPainter(opacity: 0.52).paint(canvas, size);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

/// Silky liquid-swirl gradient painter for the Yuni Pixel Wallet Card.
class YuniWalletSwirlPainter extends CustomPainter {
  const YuniWalletSwirlPainter();

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;
    final rect = Offset.zero & size;

    canvas.drawRect(
      rect,
      Paint()
        ..shader = const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            Color(0xFF0EA5E9),
            Color(0xFF0D9488),
            Color(0xFF10B981),
          ],
        ).createShader(rect),
    );

    // Glossy liquid swirl ribbons
    final swirl1 = Path()
      ..moveTo(w * 0.35, -10)
      ..cubicTo(w * 0.55, h * 0.35, w * 0.82, h * 0.15, w * 1.05, h * 0.55)
      ..lineTo(w * 1.05, -10)
      ..close();
    canvas.drawPath(
      swirl1,
      Paint()..color = Colors.white.withValues(alpha: 0.14),
    );

    final swirl2 = Path()
      ..moveTo(-10, h * 0.68)
      ..cubicTo(w * 0.28, h * 0.44, w * 0.66, h * 0.92, w * 1.05, h * 0.62)
      ..lineTo(w * 1.05, h + 10)
      ..lineTo(-10, h + 10)
      ..close();
    canvas.drawPath(
      swirl2,
      Paint()..color = const Color(0xFFA7F3D0).withValues(alpha: 0.18),
    );

    // Subtle scattered white/amber pixel sparkles
    const YuniPixelSpritesPainter(opacity: 0.38, lightMode: true)
        .paint(canvas, size);

    // Murakami-inspired Rainbow Smiling Flowers decorating the Wallet Card
    _drawRainbowFlower(
      canvas,
      Offset(w * 0.87, h * 0.62),
      34,
      opacity: 0.92,
    );
    _drawRainbowFlower(
      canvas,
      Offset(w * 0.67, h * 0.84),
      15,
      opacity: 0.72,
    );
    _drawRainbowFlower(
      canvas,
      Offset(w * 0.92, h * 0.22),
      13,
      opacity: 0.68,
    );
  }

  void _drawRainbowFlower(
    Canvas canvas,
    Offset center,
    double radius, {
    double opacity = 1.0,
  }) {
    const petalColors = [
      Color(0xFFEC4899), // hot pink
      Color(0xFFEF4444), // red
      Color(0xFFF97316), // orange
      Color(0xFFFACC15), // yellow
      Color(0xFF84CC16), // lime
      Color(0xFF15803D), // forest green
      Color(0xFF2DD4BF), // mint
      Color(0xFF38BDF8), // sky
      Color(0xFF818CF8), // periwinkle
      Color(0xFF6B21A8), // deep purple
      Color(0xFFA855F7), // violet
      Color(0xFFF43F5E), // rose
    ];

    final outline = Paint()
      ..color = const Color(0xFF111827).withValues(alpha: opacity)
      ..style = PaintingStyle.fill;

    final petalDist = radius * 0.66;
    final petalR = radius * 0.30;

    // 12 rainbow petals with crisp dark outline
    for (var i = 0; i < petalColors.length; i++) {
      final angle = -math.pi / 2 + (i * 2 * math.pi / petalColors.length);
      final pCenter = Offset(
        center.dx + math.cos(angle) * petalDist,
        center.dy + math.sin(angle) * petalDist,
      );
      canvas.drawCircle(pCenter, petalR + radius * 0.05, outline);
      canvas.drawCircle(
        pCenter,
        petalR,
        Paint()..color = petalColors[i].withValues(alpha: opacity),
      );
    }

    // Smiling golden-yellow center face
    final faceR = radius * 0.48;
    canvas.drawCircle(center, faceR + radius * 0.05, outline);
    canvas.drawCircle(
      center,
      faceR,
      Paint()..color = const Color(0xFFFDE047).withValues(alpha: opacity),
    );

    // Wide happy red smile
    final mouthRect = Rect.fromCenter(
      center: Offset(center.dx, center.dy + faceR * 0.14),
      width: faceR * 1.15,
      height: faceR * 0.95,
    );
    canvas.drawArc(
      mouthRect,
      0.08,
      math.pi - 0.16,
      true,
      Paint()..color = const Color(0xFF111827).withValues(alpha: opacity),
    );
    final innerMouth = Rect.fromCenter(
      center: Offset(center.dx, center.dy + faceR * 0.16),
      width: faceR * 0.95,
      height: faceR * 0.76,
    );
    canvas.drawArc(
      innerMouth,
      0.1,
      math.pi - 0.2,
      true,
      Paint()..color = const Color(0xFFEF4444).withValues(alpha: opacity),
    );

    // Cute oval eyes with white sparkle dots
    final eyeDx = faceR * 0.32;
    final eyeDy = -faceR * 0.22;
    final eyeW = faceR * 0.24;
    final eyeH = faceR * 0.36;
    for (final sign in [-1.0, 1.0]) {
      final ec = Offset(center.dx + sign * eyeDx, center.dy + eyeDy);
      canvas.drawOval(
        Rect.fromCenter(center: ec, width: eyeW, height: eyeH),
        outline,
      );
      canvas.drawCircle(
        Offset(ec.dx - eyeW * 0.14, ec.dy - eyeH * 0.16),
        eyeW * 0.24,
        Paint()..color = Colors.white.withValues(alpha: opacity),
      );
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

/// Draws cute scattered pixel-art sprites (stars, hearts, mini robot, cat, gem).
class YuniPixelSpritesPainter extends CustomPainter {
  final double opacity;
  final bool lightMode;

  const YuniPixelSpritesPainter({
    this.opacity = 0.5,
    this.lightMode = false,
  });

  @override
  void paint(Canvas canvas, Size size) {
    const heart = [
      '.XX.XX.',
      'XXXXXXX',
      'XXXXXXX',
      '.XXXXX.',
      '..XXX..',
      '...X...',
    ];
    const star = [
      '...X...',
      '...X...',
      '.XXXXX.',
      '..XXX..',
      '.XX.XX.',
      'X.....X',
    ];
    const robot = [
      '...X...',
      '.XXXXX.',
      'XX.X.XX',
      'XXXXXXX',
      '.XXXXX.',
      '.X...X.',
    ];
    const cat = [
      'X.....X',
      'XX...XX',
      'XXXXXXX',
      'X.XXX.X',
      'XXXXXXX',
      '.XXXXX.',
    ];
    const gem = [
      '..XXX..',
      '.XXXXX.',
      'XXXXXXX',
      '.XXXXX.',
      '..XXX..',
      '...X...',
    ];

    void drawSprite(
      List<String> grid,
      double x,
      double y,
      double px,
      Color color,
    ) {
      final p = Paint()..color = color.withValues(alpha: opacity);
      for (var r = 0; r < grid.length; r++) {
        final row = grid[r];
        for (var c = 0; c < row.length; c++) {
          if (row[c] == 'X') {
            canvas.drawRect(
              Rect.fromLTWH(x + c * px, y + r * px, px, px),
              p,
            );
          }
        }
      }
    }

    final w = size.width;
    final h = size.height;

    if (lightMode) {
      drawSprite(star, w * 0.78, h * 0.14, 2.6, const Color(0xFFFDE68A));
      drawSprite(gem, w * 0.86, h * 0.62, 2.6, Colors.white);
      drawSprite(heart, w * 0.62, h * 0.76, 2.4, const Color(0xFFFECDD3));
      drawSprite(star, w * 0.12, h * 0.78, 2.2, Colors.white);
      return;
    }

    drawSprite(star, w * 0.06, h * 0.06, 2.8, const Color(0xFFF59E0B));
    drawSprite(heart, w * 0.85, h * 0.10, 2.8, const Color(0xFFFB7185));
    drawSprite(robot, w * 0.07, h * 0.45, 3.0, const Color(0xFF10B981));
    drawSprite(gem, w * 0.86, h * 0.48, 3.0, const Color(0xFF0EA5E9));
    drawSprite(cat, w * 0.11, h * 0.79, 3.0, const Color(0xFF8B5CF6));
    drawSprite(star, w * 0.81, h * 0.82, 2.8, const Color(0xFFF59E0B));
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
