import 'dart:async';
import 'package:flutter/foundation.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../data/yuni_seed.dart';
import '../models/yuni_models.dart';
import '../services/rust_fast_client.dart';
import 'event_service.dart';
import 'gear_service.dart';

/// Central reactive state store shared across all Yuni screens.
class YuniStore extends ChangeNotifier {
  final GearService _gearService = const GearService();
  final EventService _eventService = const EventService();

  static const List<YuniUser> debugAccounts = [
    YuniSeed.defaultUser,
    YuniUser(
      id: 'stu-myamay',
      name: 'Mya May',
      campus: 'UTYCC',
      major: 'Information Tech',
      studentTag: 'Squad Explorer · #YU-0824',
      level: 5,
      baseXp: 440,
    ),
  ];

  StudentProfile? _myProfile;
  StudentProfile? get myProfile => _myProfile;

  int selectedDebugIndex = 0;
  YuniUser get currentUser {
    final p = _myProfile;
    if (p != null) {
      return YuniUser(
        id: p.id,
        name: p.displayName,
        campus: p.campus,
        major: p.major.isEmpty ? 'Student' : p.major,
        studentTag: '${p.handle} · ${p.campus}',
        level: (p.points ~/ 100) + 1,
        baseXp: p.points,
      );
    }
    return debugAccounts[selectedDebugIndex];
  }

  int points = 120;
  int moneyMmk = 10000;

  final Set<String> registeredEventIds = <String>{};
  final Set<String> loanedGearIds = <String>{};
  final Set<String> requestedTeamIds = <String>{};
  final List<String> redeemedRewardIds = <String>[];
  final List<LedgerEntry> ledger = List<LedgerEntry>.of(YuniSeed.initialLedger);

  // Cloud Teams
  List<TeamOpening> _cloudTeams = <TeamOpening>[];
  List<TeamJoinRequest> _teamRequests = <TeamJoinRequest>[];
  List<TeamMember> _teamMembers = <TeamMember>[];
  bool teamsLoading = false;
  bool teamsCloudConnected = false;
  String? teamsError;

  // Cloud Gear Marketplace & Bookings
  List<GearItem> _cloudGear = <GearItem>[];
  List<GearBooking> _gearBookings = <GearBooking>[];
  List<GearOrder> _gearOrders = <GearOrder>[];
  bool gearLoading = false;
  bool gearCloudConnected = false;
  String? gearError;

  // Cloud Events & High Privilege Approval
  List<CampusEvent> _cloudEvents = <CampusEvent>[];
  bool eventsLoading = false;
  bool eventsCloudConnected = false;
  String? eventsError;
  final Map<String, List<EventRegistration>> _eventRegistrations = {};

  // Cloud Social, Friends & Chat
  List<StudentProfile> _profiles = <StudentProfile>[];
  List<Friendship> _friendships = <Friendship>[];
  List<ChatMessage> _messages = <ChatMessage>[];
  List<GroupMessage> _groupMessages = <GroupMessage>[];
  List<ChatGroup> _chatGroups = <ChatGroup>[];
  final Set<String> _myGroupIds = <String>{};
  RealtimeChannel? _msgChannel;
  Timer? _autoSyncTimer;
  String? _syncedProfileUid;
  bool _socialSyncing = false;
  int _authEpoch = 0;
  bool _initialSocialLoaded = false;
  final Set<String> _knownMsgIds = <String>{};
  void Function(
    String title,
    String body,
    String dedupKey, {
    String? peerId,
    String? groupId,
  })? onIncomingNotification;

  @override
  void dispose() {
    _autoSyncTimer?.cancel();
    _msgChannel?.unsubscribe();
    super.dispose();
  }

  List<StudentProfile> get allProfiles => _profiles;
  List<Friendship> get friendships => _friendships;
  List<ChatGroup> get myChatGroups => _chatGroups
      .where((g) => g.creatorId == currentAuthUid || _myGroupIds.contains(g.id))
      .toList();

  String? claimedAward;
  String selectedRole = 'MIIT Student';
  YuniRole accountRole = YuniRole.student;
  bool isLoggedIn = false;

  bool get isHighPrivilege => accountRole == YuniRole.highPrivilege;

  List<CampusEvent> get allEvents => _cloudEvents;

  List<CampusEvent> get events =>
      _cloudEvents.where((e) => e.status == 'approved').toList();

  List<CampusEvent> get pendingEvents =>
      _cloudEvents.where((e) => e.status == 'pending').toList();

  List<CampusEvent> get myRequestedEvents =>
      _cloudEvents.where((e) => e.requesterId == currentAuthUid).toList();

  List<GearItem> get gear => _cloudGear;

  List<GearBooking> get myBookings =>
      _gearBookings.where((b) => b.studentId == currentAuthUid).toList();

  List<GearOrder> get myOrders =>
      _gearOrders.where((o) => o.buyerId == currentAuthUid).toList();

  List<GearBooking> get ownerBookings => _gearBookings;
  List<GearOrder> get ownerOrders => _gearOrders;

  List<GearBooking> get myIncomingBookings {
    final myGearIds = {
      for (final g in _cloudGear)
        if (g.ownerId == currentAuthUid) g.id,
    };
    return _gearBookings.where((b) => myGearIds.contains(b.gearId)).toList();
  }

  List<GearOrder> get myIncomingOrders {
    final myGearIds = {
      for (final g in _cloudGear)
        if (g.ownerId == currentAuthUid) g.id,
    };
    return _gearOrders.where((o) => myGearIds.contains(o.gearId)).toList();
  }

  List<TeamOpening> get teams => _cloudTeams;
  List<RewardItem> get rewards => YuniSeed.rewards;
  List<TeamJoinRequest> get teamRequests => _teamRequests;

  List<TeamMember> membersForTeam(String teamId) =>
      _teamMembers.where((m) => m.teamId == teamId).toList();

  SupabaseClient? get _sb {
    try {
      return Supabase.instance.client;
    } catch (_) {
      return null;
    }
  }

  String get currentAuthUid => _sb?.auth.currentUser?.id ?? currentUser.id;

  bool isTeamOwner(TeamOpening team) => team.ownerId == currentAuthUid;

  TeamJoinRequest? myRequestFor(String teamId) {
    for (final r in _teamRequests) {
      if (r.teamId == teamId && r.requesterId == currentAuthUid) return r;
    }
    return null;
  }

  List<TeamJoinRequest> incomingRequestsFor(String teamId) => _teamRequests
      .where((r) => r.teamId == teamId && r.status == 'pending')
      .toList();

  int get totalIncomingTeamRequests => _cloudTeams
      .where((t) => t.ownerId == currentAuthUid)
      .fold<int>(0, (sum, t) => sum + incomingRequestsFor(t.id).length);

  int get pointsOnHold => _gearBookings
      .where((b) =>
          b.studentId == currentAuthUid &&
          (b.status == 'pending' || b.status == 'confirmed') &&
          b.paymentMethod == 'points')
      .fold<int>(0, (sum, b) => sum + b.totalPoints);

  int get currentXp => (currentUser.baseXp + points).clamp(0, 999);

  Future<void> login() async {
    isLoggedIn = true;
    notifyListeners();
    await _ensureCloudAuth();
    await Future.wait([
      fetchSocialData(),
      fetchTeams(),
      fetchGear(),
      fetchEvents(),
    ]);
    _subscribeMessages();
    startAutoSync();
  }

  void logout() {
    isLoggedIn = false;
    _authEpoch++;
    _syncedProfileUid = null;
    _initialSocialLoaded = false;
    _knownMsgIds.clear();
    _autoSyncTimer?.cancel();
    _autoSyncTimer = null;
    _msgChannel?.unsubscribe();
    _msgChannel = null;
    notifyListeners();
  }

  void startAutoSync() {
    _autoSyncTimer?.cancel();
    _autoSyncTimer = Timer.periodic(const Duration(seconds: 15), (_) {
      if (isLoggedIn) {
        fetchSocialData(silent: true);
        fetchTeams(silent: true);
        fetchEvents(silent: true);
      }
    });
  }

  Future<void> reconnectAndSync() async {
    if (!isLoggedIn) return;
    await _ensureCloudAuth();
    _subscribeMessages();
    startAutoSync();
    await fetchSocialData(silent: true);
  }

  Future<void> selectDebugAccount(int index) async {
    if (index == selectedDebugIndex) return;
    selectedDebugIndex = index;
    selectedRole = index == 0 ? 'MIIT Student' : 'Other Uni';
    _authEpoch++;
    _syncedProfileUid = null;
    _initialSocialLoaded = false;
    _knownMsgIds.clear();
    _friendships = <Friendship>[];
    _messages = <ChatMessage>[];
    notifyListeners();
    try {
      await _sb?.auth.signOut(scope: SignOutScope.local);
    } catch (_) {}
    if (isLoggedIn) {
      await _ensureCloudAuth();
      await Future.wait([fetchSocialData(), fetchTeams()]);
      _subscribeMessages();
      startAutoSync();
    }
  }

