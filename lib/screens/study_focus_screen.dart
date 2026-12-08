import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'dart:ui';

import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:path_provider/path_provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:video_player/video_player.dart';

class _FocusTrack {
  const _FocusTrack({
    required this.id,
    required this.title,
    required this.path,
  });

  final String id;
  final String title;
  final String path;

  Map<String, dynamic> toJson() => {
        'id': id,
        'title': title,
        'path': path,
      };

  factory _FocusTrack.fromJson(Map<String, dynamic> json) => _FocusTrack(
        id: (json['id'] ?? '').toString(),
        title: (json['title'] ?? 'Untitled MP4').toString(),
        path: (json['path'] ?? '').toString(),
      );
}

class StudyFocusScreen extends StatefulWidget {
  const StudyFocusScreen({super.key});

  @override
  State<StudyFocusScreen> createState() => _StudyFocusScreenState();
}

class _StudyFocusScreenState extends State<StudyFocusScreen>
    with SingleTickerProviderStateMixin {
  static const _kPlaylistKey = 'study_focus_playlist_v1';
  static const _kTotalMinutesKey = 'study_focus_total_minutes_v1';
  static const _kSessionsKey = 'study_focus_sessions_v1';
  static const _kStreakDaysKey = 'study_focus_streak_days_v1';
  static const _kLastDateKey = 'study_focus_last_date_v1';
  static const _kDurationMinKey = 'study_focus_duration_min_v1';
  static const _kBreakCountKey = 'study_focus_break_count_v1';

  static const _presets = [15, 25, 45, 60];
  static const _breakCounts = [0, 1, 2, 3];
  static const _breakMinutes = 5;

  final List<_FocusTrack> _playlist = [];
  int _currentIndex = 0;

  int _selectedMinutes = 25;
  int _selectedBreakCount = 0;
  int _remainingSeconds = 25 * 60;
  int _segmentTotalSeconds = 25 * 60;
  int _currentSegment = 0;
  bool _isOnBreak = false;
  DateTime? _sessionEndAt;
  Timer? _tickTimer;
  bool _isRunning = false;

  int _totalMinutes = 0;
  int _totalSessions = 0;
  int _streakDays = 0;

  VideoPlayerController? _videoController;
  int _videoLoadToken = 0;
  bool _isVideoReady = false;
  bool _isMuted = false;
  bool _advancingTrack = false;
  bool _isImporting = false;

  // Top glass "Now Playing" notification banner
  late final AnimationController _bannerAnim;
  late final Animation<Offset> _bannerSlide;
  Timer? _bannerHideTimer;
  String _bannerLabel = 'NOW PLAYING';
  String _bannerTitle = '';
  bool _bannerVisible = false;

  @override
  void initState() {
    super.initState();
    _bannerAnim = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 320),
      reverseDuration: const Duration(milliseconds: 240),
    );
    _bannerSlide = Tween<Offset>(
      begin: const Offset(0, -1.35),
      end: Offset.zero,
    ).animate(
      CurvedAnimation(
        parent: _bannerAnim,
        curve: Curves.easeOutCubic,
        reverseCurve: Curves.easeInCubic,
      ),
    );
    _loadLocalState();
  }

  @override
  void dispose() {
    _tickTimer?.cancel();
    _bannerHideTimer?.cancel();
    _bannerAnim.dispose();
    _disposeVideoController();
    super.dispose();
  }

  Future<void> _loadLocalState() async {
    final prefs = await SharedPreferences.getInstance();
    final savedDuration = prefs.getInt(_kDurationMinKey) ?? 25;
    final savedBreaks = prefs.getInt(_kBreakCountKey) ?? 0;
    final totalMin = prefs.getInt(_kTotalMinutesKey) ?? 0;
    final sessions = prefs.getInt(_kSessionsKey) ?? 0;
    final streak = prefs.getInt(_kStreakDaysKey) ?? 0;

    final rawList = prefs.getString(_kPlaylistKey);
    final loadedTracks = <_FocusTrack>[];
    if (rawList != null && rawList.isNotEmpty) {
      try {
        final decoded = jsonDecode(rawList) as List<dynamic>;
        for (final item in decoded) {
          if (item is Map<String, dynamic>) {
            final track = _FocusTrack.fromJson(item);
            if (track.path.isNotEmpty && File(track.path).existsSync()) {
              loadedTracks.add(track);
            }
          }
        }
      } catch (_) {}
    }

    if (!mounted) return;
    setState(() {
      _selectedMinutes = savedDuration.clamp(5, 180);
      _selectedBreakCount = savedBreaks.clamp(0, 3);
      _remainingSeconds = _selectedMinutes * 60;
      _segmentTotalSeconds = _remainingSeconds;
      _totalMinutes = totalMin;
      _totalSessions = sessions;
      _streakDays = streak;
      _playlist
        ..clear()
        ..addAll(loadedTracks);
    });
  }

  Future<void> _savePlaylist() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(
      _kPlaylistKey,
      jsonEncode(_playlist.map((e) => e.toJson()).toList()),
    );
  }

  Future<void> _saveDuration(int minutes) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setInt(_kDurationMinKey, minutes);
  }

  Future<void> _saveBreakCount(int count) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setInt(_kBreakCountKey, count);
  }

  int _focusSegmentSeconds(int segmentIndex) {
    final totalFocusSecs = _selectedMinutes * 60;
    final segments = _selectedBreakCount + 1;
    final base = totalFocusSecs ~/ segments;
    final rem = totalFocusSecs % segments;
    return base + (segmentIndex < rem ? 1 : 0);
  }

  Future<void> _recordCompletedSession(int minutesCompleted) async {
    final prefs = await SharedPreferences.getInstance();
    final now = DateTime.now();
    final today =
        '${now.year.toString().padLeft(4, '0')}-${now.month.toString().padLeft(2, '0')}-${now.day.toString().padLeft(2, '0')}';
    final yesterdayDt = now.subtract(const Duration(days: 1));
    final yesterday =
        '${yesterdayDt.year.toString().padLeft(4, '0')}-${yesterdayDt.month.toString().padLeft(2, '0')}-${yesterdayDt.day.toString().padLeft(2, '0')}';

    final lastDate = prefs.getString(_kLastDateKey);
    var nextStreak = _streakDays;
    if (lastDate == null || lastDate.isEmpty) {
      nextStreak = 1;
    } else if (lastDate == yesterday) {
      nextStreak = _streakDays + 1;
    } else if (lastDate != today) {
      nextStreak = 1;
    } else if (nextStreak == 0) {
      nextStreak = 1;
    }

    final nextMinutes = _totalMinutes + minutesCompleted;
    final nextSessions = _totalSessions + 1;

    await prefs.setInt(_kTotalMinutesKey, nextMinutes);
    await prefs.setInt(_kSessionsKey, nextSessions);
    await prefs.setInt(_kStreakDaysKey, nextStreak);
    await prefs.setString(_kLastDateKey, today);

    if (!mounted) return;
    setState(() {
      _totalMinutes = nextMinutes;
      _totalSessions = nextSessions;
      _streakDays = nextStreak;
    });
  }

  Future<void> _pickMp4Tracks() async {
    if (_isImporting) return;
    setState(() => _isImporting = true);
    try {
      final files = await FilePicker.pickFiles(
        type: FileType.custom,
        allowedExtensions: const ['mp4'],
      );
      if (files.isEmpty) return;

      final docDir = await getApplicationDocumentsDirectory();
      final mediaDir = Directory('${docDir.path}/study_focus_mp4');
      if (!mediaDir.existsSync()) {
        mediaDir.createSync(recursive: true);
      }

      final added = <_FocusTrack>[];
      for (final picked in files) {
        final srcPath = picked.path;
        if (srcPath == null || srcPath.isEmpty) continue;
        final srcFile = File(srcPath);
        if (!srcFile.existsSync()) continue;

        final id =
            '${DateTime.now().microsecondsSinceEpoch}_${added.length}';
        final cleanName = picked.name.replaceAll(RegExp(r'\.mp4$', caseSensitive: false), '');
        final destPath = '${mediaDir.path}/$id.mp4';
        await srcFile.copy(destPath);
        added.add(
          _FocusTrack(
            id: id,
            title: cleanName.isEmpty ? 'Focus Track' : cleanName,
            path: destPath,
          ),
        );
      }

      if (added.isEmpty || !mounted) return;
      final wasEmpty = _playlist.isEmpty;
      setState(() {
        _playlist.addAll(added);
        if (wasEmpty) _currentIndex = 0;
      });
      await _savePlaylist();

      if (_isRunning && wasEmpty) {
        await _playTrackAt(0, label: 'NOW PLAYING');
      }
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Could not add MP4: $e')),
      );
    } finally {
      if (mounted) setState(() => _isImporting = false);
    }
  }

  Future<void> _removeTrack(int index) async {
    if (index < 0 || index >= _playlist.length) return;
    final removed = _playlist[index];
    final wasPlayingCurrent = index == _currentIndex && _videoController != null;

    setState(() {
      _playlist.removeAt(index);
      if (_playlist.isEmpty) {
        _currentIndex = 0;
      } else if (_currentIndex >= _playlist.length) {
        _currentIndex = 0;
      } else if (index < _currentIndex) {
        _currentIndex--;
      }
    });
    await _savePlaylist();

    try {
      final f = File(removed.path);
      if (f.existsSync()) f.deleteSync();
    } catch (_) {}

    if (_playlist.isEmpty) {
      await _disposeVideoController();
    } else if (wasPlayingCurrent && _isRunning) {
      await _playTrackAt(_currentIndex, label: 'NOW PLAYING');
    }
  }

  Future<void> _disposeVideoController() async {
    _videoLoadToken++;
    final old = _videoController;
    _videoController = null;
    if (mounted) {
      setState(() => _isVideoReady = false);
    }
    if (old != null) {
      old.removeListener(_onVideoTick);
      await old.dispose();
    }
  }

  Future<void> _playTrackAt(
    int index, {
    String label = 'NOW PLAYING',
  }) async {
    if (_playlist.isEmpty) return;
    final safeIndex = index % _playlist.length;
    final track = _playlist[safeIndex];

    if (mounted) {
      setState(() {
        _currentIndex = safeIndex;
        _isVideoReady = false;
      });
    }

    _showNowPlayingBanner(title: track.title, label: label);

    if (Platform.isWindows) {
      return;
    }

    final token = ++_videoLoadToken;
    final old = _videoController;
    _videoController = null;
    if (old != null) {
      old.removeListener(_onVideoTick);
      await old.dispose();
    }

    if (!mounted || token != _videoLoadToken) return;

    final file = File(track.path);
    if (!file.existsSync()) return;

    final controller = VideoPlayerController.file(file);
    try {
      await controller.initialize();
      if (!mounted || token != _videoLoadToken) {
        await controller.dispose();
        return;
      }
      await controller.setVolume(_isMuted ? 0.0 : 1.0);
      await controller.setLooping(false);
      controller.addListener(_onVideoTick);
      _videoController = controller;
      setState(() => _isVideoReady = true);
      if (_isRunning) {
        await controller.play();
      }
    } catch (_) {
      await controller.dispose();
    }
  }

  void _onVideoTick() {
    final controller = _videoController;
    if (controller == null || !_isRunning || _advancingTrack) return;
    final val = controller.value;
    if (!val.isInitialized || val.duration <= Duration.zero) return;

    final remaining = val.duration - val.position;
    if (!val.isPlaying && remaining <= const Duration(milliseconds: 250)) {
      _advancingTrack = true;
      _advanceToNextTrack().whenComplete(() {
        _advancingTrack = false;
      });
    }
  }

  Future<void> _advanceToNextTrack() async {
    if (_playlist.isEmpty) return;
    final isLoopWrap = _currentIndex + 1 >= _playlist.length;
    final nextIndex = (_currentIndex + 1) % _playlist.length;
    await _playTrackAt(
      nextIndex,
      label: isLoopWrap ? 'LOOPING PLAYLIST' : 'NOW PLAYING',
    );
  }

  Future<void> _playPreviousTrack() async {
    if (_playlist.isEmpty) return;
    final prevIndex =
        (_currentIndex - 1 + _playlist.length) % _playlist.length;
    await _playTrackAt(prevIndex, label: 'NOW PLAYING');
  }

  void _showNowPlayingBanner({
    required String title,
    String label = 'NOW PLAYING',
  }) {
    _bannerHideTimer?.cancel();
    if (!mounted) return;
    setState(() {
      _bannerLabel = label;
      _bannerTitle = title;
      _bannerVisible = true;
    });
    _bannerAnim.forward(from: 0);
    _bannerHideTimer = Timer(const Duration(milliseconds: 2600), () {
      _hideNowPlayingBanner();
    });
  }

  Future<void> _hideNowPlayingBanner() async {
    _bannerHideTimer?.cancel();
    if (!mounted || !_bannerVisible) return;
    await _bannerAnim.reverse();
    if (mounted) {
      setState(() => _bannerVisible = false);
    }
  }

  Future<void> _startFocusSession() async {
    if (_isRunning) return;
    final firstSegSecs = _focusSegmentSeconds(0);
    setState(() {
      _isRunning = true;
      _isOnBreak = false;
      _currentSegment = 0;
      _segmentTotalSeconds = firstSegSecs;
      _remainingSeconds = firstSegSecs;
      _sessionEndAt = DateTime.now().add(Duration(seconds: firstSegSecs));
    });

    _tickTimer?.cancel();
    _tickTimer = Timer.periodic(const Duration(seconds: 1), (_) {
      final endAt = _sessionEndAt;
      if (endAt == null || !mounted) return;
      final secs = endAt.difference(DateTime.now()).inSeconds;
      if (secs <= 0) {
        _onPhaseFinished();
      } else {
        setState(() => _remainingSeconds = secs);
      }
    });

    if (_playlist.isNotEmpty) {
      await _playTrackAt(_currentIndex, label: 'NOW PLAYING');
    }
  }

  void _onPhaseFinished() {
    if (!_isRunning) return;
    if (!_isOnBreak && _currentSegment < _selectedBreakCount) {
      final breakSecs = _breakMinutes * 60;
      setState(() {
        _isOnBreak = true;
        _segmentTotalSeconds = breakSecs;
        _remainingSeconds = breakSecs;
        _sessionEndAt = DateTime.now().add(Duration(seconds: breakSecs));
      });
      _showNowPlayingBanner(
        label: 'SHORT BREAK • 5 MINS',
        title: 'Take a breather! Break ${_currentSegment + 1} of $_selectedBreakCount',
      );
      return;
    }

    if (_isOnBreak) {
      final nextSeg = _currentSegment + 1;
      final nextSecs = _focusSegmentSeconds(nextSeg);
      setState(() {
        _isOnBreak = false;
        _currentSegment = nextSeg;
        _segmentTotalSeconds = nextSecs;
        _remainingSeconds = nextSecs;
        _sessionEndAt = DateTime.now().add(Duration(seconds: nextSecs));
      });
      _showNowPlayingBanner(
        label: 'BACK TO FOCUS',
        title: 'Focus Part ${nextSeg + 1} of ${_selectedBreakCount + 1}',
      );
      return;
    }

    _completeFocusSession();
  }

  void _skipBreak() {
    if (!_isRunning || !_isOnBreak) return;
    _onPhaseFinished();
  }

  Future<void> _completeFocusSession() async {
    _tickTimer?.cancel();
    _sessionEndAt = null;
    final completedMinutes = _selectedMinutes;

    setState(() {
      _isRunning = false;
      _isOnBreak = false;
      _currentSegment = 0;
      _remainingSeconds = _selectedMinutes * 60;
      _segmentTotalSeconds = _remainingSeconds;
    });

    await _videoController?.pause();
    await _recordCompletedSession(completedMinutes);

    if (!mounted) return;
    showDialog<void>(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: const Color(0xFF15192B),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
        title: const Row(
          children: [
            Icon(Icons.auto_awesome_rounded, color: Color(0xFF34D399)),
            SizedBox(width: 10),
            Text(
              'Focus Complete!',
              style: TextStyle(color: Colors.white, fontWeight: FontWeight.w800),
            ),
          ],
        ),
        content: Text(
          'Great job! You focused for $completedMinutes minutes.\n'
          'Total Focus: $_totalMinutes mins • Streak: $_streakDays day(s)',
          style: const TextStyle(color: Color(0xFFCBD5E1), height: 1.45),
        ),
        actions: [
          FilledButton(
            onPressed: () => Navigator.of(ctx).pop(),
            style: FilledButton.styleFrom(
              backgroundColor: const Color(0xFF6366F1),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(14),
              ),
            ),
            child: const Text('Nice!'),
          ),
        ],
      ),
    );
  }

  Future<void> _confirmGiveUp() async {
    final shouldLeave = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: const Color(0xFF15192B),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
        title: const Row(
          children: [
            Icon(Icons.lock_outline_rounded, color: Color(0xFFFBBF24)),
            SizedBox(width: 10),
            Text(
              'Leave Study Focus?',
              style: TextStyle(color: Colors.white, fontWeight: FontWeight.w800),
            ),
          ],
        ),
        content: const Text(
          'Focus Lock is active. If you give up now, this session will not count toward your streak.',
          style: TextStyle(color: Color(0xFFCBD5E1), height: 1.45),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(false),
            child: const Text(
              'Stay Focused',
              style: TextStyle(color: Color(0xFF93C5FD)),
            ),
          ),
          FilledButton(
            onPressed: () => Navigator.of(ctx).pop(true),
            style: FilledButton.styleFrom(
              backgroundColor: const Color(0xFFEF4444),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(14),
              ),
            ),
            child: const Text('Give Up'),
          ),
        ],
      ),
    );

    if (shouldLeave == true) {
      _tickTimer?.cancel();
      _sessionEndAt = null;
      await _videoController?.pause();
      if (!mounted) return;
      setState(() {
        _isRunning = false;
        _isOnBreak = false;
        _currentSegment = 0;
        _remainingSeconds = _selectedMinutes * 60;
        _segmentTotalSeconds = _remainingSeconds;
      });
    }
  }

  Future<void> _togglePlayPause() async {
    final c = _videoController;
    if (c == null) return;
    if (c.value.isPlaying) {
      await c.pause();
    } else {
      await c.play();
    }
    if (mounted) setState(() {});
  }

  Future<void> _toggleMute() async {
    setState(() => _isMuted = !_isMuted);
    await _videoController?.setVolume(_isMuted ? 0.0 : 1.0);
  }

  String _formatClock(int totalSeconds) {
    final mins = (totalSeconds ~/ 60).toString().padLeft(2, '0');
    final secs = (totalSeconds % 60).toString().padLeft(2, '0');
    return '$mins:$secs';
  }

  @override
  Widget build(BuildContext context) {
    final totalSeconds =
        (_isRunning ? _segmentTotalSeconds : _selectedMinutes * 60)
            .clamp(1, 99999);
    final progress = _isRunning
        ? (1.0 - (_remainingSeconds / totalSeconds)).clamp(0.0, 1.0)
        : 0.0;
    final phaseLabel = !_isRunning
        ? 'READY TO FOCUS'
        : _isOnBreak
            ? 'SHORT BREAK • ${_currentSegment + 1}/$_selectedBreakCount'
            : _selectedBreakCount > 0
                ? 'FOCUS • PART ${_currentSegment + 1}/${_selectedBreakCount + 1}'
                : 'STAY IN THE ZONE';
    final currentTrack =
        _playlist.isNotEmpty ? _playlist[_currentIndex % _playlist.length] : null;

    return PopScope(
      canPop: !_isRunning,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop && _isRunning) {
          _confirmGiveUp();
        }
      },
      child: Scaffold(
        backgroundColor: const Color(0xFF0A0D18),
        body: Stack(
          fit: StackFit.expand,
          children: [
            // Background MP4 Video or Ambient Gradient
            if (_isVideoReady && _videoController != null)
              FittedBox(
                fit: BoxFit.cover,
                child: SizedBox(
                  width: _videoController!.value.size.width,
                  height: _videoController!.value.size.height,
                  child: VideoPlayer(_videoController!),
                ),
              )
            else
              Container(
                decoration: const BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                    colors: [
                      Color(0xFF0B1026),
                      Color(0xFF15193B),
                      Color(0xFF1E1B4B),
                      Color(0xFF090D16),
                    ],
                  ),
                ),
              ),

            // Soft Dimming Overlay so timer & text stay crisp
            Container(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [
                    Colors.black.withValues(alpha: _isVideoReady ? 0.55 : 0.25),
                    Colors.black.withValues(alpha: _isVideoReady ? 0.72 : 0.45),
                  ],
                ),
              ),
            ),

            // Main Content
            SafeArea(
              child: Column(
                children: [
                  // Top Bar
                  Padding(
                    padding: const EdgeInsets.fromLTRB(16, 10, 16, 6),
                    child: Row(
                      children: [
                        if (!_isRunning)
                          _GlassIconButton(
                            icon: Icons.arrow_back_ios_new_rounded,
                            onTap: () => Navigator.of(context).pop(),
                          )
                        else
                          _GlassPill(
                            child: const Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Icon(
                                  Icons.lock_rounded,
                                  size: 14,
                                  color: Color(0xFFFBBF24),
                                ),
                                SizedBox(width: 6),
                                Text(
                                  'Focus Lock',
                                  style: TextStyle(
                                    color: Colors.white,
                                    fontSize: 12,
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        const SizedBox(width: 12),
                        const Expanded(
                          child: Text(
                            'Study Focus',
                            style: TextStyle(
                              color: Colors.white,
                              fontSize: 18,
                              fontWeight: FontWeight.w800,
                              letterSpacing: -0.3,
                            ),
                          ),
                        ),
                        _GlassPill(
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              const Icon(
                                Icons.local_fire_department_rounded,
                                size: 15,
                                color: Color(0xFFFB923C),
                              ),
                              const SizedBox(width: 4),
                              Text(
                                '${_streakDays}d • ${_totalMinutes}m',
                                style: const TextStyle(
                                  color: Colors.white,
                                  fontSize: 12,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),

                  Expanded(
                    child: SingleChildScrollView(
                      padding: const EdgeInsets.fromLTRB(20, 12, 20, 24),
                      child: Column(
                        children: [
                          const SizedBox(height: 10),
                          // Timer Ring
                          SizedBox(
                            width: 230,
                            height: 230,
                            child: Stack(
                              alignment: Alignment.center,
                              children: [
                                SizedBox(
                                  width: 220,
                                  height: 220,
                                  child: CircularProgressIndicator(
                                    value: _isRunning ? progress : 1.0,
                                    strokeWidth: 10,
                                    backgroundColor:
                                        Colors.white.withValues(alpha: 0.12),
                                    valueColor: AlwaysStoppedAnimation<Color>(
                                      !_isRunning
                                          ? const Color(0xFF818CF8)
                                          : _isOnBreak
                                              ? const Color(0xFF34D399)
                                              : const Color(0xFF38BDF8),
                                    ),
                                  ),
                                ),
                                Column(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    Text(
                                      _formatClock(_remainingSeconds),
                                      style: const TextStyle(
                                        color: Colors.white,
                                        fontSize: 48,
                                        fontWeight: FontWeight.w900,
                                        letterSpacing: 1.2,
                                        fontFeatures: [
                                          FontFeature.tabularFigures(),
                                        ],
                                      ),
                                    ),
                                    const SizedBox(height: 4),
                                    Text(
                                      phaseLabel,
                                      style: TextStyle(
                                        color: _isOnBreak
                                            ? const Color(0xFF6EE7B7)
                                            : Colors.white
                                                .withValues(alpha: 0.65),
                                        fontSize: 11,
                                        fontWeight: FontWeight.w700,
                                        letterSpacing: 1.4,
                                      ),
                                    ),
                                  ],
                                ),
                              ],
                            ),
                          ),

                          const SizedBox(height: 20),

                          // Duration Presets (when idle)
                          if (!_isRunning) ...[
                            Wrap(
                              spacing: 8,
                              runSpacing: 8,
                              alignment: WrapAlignment.center,
                              children: [
                                for (final m in _presets)
                                  ChoiceChip(
                                    label: Text('${m}m'),
                                    selected: _selectedMinutes == m,
                                    onSelected: (_) {
                                      setState(() {
                                        _selectedMinutes = m;
                                        _remainingSeconds = m * 60;
                                      });
                                      _saveDuration(m);
                                    },
                                    selectedColor: const Color(0xFF6366F1),
                                    backgroundColor:
                                        Colors.white.withValues(alpha: 0.08),
                                    labelStyle: TextStyle(
                                      color: _selectedMinutes == m
                                          ? Colors.white
                                          : Colors.white70,
                                      fontWeight: FontWeight.w700,
                                    ),
                                    side: BorderSide(
                                      color: Colors.white.withValues(alpha: 0.14),
                                    ),
                                  ),
                              ],
                            ),
                            const SizedBox(height: 14),
                            Text(
                              'Short Break (5m each)',
                              style: TextStyle(
                                color: Colors.white.withValues(alpha: 0.72),
                                fontSize: 12,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                            const SizedBox(height: 8),
                            Wrap(
                              spacing: 8,
                              runSpacing: 8,
                              alignment: WrapAlignment.center,
                              children: [
                                for (final b in _breakCounts)
                                  ChoiceChip(
                                    label: Text(
                                      b == 0 ? 'No Break' : '${b}x Break',
                                    ),
                                    selected: _selectedBreakCount == b,
                                    onSelected: (_) {
                                      setState(() => _selectedBreakCount = b);
                                      _saveBreakCount(b);
                                    },
                                    selectedColor: const Color(0xFF10B981),
                                    backgroundColor:
                                        Colors.white.withValues(alpha: 0.08),
                                    labelStyle: TextStyle(
                                      color: _selectedBreakCount == b
                                          ? Colors.white
                                          : Colors.white70,
                                      fontWeight: FontWeight.w700,
                                    ),
                                    side: BorderSide(
                                      color: Colors.white.withValues(alpha: 0.14),
                                    ),
                                  ),
                              ],
                            ),
                            if (_selectedBreakCount > 0) ...[
                              const SizedBox(height: 8),
                              Text(
                                '${_selectedMinutes}m split into ${_selectedBreakCount + 1} focus parts + $_selectedBreakCount × 5m breaks',
                                textAlign: TextAlign.center,
                                style: TextStyle(
                                  color: const Color(0xFF6EE7B7)
                                      .withValues(alpha: 0.9),
                                  fontSize: 11.5,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ],
                            const SizedBox(height: 18),
                          ],

                          if (_isRunning && _isOnBreak) ...[
                            SizedBox(
                              width: double.infinity,
                              height: 48,
                              child: FilledButton.icon(
                                onPressed: _skipBreak,
                                icon: const Icon(Icons.skip_next_rounded),
                                label: const Text(
                                  'Skip Break & Resume Focus',
                                  style: TextStyle(
                                    fontWeight: FontWeight.w800,
                                    fontSize: 14,
                                  ),
                                ),
                                style: FilledButton.styleFrom(
                                  backgroundColor: const Color(0xFF10B981),
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(16),
                                  ),
                                ),
                              ),
                            ),
                            const SizedBox(height: 10),
                          ],

                          // Start or Give Up Button
                          SizedBox(
                            width: double.infinity,
                            height: 54,
                            child: _isRunning
                                ? OutlinedButton.icon(
                                    onPressed: _confirmGiveUp,
                                    icon: const Icon(
                                      Icons.flag_outlined,
                                      color: Color(0xFFFCA5A5),
                                    ),
                                    label: const Text(
                                      'Give Up & Exit Lock',
                                      style: TextStyle(
                                        color: Color(0xFFFCA5A5),
                                        fontWeight: FontWeight.w800,
                                        fontSize: 15,
                                      ),
                                    ),
                                    style: OutlinedButton.styleFrom(
                                      side: BorderSide(
                                        color: const Color(0xFFEF4444)
                                            .withValues(alpha: 0.55),
                                      ),
                                      backgroundColor: const Color(0xFFEF4444)
                                          .withValues(alpha: 0.14),
                                      shape: RoundedRectangleBorder(
                                        borderRadius: BorderRadius.circular(18),
                                      ),
                                    ),
                                  )
                                : FilledButton.icon(
                                    onPressed: _startFocusSession,
                                    icon: const Icon(Icons.play_arrow_rounded),
                                    label: const Text(
                                      'Start Focus Lock',
                                      style: TextStyle(
                                        fontWeight: FontWeight.w800,
                                        fontSize: 16,
                                      ),
                                    ),
                                    style: FilledButton.styleFrom(
                                      backgroundColor: const Color(0xFF6366F1),
                                      shape: RoundedRectangleBorder(
                                        borderRadius: BorderRadius.circular(18),
                                      ),
                                    ),
                                  ),
                          ),

                          const SizedBox(height: 20),

                          // Now Playing & MP4 Controls Card
                          _GlassCard(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Row(
                                  children: [
                                    Container(
                                      width: 38,
                                      height: 38,
                                      decoration: BoxDecoration(
                                        color: const Color(0xFF38BDF8)
                                            .withValues(alpha: 0.2),
                                        borderRadius: BorderRadius.circular(12),
                                      ),
                                      child: const Icon(
                                        Icons.music_video_rounded,
                                        color: Color(0xFF38BDF8),
                                        size: 20,
                                      ),
                                    ),
                                    const SizedBox(width: 12),
                                    Expanded(
                                      child: Column(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.start,
                                        children: [
                                          Text(
                                            currentTrack?.title ??
                                                'No MP4 tracks yet',
                                            maxLines: 1,
                                            overflow: TextOverflow.ellipsis,
                                            style: const TextStyle(
                                              color: Colors.white,
                                              fontWeight: FontWeight.w800,
                                              fontSize: 14,
                                            ),
                                          ),
                                          const SizedBox(height: 2),
                                          Text(
                                            _playlist.isEmpty
                                                ? 'Add local .mp4 songs for focus vibe'
                                                : 'Track ${_currentIndex + 1} of ${_playlist.length} • Auto Loop ON',
                                            style: TextStyle(
                                              color: Colors.white
                                                  .withValues(alpha: 0.65),
                                              fontSize: 12,
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                    IconButton(
                                      onPressed: _toggleMute,
                                      icon: Icon(
                                        _isMuted
                                            ? Icons.volume_off_rounded
                                            : Icons.volume_up_rounded,
                                        color: Colors.white70,
                                      ),
                                    ),
                                  ],
                                ),
                                if (_playlist.isNotEmpty) ...[
                                  const SizedBox(height: 12),
                                  Row(
                                    mainAxisAlignment: MainAxisAlignment.center,
                                    children: [
                                      _GlassIconButton(
                                        icon: Icons.skip_previous_rounded,
                                        onTap: _playPreviousTrack,
                                      ),
                                      const SizedBox(width: 14),
                                      _GlassIconButton(
                                        icon: (_videoController
                                                    ?.value.isPlaying ??
                                                false)
                                            ? Icons.pause_rounded
                                            : Icons.play_arrow_rounded,
                                        onTap: _isRunning
                                            ? _togglePlayPause
                                            : () => _playTrackAt(_currentIndex),
                                      ),
                                      const SizedBox(width: 14),
                                      _GlassIconButton(
                                        icon: Icons.skip_next_rounded,
                                        onTap: _advanceToNextTrack,
                                      ),
                                    ],
                                  ),
                                ],
                              ],
                            ),
                          ),

                          const SizedBox(height: 16),

                          // Local MP4 Playlist Header + Add Button
                          _GlassCard(
                            child: Column(
                              children: [
                                Row(
                                  children: [
                                    const Expanded(
                                      child: Text(
                                        'Local MP4 Playlist',
                                        style: TextStyle(
                                          color: Colors.white,
                                          fontWeight: FontWeight.w800,
                                          fontSize: 15,
                                        ),
                                      ),
                                    ),
                                    TextButton.icon(
                                      onPressed:
                                          _isImporting ? null : _pickMp4Tracks,
                                      icon: _isImporting
                                          ? const SizedBox(
                                              width: 14,
                                              height: 14,
                                              child: CircularProgressIndicator(
                                                strokeWidth: 2,
                                              ),
                                            )
                                          : const Icon(
                                              Icons.add_rounded,
                                              size: 18,
                                            ),
                                      label: const Text('Add MP4'),
                                      style: TextButton.styleFrom(
                                        foregroundColor:
                                            const Color(0xFF93C5FD),
                                      ),
                                    ),
                                  ],
                                ),
                                if (_playlist.isEmpty)
                                  Padding(
                                    padding: const EdgeInsets.symmetric(
                                      vertical: 16,
                                    ),
                                    child: Text(
                                      'Tap "Add MP4" to pick your own study music/videos from this phone. Saved 100% locally!',
                                      textAlign: TextAlign.center,
                                      style: TextStyle(
                                        color:
                                            Colors.white.withValues(alpha: 0.6),
                                        fontSize: 12.5,
                                        height: 1.4,
                                      ),
                                    ),
                                  )
                                else
                                  ListView.separated(
                                    shrinkWrap: true,
                                    physics:
                                        const NeverScrollableScrollPhysics(),
                                    itemCount: _playlist.length,
                                    separatorBuilder: (_, _) => Divider(
                                      height: 1,
                                      color:
                                          Colors.white.withValues(alpha: 0.08),
                                    ),
                                    itemBuilder: (context, index) {
                                      final item = _playlist[index];
                                      final active = index == _currentIndex;
                                      return ListTile(
                                        dense: true,
                                        contentPadding: EdgeInsets.zero,
                                        leading: Icon(
                                          active
                                              ? Icons.equalizer_rounded
                                              : Icons.video_file_outlined,
                                          color: active
                                              ? const Color(0xFF38BDF8)
                                              : Colors.white54,
                                        ),
                                        title: Text(
                                          item.title,
                                          maxLines: 1,
                                          overflow: TextOverflow.ellipsis,
                                          style: TextStyle(
                                            color: active
                                                ? const Color(0xFF93C5FD)
                                                : Colors.white,
                                            fontWeight: active
                                                ? FontWeight.w800
                                                : FontWeight.w600,
                                          ),
                                        ),
                                        onTap: () => _playTrackAt(index),
                                        trailing: IconButton(
                                          icon: const Icon(
                                            Icons.delete_outline_rounded,
                                            color: Colors.white38,
                                            size: 19,
                                          ),
                                          onPressed: () => _removeTrack(index),
                                        ),
                                      );
                                    },
                                  ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),

            // Top Glass Icon "Now Playing" Notification Banner
            if (_bannerVisible)
              Positioned(
                top: 0,
                left: 16,
                right: 16,
                child: SafeArea(
                  bottom: false,
                  child: Padding(
                    padding: const EdgeInsets.only(top: 8),
                    child: SlideTransition(
                      position: _bannerSlide,
                      child: GestureDetector(
                        onTap: _hideNowPlayingBanner,
                        child: ClipRRect(
                          borderRadius: BorderRadius.circular(22),
                          child: BackdropFilter(
                            filter: ImageFilter.blur(sigmaX: 18, sigmaY: 18),
                            child: Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 14,
                                vertical: 11,
                              ),
                              decoration: BoxDecoration(
                                borderRadius: BorderRadius.circular(22),
                                gradient: LinearGradient(
                                  colors: [
                                    Colors.white.withValues(alpha: 0.22),
                                    const Color(0xFF38BDF8)
                                        .withValues(alpha: 0.14),
                                  ],
                                ),
                                border: Border.all(
                                  color: Colors.white.withValues(alpha: 0.32),
                                ),
                                boxShadow: [
                                  BoxShadow(
                                    color: Colors.black.withValues(alpha: 0.28),
                                    blurRadius: 18,
                                    offset: const Offset(0, 8),
                                  ),
                                ],
                              ),
                              child: Row(
                                children: [
                                  Container(
                                    width: 38,
                                    height: 38,
                                    decoration: BoxDecoration(
                                      borderRadius: BorderRadius.circular(13),
                                      color: Colors.white.withValues(alpha: 0.2),
                                      border: Border.all(
                                        color:
                                            Colors.white.withValues(alpha: 0.35),
                                      ),
                                    ),
                                    child: const Icon(
                                      Icons.music_note_rounded,
                                      color: Colors.white,
                                      size: 20,
                                    ),
                                  ),
                                  const SizedBox(width: 12),
                                  Expanded(
                                    child: Column(
                                      mainAxisSize: MainAxisSize.min,
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        Text(
                                          _bannerLabel,
                                          style: const TextStyle(
                                            color: Color(0xFFBAE6FD),
                                            fontSize: 10,
                                            fontWeight: FontWeight.w800,
                                            letterSpacing: 1.1,
                                          ),
                                        ),
                                        const SizedBox(height: 2),
                                        Text(
                                          _bannerTitle,
                                          maxLines: 1,
                                          overflow: TextOverflow.ellipsis,
                                          style: const TextStyle(
                                            color: Colors.white,
                                            fontSize: 14,
                                            fontWeight: FontWeight.w800,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                  const Icon(
                                    Icons.graphic_eq_rounded,
                                    color: Color(0xFF7DD3FC),
                                    size: 20,
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

class _GlassCard extends StatelessWidget {
  const _GlassCard({required this.child});
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(22),
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 14, sigmaY: 14),
        child: Container(
          width: double.infinity,
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(22),
            color: Colors.white.withValues(alpha: 0.08),
            border: Border.all(color: Colors.white.withValues(alpha: 0.14)),
          ),
          child: child,
        ),
      ),
    );
  }
}

class _GlassPill extends StatelessWidget {
  const _GlassPill({required this.child});
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(999),
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 10, sigmaY: 10),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(999),
            color: Colors.white.withValues(alpha: 0.12),
            border: Border.all(color: Colors.white.withValues(alpha: 0.2)),
          ),
          child: child,
        ),
      ),
    );
  }
}

class _GlassIconButton extends StatelessWidget {
  const _GlassIconButton({required this.icon, required this.onTap});
  final IconData icon;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(14),
      child: Container(
        width: 40,
        height: 40,
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(14),
          color: Colors.white.withValues(alpha: 0.12),
          border: Border.all(color: Colors.white.withValues(alpha: 0.18)),
        ),
        child: Icon(icon, color: Colors.white, size: 20),
      ),
    );
  }
}
