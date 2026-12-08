import 'dart:ui';

import 'package:flutter/material.dart';

import '../models/yuni_models.dart';
import '../state/yuni_store.dart';
import '../theme/yuni_theme.dart';
import '../widgets/gear_photo_picker.dart';
import '../widgets/team_logo_badge.dart';
import '../widgets/yuni_art_backdrop.dart';
import 'team_detail_page.dart';

/// Clean, simple, semantic-colored Teams screen supporting Create, Delete,
/// Join/Withdraw (red Pending state), and Owner Approve/Decline via Supabase.
class TeamsScreen extends StatefulWidget {
  final YuniStore store;

  const TeamsScreen({super.key, required this.store});

  @override
  State<TeamsScreen> createState() => _TeamsScreenState();
}

class _TeamsScreenState extends State<TeamsScreen> {
  bool _showMyTeam = false;

  YuniStore get store => widget.store;

  bool _isMyTeam(TeamOpening team) {
    if (store.isTeamOwner(team)) return true;
    final uid = store.currentAuthUid;
    if (store.membersForTeam(team.id).any((m) => m.userId == uid)) return true;
    return store.myRequestFor(team.id)?.status == 'approved';
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: store,
      builder: (context, _) {
        final myTeams = store.teams.where(_isMyTeam).toList();
        final browseTeams = store.teams.where((t) => !_isMyTeam(t)).toList();
        final visibleTeams = _showMyTeam ? myTeams : browseTeams;
        return Stack(
          children: [
            const TeamsArtBackdrop(),
            RefreshIndicator(
              color: const Color(0xFF4F46E5),
              onRefresh: store.fetchTeams,
              child: ListView(
            physics: const AlwaysScrollableScrollPhysics(),
            padding: const EdgeInsets.fromLTRB(16, 14, 16, 100),
            children: [
              // Clean Header + Create Team CTA
              Row(
                children: [
                  Expanded(
                    child: Row(
                      children: [
                        Flexible(
                          child: Text(
                            'Find your team',
                            style: Theme.of(context).textTheme.headlineMedium,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                        if (store.totalIncomingTeamRequests > 0) ...[
                          const SizedBox(width: 8),
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 6,
                              vertical: 2,
                            ),
                            constraints: const BoxConstraints(
                              minWidth: 22,
                              minHeight: 22,
                            ),
                            decoration: const BoxDecoration(
                              color: Color(0xFFEF4444),
                              shape: BoxShape.circle,
                            ),
                            alignment: Alignment.center,
                            child: Text(
                              '${store.totalIncomingTeamRequests}',
                              style: const TextStyle(
                                color: Colors.white,
                                fontSize: 12,
                                fontWeight: FontWeight.w800,
                                height: 1,
                              ),
                            ),
                          ),
                        ],
                      ],
                    ),
                  ),
                  IconButton(
                    onPressed: store.teamsLoading ? null : store.fetchTeams,
                    tooltip: 'Refresh teams',
                    icon: const Icon(
                      Icons.refresh_rounded,
                      size: 21,
                      color: Color(0xFF334155),
                    ),
                  ),
                  OutlinedButton.icon(
                    onPressed: () => _openCreateSheet(context),
                    icon: const Icon(Icons.add_rounded, size: 18),
                    label: const Text('Create team'),
                    style: OutlinedButton.styleFrom(
                      backgroundColor: Colors.white,
                      foregroundColor: const Color(0xFF0F172A),
                      side: const BorderSide(color: Color(0xFFCBD5E1)),
                      shape: const StadiumBorder(),
                      elevation: 1,
                      shadowColor: const Color(0x140F172A),
                      padding: const EdgeInsets.symmetric(
                        horizontal: 15,
                        vertical: 10,
                      ),
                      textStyle: const TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),

              // "Teams" / "My Team" Segmented Switcher
              Container(
                padding: const EdgeInsets.all(4),
                decoration: BoxDecoration(
                  color: const Color(0xFFF1F5F9),
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(color: const Color(0xFFE2E8F0)),
                ),
                child: Row(
                  children: [
                    Expanded(
                      child: _TeamSegmentTab(
                        label: 'Teams',
                        count: browseTeams.length,
                        selected: !_showMyTeam,
                        onTap: () => setState(() => _showMyTeam = false),
                      ),
                    ),
                    const SizedBox(width: 4),
                    Expanded(
                      child: _TeamSegmentTab(
                        label: 'My Team',
                        count: myTeams.length,
                        badgeCount: store.totalIncomingTeamRequests,
                        selected: _showMyTeam,
                        onTap: () => setState(() => _showMyTeam = true),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 12),

              if (visibleTeams.isEmpty)
                Container(
                  padding: const EdgeInsets.all(24),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(color: const Color(0xFFE2E8F0)),
                  ),
                  child: Center(
                    child: Text(
                      _showMyTeam
                          ? 'You have not created or joined any team yet.'
                          : 'No teams yet. Tap "Create team" to start one!',
                      textAlign: TextAlign.center,
                      style: const TextStyle(color: Color(0xFF64748B)),
                    ),
                  ),
                )
              else
                ...visibleTeams.map(
                  (team) => Padding(
                    padding: const EdgeInsets.only(bottom: 12),
                    child: _TeamCard(
                      team: team,
                      store: store,
                      onTapAction: () => _openJoinSheet(context, team),
                      onDelete: () => _confirmDelete(context, team),
                    ),
                  ),
                ),
            ],
          ),
            ),
          ],
        );
      },
    );
  }

  void _confirmDelete(BuildContext context, TeamOpening team) {
    showDialog<void>(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: Colors.white,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: const Text('Delete team?'),
        content: Text(
          'Remove "${team.teamName}" and all its join requests? This cannot be undone.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () async {
              Navigator.pop(ctx);
              final msg = await store.deleteTeam(team.id);
              if (context.mounted) {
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

  void _openCreateSheet(BuildContext context) {
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => _CreateTeamPage(store: store),
      ),
    );
  }

  void _openJoinSheet(BuildContext context, TeamOpening team) {
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => TeamDetailPage(store: store, teamId: team.id),
      ),
    );
  }
}

class _TeamSegmentTab extends StatelessWidget {
  final String label;
  final int count;
  final int badgeCount;
  final bool selected;
  final VoidCallback onTap;

  const _TeamSegmentTab({
    required this.label,
    required this.count,
    this.badgeCount = 0,
    required this.selected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(10),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 180),
        padding: const EdgeInsets.symmetric(vertical: 9, horizontal: 10),
        decoration: BoxDecoration(
          color: selected ? Colors.white : Colors.transparent,
          borderRadius: BorderRadius.circular(10),
          boxShadow: selected
              ? const [
                  BoxShadow(
                    color: Color(0x120F172A),
                    blurRadius: 6,
                    offset: Offset(0, 2),
                  ),
                ]
              : null,
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text(
              '$label ($count)',
              style: TextStyle(
                fontSize: 13,
                fontWeight: selected ? FontWeight.w800 : FontWeight.w600,
                color: selected
                    ? const Color(0xFF0F172A)
                    : const Color(0xFF64748B),
              ),
            ),
            if (badgeCount > 0) ...[
              const SizedBox(width: 6),
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 5, vertical: 1.5),
                constraints: const BoxConstraints(minWidth: 18, minHeight: 18),
                decoration: const BoxDecoration(
                  color: Color(0xFFEF4444),
                  shape: BoxShape.circle,
                ),
                alignment: Alignment.center,
                child: Text(
                  '$badgeCount',
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 10.5,
                    fontWeight: FontWeight.w800,
                    height: 1,
                  ),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class _TeamCard extends StatelessWidget {
  final TeamOpening team;
  final YuniStore store;
  final VoidCallback onTapAction;
  final VoidCallback onDelete;

  const _TeamCard({
    required this.team,
    required this.store,
    required this.onTapAction,
    required this.onDelete,
  });

  @override
  Widget build(BuildContext context) {
    final isOwner = store.isTeamOwner(team);
    final req = store.myRequestFor(team.id);
    final incoming = isOwner ? store.incomingRequestsFor(team.id) : const [];
    final isPending =
        req?.status == 'pending' || store.requestedTeamIds.contains(team.id);
    final isJoined = req?.status == 'approved';

    final catColors = TeamCategoryColors.of(team.category);

    return Container(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(24),
        boxShadow: [
          BoxShadow(
            color: catColors.gradient.last.withValues(alpha: 0.30),
            blurRadius: 20,
            offset: const Offset(0, 10),
          ),
        ],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(24),
        child: CustomPaint(
          painter: TeamRibbonCardPainter(colors: catColors),
          child: Stack(
            children: [
              Positioned(
                top: 26,
                right: 12,
                child: IgnorePointer(
                  child: Opacity(
                    opacity: 0.92,
                    child: _TeamCategoryIllustration(category: team.category),
                  ),
                ),
              ),
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(24),
                  border: Border.all(
                    color: isPending
                        ? const Color(0xFFFCA5A5)
                        : Colors.white.withValues(alpha: 0.80),
                    width: 1.2,
                  ),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 8,
                        vertical: 3,
                      ),
                      decoration: BoxDecoration(
                        color: Colors.white.withValues(alpha: 0.15),
                        borderRadius: BorderRadius.circular(8),
                        border: Border.all(
                          color: Colors.white.withValues(alpha: 0.22),
                        ),
                      ),
                      child: Text(
                        team.campusLabel.toUpperCase(),
                        style: const TextStyle(
                          fontSize: 10.5,
                          fontWeight: FontWeight.w800,
                          letterSpacing: 0.5,
                          color: Colors.white,
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 8,
                        vertical: 3,
                      ),
                      decoration: BoxDecoration(
                        color: Colors.white.withValues(alpha: 0.14),
                        borderRadius: BorderRadius.circular(8),
                        border: Border.all(
                          color: Colors.white.withValues(alpha: 0.20),
                        ),
                      ),
                      child: Text(
                        '${team.memberCount}/${team.maxMembers} members',
                        style: const TextStyle(
                          fontSize: 11,
                          fontWeight: FontWeight.w700,
                          color: Colors.white,
                        ),
                      ),
                    ),
                    const Spacer(),
                    if (isOwner)
                      IconButton(
                        onPressed: onDelete,
                        tooltip: 'Delete team',
                        padding: EdgeInsets.zero,
                        constraints: const BoxConstraints(),
                        icon: const Icon(
                          Icons.delete_outline_rounded,
                          size: 20,
                          color: Color(0xFFFECACA),
                        ),
                      ),
                  ],
                ),
                const SizedBox(height: 12),
                Row(
                  children: [
                    TeamLogoBadge(
                      teamName: team.teamName,
                      logoUrl: team.logoUrl,
                      category: team.category,
                      size: 48,
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            team.teamName,
                            style: const TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.w800,
                              color: Colors.white,
                              letterSpacing: -0.2,
                            ),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            'Host: ${team.ownerName}',
                            style: TextStyle(
                              fontSize: 12,
                              color: Colors.white.withValues(alpha: 0.80),
                            ),
                          ),
                          const SizedBox(height: 7),
                          Align(
                            alignment: Alignment.centerLeft,
                            child: Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 8,
                                vertical: 3,
                              ),
                              decoration: BoxDecoration(
                                color: Colors.white.withValues(alpha: 0.22),
                                borderRadius: BorderRadius.circular(8),
                              ),
                              child: Text(
                                team.category.toUpperCase(),
                                style: const TextStyle(
                                  fontSize: 10,
                                  fontWeight: FontWeight.w800,
                                  color: Colors.white,
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                    if (isOwner)
                      OutlinedButton(
                        onPressed: () {
                          Navigator.of(context).push(
                            MaterialPageRoute<void>(
                              builder: (_) => TeamDetailPage(
                                store: store,
                                teamId: team.id,
                              ),
                            ),
                          );
                        },
                        style: OutlinedButton.styleFrom(
                          backgroundColor:
                              Colors.white.withValues(alpha: 0.16),
                          foregroundColor: Colors.white,
                          side: BorderSide(
                            color: Colors.white.withValues(alpha: 0.42),
                          ),
                          padding: const EdgeInsets.symmetric(
                            horizontal: 12,
                            vertical: 7,
                          ),
                        ),
                        child: const Text('Manage Team'),
                      ),
                  ],
                ),
                const SizedBox(height: 8),
                Container(
                  padding: const EdgeInsets.only(left: 10),
                  decoration: BoxDecoration(
                    border: Border(
                      left: BorderSide(
                        color: catColors.cardBorder,
                        width: 3,
                      ),
                    ),
                  ),
                  child: Text(
                    team.summary,
                    style: TextStyle(
                      color: Colors.white.withValues(alpha: 0.94),
                      height: 1.35,
                    ),
                  ),
                ),
                const SizedBox(height: 10),
                Container(
                  padding: const EdgeInsets.symmetric(vertical: 8),
                  decoration: BoxDecoration(
                    border: Border(
                      top: BorderSide(
                        color: Colors.white.withValues(alpha: 0.16),
                      ),
                      bottom: BorderSide(
                        color: Colors.white.withValues(alpha: 0.16),
                      ),
                    ),
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        'Open role',
                        style: TextStyle(
                          fontSize: 12.5,
                          color: Colors.white.withValues(alpha: 0.78),
                        ),
                      ),
                      Text(
                        team.roleNeeded,
                        style: const TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.w800,
                          color: Colors.white,
                        ),
                      ),
                    ],
                  ),
                ),
          const SizedBox(height: 12),
          if (isOwner) ...[
            if (incoming.isEmpty)
              Container(
                width: double.infinity,
                padding:
                    const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(99),
                ),
                child: Text(
                  'You host this team · No pending requests',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: 12.5,
                    fontWeight: FontWeight.w800,
                    color: catColors.accent,
                  ),
                ),
              )
            else ...[
              Text(
                'Incoming requests (${incoming.length})',
                style: const TextStyle(
                  fontSize: 12.5,
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(height: 6),
              ...incoming.map(
                (r) => Container(
                  margin: const EdgeInsets.only(bottom: 6),
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(
                    color: const Color(0xFFF8FAFC),
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: const Color(0xFFE2E8F0)),
                  ),
                  child: Row(
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              r.requesterName,
                              style: const TextStyle(
                                fontWeight: FontWeight.w700,
                                fontSize: 13,
                              ),
                            ),
                            if (r.note.isNotEmpty)
                              Text(
                                r.note,
                                style: const TextStyle(
                                  fontSize: 11.5,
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
                                      .showSnackBar(SnackBar(content: Text(msg)));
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
                                      .showSnackBar(SnackBar(content: Text(msg)));
                                }
                              },
                        style: FilledButton.styleFrom(
                          backgroundColor: const Color(0xFF10B981),
                          padding: const EdgeInsets.symmetric(
                            horizontal: 12,
                            vertical: 6,
                          ),
                        ),
                        child: const Text('Approve'),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ] else if (isJoined)
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
              decoration: BoxDecoration(
                color: const Color(0xFFD1FAE5),
                borderRadius: BorderRadius.circular(10),
              ),
              child: const Text(
                'Joined ✓',
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w700,
                  color: Color(0xFF047857),
                ),
              ),
            )
          else if (isPending)
            Row(
              children: [
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                  decoration: BoxDecoration(
                    color: const Color(0xFFFEE2E2),
                    borderRadius: BorderRadius.circular(10),
                    border: Border.all(color: const Color(0xFFFCA5A5)),
                  ),
                  child: const Text(
                    'Pending',
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w700,
                      color: Color(0xFFDC2626),
                    ),
                  ),
                ),
                const Spacer(),
                TextButton(
                  onPressed: onTapAction,
                  style: TextButton.styleFrom(
                    foregroundColor: const Color(0xFFDC2626),
                  ),
                  child: const Text('Cancel request'),
                ),
              ],
            )
          else
            SizedBox(
              width: double.infinity,
              child: FilledButton(
                onPressed: onTapAction,
                style: FilledButton.styleFrom(
                  backgroundColor: Colors.white,
                  foregroundColor: catColors.accent,
                ),
                child: const Text(
                  'Request to join',
                  style: TextStyle(fontWeight: FontWeight.w800),
                ),
              ),
            ),
        ],
      ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _TeamCategoryIllustration extends StatelessWidget {
  final String category;

  const _TeamCategoryIllustration({required this.category});

  @override
  Widget build(BuildContext context) {
    final key = category.trim().toLowerCase();
    return CustomPaint(
      size: const Size(110, 86),
      painter: _CategoryVectorPainter(key),
    );
  }
}

class _CategoryVectorPainter extends CustomPainter {
  final String categoryKey;

  const _CategoryVectorPainter(this.categoryKey);

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;
    final stroke = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.8
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;

    switch (categoryKey) {
      case 'robotics':
        stroke.color = const Color(0xFF173B73);
        final body = RRect.fromRectAndRadius(
          Rect.fromLTWH(w * 0.24, h * 0.28, w * 0.52, h * 0.54),
          const Radius.circular(12),
        );
        canvas.drawRRect(body, Paint()..color = const Color(0xFFE9FFFB));
        canvas.drawRRect(body, stroke);
        final screen = RRect.fromRectAndRadius(
          Rect.fromLTWH(w * 0.32, h * 0.38, w * 0.36, h * 0.28),
          const Radius.circular(7),
        );
        canvas.drawRRect(screen, Paint()..color = const Color(0xFFB5F7E9));
        canvas.drawCircle(Offset(w * 0.42, h * 0.51), 3.2, Paint()..color = const Color(0xFF244B7A));
        canvas.drawCircle(Offset(w * 0.58, h * 0.51), 3.2, Paint()..color = const Color(0xFF244B7A));
        canvas.drawLine(Offset(w * 0.5, h * 0.28), Offset(w * 0.5, h * 0.14), stroke);
        canvas.drawCircle(Offset(w * 0.5, h * 0.12), 4, Paint()..color = const Color(0xFFA8FFF0));
        break;
      case 'esports':
        stroke.color = const Color(0xFF29256F);
        final pad = RRect.fromRectAndRadius(
          Rect.fromLTWH(w * 0.18, h * 0.30, w * 0.64, h * 0.42),
          const Radius.circular(18),
        );
        canvas.drawRRect(pad, Paint()..color = const Color(0xFFF5EAFF));
        canvas.drawRRect(pad, stroke);
        final dpad = Paint()
          ..color = const Color(0xFF5940B8)
          ..strokeWidth = 4
          ..strokeCap = StrokeCap.round;
        canvas.drawLine(Offset(w * 0.34, h * 0.44), Offset(w * 0.34, h * 0.58), dpad);
        canvas.drawLine(Offset(w * 0.27, h * 0.51), Offset(w * 0.41, h * 0.51), dpad);
        final btn = Paint()..color = const Color(0xFFA65BFF);
        canvas.drawCircle(Offset(w * 0.65, h * 0.45), 3.2, btn);
        canvas.drawCircle(Offset(w * 0.71, h * 0.52), 3.2, btn);
        canvas.drawCircle(Offset(w * 0.65, h * 0.58), 3.2, btn);
        break;
      case 'startup':
        stroke.color = const Color(0xFF803E55);
        final rocket = Path()
          ..moveTo(w * 0.66, h * 0.14)
          ..quadraticBezierTo(w * 0.36, h * 0.28, w * 0.34, h * 0.62)
          ..lineTo(w * 0.56, h * 0.72)
          ..quadraticBezierTo(w * 0.76, h * 0.48, w * 0.66, h * 0.14)
          ..close();
        canvas.drawPath(rocket, Paint()..color = const Color(0xFFFFF0D4));
        canvas.drawPath(rocket, stroke);
        canvas.drawCircle(Offset(w * 0.55, h * 0.42), 5.5, Paint()..color = const Color(0xFFFFB84E));
        canvas.drawCircle(Offset(w * 0.55, h * 0.42), 5.5, stroke);
        final flame = Paint()
          ..color = const Color(0xFFFFE2A8)
          ..strokeWidth = 3.2
          ..strokeCap = StrokeCap.round;
        canvas.drawLine(Offset(w * 0.34, h * 0.68), Offset(w * 0.22, h * 0.82), flame);
        canvas.drawLine(Offset(w * 0.44, h * 0.74), Offset(w * 0.34, h * 0.88), flame);
        break;
      case 'study':
        stroke.color = const Color(0xFF164A54);
        final base = Path()
          ..moveTo(w * 0.30, h * 0.44)
          ..lineTo(w * 0.30, h * 0.66)
          ..quadraticBezierTo(w * 0.50, h * 0.80, w * 0.70, h * 0.66)
          ..lineTo(w * 0.70, h * 0.44)
          ..close();
        canvas.drawPath(base, Paint()..color = const Color(0xFF4DCC83));
        canvas.drawPath(base, stroke);
        final top = Path()
          ..moveTo(w * 0.16, h * 0.39)
          ..lineTo(w * 0.50, h * 0.20)
          ..lineTo(w * 0.84, h * 0.39)
          ..lineTo(w * 0.50, h * 0.58)
          ..close();
        canvas.drawPath(top, Paint()..color = const Color(0xFFE8FFF1));
        canvas.drawPath(top, stroke);
        canvas.drawLine(Offset(w * 0.84, h * 0.39), Offset(w * 0.88, h * 0.62), stroke);
        canvas.drawCircle(Offset(w * 0.88, h * 0.66), 4, Paint()..color = const Color(0xFFA2FFD0));
        break;
      case 'custom':
        stroke.color = const Color(0xFF39336F);
        final pencil = Path()
          ..moveTo(w * 0.28, h * 0.72)
          ..lineTo(w * 0.64, h * 0.24)
          ..lineTo(w * 0.76, h * 0.34)
          ..lineTo(w * 0.40, h * 0.82)
          ..close();
        canvas.drawPath(pencil, Paint()..color = const Color(0xFFEEEAFF));
        canvas.drawPath(pencil, stroke);
        final tip = Path()
          ..moveTo(w * 0.28, h * 0.72)
          ..lineTo(w * 0.40, h * 0.82)
          ..lineTo(w * 0.22, h * 0.86)
          ..close();
        canvas.drawPath(tip, Paint()..color = const Color(0xFFFFDA9B));
        canvas.drawPath(tip, stroke);
        canvas.drawLine(Offset(w * 0.59, h * 0.31), Offset(w * 0.71, h * 0.41), stroke);
        break;
      case 'hackathon':
        stroke.color = const Color(0xFF173D83);
        final screen = RRect.fromRectAndRadius(
          Rect.fromLTWH(w * 0.20, h * 0.16, w * 0.60, h * 0.50),
          const Radius.circular(8),
        );
        canvas.drawRRect(screen, Paint()..color = const Color(0xFFEAFBFF));
        canvas.drawRRect(screen, stroke);
        final tp = TextPainter(
          text: const TextSpan(
            text: '</>',
            style: TextStyle(
              color: Color(0xFF286EC4),
              fontSize: 18,
              fontWeight: FontWeight.w800,
            ),
          ),
          textDirection: TextDirection.ltr,
        )..layout();
        tp.paint(canvas, Offset(w * 0.50 - tp.width / 2, h * 0.41 - tp.height / 2));
        final base = Path()
          ..moveTo(w * 0.16, h * 0.68)
          ..lineTo(w * 0.84, h * 0.68)
          ..lineTo(w * 0.92, h * 0.82)
          ..lineTo(w * 0.08, h * 0.82)
          ..close();
        canvas.drawPath(base, Paint()..color = const Color(0xFFC8F4FA));
        canvas.drawPath(base, stroke);
        break;
      default: // design
        stroke.color = const Color(0xFF4A287E);
        final board = RRect.fromRectAndRadius(
          Rect.fromLTWH(w * 0.22, h * 0.22, w * 0.56, h * 0.52),
          const Radius.circular(10),
        );
        canvas.drawRRect(board, Paint()..color = const Color(0xFFF8EAFF));
        canvas.drawRRect(board, stroke);
        canvas.drawCircle(Offset(w * 0.42, h * 0.48), 7, Paint()..color = const Color(0xFFF5A9E8));
        final tri = Path()
          ..moveTo(w * 0.58, h * 0.38)
          ..lineTo(w * 0.66, h * 0.56)
          ..lineTo(w * 0.50, h * 0.56)
          ..close();
        canvas.drawPath(tri, Paint()..color = const Color(0xFFFFC66F));
        break;
    }
  }

  @override
  bool shouldRepaint(covariant _CategoryVectorPainter oldDelegate) =>
      oldDelegate.categoryKey != categoryKey;
}

class _CreateTeamPage extends StatefulWidget {
  final YuniStore store;

  const _CreateTeamPage({required this.store});

  @override
  State<_CreateTeamPage> createState() => _CreateTeamPageState();
}

class _CreateTeamPageState extends State<_CreateTeamPage> {
  final _formKey = GlobalKey<FormState>();
  final _nameCtrl = TextEditingController();
  final _roleCtrl = TextEditingController();
  late final TextEditingController _campusCtrl;
  final _summaryCtrl = TextEditingController();
  final _customCategoryCtrl = TextEditingController();
  String _category = 'Hackathon';
  String? _logoUrl;
  int _maxMembers = 4;
  bool _submitting = false;
  bool _triedSubmit = false;
  String? _submitError;

  @override
  void initState() {
    super.initState();
    _campusCtrl = TextEditingController(text: widget.store.selectedRole);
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

  @override
  Widget build(BuildContext context) {
    return YuniArtPageScaffold(
      scene: YuniArtScene.createTeam,
      title: 'Create a new team',
      subtitle: 'Recruit builders & teammates across campuses.',
      child: Form(
        key: _formKey,
        autovalidateMode: _triedSubmit
            ? AutovalidateMode.onUserInteraction
            : AutovalidateMode.disabled,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            if (_submitError != null) ...[
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                decoration: BoxDecoration(
                  color: const Color(0xFFFEE2E2),
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: const Color(0xFFFCA5A5)),
                ),
                child: Row(
                  children: [
                    const Icon(
                      Icons.error_outline_rounded,
                      size: 18,
                      color: Color(0xFFDC2626),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        _submitError!,
                        style: const TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                          color: Color(0xFFB91C1C),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 14),
            ],
            const Text(
              'Team logo (optional — default emblem used if empty)',
              style: TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: Color(0xFF475569)),
            ),
            const SizedBox(height: 6),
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
              items: const [
                'Hackathon',
                'Esports',
                'Robotics',
                'Startup',
                'Design',
                'Study',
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
              _buildField(
                _customCategoryCtrl,
                'Custom category *',
                'e.g. AI Research, Photography, Football',
                validator: (v) {
                  if (_category == 'Custom' &&
                      (v == null || v.trim().isEmpty)) {
                    return 'Please enter your custom category';
                  }
                  return null;
                },
              ),
            ],
            const SizedBox(height: 12),
            _buildField(
              _nameCtrl,
              'Team name *',
              'e.g. Rover Squad',
              validator: (v) {
                if (v == null || v.trim().isEmpty) {
                  return 'Please enter a team name';
                }
                if (v.trim().length < 2) {
                  return 'Team name must be at least 2 characters';
                }
                return null;
              },
            ),
            const SizedBox(height: 12),
            _buildField(
              _roleCtrl,
              'Role needed *',
              'e.g. Flutter / Hardware',
              validator: (v) => (v == null || v.trim().isEmpty)
                  ? 'Please specify the role you need'
                  : null,
            ),
            const SizedBox(height: 12),
            _buildField(
              _campusCtrl,
              'Campus *',
              'e.g. MIIT + UCSY',
              validator: (v) => (v == null || v.trim().isEmpty)
                  ? 'Please enter your campus'
                  : null,
            ),
            const SizedBox(height: 12),
            _buildField(
              _summaryCtrl,
              'Project summary',
              'What are you building together?',
              maxLines: 3,
            ),
            const SizedBox(height: 14),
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
                    items: [2, 3, 4, 5, 6]
                        .map((n) => DropdownMenuItem(
                              value: n,
                              child: Text('$n members'),
                            ))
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
              onPressed: _submitting ? null : _submit,
              style: FilledButton.styleFrom(
                backgroundColor: const Color(0xFF4F46E5),
                minimumSize: const Size.fromHeight(48),
              ),
              child: _submitting
                  ? const SizedBox(
                      width: 18,
                      height: 18,
                      child: CircularProgressIndicator(
                        strokeWidth: 2,
                        color: Colors.white,
                      ),
                    )
                  : const Text('Publish team'),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _submit() async {
    setState(() {
      _triedSubmit = true;
      _submitError = null;
    });
    if (!(_formKey.currentState?.validate() ?? false)) {
      setState(() {
        _submitError = 'Please fill in the required fields highlighted in red.';
      });
      return;
    }
    setState(() => _submitting = true);
    final resolvedCategory = _category == 'Custom'
        ? _customCategoryCtrl.text.trim()
        : _category;
    final msg = await widget.store.createTeam(
      teamName: _nameCtrl.text,
      roleNeeded: _roleCtrl.text,
      campusLabel: _campusCtrl.text,
      summary: _summaryCtrl.text.trim().isEmpty
          ? 'Looking for collaborators to build together.'
          : _summaryCtrl.text,
      category: resolvedCategory,
      logoUrl: _logoUrl,
      maxMembers: _maxMembers,
    );
    if (!mounted) return;
    if (!msg.toLowerCase().contains('created')) {
      setState(() {
        _submitting = false;
        _submitError = msg;
      });
      return;
    }
    Navigator.of(context).pop();
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(msg)));
  }

  Widget _buildField(
    TextEditingController ctrl,
    String label,
    String hint, {
    int maxLines = 1,
    String? Function(String?)? validator,
  }) {
    return TextFormField(
      controller: ctrl,
      maxLines: maxLines,
      validator: validator,
      decoration: InputDecoration(
        labelText: label,
        hintText: hint,
        filled: true,
        fillColor: Colors.white,
        contentPadding:
            const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
        errorStyle: const TextStyle(
          fontSize: 11.5,
          fontWeight: FontWeight.w600,
          color: Color(0xFFDC2626),
        ),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: Color(0xFFE2E8F0)),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: Color(0xFFE2E8F0)),
        ),
        errorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: Color(0xFFEF4444), width: 1.4),
        ),
        focusedErrorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: Color(0xFFDC2626), width: 1.8),
        ),
      ),
    );
  }
}