  void setRole(String role) {
    selectedRole = role;
    notifyListeners();
  }

  void setAccountRole(YuniRole role) {
    accountRole = role;
    notifyListeners();
  }

  Future<void> restoreSessionIfAvailable() async {
    final sb = _sb;
    if (sb == null) return;
    final user = sb.auth.currentUser;
    if (user == null) return;
    await _loadMyProfile(user.id, fallbackEmail: user.email);
    isLoggedIn = true;
    notifyListeners();
    await Future.wait([
      fetchSocialData(),
      fetchTeams(),
      fetchGear(),
      fetchEvents(),
    ]);
    _subscribeMessages();
    startAutoSync();
  }

  Future<T> _retryOnSocketDrop<T>(Future<T> Function() fn) async {
    try {
      return await fn();
    } catch (e) {
      final msg = e.toString().toLowerCase();
      if (msg.contains('connection closed') ||
          msg.contains('clientexception') ||
          msg.contains('socketexception')) {
        return await fn();
      }
      rethrow;
    }
  }

  Future<String?> sendSignupOtp(String email) async {
    final sb = _sb;
    if (sb == null) return 'Supabase is not initialized.';
    final clean = email.trim().toLowerCase();
    if (!clean.contains('@') || !clean.contains('.')) {
      return 'Please enter a valid email address.';
    }
    try {
      final exists = await _retryOnSocketDrop(
        () => sb.rpc('is_email_registered', params: {'check_email': clean}),
      );
      if (exists == true) {
        return 'An account with this email already exists. Please Sign in instead.';
      }
      await _retryOnSocketDrop(
        () => sb.auth.signInWithOtp(
          email: clean,
          shouldCreateUser: true,
        ),
      );
      return null;
    } on AuthException catch (e) {
      return e.message;
    } catch (e) {
      return 'Failed to send OTP: $e';
    }
  }

  Future<String?> verifySignupOtp(String email, String token) async {
    final sb = _sb;
    if (sb == null) return 'Supabase is not initialized.';
    final clean = email.trim().toLowerCase();
    final otp = token.trim();
    if (otp.length < 6) return 'Enter the 6-digit OTP code.';
    try {
      final res = await _retryOnSocketDrop(
        () => sb.auth.verifyOTP(
          type: OtpType.email,
          email: clean,
          token: otp,
        ),
      );
      if (res.session == null && sb.auth.currentUser == null) {
        return 'Invalid or expired OTP code.';
      }
      return null;
    } on AuthException catch (e) {
      return e.message;
    } catch (e) {
      return 'OTP verification failed: $e';
    }
  }

  Future<bool> isUsernameAvailable(String rawUsername) async {
    final sb = _sb;
    final clean = rawUsername
        .trim()
        .toLowerCase()
        .replaceFirst(RegExp(r'^@'), '')
        .replaceAll(RegExp(r'[^a-z0-9_.]'), '');
    if (sb == null || clean.length < 3) return false;
    final fast = await RustFastClient.instance.isUsernameAvailable(
      clean,
      excludeId: sb.auth.currentUser?.id,
    );
    if (fast != null) return fast;
    try {
      final row = await sb
          .from('profiles')
          .select('id')
          .ilike('username', clean)
          .maybeSingle();
      if (row == null) return true;
      return row['id'] == sb.auth.currentUser?.id;
    } catch (_) {
      return true;
    }
  }

  Future<String?> completeAccountSetup({
    required String username,
    required String displayName,
    required String campus,
    required String password,
  }) async {
    final sb = _sb;
    final user = sb?.auth.currentUser;
    if (sb == null || user == null) {
      return 'Session expired. Please verify OTP again.';
    }
    final cleanUser = username
        .trim()
        .toLowerCase()
        .replaceFirst(RegExp(r'^@'), '')
        .replaceAll(RegExp(r'[^a-z0-9_.]'), '');
    if (cleanUser.length < 3) {
      return 'Username must be at least 3 characters.';
    }
    if (displayName.trim().isEmpty) {
      return 'Display name is required.';
    }
    if (password.length < 6) {
      return 'Password must be at least 6 characters.';
    }
    final available = await isUsernameAvailable(cleanUser);
    if (!available) {
      return 'Username @$cleanUser is already taken. Please choose another.';
    }
    try {
      await sb.auth.updateUser(
        UserAttributes(
          password: password,
          data: {
            'username': cleanUser,
            'display_name': displayName.trim(),
            'campus': campus,
          },
        ),
      );
      await sb.from('profiles').upsert({
        'id': user.id,
        'email': user.email ?? '$cleanUser@yunisonepoint.com',
        'username': cleanUser,
        'display_name': displayName.trim(),
        'campus': campus,
        'bio': '@$cleanUser · $campus',
        'points': 0,
      });
      await _loadMyProfile(user.id, fallbackEmail: user.email);
      _syncedProfileUid = user.id;
      isLoggedIn = true;
      notifyListeners();
      _subscribeMessages();
      startAutoSync();
      Future.wait([
        fetchSocialData(),
        fetchTeams(),
        fetchGear(),
        fetchEvents(),
      ]).ignore();
      return null;
    } on PostgrestException catch (e) {
      if (e.code == '23505') {
        return 'Username @$cleanUser is already taken. Please choose another.';
      }
      return e.message;
    } on AuthException catch (e) {
      return e.message;
    } catch (e) {
      return 'Setup failed: $e';
    }
  }

  Future<String?> signInWithEmailPassword({
    required String email,
    required String password,
  }) async {
    final sb = _sb;
    if (sb == null) return 'Supabase is not initialized.';
    final clean = email.trim().toLowerCase();
    try {
      final res = await _retryOnSocketDrop(
        () => sb.auth.signInWithPassword(
          email: clean,
          password: password,
        ),
      );
      final user = res.user;
      if (user == null) return 'Invalid email or password.';
      await _loadMyProfile(user.id, fallbackEmail: clean);
      if (accountRole == YuniRole.highPrivilege) {
        // Admin safety: require 6-digit email OTP before opening Admin Dashboard.
        await _retryOnSocketDrop(
          () => sb.auth.signInWithOtp(
            email: clean,
            shouldCreateUser: false,
          ),
        );
        return 'ADMIN_2FA_REQUIRED';
      }
      _syncedProfileUid = user.id;
      isLoggedIn = true;
      notifyListeners();
      _subscribeMessages();
      startAutoSync();
      Future.wait([
        fetchSocialData(),
        fetchTeams(),
        fetchGear(),
        fetchEvents(),
      ]).ignore();
      return null;
    } on AuthException catch (e) {
      return e.message;
    } catch (e) {
      return 'Sign in failed: $e';
    }
  }

  /// Resends the 6-digit 2FA OTP to an admin account after password sign-in.
  Future<String?> resendAdmin2faOtp(String email) async {
    final sb = _sb;
    if (sb == null) return 'Supabase is not initialized.';
    final clean = email.trim().toLowerCase();
    try {
      await _retryOnSocketDrop(
        () => sb.auth.signInWithOtp(
          email: clean,
          shouldCreateUser: false,
        ),
      );
      return null;
    } on AuthException catch (e) {
      return e.message;
    } catch (e) {
      return 'Failed to send OTP: $e';
    }
  }

  /// Verifies the 6-digit 2FA OTP and unlocks the Admin Dashboard.
  Future<String?> verifyAdmin2faOtp({
    required String email,
    required String token,
  }) async {
    final sb = _sb;
    if (sb == null) return 'Supabase is not initialized.';
    final clean = email.trim().toLowerCase();
    final otp = token.trim();
    if (otp.length < 6) return 'Enter the 6-digit OTP code.';
    try {
      final res = await _retryOnSocketDrop(
        () => sb.auth.verifyOTP(
          type: OtpType.email,
          email: clean,
          token: otp,
        ),
      );
      final user = res.user ?? sb.auth.currentUser;
      if (user == null) return 'Invalid or expired OTP code.';
      await _loadMyProfile(user.id, fallbackEmail: clean);
      _syncedProfileUid = user.id;
      isLoggedIn = true;
      notifyListeners();
      _subscribeMessages();
      startAutoSync();
      Future.wait([
        fetchSocialData(),
        fetchTeams(),
        fetchGear(),
        fetchEvents(),
      ]).ignore();
      return null;
    } on AuthException catch (e) {
      return e.message;
    } catch (e) {
      return 'Verification failed: $e';
    }
  }

