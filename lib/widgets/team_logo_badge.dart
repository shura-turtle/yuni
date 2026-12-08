import 'package:flutter/material.dart';

import '../theme/yuni_theme.dart';

/// Semantic color set for a team category. Used by both the logo fallback
/// gradient and the category chips on the Teams surfaces.
class TeamCategoryColors {
  final Color accent;
  final Color soft;
  final Color cardBorder;
  final List<Color> gradient;
  final List<Color> cardGradient;

  const TeamCategoryColors({
    required this.accent,
    required this.soft,
    required this.cardBorder,
    required this.gradient,
    required this.cardGradient,
  });

  static const Map<String, TeamCategoryColors> _palettes =
      <String, TeamCategoryColors>{
    'hackathon': TeamCategoryColors(
      accent: Color(0xFF236AC0),
      soft: Color(0xFFE0F2FE),
      cardBorder: Color(0xFF70EAFF),
      gradient: <Color>[Color(0xFF48688B), Color(0xFF6E99B9), Color(0xFF9DC8DC)],
      cardGradient: <Color>[Color(0xFFEEF6FF), Color(0xFFF8FBFF)],
    ),
    'esports': TeamCategoryColors(
      accent: Color(0xFF6334BD),
      soft: Color(0xFFF3E8FF),
      cardBorder: Color(0xFFE7A0FF),
      gradient: <Color>[Color(0xFF67588D), Color(0xFF9278BD), Color(0xFFC1A8DF)],
      cardGradient: <Color>[Color(0xFFF5F3FF), Color(0xFFFAF5FF)],
    ),
    'robotics': TeamCategoryColors(
      accent: Color(0xFF087D86),
      soft: Color(0xFFCCFBF1),
      cardBorder: Color(0xFF69F4DC),
      gradient: <Color>[Color(0xFF417682), Color(0xFF59A9A7), Color(0xFF8BD1C7)],
      cardGradient: <Color>[Color(0xFFECFEFF), Color(0xFFF7FEFF)],
    ),
    'startup': TeamCategoryColors(
      accent: Color(0xFFA33C50),
      soft: Color(0xFFFFEDD5),
      cardBorder: Color(0xFFFFD18A),
      gradient: <Color>[Color(0xFFB85275), Color(0xFFEF7D7C), Color(0xFFFFB18E)],
      cardGradient: <Color>[Color(0xFFFFF7ED), Color(0xFFFFF1F2)],
    ),
    'design': TeamCategoryColors(
      accent: Color(0xFFA72C70),
      soft: Color(0xFFFCE7F3),
      cardBorder: Color(0xFFFFAFD6),
      gradient: <Color>[Color(0xFF80566E), Color(0xFFB96E95), Color(0xFFE7A1BB)],
      cardGradient: <Color>[Color(0xFFFDF2F8), Color(0xFFFFFAFD)],
    ),
    'study': TeamCategoryColors(
      accent: Color(0xFF20744D),
      soft: Color(0xFFD1FAE5),
      cardBorder: Color(0xFFA2FFD0),
      gradient: <Color>[Color(0xFF477568), Color(0xFF6EAC84), Color(0xFFA2D49D)],
      cardGradient: <Color>[Color(0xFFECFDF5), Color(0xFFF7FEFB)],
    ),
    'custom': TeamCategoryColors(
      accent: Color(0xFF75500D),
      soft: Color(0xFFFEF3C7),
      cardBorder: Color(0xFFFFF0A0),
      gradient: <Color>[Color(0xFFAE8B3D), Color(0xFFEDC154), Color(0xFFFFE584)],
      cardGradient: <Color>[Color(0xFFFFFBEB), Color(0xFFFFFDF7)],
    ),
  };

  static const List<TeamCategoryColors> _customPalettes = <TeamCategoryColors>[
    TeamCategoryColors(
      accent: Color(0xFF7C3AED),
      soft: Color(0xFFEDE9FE),
      cardBorder: Color(0xFFDDD6FE),
      gradient: <Color>[Color(0xFF7C3AED), Color(0xFF38BDF8)],
      cardGradient: <Color>[Color(0xFFF5F3FF), Color(0xFFF0F9FF)],
    ),
    TeamCategoryColors(
      accent: Color(0xFFEA580C),
      soft: Color(0xFFFFEDD5),
      cardBorder: Color(0xFFFED7AA),
      gradient: <Color>[Color(0xFFF97316), Color(0xFFF43F5E)],
      cardGradient: <Color>[Color(0xFFFFF7ED), Color(0xFFFFF1F2)],
    ),
    TeamCategoryColors(
      accent: Color(0xFF0D9488),
      soft: Color(0xFFCCFBF1),
      cardBorder: Color(0xFF99F6E4),
      gradient: <Color>[Color(0xFF14B8A6), Color(0xFF84CC16)],
      cardGradient: <Color>[Color(0xFFF0FDFA), Color(0xFFF7FEE7)],
    ),
    TeamCategoryColors(
      accent: Color(0xFF0284C7),
      soft: Color(0xFFE0F2FE),
      cardBorder: Color(0xFFBAE6FD),
      gradient: <Color>[Color(0xFF0EA5E9), Color(0xFF818CF8)],
      cardGradient: <Color>[Color(0xFFF0F9FF), Color(0xFFEEF2FF)],
    ),
  ];

