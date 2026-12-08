import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../theme/yuni_theme.dart';

/// 100% local offline mini-arcade hub with high scores persisted on-device via
/// SharedPreferences (no server or Supabase calls).
class ArcadeScreen extends StatefulWidget {
  const ArcadeScreen({super.key});

  @override
  State<ArcadeScreen> createState() => _ArcadeScreenState();
}

class _ArcadeScreenState extends State<ArcadeScreen> {
  static const _kSnakeKey = 'arcade_high_snake';
  static const _kFlappyKey = 'arcade_high_flappy';
  static const _k2048Key = 'arcade_high_2048';

  int _snakeBest = 0;
  int _flappyBest = 0;
  int _best2048 = 0;

  @override
  void initState() {
    super.initState();
    _loadScores();
  }

  Future<void> _loadScores() async {
    final prefs = await SharedPreferences.getInstance();
    if (!mounted) return;
    setState(() {
      _snakeBest = prefs.getInt(_kSnakeKey) ?? 0;
      _flappyBest = prefs.getInt(_kFlappyKey) ?? 0;
      _best2048 = prefs.getInt(_k2048Key) ?? 0;
    });
  }

  Future<void> _openGame(Widget page) async {
    await Navigator.of(context).push<void>(
      MaterialPageRoute<void>(builder: (_) => page),
    );
    await _loadScores();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: YuniColors.paper,
      appBar: AppBar(
        backgroundColor: Colors.white,
        surfaceTintColor: Colors.white,
        title: const Text(
          'Yuni Arcade',
          style: TextStyle(fontWeight: FontWeight.w800, fontSize: 18),
        ),
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 16, 16, 32),
        children: [
          Container(
            padding: const EdgeInsets.all(18),
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [Color(0xFF312E81), Color(0xFF4F46E5), Color(0xFF7C3AED)],
              ),
              borderRadius: BorderRadius.circular(22),
              boxShadow: [
                BoxShadow(
                  color: const Color(0xFF4F46E5).withValues(alpha: 0.25),
                  blurRadius: 20,
                  offset: const Offset(0, 10),
                ),
              ],
            ),
            child: Row(
              children: [
                Container(
                  width: 54,
                  height: 54,
                  decoration: BoxDecoration(
                    color: Colors.white.withValues(alpha: 0.16),
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(
                      color: Colors.white.withValues(alpha: 0.3),
                    ),
                  ),
                  child: const Icon(
                    Icons.sports_esports_rounded,
                    color: Colors.white,
                    size: 28,
                  ),
                ),
                const SizedBox(width: 14),
                const Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Campus Mini Arcade',
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.w900,
                          color: Colors.white,
                        ),
                      ),
                      SizedBox(height: 3),
                      Text(
                        'Play offline anytime · High scores saved locally on your device.',
                        style: TextStyle(
                          fontSize: 12,
                          color: Color(0xFFE0E7FF),
                          height: 1.35,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 18),
          _ArcadeGameCard(
            title: 'Yuni Snake',
            subtitle: 'Retro 16×16 pixel snake · Eat gems & grow!',
            bestScore: _snakeBest,
            accent: const Color(0xFF059669),
            gradient: const [Color(0xFFECFDF5), Color(0xFFD1FAE5)],
            logo: _ArcadeGameLogo(kind: 0),
            onPlay: () => _openGame(const _YuniSnakePage()),
          ),
          const SizedBox(height: 12),
          _ArcadeGameCard(
            title: 'Flappy Yuni',
            subtitle: 'One-tap reflex flight through campus gates.',
            bestScore: _flappyBest,
            accent: const Color(0xFF0284C7),
            gradient: const [Color(0xFFF0F9FF), Color(0xFFE0F2FE)],
            logo: _ArcadeGameLogo(kind: 1),
            onPlay: () => _openGame(const _FlappyYuniPage()),
          ),
          const SizedBox(height: 12),
          _ArcadeGameCard(
            title: '2048 Yuni',
            subtitle: 'Swipe & merge pixel tiles to reach 2048!',
            bestScore: _best2048,
            accent: const Color(0xFFD97706),
            gradient: const [Color(0xFFFFFBEB), Color(0xFFFEF3C7)],
            logo: _ArcadeGameLogo(kind: 2),
            onPlay: () => _openGame(const _Yuni2048Page()),
          ),
        ],
      ),
    );
  }
}