  Future<void> _loadMyProfile(String uid, {String? fallbackEmail}) async {
    final sb = _sb;
    if (sb == null) return;
    try {
      final row =
          await sb.from('profiles').select().eq('id', uid).maybeSingle();
      if (row != null) {
        _myProfile = StudentProfile.fromMap(row);
        points = _myProfile!.points;
        moneyMmk = (row['wallet_mmk'] as num?)?.toInt() ?? moneyMmk;
        selectedRole = _myProfile!.campus;
        final role = row['role'] as String? ?? 'student';
        accountRole =
            role == 'admin' ? YuniRole.highPrivilege : YuniRole.student;
      } else if (fallbackEmail != null) {
        final fallbackUser = fallbackEmail
            .split('@')
            .first
            .toLowerCase()
            .replaceAll(RegExp(r'[^a-z0-9_.]'), '');
        await sb.from('profiles').upsert({
          'id': uid,
          'email': fallbackEmail,
          'username': fallbackUser,
          'display_name': fallbackUser,
          'campus': 'MIIT',
        });
        final created =
            await sb.from('profiles').select().eq('id', uid).maybeSingle();
        if (created != null) {
          _myProfile = StudentProfile.fromMap(created);
        }
      }
    } catch (_) {}
  }

  /// Stores the device's FCM token on the signed-in user's profile row.
  Future<void> syncFcmToken(String token) async {
    final sb = _sb;
    final uid = sb?.auth.currentUser?.id;
    if (sb == null || uid == null || token.trim().isEmpty) return;
    try {
      await sb
          .from('profiles')
          .update({'fcm_token': token.trim()}).eq('id', uid);
    } catch (_) {}
  }

  /// Uploads a custom profile image to the Rust WebP media service (with Supabase fallback).
  Future<String?> uploadProfileAvatar(Uint8List bytes, String ext) async {
    final sb = _sb;
    final uid = sb?.auth.currentUser?.id;
    if (sb == null || uid == null) return null;
    final fastUrl = await RustFastClient.instance.uploadMedia(
      bytes,
      bucket: 'avatars',
      maxDim: 512,
    );
    if (fastUrl != null) return fastUrl;
    final cleanExt = ext.toLowerCase().replaceAll('.', '');
    final safeExt = cleanExt.isEmpty ? 'jpg' : cleanExt;
    final path = '$uid/avatar_${DateTime.now().millisecondsSinceEpoch}.$safeExt';
    try {
      await sb.storage.from('avatars').uploadBinary(
            path,
            bytes,
            fileOptions: FileOptions(
              contentType: safeExt == 'png' ? 'image/png' : 'image/jpeg',
              upsert: true,
            ),
          );
      return sb.storage.from('avatars').getPublicUrl(path);
    } catch (_) {
      return null;
    }
  }

  /// Updates the current user's profile fields (name, username, campus, major, bio, avatarUrl).
  Future<String?> updateMyProfile({
    required String displayName,
    String? username,
    required String campus,
    required String major,
    required String bio,
    String? avatarUrl,
  }) async {
    final sb = _sb;
    final uid = sb?.auth.currentUser?.id;
    if (sb == null || uid == null) return 'Not signed in';
    final cleanName = displayName.trim();
    if (cleanName.isEmpty) return 'Display name cannot be empty';

    final updates = <String, dynamic>{
      'display_name': cleanName,
      'campus': campus.trim().isEmpty ? 'MIIT' : campus.trim(),
      'major': major.trim(),
      'bio': bio.trim(),
      'avatar_url': avatarUrl,
    };

    if (username != null) {
      final cleanUser = username
          .trim()
          .toLowerCase()
          .replaceFirst(RegExp(r'^@'), '')
          .replaceAll(RegExp(r'[^a-z0-9_.]'), '');
      if (cleanUser.length < 3) {
        return 'Username must be at least 3 characters (a-z, 0-9, _, .)';
      }
      final currentUser = (_myProfile?.username ?? '').trim().toLowerCase();
      if (cleanUser != currentUser) {
        final existing = await sb
            .from('profiles')
            .select('id')
            .ilike('username', cleanUser)
            .neq('id', uid)
            .maybeSingle();
        if (existing != null) {
          return 'Username @$cleanUser is already taken';
        }
      }
      updates['username'] = cleanUser;
    }

    try {
      await sb.from('profiles').update(updates).eq('id', uid);
      await _loadMyProfile(uid);
      final idx = _profiles.indexWhere((p) => p.id == uid);
      if (idx >= 0 && _myProfile != null) {
        _profiles[idx] = _myProfile!;
      }
      notifyListeners();
      return null;
    } catch (e) {
      final msg = e.toString().toLowerCase();
      if (msg.contains('duplicate') || msg.contains('unique')) {
        return 'That @username is already taken';
      }
      return 'Could not save profile: $e';
    }
  }

  Future<bool> _ensureCloudAuth() async {
    final sb = _sb;
    if (sb == null) return false;
    final current = sb.auth.currentUser;
    if (current != null) {
      if (_syncedProfileUid != current.id || _myProfile == null) {
        await _loadMyProfile(current.id, fallbackEmail: current.email);
        if (_myProfile != null) {
          _syncedProfileUid = current.id;
        }
      }
      return true;
    }
    return false;
  }

  // ---------------- SOCIAL, FRIENDS, 1-ON-1 CHAT & GROUP CHAT ----------------
  StudentProfile? profileFor(String userId) {
    for (final p in _profiles) {
      if (p.id == userId) return p;
    }
    return null;
  }

  List<StudentProfile> searchStudents(String query) {
    final q = query.trim().toLowerCase().replaceFirst(RegExp(r'^@'), '');
    if (q.isEmpty) return const <StudentProfile>[];
    final me = currentAuthUid;
    return _profiles.where((p) {
      if (p.id == me) return false;
      return p.username.toLowerCase().contains(q) ||
          p.displayName.toLowerCase().contains(q) ||
          p.id.toLowerCase().contains(q);
    }).toList();
  }

  Friendship? friendshipWith(String otherId) {
    final me = currentAuthUid;
    for (final f in _friendships) {
      if ((f.requesterId == me && f.addresseeId == otherId) ||
          (f.requesterId == otherId && f.addresseeId == me)) {
        return f;
      }
    }
    return null;
  }

  List<Friendship> get incomingFriendRequests => _friendships
      .where((f) => f.addresseeId == currentAuthUid && f.status == 'pending')
      .toList();

  List<StudentProfile> get myFriends {
    final me = currentAuthUid;
    final friendIds = <String>{};
    for (final f in _friendships) {
      if (f.status != 'accepted') continue;
      if (f.requesterId == me) friendIds.add(f.addresseeId);
      if (f.addresseeId == me) friendIds.add(f.requesterId);
    }
    return _profiles.where((p) => friendIds.contains(p.id)).toList();
  }

  List<ChatMessage> messagesWith(String otherId) {
    final me = currentAuthUid;
    final list = _messages
        .where((m) =>
            (m.senderId == me && m.receiverId == otherId) ||
            (m.senderId == otherId && m.receiverId == me))
        .toList();
    list.sort((a, b) => a.createdAt.compareTo(b.createdAt));
    return list;
  }

  int unreadCountFrom(String otherId) => _messages
      .where((m) =>
          m.senderId == otherId &&
          m.receiverId == currentAuthUid &&
          !m.isRead)
      .length;

  int get totalUnreadMessages => _messages
      .where((m) => m.receiverId == currentAuthUid && !m.isRead)
      .length;

  List<TeamOpening> get myGroupTeams {
    final me = currentAuthUid;
    return _cloudTeams.where((t) {
      if (t.ownerId == me) return true;
      return _teamMembers.any((m) => m.teamId == t.id && m.userId == me);
    }).toList();
  }

  List<GroupMessage> groupMessagesFor(String teamId) {
    final list = _groupMessages.where((m) => m.teamId == teamId).toList();
    list.sort((a, b) => a.createdAt.compareTo(b.createdAt));
    return list;
  }

