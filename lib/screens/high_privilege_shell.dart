import 'package:flutter/material.dart';

import '../models/yuni_models.dart';
import '../state/yuni_store.dart';
import '../widgets/gear_photo_picker.dart';
import '../widgets/yuni_art_backdrop.dart';
import '../widgets/yuni_avatar.dart';
import '../widgets/yuni_logo.dart';
import 'events_screen.dart';
import 'team_detail_page.dart';

/// Dedicated High Privilege Admin Command Center — visually and structurally
/// distinct from the Student UI, with Overview, Events (Approve/Delete),
/// Hardware Inventory, and Bookings/Orders tabs.
class HighPrivilegeShell extends StatefulWidget {
  final YuniStore store;

  const HighPrivilegeShell({super.key, required this.store});

  @override
  State<HighPrivilegeShell> createState() => _HighPrivilegeShellState();
}

class _HighPrivilegeShellState extends State<HighPrivilegeShell> {
  int _tabIndex = 0;

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: widget.store,
      builder: (context, _) {
        final store = widget.store;
        return Scaffold(
          backgroundColor: const Color(0xFFF1F5F9),
          appBar: AppBar(
            backgroundColor: const Color(0xFF0F172A),
            foregroundColor: Colors.white,
            elevation: 0,
            titleSpacing: 16,
            title: Row(
              children: [
                const YuniLogo(size: 26),
                const SizedBox(width: 8),
                const Text(
                  'yuni',
                  style: TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.w800,
                    color: Colors.white,
                    letterSpacing: -0.6,
                  ),
                ),
                const SizedBox(width: 8),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 8,
                    vertical: 3,
                  ),
                  decoration: BoxDecoration(
                    color: const Color(0xFF4F46E5),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: const Text(
                    'HIGH PRIVILEGE',
                    style: TextStyle(
                      fontSize: 9.5,
                      fontWeight: FontWeight.w800,
                      letterSpacing: 0.6,
                      color: Colors.white,
                    ),
                  ),
                ),
              ],
            ),
            actions: [
              IconButton(
                tooltip: 'Refresh all',
                icon: const Icon(Icons.refresh_rounded, size: 20),
                onPressed: () {
                  store.fetchEvents();
                  store.fetchGear();
                  store.fetchTeams();
                  store.fetchSocialData();
                },
              ),
              IconButton(
                tooltip: 'Sign out',
                icon: const Icon(Icons.logout_rounded, size: 20),
                onPressed: store.logout,
              ),
            ],
          ),
          body: IndexedStack(
            index: _tabIndex,
            children: [
              _OverviewTab(
                store: store,
                onJumpTab: (i) => setState(() => _tabIndex = i),
                onAddHardware: () => _openAddHardware(context),
              ),
              _AdminEventsTab(store: store),
              _AdminInventoryTab(
                store: store,
                onAddHardware: () => _openAddHardware(context),
              ),
              _AdminBookingsTab(store: store),
              _AdminUsersTab(store: store),
            ],
          ),
          bottomNavigationBar: SafeArea(
            top: false,
            child: Padding(
              padding: const EdgeInsets.fromLTRB(12, 0, 12, 10),
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 6),
                decoration: BoxDecoration(
                  color: const Color(0xFF0F172A),
                  borderRadius: BorderRadius.circular(22),
                  boxShadow: [
                    BoxShadow(
                      color: const Color(0xFF0F172A).withValues(alpha: 0.25),
                      blurRadius: 20,
                      offset: const Offset(0, 8),
                    ),
                  ],
                ),
                child: Row(
                  children: [
                    _navItem(0, 'Overview', Icons.dashboard_rounded),
                    _navItem(
                      1,
                      'Events',
                      Icons.event_note_rounded,
                      badge: store.pendingEvents.length,
                    ),
                    _navItem(2, 'Inventory', Icons.memory_rounded),
                    _navItem(
                      3,
                      'Bookings',
                      Icons.assignment_turned_in_rounded,
                      badge: store.ownerBookings
                          .where((b) => b.status == 'pending')
                          .length,
                    ),
                    _navItem(4, 'Users', Icons.people_alt_rounded),
                  ],
                ),
              ),
            ),
          ),
        );
      },
    );
  }

  Widget _navItem(int idx, String label, IconData icon, {int badge = 0}) {
    final active = _tabIndex == idx;
    return Expanded(
      child: InkWell(
        onTap: () => setState(() => _tabIndex = idx),
        borderRadius: BorderRadius.circular(16),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 160),
          padding: const EdgeInsets.symmetric(vertical: 7),
          decoration: BoxDecoration(
            color: active ? const Color(0xFF4F46E5) : Colors.transparent,
            borderRadius: BorderRadius.circular(16),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Stack(
                clipBehavior: Clip.none,
                children: [
                  Icon(
                    icon,
                    size: 20,
                    color: active ? Colors.white : const Color(0xFF94A3B8),
                  ),
                  if (badge > 0)
                    Positioned(
                      right: -8,
                      top: -4,
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 5,
                          vertical: 1,
                        ),
                        decoration: BoxDecoration(
                          color: const Color(0xFFEF4444),
                          borderRadius: BorderRadius.circular(99),
                        ),
                        child: Text(
                          '$badge',
                          style: const TextStyle(
                            fontSize: 9,
                            fontWeight: FontWeight.w800,
                            color: Colors.white,
                          ),
                        ),
                      ),
                    ),
                ],
              ),
              const SizedBox(height: 2),
              Text(
                label,
                style: TextStyle(
                  fontSize: 10.5,
                  fontWeight: active ? FontWeight.w700 : FontWeight.w500,
                  color: active ? Colors.white : const Color(0xFF94A3B8),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Future<void> _openAddHardware(BuildContext context) async {
    final msg = await Navigator.of(context).push<String>(
      MaterialPageRoute<String>(
        builder: (_) => _AdminAddGearPage(store: widget.store),
      ),
    );
    if (msg != null && context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(msg)));
    }
  }
}

