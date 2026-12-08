import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:image_picker/image_picker.dart';

import '../models/yuni_models.dart';
import '../state/yuni_store.dart';
import '../theme/yuni_theme.dart';
import '../widgets/yuni_avatar.dart';
import '../widgets/yuni_image_cropper.dart';
import 'profile_view_edit_screen.dart';

/// Messenger-style chat hub: Chats / Group Chat / Add Friend.
class ChatScreen extends StatefulWidget {
  const ChatScreen({super.key, required this.store});

  final YuniStore store;

  @override
  State<ChatScreen> createState() => _ChatScreenState();
}

class _ChatScreenState extends State<ChatScreen> {
  int _tab = 0;
  final TextEditingController _search = TextEditingController();
  String _query = '';

  @override
  void dispose() {
    _search.dispose();
    super.dispose();
  }

  String get _myHandle {
    final raw = widget.store.currentUser.name
        .toLowerCase()
        .replaceAll(RegExp(r'[^a-z0-9]'), '');
    return '@${raw.isEmpty ? 'student' : raw}';
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: YuniColors.paper,
      body: SafeArea(
        child: ListenableBuilder(
          listenable: widget.store,
          builder: (context, _) {
            final store = widget.store;
            return Column(
              children: [
                Padding(
                  padding: const EdgeInsets.fromLTRB(20, 16, 20, 10),
                  child: Row(
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Text(
                              'Messages',
                              style: TextStyle(
                                fontSize: 28,
                                fontWeight: FontWeight.w800,
                                color: YuniColors.ink,
                                letterSpacing: -0.6,
                              ),
                            ),
                            const SizedBox(height: 2),
                            Text(
                              _myHandle,
                              style: const TextStyle(
                                fontSize: 13,
                                fontWeight: FontWeight.w600,
                                color: YuniColors.mutedInk,
                              ),
                            ),
                          ],
                        ),
                      ),
                      _MintPillButton(
                        label: '+ Friends',
                        onTap: () => setState(() => _tab = 2),
                      ),
                    ],
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 20),
                  child: _UnderlineTabs(
                    index: _tab,
                    onChanged: (i) => setState(() => _tab = i),
                    tabs: [
                      _TabDef(
                        label: 'Chats',
                        badge: store.totalUnreadMessages,
                      ),
                      const _TabDef(label: 'Group Chat'),
                      _TabDef(
                        label: 'Add Friend',
                        badge: store.incomingFriendRequests.length,
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 12),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 20),
                  child: _SearchPill(
                    controller: _search,
                    hint: 'Search @username, name, or ID...',
                    onChanged: (v) => setState(() => _query = v),
                  ),
                ),
                const SizedBox(height: 12),
                Expanded(
                  child: AnimatedSwitcher(
                    duration: const Duration(milliseconds: 180),
                    child: KeyedSubtree(
                      key: ValueKey('tab-$_tab-$_query'),
                      child: switch (_tab) {
                        0 => _ChatsTab(store: store, query: _query),
                        1 => _GroupTab(store: store, query: _query),
                        _ => _AddFriendTab(store: store, query: _query),
                      },
                    ),
                  ),
                ),
              ],
            );
          },
        ),
      ),
    );
  }
}

class _TabDef {
  const _TabDef({required this.label, this.badge = 0});
  final String label;
  final int badge;
}

class _UnderlineTabs extends StatelessWidget {
  const _UnderlineTabs({
    required this.index,
    required this.tabs,
    required this.onChanged,
  });

  final int index;
  final List<_TabDef> tabs;
  final ValueChanged<int> onChanged;

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: const BoxDecoration(
        border: Border(bottom: BorderSide(color: YuniColors.line)),
      ),
      child: Row(
        children: [
          for (var i = 0; i < tabs.length; i++)
            Expanded(
              child: InkWell(
                onTap: () => onChanged(i),
                child: Container(
                  padding: const EdgeInsets.symmetric(vertical: 10),
                  decoration: BoxDecoration(
                    border: Border(
                      bottom: BorderSide(
                        color: i == index
                            ? YuniColors.forest
                            : Colors.transparent,
                        width: 2.4,
                      ),
                    ),
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Flexible(
                        child: Text(
                          tabs[i].label,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            fontSize: 13.5,
                            fontWeight:
                                i == index ? FontWeight.w800 : FontWeight.w600,
                            color: i == index
                                ? YuniColors.forest
                                : YuniColors.mutedInk,
                          ),
                        ),
                      ),
                      if (tabs[i].badge > 0) ...[
                        const SizedBox(width: 6),
                        _RedBadge(count: tabs[i].badge),
                      ],
                    ],
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}

class _RedBadge extends StatelessWidget {
  const _RedBadge({required this.count});
  final int count;

  @override
  Widget build(BuildContext context) {
    final label = count > 99 ? '99+' : '$count';
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 1),
      constraints: const BoxConstraints(minWidth: 18, minHeight: 18),
      decoration: const BoxDecoration(
        color: Color(0xFFEF4444),
        shape: BoxShape.circle,
      ),
      alignment: Alignment.center,
      child: Text(
        label,
        style: const TextStyle(
          color: Colors.white,
          fontSize: 10,
          fontWeight: FontWeight.w800,
          height: 1.1,
        ),
      ),
    );
  }
}

class _MintPillButton extends StatelessWidget {
  const _MintPillButton({required this.label, required this.onTap});
  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: YuniColors.mintBg,
      borderRadius: BorderRadius.circular(999),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(999),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 9),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(999),
            border: Border.all(color: YuniColors.mintBorder),
          ),
          child: Text(
            label,
            style: const TextStyle(
              fontSize: 12.5,
              fontWeight: FontWeight.w800,
              color: YuniColors.forest,
            ),
          ),
        ),
      ),
    );
  }
}

class _SearchPill extends StatelessWidget {
  const _SearchPill({
    required this.controller,
    required this.hint,
    required this.onChanged,
  });

  final TextEditingController controller;
  final String hint;
  final ValueChanged<String> onChanged;

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(999),
        border: Border.all(color: YuniColors.line),
      ),
      padding: const EdgeInsets.symmetric(horizontal: 14),
      child: Row(
        children: [
          const Icon(Icons.search_rounded, color: YuniColors.mutedInk, size: 20),
          const SizedBox(width: 8),
          Expanded(
            child: TextField(
              controller: controller,
              onChanged: onChanged,
              decoration: InputDecoration(
                hintText: hint,
                hintStyle: const TextStyle(
                  fontSize: 13,
                  color: YuniColors.mutedInk,
                ),
                border: InputBorder.none,
                isDense: true,
                contentPadding: const EdgeInsets.symmetric(vertical: 12),
              ),
              style: const TextStyle(fontSize: 13.5, color: YuniColors.ink),
            ),
          ),
          if (controller.text.isNotEmpty)
            GestureDetector(
              onTap: () {
                controller.clear();
                onChanged('');
              },
              child: const Icon(Icons.close_rounded,
                  size: 18, color: YuniColors.mutedInk),
            ),
        ],
      ),
    );
  }
}