  Future<void> fetchSocialData({bool silent = false}) async {
    final sb = _sb;
    if (sb == null || _socialSyncing) return;
    _socialSyncing = true;
    final epoch = _authEpoch;
    try {
      await _ensureCloudAuth();
      if (epoch != _authEpoch) return;
      final uid = sb.auth.currentUser?.id;

      final results = await Future.wait([
        sb.from('profiles').select(),
        if (uid != null)
          sb
              .from('friendships')
              .select()
              .or('requester_id.eq.$uid,addressee_id.eq.$uid')
        else
          Future.value(<dynamic>[]),
        if (uid != null)
          sb
              .from('messages')
              .select()
              .or('sender_id.eq.$uid,receiver_id.eq.$uid')
              .order('created_at', ascending: true)
        else
          Future.value(<dynamic>[]),
        sb.from('chat_groups').select().order('created_at', ascending: false),
        sb.from('chat_group_members').select(),
        sb
            .from('chat_group_messages')
            .select()
            .order('created_at', ascending: true),
      ]);

      if (epoch != _authEpoch) return;

      _profiles = (results[0] as List)
          .map((e) => StudentProfile.fromMap(e as Map<String, dynamic>))
          .toList();

      if (uid != null) {
        _friendships = (results[1] as List)
            .map((e) => Friendship.fromMap(e as Map<String, dynamic>))
            .toList();

        final serverMsgs = (results[2] as List)
            .map((e) => ChatMessage.fromMap(e as Map<String, dynamic>))
            .toList();
        final byId = <String, ChatMessage>{for (final m in serverMsgs) m.id: m};
        for (final existing in _messages) {
          if (existing.isPending) {
            byId[existing.id] = existing;
          } else if (byId.containsKey(existing.id) &&
              existing.isRead &&
              !byId[existing.id]!.isRead) {
            byId[existing.id] = existing;
          }
        }
        _messages = byId.values.toList();
      }

      final grpRows = results[3] as List;
      final grpMemRows = results[4] as List;
      final grpCounts = <String, int>{};
      _myGroupIds.clear();
      for (final m in grpMemRows) {
        final gid = m['group_id'] as String? ?? '';
        final muid = m['user_id'] as String? ?? '';
        grpCounts[gid] = (grpCounts[gid] ?? 0) + 1;
        if (uid != null && muid == uid) _myGroupIds.add(gid);
      }
      _chatGroups = grpRows
          .map((e) => ChatGroup.fromMap(
                e as Map<String, dynamic>,
                memberCount: grpCounts[e['id'] as String? ?? ''] ?? 1,
              ))
          .toList();

      final serverGroupMsgs = (results[5] as List)
          .map((e) => GroupMessage.fromMap(e as Map<String, dynamic>))
          .toList();
      final pendingGroupMsgs =
          _groupMessages.where((m) => m.isPending).toList();
      _groupMessages = [...serverGroupMsgs, ...pendingGroupMsgs];

      if (!_initialSocialLoaded) {
        _initialSocialLoaded = true;
        if (uid != null) {
          for (final m in _messages) {
            _knownMsgIds.add('dm:${m.id}');
          }
          for (final gm in serverGroupMsgs) {
            _knownMsgIds.add('grp:${gm.id}');
          }
        }
      } else if (uid != null) {
        for (final m in _messages) {
          final k = 'dm:${m.id}';
          if (_knownMsgIds.contains(k)) continue;
          _knownMsgIds.add(k);
          if (m.receiverId == uid && m.senderId != uid && !m.isRead) {
            final sender = profileFor(m.senderId)?.displayName ?? 'New message';
            onIncomingNotification?.call(
              sender,
              m.body,
              k,
              peerId: m.senderId,
            );
          }
        }
        for (final gm in serverGroupMsgs) {
          final k = 'grp:${gm.id}';
          if (_knownMsgIds.contains(k)) continue;
          _knownMsgIds.add(k);
          if (gm.senderId != uid && _myGroupIds.contains(gm.teamId)) {
            final gname = _chatGroups
                    .where((g) => g.id == gm.teamId)
                    .map((g) => g.name)
                    .firstOrNull ??
                'Group Chat';
            onIncomingNotification?.call(
              gname,
              '${gm.senderName} -> ${gm.body}',
              k,
              groupId: gm.teamId,
            );
          }
        }
      }

      notifyListeners();
    } catch (_) {
      if (!silent) notifyListeners();
    } finally {
      _socialSyncing = false;
    }
  }

  void _subscribeMessages() {
    final sb = _sb;
    final uid = sb?.auth.currentUser?.id;
    if (sb == null || uid == null) return;
    _msgChannel?.unsubscribe();
    _msgChannel = sb
        .channel('yuni-chat-$uid')
        .onPostgresChanges(
          event: PostgresChangeEvent.insert,
          schema: 'public',
          table: 'messages',
          callback: (payload) {
            final row = payload.newRecord;
            if (row['sender_id'] == uid || row['receiver_id'] == uid) {
              final msg = ChatMessage.fromMap(row);
              if (!_messages.any((m) => m.id == msg.id)) {
                _messages.add(msg);
                notifyListeners();
              }
            }
          },
        )
        .onPostgresChanges(
          event: PostgresChangeEvent.update,
          schema: 'public',
          table: 'messages',
          callback: (payload) {
            final row = payload.newRecord;
            if (row['sender_id'] == uid || row['receiver_id'] == uid) {
              final updated = ChatMessage.fromMap(row);
              final idx = _messages.indexWhere((m) => m.id == updated.id);
              if (idx >= 0) {
                _messages[idx] = updated;
                notifyListeners();
              }
            }
          },
        )
        .onPostgresChanges(
          event: PostgresChangeEvent.insert,
          schema: 'public',
          table: 'chat_group_messages',
          callback: (payload) {
            final msg = GroupMessage.fromMap(payload.newRecord);
            if (!_groupMessages.any((m) => m.id == msg.id)) {
              _groupMessages.add(msg);
              notifyListeners();
            }
          },
        )
        .onPostgresChanges(
          event: PostgresChangeEvent.all,
          schema: 'public',
          table: 'friendships',
          callback: (_) {
            fetchSocialData(silent: true);
          },
        )
        .subscribe();
  }

  Future<String> sendFriendRequest(String targetUserId) async {
    final sb = _sb;
    if (sb == null || !(await _ensureCloudAuth())) return 'Offline';
    final me = currentAuthUid;
    if (targetUserId == me) return 'Cannot add yourself.';
    try {
      final existing = friendshipWith(targetUserId);
      if (existing != null) {
        if (existing.status == 'accepted') return 'Already friends!';
        if (existing.status == 'pending') return 'Request already pending.';
        await sb.from('friendships').delete().eq('id', existing.id);
      }
      await sb.from('friendships').insert({
        'requester_id': me,
        'addressee_id': targetUserId,
        'status': 'pending',
      });
      await fetchSocialData();
      return 'Friend request sent!';
    } catch (e) {
      return 'Request failed: $e';
    }
  }

  Future<String> respondFriendRequest(
    Friendship f, {
    required bool accept,
  }) async {
    final sb = _sb;
    if (sb == null) return 'Offline';
    try {
      await sb
          .from('friendships')
          .update({'status': accept ? 'accepted' : 'declined'}).eq('id', f.id);
      await fetchSocialData();
      return accept ? 'Friend added!' : 'Request declined.';
    } catch (e) {
      return 'Error: $e';
    }
  }

  Future<String> cancelOrRemoveFriend(String otherUserId) async {
    final sb = _sb;
    final existing = friendshipWith(otherUserId);
    if (sb == null || existing == null) return 'Not found';
    try {
      await sb.from('friendships').delete().eq('id', existing.id);
      await fetchSocialData();
      return 'Removed.';
    } catch (e) {
      return 'Error: $e';
    }
  }

  Future<void> sendMessage(String receiverId, String body) async {
    final sb = _sb;
    final clean = body.trim();
    if (sb == null || clean.isEmpty) return;
    final tempId = 'temp-${DateTime.now().microsecondsSinceEpoch}';
    final tempMsg = ChatMessage(
      id: tempId,
      senderId: currentAuthUid,
      receiverId: receiverId,
      body: clean,
      isRead: false,
      isPending: true,
      createdAt: DateTime.now(),
    );
    _messages.add(tempMsg);
    notifyListeners();

    if (!(await _ensureCloudAuth())) {
      _messages.removeWhere((m) => m.id == tempId);
      notifyListeners();
      return;
    }

    try {
      final inserted = await sb
          .from('messages')
          .insert({
            'sender_id': currentAuthUid,
            'receiver_id': receiverId,
            'body': clean,
          })
          .select()
          .single();
      final msg = ChatMessage.fromMap(inserted);
      _messages.removeWhere((m) => m.id == tempId);
      if (!_messages.any((m) => m.id == msg.id)) {
        _messages.add(msg);
      }
      notifyListeners();
    } catch (_) {
      _messages.removeWhere((m) => m.id == tempId);
      notifyListeners();
    }
  }

  Future<void> markConversationRead(String otherId) async {
    final sb = _sb;
    final me = currentAuthUid;
    if (sb == null || sb.auth.currentUser == null) return;
    final hasUnread = _messages.any(
        (m) => m.senderId == otherId && m.receiverId == me && !m.isRead);
    if (!hasUnread) return;
    try {
      await sb
          .from('messages')
          .update({'is_read': true})
          .eq('sender_id', otherId)
          .eq('receiver_id', me)
          .eq('is_read', false);
    } catch (_) {}
    _messages = _messages
        .map((m) => (m.senderId == otherId && m.receiverId == me)
            ? ChatMessage(
                id: m.id,
                senderId: m.senderId,
                receiverId: m.receiverId,
                body: m.body,
                isRead: true,
                createdAt: m.createdAt,
              )
            : m)
        .toList();
    notifyListeners();
  }

