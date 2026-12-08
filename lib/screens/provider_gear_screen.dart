import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../models/yuni_models.dart';
import '../state/yuni_store.dart';
import '../theme/yuni_theme.dart';
import '../widgets/gear_photo_picker.dart';
import '../widgets/yuni_art_backdrop.dart';

/// High Privilege console: hardware stock, rental bookings/orders, and event
/// approval requests in a single three-tab surface.
class ProviderGearScreen extends StatelessWidget {
  final YuniStore store;
  final VoidCallback onClose;

  const ProviderGearScreen({
    super.key,
    required this.store,
    required this.onClose,
  });

  @override
  Widget build(BuildContext context) {
    return DefaultTabController(
      length: 4,
      child: Scaffold(
        backgroundColor: YuniColors.paper,
        appBar: AppBar(
          backgroundColor: Colors.white,
          surfaceTintColor: Colors.white,
          elevation: 0,
          scrolledUnderElevation: 0,
          toolbarHeight: 62,
          titleSpacing: 0,
          leading: IconButton(
            tooltip: 'Back',
            onPressed: onClose,
            icon: const Icon(
              Icons.arrow_back_rounded,
              size: 21,
              color: YuniColors.ink,
            ),
          ),
          title: const Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'High Privilege Console',
                style: TextStyle(
                  fontSize: 16.5,
                  fontWeight: FontWeight.w800,
                  letterSpacing: -0.3,
                  color: YuniColors.ink,
                ),
              ),
              SizedBox(height: 1),
              Text(
                'Hardware · Bookings · Approvals',
                style: TextStyle(
                  fontSize: 10.5,
                  color: YuniColors.mutedInk,
                ),
              ),
            ],
          ),
          bottom: PreferredSize(
            preferredSize: const Size.fromHeight(46),
            child: Container(
              color: Colors.white,
              alignment: Alignment.centerLeft,
              child: const TabBar(
                isScrollable: true,
                tabAlignment: TabAlignment.start,
                labelColor: YuniColors.forest,
                unselectedLabelColor: YuniColors.mutedInk,
                indicatorColor: YuniColors.forest,
                indicatorSize: TabBarIndicatorSize.label,
                dividerColor: YuniColors.line,
                labelStyle: TextStyle(
                  fontSize: 12.5,
                  fontWeight: FontWeight.w800,
                ),
                unselectedLabelStyle: TextStyle(
                  fontSize: 12.5,
                  fontWeight: FontWeight.w600,
                ),
                tabs: [
                  Tab(text: 'Gear & Stock'),
                  Tab(text: 'My Gear'),
                  Tab(text: 'Bookings'),
                  Tab(text: 'Event Approvals'),
                ],
              ),
            ),
          ),
        ),
        body: ListenableBuilder(
          listenable: store,
          builder: (context, _) {
            return TabBarView(
              children: [
                _GearStockTab(store: store),
                _MyGearTab(store: store),
                _BookingsTab(store: store),
                _EventApprovalsTab(store: store),
              ],
            );
          },
        ),
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// Tab 1 — Gear & Stock
// ---------------------------------------------------------------------------

class _GearStockTab extends StatelessWidget {
  final YuniStore store;

  const _GearStockTab({required this.store});

  @override
  Widget build(BuildContext context) {
    return RefreshIndicator(
      onRefresh: store.fetchGear,
      color: YuniColors.forest,
      child: ListView(
        physics: const AlwaysScrollableScrollPhysics(
          parent: BouncingScrollPhysics(),
        ),
        padding: const EdgeInsets.fromLTRB(16, 16, 16, 28),
        children: [
          const _ConsoleBanner(
            icon: Icons.inventory_2_rounded,
            iconBg: YuniColors.mintBg,
            iconColor: YuniColors.forest,
            title: 'Gear & Stock',
            subtitle: 'Add hardware, adjust live stock and remove listings.',
          ),
          const SizedBox(height: 14),
          Row(
            children: [
              const Expanded(
                child: Text(
                  'Listings',
                  style: TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w800,
                    color: YuniColors.ink,
                  ),
                ),
              ),
              FilledButton.icon(
                onPressed: () => _addHardware(context),
                icon: const Icon(Icons.add_rounded, size: 17),
                label: const Text('+ List Gear'),
                style: FilledButton.styleFrom(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 14,
                    vertical: 10,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          if (store.gearLoading && store.gear.isEmpty)
            _loadingBlock()
          else if (store.gear.isEmpty)
            _emptyCard(
              'No hardware listed yet',
              'Tap "Add Hardware" to publish the first rent/buy listing for students.',
            )
          else
            for (final item in store.gear)
              Padding(
                padding: const EdgeInsets.only(bottom: 10),
                child: _ProviderGearCard(
                  item: item,
                  onDecrease: item.stockQty <= 0
                      ? null
                      : () => _changeStock(context, item, -1),
                  onIncrease: () => _changeStock(context, item, 1),
                  onDelete: () => _delete(context, item),
                ),
              ),
        ],
      ),
    );
  }

  Future<void> _addHardware(BuildContext context) async {
    final message = await Navigator.of(context).push<String>(
      MaterialPageRoute(
        builder: (_) => _ListMyGearPage(store: store),
      ),
    );
    if (message != null && context.mounted) {
      _showSnack(context, message, success: true);
    }
  }

  Future<void> _changeStock(
    BuildContext context,
    GearItem item,
    int delta,
  ) async {
    final next = item.stockQty + delta;
    if (next < 0) return;
    final message = await store.updateGearStock(item.id, next);
    if (!context.mounted) return;
    _showSnack(
      context,
      message,
      success: message.toLowerCase().contains('updated'),
    );
  }

  Future<void> _delete(BuildContext context, GearItem item) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          backgroundColor: Colors.white,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(18),
          ),
          title: const Text(
            'Remove listing?',
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.w800,
              color: YuniColors.ink,
            ),
          ),
          content: Text(
            '${item.name} will disappear from the student marketplace. Existing bookings keep their pickups.',
            style: const TextStyle(
              fontSize: 12.5,
              height: 1.45,
              color: YuniColors.mutedInk,
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(dialogContext).pop(false),
              child: const Text('Keep'),
            ),
            FilledButton(
              onPressed: () => Navigator.of(dialogContext).pop(true),
              style: FilledButton.styleFrom(
                backgroundColor: YuniColors.coral,
              ),
              child: const Text('Remove'),
            ),
          ],
        );
      },
    );
    if (confirmed != true) return;

    final message = await store.deleteGearListing(item.id);
    if (!context.mounted) return;
    _showSnack(
      context,
      message,
      success: message.toLowerCase().contains('removed'),
    );
  }
}