/* ------------------------------- CHATS TAB ------------------------------- */

class _ChatsTab extends StatelessWidget {
  const _ChatsTab({required this.store, required this.query});
  final YuniStore store;
  final String query;

  @override
  Widget build(BuildContext context) {
    final q = query.trim().toLowerCase();
    final byId = <String, StudentProfile>{};
    for (final p in store.myFriends) {
      byId[p.id] = p;
    }
    for (final p in store.allProfiles) {
      if (p.id == store.currentAuthUid) continue;
      if (store.messagesWith(p.id).isNotEmpty) {
        byId[p.id] = p;
      }
    }
    var peers = byId.values.toList();
    if (q.isNotEmpty) {
      peers = peers.where((p) {
        final hay = '${p.displayName} ${p.username} ${p.id} ${p.campus}'
            .toLowerCase();
        return hay.contains(q);
      }).toList();
    }
    peers.sort((a, b) {
      final am = store.messagesWith(a.id);
      final bm = store.messagesWith(b.id);
      final at = am.isNotEmpty
          ? am.last.createdAt
          : DateTime.fromMillisecondsSinceEpoch(0);
      final bt = bm.isNotEmpty
          ? bm.last.createdAt
          : DateTime.fromMillisecondsSinceEpoch(0);
      return bt.compareTo(at);
    });

    if (peers.isEmpty) {
      return const _EmptyState(
        icon: Icons.chat_bubble_outline_rounded,
        title: 'No chats yet',
        subtitle: 'Find a friend and start the conversation.',
      );
    }

    return ListView.separated(
      padding: const EdgeInsets.fromLTRB(20, 0, 20, 24),
      itemCount: peers.length,
      separatorBuilder: (_, __) => const SizedBox(height: 10),
      itemBuilder: (context, i) {
        final peer = peers[i];
        final msgs = store.messagesWith(peer.id);
        final last = msgs.isNotEmpty ? msgs.last : null;
        final unread = store.unreadCountFrom(peer.id);
        final preview = last == null
            ? 'Say hi to ${peer.displayName.split(' ').first}'
            : (last.senderId == store.currentAuthUid
                ? 'You: ${last.body}'
                : last.body);
        final time = last == null ? '' : _formatTime(last.createdAt);
        final isOnline = i.isEven;
        return _PixelChatCard(
          name: peer.displayName,
          subtitle: preview,
          time: time,
          unread: unread,
          isOnline: isOnline,
          seed: peer.id,
          avatarUrl: peer.avatarUrl,
          onTap: () {
            Navigator.of(context).push(
              MaterialPageRoute(
                builder: (_) => ChatThreadPage(store: store, peerId: peer.id),
              ),
            );
          },
        );
      },
    );
  }
}

class _PixelChatCard extends StatelessWidget {
  const _PixelChatCard({
    required this.name,
    required this.subtitle,
    required this.time,
    required this.unread,
    required this.isOnline,
    required this.seed,
    required this.onTap,
    this.avatarUrl,
    this.meta,
  });

  final String name;
  final String subtitle;
  final String time;
  final int unread;
  final bool isOnline;
  final String seed;
  final VoidCallback onTap;
  final String? avatarUrl;
  final String? meta;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(10),
          border: Border.all(color: const Color(0xFFCBDAD1), width: 2),
          boxShadow: const [
            BoxShadow(
              color: Color(0xFFB9CCC0),
              offset: Offset(0, 4),
              blurRadius: 0,
            ),
          ],
        ),
        child: Row(
          children: [
            (avatarUrl != null && avatarUrl!.trim().isNotEmpty)
                ? YuniAvatar(avatarUrl: avatarUrl, size: 46, radius: 10)
                : _PixelAvatar(seed: seed, name: name, showOnline: isOnline),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          name,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            fontSize: 14.5,
                            fontWeight: FontWeight.w800,
                            color: YuniColors.ink,
                          ),
                        ),
                      ),
                      if (time.isNotEmpty)
                        Text(
                          time,
                          style: TextStyle(
                            fontSize: 11,
                            fontWeight:
                                unread > 0 ? FontWeight.w700 : FontWeight.w500,
                            color: unread > 0
                                ? YuniColors.forest
                                : YuniColors.mutedInk,
                          ),
                        ),
                    ],
                  ),
                  if (meta != null) ...[
                    const SizedBox(height: 2),
                    Text(
                      meta!,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.w600,
                        color: YuniColors.forest,
                      ),
                    ),
                  ],
                  const SizedBox(height: 4),
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          subtitle,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            fontSize: 12.5,
                            height: 1.3,
                            fontWeight:
                                unread > 0 ? FontWeight.w600 : FontWeight.w400,
                            color: unread > 0
                                ? YuniColors.ink
                                : YuniColors.mutedInk,
                          ),
                        ),
                      ),
                      if (unread > 0) ...[
                        const SizedBox(width: 8),
                        _RedBadge(count: unread),
                      ],
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _PixelAvatar extends StatelessWidget {
  const _PixelAvatar({
    required this.seed,
    required this.name,
    this.showOnline = false,
    this.size = 46,
  });

  final String seed;
  final String name;
  final bool showOnline;
  final double size;

  @override
  Widget build(BuildContext context) {
    final initial = name.trim().isNotEmpty ? name.trim()[0].toUpperCase() : '?';
    return SizedBox(
      width: size,
      height: size,
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          Container(
            width: size,
            height: size,
            decoration: BoxDecoration(
              color: const Color(0xFFEAF6EE),
              borderRadius: BorderRadius.circular(8),
              border: Border.all(color: const Color(0xFF9BB7A5), width: 2),
            ),
            child: CustomPaint(
              painter: _PixelHeadPainter(seed: seed),
              child: Center(
                child: Padding(
                  padding: const EdgeInsets.only(top: 10),
                  child: Text(
                    initial,
                    style: const TextStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.w900,
                      color: Color(0xFF2E5A42),
                    ),
                  ),
                ),
              ),
            ),
          ),
          if (showOnline)
            Positioned(
              right: -2,
              bottom: -2,
              child: Container(
                width: 12,
                height: 12,
                decoration: BoxDecoration(
                  color: const Color(0xFF34D399),
                  border: Border.all(color: Colors.white, width: 2),
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
            ),
        ],
      ),
    );
  }
}

class _PixelHeadPainter extends CustomPainter {
  _PixelHeadPainter({required this.seed});
  final String seed;