  Future<void> sendGroupMessage(String groupId, String body) async {
    final sb = _sb;
    final clean = body.trim();
    if (sb == null || clean.isEmpty || !(await _ensureCloudAuth())) return;
    final tempId = 'temp-${DateTime.now().microsecondsSinceEpoch}';
    final tempMsg = GroupMessage(
      id: tempId,
      teamId: groupId,
      senderId: currentAuthUid,
      senderName: currentUser.name,
      body: clean,
      isPending: true,
      createdAt: DateTime.now(),
    );
    _groupMessages.add(tempMsg);
    notifyListeners();

    try {
      final inserted = await sb
          .from('chat_group_messages')
          .insert({
            'group_id': groupId,
            'sender_id': currentAuthUid,
            'sender_name': currentUser.name,
            'body': clean,
          })
          .select()
          .single();
      final msg = GroupMessage.fromMap(inserted);
      _groupMessages.removeWhere((m) => m.id == tempId);
      if (!_groupMessages.any((m) => m.id == msg.id)) {
        _groupMessages.add(msg);
      }
      notifyListeners();
    } catch (_) {
      _groupMessages.removeWhere((m) => m.id == tempId);
      notifyListeners();
    }
  }

  Future<(ChatGroup?, String)> createChatGroup({
    required String name,
    String description = '',
    String? avatarUrl,
  }) async {
    final sb = _sb;
    if (sb == null || !(await _ensureCloudAuth())) {
      return (null, 'Connect to internet to create group');
    }
    final cleanName = name.trim();
    if (cleanName.isEmpty) return (null, 'Group name is required');
    try {
      final code =
          'GRP-${DateTime.now().millisecondsSinceEpoch.toRadixString(36).toUpperCase().substring(4)}';
      final inserted = await sb
          .from('chat_groups')
          .insert({
            'name': cleanName,
            'description': description.trim(),
            'invite_code': code,
            'creator_id': currentAuthUid,
            'creator_name': currentUser.name,
            if (avatarUrl != null && avatarUrl.isNotEmpty)
              'avatar_url': avatarUrl,
          })
          .select()
          .single();
      await sb.from('chat_group_members').insert({
        'group_id': inserted['id'],
        'user_id': currentAuthUid,
        'member_name': currentUser.name,
        'role': 'owner',
      });
      await fetchSocialData();
      final group = ChatGroup.fromMap(inserted, memberCount: 1);
      return (group, 'Group "$cleanName" created! Invite: ${group.inviteLink}');
    } catch (e) {
      return (null, 'Could not create group: $e');
    }
  }

  /// Uploads a group chat photo to the Rust WebP media service (with Supabase fallback).
  Future<String?> uploadGroupAvatar(Uint8List bytes, String ext) async {
    final sb = _sb;
    final uid = sb?.auth.currentUser?.id;
    if (sb == null || uid == null) return null;
    final fastUrl = await RustFastClient.instance.uploadMedia(
      bytes,
      bucket: 'group-avatars',
      maxDim: 720,
    );
    if (fastUrl != null) return fastUrl;
    final cleanExt = ext.toLowerCase().replaceAll('.', '');
    final safeExt = cleanExt.isEmpty ? 'jpg' : cleanExt;
    final path =
        'groups/$uid/group_${DateTime.now().millisecondsSinceEpoch}.$safeExt';
    try {
      await sb.storage.from('avatars').uploadBinary(
            path,
            bytes,
            fileOptions: FileOptions(
              contentType: safeExt == 'png' ? 'image/png' : 'image/jpeg',
              upsert: true,
            ),
          );
      return sb.storage.from('avatars').getPublicUrl(path);
    } catch (_) {
      return null;
    }
  }

  /// Updates an existing group chat's name, description, and optional photo URL.
  Future<String?> updateChatGroup({
    required String groupId,
    required String name,
    String description = '',
    String? avatarUrl,
  }) async {
    final sb = _sb;
    if (sb == null || !(await _ensureCloudAuth())) {
      return 'Connect to internet to update group';
    }
    final cleanName = name.trim();
    if (cleanName.isEmpty) return 'Group name cannot be empty';
    try {
      await sb.from('chat_groups').update({
        'name': cleanName,
        'description': description.trim(),
        'avatar_url': avatarUrl,
      }).eq('id', groupId);
      await fetchSocialData();
      return null;
    } catch (e) {
      return 'Could not update group: $e';
    }
  }

  Future<(ChatGroup?, String)> joinGroupByInvite(String rawInvite) async {
    final sb = _sb;
    if (sb == null || !(await _ensureCloudAuth())) {
      return (null, 'Connect to internet to join group');
    }
    final code = rawInvite
        .trim()
        .toUpperCase()
        .replaceFirst('YUNI://JOIN/', '');
    if (code.isEmpty) return (null, 'Enter an invite code or link.');
    try {
      final row = await sb
          .from('chat_groups')
          .select()
          .eq('invite_code', code)
          .maybeSingle();
      if (row == null) return (null, 'Invalid invite link or code ($code).');
      final gid = row['id'] as String;
      await sb.from('chat_group_members').upsert({
        'group_id': gid,
        'user_id': currentAuthUid,
        'member_name': currentUser.name,
        'role': 'member',
      }, onConflict: 'group_id,user_id');
      await fetchSocialData();
      final joined = myChatGroups
              .where((g) => g.id == gid)
              .cast<ChatGroup?>()
              .firstWhere((_) => true, orElse: () => null) ??
          ChatGroup.fromMap(row, memberCount: 1);
      return (joined, 'Joined "${row['name']}"!');
    } catch (e) {
      return (null, 'Failed to join: $e');
    }
  }

  Future<String> sendGroupInviteToFriend(
    String friendId,
    ChatGroup group,
  ) async {
    await sendMessage(
      friendId,
      'INVITE::${group.inviteCode}::${group.name}',
    );
    return 'Invite sent to friend!';
  }

  Future<String> deleteChatGroup(String groupId) async {
    final sb = _sb;
    if (sb == null || !(await _ensureCloudAuth())) {
      return 'Connect to internet to delete group';
    }
    try {
      await sb.from('chat_groups').delete().eq('id', groupId);
      _chatGroups.removeWhere((g) => g.id == groupId);
      _myGroupIds.remove(groupId);
      _groupMessages.removeWhere((m) => m.teamId == groupId);
      notifyListeners();
      return 'Group deleted.';
    } catch (e) {
      return 'Could not delete group: $e';
    }
  }

  // ---------------- TEAMS ----------------
  final Set<String> _respondingRequestIds = <String>{};
  bool isRespondingToRequest(String requestId) =>
      _respondingRequestIds.contains(requestId);

  Future<void> fetchTeams({bool silent = false}) async {
    final sb = _sb;
    if (sb == null) return;
    if (!silent) {
      teamsLoading = true;
      teamsError = null;
      notifyListeners();
    }

    try {
      await _ensureCloudAuth();
      final teamRows = await _retryOnSocketDrop(
        () => sb.from('teams').select().order('created_at', ascending: false),
      );
      final reqRows = await _retryOnSocketDrop(
        () => sb.from('team_requests').select(),
      );
      final memberRows = await _retryOnSocketDrop(
        () => sb.from('team_members').select(),
      );

      _teamMembers = (memberRows as List).map((m) {
        return TeamMember(
          id: m['id'] as String? ?? '',
          teamId: m['team_id'] as String,
          userId: m['user_id'] as String? ?? '',
          memberName: m['member_name'] as String? ?? 'Member',
          role: m['role'] as String? ?? 'Member',
        );
      }).toList();

      final counts = <String, int>{};
      for (final m in _teamMembers) {
        counts[m.teamId] = (counts[m.teamId] ?? 0) + 1;
      }

      _cloudTeams = (teamRows as List).map((row) {
        final id = row['id'] as String;
        return TeamOpening(
          id: id,
          teamName: row['team_name'] as String? ?? 'Untitled Team',
          roleNeeded: row['role_needed'] as String? ?? 'Teammate',
          campusLabel: row['campus_label'] as String? ?? 'Open Campus',
          summary: row['summary'] as String? ?? '',
          category: row['category'] as String? ?? 'Hackathon',
          logoUrl: row['logo_url'] as String?,
          maxMembers: (row['max_members'] as num?)?.toInt() ?? 4,
          ownerId: row['owner_id'] as String? ?? '',
          ownerName: row['owner_name'] as String? ?? 'Student',
          memberCount: (counts[id] ?? 1).clamp(1, 99),
        );
      }).toList();

      _teamRequests = (reqRows as List).map((row) {
        return TeamJoinRequest(
          id: row['id'] as String,
          teamId: row['team_id'] as String,
          requesterId: row['requester_id'] as String,
          requesterName: row['requester_name'] as String? ?? 'Student',
          note: row['note'] as String? ?? '',
          status: row['status'] as String? ?? 'pending',
        );
      }).toList();

      requestedTeamIds
        ..clear()
        ..addAll(
          _teamRequests
              .where((r) =>
                  r.requesterId == currentAuthUid && r.status == 'pending')
              .map((r) => r.teamId),
        );

      teamsCloudConnected = true;
    } catch (_) {
      teamsCloudConnected = false;
    } finally {
      if (!silent) teamsLoading = false;
      notifyListeners();
    }
  }