  static TeamCategoryColors of(String category) {
    final key = category.trim().toLowerCase();
    final preset = _palettes[key];
    if (preset != null) return preset;
    final idx = key.hashCode.abs() % _customPalettes.length;
    return _customPalettes[idx];
  }
}

/// Sleek dark-to-vivid 3D sweeping ribbon card painter inspired by modern
/// metallic/glossy team cards, tinted uniquely per category.
class TeamRibbonCardPainter extends CustomPainter {
  final TeamCategoryColors colors;

  const TeamRibbonCardPainter({required this.colors});

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;
    final rect = Offset.zero & size;

    final c3 = colors.gradient.first;
    final c2 = colors.gradient.length > 2 ? colors.gradient[1] : colors.gradient.first;
    final c1 = colors.gradient.last;

    // Main category glass gradient (matching HTML linear-gradient 118deg)
    canvas.drawRect(
      rect,
      Paint()
        ..shader = LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          stops: const [0.0, 0.56, 1.0],
          colors: [
            c3.withValues(alpha: 0.96),
            c2.withValues(alpha: 0.96),
            c1.withValues(alpha: 0.96),
          ],
        ).createShader(rect),
    );

    // Subtle iridescent diagonal sheen
    canvas.drawRect(
      rect,
      Paint()
        ..shader = LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          stops: const [0.08, 0.28, 0.44, 0.62, 0.78],
          colors: [
            Colors.transparent,
            const Color(0xFFB8F6FF).withValues(alpha: 0.18),
            const Color(0xFFE2C7FF).withValues(alpha: 0.18),
            const Color(0xFFFFDCC7).withValues(alpha: 0.14),
            Colors.transparent,
          ],
        ).createShader(rect),
    );

    // Soft top-left & bottom-right specular glow
    canvas.drawCircle(
      Offset(w * 0.18, 0),
      w * 0.42,
      Paint()
        ..shader = RadialGradient(
          colors: [
            Colors.white.withValues(alpha: 0.34),
            Colors.white.withValues(alpha: 0.0),
          ],
        ).createShader(Rect.fromCircle(center: Offset(w * 0.18, 0), radius: w * 0.42)),
    );
    canvas.drawCircle(
      Offset(w * 0.94, h),
      w * 0.36,
      Paint()
        ..shader = RadialGradient(
          colors: [
            Colors.white.withValues(alpha: 0.20),
            Colors.white.withValues(alpha: 0.0),
          ],
        ).createShader(Rect.fromCircle(center: Offset(w * 0.94, h), radius: w * 0.36)),
    );

    // Subtle decorative 4-point sparkles
    final sparklePaint = Paint()..color = const Color(0xFFFFF1B8).withValues(alpha: 0.35);
    for (final pt in [
      Offset(w * 0.26, h * 0.16),
      Offset(w * 0.48, h * 0.26),
      Offset(w * 0.72, h * 0.12),
      Offset(w * 0.54, h * 0.80),
    ]) {
      final path = Path()
        ..moveTo(pt.dx, pt.dy - 6)
        ..lineTo(pt.dx + 2, pt.dy - 2)
        ..lineTo(pt.dx + 6, pt.dy)
        ..lineTo(pt.dx + 2, pt.dy + 2)
        ..lineTo(pt.dx, pt.dy + 6)
        ..lineTo(pt.dx - 2, pt.dy + 2)
        ..lineTo(pt.dx - 6, pt.dy)
        ..lineTo(pt.dx - 2, pt.dy - 2)
        ..close();
      canvas.drawPath(path, sparklePaint);
    }
  }

  @override
  bool shouldRepaint(covariant TeamRibbonCardPainter oldDelegate) =>
      oldDelegate.colors.accent != colors.accent;
}

/// Rounded team emblem.
///
/// Renders the remote [logoUrl] clipped to a rounded square. When the URL is
/// missing, empty, or fails to load, it falls back to a gradient badge that
/// shows the team's initials (1–2 uppercase letters).
class TeamLogoBadge extends StatelessWidget {
  final String teamName;
  final String? logoUrl;
  final String category;
  final double size;