  @override
  void paint(Canvas canvas, Size size) {
    final hash = seed.codeUnits.fold<int>(0, (a, b) => a + b);
    final skin = const [
      Color(0xFFF2D6B3),
      Color(0xFFEBCB9E),
      Color(0xFFDDB786),
      Color(0xFFF0DCC2),
    ][hash % 4];
    final hair = const [
      Color(0xFF4A3728),
      Color(0xFF1F2937),
      Color(0xFF6B4F2A),
      Color(0xFF2F3B2F),
    ][(hash ~/ 3) % 4];

    final px = size.width / 12;
    void block(double x, double y, double w, double h, Color c) {
      canvas.drawRect(
        Rect.fromLTWH(x * px, y * px, w * px, h * px),
        Paint()..color = c,
      );
    }

    // hair
    block(3, 1.6, 6, 2.2, hair);
    block(2.6, 2.8, 1, 2.2, hair);
    block(8.4, 2.8, 1, 2.2, hair);
    // face
    block(3.2, 3.2, 5.6, 4.8, skin);
    // eyes
    block(4.4, 5.2, 0.9, 0.9, const Color(0xFF1F2937));
    block(6.7, 5.2, 0.9, 0.9, const Color(0xFF1F2937));
    // blush
    block(3.8, 6.2, 0.8, 0.5, const Color(0xFFF2A6A0));
    block(7.4, 6.2, 0.8, 0.5, const Color(0xFFF2A6A0));
    // mouth
    block(5.5, 6.8, 1.0, 0.4, const Color(0xFF8B5E5A));
    // collar
    block(3.8, 8.2, 4.4, 1.6, YuniColors.mintBg);
    block(5.6, 8.2, 0.8, 1.6, YuniColors.mintBorder);
  }

  @override
  bool shouldRepaint(covariant _PixelHeadPainter oldDelegate) =>
      oldDelegate.seed != seed;
}

/* ---------------------------- GROUP CHAT TAB ---------------------------- */

class _GroupTab extends StatelessWidget {
  const _GroupTab({required this.store, required this.query});
  final YuniStore store;
  final String query;

