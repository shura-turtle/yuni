import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../models/yuni_models.dart';
import '../state/yuni_store.dart';
import '../theme/yuni_theme.dart';
import '../widgets/booking_sheet.dart';
import '../widgets/gear_photo_picker.dart';
import '../widgets/yuni_art_backdrop.dart';

/// Hardware marketplace: rent or buy listings, filter by pickup place, and
/// manage the student's own rental bookings.
class GearScreen extends StatefulWidget {
  final YuniStore store;
  final VoidCallback onClose;

  const GearScreen({super.key, required this.store, required this.onClose});

  @override
  State<GearScreen> createState() => _GearScreenState();
}

class _GearScreenState extends State<GearScreen> {
  String _place = 'All';
  int _mode = 0; // 0 = Browse, 1 = My Gear (P2P)

  YuniStore get _store => widget.store;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: YuniColors.paper,
      body: Stack(
        children: [
          const Positioned.fill(child: _CutiePixelMarketBackdrop()),
          SafeArea(
            child: ListenableBuilder(
          listenable: _store,
          builder: (context, _) {
            final browseItems = _store.gear
                .where((item) => item.ownerId != _store.currentAuthUid)
                .toList();
            final myItemsCount = _store.gear
                .where((item) => item.ownerId == _store.currentAuthUid)
                .length;
            final pendingIncoming = _store.myIncomingBookings
                    .where((b) => b.status == 'pending')
                    .length +
                _store.myIncomingOrders
                    .where((o) => o.status == 'pending')
                    .length;

            final places = <String>{
              for (final item in browseItems) item.pickupPlace,
            }.toList()
              ..sort();

            final filtered = _place == 'All'
                ? browseItems
                : browseItems
                    .where((item) => item.pickupPlace == _place)
                    .toList();

            return Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                _header(context),
                Expanded(
                  child: RefreshIndicator(
                    onRefresh: _store.fetchGear,
                    color: YuniColors.forest,
                    child: ListView(
                      physics: const AlwaysScrollableScrollPhysics(
                        parent: BouncingScrollPhysics(),
                      ),
                      padding: const EdgeInsets.fromLTRB(16, 6, 16, 28),
                      children: [
                        _balanceStrip(),
                        const SizedBox(height: 12),
                        Row(
                          children: [
                            Expanded(
                              child: ChoiceChip(
                                label: Center(
                                  child: Text('Browse (${browseItems.length})'),
                                ),
                                selected: _mode == 0,
                                onSelected: (_) => setState(() => _mode = 0),
                              ),
                            ),
                            const SizedBox(width: 8),
                            Expanded(
                              child: ChoiceChip(
                                label: Center(
                                  child: Text(
                                    pendingIncoming > 0
                                        ? 'My Gear ($myItemsCount · $pendingIncoming req)'
                                        : 'My Gear ($myItemsCount)',
                                  ),
                                ),
                                selected: _mode == 1,
                                onSelected: (_) => setState(() => _mode = 1),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 12),
                        if (_mode == 1) ...[
                          _myP2PGearSection(context),
                        ] else ...[
                          if (browseItems.isNotEmpty) ...[
                            _placeFilters(places),
                            const SizedBox(height: 12),
                          ],
                          if (_store.gearLoading && _store.gear.isEmpty)
                            _loading()
                          else if (browseItems.isEmpty)
                            _emptyListings()
                          else if (filtered.isEmpty)
                            _emptyFilter()
                          else
                            for (final item in filtered)
                              Padding(
                                padding: const EdgeInsets.only(bottom: 12),
                                child: _GearCard(
                                  item: item,
                                  onRent: () => _openAction(item, false),
                                  onBuy: () => _openAction(item, true),
                                ),
                              ),
                          const SizedBox(height: 18),
                          _myBookingsSection(context),
                        ],
                      ],
                    ),
                  ),
                ),
              ],
            );
          },
        ),
      ),
        ],
      ),
    );
  }

  Widget _header(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(10, 8, 16, 4),
      child: Row(
        children: [
          Material(
            color: Colors.white,
            shape: const CircleBorder(
              side: BorderSide(color: YuniColors.line),
            ),
            child: InkWell(
              customBorder: const CircleBorder(),
              onTap: widget.onClose,
              child: const SizedBox(
                width: 40,
                height: 40,
                child: Icon(
                  Icons.arrow_back_rounded,
                  size: 20,
                  color: YuniColors.ink,
                ),
              ),
            ),
          ),
          const SizedBox(width: 10),
          const Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Hardware market',
                  style: TextStyle(
                    fontSize: 22,
                    fontWeight: FontWeight.w800,
                    letterSpacing: -0.5,
                    color: YuniColors.ink,
                  ),
                ),
                Text(
                  'Rent by the day or buy outright',
                  style: TextStyle(
                    fontSize: 11.5,
                    color: YuniColors.mutedInk,
                  ),
                ),
              ],
            ),
          ),
          FilledButton.icon(
            onPressed: () => _openListGear(context),
            style: FilledButton.styleFrom(
              backgroundColor: YuniColors.emeraldDark,
              padding: const EdgeInsets.symmetric(horizontal: 11, vertical: 8),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(99),
              ),
            ),
            icon: const Icon(Icons.add_rounded, size: 16),
            label: const Text(
              'List Gear',
              style: TextStyle(fontSize: 11.5, fontWeight: FontWeight.w800),
            ),
          ),
        ],
      ),
    );
  }

  Future<void> _openListGear(BuildContext context) async {
    final msg = await Navigator.of(context).push<String>(
      MaterialPageRoute<String>(
        builder: (_) => _StudentListGearPage(store: _store),
      ),
    );
    if (msg != null && context.mounted) {
      _snack(context, msg, success: true);
    }
  }

  Widget _myP2PGearSection(BuildContext context) {
    final myItems = _store.gear
        .where((g) => g.ownerId == _store.currentAuthUid)
        .toList();
    final incoming = _store.myIncomingBookings;
    final incomingOrders = _store.myIncomingOrders;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            const Text(
              'My Listed Gear',
              style: TextStyle(
                fontSize: 15,
                fontWeight: FontWeight.w800,
                color: YuniColors.ink,
              ),
            ),
            const Spacer(),
            Text(
              '${myItems.length} listed',
              style: const TextStyle(fontSize: 11, color: YuniColors.mutedInk),
            ),
          ],
        ),
        const SizedBox(height: 8),
        if (myItems.isEmpty)
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: YuniColors.line),
            ),
            child: const Text(
              'You have not listed any gear yet. Tap "+ List Gear" at the top right to lend or sell your items for Points or MMK!',
              style: TextStyle(
                fontSize: 12,
                height: 1.4,
                color: YuniColors.mutedInk,
              ),
            ),
          )
        else
          for (final item in myItems)
            Padding(
              padding: const EdgeInsets.only(bottom: 12),
              child: _GearCard(
                item: item,
                onRent: () {},
                onBuy: () {},
                onEdit: () async {
                  final msg = await Navigator.of(context).push<String>(
                    MaterialPageRoute<String>(
                      builder: (_) => _StudentListGearPage(
                        store: _store,
                        editing: item,
                      ),
                    ),
                  );
                  if (msg != null && context.mounted) {
                    _snack(context, msg, success: true);
                  }
                },
                onDelete: () async {
                  final msg = await _store.deleteGearListing(item.id);
                  if (context.mounted) {
                    _snack(context, msg, success: true);
                  }
                },
              ),
            ),
        const SizedBox(height: 16),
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
            width: double.infinity,
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: YuniColors.line),
            ),
            child: const Text(
              'No incoming requests for your gear yet.',
              style: TextStyle(fontSize: 12, color: YuniColors.mutedInk),
            ),
          )
        else
          for (final b in incoming)
            Container(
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
                      fontSize: 11.5,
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
                              final msg = await _store.setBookingStatus(
                                b.id,
                                'confirmed',
                              );
                              if (context.mounted) {
                                _snack(context, msg, success: true);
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
                              final msg = await _store.setBookingStatus(
                                b.id,
                                'returned',
                              );
                              if (context.mounted) {
                                _snack(context, msg, success: true);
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
                            final msg = await _store.setBookingStatus(
                              b.id,
                              'cancelled',
                            );
                            if (context.mounted) {
                              _snack(context, msg, success: false);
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
        const SizedBox(height: 16),
        Text(
          'Incoming Purchase Orders (${incomingOrders.length})',
          style: const TextStyle(
            fontSize: 15,
            fontWeight: FontWeight.w800,
            color: YuniColors.ink,
          ),
        ),
        const SizedBox(height: 8),
        if (incomingOrders.isEmpty)
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: YuniColors.line),
            ),
            child: const Text(
              'No incoming purchase requests yet.',
              style: TextStyle(fontSize: 12, color: YuniColors.mutedInk),
            ),
          )
        else
          for (final o in incomingOrders)
            Container(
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
                          '${o.gearName} ×${o.qty} · ${o.buyerName}',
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
                          o.status.toUpperCase(),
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
                    o.paymentMethod == 'points'
                        ? 'Payment: ${o.totalPoints} PTS'
                        : 'Payment: ${_money(o.totalMmk)} MMK',
                    style: const TextStyle(
                      fontSize: 11.5,
                      color: YuniColors.mutedInk,
                    ),
                  ),
                  if (o.status == 'pending') ...[
                    const SizedBox(height: 10),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.end,
                      children: [
                        FilledButton(
                          onPressed: () async {
                            final msg = await _store.setOrderStatus(
                              o.id,
                              'confirmed',
                            );
                            if (context.mounted) {
                              _snack(
                                context,
                                msg,
                                success: msg.toLowerCase().contains('confirmed'),
                              );
                            }
                          },
                          style: FilledButton.styleFrom(
                            backgroundColor: YuniColors.emerald,
                          ),
                          child: const Text('Confirm'),
                        ),
                        const SizedBox(width: 8),
                        TextButton(
                          onPressed: () async {
                            final msg = await _store.setOrderStatus(
                              o.id,
                              'cancelled',
                            );
                            if (context.mounted) {
                              _snack(context, msg, success: false);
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
      ],
    );
  }

  Widget _balanceStrip() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: YuniColors.line),
      ),
      child: Row(
        children: [
          Expanded(
            child: _balanceCell(
              icon: Icons.bolt_rounded,
              iconColor: const Color(0xFFB45309),
              iconBg: YuniColors.amberSoft.withValues(alpha: 0.4),
              label: 'Available points',
              value: '${_store.points} pts',
            ),
          ),
          Container(width: 1, height: 30, color: YuniColors.line),
          const SizedBox(width: 12),
          Expanded(
            child: _balanceCell(
              icon: Icons.account_balance_wallet_outlined,
              iconColor: YuniColors.teal,
              iconBg: const Color(0xFFE6FFFA),
              label: 'Demo wallet',
              value: '${_money(_store.moneyMmk)} MMK',
            ),
          ),
        ],
      ),
    );
  }

  Widget _balanceCell({
    required IconData icon,
    required Color iconColor,
    required Color iconBg,
    required String label,
    required String value,
  }) {
    return Row(
      children: [
        Container(
          width: 32,
          height: 32,
          decoration: BoxDecoration(
            color: iconBg,
            borderRadius: BorderRadius.circular(9),
          ),
          child: Icon(icon, size: 17, color: iconColor),
        ),
        const SizedBox(width: 8),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                label,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                  fontSize: 9.5,
                  fontWeight: FontWeight.w700,
                  color: YuniColors.mutedInk,
                ),
              ),
              const SizedBox(height: 1),
              Text(
                value,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                  fontSize: 12.5,
                  fontWeight: FontWeight.w800,
                  color: YuniColors.ink,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _placeFilters(List<String> places) {
    return SizedBox(
      height: 34,
      child: ListView(
        scrollDirection: Axis.horizontal,
        children: [
          _filterChip('All'),
          for (final place in places) ...[
            const SizedBox(width: 8),
            _filterChip(place),
          ],
        ],
      ),
    );
  }

  Widget _filterChip(String label) {
    final selected = _place == label;
    return ChoiceChip(
      selected: selected,
      onSelected: (_) => setState(() => _place = label),
      label: Text(label),
      labelStyle: TextStyle(
        fontSize: 11.5,
        fontWeight: FontWeight.w700,
        color: selected ? Colors.white : YuniColors.ink,
      ),
      selectedColor: YuniColors.forest,
      backgroundColor: Colors.white,
      showCheckmark: false,
      side: BorderSide(
        color: selected ? YuniColors.forest : YuniColors.line,
      ),
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(99)),
    );
  }

  Widget _emptyListings() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 34),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: YuniColors.line),
      ),
      child: const Column(
        children: [
          Icon(
            Icons.inventory_2_outlined,
            size: 38,
            color: YuniColors.mutedInk,
          ),
          SizedBox(height: 10),
          Text(
            'No hardware listed yet',
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 15,
              fontWeight: FontWeight.w800,
              color: YuniColors.ink,
            ),
          ),
          SizedBox(height: 4),
          Text(
            'New kits added by High Privilege will appear here. Pull down to refresh.',
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 11.5,
              height: 1.45,
              color: YuniColors.mutedInk,
            ),
          ),
        ],
      ),
    );
  }

  Widget _emptyFilter() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 24),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: YuniColors.line),
      ),
      child: Column(
        children: [
          Text(
            'No kits at $_place',
            style: const TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.w700,
              color: YuniColors.ink,
            ),
          ),
          const SizedBox(height: 6),
          TextButton(
            onPressed: () => setState(() => _place = 'All'),
            child: const Text('Show all pickup places'),
          ),
        ],
      ),
    );
  }

  Widget _loading() {
    return const Padding(
      padding: EdgeInsets.symmetric(vertical: 48),
      child: Center(
        child: CircularProgressIndicator(color: YuniColors.forest),
      ),
    );
  }

  Widget _myBookingsSection(BuildContext context) {
    final bookings = _store.myBookings;
    final orders = _store.myOrders;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            const Text(
              'My Bookings',
              style: TextStyle(
                fontSize: 15,
                fontWeight: FontWeight.w800,
                color: YuniColors.ink,
              ),
            ),
            const Spacer(),
            Text(
              '${bookings.length} total',
              style: const TextStyle(
                fontSize: 10.5,
                color: YuniColors.mutedInk,
              ),
            ),
          ],
        ),
        const SizedBox(height: 8),
        if (bookings.isEmpty)
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: YuniColors.line),
            ),
            child: const Text(
              'No bookings yet. Rent a kit and it will show up here with a pickup pass.',
              style: TextStyle(
                fontSize: 11.5,
                height: 1.45,
                color: YuniColors.mutedInk,
              ),
            ),
          )
        else
          for (final booking in bookings)
            Padding(
              padding: const EdgeInsets.only(bottom: 10),
              child: _BookingCard(
                booking: booking,
                onCancel: booking.status == 'pending'
                    ? () => _cancelBooking(context, booking)
                    : null,
              ),
            ),
        const SizedBox(height: 16),
        Row(
          children: [
            const Text(
              'My Purchase Requests',
              style: TextStyle(
                fontSize: 15,
                fontWeight: FontWeight.w800,
                color: YuniColors.ink,
              ),
            ),
            const Spacer(),
            Text(
              '${orders.length} total',
              style: const TextStyle(
                fontSize: 10.5,
                color: YuniColors.mutedInk,
              ),
            ),
          ],
        ),
        const SizedBox(height: 8),
        if (orders.isEmpty)
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: YuniColors.line),
            ),
            child: const Text(
              'No purchase requests yet.',
              style: TextStyle(
                fontSize: 11.5,
                color: YuniColors.mutedInk,
              ),
            ),
          )
        else
          for (final o in orders)
            Container(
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
                          '${o.gearName} ×${o.qty}',
                          style: const TextStyle(
                            fontWeight: FontWeight.w800,
                            fontSize: 13.5,
                            color: YuniColors.ink,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          '${o.paymentMethod == 'points' ? '${o.totalPoints} PTS' : '${_money(o.totalMmk)} MMK'} · ${o.status.toUpperCase()}',
                          style: const TextStyle(
                            fontSize: 11.5,
                            color: YuniColors.mutedInk,
                          ),
                        ),
                      ],
                    ),
                  ),
                  if (o.status == 'pending')
                    TextButton(
                      onPressed: () async {
                        final msg = await _store.setOrderStatus(
                          o.id,
                          'cancelled',
                        );
                        if (context.mounted) {
                          _snack(context, msg, success: false);
                        }
                      },
                      style: TextButton.styleFrom(
                        foregroundColor: const Color(0xFFDC2626),
                      ),
                      child: const Text('Cancel'),
                    )
                  else
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 8,
                        vertical: 4,
                      ),
                      decoration: BoxDecoration(
                        color: o.status == 'confirmed'
                            ? YuniColors.mintBg
                            : const Color(0xFFF1F5F9),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Text(
                        o.status.toUpperCase(),
                        style: TextStyle(
                          fontSize: 10,
                          fontWeight: FontWeight.w800,
                          color: o.status == 'confirmed'
                              ? YuniColors.forest
                              : YuniColors.mutedInk,
                        ),
                      ),
                    ),
                ],
              ),
            ),
      ],
    );
  }

  Future<void> _openAction(GearItem item, bool buy) async {
    await showGearActionSheet(
      context,
      store: _store,
      item: item,
      isBuyMode: buy,
    );
  }

  Future<void> _cancelBooking(
    BuildContext context,
    GearBooking booking,
  ) async {
    final message = await _store.setBookingStatus(booking.id, 'cancelled');
    if (!context.mounted) return;
    _snack(
      context,
      message,
      success: message.toLowerCase().contains('cancelled'),
    );
  }

  void _snack(BuildContext context, String message, {required bool success}) {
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
                success
                    ? Icons.check_circle_rounded
                    : Icons.error_outline_rounded,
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
}