  const TeamLogoBadge({
    super.key,
    required this.teamName,
    this.logoUrl,
    this.category = 'Hackathon',
    this.size = 52,
  });

  String get _initials {
    final words = teamName
        .trim()
        .split(RegExp(r'\s+'))
        .where((word) => word.isNotEmpty)
        .toList();
    if (words.isEmpty) return '?';
    if (words.length == 1) {
      final word = words.first;
      return word.length >= 2
          ? word.substring(0, 2).toUpperCase()
          : word[0].toUpperCase();
    }
    return '${words[0][0]}${words[1][0]}'.toUpperCase();
  }

  @override
  Widget build(BuildContext context) {
    final palette = TeamCategoryColors.of(category);
    final radius = size * 0.30;
    final trimmed = logoUrl?.trim() ?? '';
    final fallback = _InitialBadge(
      palette: palette,
      initials: _initials,
      size: size,
    );

    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(radius),
        boxShadow: <BoxShadow>[
          BoxShadow(
            color: palette.accent.withValues(alpha: 0.22),
            blurRadius: size * 0.26,
            offset: Offset(0, size * 0.08),
          ),
        ],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(radius),
        child: trimmed.isEmpty
            ? fallback
            : Image.network(
                trimmed,
                width: size,
                height: size,
                fit: BoxFit.cover,
                errorBuilder: (_, _, _) => fallback,
                loadingBuilder: (context, child, progress) =>
                    progress == null ? child : fallback,
              ),
      ),
    );
  }
}

class _InitialBadge extends StatelessWidget {
  final TeamCategoryColors palette;
  final String initials;
  final double size;

