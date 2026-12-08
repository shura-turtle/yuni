import 'dart:ui';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import 'models/yuni_models.dart';
import 'screens/chat_screen.dart';
import 'screens/discover_screen.dart';
import 'screens/events_screen.dart';
import 'screens/gear_screen.dart';
import 'screens/high_privilege_shell.dart';
import 'screens/login_screen.dart';
import 'screens/profile_screen.dart';
import 'screens/provider_gear_screen.dart';
import 'screens/teams_screen.dart';
import 'screens/wallet_screen.dart';
import 'services/yuni_push_service.dart';
import 'state/yuni_store.dart';
import 'theme/yuni_theme.dart';
import 'widgets/floating_dock.dart';
import 'widgets/yuni_avatar.dart';
import 'widgets/yuni_logo.dart';

const String _supabaseUrl = String.fromEnvironment(
  'SUPABASE_URL',
  defaultValue: 'http://77.216.187.115:8000',
);
const String _supabaseKey = String.fromEnvironment(
  'SUPABASE_PUBLISHABLE_KEY',
  defaultValue:
      'eyJhbGciOiAiSFMyNTYiLCAidHlwIjogIkpXVCJ9.eyJyb2xlIjogImFub24iLCAiaXNzIjogInN1cGFiYXNlIiwgImlhdCI6IDE3OTY0NDg1NzksICJleHAiOiAyMTExODA4NTc5fQ.11N4S08ub3bAvSIRcoH5Neg7FtJ5XrMt2b0jsn6PBM0',
);

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  try {
    await Firebase.initializeApp();
    FirebaseMessaging.onBackgroundMessage(firebaseMessagingBackgroundHandler);
  } catch (_) {
    // Allow tests/unsupported environments to start without Firebase.
  }
  try {
    await Supabase.initialize(url: _supabaseUrl, anonKey: _supabaseKey);
  } catch (_) {
    // Allow offline/test startup even if network init fails.
  }
  runApp(const YuniApp());
}

/// Root Yuni Flutter application integrating Gemini + OpenCode screens.
class YuniApp extends StatefulWidget {
  const YuniApp({super.key});

  @override
  State<YuniApp> createState() => _YuniAppState();
}