class _ProviderGearCard extends StatelessWidget {
  final GearItem item;
  final VoidCallback? onDecrease;
  final VoidCallback onIncrease;
  final VoidCallback onDelete;

  const _ProviderGearCard({
    required this.item,
    required this.onDecrease,
    required this.onIncrease,
    required this.onDelete,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(13),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: YuniColors.line),
        boxShadow: [
          BoxShadow(
            color: YuniColors.ink.withValues(alpha: 0.04),
            blurRadius: 12,
            offset: const Offset(0, 5),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _thumbnail(),
              const SizedBox(width: 11),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      item.name,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontSize: 14.5,
                        fontWeight: FontWeight.w800,
                        letterSpacing: -0.2,
                        color: YuniColors.ink,
                      ),
                    ),
                    const SizedBox(height: 3),
                    Row(
                      children: [
                        const Icon(
                          Icons.place_outlined,
                          size: 12,
                          color: YuniColors.mutedInk,
                        ),
                        const SizedBox(width: 3),
                        Expanded(
                          child: Text(
                            item.pickupPlace,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                              fontSize: 10.5,
                              color: YuniColors.mutedInk,
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 5),
                    Wrap(
                      spacing: 6,
                      runSpacing: 4,
                      children: [
                        if (item.isForRent)
                          _tag(
                            'Rent ${item.rentPointsPerDay} pts / ${_money(item.rentMmkPerDay)} MMK',
                            YuniColors.teal,
                            const Color(0xFFE6FFFA),
                          ),
                        if (item.isForBuy)
                          _tag(
                            'Buy ${_money(item.buyPriceMmk)} MMK',
                            const Color(0xFF92400E),
                            YuniColors.amberSoft.withValues(alpha: 0.4),
                          ),
                      ],
                    ),
                  ],
                ),
              ),
              IconButton(
                onPressed: onDelete,
                tooltip: 'Remove listing',
                visualDensity: VisualDensity.compact,
                icon: const Icon(
                  Icons.delete_outline_rounded,
                  size: 19,
                  color: YuniColors.coral,
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          const Divider(height: 1, color: YuniColors.line),
          const SizedBox(height: 8),
          Row(
            children: [
              const Icon(
                Icons.inventory_rounded,
                size: 15,
                color: YuniColors.mutedInk,
              ),
              const SizedBox(width: 6),
              Text(
                item.stockQty <= 0 ? 'Out of stock' : '${item.stockQty} in stock',
                style: TextStyle(
                  fontSize: 11.5,
                  fontWeight: FontWeight.w700,
                  color: item.stockQty <= 0
                      ? const Color(0xFFB91C1C)
                      : YuniColors.ink,
                ),
              ),
              const Spacer(),
              _stepButton(
                icon: Icons.remove_rounded,
                enabled: onDecrease != null,
                onTap: onDecrease,
              ),
              SizedBox(
                width: 36,
                child: Text(
                  '${item.stockQty}',
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w800,
                    color: YuniColors.ink,
                  ),
                ),
              ),
              _stepButton(
                icon: Icons.add_rounded,
                enabled: true,
                onTap: onIncrease,
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _thumbnail() {
    final url = item.imageUrl;
    return ClipRRect(
      borderRadius: BorderRadius.circular(12),
      child: Container(
        width: 54,
        height: 54,
        color: const Color(0xFFF3F4F6),
        child: (url == null || url.trim().isEmpty)
            ? const Icon(
                Icons.memory_rounded,
                size: 23,
                color: YuniColors.mutedInk,
              )
            : Image.network(
                url,
                fit: BoxFit.cover,
                loadingBuilder: (context, child, progress) {
                  if (progress == null) return child;
                  return const Center(
                    child: SizedBox(
                      width: 16,
                      height: 16,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    ),
                  );
                },
                errorBuilder: (context, error, stackTrace) => const Icon(
                  Icons.memory_rounded,
                  size: 23,
                  color: YuniColors.mutedInk,
                ),
              ),
      ),
    );
  }

  Widget _tag(String label, Color fg, Color bg) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 3),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(6),
      ),
      child: Text(
        label,
        style: TextStyle(
          fontSize: 9.5,
          fontWeight: FontWeight.w700,
          color: fg,
        ),
      ),
    );
  }

  Widget _stepButton({
    required IconData icon,
    required bool enabled,
    required VoidCallback? onTap,
  }) {
    return Material(
      color: enabled ? YuniColors.mintBg : const Color(0xFFF3F4F6),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(9)),
      child: InkWell(
        borderRadius: BorderRadius.circular(9),
        onTap: enabled ? onTap : null,
        child: SizedBox(
          width: 32,
          height: 32,
          child: Icon(
            icon,
            size: 17,
            color: enabled ? YuniColors.forest : YuniColors.mutedInk,
          ),
        ),
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// Tab 2 — Bookings & Orders
// ---------------------------------------------------------------------------

class _BookingsTab extends StatelessWidget {
  final YuniStore store;

  const _BookingsTab({required this.store});

  @override
  Widget build(BuildContext context) {
    final bookings = store.ownerBookings;
    final orders = store.ownerOrders;
    return RefreshIndicator(
      onRefresh: store.fetchGear,
      color: YuniColors.forest,
      child: ListView(
        physics: const AlwaysScrollableScrollPhysics(
          parent: BouncingScrollPhysics(),
        ),
        padding: const EdgeInsets.fromLTRB(16, 16, 16, 28),
        children: [
          const _ConsoleBanner(
            icon: Icons.event_available_rounded,
            iconBg: YuniColors.peachBg,
            iconColor: Color(0xFFC2410C),
            title: 'Bookings & Orders',
            subtitle: 'Mark rentals returned and track outright purchases.',
          ),
          const SizedBox(height: 16),
          _sectionHeader('Rental bookings', bookings.length),
          const SizedBox(height: 8),
          if (bookings.isEmpty)
            _emptyCard(
              'No rental bookings yet',
              'Student bookings will show up here for hand-over and return.',
            )
          else
            for (final booking in bookings)
              Padding(
                padding: const EdgeInsets.only(bottom: 10),
                child: _ProviderBookingCard(
                  booking: booking,
                  onConfirm: booking.status == 'pending'
                      ? () => _setStatus(context, booking, 'confirmed')
                      : null,
                  onDecline: booking.status == 'pending'
                      ? () => _setStatus(context, booking, 'cancelled')
                      : null,
                  onMarkReturned: booking.status == 'confirmed'
                      ? () => _setStatus(context, booking, 'returned')
                      : null,
                ),
              ),
          const SizedBox(height: 18),
          _sectionHeader('Purchase orders', orders.length),
          const SizedBox(height: 8),
          if (orders.isEmpty)
            _emptyCard(
              'No purchase orders yet',
              'Outright hardware purchases will appear here with quantities.',
            )
          else
            for (final order in orders)
              Padding(
                padding: const EdgeInsets.only(bottom: 10),
                child: _ProviderOrderCard(order: order),
              ),
        ],
      ),
    );
  }

  Future<void> _setStatus(
    BuildContext context,
    GearBooking booking,
    String status,
  ) async {
    final message = await store.setBookingStatus(booking.id, status);
    if (!context.mounted) return;
    _showSnack(
      context,
      message,
      success: message.toLowerCase().contains(status),
    );
  }
}

class _ProviderBookingCard extends StatelessWidget {
  final GearBooking booking;
  final VoidCallback? onConfirm;
  final VoidCallback? onDecline;
  final VoidCallback? onMarkReturned;

  const _ProviderBookingCard({
    required this.booking,
    this.onConfirm,
    this.onDecline,
    required this.onMarkReturned,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(13),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: YuniColors.line),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  booking.gearName,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontSize: 13.5,
                    fontWeight: FontWeight.w800,
                    color: YuniColors.ink,
                  ),
                ),
              ),
              if (booking.status != 'confirmed') ...[
                const SizedBox(width: 8),
                _statusPill(booking.status),
              ],
            ],
          ),
          const SizedBox(height: 4),
          Text(
            '${booking.studentName} · ${_dateLabel(booking.startDate)} → ${_dateLabel(booking.endDate)} · ${booking.days} day'
            '${booking.days == 1 ? '' : 's'}',
            style: const TextStyle(
              fontSize: 10.5,
              height: 1.4,
              color: YuniColors.mutedInk,
            ),
          ),
          const SizedBox(height: 9),
          Row(
            children: [
              Text(
                booking.paymentMethod == 'points'
                    ? '${booking.totalPoints} pts'
                    : '${_money(booking.totalMmk)} MMK',
                style: const TextStyle(
                  fontSize: 12.5,
                  fontWeight: FontWeight.w800,
                  color: YuniColors.ink,
                ),
              ),
              const SizedBox(width: 5),
              Expanded(
                child: Text(
                  booking.paymentMethod == 'points'
                      ? 'paid in points'
                      : 'paid in MMK',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontSize: 10,
                    color: YuniColors.mutedInk,
                  ),
                ),
              ),
            ],
          ),
          if (onConfirm != null) ...[
            const SizedBox(height: 9),
            Row(
              children: [
                if (onDecline != null) ...[
                  Expanded(
                    child: OutlinedButton(
                      onPressed: onDecline,
                      style: OutlinedButton.styleFrom(
                        foregroundColor: const Color(0xFFDC2626),
                        side: const BorderSide(color: Color(0xFFFCA5A5)),
                      ),
                      child: const Text('Decline', style: TextStyle(fontSize: 11.5)),
                    ),
                  ),
                  const SizedBox(width: 8),
                ],
                Expanded(
                  child: FilledButton(
                    onPressed: onConfirm,
                    style: FilledButton.styleFrom(
                      backgroundColor: const Color(0xFF4F46E5),
                      padding: const EdgeInsets.symmetric(vertical: 9),
                    ),
                    child: const Text('Confirm', style: TextStyle(fontSize: 11.5)),
                  ),
                ),
              ],
            ),
          ] else if (onMarkReturned != null) ...[
            const SizedBox(height: 9),
            SizedBox(
              width: double.infinity,
              child: FilledButton.icon(
                onPressed: onMarkReturned,
                icon: const Icon(
                  Icons.assignment_turned_in_rounded,
                  size: 15,
                ),
                label: const Text(
                  'Mark Returned',
                  style: TextStyle(fontSize: 11.5),
                ),
                style: FilledButton.styleFrom(
                  backgroundColor: YuniColors.forest,
                  padding: const EdgeInsets.symmetric(vertical: 9),
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }

  Widget _statusPill(String status) {
    Color fg;
    Color bg;
    switch (status) {
      case 'returned':
        fg = const Color(0xFF047857);
        bg = const Color(0xFFECFDF5);
        break;
      case 'cancelled':
        fg = const Color(0xFFB91C1C);
        bg = const Color(0xFFFEF2F2);
        break;
      default:
        fg = const Color(0xFFB45309);
        bg = const Color(0xFFFFFBEB);
    }
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(99),
      ),
      child: Text(
        status == 'returned'
            ? 'Returned'
            : status == 'cancelled'
                ? 'Cancelled'
                : 'Confirmed',
        style: TextStyle(
          fontSize: 9.5,
          fontWeight: FontWeight.w800,
          color: fg,
        ),
      ),
    );
  }
}