  Future<String> createTeam({
    required String teamName,
    required String roleNeeded,
    required String campusLabel,
    required String summary,
    String category = 'Hackathon',
    String? logoUrl,
    int maxMembers = 4,
  }) async {
    final sb = _sb;
    if (sb == null || !(await _ensureCloudAuth())) {
      return 'Connect to internet to publish team';
    }
    try {
      final uid = sb.auth.currentUser?.id;
      if (uid == null) return 'Please sign in first to publish a team';
      final cleanCat = category.trim().isEmpty ? 'Hackathon' : category.trim();
      final inserted = await _retryOnSocketDrop(
        () => sb
            .from('teams')
            .insert({
              'team_name': teamName.trim(),
              'role_needed': roleNeeded.trim(),
              'campus_label': campusLabel.trim(),
              'summary': summary.trim(),
              'category': cleanCat,
              'logo_url': logoUrl,
              'max_members': maxMembers,
              'owner_id': uid,
              'owner_name': currentUser.name,
            })
            .select()
            .single(),
      );

      await _retryOnSocketDrop(
        () => sb.from('team_members').insert({
          'team_id': inserted['id'],
          'user_id': uid,
          'member_name': currentUser.name,
          'role': 'Owner',
        }),
      );

      await fetchTeams();
      return 'Team created!';
    } catch (e) {
      return 'Failed to create team: $e';
    }
  }

  Future<String> toggleTeamRequestCloud(String teamId, {String note = ''}) async {
    final sb = _sb;
    if (sb == null || !teamsCloudConnected) {
      return toggleTeamRequest(teamId);
    }
    try {
      final uid = sb.auth.currentUser?.id;
      if (uid == null) return 'Please sign in first';
      final existing = myRequestFor(teamId);
      if (existing != null) {
        await _retryOnSocketDrop(
          () => sb.from('team_requests').delete().eq('id', existing.id),
        );
        await fetchTeams();
        return 'Join request withdrawn';
      }
      await _retryOnSocketDrop(
        () => sb.from('team_requests').insert({
          'team_id': teamId,
          'requester_id': uid,
          'requester_name': currentUser.name,
          'note': note.trim(),
          'status': 'pending',
        }),
      );
      await fetchTeams();
      return 'Team request sent!';
    } catch (e) {
      return 'Request failed: $e';
    }
  }

  Future<String> respondToRequest(
    TeamJoinRequest req, {
    required bool approve,
  }) async {
    final sb = _sb;
    if (sb == null) return 'Offline';
    if (_respondingRequestIds.contains(req.id)) return 'Processing...';
    _respondingRequestIds.add(req.id);
    notifyListeners();
    try {
      await _retryOnSocketDrop(
        () => sb
            .from('team_requests')
            .update({'status': approve ? 'approved' : 'rejected'})
            .eq('id', req.id),
      );

      if (approve) {
        await _retryOnSocketDrop(
          () => sb.from('team_members').upsert(
            {
              'team_id': req.teamId,
              'user_id': req.requesterId,
              'member_name': req.requesterName,
              'role': 'Member',
            },
            onConflict: 'team_id,user_id',
          ),
        );
      }
      await fetchTeams();
      return approve ? 'Member approved!' : 'Request declined';
    } catch (e) {
      return 'Action failed: $e';
    } finally {
      _respondingRequestIds.remove(req.id);
      notifyListeners();
    }
  }

  Future<String> updateTeam({
    required String teamId,
    required String teamName,
    required String roleNeeded,
    required String campusLabel,
    required String summary,
    required String category,
    String? logoUrl,
    int maxMembers = 4,
  }) async {
    final sb = _sb;
    if (sb == null || !(await _ensureCloudAuth())) {
      return 'Connect to internet to update team';
    }
    if (teamName.trim().length < 2) {
      return 'Team name must be at least 2 characters';
    }
    try {
      await _retryOnSocketDrop(
        () => sb.from('teams').update({
          'team_name': teamName.trim(),
          'role_needed': roleNeeded.trim().isEmpty
              ? 'Teammate'
              : roleNeeded.trim(),
          'campus_label': campusLabel.trim().isEmpty
              ? 'Open Campus'
              : campusLabel.trim(),
          'summary': summary.trim(),
          'category': category.trim().isEmpty ? 'Hackathon' : category.trim(),
          'logo_url': logoUrl,
          'max_members': maxMembers,
        }).eq('id', teamId),
      );
      await fetchTeams();
      return 'Team updated!';
    } catch (e) {
      return 'Update failed: $e';
    }
  }

  Future<String> removeTeamMember(String memberId) async {
    final sb = _sb;
    if (sb == null || !(await _ensureCloudAuth())) {
      return 'Offline';
    }
    try {
      await _retryOnSocketDrop(
        () => sb.from('team_members').delete().eq('id', memberId),
      );
      await fetchTeams();
      return 'Member removed';
    } catch (e) {
      return 'Remove failed: $e';
    }
  }

  Future<String> deleteTeam(String teamId) async {
    final sb = _sb;
    if (sb == null || !teamsCloudConnected) {
      _cloudTeams.removeWhere((t) => t.id == teamId);
      notifyListeners();
      return 'Team deleted';
    }
    try {
      await sb.from('teams').delete().eq('id', teamId);
      await fetchTeams();
      return 'Team deleted';
    } catch (e) {
      return 'Delete failed: $e';
    }
  }

  // ---------------- GEAR MARKETPLACE & BOOKINGS ----------------
  Future<void> fetchGear() async {
    final sb = _sb;
    if (sb == null) return;
    gearLoading = true;
    gearError = null;
    notifyListeners();
    try {
      await _ensureCloudAuth();
      final res = await _gearService.fetchAll(sb);
      _cloudGear = res.items;
      _gearBookings = res.bookings;
      _gearOrders = res.orders;
      gearCloudConnected = true;
    } catch (_) {
      gearCloudConnected = false;
      gearError = 'Offline or unavailable';
    } finally {
      gearLoading = false;
      notifyListeners();
    }
  }

  Future<String?> uploadGearImage(Uint8List bytes, String fileName) async {
    final sb = _sb;
    if (sb == null || !(await _ensureCloudAuth())) return null;
    try {
      return await _retryOnSocketDrop(
        () => _gearService.uploadImage(sb, bytes, fileName),
      );
    } catch (_) {
      return null;
    }
  }

  Future<String> createGearListing({
    required String name,
    required String description,
    required String pickupPlace,
    required int rentPointsPerDay,
    required int rentMmkPerDay,
    required int buyPriceMmk,
    int buyPoints = 0,
    required int stockQty,
    required bool isForRent,
    required bool isForBuy,
    String? imageUrl,
  }) async {
    final sb = _sb;
    if (sb == null || !(await _ensureCloudAuth())) {
      return 'Connect to internet to publish gear';
    }
    try {
      await _gearService.createListing(
        sb,
        ownerId: currentAuthUid,
        ownerName: isHighPrivilege ? 'High Privilege' : currentUser.name,
        name: name,
        description: description,
        pickupPlace: pickupPlace,
        rentPointsPerDay: rentPointsPerDay,
        rentMmkPerDay: rentMmkPerDay,
        buyPriceMmk: buyPriceMmk,
        buyPoints: buyPoints,
        stockQty: stockQty,
        isForRent: isForRent,
        isForBuy: isForBuy,
        imageUrl: imageUrl,
      );
      await fetchGear();
      return 'Hardware listed!';
    } catch (e) {
      return 'Failed to list gear: $e';
    }
  }

  Future<String> updateGearStock(String gearId, int newStock) async {
    final sb = _sb;
    if (sb == null) return 'Offline';
    try {
      await _gearService.updateStock(sb, gearId, newStock.clamp(0, 999));
      await fetchGear();
      return 'Stock updated';
    } catch (e) {
      return 'Stock update failed: $e';
    }
  }

