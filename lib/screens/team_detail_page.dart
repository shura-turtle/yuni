import 'package:flutter/material.dart';

import '../models/yuni_models.dart';
import '../state/yuni_store.dart';
import '../theme/yuni_theme.dart';
import '../widgets/gear_photo_picker.dart';
import '../widgets/team_logo_badge.dart';
import '../widgets/yuni_avatar.dart';
import 'chat_screen.dart';
import 'profile_view_edit_screen.dart';

/// Dedicated full-screen View Team page showing Team details, Members roster,
/// Owner Approve/Decline/Delete controls, and Student Join/Cancel actions.
class TeamDetailPage extends StatefulWidget {
  final YuniStore store;
  final String teamId;

  const TeamDetailPage({
    super.key,
    required this.store,
    required this.teamId,
  });

  @override
  State<TeamDetailPage> createState() => _TeamDetailPageState();
}

class _TeamDetailPageState extends State<TeamDetailPage> {
  final _noteCtrl = TextEditingController();
  bool _busy = false;

  @override
  void dispose() {
    _noteCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: widget.store,
      builder: (context, _) {
        final store = widget.store;
        final matches = store.teams.where((t) => t.id == widget.teamId);
        if (matches.isEmpty) {
          return Scaffold(
            backgroundColor: const Color(0xFFF8FAFC),
            appBar: AppBar(title: const Text('Team')),
            body: const Center(child: Text('This team was removed.')),
          );
        }

        final team = matches.first;
        final isOwner = store.isTeamOwner(team);
        final members = store.membersForTeam(team.id);
        final req = store.myRequestFor(team.id);
        final incoming =
            isOwner ? store.incomingRequestsFor(team.id) : const <TeamJoinRequest>[];
        final isPending =
            req?.status == 'pending' || store.requestedTeamIds.contains(team.id);
        final isJoined = req?.status == 'approved' ||
            members.any((m) => m.userId == store.currentAuthUid);

        return Scaffold(
          backgroundColor: const Color(0xFFF8FAFC),
          appBar: AppBar(
            backgroundColor: Colors.white,
            foregroundColor: YuniColors.ink,
            elevation: 0,
            title: Text(
              team.teamName,
              style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 17),
            ),
            actions: [
              if (isOwner)
                IconButton(
                  tooltip: 'Edit team',
                  icon: const Icon(
                    Icons.edit_rounded,
                    color: Color(0xFF4F46E5),
                  ),
                  onPressed: () {
                    Navigator.of(context).push(
                      MaterialPageRoute<void>(
                        builder: (_) => _EditTeamPage(
                          store: store,
                          team: team,
                        ),
                      ),
                    );
                  },
                ),
              if (isOwner)
                IconButton(
                  tooltip: 'Delete team',
                  icon: const Icon(
                    Icons.delete_outline_rounded,
                    color: Color(0xFFDC2626),
                  ),
                  onPressed: () => _confirmDelete(context, team),
                ),
            ],
          ),
          body: Stack(
            children: [
              const TeamsArtBackdrop(),
              RefreshIndicator(
                onRefresh: store.fetchTeams,
                child: ListView(
              padding: const EdgeInsets.fromLTRB(16, 14, 16, 36),
              children: [
                // Team Hero Card
                Container(
                  padding: const EdgeInsets.all(18),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(18),
                    border: Border.all(color: const Color(0xFFE2E8F0)),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          TeamLogoBadge(
                            teamName: team.teamName,
                            logoUrl: team.logoUrl,
                            category: team.category,
                            size: 58,
                          ),
                          const SizedBox(width: 14),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Wrap(
                                  spacing: 6,
                                  runSpacing: 4,
                                  children: [
                                    _chip(
                                      team.category.toUpperCase(),
                                      const Color(0xFF4338CA),
                                      const Color(0xFFEEF2FF),
                                    ),
                                    _chip(
                                      team.campusLabel.toUpperCase(),
                                      const Color(0xFF475569),
                                      const Color(0xFFF1F5F9),
                                    ),
                                  ],
                                ),
                                const SizedBox(height: 6),
                                Text(
                                  team.teamName,
                                  style: const TextStyle(
                                    fontSize: 20,
                                    fontWeight: FontWeight.w800,
                                    color: YuniColors.ink,
                                  ),
                                ),
                                Text(
                                  'Host: ${team.ownerName} · ${team.memberCount}/${team.maxMembers} members',
                                  style: const TextStyle(
                                    fontSize: 12,
                                    color: Color(0xFF64748B),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 14),
                      Text(
                        team.summary,
                        style: const TextStyle(
                          fontSize: 13.5,
                          height: 1.5,
                          color: Color(0xFF334155),
                        ),
                      ),
                      const SizedBox(height: 12),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 12,
                          vertical: 9,
                        ),
                        decoration: BoxDecoration(
                          color: const Color(0xFFF8FAFC),
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(color: const Color(0xFFE2E8F0)),
                        ),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            const Text(
                              'Looking for',
                              style: TextStyle(
                                fontSize: 12.5,
                                color: Color(0xFF64748B),
                              ),
                            ),
                            Text(
                              team.roleNeeded,
                              style: const TextStyle(
                                fontSize: 13,
                                fontWeight: FontWeight.w800,
                                color: YuniColors.ink,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 16),

                // Members Roster
                Text(
                  'Members (${members.isEmpty ? 1 : members.length}/${team.maxMembers})',
                  style: Theme.of(context).textTheme.titleMedium,
                ),
                const SizedBox(height: 8),
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(color: const Color(0xFFE2E8F0)),
                  ),
                  child: members.isEmpty
                      ? ListTile(
                          leading: _avatar(team.ownerName),
                          title: Text(
                            team.ownerName,
                            style: const TextStyle(fontWeight: FontWeight.w700),
                          ),
                          trailing: _chip(
                            'Owner',
                            const Color(0xFFB45309),
                            const Color(0xFFFEF3C7),
                          ),
                        )
                      : Column(
                          children: members.map((m) {
                            final owner = m.role.toLowerCase() == 'owner';
                            final isSelf = m.userId == store.currentAuthUid;
                            final memberProfile = store.profileFor(m.userId);
                            return ListTile(
                              contentPadding: const EdgeInsets.symmetric(
                                horizontal: 6,
                                vertical: 2,
                              ),
                              leading: (memberProfile?.avatarUrl != null &&
                                      memberProfile!.avatarUrl!.isNotEmpty)
                                  ? YuniAvatar(
                                      avatarUrl: memberProfile.avatarUrl,
                                      size: 38,
                                      radius: 12,
                                    )
                                  : _avatar(m.memberName),
                              title: Text(
                                m.memberName,
                                style: const TextStyle(
                                  fontWeight: FontWeight.w700,
                                  fontSize: 14,
                                ),
                              ),
                              trailing: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  _chip(
                                    owner ? 'Owner' : 'Member',
                                    owner
                                        ? const Color(0xFFB45309)
                                        : const Color(0xFF047857),
                                    owner
                                        ? const Color(0xFFFEF3C7)
                                        : const Color(0xFFD1FAE5),
                                  ),
                                  if (!isSelf && m.userId.isNotEmpty) ...[
                                    IconButton(
                                      tooltip: 'View profile',
                                      visualDensity: VisualDensity.compact,
                                      icon: const Icon(
                                        Icons.person_outline_rounded,
                                        size: 19,
                                        color: Color(0xFF4F46E5),
                                      ),
                                      onPressed: () {
                                        final p = memberProfile ??
                                            StudentProfile(
                                              id: m.userId,
                                              username: m.memberName
                                                  .toLowerCase()
                                                  .replaceAll(' ', ''),
                                              displayName: m.memberName,
                                              campus: team.campusLabel,
                                            );
                                        Navigator.of(context).push(
                                          MaterialPageRoute<void>(
                                            builder: (_) => ViewProfileScreen(
                                              store: store,
                                              profile: p,
                                            ),
                                          ),
                                        );
                                      },
                                    ),
                                    IconButton(
                                      tooltip: 'Message teammate',
                                      visualDensity: VisualDensity.compact,
                                      icon: const Icon(
                                        Icons.chat_bubble_outline_rounded,
                                        size: 18,
                                        color: Color(0xFF059669),
                                      ),
                                      onPressed: () {
                                        Navigator.of(context).push(
                                          MaterialPageRoute<void>(
                                            builder: (_) => ChatThreadPage(
                                              store: store,
                                              peerId: m.userId,
                                            ),
                                          ),
                                        );
                                      },
                                    ),
                                  ],
                                  if (isOwner && !owner)
                                    IconButton(
                                      tooltip: 'Remove member',
                                      visualDensity: VisualDensity.compact,
                                      icon: const Icon(
                                        Icons.person_remove_rounded,
                                        size: 18,
                                        color: Color(0xFFDC2626),
                                      ),
                                      onPressed: () async {
                                        final msg =
                                            await store.removeTeamMember(m.id);
                                        if (context.mounted) {
                                          ScaffoldMessenger.of(context)
                                              .showSnackBar(
                                            SnackBar(content: Text(msg)),
                                          );
                                        }
                                      },
                                    ),
                                ],
                              ),
                            );
                          }).toList(),
                        ),
                ),
                const SizedBox(height: 18),

                // Actions Section (Owner vs Student)
                if (isOwner) ...[
                  FilledButton.icon(
                    onPressed: () {
                      Navigator.of(context).push(
                        MaterialPageRoute<void>(
                          builder: (_) => _EditTeamPage(
                            store: store,
                            team: team,
                          ),
                        ),
                      );
                    },
                    icon: const Icon(Icons.edit_rounded, size: 18),
                    label: const Text('Edit team details'),
                    style: FilledButton.styleFrom(
                      backgroundColor: const Color(0xFF4F46E5),
                      minimumSize: const Size.fromHeight(44),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                  ),
                  const SizedBox(height: 16),
                  Text(
                    'Join Requests (${incoming.length})',
                    style: Theme.of(context).textTheme.titleMedium,
                  ),
                  const SizedBox(height: 8),
                  if (incoming.isEmpty)
                    Container(
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(14),
                        border: Border.all(color: const Color(0xFFE2E8F0)),
                      ),
                      child: const Text(
                        'No pending join requests right now.',
                        style: TextStyle(color: Color(0xFF64748B)),
                      ),
                    )
                  else
                    ...incoming.map(
                      (r) => Container(
                        margin: const EdgeInsets.only(bottom: 8),
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(14),
                          border: Border.all(color: const Color(0xFFE2E8F0)),
                        ),
                        child: Row(
                          children: [
                            _avatar(r.requesterName),
                            const SizedBox(width: 10),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    r.requesterName,
                                    style: const TextStyle(
                                      fontWeight: FontWeight.w700,
                                    ),
                                  ),
                                  if (r.note.isNotEmpty)
                                    Text(
                                      r.note,
                                      style: const TextStyle(
                                        fontSize: 12,
                                        color: Color(0xFF64748B),
                                      ),
                                    ),
                                ],
                              ),
                            ),
                            TextButton(
                              onPressed: store.isRespondingToRequest(r.id)
                                  ? null
                                  : () async {
                                      final msg = await store.respondToRequest(
                                        r,
                                        approve: false,
                                      );
                                      if (context.mounted) {
                                        ScaffoldMessenger.of(context)
                                            .showSnackBar(
                                          SnackBar(content: Text(msg)),
                                        );
                                      }
                                    },
                              style: TextButton.styleFrom(
                                foregroundColor: const Color(0xFFDC2626),
                              ),
                              child: const Text('Decline'),
                            ),
                            FilledButton(
                              onPressed: store.isRespondingToRequest(r.id)
                                  ? null
                                  : () async {
                                      final msg = await store.respondToRequest(
                                        r,
                                        approve: true,
                                      );
                                      if (context.mounted) {
                                        ScaffoldMessenger.of(context)
                                            .showSnackBar(
                                          SnackBar(content: Text(msg)),
                                        );
                                      }
                                    },
                              style: FilledButton.styleFrom(
                                backgroundColor: const Color(0xFF10B981),
                              ),
                              child: const Text('Approve'),
                            ),
                          ],
                        ),
                      ),
                    ),
                ] else if (isJoined)
                  Container(
                    padding: const EdgeInsets.all(14),
                    decoration: BoxDecoration(
                      color: const Color(0xFFD1FAE5),
                      borderRadius: BorderRadius.circular(14),
                    ),
                    child: const Center(
                      child: Text(
                        'You are a member of this team ✓',
                        style: TextStyle(
                          fontWeight: FontWeight.w800,
                          color: Color(0xFF047857),
                        ),
                      ),
                    ),
                  )
                else if (isPending)
                  Container(
                    padding: const EdgeInsets.all(14),
                    decoration: BoxDecoration(
                      color: const Color(0xFFFEE2E2),
                      borderRadius: BorderRadius.circular(14),
                      border: Border.all(color: const Color(0xFFFCA5A5)),
                    ),
                    child: Row(
                      children: [
                        const Expanded(
                          child: Text(
                            'Request Pending · Waiting for host',
                            style: TextStyle(
                              fontWeight: FontWeight.w700,
                              color: Color(0xFFDC2626),
                            ),
                          ),
                        ),
                        TextButton(
                          onPressed: _busy
                              ? null
                              : () async {
                                  setState(() => _busy = true);
                                  final msg = await store
                                      .toggleTeamRequestCloud(team.id);
                                  if (mounted) setState(() => _busy = false);
                                  if (context.mounted) {
                                    ScaffoldMessenger.of(context).showSnackBar(
                                      SnackBar(content: Text(msg)),
                                    );
                                  }
                                },
                          style: TextButton.styleFrom(
                            foregroundColor: const Color(0xFFDC2626),
                          ),
                          child: const Text('Cancel'),
                        ),
                      ],
                    ),
                  )
                else
                  Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(color: const Color(0xFFE2E8F0)),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        TextField(
                          controller: _noteCtrl,
                          decoration: InputDecoration(
                            labelText: 'Short intro (optional)',
                            hintText: 'e.g. I can help with Flutter or UI',
                            filled: true,
                            fillColor: const Color(0xFFF8FAFC),
                            border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(12),
                              borderSide:
                                  const BorderSide(color: Color(0xFFE2E8F0)),
                            ),
                          ),
                        ),
                        const SizedBox(height: 12),
                        FilledButton(
                          onPressed: _busy
                              ? null
                              : () async {
                                  setState(() => _busy = true);
                                  final msg =
                                      await store.toggleTeamRequestCloud(
                                    team.id,
                                    note: _noteCtrl.text,
                                  );
                                  if (mounted) setState(() => _busy = false);
                                  if (context.mounted) {
                                    ScaffoldMessenger.of(context).showSnackBar(
                                      SnackBar(content: Text(msg)),
                                    );
                                  }
                                },
                          style: FilledButton.styleFrom(
                            backgroundColor: const Color(0xFF4F46E5),
                            minimumSize: const Size.fromHeight(46),
                          ),
                          child: Text(_busy ? 'Sending...' : 'Send join request'),
                        ),
                      ],
                    ),
                  ),
              ],
            ),
          ),
            ],
          ),
        );
      },
    );
  }

  Widget _avatar(String name) {
    final initial = name.trim().isEmpty ? '?' : name.trim()[0].toUpperCase();
    return CircleAvatar(
      radius: 18,
      backgroundColor: const Color(0xFFEEF2FF),
      child: Text(
        initial,
        style: const TextStyle(
          fontWeight: FontWeight.w800,
          color: Color(0xFF4338CA),
        ),
      ),
    );
  }

  Widget _chip(String label, Color fg, Color bg) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(8),
      ),
      child: Text(
        label,
        style: TextStyle(
          fontSize: 10,
          fontWeight: FontWeight.w800,
          color: fg,
        ),
      ),
    );
  }

  void _confirmDelete(BuildContext context, TeamOpening team) {
    showDialog<void>(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: Colors.white,
        title: const Text('Delete team?'),
        content: Text('Remove "${team.teamName}" permanently?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () async {
              Navigator.pop(ctx);
              final msg = await widget.store.deleteTeam(team.id);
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
}

class _EditTeamPage extends StatefulWidget {
  final YuniStore store;
  final TeamOpening team;

  const _EditTeamPage({
    required this.store,
    required this.team,
  });

  @override
  State<_EditTeamPage> createState() => _EditTeamPageState();
}

class _EditTeamPageState extends State<_EditTeamPage> {
  static const List<String> _presets = [
    'Hackathon',
    'Esports',
    'Robotics',
    'Startup',
    'Design',
    'Study',
  ];

  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _nameCtrl;
  late final TextEditingController _roleCtrl;
  late final TextEditingController _campusCtrl;
  late final TextEditingController _summaryCtrl;
  late final TextEditingController _customCategoryCtrl;

  late String _category;
  String? _logoUrl;
  late int _maxMembers;
  bool _saving = false;

  @override
  void initState() {
    super.initState();
    final t = widget.team;
    _nameCtrl = TextEditingController(text: t.teamName);
    _roleCtrl = TextEditingController(text: t.roleNeeded);
    _campusCtrl = TextEditingController(text: t.campusLabel);
    _summaryCtrl = TextEditingController(text: t.summary);
    _logoUrl = t.logoUrl;
    _maxMembers = t.maxMembers.clamp(2, 10);
    if (_presets.contains(t.category)) {
      _category = t.category;
      _customCategoryCtrl = TextEditingController();
    } else {
      _category = 'Custom';
      _customCategoryCtrl = TextEditingController(text: t.category);
    }
  }

  @override
  void dispose() {
    _nameCtrl.dispose();
    _roleCtrl.dispose();
    _campusCtrl.dispose();
    _summaryCtrl.dispose();
    _customCategoryCtrl.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    if (_saving) return;
    if (!(_formKey.currentState?.validate() ?? false)) return;
    setState(() => _saving = true);
    final resolvedCategory = _category == 'Custom'
        ? _customCategoryCtrl.text.trim()
        : _category;
    final msg = await widget.store.updateTeam(
      teamId: widget.team.id,
      teamName: _nameCtrl.text,
      roleNeeded: _roleCtrl.text,
      campusLabel: _campusCtrl.text,
      summary: _summaryCtrl.text,
      category: resolvedCategory,
      logoUrl: _logoUrl,
      maxMembers: _maxMembers,
    );
    if (!mounted) return;
    setState(() => _saving = false);
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(msg)));
    if (msg.toLowerCase().contains('updated')) {
      Navigator.of(context).pop();
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF8FAFC),
      appBar: AppBar(
        backgroundColor: Colors.white,
        foregroundColor: YuniColors.ink,
        elevation: 0,
        title: const Text(
          'Edit team',
          style: TextStyle(fontWeight: FontWeight.w800),
        ),
      ),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.fromLTRB(16, 14, 16, 36),
          children: [
            GearPhotoPicker(
              store: widget.store,
              initialUrl: _logoUrl,
              label: 'Team photo / logo',
              onUploaded: (u) => setState(() => _logoUrl = u),
            ),
            const SizedBox(height: 12),
            DropdownButtonFormField<String>(
              initialValue: _category,
              decoration: InputDecoration(
                labelText: 'Team category',
                filled: true,
                fillColor: Colors.white,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: const BorderSide(color: Color(0xFFE2E8F0)),
                ),
              ),
              items: [
                ..._presets,
                'Custom',
              ]
                  .map(
                    (c) => DropdownMenuItem(
                      value: c,
                      child: Text(c == 'Custom' ? 'Custom (Write your own)' : c),
                    ),
                  )
                  .toList(),
              onChanged: (v) {
                if (v != null) setState(() => _category = v);
              },
            ),
            if (_category == 'Custom') ...[
              const SizedBox(height: 12),
              TextFormField(
                controller: _customCategoryCtrl,
                decoration: InputDecoration(
                  labelText: 'Custom category *',
                  filled: true,
                  fillColor: Colors.white,
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
                validator: (v) => (_category == 'Custom' &&
                        (v == null || v.trim().isEmpty))
                    ? 'Please enter your custom category'
                    : null,
              ),
            ],
            const SizedBox(height: 12),
            TextFormField(
              controller: _nameCtrl,
              decoration: InputDecoration(
                labelText: 'Team name *',
                filled: true,
                fillColor: Colors.white,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
              validator: (v) => (v == null || v.trim().length < 2)
                  ? 'Team name must be at least 2 characters'
                  : null,
            ),
            const SizedBox(height: 12),
            TextFormField(
              controller: _roleCtrl,
              decoration: InputDecoration(
                labelText: 'Role needed *',
                filled: true,
                fillColor: Colors.white,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
              validator: (v) => (v == null || v.trim().isEmpty)
                  ? 'Please specify the role needed'
                  : null,
            ),
            const SizedBox(height: 12),
            TextFormField(
              controller: _campusCtrl,
              decoration: InputDecoration(
                labelText: 'Campus *',
                filled: true,
                fillColor: Colors.white,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
              validator: (v) => (v == null || v.trim().isEmpty)
                  ? 'Please enter your campus'
                  : null,
            ),
            const SizedBox(height: 12),
            TextFormField(
              controller: _summaryCtrl,
              maxLines: 3,
              decoration: InputDecoration(
                labelText: 'Project summary',
                filled: true,
                fillColor: Colors.white,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
            ),
            const SizedBox(height: 12),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: const Color(0xFFE2E8F0)),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text(
                    'Team size limit',
                    style: TextStyle(fontSize: 13, fontWeight: FontWeight.w600),
                  ),
                  DropdownButton<int>(
                    value: _maxMembers,
                    underline: const SizedBox.shrink(),
                    items: [2, 3, 4, 5, 6, 8, 10]
                        .map(
                          (n) => DropdownMenuItem(
                            value: n,
                            child: Text('$n members'),
                          ),
                        )
                        .toList(),
                    onChanged: (v) {
                      if (v != null) setState(() => _maxMembers = v);
                    },
                  ),
                ],
              ),
            ),
            const SizedBox(height: 20),
            FilledButton(
              onPressed: _saving ? null : _save,
              style: FilledButton.styleFrom(
                backgroundColor: const Color(0xFF4F46E5),
                minimumSize: const Size.fromHeight(48),
              ),
              child: Text(_saving ? 'Saving...' : 'Save changes'),
            ),
          ],
        ),
      ),
    );
  }
}
