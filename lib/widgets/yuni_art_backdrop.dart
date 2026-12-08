import 'dart:math' as math;
import 'package:flutter/material.dart';

/// Dedicated 60fps animated custom art scenes for full-page forms.
enum YuniArtScene {
  createTeam,
  requestEvent,
  addHardware,
  bookGear,
}

/// Full-screen page scaffold featuring an original animated CustomPainter art
/// hero and a clean elevated form surface below.
class YuniArtPageScaffold extends StatefulWidget {
  final YuniArtScene scene;
  final String title;
  final String subtitle;
  final Widget child;

  const YuniArtPageScaffold({
    super.key,
    required this.scene,
    required this.title,
    required this.subtitle,
    required this.child,
  });

  @override
  State<YuniArtPageScaffold> createState() => _YuniArtPageScaffoldState();
}

class _YuniArtPageScaffoldState extends State<YuniArtPageScaffold>
    with SingleTickerProviderStateMixin {
  late final AnimationController _ctrl;

  @override
  void initState() {
    super.initState();
    _ctrl = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 8),
    )..repeat();
  }

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF8FAFC),
      body: Stack(
        children: [
          // Animated Custom Art Hero Backdrop
          SizedBox(
            height: 270,
            width: double.infinity,
            child: AnimatedBuilder(
              animation: _ctrl,
              builder: (_, _) => CustomPaint(
                painter: _SceneArtPainter(
                  scene: widget.scene,
                  t: _ctrl.value,
                ),
              ),
            ),
          ),

          // Foreground Scrollable Content
          SafeArea(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                // Top Back Bar
                Padding(
                  padding: const EdgeInsets.fromLTRB(12, 8, 16, 4),
                  child: Row(
                    children: [
                      Material(
                        color: Colors.white.withValues(alpha: 0.16),
                        shape: const CircleBorder(),
                        child: InkWell(
                          customBorder: const CircleBorder(),
                          onTap: () => Navigator.of(context).pop(),
                          child: const SizedBox(
                            width: 40,
                            height: 40,
                            child: Icon(
                              Icons.arrow_back_rounded,
                              color: Colors.white,
                              size: 20,
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),

                // Hero Title & Subtitle
                Padding(
                  padding: const EdgeInsets.fromLTRB(20, 8, 20, 18),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        widget.title,
                        style: const TextStyle(
                          fontSize: 25,
                          fontWeight: FontWeight.w800,
                          letterSpacing: -0.6,
                          color: Colors.white,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        widget.subtitle,
                        style: TextStyle(
                          fontSize: 13,
                          color: Colors.white.withValues(alpha: 0.85),
                        ),
                      ),
                    ],
                  ),
                ),

                // Elevated Clean Form Sheet
                Expanded(
                  child: Container(
                    decoration: const BoxDecoration(
                      color: Color(0xFFF8FAFC),
                      borderRadius: BorderRadius.vertical(
                        top: Radius.circular(28),
                      ),
                    ),
                    child: SingleChildScrollView(
                      padding: const EdgeInsets.fromLTRB(20, 22, 20, 32),
                      child: widget.child,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _SceneArtPainter extends CustomPainter {
  final YuniArtScene scene;
  final double t;

  const _SceneArtPainter({required this.scene, required this.t});

  @override
  void paint(Canvas canvas, Size size) {
    final rect = Offset.zero & size;
    final grad = _gradientFor(scene);
    canvas.drawRect(rect, Paint()..shader = grad.createShader(rect));

    switch (scene) {
      case YuniArtScene.createTeam:
        _paintSquadConstellation(canvas, size);
      case YuniArtScene.requestEvent:
        _paintAuroraStage(canvas, size);
      case YuniArtScene.addHardware:
        _paintMakerCircuit(canvas, size);
      case YuniArtScene.bookGear:
        _paintOrbitalVault(canvas, size);
    }
  }

  LinearGradient _gradientFor(YuniArtScene s) {
    switch (s) {
      case YuniArtScene.createTeam:
        return const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [Color(0xFF1E1B4B), Color(0xFF312E81), Color(0xFF0F766E)],
        );
      case YuniArtScene.requestEvent:
        return const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [Color(0xFF3B0764), Color(0xFF7E22CE), Color(0xFFEA580C)],
        );
      case YuniArtScene.addHardware:
        return const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [Color(0xFF0F172A), Color(0xFF1E293B), Color(0xFF0369A1)],
        );
      case YuniArtScene.bookGear:
        return const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [Color(0xFF132A24), Color(0xFF0F766E), Color(0xFF4338CA)],
        );
    }
  }

  void _paintSquadConstellation(Canvas canvas, Size size) {
    final angle = t * 2 * math.pi;
    final nodes = [
      Offset(size.width * 0.72 + math.sin(angle) * 10, size.height * 0.25),
      Offset(size.width * 0.88, size.height * 0.42 + math.cos(angle) * 8),
      Offset(size.width * 0.64, size.height * 0.56 + math.sin(angle * 2) * 6),
      Offset(size.width * 0.84 + math.cos(angle) * 7, size.height * 0.68),
    ];

    final linePaint = Paint()
      ..color = const Color(0xFF6EE7B7).withValues(alpha: 0.35)
      ..strokeWidth = 1.6;
    for (var i = 0; i < nodes.length - 1; i++) {
      canvas.drawLine(nodes[i], nodes[i + 1], linePaint);
    }
    canvas.drawLine(nodes.first, nodes.last, linePaint);

    for (var i = 0; i < nodes.length; i++) {
      canvas.drawCircle(
        nodes[i],
        12 + math.sin(angle + i) * 3,
        Paint()..color = const Color(0xFF34D399).withValues(alpha: 0.18),
      );
      canvas.drawCircle(
        nodes[i],
        4.5,
        Paint()..color = i.isEven ? const Color(0xFF6EE7B7) : const Color(0xFFFDE047),
      );
    }
  }

  void _paintAuroraStage(Canvas canvas, Size size) {
    final angle = t * 2 * math.pi;
    // Diagonal aurora light beams
    for (var i = 0; i < 3; i++) {
      final shift = math.sin(angle + i * 1.4) * 18;
      final path = Path()
        ..moveTo(size.width * (0.55 + i * 0.14) + shift, size.height)
        ..lineTo(size.width * (0.72 + i * 0.14) + shift, 0)
        ..lineTo(size.width * (0.82 + i * 0.14) + shift, 0)
        ..lineTo(size.width * (0.65 + i * 0.14) + shift, size.height)
        ..close();
      canvas.drawPath(
        path,
        Paint()..color = Colors.white.withValues(alpha: 0.08 + i * 0.03),
      );
    }

    // Rising sparkle stars
    for (var i = 0; i < 6; i++) {
      final prog = (t + i / 6.0) % 1.0;
      final x = size.width * (0.52 + (i * 0.08));
      final y = size.height * (0.85 - prog * 0.72);
      final alpha = math.sin(prog * math.pi);
      canvas.drawCircle(
        Offset(x, y),
        2.5 + (i % 2),
        Paint()..color = const Color(0xFFFDE68A).withValues(alpha: alpha * 0.85),
      );
    }
  }

  void _paintMakerCircuit(Canvas canvas, Size size) {
    final angle = t * 2 * math.pi;
    final tracePaint = Paint()
      ..color = const Color(0xFF38BDF8).withValues(alpha: 0.28)
      ..strokeWidth = 1.6
      ..style = PaintingStyle.stroke;

    final p1 = Path()
      ..moveTo(size.width * 0.55, size.height * 0.25)
      ..lineTo(size.width * 0.70, size.height * 0.25)
      ..lineTo(size.width * 0.76, size.height * 0.40)
      ..lineTo(size.width * 0.94, size.height * 0.40);
    canvas.drawPath(p1, tracePaint);

    final p2 = Path()
      ..moveTo(size.width * 0.62, size.height * 0.65)
      ..lineTo(size.width * 0.78, size.height * 0.65)
      ..lineTo(size.width * 0.86, size.height * 0.52);
    canvas.drawPath(p2, tracePaint);

    // Gently rotating holographic microchip cube
    final center = Offset(size.width * 0.82, size.height * 0.44);
    canvas.save();
    canvas.translate(center.dx, center.dy + math.sin(angle) * 5);
    canvas.rotate(math.sin(angle * 0.5) * 0.22);
    final box = Rect.fromCenter(center: Offset.zero, width: 42, height: 42);
    canvas.drawRRect(
      RRect.fromRectAndRadius(box, const Radius.circular(10)),
      Paint()
        ..color = const Color(0xFF38BDF8).withValues(alpha: 0.22)
        ..style = PaintingStyle.fill,
    );
    canvas.drawRRect(
      RRect.fromRectAndRadius(box, const Radius.circular(10)),
      Paint()
        ..color = const Color(0xFF7DD3FC)
        ..strokeWidth = 2
        ..style = PaintingStyle.stroke,
    );
    canvas.drawCircle(
      Offset.zero,
      7 + math.sin(angle * 2) * 1.5,
      Paint()..color = const Color(0xFFFDE047),
    );
    canvas.restore();
  }

  void _paintOrbitalVault(Canvas canvas, Size size) {
    final angle = t * 2 * math.pi;
    final center = Offset(size.width * 0.82, size.height * 0.42);
    final ringPaint = Paint()
      ..color = Colors.white.withValues(alpha: 0.22)
      ..strokeWidth = 1.6
      ..style = PaintingStyle.stroke;

    canvas.drawCircle(center, 34, ringPaint);
    canvas.drawCircle(center, 54, ringPaint);

    final orb1 = Offset(
      center.dx + math.cos(angle) * 34,
      center.dy + math.sin(angle) * 34,
    );
    final orb2 = Offset(
      center.dx + math.cos(-angle * 0.7) * 54,
      center.dy + math.sin(-angle * 0.7) * 54,
    );
    canvas.drawCircle(orb1, 5, Paint()..color = const Color(0xFF6EE7B7));
    canvas.drawCircle(orb2, 4, Paint()..color = const Color(0xFFFDE047));
    canvas.drawCircle(
      center,
      10,
      Paint()..color = const Color(0xFF34D399).withValues(alpha: 0.85),
    );
  }

  @override
  bool shouldRepaint(covariant _SceneArtPainter oldDelegate) =>
      oldDelegate.t != t || oldDelegate.scene != scene;
}