class _OverviewTab extends StatelessWidget {
  final YuniStore store;
  final ValueChanged<int> onJumpTab;
  final VoidCallback onAddHardware;

  const _OverviewTab({
    required this.store,
    required this.onJumpTab,
    required this.onAddHardware,
  });

  @override
  Widget build(BuildContext context) {
    final pendingEvents = store.pendingEvents.length;
    final pendingBookings =
        store.ownerBookings.where((b) => b.status == 'pending').length;
    final activeRentals =
        store.ownerBookings.where((b) => b.status == 'confirmed').length;
    final totalStock = store.gear.fold<int>(0, (s, g) => s + g.stockQty);

    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 90),
      children: [
        Container(
          padding: const EdgeInsets.all(18),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(20),
            gradient: const LinearGradient(
              colors: [Color(0xFF0F172A), Color(0xFF1E1B4B), Color(0xFF312E81)],
            ),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'Operations Command',
                style: TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.w800,
                  color: Colors.white,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                'Approve student events, manage hardware stock, and confirm rental bookings.',
                style: TextStyle(
                  fontSize: 12.5,
                  color: Colors.white.withValues(alpha: 0.78),
                ),
              ),
              const SizedBox(height: 14),
              FilledButton.icon(
                onPressed: onAddHardware,
                icon: const Icon(Icons.add_rounded, size: 18),
                label: const Text('Add hardware gadget'),
                style: FilledButton.styleFrom(
                  backgroundColor: const Color(0xFF4F46E5),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 14),
        GridView.count(
          crossAxisCount: 2,
          padding: EdgeInsets.zero,
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          mainAxisSpacing: 10,
          crossAxisSpacing: 10,
          childAspectRatio: 1.45,
          children: [
            _kpiCard(
              'Pending Events',
              '$pendingEvents',
              const Color(0xFFDC2626),
              const Color(0xFFFEE2E2),
              () => onJumpTab(1),
            ),
            _kpiCard(
              'Pending Bookings',
              '$pendingBookings',
              const Color(0xFFB45309),
              const Color(0xFFFEF3C7),
              () => onJumpTab(3),
            ),
            _kpiCard(
              'Active Rentals',
              '$activeRentals',
              const Color(0xFF4F46E5),
              const Color(0xFFEEF2FF),
              () => onJumpTab(3),
            ),
            _kpiCard(
              'Total Gear Stock',
              '$totalStock',
              const Color(0xFF047857),
              const Color(0xFFD1FAE5),
              () => onJumpTab(2),
            ),
          ],
        ),
      ],
    );
  }

  Widget _kpiCard(
    String label,
    String value,
    Color fg,
    Color bg,
    VoidCallback onTap,
  ) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(16),
      child: Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: const Color(0xFFE2E8F0)),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
              decoration: BoxDecoration(
                color: bg,
                borderRadius: BorderRadius.circular(8),
              ),
              child: Text(
                label,
                style: TextStyle(
                  fontSize: 10.5,
                  fontWeight: FontWeight.w700,
                  color: fg,
                ),
              ),
            ),
            Text(
              value,
              style: const TextStyle(
                fontSize: 28,
                fontWeight: FontWeight.w800,
                color: Color(0xFF0F172A),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _AdminEventsTab extends StatefulWidget {
  final YuniStore store;

  const _AdminEventsTab({required this.store});

  @override
  State<_AdminEventsTab> createState() => _AdminEventsTabState();
}

class _AdminEventsTabState extends State<_AdminEventsTab> {
  String _filter = 'Pending';

  @override
  Widget build(BuildContext context) {
    final all = widget.store.allEvents;
    final list = all.where((e) {
      if (_filter == 'Pending') return e.status == 'pending';
      if (_filter == 'Approved') return e.status == 'approved';
      return true;
    }).toList();

    return RefreshIndicator(
      onRefresh: widget.store.fetchEvents,
      child: ListView(
        padding: const EdgeInsets.fromLTRB(16, 14, 16, 90),
        children: [
          Row(
            children: [
              ...['Pending', 'Approved', 'All'].map((f) {
                return Padding(
                  padding: const EdgeInsets.only(right: 6),
                  child: ChoiceChip(
                    label: Text(f),
                    selected: _filter == f,
                    onSelected: (_) => setState(() => _filter = f),
                  ),
                );
              }),
              const Spacer(),
              FilledButton.icon(
                onPressed: () async {
                  final msg = await Navigator.of(context).push<String>(
                    MaterialPageRoute<String>(
                      builder: (_) => RequestEventPage(
                        store: widget.store,
                        isBillboard: true,
                      ),
                    ),
                  );
                  if (msg != null && context.mounted) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(content: Text(msg)),
                    );
                  }
                },
                style: FilledButton.styleFrom(
                  backgroundColor: const Color(0xFF4F46E5),
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 10,
                  ),
                ),
                icon: const Icon(Icons.campaign_rounded, size: 17),
                label: const Text(
                  'Billboard',
                  style: TextStyle(fontSize: 12.5, fontWeight: FontWeight.w800),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          if (list.isEmpty)
            Container(
              padding: const EdgeInsets.all(24),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: const Color(0xFFE2E8F0)),
              ),
              child: Center(
                child: Text(
                  'No $_filter events right now.',
                  style: const TextStyle(color: Color(0xFF64748B)),
                ),
              ),
            )
          else
            ...list.map(
              (e) => Container(
                margin: const EdgeInsets.only(bottom: 12),
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(
                    color: e.status == 'pending'
                        ? const Color(0xFFFCA5A5)
                        : const Color(0xFFE2E8F0),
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
                            color: e.status == 'approved'
                                ? const Color(0xFFD1FAE5)
                                : const Color(0xFFFEE2E2),
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: Text(
                            '${e.type} · ${e.status}'.toUpperCase(),
                            style: TextStyle(
                              fontSize: 10,
                              fontWeight: FontWeight.w800,
                              color: e.status == 'approved'
                                  ? const Color(0xFF047857)
                                  : const Color(0xFFDC2626),
                            ),
                          ),
                        ),
                        const Spacer(),
                        if (e.status == 'approved') ...[
                          ActionChip(
                            avatar: Icon(
                              e.isBillboard
                                  ? Icons.campaign_rounded
                                  : Icons.campaign_outlined,
                              size: 15,
                              color: e.isBillboard
                                  ? const Color(0xFF4F46E5)
                                  : const Color(0xFF64748B),
                            ),
                            label: Text(
                              e.isBillboard ? 'On Billboard' : 'Pin Billboard',
                              style: TextStyle(
                                fontSize: 10.5,
                                fontWeight: FontWeight.w700,
                                color: e.isBillboard
                                    ? const Color(0xFF4F46E5)
                                    : const Color(0xFF475569),
                              ),
                            ),
                            backgroundColor: e.isBillboard
                                ? const Color(0xFFEEF2FF)
                                : const Color(0xFFF8FAFC),
                            side: BorderSide(
                              color: e.isBillboard
                                  ? const Color(0xFFC7D2FE)
                                  : const Color(0xFFE2E8F0),
                            ),
                            onPressed: () async {
                              final msg = await widget.store
                                  .toggleEventBillboard(e.id, !e.isBillboard);
                              if (context.mounted) {
                                ScaffoldMessenger.of(context).showSnackBar(
                                  SnackBar(content: Text(msg)),
                                );
                              }
                            },
                          ),
                          const SizedBox(width: 8),
                        ],
                        IconButton(
                          tooltip: 'Delete event',
                          padding: EdgeInsets.zero,
                          constraints: const BoxConstraints(),
                          icon: const Icon(
                            Icons.delete_outline_rounded,
                            size: 20,
                            color: Color(0xFFDC2626),
                          ),
                          onPressed: () => _confirmDeleteEvent(context, e),
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    Text(
                      e.title,
                      style: const TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    Text(
                      '${e.date} · ${e.place} · By ${e.requesterName}',
                      style: const TextStyle(
                        fontSize: 12,
                        color: Color(0xFF64748B),
                      ),
                    ),
                    if (e.detail.isNotEmpty) ...[
                      const SizedBox(height: 6),
                      Text(e.detail),
                    ],
                    if (e.status == 'approved') ...[
                      const SizedBox(height: 10),
                      Align(
                        alignment: Alignment.centerRight,
                        child: OutlinedButton.icon(
                          onPressed: () => _openEventRegistrationsSheet(context, e),
                          icon: const Icon(Icons.emoji_events_outlined, size: 16),
                          label: const Text(
                            'Participants & Award PTS',
                            style: TextStyle(fontSize: 12, fontWeight: FontWeight.w700),
                          ),
                        ),
                      ),
                    ],
                    if (e.status == 'pending') ...[
                      const SizedBox(height: 12),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.end,
                        children: [
                          TextButton(
                            onPressed: () async {
                              final msg = await widget.store
                                  .reviewEventRequest(e.id, approve: false);
                              if (context.mounted) {
                                ScaffoldMessenger.of(context)
                                    .showSnackBar(SnackBar(content: Text(msg)));
                              }
                            },
                            style: TextButton.styleFrom(
                              foregroundColor: const Color(0xFFDC2626),
                            ),
                            child: const Text('Reject'),
                          ),
                          const SizedBox(width: 8),
                          FilledButton(
                            onPressed: () async {
                              final msg = await widget.store
                                  .reviewEventRequest(e.id, approve: true);
                              if (context.mounted) {
                                ScaffoldMessenger.of(context)
                                    .showSnackBar(SnackBar(content: Text(msg)));
                              }
                            },
                            style: FilledButton.styleFrom(
                              backgroundColor: const Color(0xFF10B981),
                            ),
                            child: const Text('Approve & Publish'),
                          ),
                        ],
                      ),
                    ],
                  ],
                ),
              ),
            ),
        ],
      ),
    );
  }

  void _openEventRegistrationsSheet(BuildContext context, CampusEvent e) {
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(22)),
      ),
      builder: (ctx) => FutureBuilder<List<EventRegistration>>(
        future: widget.store.fetchEventRegistrations(e.id),
        builder: (ctx, snap) {
          final regs = snap.data ?? widget.store.registrationsFor(e.id);
          return SafeArea(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(16, 16, 16, 24),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    '${e.title} · Registrations',
                    style: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    'Mode: ${e.participationMode.toUpperCase()} · ${regs.length} registered',
                    style: const TextStyle(fontSize: 12, color: Color(0xFF64748B)),
                  ),
                  const SizedBox(height: 12),
                  if (snap.connectionState == ConnectionState.waiting && regs.isEmpty)
                    const Padding(
                      padding: EdgeInsets.symmetric(vertical: 20),
                      child: Center(child: CircularProgressIndicator(strokeWidth: 2)),
                    )
                  else if (regs.isEmpty)
                    const Padding(
                      padding: EdgeInsets.symmetric(vertical: 16),
                      child: Text(
                        'No participants registered yet.',
                        style: TextStyle(color: Color(0xFF64748B)),
                      ),
                    )
                  else
                    ConstrainedBox(
                      constraints: const BoxConstraints(maxHeight: 340),
                      child: ListView.separated(
                        shrinkWrap: true,
                        itemCount: regs.length,
                        separatorBuilder: (_, _) => const Divider(height: 12),
                        itemBuilder: (_, i) {
                          final r = regs[i];
                          final title = r.teamName?.isNotEmpty == true
                              ? r.teamName!
                              : (r.studentUsername.isNotEmpty
                                  ? '@${r.studentUsername}'
                                  : r.studentName);
                          return Row(
                            children: [
                              CircleAvatar(
                                radius: 15,
                                backgroundColor: const Color(0xFFEEF2FF),
                                child: Text(
                                  '#${i + 1}',
                                  style: const TextStyle(
                                    fontSize: 11,
                                    fontWeight: FontWeight.w800,
                                    color: Color(0xFF4F46E5),
                                  ),
                                ),
                              ),
                              const SizedBox(width: 10),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      title,
                                      style: const TextStyle(
                                        fontWeight: FontWeight.w700,
                                        fontSize: 13.5,
                                      ),
                                    ),
                                    Text(
                                      'Ticket: ${r.ticketCode}',
                                      style: const TextStyle(
                                        fontSize: 11.5,
                                        color: Color(0xFF64748B),
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              FilledButton(
                                onPressed: () async {
                                  final msg = await widget.store
                                      .adminAdjustUserPoints(r.studentId, 100);
                                  if (context.mounted) {
                                    ScaffoldMessenger.of(context).showSnackBar(
                                      SnackBar(content: Text('$title: $msg')),
                                    );
                                  }
                                },
                                style: FilledButton.styleFrom(
                                  backgroundColor: const Color(0xFF10B981),
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 10,
                                    vertical: 6,
                                  ),
                                ),
                                child: const Text(
                                  '+100 PTS',
                                  style: TextStyle(fontSize: 11.5, fontWeight: FontWeight.w800),
                                ),
                              ),
                            ],
                          );
                        },
                      ),
                    ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }

  void _confirmDeleteEvent(BuildContext context, CampusEvent e) {
    showDialog<void>(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: Colors.white,
        title: const Text('Delete event?'),
        content: Text('Remove "${e.title}" permanently?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () async {
              Navigator.pop(ctx);
              final msg = await widget.store.deleteEvent(e.id);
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
}

class _AdminInventoryTab extends StatelessWidget {
  final YuniStore store;
  final VoidCallback onAddHardware;

  const _AdminInventoryTab({
    required this.store,
    required this.onAddHardware,
  });

  @override
  Widget build(BuildContext context) {
    final items = store.gear;
    return RefreshIndicator(
      onRefresh: store.fetchGear,
      child: ListView(
        padding: const EdgeInsets.fromLTRB(16, 14, 16, 90),
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'Hardware (${items.length})',
                style: Theme.of(context).textTheme.titleMedium,
              ),
              OutlinedButton.icon(
                onPressed: onAddHardware,
                icon: const Icon(Icons.add_rounded, size: 18),
                label: const Text('Add hardware'),
                style: OutlinedButton.styleFrom(
                  backgroundColor: Colors.white,
                  foregroundColor: const Color(0xFF0F172A),
                  side: const BorderSide(color: Color(0xFFCBD5E1)),
                  shape: const StadiumBorder(),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          if (items.isEmpty)
            Container(
              padding: const EdgeInsets.all(24),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: const Color(0xFFE2E8F0)),
              ),
              child: const Center(
                child: Text(
                  'No hardware listed yet.',
                  style: TextStyle(color: Color(0xFF64748B)),
                ),
              ),
            )
          else
            ...items.map(
              (g) => Container(
                margin: const EdgeInsets.only(bottom: 10),
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: const Color(0xFFE2E8F0)),
                ),
                child: Row(
                  children: [
                    ClipRRect(
                      borderRadius: BorderRadius.circular(10),
                      child: Container(
                        width: 48,
                        height: 48,
                        color: const Color(0xFFF1F5F9),
                        child: g.imageUrl != null && g.imageUrl!.isNotEmpty
                            ? Image.network(
                                g.imageUrl!,
                                fit: BoxFit.cover,
                                errorBuilder: (_, _, _) => const Icon(
                                  Icons.memory_rounded,
                                  color: Color(0xFF64748B),
                                ),
                              )
                            : const Icon(
                                Icons.memory_rounded,
                                color: Color(0xFF64748B),
                              ),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            g.name,
                            style: const TextStyle(
                              fontWeight: FontWeight.w800,
                              fontSize: 14,
                            ),
                          ),
                          Text(
                            '${g.pickupPlace} · Stock: ${g.stockQty}',
                            style: const TextStyle(
                              fontSize: 12,
                              color: Color(0xFF64748B),
                            ),
                          ),
                        ],
                      ),
                    ),
                    IconButton(
                      icon: const Icon(Icons.remove_circle_outline),
                      onPressed: g.stockQty > 0
                          ? () => store.updateGearStock(g.id, g.stockQty - 1)
                          : null,
                    ),
                    Text(
                      '${g.stockQty}',
                      style: const TextStyle(fontWeight: FontWeight.w800),
                    ),
                    IconButton(
                      icon: const Icon(Icons.add_circle_outline),
                      onPressed: () =>
                          store.updateGearStock(g.id, g.stockQty + 1),
                    ),
                    IconButton(
                      tooltip: 'Edit hardware',
                      icon: const Icon(
                        Icons.edit_outlined,
                        color: Color(0xFF4F46E5),
                      ),
                      onPressed: () async {
                        final msg = await Navigator.of(context).push<String>(
                          MaterialPageRoute<String>(
                            builder: (_) => _AdminAddGearPage(
                              store: store,
                              editing: g,
                            ),
                          ),
                        );
                        if (msg != null && context.mounted) {
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(content: Text(msg)),
                          );
                        }
                      },
                    ),
                    IconButton(
                      icon: const Icon(
                        Icons.delete_outline_rounded,
                        color: Color(0xFFDC2626),
                      ),
                      onPressed: () => store.deleteGearListing(g.id),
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

class _AdminBookingsTab extends StatelessWidget {
  final YuniStore store;

  const _AdminBookingsTab({required this.store});

  @override
  Widget build(BuildContext context) {
    final bookings = store.ownerBookings;
    final orders = store.ownerOrders;
    return RefreshIndicator(
      onRefresh: store.fetchGear,
      child: ListView(
        padding: const EdgeInsets.fromLTRB(16, 14, 16, 90),
        children: [
          Text(
            'Rental Bookings (${bookings.length})',
            style: Theme.of(context).textTheme.titleMedium,
          ),
          const SizedBox(height: 8),
          if (bookings.isEmpty)
            const Text(
              'No rental bookings yet.',
              style: TextStyle(color: Color(0xFF64748B)),
            )
          else
            ...bookings.map(
              (b) => Container(
                margin: const EdgeInsets.only(bottom: 10),
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: const Color(0xFFE2E8F0)),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: Text(
                            '${b.gearName} · ${b.studentName}',
                            style: const TextStyle(
                              fontWeight: FontWeight.w800,
                              fontSize: 14,
                            ),
                          ),
                        ),
                        if (b.status != 'confirmed')
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 8,
                              vertical: 3,
                            ),
                            decoration: BoxDecoration(
                              color: b.status == 'pending'
                                  ? const Color(0xFFFEF3C7)
                                  : const Color(0xFFF1F5F9),
                              borderRadius: BorderRadius.circular(8),
                            ),
                            child: Text(
                              b.status == 'pending'
                                  ? 'PENDING'
                                  : b.status.toUpperCase(),
                              style: TextStyle(
                                fontSize: 10,
                                fontWeight: FontWeight.w800,
                                color: b.status == 'pending'
                                    ? const Color(0xFFB45309)
                                    : const Color(0xFF475569),
                              ),
                            ),
                          ),
                      ],
                    ),
                    const SizedBox(height: 4),
                    Text(
                      '${b.days}d · ${b.paymentMethod == 'points' ? '${b.totalPoints} pts' : '${b.totalMmk} MMK'}',
                      style: const TextStyle(
                        fontSize: 12,
                        color: Color(0xFF64748B),
                      ),
                    ),
                    if (b.status == 'pending') ...[
                      const SizedBox(height: 10),
                      Row(
                        children: [
                          Expanded(
                            child: OutlinedButton(
                              onPressed: () =>
                                  store.setBookingStatus(b.id, 'cancelled'),
                              style: OutlinedButton.styleFrom(
                                foregroundColor: const Color(0xFFDC2626),
                                side: const BorderSide(
                                  color: Color(0xFFFCA5A5),
                                ),
                              ),
                              child: const Text('Decline'),
                            ),
                          ),
                          const SizedBox(width: 8),
                          Expanded(
                            child: FilledButton(
                              onPressed: () =>
                                  store.setBookingStatus(b.id, 'confirmed'),
                              style: FilledButton.styleFrom(
                                backgroundColor: const Color(0xFF4F46E5),
                              ),
                              child: const Text('Confirm'),
                            ),
                          ),
                        ],
                      ),
                    ] else if (b.status == 'confirmed') ...[
                      const SizedBox(height: 10),
                      FilledButton(
                        onPressed: () =>
                            store.setBookingStatus(b.id, 'returned'),
                        style: FilledButton.styleFrom(
                          backgroundColor: const Color(0xFF10B981),
                        ),
                        child: const Text('Mark Returned'),
                      ),
                    ],
                  ],
                ),
              ),
            ),
          const SizedBox(height: 16),
          Text(
            'Purchase Orders (${orders.length})',
            style: Theme.of(context).textTheme.titleMedium,
          ),
          const SizedBox(height: 8),
          if (orders.isEmpty)
            const Text(
              'No outright purchases yet.',
              style: TextStyle(color: Color(0xFF64748B)),
            )
          else
            ...orders.map(
              (o) => Container(
                margin: const EdgeInsets.only(bottom: 8),
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(color: const Color(0xFFE2E8F0)),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Expanded(
                          child: Text(
                            '${o.gearName} ×${o.qty} · ${o.buyerName}',
                            style: const TextStyle(fontWeight: FontWeight.w700),
                          ),
                        ),
                        Text(
                          o.paymentMethod == 'points'
                              ? '${o.totalPoints} PTS'
                              : '${o.totalMmk} MMK',
                          style: const TextStyle(
                            fontWeight: FontWeight.w800,
                            color: Color(0xFF047857),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 4),
                    Text(
                      'Status: ${o.status.toUpperCase()}',
                      style: const TextStyle(
                        fontSize: 11.5,
                        color: Color(0xFF64748B),
                      ),
                    ),
                    if (o.status == 'pending') ...[
                      const SizedBox(height: 10),
                      Row(
                        children: [
                          Expanded(
                            child: OutlinedButton(
                              onPressed: () async {
                                final msg = await store.setOrderStatus(
                                  o.id,
                                  'cancelled',
                                );
                                if (context.mounted) {
                                  ScaffoldMessenger.of(context).showSnackBar(
                                    SnackBar(content: Text(msg)),
                                  );
                                }
                              },
                              child: const Text('Decline'),
                            ),
                          ),
                          const SizedBox(width: 8),
                          Expanded(
                            child: FilledButton(
                              onPressed: () async {
                                final msg = await store.setOrderStatus(
                                  o.id,
                                  'confirmed',
                                );
                                if (context.mounted) {
                                  ScaffoldMessenger.of(context).showSnackBar(
                                    SnackBar(content: Text(msg)),
                                  );
                                }
                              },
                              style: FilledButton.styleFrom(
                                backgroundColor: const Color(0xFF4F46E5),
                              ),
                              child: const Text('Confirm'),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ],
                ),
              ),
            ),
        ],
      ),
    );
  }
}

class _AdminAddGearPage extends StatefulWidget {
  final YuniStore store;
  final GearItem? editing;

  const _AdminAddGearPage({required this.store, this.editing});

  @override
  State<_AdminAddGearPage> createState() => _AdminAddGearPageState();
}

class _AdminAddGearPageState extends State<_AdminAddGearPage> {
  final _formKey = GlobalKey<FormState>();
  final _nameCtrl = TextEditingController();
  final _placeCtrl = TextEditingController(text: 'MIIT Engineering Lab');
  final _descCtrl = TextEditingController();
  final _stockCtrl = TextEditingController(text: '3');
  final _rentPtsCtrl = TextEditingController(text: '20');
  final _rentMmkCtrl = TextEditingController(text: '1500');
  final _buyMmkCtrl = TextEditingController(text: '25000');
  final _buyPtsCtrl = TextEditingController(text: '250');
  bool _isForRent = true;
  bool _isForBuy = false;
  String? _imageUrl;
  bool _busy = false;
  bool _tried = false;
  String? _err;

  @override
  void initState() {
    super.initState();
    final e = widget.editing;
    if (e != null) {
      _nameCtrl.text = e.name;
      _placeCtrl.text = e.pickupPlace;
      _descCtrl.text = e.description;
      _stockCtrl.text = '${e.stockQty}';
      _rentPtsCtrl.text = '${e.rentPointsPerDay}';
      _rentMmkCtrl.text = '${e.rentMmkPerDay}';
      _buyMmkCtrl.text = '${e.buyPriceMmk}';
      _buyPtsCtrl.text = '${e.buyPoints}';
      _isForRent = e.isForRent;
      _isForBuy = e.isForBuy;
      _imageUrl = e.imageUrl;
    }
  }

  @override
  void dispose() {
    _nameCtrl.dispose();
    _placeCtrl.dispose();
    _descCtrl.dispose();
    _stockCtrl.dispose();
    _rentPtsCtrl.dispose();
    _rentMmkCtrl.dispose();
    _buyMmkCtrl.dispose();
    _buyPtsCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return YuniArtPageScaffold(
      scene: YuniArtScene.addHardware,
      title: 'Add Hardware',
      subtitle: 'Upload photo, stock & rent/buy pricing',
      child: Form(
        key: _formKey,
        autovalidateMode:
            _tried ? AutovalidateMode.onUserInteraction : AutovalidateMode.disabled,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            if (_err != null) ...[
              Container(
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: const Color(0xFFFEE2E2),
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: const Color(0xFFFCA5A5)),
                ),
                child: Text(
                  _err!,
                  style: const TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                    color: Color(0xFFB91C1C),
                  ),
                ),
              ),
              const SizedBox(height: 12),
            ],
            GearPhotoPicker(
              store: widget.store,
              onUploaded: (u) => _imageUrl = u,
            ),
            const SizedBox(height: 12),
            _field(
              _nameCtrl,
              'Hardware name *',
              'e.g. Arduino Uno R4 Kit',
              validator: (v) =>
                  (v == null || v.trim().isEmpty) ? 'Required' : null,
            ),
            const SizedBox(height: 10),
            _field(
              _placeCtrl,
              'Available place *',
              'e.g. MIIT Engineering Lab',
              validator: (v) =>
                  (v == null || v.trim().isEmpty) ? 'Required' : null,
            ),
            const SizedBox(height: 10),
            _field(_descCtrl, 'Description', 'Specs & notes', maxLines: 2),
            const SizedBox(height: 10),
            Row(
              children: [
                Expanded(
                  child: _field(
                    _stockCtrl,
                    'Stock qty *',
                    '3',
                    number: true,
                    validator: (v) =>
                        (int.tryParse(v ?? '') == null) ? 'Invalid' : null,
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: _field(
                    _rentPtsCtrl,
                    'Rent pts/day',
                    '20',
                    number: true,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 10),
            Row(
              children: [
                Expanded(
                  child: _field(
                    _rentMmkCtrl,
                    'Rent MMK/day',
                    '1500',
                    number: true,
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: _field(
                    _buyMmkCtrl,
                    'Buy price MMK',
                    '25000',
                    number: true,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 10),
            _field(
              _buyPtsCtrl,
              'Buy price Points (optional, 0 = MMK only)',
              '250',
              number: true,
            ),
            const SizedBox(height: 8),
            SwitchListTile(
              contentPadding: EdgeInsets.zero,
              title: const Text('Available for Rent'),
              value: _isForRent,
              onChanged: (v) => setState(() => _isForRent = v),
            ),
            SwitchListTile(
              contentPadding: EdgeInsets.zero,
              title: const Text('Available to Buy Outright'),
              value: _isForBuy,
              onChanged: (v) => setState(() => _isForBuy = v),
            ),
            const SizedBox(height: 14),
            FilledButton(
              onPressed: _busy ? null : _submit,
              style: FilledButton.styleFrom(
                backgroundColor: const Color(0xFF4F46E5),
                minimumSize: const Size.fromHeight(48),
              ),
              child: _busy
                  ? const SizedBox(
                      width: 18,
                      height: 18,
                      child: CircularProgressIndicator(
                        strokeWidth: 2,
                        color: Colors.white,
                      ),
                    )
                  : const Text('Publish listing'),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _submit() async {
    setState(() {
      _tried = true;
      _err = null;
    });
    if (!(_formKey.currentState?.validate() ?? false)) {
      setState(() => _err = 'Please fill required fields.');
      return;
    }
    if (!_isForRent && !_isForBuy) {
      setState(() => _err = 'Enable Rent, Buy, or both.');
      return;
    }
    setState(() => _busy = true);
    final e = widget.editing;
    final msg = e != null
        ? await widget.store.updateGearListing(
            gearId: e.id,
            name: _nameCtrl.text,
            description: _descCtrl.text,
            pickupPlace: _placeCtrl.text,
            rentPointsPerDay: int.tryParse(_rentPtsCtrl.text) ?? 10,
            rentMmkPerDay: int.tryParse(_rentMmkCtrl.text) ?? 1000,
            buyPriceMmk: int.tryParse(_buyMmkCtrl.text) ?? 0,
            buyPoints: int.tryParse(_buyPtsCtrl.text) ?? 0,
            stockQty: int.tryParse(_stockCtrl.text) ?? 1,
            isForRent: _isForRent,
            isForBuy: _isForBuy,
            imageUrl: _imageUrl,
          )
        : await widget.store.createGearListing(
            name: _nameCtrl.text,
            description: _descCtrl.text,
            pickupPlace: _placeCtrl.text,
            rentPointsPerDay: int.tryParse(_rentPtsCtrl.text) ?? 10,
            rentMmkPerDay: int.tryParse(_rentMmkCtrl.text) ?? 1000,
            buyPriceMmk: int.tryParse(_buyMmkCtrl.text) ?? 0,
            buyPoints: int.tryParse(_buyPtsCtrl.text) ?? 0,
            stockQty: int.tryParse(_stockCtrl.text) ?? 1,
            isForRent: _isForRent,
            isForBuy: _isForBuy,
            imageUrl: _imageUrl,
          );
    if (!mounted) return;
    if (!msg.toLowerCase().contains('listed') &&
        !msg.toLowerCase().contains('updated')) {
      setState(() {
        _busy = false;
        _err = msg;
      });
      return;
    }
    Navigator.of(context).pop(msg);
  }

  Widget _field(
    TextEditingController ctrl,
    String label,
    String hint, {
    int maxLines = 1,
    bool number = false,
    String? Function(String?)? validator,
  }) {
    return TextFormField(
      controller: ctrl,
      maxLines: maxLines,
      keyboardType: number ? TextInputType.number : TextInputType.text,
      validator: validator,
      decoration: InputDecoration(
        labelText: label,
        hintText: hint,
        filled: true,
        fillColor: Colors.white,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: Color(0xFFE2E8F0)),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: Color(0xFFE2E8F0)),
        ),
      ),
    );
  }
}

class _AdminUsersTab extends StatefulWidget {
  final YuniStore store;

  const _AdminUsersTab({required this.store});

  @override
  State<_AdminUsersTab> createState() => _AdminUsersTabState();
}

class _AdminUsersTabState extends State<_AdminUsersTab> {
  final _searchCtrl = TextEditingController();
  String _query = '';
  String _campusFilter = 'All';
  int _section = 0; // 0 = Users, 1 = Teams Moderation

  @override
  void dispose() {
    _searchCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final profiles = widget.store.allProfiles;
    final filteredUsers = profiles.where((p) {
      if (_campusFilter != 'All' &&
          p.campus.toUpperCase() != _campusFilter.toUpperCase()) {
        return false;
      }
      if (_query.isNotEmpty) {
        final q = _query.toLowerCase();
        return p.displayName.toLowerCase().contains(q) ||
            p.username.toLowerCase().contains(q) ||
            p.email.toLowerCase().contains(q) ||
            p.campus.toLowerCase().contains(q) ||
            p.major.toLowerCase().contains(q);
      }
      return true;
    }).toList();

    final teams = widget.store.teams;

    return RefreshIndicator(
      onRefresh: () async {
        await widget.store.fetchSocialData();
        await widget.store.fetchTeams();
      },
      child: ListView(
        padding: const EdgeInsets.fromLTRB(16, 14, 16, 90),
        children: [
          Row(
            children: [
              Expanded(
                child: ChoiceChip(
                  label: Center(
                    child: Text('Users (${profiles.length})'),
                  ),
                  selected: _section == 0,
                  onSelected: (_) => setState(() => _section = 0),
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: ChoiceChip(
                  label: Center(
                    child: Text('Teams (${teams.length})'),
                  ),
                  selected: _section == 1,
                  onSelected: (_) => setState(() => _section = 1),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          if (_section == 0) ...[
            TextField(
              controller: _searchCtrl,
              onChanged: (v) => setState(() => _query = v.trim()),
              decoration: InputDecoration(
                hintText: 'Search name, @username, email, campus...',
                prefixIcon: const Icon(Icons.search_rounded),
                filled: true,
                fillColor: Colors.white,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(14),
                  borderSide: const BorderSide(color: Color(0xFFE2E8F0)),
                ),
                enabledBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(14),
                  borderSide: const BorderSide(color: Color(0xFFE2E8F0)),
                ),
              ),
            ),
            const SizedBox(height: 10),
            SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: Row(
                children: ['All', 'MIIT', 'UCSY', 'UTYCC', 'YTU'].map((c) {
                  return Padding(
                    padding: const EdgeInsets.only(right: 8),
                    child: ChoiceChip(
                      label: Text(c),
                      selected: _campusFilter == c,
                      onSelected: (_) => setState(() => _campusFilter = c),
                    ),
                  );
                }).toList(),
              ),
            ),
            const SizedBox(height: 12),
            if (filteredUsers.isEmpty)
              Container(
                padding: const EdgeInsets.all(24),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: const Color(0xFFE2E8F0)),
                ),
                child: const Center(
                  child: Text(
                    'No matching users found.',
                    style: TextStyle(color: Color(0xFF64748B)),
                  ),
                ),
              )
            else
              ...filteredUsers.map(
                (u) => Card(
                  margin: const EdgeInsets.only(bottom: 10),
                  color: Colors.white,
                  elevation: 0,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(16),
                    side: const BorderSide(color: Color(0xFFE2E8F0)),
                  ),
                  child: ListTile(
                    contentPadding: const EdgeInsets.symmetric(
                      horizontal: 14,
                      vertical: 8,
                    ),
                    leading: YuniAvatar(
                      avatarUrl: u.avatarUrl,
                      size: 46,
                      radius: 14,
                    ),
                    title: Row(
                      children: [
                        Expanded(
                          child: Text(
                            u.displayName,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                              fontWeight: FontWeight.w800,
                              fontSize: 14.5,
                            ),
                          ),
                        ),
                        if (u.role == 'admin')
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 7,
                              vertical: 2,
                            ),
                            decoration: BoxDecoration(
                              color: const Color(0xFFEEF2FF),
                              borderRadius: BorderRadius.circular(6),
                            ),
                            child: const Text(
                              'ADMIN',
                              style: TextStyle(
                                fontSize: 9.5,
                                fontWeight: FontWeight.w800,
                                color: Color(0xFF4F46E5),
                              ),
                            ),
                          ),
                      ],
                    ),
                    subtitle: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          '${u.handle} · ${u.campus}${u.major.isNotEmpty ? " · ${u.major}" : ""}',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(fontSize: 12),
                        ),
                        if (u.email.isNotEmpty)
                          Text(
                            u.email,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                              fontSize: 11,
                              color: Color(0xFF64748B),
                            ),
                          ),
                      ],
                    ),
                    trailing: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 6,
                      ),
                      decoration: BoxDecoration(
                        color: const Color(0xFFECFDF5),
                        borderRadius: BorderRadius.circular(10),
                        border: Border.all(color: const Color(0xFFA7F3D0)),
                      ),
                      child: Text(
                        '${u.points} PTS',
                        style: const TextStyle(
                          fontSize: 11.5,
                          fontWeight: FontWeight.w800,
                          color: Color(0xFF047857),
                        ),
                      ),
                    ),
                    onTap: () => _openUserSheet(context, u),
                  ),
                ),
              ),
          ] else ...[
            if (teams.isEmpty)
              Container(
                padding: const EdgeInsets.all(24),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: const Color(0xFFE2E8F0)),
                ),
                child: const Center(
                  child: Text(
                    'No teams created yet.',
                    style: TextStyle(color: Color(0xFF64748B)),
                  ),
                ),
              )
            else
              ...teams.map(
                (t) => Card(
                  margin: const EdgeInsets.only(bottom: 10),
                  color: Colors.white,
                  elevation: 0,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(16),
                    side: const BorderSide(color: Color(0xFFE2E8F0)),
                  ),
                  child: ListTile(
                    title: Text(
                      t.teamName,
                      style: const TextStyle(fontWeight: FontWeight.w800),
                    ),
                    subtitle: Text(
                      '${t.category} · ${t.campusLabel} · Host: ${t.ownerName} · ${t.memberCount}/${t.maxMembers}',
                      style: const TextStyle(fontSize: 12),
                    ),
                    trailing: IconButton(
                      tooltip: 'Delete team',
                      icon: const Icon(
                        Icons.delete_outline_rounded,
                        color: Color(0xFFDC2626),
                      ),
                      onPressed: () async {
                        final msg = await widget.store.deleteTeam(t.id);
                        if (context.mounted) {
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(content: Text(msg)),
                          );
                        }
                      },
                    ),
                    onTap: () {
                      Navigator.of(context).push(
                        MaterialPageRoute<void>(
                          builder: (_) => TeamDetailPage(
                            store: widget.store,
                            teamId: t.id,
                          ),
                        ),
                      );
                    },
                  ),
                ),
              ),
          ],
        ],
      ),
    );
  }

  void _openUserSheet(BuildContext context, StudentProfile user) {
    final customCtrl = TextEditingController();
    bool busy = false;

    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setSheetState) {
          Future<void> applyDelta(int delta) async {
            if (busy || delta == 0) return;
            setSheetState(() => busy = true);
            final msg =
                await widget.store.adminAdjustUserPoints(user.id, delta);
            if (!ctx.mounted) return;
            Navigator.pop(ctx);
            if (context.mounted) {
              ScaffoldMessenger.of(context)
                  .showSnackBar(SnackBar(content: Text('${user.displayName}: $msg')));
            }
          }

          return Padding(
            padding: EdgeInsets.fromLTRB(
              18,
              18,
              18,
              MediaQuery.of(ctx).viewInsets.bottom + 24,
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    YuniAvatar(
                      avatarUrl: user.avatarUrl,
                      size: 56,
                      radius: 16,
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            user.displayName,
                            style: const TextStyle(
                              fontSize: 17,
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                          Text(
                            '${user.handle} · ${user.campus} (${user.role})',
                            style: const TextStyle(
                              fontSize: 12.5,
                              color: Color(0xFF64748B),
                            ),
                          ),
                          if (user.email.isNotEmpty)
                            Text(
                              user.email,
                              style: const TextStyle(
                                fontSize: 11.5,
                                color: Color(0xFF64748B),
                              ),
                            ),
                        ],
                      ),
                    ),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 6,
                      ),
                      decoration: BoxDecoration(
                        color: const Color(0xFFECFDF5),
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: Text(
                        '${user.points} PTS',
                        style: const TextStyle(
                          fontWeight: FontWeight.w800,
                          color: Color(0xFF047857),
                        ),
                      ),
                    ),
                  ],
                ),
                if (user.major.isNotEmpty || user.bio.isNotEmpty) ...[
                  const SizedBox(height: 12),
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: const Color(0xFFF8FAFC),
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: const Color(0xFFE2E8F0)),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        if (user.major.isNotEmpty)
                          Text(
                            'Major: ${user.major}',
                            style: const TextStyle(
                              fontSize: 12.5,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        if (user.bio.isNotEmpty) ...[
                          const SizedBox(height: 4),
                          Text(
                            user.bio,
                            style: const TextStyle(
                              fontSize: 12.5,
                              color: Color(0xFF475569),
                            ),
                          ),
                        ],
                      ],
                    ),
                  ),
                ],
                const SizedBox(height: 16),
                const Text(
                  'Give / Adjust Points',
                  style: TextStyle(fontSize: 13.5, fontWeight: FontWeight.w800),
                ),
                const SizedBox(height: 8),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: [
                    for (final amt in [50, 100, 300, 500, -50])
                      ActionChip(
                        label: Text(
                          amt > 0 ? '+$amt PTS' : '$amt PTS',
                          style: TextStyle(
                            fontWeight: FontWeight.w800,
                            color: amt > 0
                                ? const Color(0xFF047857)
                                : const Color(0xFFDC2626),
                          ),
                        ),
                        backgroundColor: amt > 0
                            ? const Color(0xFFECFDF5)
                            : const Color(0xFFFEF2F2),
                        onPressed: busy ? null : () => applyDelta(amt),
                      ),
                  ],
                ),
                const SizedBox(height: 12),
                Row(
                  children: [
                    Expanded(
                      child: TextField(
                        controller: customCtrl,
                        keyboardType: const TextInputType.numberWithOptions(
                          signed: true,
                        ),
                        decoration: InputDecoration(
                          labelText: 'Custom points (e.g. 250 or -100)',
                          filled: true,
                          fillColor: const Color(0xFFF8FAFC),
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    FilledButton(
                      onPressed: busy
                          ? null
                          : () {
                              final parsed =
                                  int.tryParse(customCtrl.text.trim()) ?? 0;
                              applyDelta(parsed);
                            },
                      style: FilledButton.styleFrom(
                        backgroundColor: const Color(0xFF4F46E5),
                        padding: const EdgeInsets.symmetric(
                          horizontal: 16,
                          vertical: 15,
                        ),
                      ),
                      child: const Text('Apply'),
                    ),
                  ],
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}
