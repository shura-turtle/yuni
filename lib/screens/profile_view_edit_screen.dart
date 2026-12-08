import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';

import '../models/yuni_models.dart';
import '../state/yuni_store.dart';
import '../theme/yuni_theme.dart';
import '../widgets/yuni_avatar.dart';
import '../widgets/yuni_glass_card.dart';
import '../widgets/yuni_image_cropper.dart';

/// Read-only View Profile page for both the signed-in user and other students.
/// Shows "Edit profile" ONLY when viewing your own profile; for other users,
/// shows friend/message actions instead.
class ViewProfileScreen extends StatelessWidget {
  final YuniStore store;
  final StudentProfile profile;
  final VoidCallback? onOpenChat;

  const ViewProfileScreen({
    super.key,
    required this.store,
    required this.profile,
    this.onOpenChat,
  });

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: store,
      builder: (context, _) {
        final isMe = profile.id == store.currentAuthUid;
        final liveProfile = isMe
            ? (store.myProfile ?? profile)
            : (store.profileFor(profile.id) ?? profile);
        final lvl = (liveProfile.points ~/ 100) + 1;
        final friendship = isMe ? null : store.friendshipWith(liveProfile.id);

        return Scaffold(
          backgroundColor: const Color(0xFFFCFFFD),
          appBar: AppBar(
            backgroundColor: const Color(0xFFFCFFFD).withValues(alpha: 0.92),
            elevation: 0,
            title: Text(isMe ? 'My profile' : 'Student profile'),
            actions: [
              if (isMe)
                TextButton.icon(
                  onPressed: () {
                    Navigator.of(context).push(
                      MaterialPageRoute(
                        builder: (_) => EditProfileScreen(store: store),
                      ),
                    );
                  },
                  icon: const Icon(Icons.edit_rounded, size: 17),
                  label: const Text('Edit'),
                ),
            ],
          ),
          body: Stack(
            children: [
              const Positioned.fill(
                child: IgnorePointer(
                  child: CustomPaint(
                    painter: YuniLiquidBackdropPainter(brightWhite: true),
                  ),
                ),
              ),
              ListView(
                padding: const EdgeInsets.fromLTRB(16, 8, 16, 32),
                children: [
              YuniLiquidGlassCard(
                padding: const EdgeInsets.all(20),
                borderRadius: 24,
                child: SizedBox(
                  width: double.infinity,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.center,
                    children: [
                    Container(
                      padding: const EdgeInsets.all(3),
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(28),
                        gradient: const LinearGradient(
                          colors: [
                            Color(0xFF34D399),
                            YuniColors.amber,
                            YuniColors.coral,
                          ],
                        ),
                      ),
                      child: YuniAvatar(
                        avatarUrl: liveProfile.avatarUrl,
                        size: 92,
                        radius: 25,
                        tapToView: true,
                        viewerTitle: liveProfile.displayName,
                      ),
                    ),
                    const SizedBox(height: 12),
                    Text(
                      liveProfile.displayName,
                      textAlign: TextAlign.center,
                      style: const TextStyle(
                        fontSize: 22,
                        fontWeight: FontWeight.w800,
                        color: YuniColors.ink,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      '${liveProfile.handle} · ${liveProfile.campus}',
                      style: const TextStyle(
                        fontSize: 13,
                        color: YuniColors.forest,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    if (liveProfile.major.trim().isNotEmpty) ...[
                      const SizedBox(height: 4),
                      Text(
                        liveProfile.major,
                        style: const TextStyle(
                          fontSize: 12.5,
                          color: Color(0xFF475569),
                        ),
                      ),
                    ],
                    const SizedBox(height: 12),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 5,
                      ),
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(99),
                        color: Colors.white.withValues(alpha: 0.78),
                        border: Border.all(color: const Color(0xFFA7F3D0)),
                      ),
                      child: Text(
                        'LVL $lvl · ${liveProfile.points} XP',
                        style: const TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w800,
                          color: YuniColors.forest,
                        ),
                      ),
                    ),
                  ],
                  ),
                ),
              ),
              const SizedBox(height: 16),
              YuniLiquidGlassCard(
                showPixels: false,
                padding: const EdgeInsets.all(16),
                borderRadius: 20,
                tintColors: [
                  Colors.white.withValues(alpha: 0.84),
                  Colors.white.withValues(alpha: 0.72),
                ],
                child: SizedBox(
                  width: double.infinity,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                    const Text(
                      'About',
                      style: TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w800,
                        color: YuniColors.ink,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      liveProfile.bio.trim().isNotEmpty
                          ? liveProfile.bio
                          : 'No about bio added yet.',
                      style: TextStyle(
                        fontSize: 14,
                        height: 1.45,
                        color: liveProfile.bio.trim().isNotEmpty
                            ? YuniColors.ink
                            : YuniColors.mutedInk,
                      ),
                    ),
                  ],
                  ),
                ),
              ),
              const SizedBox(height: 16),
              if (isMe)
                FilledButton.icon(
                  onPressed: () {
                    Navigator.of(context).push(
                      MaterialPageRoute(
                        builder: (_) => EditProfileScreen(store: store),
                      ),
                    );
                  },
                  icon: const Icon(Icons.edit_rounded, size: 18),
                  label: const Text('Edit profile'),
                  style: FilledButton.styleFrom(
                    backgroundColor: YuniColors.emeraldDark,
                    padding: const EdgeInsets.symmetric(vertical: 14),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(14),
                    ),
                  ),
                )
              else
                _buildOtherUserAction(context, liveProfile, friendship),
                ],
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildOtherUserAction(
    BuildContext context,
    StudentProfile liveProfile,
    Friendship? friendship,
  ) {
    if (friendship == null || friendship.status == 'declined') {
      return FilledButton.icon(
        onPressed: () async {
          final msg = await store.sendFriendRequest(liveProfile.id);
          if (!context.mounted) return;
          ScaffoldMessenger.of(context)
              .showSnackBar(SnackBar(content: Text(msg)));
        },
        icon: const Icon(Icons.person_add_alt_1_rounded, size: 18),
        label: const Text('+ Add Friend'),
        style: FilledButton.styleFrom(
          backgroundColor: YuniColors.emeraldDark,
          padding: const EdgeInsets.symmetric(vertical: 14),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(14),
          ),
        ),
      );
    }
    if (friendship.status == 'pending') {
      final incoming = friendship.addresseeId == store.currentAuthUid;
      if (incoming) {
        return FilledButton.icon(
          onPressed: () async {
            final msg =
                await store.respondFriendRequest(friendship, accept: true);
            if (!context.mounted) return;
            ScaffoldMessenger.of(context)
                .showSnackBar(SnackBar(content: Text(msg)));
          },
          icon: const Icon(Icons.check_rounded, size: 18),
          label: const Text('Accept Friend Request'),
          style: FilledButton.styleFrom(
            backgroundColor: YuniColors.emeraldDark,
            padding: const EdgeInsets.symmetric(vertical: 14),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(14),
            ),
          ),
        );
      }
      return OutlinedButton.icon(
        onPressed: () async {
          final msg = await store.cancelOrRemoveFriend(liveProfile.id);
          if (!context.mounted) return;
          ScaffoldMessenger.of(context)
              .showSnackBar(SnackBar(content: Text(msg)));
        },
        icon: const Icon(Icons.hourglass_top_rounded, size: 18),
        label: const Text('Friend Request Sent (Tap to cancel)'),
        style: OutlinedButton.styleFrom(
          padding: const EdgeInsets.symmetric(vertical: 14),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(14),
          ),
        ),
      );
    }

    return FilledButton.icon(
      onPressed: onOpenChat ?? () => Navigator.of(context).pop(),
      icon: const Icon(Icons.chat_bubble_rounded, size: 18),
      label: const Text('Message Friend'),
      style: FilledButton.styleFrom(
        backgroundColor: YuniColors.emeraldDark,
        padding: const EdgeInsets.symmetric(vertical: 14),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(14),
        ),
      ),
    );
  }
}