class _GearCard extends StatelessWidget {
  final GearItem item;
  final VoidCallback onRent;
  final VoidCallback onBuy;
  final VoidCallback? onEdit;
  final VoidCallback? onDelete;

  const _GearCard({
    required this.item,
    required this.onRent,
    required this.onBuy,
    this.onEdit,
    this.onDelete,
  });

  bool get _outOfStock => item.stockQty <= 0;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: YuniColors.line),
        boxShadow: [
          BoxShadow(
            color: YuniColors.ink.withValues(alpha: 0.04),
            blurRadius: 14,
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
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Expanded(
                          child: Text(
                            item.name,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                              fontSize: 15.5,
                              fontWeight: FontWeight.w800,
                              letterSpacing: -0.2,
                              color: YuniColors.ink,
                            ),
                          ),
                        ),
                        const SizedBox(width: 8),
                        _stockBadge(),
                      ],
                    ),
                    const SizedBox(height: 4),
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
                              fontSize: 11,
                              color: YuniColors.mutedInk,
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 7),
                    Wrap(
                      spacing: 6,
                      runSpacing: 6,
                      children: [
                        if (item.isForRent)
                          _priceChip(
                            icon: Icons.schedule_rounded,
                            label:
                                '${item.rentPointsPerDay} pts / day · ${_money(item.rentMmkPerDay)} MMK',
                            bg: const Color(0xFFE6FFFA),
                            fg: YuniColors.teal,
                          ),
                        if (item.isForBuy && item.buyPoints > 0)
                          _priceChip(
                            icon: Icons.bolt_rounded,
                            label: 'Buy ${item.buyPoints} PTS',
                            bg: const Color(0xFFECFDF5),
                            fg: const Color(0xFF047857),
                          ),
                        if (item.isForBuy && item.buyPriceMmk > 0)
                          _priceChip(
                            icon: Icons.shopping_bag_outlined,
                            label: 'Buy ${_money(item.buyPriceMmk)} MMK',
                            bg: YuniColors.amberSoft.withValues(alpha: 0.4),
                            fg: const Color(0xFF92400E),
                          ),
                      ],
                    ),
                    const SizedBox(height: 4),
                    Text(
                      'Listed by ${item.ownerName}',
                      style: const TextStyle(
                        fontSize: 10.5,
                        fontWeight: FontWeight.w600,
                        color: YuniColors.mutedInk,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          if (item.description.trim().isNotEmpty) ...[
            const SizedBox(height: 9),
            Text(
              item.description,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(
                fontSize: 11.5,
                height: 1.4,
                color: YuniColors.mutedInk,
              ),
            ),
          ],
          const SizedBox(height: 12),
          Row(
            children: [
              if (onEdit != null || onDelete != null) ...[
                if (onEdit != null)
                  Expanded(
                    child: OutlinedButton.icon(
                      onPressed: onEdit,
                      icon: const Icon(Icons.edit_outlined, size: 16),
                      label: const Text('Edit'),
                      style: OutlinedButton.styleFrom(
                        padding: const EdgeInsets.symmetric(vertical: 11),
                      ),
                    ),
                  ),
                if (onEdit != null && onDelete != null)
                  const SizedBox(width: 10),
                if (onDelete != null)
                  Expanded(
                    child: OutlinedButton.icon(
                      onPressed: onDelete,
                      icon: const Icon(Icons.delete_outline_rounded, size: 16),
                      label: const Text('Delete'),
                      style: OutlinedButton.styleFrom(
                        foregroundColor: const Color(0xFFDC2626),
                        side: const BorderSide(color: Color(0xFFFCA5A5)),
                        padding: const EdgeInsets.symmetric(vertical: 11),
                      ),
                    ),
                  ),
              ] else ...[
                if (item.isForRent)
                  Expanded(
                    child: OutlinedButton.icon(
                      onPressed: _outOfStock ? null : onRent,
                      icon: const Icon(Icons.calendar_month_rounded, size: 16),
                      label: const Text('Rent'),
                      style: OutlinedButton.styleFrom(
                        padding: const EdgeInsets.symmetric(vertical: 11),
                      ),
                    ),
                  ),
                if (item.isForRent && item.isForBuy) const SizedBox(width: 10),
                if (item.isForBuy)
                  Expanded(
                    child: FilledButton.icon(
                      onPressed: _outOfStock ? null : onBuy,
                      icon: const Icon(Icons.shopping_bag_rounded, size: 16),
                      label: const Text('Buy'),
                      style: FilledButton.styleFrom(
                        padding: const EdgeInsets.symmetric(vertical: 11),
                      ),
                    ),
                  ),
              ],
            ],
          ),
        ],
      ),
    );
  }

  Widget _thumbnail() {
    final url = item.imageUrl;
    return ClipRRect(
      borderRadius: BorderRadius.circular(13),
      child: Container(
        width: 72,
        height: 72,
        color: const Color(0xFFF3F4F6),
        child: (url == null || url.trim().isEmpty)
            ? const Icon(
                Icons.memory_rounded,
                size: 28,
                color: YuniColors.mutedInk,
              )
            : Image.network(
                url,
                fit: BoxFit.cover,
                loadingBuilder: (context, child, progress) {
                  if (progress == null) return child;
                  return const Center(
                    child: SizedBox(
                      width: 18,
                      height: 18,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    ),
                  );
                },
                errorBuilder: (context, error, stackTrace) => const Icon(
                  Icons.memory_rounded,
                  size: 28,
                  color: YuniColors.mutedInk,
                ),
              ),
      ),
    );
  }

  Widget _stockBadge() {
    final out = _outOfStock;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: out ? const Color(0xFFFEF2F2) : const Color(0xFFF3F4F6),
        borderRadius: BorderRadius.circular(99),
        border: Border.all(
          color: out ? const Color(0xFFFECACA) : YuniColors.line,
        ),
      ),
      child: Text(
        out ? 'Out of stock' : '${item.stockQty} left',
        style: TextStyle(
          fontSize: 9.5,
          fontWeight: FontWeight.w800,
          color: out ? const Color(0xFFB91C1C) : YuniColors.mutedInk,
        ),
      ),
    );
  }

  Widget _priceChip({
    required IconData icon,
    required String label,
    required Color bg,
    required Color fg,
  }) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(8),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 12, color: fg),
          const SizedBox(width: 4),
          Text(
            label,
            style: TextStyle(
              fontSize: 10,
              fontWeight: FontWeight.w700,
              color: fg,
            ),
          ),
        ],
      ),
    );
  }
}