  @override
  Widget build(BuildContext context) {
    final q = query.trim().toLowerCase();
    var groups = store.myChatGroups;
    if (q.isNotEmpty) {
      groups = groups.where((g) {
        final hay =
            '${g.name} ${g.description} ${g.inviteCode}'.toLowerCase();
        return hay.contains(q);
      }).toList();
    }

    return RefreshIndicator(
      color: YuniColors.forest,
      onRefresh: store.fetchSocialData,
      child: ListView(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.fromLTRB(20, 4, 20, 24),
        children: [
          Row(
            children: [
              Expanded(
                child: FilledButton.icon(
                  onPressed: () => _openCreateGroupDialog(context),
                  icon: const Icon(Icons.add_rounded, size: 18),
                  label: const Text('Create Group'),
                  style: FilledButton.styleFrom(
                    padding: const EdgeInsets.symmetric(vertical: 11),
                  ),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: OutlinedButton.icon(
                  onPressed: () => _openJoinInviteDialog(context),
                  icon: const Icon(Icons.link_rounded, size: 18),
                  label: const Text('Join by Invite'),
                  style: OutlinedButton.styleFrom(
                    padding: const EdgeInsets.symmetric(vertical: 11),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          if (groups.isEmpty)
            const _EmptyState(
              icon: Icons.groups_outlined,
              title: 'No group chats yet',
              subtitle:
                  'Tap "Create Group" to start a group and invite friends via link, or tap "Join by Invite".',
            )
          else
            ...groups.map((group) {
              final msgs = store.groupMessagesFor(group.id);
              final last = msgs.isNotEmpty ? msgs.last : null;
              final preview = last == null
                  ? 'Tap to chat · Invite: ${group.inviteCode}'
                  : '${last.senderName}: ${last.body}';
              final time = last == null ? '' : _formatTime(last.createdAt);
              return Padding(
                padding: const EdgeInsets.only(bottom: 10),
                child: _PixelChatCard(
                  name: group.name,
                  subtitle: preview,
                  time: time,
                  unread: 0,
                  isOnline: false,
                  seed: group.id,
                  avatarUrl: group.avatarUrl,
                  meta: '${group.memberCount} members · ${group.inviteCode}',
                  onTap: () {
                    Navigator.of(context).push(
                      MaterialPageRoute(
                        builder: (_) =>
                            GroupChatThreadPage(store: store, group: group),
                      ),
                    );
                  },
                ),
              );
            }),
        ],
      ),
    );
  }

  Future<void> _openCreateGroupDialog(BuildContext context) async {
    final nameCtrl = TextEditingController();
    final descCtrl = TextEditingController();
    Uint8List? pickedBytes;
    String pickedExt = 'jpg';
    bool saving = false;

    await showDialog<void>(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setDialogState) => AlertDialog(
          backgroundColor: Colors.white,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
          title: const Text('Create Group Chat'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              InkWell(
                onTap: saving
                    ? null
                    : () async {
                        final file = await ImagePicker().pickImage(
                          source: ImageSource.gallery,
                          maxWidth: 720,
                          imageQuality: 82,
                        );
                        if (file == null) return;
                        final bytes = await file.readAsBytes();
                        if (!ctx.mounted) return;
                        final cropped = await YuniImageCropper.crop(
                          ctx,
                          bytes,
                          aspectRatio: 1.0,
                          title: 'Crop group photo',
                          pixelHint: '512 × 512 px (1:1)',
                        );
                        if (cropped == null) return;
                        setDialogState(() {
                          pickedBytes = cropped;
                          pickedExt = 'png';
                        });
                      },
                borderRadius: BorderRadius.circular(16),
                child: Column(
                  children: [
                    Container(
                      width: 68,
                      height: 68,
                      decoration: BoxDecoration(
                        color: YuniColors.mintBg,
                        borderRadius: BorderRadius.circular(16),
                        border: Border.all(color: YuniColors.mintBorder),
                      ),
                      clipBehavior: Clip.antiAlias,
                      child: pickedBytes != null
                          ? Image.memory(pickedBytes!, fit: BoxFit.cover)
                          : const Icon(
                              Icons.add_a_photo_rounded,
                              color: YuniColors.forest,
                              size: 26,
                            ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      pickedBytes != null
                          ? 'Change group photo'
                          : 'Upload group photo',
                      style: const TextStyle(
                        fontSize: 11.5,
                        fontWeight: FontWeight.w700,
                        color: YuniColors.forest,
                      ),
                    ),
                    const SizedBox(height: 2),
                    const Text(
                      '512 × 512 px (1:1)',
                      style: TextStyle(
                        fontSize: 10.5,
                        color: YuniColors.mutedInk,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 12),
              TextField(
                controller: nameCtrl,
                decoration: const InputDecoration(
                  labelText: 'Group Name',
                  hintText: 'e.g. MIIT Hackathon Squad',
                ),
              ),
              const SizedBox(height: 10),
              TextField(
                controller: descCtrl,
                decoration: const InputDecoration(
                  labelText: 'Topic / Description (Optional)',
                  hintText: 'Project discussion, esports, etc.',
                ),
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: saving ? null : () => Navigator.pop(ctx),
              child: const Text('Cancel'),
            ),
            FilledButton(
              onPressed: saving
                  ? null
                  : () async {
                      setDialogState(() => saving = true);
                      String? avatarUrl;
                      if (pickedBytes != null) {
                        avatarUrl = await store.uploadGroupAvatar(
                          pickedBytes!,
                          pickedExt,
                        );
                      }
                      final (group, msg) = await store.createChatGroup(
                        name: nameCtrl.text,
                        description: descCtrl.text,
                        avatarUrl: avatarUrl,
                      );
                      if (ctx.mounted) Navigator.pop(ctx);
                      if (context.mounted) {
                        ScaffoldMessenger.of(context)
                            .showSnackBar(SnackBar(content: Text(msg)));
                        if (group != null) {
                          Navigator.of(context).push(
                            MaterialPageRoute(
                              builder: (_) =>
                                  GroupChatThreadPage(store: store, group: group),
                            ),
                          );
                        }
                      }
                    },
              child: Text(saving ? 'Creating...' : 'Create'),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _openJoinInviteDialog(BuildContext context) async {
    final codeCtrl = TextEditingController();
    await showDialog<void>(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: Colors.white,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
        title: const Text('Join Group by Invite'),
        content: TextField(
          controller: codeCtrl,
          decoration: const InputDecoration(
            labelText: 'Invite Link or Code',
            hintText: 'yuni://join/GRP-... or GRP-...',
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () async {
              Navigator.pop(ctx);
              final (group, msg) = await store.joinGroupByInvite(codeCtrl.text);
              if (context.mounted) {
                ScaffoldMessenger.of(context)
                    .showSnackBar(SnackBar(content: Text(msg)));
                if (group != null) {
                  Navigator.of(context).push(
                    MaterialPageRoute(
                      builder: (_) =>
                          GroupChatThreadPage(store: store, group: group),
                    ),
                  );
                }
              }
            },
            child: const Text('Join'),
          ),
        ],
      ),
    );
  }
}

/* ---------------------------- ADD FRIEND TAB ---------------------------- */

class _AddFriendTab extends StatelessWidget {
  const _AddFriendTab({required this.store, required this.query});
  final YuniStore store;
  final String query;

  @override
  Widget build(BuildContext context) {
    final results = store.searchStudents(query);
    final incoming = store.incomingFriendRequests;

    return RefreshIndicator(
      color: YuniColors.forest,
      onRefresh: store.fetchSocialData,
      child: ListView(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.fromLTRB(20, 0, 20, 24),
        children: [
          if (incoming.isNotEmpty) ...[
            const _SectionLabel(label: 'Friend requests'),
            const SizedBox(height: 8),
            for (final f in incoming) _IncomingRequestCard(store: store, f: f),
            const SizedBox(height: 16),
          ],
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const _SectionLabel(label: 'Find students (@username / ID)'),
              IconButton(
                onPressed: store.fetchSocialData,
                tooltip: 'Refresh students',
                icon: const Icon(
                  Icons.refresh_rounded,
                  size: 19,
                  color: YuniColors.forest,
                ),
              ),
            ],
          ),
          const SizedBox(height: 4),
          if (query.trim().isEmpty)
            const Padding(
              padding: EdgeInsets.symmetric(vertical: 28),
              child: Center(
                child: Text(
                  'Type a @username, name, or ID in the search bar above\nto find and add friends.',
                  textAlign: TextAlign.center,
                  style: TextStyle(fontSize: 13, color: YuniColors.mutedInk),
                ),
              ),
            )
          else if (results.isEmpty)
            const Padding(
              padding: EdgeInsets.symmetric(vertical: 28),
              child: Center(
                child: Text(
                  'No matching user found.\nMake sure they have signed in at least once, then tap refresh.',
                  textAlign: TextAlign.center,
                  style: TextStyle(fontSize: 13, color: YuniColors.mutedInk),
                ),
              ),
            )
          else
            GridView.builder(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              itemCount: results.length,
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 2,
                mainAxisSpacing: 12,
                crossAxisSpacing: 12,
                childAspectRatio: 0.82,
              ),
              itemBuilder: (context, i) =>
                  _StudentGridCard(store: store, profile: results[i]),
            ),
        ],
      ),
    );
  }
}

class _SectionLabel extends StatelessWidget {
  const _SectionLabel({required this.label});
  final String label;

  @override
  Widget build(BuildContext context) {
    return Text(
      label,
      style: const TextStyle(
        fontSize: 13,
        fontWeight: FontWeight.w800,
        color: YuniColors.ink,
      ),
    );
  }
}

class _IncomingRequestCard extends StatelessWidget {
  const _IncomingRequestCard({required this.store, required this.f});
  final YuniStore store;
  final Friendship f;

  @override
  Widget build(BuildContext context) {
    final from = store.profileFor(f.requesterId);
    final name = from?.displayName ?? 'Student';
    final handle = from?.handle ?? '@student';
    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: YuniColors.line),
      ),
      child: Row(
        children: [
          _SoftAvatar(name: name, avatarUrl: from?.avatarUrl, size: 42),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  name,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w700,
                    color: YuniColors.ink,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  '$handle wants to connect',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontSize: 12,
                    color: YuniColors.mutedInk,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 8),
          _SmallActionButton(
            label: 'Decline',
            filled: false,
            onTap: () async {
              final msg =
                  await store.respondFriendRequest(f, accept: false);
              _showSnack(context, msg);
            },
          ),
          const SizedBox(width: 6),
          _SmallActionButton(
            label: 'Accept',
            filled: true,
            onTap: () async {
              final msg = await store.respondFriendRequest(f, accept: true);
              _showSnack(context, msg);
            },
          ),
        ],
      ),
    );
  }
}

class _StudentGridCard extends StatelessWidget {
  const _StudentGridCard({required this.store, required this.profile});
  final YuniStore store;
  final StudentProfile profile;

  @override
  Widget build(BuildContext context) {
    final friendship = store.friendshipWith(profile.id);
    final isMe = profile.id == store.currentAuthUid;

    String label;
    VoidCallback? onTap;
    bool filled = true;

    if (isMe) {
      label = 'You';
      onTap = null;
      filled = false;
    } else if (friendship == null) {
      label = '+ Add Friend';
      onTap = () async {
        final msg = await store.sendFriendRequest(profile.id);
        _showSnack(context, msg);
      };
    } else if (friendship.status == 'pending') {
      final incoming = friendship.addresseeId == store.currentAuthUid;
      if (incoming) {
        label = 'Accept';
        onTap = () async {
          final msg = await store.respondFriendRequest(friendship, accept: true);
          _showSnack(context, msg);
        };
      } else {
        label = 'Requested';
        filled = false;
        onTap = () async {
          final msg = await store.cancelOrRemoveFriend(profile.id);
          _showSnack(context, msg);
        };
      }
    } else if (friendship.status == 'accepted') {
      label = 'Message';
      onTap = () {
        Navigator.of(context).push(
          MaterialPageRoute(
            builder: (_) => ChatThreadPage(store: store, peerId: profile.id),
          ),
        );
      };
    } else {
      // declined: allow re-request
      label = '+ Add Friend';
      onTap = () async {
        final msg = await store.sendFriendRequest(profile.id);
        _showSnack(context, msg);
      };
    }

    return Container(
      padding: const EdgeInsets.fromLTRB(12, 12, 12, 10),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: YuniColors.line),
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          InkWell(
            onTap: () {
              Navigator.of(context).push(
                MaterialPageRoute(
                  builder: (_) => ViewProfileScreen(
                    store: store,
                    profile: profile,
                  ),
                ),
              );
            },
            borderRadius: BorderRadius.circular(12),
            child: Column(
              children: [
                _SoftAvatar(
                  name: profile.displayName,
                  avatarUrl: profile.avatarUrl,
                  size: 52,
                ),
                const SizedBox(height: 8),
                Text(
                  profile.displayName,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                    fontSize: 13.5,
                    fontWeight: FontWeight.w800,
                    color: YuniColors.ink,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  '${profile.handle} · ${profile.campus}',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                    fontSize: 11,
                    height: 1.3,
                    color: YuniColors.mutedInk,
                  ),
                ),
              ],
            ),
          ),
          const Spacer(),
          TextButton(
            onPressed: () {
              Navigator.of(context).push(
                MaterialPageRoute(
                  builder: (_) => ViewProfileScreen(
                    store: store,
                    profile: profile,
                  ),
                ),
              );
            },
            style: TextButton.styleFrom(
              padding: const EdgeInsets.symmetric(vertical: 2, horizontal: 8),
              minimumSize: const Size(0, 26),
              tapTargetSize: MaterialTapTargetSize.shrinkWrap,
            ),
            child: const Text(
              'View profile',
              style: TextStyle(
                fontSize: 11.5,
                fontWeight: FontWeight.w700,
                color: YuniColors.forest,
              ),
            ),
          ),
          const SizedBox(height: 4),
          SizedBox(
            width: double.infinity,
            child: _SmallActionButton(
              label: label,
              filled: filled,
              onTap: onTap,
              expand: true,
            ),
          ),
        ],
      ),
    );
  }
}

class _SoftAvatar extends StatelessWidget {
  const _SoftAvatar({
    required this.name,
    this.avatarUrl,
    this.size = 44,
  });
  final String name;
  final String? avatarUrl;
  final double size;

  @override
  Widget build(BuildContext context) {
    final url = (avatarUrl ?? '').trim();
    if (url.isNotEmpty) {
      return YuniAvatar(
        avatarUrl: url,
        size: size,
        radius: size / 2,
      );
    }
    final initial = name.trim().isNotEmpty ? name.trim()[0].toUpperCase() : '?';
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        gradient: const LinearGradient(
          colors: [YuniColors.mintBg, Color(0xFFE8F4EC)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        border: Border.all(color: YuniColors.mintBorder),
      ),
      alignment: Alignment.center,
      child: Text(
        initial,
        style: TextStyle(
          fontSize: size * 0.38,
          fontWeight: FontWeight.w800,
          color: YuniColors.forest,
        ),
      ),
    );
  }
}

class _SmallActionButton extends StatelessWidget {
  const _SmallActionButton({
    required this.label,
    required this.filled,
    required this.onTap,
    this.expand = false,
  });

  final String label;
  final bool filled;
  final VoidCallback? onTap;
  final bool expand;

  @override
  Widget build(BuildContext context) {
    final bg = filled ? YuniColors.forest : Colors.white;
    final fg = filled ? Colors.white : YuniColors.ink;
    final side = filled ? YuniColors.forest : YuniColors.line;
    final child = Material(
      color: onTap == null ? YuniColors.line.withValues(alpha: 0.4) : bg,
      borderRadius: BorderRadius.circular(10),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(10),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(10),
            border: Border.all(color: onTap == null ? YuniColors.line : side),
          ),
          alignment: Alignment.center,
          child: Text(
            label,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
              fontSize: 11.5,
              fontWeight: FontWeight.w700,
              color: onTap == null ? YuniColors.mutedInk : fg,
            ),
          ),
        ),
      ),
    );
    if (expand) return child;
    return child;
  }
}