class _ArcadeGameCard extends StatelessWidget {
  final String title;
  final String subtitle;
  final int bestScore;
  final Color accent;
  final List<Color> gradient;
  final Widget logo;
  final VoidCallback onPlay;

  const _ArcadeGameCard({
    required this.title,
    required this.subtitle,
    required this.bestScore,
    required this.accent,
    required this.gradient,
    required this.logo,
    required this.onPlay,
  });

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        borderRadius: BorderRadius.circular(20),
        onTap: onPlay,
        child: Container(
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: gradient,
            ),
            borderRadius: BorderRadius.circular(20),
            border: Border.all(color: accent.withValues(alpha: 0.28)),
          ),
          child: Row(
            children: [
              logo,
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: const TextStyle(
                        fontSize: 16.5,
                        fontWeight: FontWeight.w900,
                        color: YuniColors.ink,
                      ),
                    ),
                    const SizedBox(height: 3),
                    Text(
                      subtitle,
                      style: const TextStyle(
                        fontSize: 12,
                        color: YuniColors.mutedInk,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 9,
                        vertical: 4,
                      ),
                      decoration: BoxDecoration(
                        color: Colors.white.withValues(alpha: 0.85),
                        borderRadius: BorderRadius.circular(99),
                      ),
                      child: Text(
                        'Best: $bestScore',
                        style: TextStyle(
                          fontSize: 11,
                          fontWeight: FontWeight.w800,
                          color: accent,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              FilledButton(
                onPressed: onPlay,
                style: FilledButton.styleFrom(
                  backgroundColor: accent,
                  padding: const EdgeInsets.symmetric(
                    horizontal: 14,
                    vertical: 10,
                  ),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
                child: const Text(
                  'Play',
                  style: TextStyle(fontWeight: FontWeight.w800),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _ArcadeGameLogo extends StatelessWidget {
  final int kind; // 0 = Snake, 1 = Flappy, 2 = 2048

  const _ArcadeGameLogo({required this.kind});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 64,
      height: 64,
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: YuniColors.ink.withValues(alpha: 0.08),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: CustomPaint(painter: _ArcadeLogoPainter(kind)),
    );
  }
}

class _ArcadeLogoPainter extends CustomPainter {
  final int kind;

  const _ArcadeLogoPainter(this.kind);

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;
    if (kind == 0) {
      // Pixel snake + red gem
      final snakePaint = Paint()..color = const Color(0xFF10B981);
      final headPaint = Paint()..color = const Color(0xFF047857);
      for (final pos in [
        Offset(w * 0.20, h * 0.62),
        Offset(w * 0.34, h * 0.62),
        Offset(w * 0.34, h * 0.44),
        Offset(w * 0.48, h * 0.44),
      ]) {
        canvas.drawRRect(
          RRect.fromRectAndRadius(
            Rect.fromCenter(center: pos, width: 10, height: 10),
            const Radius.circular(2.5),
          ),
          snakePaint,
        );
      }
      canvas.drawRRect(
        RRect.fromRectAndRadius(
          Rect.fromCenter(center: Offset(w * 0.62, h * 0.44), width: 11, height: 11),
          const Radius.circular(3),
        ),
        headPaint,
      );
      canvas.drawCircle(
        Offset(w * 0.76, h * 0.28),
        5,
        Paint()..color = const Color(0xFFEF4444),
      );
    } else if (kind == 1) {
      // Cute pixel bird + wing
      canvas.drawRRect(
        RRect.fromRectAndRadius(
          Rect.fromCenter(center: Offset(w * 0.48, h * 0.50), width: 26, height: 22),
          const Radius.circular(8),
        ),
        Paint()..color = const Color(0xFF38BDF8),
      );
      canvas.drawRRect(
        RRect.fromRectAndRadius(
          Rect.fromCenter(center: Offset(w * 0.42, h * 0.54), width: 12, height: 9),
          const Radius.circular(4),
        ),
        Paint()..color = Colors.white,
      );
      canvas.drawCircle(
        Offset(w * 0.58, h * 0.44),
        3,
        Paint()..color = const Color(0xFF0F172A),
      );
      canvas.drawRRect(
        RRect.fromRectAndRadius(
          Rect.fromLTWH(w * 0.66, h * 0.48, 10, 6),
          const Radius.circular(2),
        ),
        Paint()..color = const Color(0xFFF59E0B),
      );
    } else {
      // 2048 mini 2x2 tiles
      final colors = [
        const Color(0xFFFDE68A),
        const Color(0xFFFDBA74),
        const Color(0xFFFCA5A5),
        const Color(0xFFF59E0B),
      ];
      final rects = [
        Rect.fromLTWH(w * 0.16, h * 0.16, w * 0.30, h * 0.30),
        Rect.fromLTWH(w * 0.54, h * 0.16, w * 0.30, h * 0.30),
        Rect.fromLTWH(w * 0.16, h * 0.54, w * 0.30, h * 0.30),
        Rect.fromLTWH(w * 0.54, h * 0.54, w * 0.30, h * 0.30),
      ];
      for (var i = 0; i < 4; i++) {
        canvas.drawRRect(
          RRect.fromRectAndRadius(rects[i], const Radius.circular(5)),
          Paint()..color = colors[i],
        );
      }
    }
  }

  @override
  bool shouldRepaint(covariant _ArcadeLogoPainter oldDelegate) =>
      oldDelegate.kind != kind;
}

// ===========================================================================
// GAME 1 — Yuni Snake (16x16 grid, swipe + D-pad, local SharedPreferences)
// ===========================================================================

enum _Dir { up, down, left, right }

class _YuniSnakePage extends StatefulWidget {
  const _YuniSnakePage();

  @override
  State<_YuniSnakePage> createState() => _YuniSnakePageState();
}

class _YuniSnakePageState extends State<_YuniSnakePage> {
  static const int _grid = 16;
  static const String _bestKey = 'arcade_high_snake';

  final _rng = math.Random();
  List<math.Point<int>> _snake = const [];
  math.Point<int> _food = const math.Point(10, 8);
  _Dir _dir = _Dir.right;
  _Dir _nextDir = _Dir.right;
  int _score = 0;
  int _best = 0;
  bool _gameOver = false;
  Timer? _timer;

  @override
  void initState() {
    super.initState();
    _loadBest();
    _startNewGame();
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  Future<void> _loadBest() async {
    final prefs = await SharedPreferences.getInstance();
    if (!mounted) return;
    setState(() => _best = prefs.getInt(_bestKey) ?? 0);
  }

  Future<void> _saveBestIfNeeded(int score) async {
    if (score <= _best) return;
    setState(() => _best = score);
    final prefs = await SharedPreferences.getInstance();
    await prefs.setInt(_bestKey, score);
  }

  void _startNewGame() {
    _timer?.cancel();
    _snake = const [
      math.Point(5, 8),
      math.Point(4, 8),
      math.Point(3, 8),
    ];
    _dir = _Dir.right;
    _nextDir = _Dir.right;
    _score = 0;
    _gameOver = false;
    _spawnFood();
    _scheduleTimer();
    setState(() {});
  }

  void _scheduleTimer() {
    _timer?.cancel();
    final ms = (210 - (_score ~/ 2) * 8).clamp(95, 210);
    _timer = Timer.periodic(Duration(milliseconds: ms), (_) => _tick());
  }

  void _spawnFood() {
    final occupied = _snake.toSet();
    final free = <math.Point<int>>[];
    for (var y = 0; y < _grid; y++) {
      for (var x = 0; x < _grid; x++) {
        final p = math.Point(x, y);
        if (!occupied.contains(p)) free.add(p);
      }
    }
    if (free.isNotEmpty) {
      _food = free[_rng.nextInt(free.length)];
    }
  }

  void _setDir(_Dir d) {
    if ((_dir == _Dir.up && d == _Dir.down) ||
        (_dir == _Dir.down && d == _Dir.up) ||
        (_dir == _Dir.left && d == _Dir.right) ||
        (_dir == _Dir.right && d == _Dir.left)) {
      return;
    }
    _nextDir = d;
  }

  void _tick() {
    if (!mounted || _gameOver) return;
    _dir = _nextDir;
    final head = _snake.first;
    final next = switch (_dir) {
      _Dir.up => math.Point(head.x, head.y - 1),
      _Dir.down => math.Point(head.x, head.y + 1),
      _Dir.left => math.Point(head.x - 1, head.y),
      _Dir.right => math.Point(head.x + 1, head.y),
    };

    if (next.x < 0 ||
        next.x >= _grid ||
        next.y < 0 ||
        next.y >= _grid ||
        _snake.contains(next)) {
      _timer?.cancel();
      setState(() => _gameOver = true);
      _saveBestIfNeeded(_score);
      return;
    }

    final grew = next == _food;
    final updated = <math.Point<int>>[next, ..._snake];
    if (!grew) updated.removeLast();

    setState(() {
      _snake = updated;
      if (grew) {
        _score += 10;
        _spawnFood();
        _scheduleTimer();
      }
    });
    if (grew) _saveBestIfNeeded(_score);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF0F172A),
      appBar: AppBar(
        backgroundColor: const Color(0xFF0F172A),
        foregroundColor: Colors.white,
        title: const Text('Yuni Snake', style: TextStyle(fontWeight: FontWeight.w800)),
        actions: [
          IconButton(
            tooltip: 'Restart',
            icon: const Icon(Icons.refresh_rounded),
            onPressed: _startNewGame,
          ),
        ],
      ),
      body: SafeArea(
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 8),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  _scoreChip('SCORE', _score, const Color(0xFF10B981)),
                  _scoreChip('BEST', _best, const Color(0xFFFBBF24)),
                ],
              ),
            ),
            Expanded(
              child: Center(
                child: AspectRatio(
                  aspectRatio: 1,
                  child: GestureDetector(
                    onVerticalDragUpdate: (d) {
                      if (d.delta.dy < -4) _setDir(_Dir.up);
                      if (d.delta.dy > 4) _setDir(_Dir.down);
                    },
                    onHorizontalDragUpdate: (d) {
                      if (d.delta.dx < -4) _setDir(_Dir.left);
                      if (d.delta.dx > 4) _setDir(_Dir.right);
                    },
                    child: Container(
                      margin: const EdgeInsets.all(14),
                      decoration: BoxDecoration(
                        color: const Color(0xFF1E293B),
                        borderRadius: BorderRadius.circular(18),
                        border: Border.all(
                          color: const Color(0xFF334155),
                          width: 2,
                        ),
                      ),
                      child: Stack(
                        children: [
                          CustomPaint(
                            size: Size.infinite,
                            painter: _SnakePainter(
                              grid: _grid,
                              snake: _snake,
                              food: _food,
                            ),
                          ),
                          if (_gameOver)
                            Container(
                              decoration: BoxDecoration(
                                color: Colors.black.withValues(alpha: 0.68),
                                borderRadius: BorderRadius.circular(16),
                              ),
                              child: Center(
                                child: Column(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    const Text(
                                      'GAME OVER',
                                      style: TextStyle(
                                        fontSize: 24,
                                        fontWeight: FontWeight.w900,
                                        color: Colors.white,
                                      ),
                                    ),
                                    const SizedBox(height: 6),
                                    Text(
                                      'Score: $_score · Best: $_best',
                                      style: const TextStyle(
                                        color: Color(0xFFA7F3D0),
                                        fontWeight: FontWeight.w700,
                                      ),
                                    ),
                                    const SizedBox(height: 14),
                                    FilledButton.icon(
                                      onPressed: _startNewGame,
                                      style: FilledButton.styleFrom(
                                        backgroundColor: const Color(0xFF10B981),
                                      ),
                                      icon: const Icon(Icons.replay_rounded),
                                      label: const Text('Play Again'),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            ),
            // D-Pad controls
            Padding(
              padding: const EdgeInsets.only(bottom: 16),
              child: Column(
                children: [
                  _padBtn(Icons.keyboard_arrow_up_rounded, () => _setDir(_Dir.up)),
                  const SizedBox(height: 4),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      _padBtn(Icons.keyboard_arrow_left_rounded, () => _setDir(_Dir.left)),
                      const SizedBox(width: 44),
                      _padBtn(Icons.keyboard_arrow_right_rounded, () => _setDir(_Dir.right)),
                    ],
                  ),
                  const SizedBox(height: 4),
                  _padBtn(Icons.keyboard_arrow_down_rounded, () => _setDir(_Dir.down)),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _padBtn(IconData icon, VoidCallback onTap) {
    return Material(
      color: const Color(0xFF1E293B),
      borderRadius: BorderRadius.circular(14),
      child: InkWell(
        borderRadius: BorderRadius.circular(14),
        onTap: onTap,
        child: SizedBox(
          width: 54,
          height: 44,
          child: Icon(icon, color: Colors.white, size: 28),
        ),
      ),
    );
  }
}

class _SnakePainter extends CustomPainter {
  final int grid;
  final List<math.Point<int>> snake;
  final math.Point<int> food;

  const _SnakePainter({
    required this.grid,
    required this.snake,
    required this.food,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final cellW = size.width / grid;
    final cellH = size.height / grid;

    // Food gem
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTWH(
          food.x * cellW + 2,
          food.y * cellH + 2,
          cellW - 4,
          cellH - 4,
        ),
        const Radius.circular(5),
      ),
      Paint()..color = const Color(0xFFF43F5E),
    );

    // Snake segments
    for (var i = 0; i < snake.length; i++) {
      final p = snake[i];
      canvas.drawRRect(
        RRect.fromRectAndRadius(
          Rect.fromLTWH(
            p.x * cellW + 1.5,
            p.y * cellH + 1.5,
            cellW - 3,
            cellH - 3,
          ),
          const Radius.circular(4),
        ),
        Paint()
          ..color = i == 0
              ? const Color(0xFF34D399)
              : const Color(0xFF10B981).withValues(alpha: 0.85),
      );
    }
  }

  @override
  bool shouldRepaint(covariant _SnakePainter old) => true;
}

// ===========================================================================
// GAME 2 — Flappy Yuni (60fps tap-to-fly, local SharedPreferences)
// ===========================================================================

class _FlappyYuniPage extends StatefulWidget {
  const _FlappyYuniPage();

  @override
  State<_FlappyYuniPage> createState() => _FlappyYuniPageState();
}

class _FlappyYuniPageState extends State<_FlappyYuniPage> {
  static const String _bestKey = 'arcade_high_flappy';
  final _rng = math.Random();

  double _birdY = 0.0; // -1 (top) .. 1 (bottom)
  double _velocity = 0.0;
  double _pipeX = 1.2;
  double _gapY = 0.0;
  int _score = 0;
  int _best = 0;
  bool _started = false;
  bool _gameOver = false;
  bool _scoredPipe = false;
  Timer? _timer;

  @override
  void initState() {
    super.initState();
    _loadBest();
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  Future<void> _loadBest() async {
    final prefs = await SharedPreferences.getInstance();
    if (!mounted) return;
    setState(() => _best = prefs.getInt(_bestKey) ?? 0);
  }

  Future<void> _saveBest(int s) async {
    if (s <= _best) return;
    setState(() => _best = s);
    final prefs = await SharedPreferences.getInstance();
    await prefs.setInt(_bestKey, s);
  }

  void _reset() {
    _timer?.cancel();
    setState(() {
      _birdY = 0.0;
      _velocity = 0.0;
      _pipeX = 1.2;
      _gapY = 0.0;
      _score = 0;
      _started = false;
      _gameOver = false;
      _scoredPipe = false;
    });
  }

  void _flap() {
    if (_gameOver) {
      _reset();
      return;
    }
    if (!_started) {
      _started = true;
      _timer?.cancel();
      _timer = Timer.periodic(const Duration(milliseconds: 16), (_) => _tick());
    }
    setState(() {
      _velocity = -0.028;
    });
  }

  void _tick() {
    if (!mounted || _gameOver || !_started) return;
    _velocity += 0.00145;
    _birdY += _velocity;
    _pipeX -= 0.017;

    if (_pipeX < -1.2) {
      _pipeX = 1.2;
      _gapY = (_rng.nextDouble() * 0.9) - 0.45;
      _scoredPipe = false;
    }

    if (!_scoredPipe && _pipeX < -0.25) {
      _scoredPipe = true;
      _score += 1;
      _saveBest(_score);
    }

    // Collision check
    final hitBounds = _birdY > 0.94 || _birdY < -0.94;
    final inPipeX = _pipeX > -0.36 && _pipeX < -0.10;
    final hitPipe = inPipeX && (_birdY < _gapY - 0.25 || _birdY > _gapY + 0.25);

    if (hitBounds || hitPipe) {
      _timer?.cancel();
      setState(() => _gameOver = true);
      _saveBest(_score);
      return;
    }

    setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF0C4A6E),
      appBar: AppBar(
        backgroundColor: const Color(0xFF0C4A6E),
        foregroundColor: Colors.white,
        title: const Text('Flappy Yuni', style: TextStyle(fontWeight: FontWeight.w800)),
        actions: [
          IconButton(icon: const Icon(Icons.refresh_rounded), onPressed: _reset),
        ],
      ),
      body: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: _flap,
        child: Stack(
          children: [
            CustomPaint(
              size: Size.infinite,
              painter: _FlappyPainter(
                birdY: _birdY,
                pipeX: _pipeX,
                gapY: _gapY,
              ),
            ),
            Positioned(
              top: 14,
              left: 18,
              right: 18,
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  _scoreChip('SCORE', _score, const Color(0xFF38BDF8)),
                  _scoreChip('BEST', _best, const Color(0xFFFBBF24)),
                ],
              ),
            ),
            if (!_started && !_gameOver)
              const Center(
                child: Text(
                  'TAP TO FLY!',
                  style: TextStyle(
                    fontSize: 22,
                    fontWeight: FontWeight.w900,
                    color: Colors.white,
                    letterSpacing: 1.2,
                  ),
                ),
              ),
            if (_gameOver)
              Container(
                color: Colors.black.withValues(alpha: 0.55),
                child: Center(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Text(
                        'CRASHED!',
                        style: TextStyle(
                          fontSize: 26,
                          fontWeight: FontWeight.w900,
                          color: Colors.white,
                        ),
                      ),
                      const SizedBox(height: 6),
                      Text(
                        'Score: $_score · Best: $_best',
                        style: const TextStyle(
                          color: Color(0xFFBAE6FD),
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      const SizedBox(height: 14),
                      FilledButton.icon(
                        onPressed: _reset,
                        style: FilledButton.styleFrom(
                          backgroundColor: const Color(0xFF38BDF8),
                          foregroundColor: const Color(0xFF0F172A),
                        ),
                        icon: const Icon(Icons.replay_rounded),
                        label: const Text(
                          'Tap to Retry',
                          style: TextStyle(fontWeight: FontWeight.w800),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

class _FlappyPainter extends CustomPainter {
  final double birdY;
  final double pipeX;
  final double gapY;

  const _FlappyPainter({
    required this.birdY,
    required this.pipeX,
    required this.gapY,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;

    // Pipe
    final px = (pipeX + 1) * 0.5 * w;
    final pipeW = w * 0.14;
    final gapCenter = (gapY + 1) * 0.5 * h;
    final halfGap = h * 0.13;
    final pipePaint = Paint()..color = const Color(0xFF10B981);

    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTWH(px - pipeW / 2, 0, pipeW, (gapCenter - halfGap).clamp(0, h)),
        const Radius.circular(8),
      ),
      pipePaint,
    );
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTWH(
          px - pipeW / 2,
          (gapCenter + halfGap).clamp(0, h),
          pipeW,
          (h - (gapCenter + halfGap)).clamp(0, h),
        ),
        const Radius.circular(8),
      ),
      pipePaint,
    );

    // Bird
    final bx = w * 0.38;
    final by = (birdY + 1) * 0.5 * h;
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromCenter(center: Offset(bx, by), width: 34, height: 28),
        const Radius.circular(10),
      ),
      Paint()..color = const Color(0xFFFBBF24),
    );
    canvas.drawCircle(
      Offset(bx + 8, by - 4),
      3.5,
      Paint()..color = const Color(0xFF0F172A),
    );
  }

  @override
  bool shouldRepaint(covariant _FlappyPainter old) => true;
}

// ===========================================================================
// GAME 3 — 2048 Yuni (4x4 swipe puzzle, local SharedPreferences)
// ===========================================================================

class _Yuni2048Page extends StatefulWidget {
  const _Yuni2048Page();

  @override
  State<_Yuni2048Page> createState() => _Yuni2048PageState();
}

class _Yuni2048PageState extends State<_Yuni2048Page> {
  static const String _bestKey = 'arcade_high_2048';
  final _rng = math.Random();
  List<List<int>> _board = List.generate(4, (_) => List.filled(4, 0));
  int _score = 0;
  int _best = 0;

  @override
  void initState() {
    super.initState();
    _loadBest();
    _newGame();
  }

  Future<void> _loadBest() async {
    final prefs = await SharedPreferences.getInstance();
    if (!mounted) return;
    setState(() => _best = prefs.getInt(_bestKey) ?? 0);
  }

  Future<void> _saveBest(int s) async {
    if (s <= _best) return;
    setState(() => _best = s);
    final prefs = await SharedPreferences.getInstance();
    await prefs.setInt(_bestKey, s);
  }

  void _newGame() {
    _board = List.generate(4, (_) => List.filled(4, 0));
    _score = 0;
    _spawnTile();
    _spawnTile();
    setState(() {});
  }

  void _spawnTile() {
    final empty = <math.Point<int>>[];
    for (var r = 0; r < 4; r++) {
      for (var c = 0; c < 4; c++) {
        if (_board[r][c] == 0) empty.add(math.Point(r, c));
      }
    }
    if (empty.isEmpty) return;
    final p = empty[_rng.nextInt(empty.length)];
    _board[p.x][p.y] = _rng.nextInt(10) == 0 ? 4 : 2;
  }

  ({List<int> row, int gained}) _slideLine(List<int> line) {
    final nonZero = line.where((v) => v != 0).toList();
    final out = <int>[];
    int gained = 0;
    int i = 0;
    while (i < nonZero.length) {
      if (i + 1 < nonZero.length && nonZero[i] == nonZero[i + 1]) {
        final merged = nonZero[i] * 2;
        out.add(merged);
        gained += merged;
        i += 2;
      } else {
        out.add(nonZero[i]);
        i += 1;
      }
    }
    while (out.length < 4) {
      out.add(0);
    }
    return (row: out, gained: gained);
  }

  void _move(_Dir dir) {
    bool changed = false;
    int gained = 0;
    final next = List.generate(4, (r) => List<int>.from(_board[r]));

    if (dir == _Dir.left || dir == _Dir.right) {
      for (var r = 0; r < 4; r++) {
        final src = dir == _Dir.left ? next[r] : next[r].reversed.toList();
        final res = _slideLine(src);
        final finalRow = dir == _Dir.left ? res.row : res.row.reversed.toList();
        for (var c = 0; c < 4; c++) {
          if (next[r][c] != finalRow[c]) changed = true;
        }
        next[r] = finalRow;
        gained += res.gained;
      }
    } else {
      for (var c = 0; c < 4; c++) {
        final col = [for (var r = 0; r < 4; r++) next[r][c]];
        final src = dir == _Dir.up ? col : col.reversed.toList();
        final res = _slideLine(src);
        final finalCol = dir == _Dir.up ? res.row : res.row.reversed.toList();
        for (var r = 0; r < 4; r++) {
          if (next[r][c] != finalCol[r]) changed = true;
          next[r][c] = finalCol[r];
        }
        gained += res.gained;
      }
    }

    if (!changed) return;
    _board = next;
    _score += gained;
    _spawnTile();
    setState(() {});
    _saveBest(_score);
  }

  Color _tileColor(int v) => switch (v) {
        0 => const Color(0xFFEEE4DA).withValues(alpha: 0.35),
        2 => const Color(0xFFEEE4DA),
        4 => const Color(0xFFEDE0C8),
        8 => const Color(0xFFF2B179),
        16 => const Color(0xFFF59563),
        32 => const Color(0xFFF67C5F),
        64 => const Color(0xFFF65E3B),
        128 => const Color(0xFFEDCF72),
        256 => const Color(0xFFEDCC61),
        512 => const Color(0xFFEDC850),
        1024 => const Color(0xFFEDC53F),
        _ => const Color(0xFFEDC22E),
      };

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFFAF8EF),
      appBar: AppBar(
        backgroundColor: const Color(0xFFFAF8EF),
        title: const Text('2048 Yuni', style: TextStyle(fontWeight: FontWeight.w900)),
        actions: [
          IconButton(icon: const Icon(Icons.refresh_rounded), onPressed: _newGame),
        ],
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 8),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                _scoreChip('SCORE', _score, const Color(0xFFD97706)),
                _scoreChip('BEST', _best, const Color(0xFF059669)),
              ],
            ),
          ),
          Expanded(
            child: Center(
              child: GestureDetector(
                onVerticalDragEnd: (d) {
                  final vy = d.velocity.pixelsPerSecond.dy;
                  if (vy < -120) _move(_Dir.up);
                  if (vy > 120) _move(_Dir.down);
                },
                onHorizontalDragEnd: (d) {
                  final vx = d.velocity.pixelsPerSecond.dx;
                  if (vx < -120) _move(_Dir.left);
                  if (vx > 120) _move(_Dir.right);
                },
                child: Container(
                  width: 320,
                  height: 320,
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(
                    color: const Color(0xFFBBADA0),
                    borderRadius: BorderRadius.circular(18),
                  ),
                  child: GridView.builder(
                    physics: const NeverScrollableScrollPhysics(),
                    gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                      crossAxisCount: 4,
                      mainAxisSpacing: 8,
                      crossAxisSpacing: 8,
                    ),
                    itemCount: 16,
                    itemBuilder: (_, idx) {
                      final r = idx ~/ 4;
                      final c = idx % 4;
                      final v = _board[r][c];
                      return Container(
                        decoration: BoxDecoration(
                          color: _tileColor(v),
                          borderRadius: BorderRadius.circular(10),
                        ),
                        alignment: Alignment.center,
                        child: v == 0
                            ? null
                            : Text(
                                '$v',
                                style: TextStyle(
                                  fontSize: v >= 1000 ? 18 : 24,
                                  fontWeight: FontWeight.w900,
                                  color: v <= 4
                                      ? const Color(0xFF776E65)
                                      : Colors.white,
                                ),
                              ),
                      );
                    },
                  ),
                ),
              ),
            ),
          ),
          const Padding(
            padding: EdgeInsets.only(bottom: 24),
            child: Text(
              'Swipe up, down, left, or right to merge tiles',
              style: TextStyle(
                fontSize: 12.5,
                fontWeight: FontWeight.w600,
                color: Color(0xFF776E65),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

Widget _scoreChip(String label, int value, Color color) {
  return Container(
    padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
    decoration: BoxDecoration(
      color: color.withValues(alpha: 0.14),
      borderRadius: BorderRadius.circular(14),
      border: Border.all(color: color.withValues(alpha: 0.35)),
    ),
    child: Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(
          '$label ',
          style: TextStyle(
            fontSize: 11,
            fontWeight: FontWeight.w800,
            color: color,
          ),
        ),
        Text(
          '$value',
          style: TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.w900,
            color: color,
          ),
        ),
      ],
    ),
  );
}