  const _InitialBadge({
    required this.palette,
    required this.initials,
    required this.size,
  });

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: palette.gradient,
        ),
      ),
      child: Stack(
        fit: StackFit.expand,
        children: <Widget>[
          Positioned(
            right: -size * 0.20,
            top: -size * 0.20,
            child: Container(
              width: size * 0.72,
              height: size * 0.72,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: Colors.white.withValues(alpha: 0.16),
              ),
            ),
          ),
          Center(
            child: Text(
              initials,
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: size * (initials.length > 1 ? 0.31 : 0.40),
                fontWeight: FontWeight.w800,
                letterSpacing: 0.4,
                height: 1,
                color: Colors.white,
                shadows: <Shadow>[
                  Shadow(
                    color: Colors.black.withValues(alpha: 0.18),
                    blurRadius: 6,
                    offset: const Offset(0, 1),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// Original procedural expressionist brushstroke art backdrop on a bright white
/// canvas (varied large, medium, and small painterly strokes & ink flicks).
class TeamsArtBackdrop extends StatelessWidget {
  const TeamsArtBackdrop({super.key});

  @override
  Widget build(BuildContext context) {
    return const Positioned.fill(
      child: IgnorePointer(
        child: CustomPaint(
          painter: _ExpressiveArtPainter(),
        ),
      ),
    );
  }
}

class _ExpressiveArtPainter extends CustomPainter {
  const _ExpressiveArtPainter();

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;

    // Bright crisp white canvas
    canvas.drawRect(
      Offset.zero & size,
      Paint()..color = const Color(0xFFFCFDFF),
    );

    void stroke(
      List<Offset> pts,
      Color color,
      double width,
      double alpha,
    ) {
      final p = Paint()
        ..color = color.withValues(alpha: alpha)
        ..style = PaintingStyle.stroke
        ..strokeWidth = width
        ..strokeCap = StrokeCap.round
        ..strokeJoin = StrokeJoin.round;
      final path = Path()..moveTo(pts[0].dx, pts[0].dy);
      if (pts.length == 3) {
        path.quadraticBezierTo(pts[1].dx, pts[1].dy, pts[2].dx, pts[2].dy);
      } else if (pts.length >= 4) {
        path.cubicTo(
          pts[1].dx,
          pts[1].dy,
          pts[2].dx,
          pts[2].dy,
          pts[3].dx,
          pts[3].dy,
        );
      } else {
        path.lineTo(pts[1].dx, pts[1].dy);
      }
      canvas.drawPath(path, p);
    }

    void dab(Offset center, double rx, double ry, Color color, double alpha) {
      canvas.drawOval(
        Rect.fromCenter(center: center, width: rx, height: ry),
        Paint()..color = color.withValues(alpha: alpha),
      );
    }

    // 1. Large sweeping background washes (softened)
    stroke(
      [Offset(-w * 0.05, h * 0.10), Offset(w * 0.35, h * 0.02), Offset(w * 0.65, h * 0.22), Offset(w * 1.05, h * 0.14)],
      const Color(0xFF38BDF8),
      34,
      0.14,
    );
    stroke(
      [Offset(-w * 0.04, h * 0.38), Offset(w * 0.30, h * 0.50), Offset(w * 0.72, h * 0.28), Offset(w * 1.06, h * 0.42)],
      const Color(0xFFF472B6),
      38,
      0.13,
    );
    stroke(
      [Offset(w * 0.05, h * 0.76), Offset(w * 0.42, h * 0.62), Offset(w * 0.75, h * 0.88), Offset(w * 1.04, h * 0.72)],
      const Color(0xFFA78BFA),
      36,
      0.13,
    );
    dab(Offset(w * 0.84, h * 0.16), 90, 62, const Color(0xFFFACC15), 0.16);
    dab(Offset(w * 0.18, h * 0.56), 110, 70, const Color(0xFF34D399), 0.13);
    dab(Offset(w * 0.52, h * 0.44), 76, 48, const Color(0xFFFDE047), 0.16);

    // 2. Medium expressive brushstrokes (varied angles & colors)
    stroke(
      [Offset(w * 0.12, h * 0.08), Offset(w * 0.34, h * 0.18), Offset(w * 0.56, h * 0.10)],
      const Color(0xFF22C55E),
      14,
      0.18,
    );
    stroke(
      [Offset(w * 0.58, h * 0.24), Offset(w * 0.78, h * 0.30), Offset(w * 0.96, h * 0.21)],
      const Color(0xFFEF4444),
      12,
      0.16,
    );
    stroke(
      [Offset(w * 0.04, h * 0.30), Offset(w * 0.22, h * 0.42), Offset(w * 0.44, h * 0.35)],
      const Color(0xFF2563EB),
      15,
      0.16,
    );
    stroke(
      [Offset(w * 0.48, h * 0.54), Offset(w * 0.72, h * 0.48), Offset(w * 0.94, h * 0.60)],
      const Color(0xFFEC4899),
      13,
      0.16,
    );
    stroke(
      [Offset(w * 0.10, h * 0.66), Offset(w * 0.32, h * 0.74), Offset(w * 0.50, h * 0.65)],
      const Color(0xFFF97316),
      12,
      0.17,
    );
    stroke(
      [Offset(w * 0.54, h * 0.80), Offset(w * 0.78, h * 0.73), Offset(w * 0.95, h * 0.86)],
      const Color(0xFF06B6D4),
      16,
      0.16,
    );

    // 3. Small crisp sketchy ink flicks & accent scribbles (big & small mix)
    stroke(
      [Offset(w * 0.24, h * 0.05), Offset(w * 0.38, h * 0.12), Offset(w * 0.46, h * 0.07)],
      const Color(0xFF0F172A),
      3.2,
      0.18,
    );
    stroke(
      [Offset(w * 0.70, h * 0.12), Offset(w * 0.86, h * 0.19)],
      const Color(0xFF0F172A),
      2.6,
      0.16,
    );
    stroke(
      [Offset(w * 0.08, h * 0.46), Offset(w * 0.26, h * 0.49), Offset(w * 0.36, h * 0.44)],
      const Color(0xFF1E293B),
      3.0,
      0.17,
    );
    stroke(
      [Offset(w * 0.62, h * 0.62), Offset(w * 0.76, h * 0.58), Offset(w * 0.88, h * 0.66)],
      const Color(0xFF0F172A),
      2.8,
      0.16,
    );
    stroke(
      [Offset(w * 0.20, h * 0.84), Offset(w * 0.35, h * 0.91), Offset(w * 0.48, h * 0.85)],
      const Color(0xFFDC2626),
      3.5,
      0.18,
    );
    stroke(
      [Offset(w * 0.74, h * 0.90), Offset(w * 0.88, h * 0.95)],
      const Color(0xFF4F46E5),
      3.0,
      0.18,
    );

    // Tiny paint flecks
    dab(Offset(w * 0.15, h * 0.21), 10, 7, const Color(0xFFEF4444), 0.22);
    dab(Offset(w * 0.66, h * 0.36), 8, 8, const Color(0xFFFACC15), 0.28);
    dab(Offset(w * 0.38, h * 0.58), 11, 7, const Color(0xFF38BDF8), 0.24);
    dab(Offset(w * 0.82, h * 0.70), 9, 6, const Color(0xFFA855F7), 0.22);
    dab(Offset(w * 0.28, h * 0.92), 12, 8, const Color(0xFF10B981), 0.22);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