  Future<String> updateGearListing({
    required String gearId,
    required String name,
    required String description,
    required String pickupPlace,
    required int rentPointsPerDay,
    required int rentMmkPerDay,
    required int buyPriceMmk,
    int buyPoints = 0,
    required int stockQty,
    required bool isForRent,
    required bool isForBuy,
    String? imageUrl,
  }) async {
    final sb = _sb;
    if (sb == null || !(await _ensureCloudAuth())) {
      return 'Connect to internet to update gear';
    }
    try {
      await _gearService.updateListing(
        sb,
        gearId,
        name: name,
        description: description,
        pickupPlace: pickupPlace,
        rentPointsPerDay: rentPointsPerDay,
        rentMmkPerDay: rentMmkPerDay,
        buyPriceMmk: buyPriceMmk,
        buyPoints: buyPoints,
        stockQty: stockQty,
        isForRent: isForRent,
        isForBuy: isForBuy,
        imageUrl: imageUrl,
      );
      await fetchGear();
      return 'Listing updated!';
    } catch (e) {
      return 'Update failed: $e';
    }
  }

  Future<String> deleteGearListing(String gearId) async {
    final sb = _sb;
    if (sb == null) return 'Offline';
    try {
      await _gearService.deleteListing(sb, gearId);
      await fetchGear();
      return 'Listing removed';
    } catch (e) {
      return 'Delete failed: $e';
    }
  }

  Future<String> createBooking({
    required String gearId,
    required DateTime startDate,
    required int days,
    required String paymentMethod,
  }) async {
    final sb = _sb;
    if (sb == null || !(await _ensureCloudAuth())) {
      return 'Connect to internet to confirm booking';
    }
    final item = _cloudGear.firstWhere((g) => g.id == gearId);
    if (item.ownerId == currentAuthUid) {
      return 'You cannot rent your own item';
    }
    final totalPts = paymentMethod == 'points' ? item.rentPointsPerDay * days : 0;
    final totalMmk = paymentMethod == 'mmk' ? item.rentMmkPerDay * days : 0;

    if (paymentMethod == 'points' && points < totalPts) {
      return 'Not enough points ($totalPts pts needed)';
    }
    if (paymentMethod == 'mmk' && moneyMmk < totalMmk) {
      return 'Insufficient demo MMK (${_fmt(totalMmk)} MMK needed)';
    }

    try {
      final endDate = startDate.add(Duration(days: days));
      final idem =
          'bk-$currentAuthUid-$gearId-${DateTime.now().millisecondsSinceEpoch}';
      await _gearService.bookGear(
        sb,
        gearId: gearId,
        studentId: currentAuthUid,
        studentName: currentUser.name,
        startDate: startDate,
        endDate: endDate,
        days: days,
        totalPoints: totalPts,
        totalMmk: totalMmk,
        paymentMethod: paymentMethod,
        idempotencyKey: idem,
      );

      await fetchGear();
      return 'Booking request sent! Waiting for owner confirmation.';
    } catch (e) {
      return 'Booking failed: $e';
    }
  }

  Future<String> setBookingStatus(String bookingId, String newStatus) async {
    final sb = _sb;
    if (sb == null) return 'Offline';
    try {
      final bk = _gearBookings.firstWhere((b) => b.id == bookingId);
      await _gearService.setBookingStatus(sb, bookingId, newStatus);
      await Future.wait([
        fetchGear(),
        _loadMyProfile(currentAuthUid),
      ]);
      if (newStatus == 'confirmed') {
        if (bk.studentId == currentAuthUid) {
          _prependLedger(
            'Gear booking · ${bk.gearName}',
            bk.paymentMethod == 'points'
                ? '−${bk.totalPoints} pts'
                : '−${_fmt(bk.totalMmk)} MMK',
            false,
          );
        }
        return 'Booking confirmed & payment settled!';
      }
      return newStatus == 'returned'
          ? 'Marked returned (stock restored)'
          : 'Booking cancelled';
    } catch (e) {
      return 'Action failed: $e';
    }
  }

  Future<String> setOrderStatus(String orderId, String newStatus) async {
    final sb = _sb;
    if (sb == null) return 'Offline';
    try {
      await _gearService.setOrderStatus(sb, orderId, newStatus);
      await Future.wait([
        fetchGear(),
        _loadMyProfile(currentAuthUid),
      ]);
      if (newStatus == 'confirmed') {
        return 'Purchase confirmed & payment settled!';
      }
      return 'Purchase request cancelled';
    } catch (e) {
      return 'Action failed: $e';
    }
  }

  Future<String> buyGear({
    required String gearId,
    int qty = 1,
    bool usePoints = false,
  }) async {
    final sb = _sb;
    if (sb == null || !(await _ensureCloudAuth())) {
      return 'Connect to internet to buy hardware';
    }
    final item = _cloudGear.firstWhere((g) => g.id == gearId);
    if (item.ownerId == currentAuthUid) {
      return 'You cannot buy your own item';
    }
    final totalPts = usePoints ? item.buyPoints * qty : 0;
    final totalMmk = usePoints ? 0 : item.buyPriceMmk * qty;

    if (usePoints) {
      if (totalPts <= 0) return 'Points purchase is not enabled for this item';
      if (points < totalPts) {
        return 'Not enough points ($totalPts PTS needed)';
      }
    } else if (moneyMmk < totalMmk) {
      return 'Insufficient demo MMK (${_fmt(totalMmk)} MMK needed)';
    }

    try {
      final idem =
          'ord-$currentAuthUid-$gearId-${DateTime.now().millisecondsSinceEpoch}';
      await _gearService.buyGear(
        sb,
        gearId: gearId,
        buyerId: currentAuthUid,
        buyerName: currentUser.name,
        qty: qty,
        totalMmk: totalMmk,
        paymentMethod: usePoints ? 'points' : 'mmk',
        totalPoints: totalPts,
        idempotencyKey: idem,
      );
      await fetchGear();
      return 'Purchase request sent! Waiting for owner confirmation.';
    } catch (e) {
      return 'Purchase failed: $e';
    }
  }

  // ---------------- EVENTS & HIGH PRIVILEGE APPROVAL ----------------
  Future<void> fetchEvents({bool silent = false}) async {
    final sb = _sb;
    if (sb == null) return;
    if (!silent) {
      eventsLoading = true;
      eventsError = null;
      notifyListeners();
    }
    try {
      await _ensureCloudAuth();
      final res = await _retryOnSocketDrop(
        () => _eventService.fetchAll(sb, currentAuthUid),
      );
      _cloudEvents = res.events;
      registeredEventIds
        ..clear()
        ..addAll(res.registeredIds);
      eventsCloudConnected = true;
    } catch (_) {
      eventsCloudConnected = false;
      if (!silent) eventsError = 'Offline';
    } finally {
      if (!silent) eventsLoading = false;
      notifyListeners();
    }
  }

  Future<String> requestEvent({
    required String title,
    required String type,
    required String campus,
    required String date,
    required String time,
    required String host,
    required String place,
    required int feeMmk,
    required String prizeLabel,
    required String detail,
    required String agenda,
    String? imageUrl,
    bool isBillboard = false,
    int entryPoints = 0,
    String participationMode = 'individual',
    List<Map<String, String>> prizeTiers = const [],
  }) async {
    final sb = _sb;
    if (sb == null || !(await _ensureCloudAuth())) {
      return 'Connect to internet to submit event request';
    }
    try {
      await _retryOnSocketDrop(
        () => _eventService.submitRequest(
          sb,
          requesterId: currentAuthUid,
          requesterName: currentUser.name,
          title: title,
          type: type,
          campus: campus,
          date: date,
          time: time,
          host: host,
          place: place,
          feeMmk: feeMmk,
          prizeLabel: prizeLabel,
          detail: detail,
          agenda: agenda,
          imageUrl: imageUrl,
          isBillboard: isBillboard,
          status: isBillboard ? 'approved' : 'pending',
          entryPoints: entryPoints,
          participationMode: participationMode,
          prizeTiers: prizeTiers,
        ),
      );
      await fetchEvents();
      return isBillboard
          ? 'Billboard event published!'
          : 'Event request sent to High Privilege!';
    } catch (e) {
      return 'Request failed: $e';
    }
  }

  Future<String> toggleEventBillboard(String eventId, bool isBillboard) async {
    final sb = _sb;
    if (sb == null) return 'Offline';
    try {
      await _retryOnSocketDrop(
        () => _eventService.setBillboard(sb, eventId, isBillboard: isBillboard),
      );
      await fetchEvents();
      return isBillboard ? 'Pinned to Main Billboard!' : 'Removed from Billboard';
    } catch (e) {
      return 'Update failed: $e';
    }
  }