class _BookingCard extends StatelessWidget {
  final GearBooking booking;
  final VoidCallback? onCancel;

  const _BookingCard({required this.booking, this.onCancel});

  Color get _statusColor {
    switch (booking.status) {
      case 'confirmed':
        return const Color(0xFF047857);
      case 'returned':
        return const Color(0xFF475569);
      case 'cancelled':
        return const Color(0xFFB91C1C);
      default:
        return const Color(0xFFB45309);
    }
  }

  Color get _statusBg {
    switch (booking.status) {
      case 'confirmed':
        return const Color(0xFFD1FAE5);
      case 'returned':
        return const Color(0xFFF1F5F9);
      case 'cancelled':
        return const Color(0xFFFEF2F2);
      default:
        return const Color(0xFFFEF3C7);
    }
  }

  String get _statusLabel {
    switch (booking.status) {
      case 'confirmed':
        return 'Confirmed ✓';
      case 'returned':
        return 'Returned';
      case 'cancelled':
        return 'Cancelled';
      default:
        return 'Pending';
    }
  }

  String get _totalLabel => booking.paymentMethod == 'points'
      ? '${booking.totalPoints} pts'
      : '${_money(booking.totalMmk)} MMK';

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
              const SizedBox(width: 8),
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                decoration: BoxDecoration(
                  color: _statusBg,
                  borderRadius: BorderRadius.circular(99),
                ),
                child: Text(
                  _statusLabel,
                  style: TextStyle(
                    fontSize: 9.5,
                    fontWeight: FontWeight.w800,
                    color: _statusColor,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 5),
          Row(
            children: [
              const Icon(
                Icons.date_range_rounded,
                size: 12,
                color: YuniColors.mutedInk,
              ),
              const SizedBox(width: 3),
              Expanded(
                child: Text(
                  '${_dateLabel(booking.startDate)} → ${_dateLabel(booking.endDate)} · ${booking.days} day'
                  '${booking.days == 1 ? '' : 's'}',
                  style: const TextStyle(
                    fontSize: 10.5,
                    color: YuniColors.mutedInk,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Row(
            children: [
              Text(
                _totalLabel,
                style: const TextStyle(
                  fontSize: 12.5,
                  fontWeight: FontWeight.w800,
                  color: YuniColors.ink,
                ),
              ),
              const SizedBox(width: 6),
              Text(
                booking.paymentMethod == 'points' ? '· paid in points' : '· paid in MMK',
                style: const TextStyle(
                  fontSize: 10,
                  color: YuniColors.mutedInk,
                ),
              ),
              const Spacer(),
              if (onCancel != null)
                OutlinedButton(
                  onPressed: onCancel,
                  style: OutlinedButton.styleFrom(
                    foregroundColor: YuniColors.coral,
                    side: const BorderSide(color: Color(0xFFFECACA)),
                    padding:
                        const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                    minimumSize: Size.zero,
                    tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                  ),
                  child: const Text(
                    'Cancel',
                    style: TextStyle(fontSize: 11.5),
                  ),
                ),
            ],
          ),
        ],
      ),
    );
  }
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

class _StudentListGearPage extends StatefulWidget {
  final YuniStore store;
  final GearItem? editing;

  const _StudentListGearPage({required this.store, this.editing});

  @override
  State<_StudentListGearPage> createState() => _StudentListGearPageState();
}

class _StudentListGearPageState extends State<_StudentListGearPage> {
  final _formKey = GlobalKey<FormState>();
  final _nameCtrl = TextEditingController();
  final _placeCtrl = TextEditingController(text: 'MIIT Campus');
  final _descCtrl = TextEditingController();
  final _stockCtrl = TextEditingController(text: '1');
  final _rentPtsCtrl = TextEditingController(text: '15');
  final _rentMmkCtrl = TextEditingController(text: '1000');
  final _buyPtsCtrl = TextEditingController(text: '150');
  final _buyMmkCtrl = TextEditingController(text: '0');
  bool _isForRent = true;
  bool _isForBuy = true;
  String? _imageUrl;
  bool _busy = false;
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
      _buyPtsCtrl.text = '${e.buyPoints}';
      _buyMmkCtrl.text = '${e.buyPriceMmk}';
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
    _buyPtsCtrl.dispose();
    _buyMmkCtrl.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    setState(() => _err = null);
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
            rentPointsPerDay: int.tryParse(_rentPtsCtrl.text) ?? 15,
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
            rentPointsPerDay: int.tryParse(_rentPtsCtrl.text) ?? 15,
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

  @override
  Widget build(BuildContext context) {
    return YuniArtPageScaffold(
      title: widget.editing != null ? 'Edit Gear' : 'List My Gear',
      subtitle: 'Lend or sell your items to classmates for Points or MMK.',
      scene: YuniArtScene.addHardware,
      child: Form(
        key: _formKey,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            if (_err != null) ...[
              Container(
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: const Color(0xFFFEF2F2),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Text(
                  _err!,
                  style: const TextStyle(color: Color(0xFFB91C1C), fontSize: 12),
                ),
              ),
              const SizedBox(height: 10),
            ],
            GearPhotoPicker(
              store: widget.store,
              initialUrl: _imageUrl,
              onUploaded: (url) => _imageUrl = url,
              aspectRatio: 1.0,
              pixelHint: '512 × 512 px (1:1)',
            ),
            const SizedBox(height: 12),
            TextFormField(
              controller: _nameCtrl,
              validator: (v) =>
                  (v == null || v.trim().isEmpty) ? 'Required' : null,
              decoration: const InputDecoration(
                labelText: 'Item name *',
                hintText: 'e.g. Arduino Uno Kit / Scientific Calculator',
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 10),
            TextFormField(
              controller: _placeCtrl,
              validator: (v) =>
                  (v == null || v.trim().isEmpty) ? 'Required' : null,
              decoration: const InputDecoration(
                labelText: 'Pickup place *',
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 10),
            TextFormField(
              controller: _descCtrl,
              maxLines: 2,
              decoration: const InputDecoration(
                labelText: 'Description',
                hintText: 'Condition, accessories included...',
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 10),
            TextFormField(
              controller: _stockCtrl,
              keyboardType: TextInputType.number,
              decoration: const InputDecoration(
                labelText: 'Stock qty',
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 8),
            SwitchListTile(
              contentPadding: EdgeInsets.zero,
              title: const Text('Available for Rent'),
              value: _isForRent,
              onChanged: (v) => setState(() => _isForRent = v),
            ),
            if (_isForRent) ...[
              Row(
                children: [
                  Expanded(
                    child: TextFormField(
                      controller: _rentPtsCtrl,
                      keyboardType: TextInputType.number,
                      decoration: const InputDecoration(
                        labelText: 'Rent PTS / day',
                        border: OutlineInputBorder(),
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: TextFormField(
                      controller: _rentMmkCtrl,
                      keyboardType: TextInputType.number,
                      decoration: const InputDecoration(
                        labelText: 'Rent MMK / day',
                        border: OutlineInputBorder(),
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 8),
            ],
            SwitchListTile(
              contentPadding: EdgeInsets.zero,
              title: const Text('Available to Buy Outright'),
              value: _isForBuy,
              onChanged: (v) => setState(() => _isForBuy = v),
            ),
            if (_isForBuy) ...[
              Row(
                children: [
                  Expanded(
                    child: TextFormField(
                      controller: _buyPtsCtrl,
                      keyboardType: TextInputType.number,
                      decoration: const InputDecoration(
                        labelText: 'Buy Price (PTS)',
                        border: OutlineInputBorder(),
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: TextFormField(
                      controller: _buyMmkCtrl,
                      keyboardType: TextInputType.number,
                      decoration: const InputDecoration(
                        labelText: 'Buy Price (MMK)',
                        border: OutlineInputBorder(),
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
            ],
            FilledButton(
              onPressed: _busy ? null : _submit,
              style: FilledButton.styleFrom(
                backgroundColor: YuniColors.emeraldDark,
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
                  : const Text('Publish Gear'),
            ),
          ],
        ),
      ),
    );
  }
}

class _CutiePixelMarketBackdrop extends StatefulWidget {
  const _CutiePixelMarketBackdrop();

  @override
  State<_CutiePixelMarketBackdrop> createState() =>
      _CutiePixelMarketBackdropState();
}

class _CutiePixelMarketBackdropState extends State<_CutiePixelMarketBackdrop>
    with SingleTickerProviderStateMixin {
  late final AnimationController _ctrl = AnimationController(
    vsync: this,
    duration: const Duration(seconds: 9),
  )..repeat();

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return IgnorePointer(
      child: AnimatedBuilder(
        animation: _ctrl,
        builder: (context, _) => CustomPaint(
          painter: _CutiePixelPainter(_ctrl.value),
          size: Size.infinite,
        ),
      ),
    );
  }
}

class _CutiePixelPainter extends CustomPainter {
  final double t;

  const _CutiePixelPainter(this.t);

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;

    final sprites = <({double x, double y, double s, Color c, int kind, double phase})>[
      (x: 0.10, y: 0.14, s: 3.0, c: const Color(0xFF34D399), kind: 0, phase: 0.0),
      (x: 0.86, y: 0.18, s: 2.8, c: const Color(0xFFF472B6), kind: 1, phase: 1.4),
      (x: 0.22, y: 0.36, s: 2.6, c: const Color(0xFFFBBF24), kind: 2, phase: 2.6),
      (x: 0.78, y: 0.46, s: 3.0, c: const Color(0xFFA78BFA), kind: 0, phase: 3.8),
      (x: 0.14, y: 0.64, s: 2.8, c: const Color(0xFF38BDF8), kind: 2, phase: 4.9),
      (x: 0.88, y: 0.72, s: 2.6, c: const Color(0xFFFB7185), kind: 1, phase: 0.9),
      (x: 0.45, y: 0.84, s: 2.8, c: const Color(0xFF10B981), kind: 0, phase: 2.1),
      (x: 0.65, y: 0.28, s: 2.4, c: const Color(0xFFF59E0B), kind: 2, phase: 5.5),
    ];

    for (final sp in sprites) {
      final dy = math.sin(t * 2 * math.pi + sp.phase) * 8;
      final dx = math.cos(t * 2 * math.pi + sp.phase) * 4;
      final ox = w * sp.x + dx;
      final oy = h * sp.y + dy;
      final paint = Paint()..color = sp.c.withValues(alpha: 0.26);
      final p = sp.s;

      if (sp.kind == 0) {
        // Cutie pixel 4-point star
        for (final cell in const [
          [0, -2], [0, -1], [-2, 0], [-1, 0], [0, 0], [1, 0], [2, 0], [0, 1], [0, 2],
        ]) {
          canvas.drawRect(
            Rect.fromLTWH(ox + cell[0] * p, oy + cell[1] * p, p, p),
            paint,
          );
        }
      } else if (sp.kind == 1) {
        // Cutie pixel heart
        for (final cell in const [
          [-2, -1], [-1, -1], [1, -1], [2, -1],
          [-2, 0], [-1, 0], [0, 0], [1, 0], [2, 0],
          [-1, 1], [0, 1], [1, 1],
          [0, 2],
        ]) {
          canvas.drawRect(
            Rect.fromLTWH(ox + cell[0] * p, oy + cell[1] * p, p, p),
            paint,
          );
        }
      } else {
        // Cutie pixel gem/coin
        for (final cell in const [
          [0, -2], [-1, -1], [0, -1], [1, -1],
          [-1, 0], [1, 0],
          [-1, 1], [0, 1], [1, 1],
          [0, 2],
        ]) {
          canvas.drawRect(
            Rect.fromLTWH(ox + cell[0] * p, oy + cell[1] * p, p, p),
            paint,
          );
        }
      }
    }
  }

  @override
  bool shouldRepaint(covariant _CutiePixelPainter oldDelegate) =>
      oldDelegate.t != t;
}