class _YuniAppState extends State<YuniApp> with WidgetsBindingObserver {
  final GlobalKey<NavigatorState> _navKey = GlobalKey<NavigatorState>();
  final YuniStore _store = YuniStore();
  YuniTab _currentTab = YuniTab.discover;
  WalletSubView? _walletSubView;
  bool _showGearOverlay = false;
  bool _showHighPrivilege = false;
  bool _wasLoggedIn = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _store.addListener(_onStoreAuthChanged);
    _store.onIncomingNotification = (
      title,
      body,
      dedupKey, {
      String? peerId,
      String? groupId,
    }) {
      YuniPushService.instance.notifyIncoming(
        title: title,
        body: body,
        dedupKey: dedupKey,
        peerId: peerId,
        groupId: groupId,
      );
    };
    _store.restoreSessionIfAvailable();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      YuniPushService.instance.init(
        _store,
        navigatorKey: _navKey,
        onOpenChat: ({String? peerId, String? groupId}) {
          _navKey.currentState?.popUntil((r) => r.isFirst);
          _navigate(YuniTab.chat);
          if (peerId != null && peerId.isNotEmpty) {
            _navKey.currentState?.push(
              MaterialPageRoute<void>(
                builder: (_) => ChatThreadPage(store: _store, peerId: peerId),
              ),
            );
          } else if (groupId != null && groupId.isNotEmpty) {
            final group = _store.myChatGroups
                .where((g) => g.id == groupId)
                .firstOrNull;
            if (group != null) {
              _navKey.currentState?.push(
                MaterialPageRoute<void>(
                  builder: (_) =>
                      GroupChatThreadPage(store: _store, group: group),
                ),
              );
            }
          }
        },
      );
    });
  }

  void _onStoreAuthChanged() {
    if (_store.isLoggedIn && !_wasLoggedIn) {
      _wasLoggedIn = true;
      YuniPushService.instance.syncCurrentToken(_store);
    } else if (!_store.isLoggedIn) {
      _wasLoggedIn = false;
    }
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) {
      _store.reconnectAndSync();
      if (_store.isLoggedIn) {
        YuniPushService.instance.syncCurrentToken(_store);
      }
    }
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _store.removeListener(_onStoreAuthChanged);
    _store.dispose();
    super.dispose();
  }

  void _navigate(YuniTab tab, {WalletSubView? walletSubView}) {
    setState(() {
      _showGearOverlay = false;
      _showHighPrivilege = false;
      _currentTab = tab;
      _walletSubView = tab == YuniTab.wallet ? walletSubView : null;
    });
  }

  void _openGear() {
    setState(() {
      _showHighPrivilege = false;
      _showGearOverlay = true;
    });
  }

  void _closeGear() {
    setState(() => _showGearOverlay = false);
  }

  void _openHighPrivilege() {
    setState(() {
      _showGearOverlay = false;
      _showHighPrivilege = true;
    });
  }

  void _closeHighPrivilege() {
    setState(() => _showHighPrivilege = false);
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      navigatorKey: _navKey,
      title: 'yuni · Student network',
      debugShowCheckedModeBanner: false,
      theme: buildYuniTheme(),
      home: ListenableBuilder(
        listenable: _store,
        builder: (context, _) {
          if (!_store.isLoggedIn) {
            return LoginScreen(store: _store);
          }

          if (_store.isHighPrivilege) {
            return HighPrivilegeShell(store: _store);
          }

          if (_showHighPrivilege) {
            return ProviderGearScreen(
              store: _store,
              onClose: _closeHighPrivilege,
            );
          }

          if (_showGearOverlay) {
            return GearScreen(store: _store, onClose: _closeGear);
          }

          return Scaffold(
            extendBody: true,
            appBar: PreferredSize(
              preferredSize: const Size.fromHeight(54),
              child: ClipRect(
                child: BackdropFilter(
                  filter: ImageFilter.blur(sigmaX: 12, sigmaY: 12),
                  child: AppBar(
                    backgroundColor: Colors.white.withValues(alpha: 0.80),
                    elevation: 0,
                    scrolledUnderElevation: 0,
                    titleSpacing: 16,
                    title: GestureDetector(
                      onTap: () => _navigate(YuniTab.discover),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          const YuniLogo(size: 28),
                          const SizedBox(width: 8),
                          Text(
                            'yuni',
                            style: Theme.of(context)
                                .textTheme
                                .headlineMedium
                                ?.copyWith(
                                  fontSize: 23,
                                  fontWeight: FontWeight.w800,
                                  letterSpacing: -1.0,
                                ),
                          ),
                        ],
                      ),
                    ),
                    actions: [
                      if (_store.isHighPrivilege)
                        Padding(
                          padding: const EdgeInsets.only(right: 8),
                          child: ActionChip(
                            avatar: const Icon(
                              Icons.admin_panel_settings_rounded,
                              size: 16,
                              color: Color(0xFF4338CA),
                            ),
                            label: const Text(
                              'Admin',
                              style: TextStyle(
                                fontSize: 11.5,
                                fontWeight: FontWeight.w700,
                                color: Color(0xFF4338CA),
                              ),
                            ),
                            backgroundColor: const Color(0xFFEEF2FF),
                            side: const BorderSide(color: Color(0xFFC7D2FE)),
                            onPressed: _openHighPrivilege,
                          ),
                        ),
                      Padding(
                        padding: const EdgeInsets.only(right: 16),
                        child: GestureDetector(
                          onTap: () => _navigate(YuniTab.profile),
                          child: Stack(
                            clipBehavior: Clip.none,
                            children: [
                              Container(
                                width: 36,
                                height: 36,
                                padding: const EdgeInsets.all(2),
                                decoration: const BoxDecoration(
                                  shape: BoxShape.circle,
                                  gradient: LinearGradient(
                                    colors: [
                                      Color(0xFF34D399),
                                      YuniColors.amber,
                                      Color(0xFFEC4899),
                                    ],
                                  ),
                                ),
                                child: ClipOval(
                                  child: YuniAvatar(
                                    avatarUrl: _store.myProfile?.avatarUrl,
                                    size: 32,
                                    radius: 16,
                                  ),
                                ),
                              ),
                              Positioned(
                                right: -1,
                                bottom: -1,
                                child: Container(
                                  width: 10,
                                  height: 10,
                                  decoration: BoxDecoration(
                                    color: YuniColors.emerald,
                                    shape: BoxShape.circle,
                                    border: Border.all(
                                      color: YuniColors.paper,
                                      width: 2,
                                    ),
                                  ),
                                ),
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
            body: IndexedStack(
              index: _currentTab.index,
              children: [
                DiscoverScreen(
                  store: _store,
                  onNavigate: _navigate,
                  onOpenGear: _openGear,
                ),
                EventsScreen(
                  store: _store,
                  onNavigate: _navigate,
                  onOpenGear: _openGear,
                ),
                TeamsScreen(store: _store),
                ChatScreen(store: _store),
                WalletScreen(
                  store: _store,
                  onNavigate: _navigate,
                  onOpenGear: _openGear,
                  initialSubView: _walletSubView,
                  onClearSubView: () => setState(() => _walletSubView = null),
                ),
                ProfileScreen(
                  store: _store,
                  onNavigate: _navigate,
                  onOpenGear: _openGear,
                  onOpenHighPrivilege: _openHighPrivilege,
                ),
              ],
            ),
            bottomNavigationBar: FloatingDock(
              currentTab: _currentTab,
              onSelect: (tab) => _navigate(tab),
              teamsBadge: _store.totalIncomingTeamRequests,
              chatBadge: _store.totalUnreadMessages +
                  _store.incomingFriendRequests.length,
            ),
          );
        },
      ),
    );
  }
}
