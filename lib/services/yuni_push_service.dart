import 'dart:async';

import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/material.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';

import '../state/yuni_store.dart';
import '../theme/yuni_theme.dart';

final FlutterLocalNotificationsPlugin _localNotifications =
    FlutterLocalNotificationsPlugin();

/// Top-level background handler invoked when a push arrives while the app is
/// backgrounded or terminated.
@pragma('vm:entry-point')
Future<void> firebaseMessagingBackgroundHandler(RemoteMessage message) async {
  try {
    await Firebase.initializeApp();
  } catch (_) {}
}

/// Manages Firebase Cloud Messaging (FCM), Android heads-up notifications, and
/// sleek in-app floating overlay banners when messages arrive.
class YuniPushService {
  YuniPushService._();
  static final YuniPushService instance = YuniPushService._();

  bool _initialized = false;
  OverlayEntry? _activeOverlay;
  Timer? _overlayTimer;
  GlobalKey<NavigatorState>? _navigatorKey;
  void Function({String? peerId, String? groupId})? _onOpenChat;
  final Set<String> _seenKeys = <String>{};

  Future<void> init(
    YuniStore store, {
    required GlobalKey<NavigatorState> navigatorKey,
    void Function({String? peerId, String? groupId})? onOpenChat,
  }) async {
    _navigatorKey = navigatorKey;
    _onOpenChat = onOpenChat;
    if (_initialized) return;
    _initialized = true;

    try {
      await _localNotifications.cancelAll();
    } catch (_) {}
  }

  /// Shows an in-app floating overlay banner, deduplicated by [dedupKey].
  Future<void> notifyIncoming({
    required String title,
    required String body,
    String? dedupKey,
    String? peerId,
    String? groupId,
  }) async {
    if (dedupKey != null) {
      if (_seenKeys.contains(dedupKey)) return;
      _seenKeys.add(dedupKey);
      if (_seenKeys.length > 200) {
        _seenKeys.remove(_seenKeys.first);
      }
    }
    final overlayState = _navigatorKey?.currentState?.overlay;
    if (overlayState != null) {
      _showInAppBanner(
        overlayState,
        title: title,
        body: body,
        onTap: () => _onOpenChat?.call(peerId: peerId, groupId: groupId),
      );
    }
  }

  Future<void> syncCurrentToken(YuniStore store) async {
    try {
      final token = await FirebaseMessaging.instance.getToken();
      if (token != null && token.isNotEmpty) {
        await store.syncFcmToken(token);
      }
    } catch (_) {}
  }

  void _showInAppBanner(
    OverlayState overlayState, {
    required String title,
    required String body,
    VoidCallback? onTap,
  }) {
    _overlayTimer?.cancel();
    _activeOverlay?.remove();
    _activeOverlay = null;

    late OverlayEntry entry;
    entry = OverlayEntry(
      builder: (ctx) => _FloatingNotiBanner(
        title: title,
        body: body,
        onTap: () {
          _dismissBanner();
          onTap?.call();
        },
        onDismiss: _dismissBanner,
      ),
    );
    _activeOverlay = entry;
    overlayState.insert(entry);
    _overlayTimer = Timer(const Duration(seconds: 4), _dismissBanner);
  }

  void _dismissBanner() {
    _overlayTimer?.cancel();
    _overlayTimer = null;
    _activeOverlay?.remove();
    _activeOverlay = null;
  }
}

class _FloatingNotiBanner extends StatefulWidget {
  final String title;
  final String body;
  final VoidCallback onTap;
  final VoidCallback onDismiss;

  const _FloatingNotiBanner({
    required this.title,
    required this.body,
    required this.onTap,
    required this.onDismiss,
  });

  @override
  State<_FloatingNotiBanner> createState() => _FloatingNotiBannerState();
}

class _FloatingNotiBannerState extends State<_FloatingNotiBanner>
    with SingleTickerProviderStateMixin {
  late final AnimationController _ctrl = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 260),
  )..forward();

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final top = MediaQuery.of(context).padding.top + 8;
    return Positioned(
      top: top,
      left: 14,
      right: 14,
      child: SlideTransition(
        position: Tween<Offset>(
          begin: const Offset(0, -1.2),
          end: Offset.zero,
        ).animate(CurvedAnimation(parent: _ctrl, curve: Curves.easeOutCubic)),
        child: Material(
          color: Colors.transparent,
          child: Dismissible(
            key: ValueKey(widget.title + widget.body),
            direction: DismissDirection.up,
            onDismissed: (_) => widget.onDismiss(),
            child: InkWell(
              onTap: widget.onTap,
              borderRadius: BorderRadius.circular(18),
              child: Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
                decoration: BoxDecoration(
                  color: Colors.white.withValues(alpha: 0.96),
                  borderRadius: BorderRadius.circular(18),
                  border: Border.all(
                    color: const Color(0xFF6EE7B7),
                    width: 1.3,
                  ),
                  boxShadow: [
                    BoxShadow(
                      color: const Color(0xFF0F766E).withValues(alpha: 0.18),
                      blurRadius: 20,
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
                        color: const Color(0xFFECFDF5),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: const Icon(
                        Icons.chat_bubble_rounded,
                        color: YuniColors.forest,
                        size: 20,
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(
                            widget.title,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                              fontSize: 13.5,
                              fontWeight: FontWeight.w800,
                              color: YuniColors.ink,
                            ),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            widget.body,
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                              fontSize: 12.5,
                              color: Color(0xFF475569),
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: 8),
                    const Icon(
                      Icons.chevron_right_rounded,
                      color: YuniColors.forest,
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