class _ProviderOrderCard extends StatelessWidget {
  final GearOrder order;

  const _ProviderOrderCard({required this.order});

  @override
  Widget build(BuildContext context) {
    final cancelled = order.status == 'cancelled';
    final fg =
        cancelled ? const Color(0xFFB91C1C) : const Color(0xFF047857);
    final bg =
        cancelled ? const Color(0xFFFEF2F2) : const Color(0xFFECFDF5);
    return Container(
      padding: const EdgeInsets.all(13),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: YuniColors.line),
      ),
      child: Row(
        children: [
          Container(
            width: 38,
            height: 38,
            decoration: BoxDecoration(
              color: YuniColors.amberSoft.withValues(alpha: 0.4),
              borderRadius: BorderRadius.circular(10),
            ),
            child: const Icon(
              Icons.shopping_bag_rounded,
              size: 18,
              color: Color(0xFF92400E),
            ),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  order.gearName,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w800,
                    color: YuniColors.ink,
                  ),
                ),
                const SizedBox(height: 3),
                Text(
                  '${order.buyerName} · qty ${order.qty} · ${_money(order.totalMmk)} MMK',
                  style: const TextStyle(
                    fontSize: 10.5,
                    color: YuniColors.mutedInk,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 8),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
            decoration: BoxDecoration(
              color: bg,
              borderRadius: BorderRadius.circular(99),
            ),
            child: Text(
              order.status == 'cancelled'
                  ? 'Cancelled'
                  : order.status == 'completed'
                      ? 'Completed'
                      : 'Paid',
              style: TextStyle(
                fontSize: 9.5,
                fontWeight: FontWeight.w800,
                color: fg,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// Tab 3 — Event Approvals
// ---------------------------------------------------------------------------

class _EventApprovalsTab extends StatelessWidget {
  final YuniStore store;

  const _EventApprovalsTab({required this.store});

  @override
  Widget build(BuildContext context) {
    final pending = store.pendingEvents;
    return RefreshIndicator(
      onRefresh: store.fetchEvents,
      color: YuniColors.forest,
      child: ListView(
        physics: const AlwaysScrollableScrollPhysics(
          parent: BouncingScrollPhysics(),
        ),
        padding: const EdgeInsets.fromLTRB(16, 16, 16, 28),
        children: [
          const _ConsoleBanner(
            icon: Icons.verified_user_rounded,
            iconBg: YuniColors.lilacBg,
            iconColor: Color(0xFF4338CA),
            title: 'Event Approvals',
            subtitle: 'Review student event requests before publishing them.',
          ),
          const SizedBox(height: 16),
          _sectionHeader('Pending requests', pending.length),
          const SizedBox(height: 8),
          if (pending.isEmpty)
            _emptyCard(
              'No pending approvals',
              'New event requests from students will wait here for review.',
            )
          else
            for (final event in pending)
              Padding(
                padding: const EdgeInsets.only(bottom: 10),
                child: _ApprovalCard(
                  event: event,
                  onApprove: () => _review(context, event, true),
                  onReject: () => _review(context, event, false),
                ),
              ),
        ],
      ),
    );
  }

  Future<void> _review(
    BuildContext context,
    CampusEvent event,
    bool approve,
  ) async {
    final message = await store.reviewEventRequest(event.id, approve: approve);
    if (!context.mounted) return;
    final lower = message.toLowerCase();
    _showSnack(
      context,
      message,
      success: approve
          ? lower.contains('approved') || lower.contains('published')
          : lower.contains('rejected'),
    );
  }
}

class _ApprovalCard extends StatelessWidget {
  final CampusEvent event;
  final VoidCallback onApprove;
  final VoidCallback onReject;

  const _ApprovalCard({
    required this.event,
    required this.onApprove,
    required this.onReject,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: YuniColors.line),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  event.title,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontSize: 14.5,
                    fontWeight: FontWeight.w800,
                    letterSpacing: -0.2,
                    color: YuniColors.ink,
                  ),
                ),
              ),
              const SizedBox(width: 8),
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                decoration: BoxDecoration(
                  color: const Color(0xFFFFFBEB),
                  borderRadius: BorderRadius.circular(99),
                ),
                child: const Text(
                  'Pending',
                  style: TextStyle(
                    fontSize: 9.5,
                    fontWeight: FontWeight.w800,
                    color: Color(0xFFB45309),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 6),
          Wrap(
            spacing: 6,
            runSpacing: 5,
            children: [
              _miniTag(event.type),
              _miniTag(event.campus),
              if (event.requesterName.trim().isNotEmpty)
                _miniTag('by ${event.requesterName}'),
            ],
          ),
          const SizedBox(height: 8),
          Text(
            '${event.date} · ${event.time} · ${event.place}',
            style: const TextStyle(
              fontSize: 10.5,
              height: 1.4,
              color: YuniColors.mutedInk,
            ),
          ),
          if (event.detail.trim().isNotEmpty) ...[
            const SizedBox(height: 4),
            Text(
              event.detail,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(
                fontSize: 11,
                height: 1.4,
                color: YuniColors.mutedInk,
              ),
            ),
          ],
          const SizedBox(height: 11),
          Row(
            children: [
              Expanded(
                child: FilledButton.icon(
                  onPressed: onApprove,
                  icon: const Icon(Icons.check_rounded, size: 16),
                  label: const Text('Approve'),
                  style: FilledButton.styleFrom(
                    backgroundColor: YuniColors.forest,
                    padding: const EdgeInsets.symmetric(vertical: 10),
                  ),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: OutlinedButton.icon(
                  onPressed: onReject,
                  icon: const Icon(Icons.close_rounded, size: 16),
                  label: const Text('Reject'),
                  style: OutlinedButton.styleFrom(
                    foregroundColor: const Color(0xFFB91C1C),
                    backgroundColor: Colors.white,
                    side: const BorderSide(color: Color(0xFFFECACA)),
                    padding: const EdgeInsets.symmetric(vertical: 10),
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _miniTag(String label) {
    if (label.trim().isEmpty) return const SizedBox.shrink();
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 3),
      decoration: BoxDecoration(
        color: const Color(0xFFF3F4F6),
        borderRadius: BorderRadius.circular(6),
      ),
      child: Text(
        label,
        style: const TextStyle(
          fontSize: 9.5,
          fontWeight: FontWeight.w700,
          color: YuniColors.mutedInk,
        ),
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// Add Hardware page
// ---------------------------------------------------------------------------

class _ListMyGearPage extends StatefulWidget {
  final YuniStore store;

  const _ListMyGearPage({required this.store});

  @override
  State<_ListMyGearPage> createState() => _ListMyGearPageState();
}

class _ListMyGearPageState extends State<_ListMyGearPage> {
  final _formKey = GlobalKey<FormState>();

  late final TextEditingController _name;
  late final TextEditingController _description;
  late final TextEditingController _pickup;
  late final TextEditingController _rentPoints;
  late final TextEditingController _rentMmk;
  late final TextEditingController _buyMmk;
  late final TextEditingController _buyPoints;
  late final TextEditingController _stock;

  bool _isForRent = true;
  bool _isForBuy = true;
  String? _imageUrl;
  bool _saving = false;
  String? _error;

  @override
  void initState() {
    super.initState();
    _name = TextEditingController();
    _description = TextEditingController();
    _pickup = TextEditingController();
    _rentPoints = TextEditingController(text: '10');
    _rentMmk = TextEditingController(text: '1000');
    _buyMmk = TextEditingController(text: '5000');
    _buyPoints = TextEditingController(text: '0');
    _stock = TextEditingController(text: '1');
  }

  @override
  void dispose() {
    _name.dispose();
    _description.dispose();
    _pickup.dispose();
    _rentPoints.dispose();
    _rentMmk.dispose();
    _buyMmk.dispose();
    _buyPoints.dispose();
    _stock.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return YuniArtPageScaffold(
      scene: YuniArtScene.addHardware,
      title: 'Add hardware',
      subtitle: 'Upload photo, stock & rental pricing',
      child: Form(
        key: _formKey,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
                  GearPhotoPicker(
                    store: widget.store,
                    initialUrl: _imageUrl,
                    aspectRatio: 1.0,
                    pixelHint: '512 × 512 px (1:1)',
                    onUploaded: (url) => setState(() => _imageUrl = url),
                  ),
                  const SizedBox(height: 14),
                  _field(
                    controller: _name,
                    label: 'Hardware name',
                    hint: 'e.g. ESP32 starter kit',
                    validator: _requiredValidator,
                  ),
                  const SizedBox(height: 10),
                  _field(
                    controller: _description,
                    label: 'Description',
                    hint: 'What is included, condition, notes',
                    maxLines: 2,
                  ),
                  const SizedBox(height: 10),
                  _field(
                    controller: _pickup,
                    label: 'Pickup place',
                    hint: 'e.g. MIIT Lab · Block B',
                    validator: _requiredValidator,
                  ),
                  const SizedBox(height: 14),
                  _toggle(
                    value: _isForRent,
                    onChanged: (value) => setState(() => _isForRent = value),
                    icon: Icons.calendar_month_rounded,
                    title: 'Available for rent',
                    subtitle: 'Students book a date range and pay per day.',
                  ),
                  const SizedBox(height: 8),
                  _toggle(
                    value: _isForBuy,
                    onChanged: (value) => setState(() => _isForBuy = value),
                    icon: Icons.shopping_bag_rounded,
                    title: 'Available to buy outright',
                    subtitle: 'Students pay once in MMK for the full unit.',
                  ),
                  const SizedBox(height: 12),
                  Row(
                    children: [
                      Expanded(
                        child: _field(
                          controller: _rentPoints,
                          label: 'Rent pts / day',
                          number: true,
                          enabled: _isForRent,
                          validator:
                              _isForRent ? _positiveIntValidator : null,
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: _field(
                          controller: _rentMmk,
                          label: 'Rent MMK / day',
                          number: true,
                          enabled: _isForRent,
                          validator:
                              _isForRent ? _positiveIntValidator : null,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 10),
                  Row(
                    children: [
                      Expanded(
                        child: _field(
                          controller: _buyPoints,
                          label: 'Buy price (PTS)',
                          number: true,
                          enabled: _isForBuy,
                          validator: _isForBuy ? _positiveIntValidator : null,
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: _field(
                          controller: _buyMmk,
                          label: 'Buy price (MMK)',
                          number: true,
                          enabled: _isForBuy,
                          validator: _isForBuy ? _positiveIntValidator : null,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 10),
                  _field(
                    controller: _stock,
                    label: 'Stock qty',
                    number: true,
                    validator: _nonNegativeIntValidator,
                  ),
                  if (_error != null) ...[
                    const SizedBox(height: 12),
                    _inlineError(_error!),
                  ],
                  const SizedBox(height: 16),
                  SizedBox(
                    width: double.infinity,
                    child: FilledButton.icon(
                      onPressed: _saving ? null : _submit,
                      icon: _saving
                          ? const SizedBox(
                              width: 16,
                              height: 16,
                              child: CircularProgressIndicator(
                                strokeWidth: 2,
                                color: Colors.white,
                              ),
                            )
                          : const Icon(Icons.publish_rounded, size: 17),
                      label: Text(
                        _saving ? 'Publishing…' : 'Publish listing',
                      ),
                      style: FilledButton.styleFrom(
                        padding: const EdgeInsets.symmetric(vertical: 14),
                      ),
                    ),
                  ),
                ],
              ),
            ),
    );
  }

  Widget _field({
    required TextEditingController controller,
    required String label,
    String? hint,
    String? Function(String?)? validator,
    bool number = false,
    bool enabled = true,
    int maxLines = 1,
  }) {
    return Opacity(
      opacity: enabled ? 1 : 0.5,
      child: TextFormField(
        controller: controller,
        enabled: enabled && !_saving,
        maxLines: maxLines,
        keyboardType: number ? TextInputType.number : TextInputType.text,
        inputFormatters: number
            ? <TextInputFormatter>[FilteringTextInputFormatter.digitsOnly]
            : null,
        validator: validator,
        style: const TextStyle(fontSize: 13, color: YuniColors.ink),
        decoration: InputDecoration(
          labelText: label,
          hintText: hint,
          isDense: true,
          filled: true,
          fillColor: Colors.white,
          labelStyle: const TextStyle(
            fontSize: 11.5,
            color: YuniColors.mutedInk,
          ),
          hintStyle: const TextStyle(
            fontSize: 11.5,
            color: Color(0xFF9AA8A0),
          ),
          contentPadding: const EdgeInsets.symmetric(
            horizontal: 12,
            vertical: 12,
          ),
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: const BorderSide(color: YuniColors.line),
          ),
          enabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: const BorderSide(color: YuniColors.line),
          ),
          focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: const BorderSide(color: YuniColors.forest),
          ),
          errorStyle: const TextStyle(
            fontSize: 10,
            color: YuniColors.coral,
          ),
        ),
      ),
    );
  }

  Widget _toggle({
    required bool value,
    required ValueChanged<bool> onChanged,
    required IconData icon,
    required String title,
    required String subtitle,
  }) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: YuniColors.line),
      ),
      child: SwitchListTile.adaptive(
        value: value,
        onChanged: _saving ? null : onChanged,
        dense: true,
        contentPadding:
            const EdgeInsets.symmetric(horizontal: 10, vertical: 0),
        secondary: Icon(icon, size: 19, color: YuniColors.forest),
        title: Text(
          title,
          style: const TextStyle(
            fontSize: 12,
            fontWeight: FontWeight.w700,
            color: YuniColors.ink,
          ),
        ),
        subtitle: Text(
          subtitle,
          style: const TextStyle(
            fontSize: 9.5,
            height: 1.3,
            color: YuniColors.mutedInk,
          ),
        ),
      ),
    );
  }

  String? _requiredValidator(String? value) {
    if (value == null || value.trim().isEmpty) return 'Required';
    return null;
  }

  String? _positiveIntValidator(String? value) {
    final parsed = int.tryParse(value?.trim() ?? '');
    if (parsed == null || parsed <= 0) return 'Enter a value above 0';
    return null;
  }

  String? _nonNegativeIntValidator(String? value) {
    final parsed = int.tryParse(value?.trim() ?? '');
    if (parsed == null || parsed < 0) return 'Enter 0 or more';
    return null;
  }

  Future<void> _submit() async {
    setState(() => _error = null);
    if (!(_formKey.currentState?.validate() ?? false)) return;
    if (!_isForRent && !_isForBuy) {
      setState(() => _error = 'Turn on rent, buy, or both.');
      return;
    }

    setState(() => _saving = true);
    final message = await widget.store.createGearListing(
      name: _name.text.trim(),
      description: _description.text.trim(),
      pickupPlace: _pickup.text.trim(),
      rentPointsPerDay:
          _isForRent ? int.tryParse(_rentPoints.text.trim()) ?? 0 : 0,
      rentMmkPerDay:
          _isForRent ? int.tryParse(_rentMmk.text.trim()) ?? 0 : 0,
      buyPriceMmk: _isForBuy ? int.tryParse(_buyMmk.text.trim()) ?? 0 : 0,
      buyPoints: _isForBuy ? int.tryParse(_buyPoints.text.trim()) ?? 0 : 0,
      stockQty: int.tryParse(_stock.text.trim()) ?? 0,
      isForRent: _isForRent,
      isForBuy: _isForBuy,
      imageUrl: _imageUrl,
    );
    if (!mounted) return;

    if (message.toLowerCase().contains('listed')) {
      Navigator.of(context).pop(message);
    } else {
      setState(() {
        _saving = false;
        _error = message;
      });
    }
  }
}

// ---------------------------------------------------------------------------
// Shared bits
// ---------------------------------------------------------------------------

class _ConsoleBanner extends StatelessWidget {
  final IconData icon;
  final Color iconBg;
  final Color iconColor;
  final String title;
  final String subtitle;

  const _ConsoleBanner({
    required this.icon,
    required this.iconBg,
    required this.iconColor,
    required this.title,
    required this.subtitle,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: YuniColors.line),
      ),
      child: Row(
        children: [
          Container(
            width: 44,
            height: 44,
            decoration: BoxDecoration(
              color: iconBg,
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(icon, size: 21, color: iconColor),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: const TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w800,
                    letterSpacing: -0.2,
                    color: YuniColors.ink,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  subtitle,
                  style: const TextStyle(
                    fontSize: 11,
                    height: 1.4,
                    color: YuniColors.mutedInk,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

Widget _sectionHeader(String title, int count) {
  return Row(
    children: [
      Text(
        title,
        style: const TextStyle(
          fontSize: 13.5,
          fontWeight: FontWeight.w800,
          color: YuniColors.ink,
        ),
      ),
      const Spacer(),
      Container(
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
        decoration: BoxDecoration(
          color: const Color(0xFFF3F4F6),
          borderRadius: BorderRadius.circular(99),
        ),
        child: Text(
          '$count',
          style: const TextStyle(
            fontSize: 10,
            fontWeight: FontWeight.w800,
            color: YuniColors.mutedInk,
          ),
        ),
      ),
    ],
  );
}

Widget _emptyCard(String title, String subtitle) {
  return Container(
    width: double.infinity,
    padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 26),
    decoration: BoxDecoration(
      color: Colors.white,
      borderRadius: BorderRadius.circular(16),
      border: Border.all(color: YuniColors.line),
    ),
    child: Column(
      children: [
        const Icon(
          Icons.inbox_outlined,
          size: 32,
          color: YuniColors.mutedInk,
        ),
        const SizedBox(height: 8),
        Text(
          title,
          textAlign: TextAlign.center,
          style: const TextStyle(
            fontSize: 13,
            fontWeight: FontWeight.w800,
            color: YuniColors.ink,
          ),
        ),
        const SizedBox(height: 4),
        Text(
          subtitle,
          textAlign: TextAlign.center,
          style: const TextStyle(
            fontSize: 11,
            height: 1.45,
            color: YuniColors.mutedInk,
          ),
        ),
      ],
    ),
  );
}

Widget _loadingBlock() {
  return const Padding(
    padding: EdgeInsets.symmetric(vertical: 42),
    child: Center(
      child: CircularProgressIndicator(color: YuniColors.forest),
    ),
  );
}

Widget _inlineError(String message) {
  return Container(
    padding: const EdgeInsets.all(11),
    decoration: BoxDecoration(
      color: const Color(0xFFFEF2F2),
      borderRadius: BorderRadius.circular(12),
      border: Border.all(color: const Color(0xFFFECACA)),
    ),
    child: Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Icon(
          Icons.error_outline_rounded,
          size: 16,
          color: YuniColors.coral,
        ),
        const SizedBox(width: 8),
        Expanded(
          child: Text(
            message,
            style: const TextStyle(
              fontSize: 11.5,
              height: 1.4,
              fontWeight: FontWeight.w600,
              color: Color(0xFFB91C1C),
            ),
          ),
        ),
      ],
    ),
  );
}

void _showSnack(BuildContext context, String message, {required bool success}) {
  final messenger = ScaffoldMessenger.of(context);
  messenger
    ..hideCurrentSnackBar()
    ..showSnackBar(
      SnackBar(
        behavior: SnackBarBehavior.floating,
        backgroundColor: YuniColors.emeraldDark,
        margin: const EdgeInsets.fromLTRB(16, 0, 16, 20),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(14),
        ),
        content: Row(
          children: [
            Icon(
              success ? Icons.check_circle_rounded : Icons.error_outline_rounded,
              color:
                  success ? const Color(0xFF6EE7B7) : const Color(0xFFFCA5A5),
              size: 18,
            ),
            const SizedBox(width: 8),
            Expanded(
              child: Text(
                message,
                style: const TextStyle(
                  fontSize: 12.5,
                  fontWeight: FontWeight.w700,
                  color: Colors.white,
                ),
              ),
            ),
          ],
        ),
      ),
    );
}

String _dateLabel(DateTime date) {
  const months = <String>[
    'Jan',
    'Feb',
    'Mar',
    'Apr',
    'May',
    'Jun',
    'Jul',
    'Aug',
    'Sep',
    'Oct',
    'Nov',
    'Dec',
  ];
  return '${date.day} ${months[date.month - 1]}';
}

String _money(int value) {
  final digits = value.toString();
  final buffer = StringBuffer();
  for (var i = 0; i < digits.length; i++) {
    final remaining = digits.length - i;
    if (i > 0 && remaining % 3 == 0) buffer.write(',');
    buffer.write(digits[i]);
  }
  return buffer.toString();
}

// ---------------------------------------------------------------------------
// Tab 2 — My Gear (Student's own listings & incoming requests)
// ---------------------------------------------------------------------------

class _MyGearTab extends StatelessWidget {
  final YuniStore store;

  const _MyGearTab({required this.store});

  @override
  Widget build(BuildContext context) {
    final myItems = store.gear
        .where((g) => g.ownerId == store.currentAuthUid)
        .toList();
    final incoming = store.ownerBookings;

    return RefreshIndicator(
      color: YuniColors.emerald,
      onRefresh: store.fetchGear,
      child: ListView(
        padding: const EdgeInsets.fromLTRB(16, 16, 16, 100),
        children: [
          Row(
            children: [
              const Text(
                'My Listed Gear',
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w800,
                  color: YuniColors.ink,
                ),
              ),
              const Spacer(),
              FilledButton.icon(
                onPressed: () {
                  Navigator.of(context).push(
                    MaterialPageRoute<void>(
                      builder: (_) => _ListMyGearPage(store: store),
                    ),
                  );
                },
                style: FilledButton.styleFrom(
                  backgroundColor: YuniColors.emeraldDark,
                  padding:
                      const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                ),
                icon: const Icon(Icons.add_rounded, size: 17),
                label: const Text(
                  'List Gear',
                  style: TextStyle(fontSize: 12, fontWeight: FontWeight.w800),
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          if (myItems.isEmpty)
            Container(
              padding: const EdgeInsets.all(18),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: YuniColors.line),
              ),
              child: const Text(
                'You have not listed any gear yet. Tap "List Gear" to lend or sell items for Points or MMK!',
                style: TextStyle(fontSize: 12.5, color: YuniColors.mutedInk),
              ),
            )
          else
            ...myItems.map(
              (item) => Container(
                margin: const EdgeInsets.only(bottom: 10),
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: YuniColors.line),
                ),
                child: Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            item.name,
                            style: const TextStyle(
                              fontWeight: FontWeight.w800,
                              fontSize: 14.5,
                              color: YuniColors.ink,
                            ),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            'Stock: ${item.stockQty} · Rent: ${item.rentPointsPerDay} pts/day'
                            '${item.buyPoints > 0 ? " · Buy: ${item.buyPoints} PTS" : ""}',
                            style: const TextStyle(
                              fontSize: 11.5,
                              color: YuniColors.mutedInk,
                            ),
                          ),
                        ],
                      ),
                    ),
                    IconButton(
                      tooltip: 'Delete listing',
                      icon: const Icon(
                        Icons.delete_outline_rounded,
                        color: YuniColors.coral,
                      ),
                      onPressed: () async {
                        final msg = await store.deleteGearListing(item.id);
                        if (context.mounted) {
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(content: Text(msg)),
                          );
                        }
                      },
                    ),
                  ],
                ),
              ),
            ),
          const SizedBox(height: 18),
          Text(
            'Incoming Requests (${incoming.length})',
            style: const TextStyle(
              fontSize: 15,
              fontWeight: FontWeight.w800,
              color: YuniColors.ink,
            ),
          ),
          const SizedBox(height: 8),
          if (incoming.isEmpty)
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(14),
                border: Border.all(color: YuniColors.line),
              ),
              child: const Text(
                'No incoming rental requests yet.',
                style: TextStyle(fontSize: 12.5, color: YuniColors.mutedInk),
              ),
            )
          else
            ...incoming.map(
              (b) => Container(
                margin: const EdgeInsets.only(bottom: 10),
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: YuniColors.line),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: Text(
                            '${b.gearName} · ${b.studentName}',
                            style: const TextStyle(
                              fontWeight: FontWeight.w800,
                              fontSize: 13.5,
                            ),
                          ),
                        ),
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 8,
                            vertical: 3,
                          ),
                          decoration: BoxDecoration(
                            color: YuniColors.mintBg,
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: Text(
                            b.status.toUpperCase(),
                            style: const TextStyle(
                              fontSize: 10,
                              fontWeight: FontWeight.w800,
                              color: YuniColors.forest,
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 4),
                    Text(
                      '${_dateLabel(b.startDate)} → ${_dateLabel(b.endDate)} (${b.days}d) · '
                      '${b.paymentMethod == 'points' ? '${b.totalPoints} PTS' : '${_money(b.totalMmk)} MMK'}',
                      style: const TextStyle(
                        fontSize: 12,
                        color: YuniColors.mutedInk,
                      ),
                    ),
                    if (b.status == 'pending' || b.status == 'confirmed') ...[
                      const SizedBox(height: 10),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.end,
                        children: [
                          if (b.status == 'pending')
                            FilledButton(
                              onPressed: () async {
                                final msg = await store.setBookingStatus(
                                  b.id,
                                  'confirmed',
                                );
                                if (context.mounted) {
                                  ScaffoldMessenger.of(context).showSnackBar(
                                    SnackBar(content: Text(msg)),
                                  );
                                }
                              },
                              style: FilledButton.styleFrom(
                                backgroundColor: YuniColors.emerald,
                              ),
                              child: const Text('Confirm'),
                            ),
                          if (b.status == 'confirmed')
                            FilledButton(
                              onPressed: () async {
                                final msg = await store.setBookingStatus(
                                  b.id,
                                  'returned',
                                );
                                if (context.mounted) {
                                  ScaffoldMessenger.of(context).showSnackBar(
                                    SnackBar(content: Text(msg)),
                                  );
                                }
                              },
                              style: FilledButton.styleFrom(
                                backgroundColor: YuniColors.forest,
                              ),
                              child: const Text('Mark Returned'),
                            ),
                          const SizedBox(width: 8),
                          TextButton(
                            onPressed: () async {
                              final msg = await store.setBookingStatus(
                                b.id,
                                'cancelled',
                              );
                              if (context.mounted) {
                                ScaffoldMessenger.of(context).showSnackBar(
                                  SnackBar(content: Text(msg)),
                                );
                              }
                            },
                            child: const Text('Cancel'),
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