  Future<String> reviewEventRequest(
    String eventId, {
    required bool approve,
  }) async {
    final sb = _sb;
    if (sb == null) return 'Offline';
    try {
      await _retryOnSocketDrop(
        () => _eventService.reviewEvent(sb, eventId, approve: approve),
      );
      await fetchEvents();
      return approve ? 'Event approved & published!' : 'Event request rejected';
    } catch (e) {
      return 'Review failed: $e';
    }
  }

  Future<String> deleteEvent(String eventId) async {
    final sb = _sb;
    if (sb == null) return 'Offline';
    try {
      await _retryOnSocketDrop(() => _eventService.deleteEvent(sb, eventId));
      await fetchEvents();
      return 'Event deleted';
    } catch (e) {
      return 'Delete failed: $e';
    }
  }

  String ticketCodeFor(String eventId) {
    final idx = events.indexWhere((e) => e.id == eventId);
    final numPart = 100 + (idx < 0 ? 0 : idx);
    return 'YU-E$numPart';
  }

  String pickupPassFor(int orderIndex) => 'YU-${1001 + orderIndex}';

  List<EventRegistration> registrationsFor(String eventId) =>
      List.unmodifiable(_eventRegistrations[eventId] ?? const []);

  Future<List<EventRegistration>> fetchEventRegistrations(String eventId) async {
    final sb = _sb;
    if (sb == null) return registrationsFor(eventId);
    try {
      final rows = await _retryOnSocketDrop(
        () => _eventService.fetchRegistrations(sb, eventId),
      );
      _eventRegistrations[eventId] = rows;
      notifyListeners();
      return rows;
    } catch (_) {
      return registrationsFor(eventId);
    }
  }

  Future<String> registerEvent(
    String eventId, {
    String? teamId,
    String? teamName,
  }) async {
    if (registeredEventIds.contains(eventId)) {
      return 'Already registered';
    }
    final event = events.firstWhere((e) => e.id == eventId);

    if (event.participationMode == 'team' && (teamId == null || teamId.isEmpty)) {
      return 'Please select a team to register';
    }

    if (event.entryPoints > 0 && points < event.entryPoints) {
      return 'Not enough points (need ${event.entryPoints} PTS)';
    }
    if (moneyMmk < event.feeMmk) {
      return 'Insufficient demo funds';
    }

    final sb = _sb;
    if (sb == null || !(await _ensureCloudAuth())) {
      return 'Connect to internet to register';
    }

    // Deduct points entry.
    if (event.entryPoints > 0) {
      points -= event.entryPoints;
      _prependLedger(event.title, '−${event.entryPoints} PTS', false);
      try {
        await _retryOnSocketDrop(
          () => sb.from('profiles').update({'points': points}).eq('id', currentAuthUid),
        );
      } catch (_) {
        // Keep local deduction for demo continuity; balance will resync on next profile load.
      }
    }

    // Deduct MMK fee (existing behavior).
    if (event.feeMmk > 0) {
      moneyMmk -= event.feeMmk;
      _prependLedger(event.title, '−${_fmt(event.feeMmk)} MMK', false);
    }

    final ticketCode = ticketCodeFor(eventId);
    final username = (_myProfile?.username.isNotEmpty == true)
        ? _myProfile!.username
        : (currentUser.studentTag.isNotEmpty ? currentUser.studentTag : currentUser.name);

    try {
      await _retryOnSocketDrop(
        () => _eventService.registerStudent(
          sb,
          eventId: eventId,
          studentId: currentAuthUid,
          studentName: currentUser.name,
          ticketCode: ticketCode,
          studentUsername: username,
          teamId: teamId,
          teamName: teamName,
        ),
      );
      registeredEventIds.add(eventId);
      await fetchEventRegistrations(eventId);
      notifyListeners();
      final label = event.participationMode == 'team'
          ? 'Team registered! Ticket: $ticketCode'
          : 'Registered! Ticket: $ticketCode';
      return label;
    } catch (e) {
      final msg = e.toString().toLowerCase();
      if (msg.contains('duplicate') || msg.contains('unique') || msg.contains('23505')) {
        if (msg.contains('team') || teamId != null) {
          return 'This team is already registered for this event.';
        }
        registeredEventIds.add(eventId);
        notifyListeners();
        return 'Already registered';
      }
      // Roll back local deductions on hard failure.
      if (event.entryPoints > 0) {
        points += event.entryPoints;
      }
      if (event.feeMmk > 0) {
        moneyMmk += event.feeMmk;
      }
      notifyListeners();
      return 'Registration failed. Please try again.';
    }
  }

  Future<String> adminAdjustUserPoints(String userId, int delta) async {
    if (delta == 0) return 'Enter a non-zero points amount';
    final sb = _sb;
    if (sb == null) return 'Offline';
    try {
      final idx = _profiles.indexWhere((p) => p.id == userId);
      int currentPts = idx >= 0 ? _profiles[idx].points : 0;
      if (idx < 0) {
        final row = await _retryOnSocketDrop(
          () => sb.from('profiles').select('points').eq('id', userId).maybeSingle(),
        );
        currentPts = (row?['points'] as num?)?.toInt() ?? 0;
      }
      final newPts = (currentPts + delta).clamp(0, 9999999);
      await _retryOnSocketDrop(
        () => sb.from('profiles').update({'points': newPts}).eq('id', userId),
      );
      if (idx >= 0) {
        final old = _profiles[idx];
        _profiles[idx] = StudentProfile(
          id: old.id,
          username: old.username,
          displayName: old.displayName,
          campus: old.campus,
          major: old.major,
          studentTag: old.studentTag,
          avatarUrl: old.avatarUrl,
          points: newPts,
          email: old.email,
          role: old.role,
        );
      }
      if (userId == currentAuthUid) {
        points = newPts;
      }
      notifyListeners();
      final sign = delta > 0 ? '+$delta' : '$delta';
      return 'Updated points ($sign PTS → $newPts PTS)';
    } catch (e) {
      return 'Points update failed: $e';
    }
  }

  String toggleGearReservation(String gearId) {
    if (loanedGearIds.contains(gearId)) {
      loanedGearIds.remove(gearId);
      notifyListeners();
      return 'Hold released';
    }
    loanedGearIds.add(gearId);
    notifyListeners();
    return 'Reservation confirmed';
  }

  String toggleTeamRequest(String teamId) {
    if (requestedTeamIds.contains(teamId)) {
      requestedTeamIds.remove(teamId);
      notifyListeners();
      return 'Join request withdrawn';
    }
    requestedTeamIds.add(teamId);
    notifyListeners();
    return 'Team request sent';
  }

  String redeemReward(String rewardId) {
    final item = rewards.firstWhere((r) => r.id == rewardId);
    if (points < item.costPoints) {
      return 'More points needed';
    }
    points -= item.costPoints;
    redeemedRewardIds.add(rewardId);
    _prependLedger(item.name, '−${item.costPoints} pts', false);
    notifyListeners();
    return 'Pickup pass created';
  }

  String payCampusShop() {
    const int price = 1500;
    if (moneyMmk < price) {
      return 'Insufficient demo funds';
    }
    moneyMmk -= price;
    _prependLedger('Campus shop · Breadboard', '−1,500 MMK', false);
    notifyListeners();
    return 'Demo payment complete';
  }

  String claimClubAward({required bool asPoints}) {
    if (claimedAward != null) {
      return 'Award already claimed';
    }
    if (asPoints) {
      claimedAward = '50 pts';
      points += 50;
      _prependLedger('Robotics club award', '+50 pts', true);
    } else {
      claimedAward = '5,000 MMK';
      moneyMmk += 5000;
      _prependLedger('Robotics club award', '+5,000 MMK', true);
    }
    notifyListeners();
    return 'Award received';
  }

  String exchangePointsToMmk() {
    if (points < 20) {
      return 'At least 20 points required';
    }
    points -= 20;
    moneyMmk += 1000;
    _prependLedger('Demo points exchange', '−20 pts / +1,000 MMK', true);
    notifyListeners();
    return 'Exchange complete';
  }

  void _prependLedger(String label, String amountDisplay, bool isCredit) {
    ledger.insert(
      0,
      LedgerEntry(
        id: 'led-${DateTime.now().microsecondsSinceEpoch}',
        label: label,
        amountDisplay: amountDisplay,
        isCredit: isCredit,
      ),
    );
  }

  String _fmt(int n) {
    final s = n.toString();
    final buf = StringBuffer();
    for (var i = 0; i < s.length; i++) {
      final revIdx = s.length - i;
      if (i > 0 && revIdx % 3 == 0) buf.write(',');
      buf.write(s[i]);
    }
    return buf.toString();
  }
}