class _EmptyState extends StatelessWidget {
  const _EmptyState({
    required this.icon,
    required this.title,
    required this.subtitle,
  });

  final IconData icon;
  final String title;
  final String subtitle;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 64,
              height: 64,
              decoration: BoxDecoration(
                color: YuniColors.mintBg,
                borderRadius: BorderRadius.circular(18),
              ),
              child: Icon(icon, color: YuniColors.forest, size: 30),
            ),
            const SizedBox(height: 14),
            Text(
              title,
              style: const TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w800,
                color: YuniColors.ink,
              ),
            ),
            const SizedBox(height: 6),
            Text(
              subtitle,
              textAlign: TextAlign.center,
              style: const TextStyle(
                fontSize: 13,
                height: 1.45,
                color: YuniColors.mutedInk,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/* ----------------------------- CHAT THREAD ----------------------------- */

class ChatThreadPage extends StatefulWidget {
  const ChatThreadPage({super.key, required this.store, required this.peerId});

  final YuniStore store;
  final String peerId;

  @override
  State<ChatThreadPage> createState() => _ChatThreadPageState();
}

class _ChatThreadPageState extends State<ChatThreadPage> {
  final TextEditingController _composer = TextEditingController();
  final ScrollController _scroll = ScrollController();
  bool _sending = false;

  @override
  void initState() {
    super.initState();
    widget.store.markConversationRead(widget.peerId);
    widget.store.addListener(_onStoreChanged);
  }

  void _onStoreChanged() {
    if (!mounted) return;
    if (widget.store.unreadCountFrom(widget.peerId) > 0) {
      widget.store.markConversationRead(widget.peerId);
    }
  }

  @override
  void dispose() {
    widget.store.removeListener(_onStoreChanged);
    _composer.dispose();
    _scroll.dispose();
    super.dispose();
  }

  Future<void> _send() async {
    final text = _composer.text.trim();
    if (text.isEmpty || _sending) return;
    setState(() => _sending = true);
    _composer.clear();
    try {
      await widget.store.sendMessage(widget.peerId, text);
    } finally {
      if (mounted) setState(() => _sending = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: widget.store,
      builder: (context, _) {
        final peer = widget.store.profileFor(widget.peerId);
        final name = peer?.displayName ?? 'Student';
        final handle = peer?.handle ?? '@student';
        final msgs = widget.store.messagesWith(widget.peerId);
        return Scaffold(
      backgroundColor: YuniColors.paper,
          appBar: AppBar(
            backgroundColor: Colors.white,
            surfaceTintColor: Colors.white,
            elevation: 0,
            scrolledUnderElevation: 0.5,
            leading: IconButton(
              icon: const Icon(Icons.arrow_back_rounded, color: YuniColors.ink),
              onPressed: () => Navigator.of(context).pop(),
            ),
            titleSpacing: 0,
            title: InkWell(
              onTap: peer == null
                  ? null
                  : () {
                      Navigator.of(context).push(
                        MaterialPageRoute(
                          builder: (_) => ViewProfileScreen(
                            store: widget.store,
                            profile: peer,
                          ),
                        ),
                      );
                    },
              child: Row(
                children: [
                  _SoftAvatar(
                    name: name,
                    avatarUrl: peer?.avatarUrl,
                    size: 36,
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          name,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.w800,
                            color: YuniColors.ink,
                          ),
                        ),
                        Text(
                          handle,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w500,
                            color: YuniColors.mutedInk,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            actions: [
              if (peer != null)
                TextButton.icon(
                  onPressed: () {
                    Navigator.of(context).push(
                      MaterialPageRoute(
                        builder: (_) => ViewProfileScreen(
                          store: widget.store,
                          profile: peer,
                        ),
                      ),
                    );
                  },
                  icon: const Icon(
                    Icons.person_outline_rounded,
                    size: 18,
                    color: YuniColors.forest,
                  ),
                  label: const Text(
                    'View profile',
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w700,
                      color: YuniColors.forest,
                    ),
                  ),
                ),
            ],
            bottom: const PreferredSize(
              preferredSize: Size.fromHeight(1),
              child: Divider(height: 1, color: YuniColors.line),
            ),
          ),
          body: Column(
            children: [
              Expanded(
                child: CustomPaint(
                  painter: const _DotBackgroundPainter(),
                  child: msgs.isEmpty
                      ? const Center(
                          child: Text(
                            'No messages yet. Say hi!',
                            style: TextStyle(
                              fontSize: 13,
                              color: YuniColors.mutedInk,
                            ),
                          ),
                        )
                      : ListView.builder(
                          controller: _scroll,
                          padding: const EdgeInsets.fromLTRB(16, 16, 16, 10),
                          itemCount: msgs.length,
                          itemBuilder: (context, i) {
                            final m = msgs[i];
                            final mine =
                                m.senderId == widget.store.currentAuthUid;
                            return _Bubble(
                              text: m.body,
                              time: _formatTime(m.createdAt),
                              mine: mine,
                              isPending: m.isPending,
                              isRead: m.isRead,
                              onJoinInvite: (code) async {
                                final (group, res) =
                                    await widget.store.joinGroupByInvite(code);
                                if (context.mounted) {
                                  ScaffoldMessenger.of(context).showSnackBar(
                                    SnackBar(content: Text(res)),
                                  );
                                  if (group != null) {
                                    Navigator.of(context).pushReplacement(
                                      MaterialPageRoute(
                                        builder: (_) => GroupChatThreadPage(
                                          store: widget.store,
                                          group: group,
                                        ),
                                      ),
                                    );
                                  }
                                }
                              },
                            );
                          },
                        ),
                ),
              ),
              _ComposerBar(
                controller: _composer,
                sending: _sending,
                hint: 'Message $name...',
                onSend: _send,
              ),
            ],
          ),
        );
      },
    );
  }
}

/* -------------------------- GROUP CHAT THREAD -------------------------- */

class GroupChatThreadPage extends StatefulWidget {
  const GroupChatThreadPage({
    super.key,
    required this.store,
    required this.group,
  });

  final YuniStore store;
  final ChatGroup group;

  @override
  State<GroupChatThreadPage> createState() => _GroupChatThreadPageState();
}

class _GroupChatThreadPageState extends State<GroupChatThreadPage> {
  final TextEditingController _composer = TextEditingController();
  final ScrollController _scroll = ScrollController();
  bool _sending = false;

  @override
  void dispose() {
    _composer.dispose();
    _scroll.dispose();
    super.dispose();
  }

  Future<void> _send() async {
    final text = _composer.text.trim();
    if (text.isEmpty || _sending) return;
    setState(() => _sending = true);
    _composer.clear();
    try {
      await widget.store.sendGroupMessage(widget.group.id, text);
    } finally {
      if (mounted) setState(() => _sending = false);
    }
  }

  Future<void> _openInviteSheet(BuildContext context, ChatGroup group) async {
    final friends = widget.store.myFriends;
    await showModalBottomSheet<void>(
      context: context,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (ctx) => Padding(
        padding: const EdgeInsets.fromLTRB(20, 18, 20, 28),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              'Invite to ${group.name}',
              style: const TextStyle(
                fontSize: 17,
                fontWeight: FontWeight.w800,
                color: YuniColors.ink,
              ),
            ),
            const SizedBox(height: 10),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
              decoration: BoxDecoration(
                color: YuniColors.paper,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: YuniColors.line),
              ),
              child: Row(
                children: [
                  Expanded(
                    child: Text(
                      group.inviteLink,
                      style: const TextStyle(
                        fontWeight: FontWeight.w700,
                        color: YuniColors.forest,
                      ),
                    ),
                  ),
                  TextButton.icon(
                    onPressed: () {
                      Clipboard.setData(ClipboardData(text: group.inviteLink));
                      Navigator.pop(ctx);
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(
                          content: Text('Invite link copied!'),
                        ),
                      );
                    },
                    icon: const Icon(Icons.copy_rounded, size: 16),
                    label: const Text('Copy'),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 14),
            const Text(
              'Send invite directly to a friend:',
              style: TextStyle(
                fontSize: 12.5,
                fontWeight: FontWeight.w700,
                color: YuniColors.mutedInk,
              ),
            ),
            const SizedBox(height: 8),
            if (friends.isEmpty)
              const Text(
                'Add friends first to send direct invites in chat.',
                style: TextStyle(fontSize: 12.5, color: YuniColors.mutedInk),
              )
            else
              ...friends.map(
                (f) => ListTile(
                  contentPadding: EdgeInsets.zero,
                  leading: _SoftAvatar(
                    name: f.displayName,
                    avatarUrl: f.avatarUrl,
                    size: 38,
                  ),
                  title: Text(
                    f.displayName,
                    style: const TextStyle(fontWeight: FontWeight.w700),
                  ),
                  subtitle: Text(f.handle),
                  trailing: FilledButton(
                    onPressed: () async {
                      Navigator.pop(ctx);
                      final msg = await widget.store
                          .sendGroupInviteToFriend(f.id, group);
                      if (context.mounted) {
                        ScaffoldMessenger.of(context)
                            .showSnackBar(SnackBar(content: Text(msg)));
                      }
                    },
                    child: const Text('Send Invite'),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }

  Future<void> _confirmDeleteGroup(
    BuildContext context,
    ChatGroup group,
  ) async {
    await showDialog<void>(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: Colors.white,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
        title: const Text('Delete group chat?'),
        content: Text(
          'Delete "${group.name}" and all its messages? This cannot be undone.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () async {
              Navigator.pop(ctx);
              final msg = await widget.store.deleteChatGroup(group.id);
              if (context.mounted) {
                Navigator.of(context).pop();
                ScaffoldMessenger.of(context)
                    .showSnackBar(SnackBar(content: Text(msg)));
              }
            },
            style: FilledButton.styleFrom(
              backgroundColor: const Color(0xFFDC2626),
            ),
            child: const Text('Delete'),
          ),
        ],
      ),
    );
  }

  Future<void> _openEditGroupDialog(BuildContext context, ChatGroup group) async {
    final nameCtrl = TextEditingController(text: group.name);
    final descCtrl = TextEditingController(text: group.description);
    Uint8List? pickedBytes;
    String pickedExt = 'jpg';
    bool saving = false;

    await showDialog<void>(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setDialogState) => AlertDialog(
          backgroundColor: Colors.white,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
          title: const Text('Edit Group Chat'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              InkWell(
                onTap: saving
                    ? null
                    : () async {
                        final file = await ImagePicker().pickImage(
                          source: ImageSource.gallery,
                          maxWidth: 720,
                          imageQuality: 82,
                        );
                        if (file == null) return;
                        final bytes = await file.readAsBytes();
                        if (!ctx.mounted) return;
                        final cropped = await YuniImageCropper.crop(
                          ctx,
                          bytes,
                          aspectRatio: 1.0,
                          title: 'Crop group photo',
                          pixelHint: '512 × 512 px (1:1)',
                        );
                        if (cropped == null) return;
                        setDialogState(() {
                          pickedBytes = cropped;
                          pickedExt = 'png';
                        });
                      },
                borderRadius: BorderRadius.circular(16),
                child: Column(
                  children: [
                    Container(
                      width: 74,
                      height: 74,
                      decoration: BoxDecoration(
                        color: YuniColors.mintBg,
                        borderRadius: BorderRadius.circular(18),
                        border: Border.all(color: YuniColors.mintBorder),
                      ),
                      clipBehavior: Clip.antiAlias,
                      child: pickedBytes != null
                          ? Image.memory(pickedBytes!, fit: BoxFit.cover)
                          : (group.avatarUrl != null &&
                                  group.avatarUrl!.isNotEmpty)
                              ? YuniAvatar(
                                  avatarUrl: group.avatarUrl,
                                  size: 74,
                                  radius: 18,
                                )
                              : const Icon(
                                  Icons.add_a_photo_rounded,
                                  color: YuniColors.forest,
                                  size: 28,
                                ),
                    ),
                    const SizedBox(height: 6),
                    const Text(
                      'Upload group photo',
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w700,
                        color: YuniColors.forest,
                      ),
                    ),
                    const SizedBox(height: 2),
                    const Text(
                      '512 × 512 px (1:1)',
                      style: TextStyle(
                        fontSize: 10.5,
                        color: YuniColors.mutedInk,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 12),
              TextField(
                controller: nameCtrl,
                decoration: const InputDecoration(
                  labelText: 'Group Name',
                ),
              ),
              const SizedBox(height: 10),
              TextField(
                controller: descCtrl,
                decoration: const InputDecoration(
                  labelText: 'Topic / Description',
                ),
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: saving ? null : () => Navigator.pop(ctx),
              child: const Text('Cancel'),
            ),
            FilledButton(
              onPressed: saving
                  ? null
                  : () async {
                      setDialogState(() => saving = true);
                      String? avatarUrl = group.avatarUrl;
                      if (pickedBytes != null) {
                        final uploaded = await widget.store.uploadGroupAvatar(
                          pickedBytes!,
                          pickedExt,
                        );
                        if (uploaded == null) {
                          setDialogState(() => saving = false);
                          if (context.mounted) {
                            ScaffoldMessenger.of(context).showSnackBar(
                              const SnackBar(
                                content: Text('Photo upload failed. Try again.'),
                              ),
                            );
                          }
                          return;
                        }
                        avatarUrl = uploaded;
                      }
                      final err = await widget.store.updateChatGroup(
                        groupId: group.id,
                        name: nameCtrl.text,
                        description: descCtrl.text,
                        avatarUrl: avatarUrl,
                      );
                      if (ctx.mounted) Navigator.pop(ctx);
                      if (context.mounted) {
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(
                            content: Text(err ?? 'Group updated!'),
                          ),
                        );
                      }
                    },
              child: Text(saving ? 'Saving...' : 'Save'),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: widget.store,
      builder: (context, _) {
        final group = widget.store.myChatGroups
            .where((g) => g.id == widget.group.id)
            .cast<ChatGroup?>()
            .firstWhere((_) => true, orElse: () => null) ??
            widget.group;
        final msgs = widget.store.groupMessagesFor(group.id);
        return Scaffold(
      backgroundColor: YuniColors.paper,
          appBar: AppBar(
            backgroundColor: Colors.white,
            surfaceTintColor: Colors.white,
            elevation: 0,
            scrolledUnderElevation: 0.5,
            leading: IconButton(
              icon: const Icon(Icons.arrow_back_rounded, color: YuniColors.ink),
              onPressed: () => Navigator.of(context).pop(),
            ),
            titleSpacing: 0,
            title: Row(
              children: [
                _SoftAvatar(
                  name: group.name,
                  avatarUrl: group.avatarUrl,
                  size: 36,
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        group.name,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w800,
                          color: YuniColors.ink,
                        ),
                      ),
                      Text(
                        '${group.memberCount} members · ${group.inviteCode}',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w500,
                          color: YuniColors.mutedInk,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            actions: [
              if (group.creatorId == widget.store.currentAuthUid)
                IconButton(
                  tooltip: 'Edit group',
                  icon: const Icon(
                    Icons.edit_rounded,
                    color: YuniColors.forest,
                  ),
                  onPressed: () => _openEditGroupDialog(context, group),
                ),
              IconButton(
                tooltip: 'Invite friends',
                icon: const Icon(
                  Icons.person_add_alt_1_rounded,
                  color: YuniColors.forest,
                ),
                onPressed: () => _openInviteSheet(context, group),
              ),
              if (group.creatorId == widget.store.currentAuthUid)
                IconButton(
                  tooltip: 'Delete group',
                  icon: const Icon(
                    Icons.delete_outline_rounded,
                    color: Color(0xFFDC2626),
                  ),
                  onPressed: () => _confirmDeleteGroup(context, group),
                ),
            ],
            bottom: const PreferredSize(
              preferredSize: Size.fromHeight(1),
              child: Divider(height: 1, color: YuniColors.line),
            ),
          ),
          body: Column(
            children: [
              Expanded(
                child: CustomPaint(
                  painter: const _DotBackgroundPainter(),
                  child: msgs.isEmpty
                      ? const Center(
                          child: Text(
                            'No messages yet. Start the group chat!',
                            style: TextStyle(
                              fontSize: 13,
                              color: YuniColors.mutedInk,
                            ),
                          ),
                        )
                      : ListView.builder(
                          controller: _scroll,
                          padding: const EdgeInsets.fromLTRB(16, 16, 16, 10),
                          itemCount: msgs.length,
                          itemBuilder: (context, i) {
                            final m = msgs[i];
                            final mine =
                                m.senderId == widget.store.currentAuthUid;
                            return _Bubble(
                              text: m.body,
                              time: _formatTime(m.createdAt),
                              mine: mine,
                              isPending: m.isPending,
                              senderName: mine ? null : m.senderName,
                            );
                          },
                        ),
                ),
              ),
              _ComposerBar(
                controller: _composer,
                sending: _sending,
                hint: 'Message ${group.name}...',
                onSend: _send,
              ),
            ],
          ),
        );
      },
    );
  }
}

/* ----------------------------- SHARED PIECES ----------------------------- */

class _Bubble extends StatelessWidget {
  const _Bubble({
    required this.text,
    required this.time,
    required this.mine,
    this.isPending = false,
    this.isRead = false,
    this.senderName,
    this.onJoinInvite,
  });

  final String text;
  final String time;
  final bool mine;
  final bool isPending;
  final bool isRead;
  final String? senderName;
  final ValueChanged<String>? onJoinInvite;

  @override
  Widget build(BuildContext context) {
    final bg = mine ? YuniColors.forest : Colors.white;
    final fg = mine ? Colors.white : YuniColors.ink;
    final border = mine
        ? Border.all(color: YuniColors.forest, width: 2)
        : Border.all(color: const Color(0xFFCBDAD1), width: 2);
    final radius = BorderRadius.only(
      topLeft: const Radius.circular(10),
      topRight: const Radius.circular(10),
      bottomLeft: Radius.circular(mine ? 10 : 2),
      bottomRight: Radius.circular(mine ? 2 : 10),
    );

    final isInvite = text.startsWith('INVITE::');
    final inviteParts = isInvite ? text.split('::') : const <String>[];
    final inviteCode = inviteParts.length >= 2 ? inviteParts[1] : '';
    final inviteName = inviteParts.length >= 3 ? inviteParts[2] : 'Group Chat';

    return Padding(
      padding: EdgeInsets.only(
        top: 4,
        bottom: 4,
        left: mine ? 48 : 0,
        right: mine ? 0 : 48,
      ),
      child: Column(
        crossAxisAlignment:
            mine ? CrossAxisAlignment.end : CrossAxisAlignment.start,
        children: [
          if (!mine && senderName != null && senderName!.isNotEmpty)
            Padding(
              padding: const EdgeInsets.only(left: 6, bottom: 3),
              child: Text(
                senderName!,
                style: const TextStyle(
                  fontSize: 11,
                  fontWeight: FontWeight.w700,
                  color: YuniColors.forest,
                ),
              ),
            ),
          Container(
            padding: const EdgeInsets.fromLTRB(12, 9, 12, 7),
            decoration: BoxDecoration(
              color: bg,
              borderRadius: radius,
              border: border,
              boxShadow: mine
                  ? null
                  : const [
                      BoxShadow(
                        color: Color(0x14000000),
                        offset: Offset(0, 2),
                        blurRadius: 0,
                      ),
                    ],
            ),
            child: Column(
              crossAxisAlignment:
                  mine ? CrossAxisAlignment.end : CrossAxisAlignment.start,
              children: [
                if (isInvite) ...[
                  Text(
                    'Group Invite: $inviteName',
                    style: TextStyle(
                      fontSize: 13.5,
                      fontWeight: FontWeight.w800,
                      color: fg,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    'Code: $inviteCode',
                    style: TextStyle(
                      fontSize: 11.5,
                      color: fg.withValues(alpha: 0.85),
                    ),
                  ),
                  if (!mine && onJoinInvite != null) ...[
                    const SizedBox(height: 8),
                    FilledButton(
                      onPressed: () => onJoinInvite!(inviteCode),
                      style: FilledButton.styleFrom(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 12,
                          vertical: 6,
                        ),
                      ),
                      child: const Text('Join Group'),
                    ),
                  ],
                ] else
                  Text(
                    text,
                    style: TextStyle(
                      fontSize: 14,
                      height: 1.4,
                    color: fg,
                    fontWeight: FontWeight.w500,
                  ),
                ),
                const SizedBox(height: 4),
                Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      isPending ? 'Sending...' : time,
                      style: TextStyle(
                        fontSize: 10.5,
                        fontWeight: FontWeight.w600,
                        color: mine
                            ? Colors.white.withValues(alpha: 0.78)
                            : YuniColors.mutedInk,
                      ),
                    ),
                    if (mine) ...[
                      const SizedBox(width: 4),
                      Icon(
                        isPending
                            ? Icons.schedule_rounded
                            : Icons.done_all_rounded,
                        size: 14,
                        color: isPending
                            ? Colors.white.withValues(alpha: 0.72)
                            : isRead
                                ? const Color(0xFF4ADE80)
                                : Colors.white.withValues(alpha: 0.92),
                      ),
                    ],
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _ComposerBar extends StatelessWidget {
  const _ComposerBar({
    required this.controller,
    required this.sending,
    required this.hint,
    required this.onSend,
  });

  final TextEditingController controller;
  final bool sending;
  final String hint;
  final VoidCallback onSend;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.fromLTRB(14, 10, 14, 14),
      decoration: const BoxDecoration(
        color: Colors.white,
        border: Border(top: BorderSide(color: YuniColors.line)),
      ),
      child: SafeArea(
        top: false,
        child: Row(
          children: [
            Expanded(
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 14),
                decoration: BoxDecoration(
                  color: YuniColors.paper,
                  borderRadius: BorderRadius.circular(999),
                  border: Border.all(color: YuniColors.line),
                ),
                child: TextField(
                  controller: controller,
                  minLines: 1,
                  maxLines: 4,
                  textInputAction: TextInputAction.send,
                  onSubmitted: (_) => onSend(),
                  decoration: InputDecoration(
                    hintText: hint,
                    hintStyle: const TextStyle(
                      fontSize: 13.5,
                      color: YuniColors.mutedInk,
                    ),
                    border: InputBorder.none,
                    isDense: true,
                    contentPadding: const EdgeInsets.symmetric(vertical: 11),
                  ),
                  style: const TextStyle(fontSize: 14, color: YuniColors.ink),
                ),
              ),
            ),
            const SizedBox(width: 10),
            Material(
              color: YuniColors.forest,
              borderRadius: BorderRadius.circular(14),
              child: InkWell(
                onTap: sending ? null : onSend,
                borderRadius: BorderRadius.circular(14),
                child: SizedBox(
                  width: 46,
                  height: 46,
                  child: Icon(
                    sending ? Icons.hourglass_top_rounded : Icons.send_rounded,
                    color: Colors.white,
                    size: 20,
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

class _DotBackgroundPainter extends CustomPainter {
  const _DotBackgroundPainter();

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()..color = const Color(0x140F766E);
    const gap = 18.0;
    for (double y = 8; y < size.height; y += gap) {
      for (double x = 8; x < size.width; x += gap) {
        canvas.drawCircle(Offset(x, y), 1.0, paint);
      }
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

String _formatTime(DateTime dt) {
  final local = dt.toLocal();
  final h = local.hour.toString().padLeft(2, '0');
  final m = local.minute.toString().padLeft(2, '0');
  return '$h:$m';
}

void _showSnack(BuildContext context, String message) {
  if (message.isEmpty) return;
  ScaffoldMessenger.of(context)
    ..hideCurrentSnackBar()
    ..showSnackBar(
      SnackBar(
        content: Text(message),
        behavior: SnackBarBehavior.floating,
        backgroundColor: YuniColors.ink,
      ),
    );
}