/// Edit Profile page allowing the user to pick Girl/Boy pixel presets or upload
/// a custom photo, and edit Display Name, Campus, Major, and About bio.
class EditProfileScreen extends StatefulWidget {
  final YuniStore store;

  const EditProfileScreen({super.key, required this.store});

  @override
  State<EditProfileScreen> createState() => _EditProfileScreenState();
}

class _EditProfileScreenState extends State<EditProfileScreen> {
  late final TextEditingController _nameCtrl;
  late final TextEditingController _usernameCtrl;
  late final TextEditingController _campusCtrl;
  late final TextEditingController _majorCtrl;
  late final TextEditingController _aboutCtrl;

  String? _selectedAvatarUrl;
  Uint8List? _pickedBytes;
  String _pickedExt = 'jpg';
  bool _saving = false;

  @override
  void initState() {
    super.initState();
    final p = widget.store.myProfile;
    _nameCtrl = TextEditingController(
      text: p?.displayName ?? widget.store.currentUser.name,
    );
    _usernameCtrl = TextEditingController(
      text: p?.username ?? '',
    );
    _campusCtrl = TextEditingController(
      text: p?.campus ?? widget.store.currentUser.campus,
    );
    _majorCtrl = TextEditingController(
      text: p?.major ?? widget.store.currentUser.major,
    );
    _aboutCtrl = TextEditingController(text: p?.bio ?? '');
    _selectedAvatarUrl = p?.avatarUrl ?? YuniAvatar.presetGirl;
  }

  @override
  void dispose() {
    _nameCtrl.dispose();
    _usernameCtrl.dispose();
    _campusCtrl.dispose();
    _majorCtrl.dispose();
    _aboutCtrl.dispose();
    super.dispose();
  }

  Future<void> _pickPhoto() async {
    try {
      final file = await ImagePicker().pickImage(
        source: ImageSource.gallery,
        maxWidth: 720,
        imageQuality: 82,
      );
      if (file == null) return;
      final bytes = await file.readAsBytes();
      if (!mounted) return;
      final cropped = await YuniImageCropper.crop(
        context,
        bytes,
        aspectRatio: 1.0,
        title: 'Crop profile photo',
        pixelHint: '512 × 512 px (1:1)',
      );
      if (cropped == null) return;
      setState(() {
        _pickedBytes = cropped;
        _pickedExt = 'png';
      });
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Could not pick photo: $e')),
      );
    }
  }

  Future<void> _save() async {
    if (_saving) return;
    setState(() => _saving = true);

    String? finalAvatarUrl = _selectedAvatarUrl;
    if (_pickedBytes != null) {
      final uploaded = await widget.store.uploadProfileAvatar(
        _pickedBytes!,
        _pickedExt,
      );
      if (uploaded == null) {
        if (!mounted) return;
        setState(() => _saving = false);
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Photo upload failed. Try again.')),
        );
        return;
      }
      finalAvatarUrl = uploaded;
    }

    final err = await widget.store.updateMyProfile(
      displayName: _nameCtrl.text,
      username: _usernameCtrl.text,
      campus: _campusCtrl.text,
      major: _majorCtrl.text,
      bio: _aboutCtrl.text,
      avatarUrl: finalAvatarUrl,
    );

    if (!mounted) return;
    setState(() => _saving = false);
    if (err != null) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(err)));
      return;
    }
    Navigator.of(context).pop();
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Profile updated!')),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: YuniColors.paper,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        title: const Text('Edit profile'),
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 32),
        children: [
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(18),
              border: Border.all(color: YuniColors.line),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Profile photo',
                  style: TextStyle(fontSize: 14, fontWeight: FontWeight.w800),
                ),
                const SizedBox(height: 12),
                Center(
                  child: _pickedBytes != null
                      ? ClipRRect(
                          borderRadius: BorderRadius.circular(24),
                          child: Image.memory(
                            _pickedBytes!,
                            width: 88,
                            height: 88,
                            fit: BoxFit.cover,
                          ),
                        )
                      : YuniAvatar(
                          avatarUrl: _selectedAvatarUrl,
                          size: 88,
                          radius: 24,
                        ),
                ),
                const SizedBox(height: 14),
                Row(
                  children: [
                    Expanded(
                      child: _AvatarChoiceChip(
                        label: 'Girl',
                        preset: YuniAvatar.presetGirl,
                        selected: _pickedBytes == null &&
                            (_selectedAvatarUrl == null ||
                                _selectedAvatarUrl == YuniAvatar.presetGirl),
                        onTap: () => setState(() {
                          _pickedBytes = null;
                          _selectedAvatarUrl = YuniAvatar.presetGirl;
                        }),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: _AvatarChoiceChip(
                        label: 'Boy',
                        preset: YuniAvatar.presetBoy,
                        selected: _pickedBytes == null &&
                            _selectedAvatarUrl == YuniAvatar.presetBoy,
                        onTap: () => setState(() {
                          _pickedBytes = null;
                          _selectedAvatarUrl = YuniAvatar.presetBoy;
                        }),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: OutlinedButton.icon(
                        onPressed: _pickPhoto,
                        icon: const Icon(Icons.photo_library_rounded, size: 16),
                        label: const Text('Photo'),
                        style: OutlinedButton.styleFrom(
                          padding: const EdgeInsets.symmetric(vertical: 12),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                const Center(
                  child: Text(
                    'Recommended: 512 × 512 px (1:1 square)',
                    style: TextStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.w600,
                      color: YuniColors.mutedInk,
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 14),
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(18),
              border: Border.all(color: YuniColors.line),
            ),
            child: Column(
              children: [
                TextField(
                  controller: _nameCtrl,
                  decoration: const InputDecoration(
                    labelText: 'Display name',
                    border: OutlineInputBorder(),
                  ),
                ),
                const SizedBox(height: 12),
                TextField(
                  controller: _usernameCtrl,
                  decoration: const InputDecoration(
                    labelText: 'Username',
                    prefixText: '@',
                    border: OutlineInputBorder(),
                  ),
                ),
                const SizedBox(height: 12),
                TextField(
                  controller: _campusCtrl,
                  decoration: const InputDecoration(
                    labelText: 'Campus',
                    border: OutlineInputBorder(),
                  ),
                ),
                const SizedBox(height: 12),
                TextField(
                  controller: _majorCtrl,
                  decoration: const InputDecoration(
                    labelText: 'Major',
                    border: OutlineInputBorder(),
                  ),
                ),
                const SizedBox(height: 12),
                TextField(
                  controller: _aboutCtrl,
                  maxLines: 4,
                  decoration: const InputDecoration(
                    labelText: 'About',
                    hintText: 'Write something about yourself...',
                    alignLabelWithHint: true,
                    border: OutlineInputBorder(),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 18),
          FilledButton(
            onPressed: _saving ? null : _save,
            style: FilledButton.styleFrom(
              backgroundColor: YuniColors.emeraldDark,
              padding: const EdgeInsets.symmetric(vertical: 15),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(14),
              ),
            ),
            child: Text(_saving ? 'Saving...' : 'Save profile'),
          ),
        ],
      ),
    );
  }
}

class _AvatarChoiceChip extends StatelessWidget {
  final String label;
  final String preset;
  final bool selected;
  final VoidCallback onTap;

  const _AvatarChoiceChip({
    required this.label,
    required this.preset,
    required this.selected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(12),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
        decoration: BoxDecoration(
          color: selected ? const Color(0xFFECFDF5) : Colors.white,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: selected ? YuniColors.emeraldDark : YuniColors.line,
            width: selected ? 1.8 : 1,
          ),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            YuniAvatar(avatarUrl: preset, size: 26, radius: 8),
            const SizedBox(width: 6),
            Text(
              label,
              style: TextStyle(
                fontSize: 12.5,
                fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
                color: selected ? YuniColors.emeraldDark : YuniColors.ink,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
