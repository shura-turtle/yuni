import 'package:flutter/material.dart';

import '../models/yuni_models.dart';
import '../state/yuni_store.dart';
import 'yuni_art_backdrop.dart';

/// Opens a full-screen animated art page to either book a date-range hardware
/// rental or buy hardware outright with live stock & inline error handling.
Future<void> showGearActionSheet(
  BuildContext context, {
  required YuniStore store,
  required GearItem item,
  required bool isBuyMode,
}) {
  return Navigator.of(context).push(
    MaterialPageRoute<void>(
      builder: (_) => _GearActionPage(
        store: store,
        item: item,
        isBuyMode: isBuyMode,
      ),
    ),
  );
}

class _GearActionPage extends StatefulWidget {
  final YuniStore store;
  final GearItem item;
  final bool isBuyMode;

  const _GearActionPage({
    required this.store,
    required this.item,
    required this.isBuyMode,
  });

  @override
  State<_GearActionPage> createState() => _GearActionPageState();
}

class _GearActionPageState extends State<_GearActionPage> {
  DateTime _startDate = DateTime.now();
  int _days = 3;
  String _paymentMethod = 'points';
  int _buyQty = 1;
  bool _busy = false;
  String? _errorMsg;

  @override
  Widget build(BuildContext context) {
    final item = widget.item;
    final endDate = _startDate.add(Duration(days: _days));
    final rentCostPts = item.rentPointsPerDay * _days;
    final rentCostMmk = item.rentMmkPerDay * _days;
    final buyTotalMmk = item.buyPriceMmk * _buyQty;

    return YuniArtPageScaffold(
      scene: YuniArtScene.bookGear,
      title: widget.isBuyMode ? 'Buy ${item.name}' : 'Book ${item.name}',
      subtitle: 'Pickup: ${item.pickupPlace} · ${item.stockQty} in stock',
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (_errorMsg != null) ...[
            Container(
              padding: const EdgeInsets.all(11),
              decoration: BoxDecoration(
                color: const Color(0xFFFEE2E2),
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: const Color(0xFFFCA5A5)),
              ),
              child: Text(
                _errorMsg!,
                style: const TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                  color: Color(0xFFB91C1C),
                ),
              ),
            ),
            const SizedBox(height: 12),
          ],
          if (!widget.isBuyMode) ...[
            InkWell(
              onTap: () async {
                final picked = await showDatePicker(
                  context: context,
                  initialDate: _startDate,
                  firstDate: DateTime.now(),
                  lastDate: DateTime.now().add(const Duration(days: 90)),
                );
                if (picked != null) {
                  setState(() => _startDate = picked);
                }
              },
              borderRadius: BorderRadius.circular(14),
              child: Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 14,
                  vertical: 14,
                ),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(color: const Color(0xFFE2E8F0)),
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Text(
                      'Rental dates',
                      style: TextStyle(fontSize: 13, color: Color(0xFF475569)),
                    ),
                    Text(
                      '${_fmtDate(_startDate)} → ${_fmtDate(endDate)}',
                      style: const TextStyle(
                        fontSize: 13.5,
                        fontWeight: FontWeight.w700,
                        color: Color(0xFF0F172A),
                      ),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 16),
            const Text(
              'Duration',
              style: TextStyle(fontSize: 13, fontWeight: FontWeight.w700),
            ),
            const SizedBox(height: 8),
            Row(
              children: [1, 3, 7].map((d) {
                final active = _days == d;
                return Expanded(
                  child: Padding(
                    padding: EdgeInsets.only(right: d == 7 ? 0 : 8),
                    child: ChoiceChip(
                      label: Text('$d day${d > 1 ? 's' : ''}'),
                      selected: active,
                      onSelected: (_) => setState(() => _days = d),
                    ),
                  ),
                );
              }).toList(),
            ),
            const SizedBox(height: 16),
            const Text(
              'Payment method',
              style: TextStyle(fontSize: 13, fontWeight: FontWeight.w700),
            ),
            const SizedBox(height: 8),
            Row(
              children: [
                Expanded(
                  child: ChoiceChip(
                    label: Text('$rentCostPts pts'),
                    selected: _paymentMethod == 'points',
                    onSelected: (_) => setState(() => _paymentMethod = 'points'),
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: ChoiceChip(
                    label: Text('$rentCostMmk MMK'),
                    selected: _paymentMethod == 'mmk',
                    onSelected: (_) => setState(() => _paymentMethod = 'mmk'),
                  ),
                ),
              ],
            ),
          ] else ...[
            Container(
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(14),
                border: Border.all(color: const Color(0xFFE2E8F0)),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text(
                    'Quantity',
                    style: TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  Row(
                    children: [
                      IconButton(
                        onPressed: _buyQty > 1
                            ? () => setState(() => _buyQty--)
                            : null,
                        icon: const Icon(Icons.remove_circle_outline),
                      ),
                      Text(
                        '$_buyQty',
                        style: const TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                      IconButton(
                        onPressed: _buyQty < item.stockQty
                            ? () => setState(() => _buyQty++)
                            : null,
                        icon: const Icon(Icons.add_circle_outline),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(height: 10),
            if (item.buyPoints > 0 && item.buyPriceMmk > 0) ...[
              Row(
                children: [
                  Expanded(
                    child: ChoiceChip(
                      label: Center(
                        child: Text('${item.buyPoints * _buyQty} PTS'),
                      ),
                      selected: _paymentMethod == 'points',
                      onSelected: (_) =>
                          setState(() => _paymentMethod = 'points'),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: ChoiceChip(
                      label: Center(child: Text('$buyTotalMmk MMK')),
                      selected: _paymentMethod == 'mmk',
                      onSelected: (_) =>
                          setState(() => _paymentMethod = 'mmk'),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 10),
            ],
            Container(
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(14),
                border: Border.all(color: const Color(0xFFE2E8F0)),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text('Total'),
                  Text(
                    (item.buyPoints > 0 &&
                            (_paymentMethod == 'points' ||
                                item.buyPriceMmk <= 0))
                        ? '${item.buyPoints * _buyQty} PTS'
                        : '$buyTotalMmk MMK',
                    style: const TextStyle(
                      fontSize: 17,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                ],
              ),
            ),
          ],
          const SizedBox(height: 22),
          FilledButton(
            onPressed: _busy ? null : _submit,
            style: FilledButton.styleFrom(
              backgroundColor: widget.isBuyMode
                  ? const Color(0xFF0F172A)
                  : const Color(0xFF4F46E5),
              minimumSize: const Size.fromHeight(48),
            ),
            child: _busy
                ? Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const SizedBox(
                        width: 16,
                        height: 16,
                        child: CircularProgressIndicator(
                          strokeWidth: 2,
                          color: Colors.white,
                        ),
                      ),
                      const SizedBox(width: 10),
                      Text(
                        widget.isBuyMode
                            ? 'Confirming purchase...'
                            : 'Confirming booking...',
                      ),
                    ],
                  )
                : Text(
                    widget.isBuyMode ? 'Confirm purchase' : 'Request booking',
                  ),
          ),
        ],
      ),
    );
  }

  Future<void> _submit() async {
    setState(() {
      _busy = true;
      _errorMsg = null;
    });
    final usePts = widget.item.buyPoints > 0 &&
        (_paymentMethod == 'points' || widget.item.buyPriceMmk <= 0);
    final msg = widget.isBuyMode
        ? await widget.store.buyGear(
            gearId: widget.item.id,
            qty: _buyQty,
            usePoints: usePts,
          )
        : await widget.store.createBooking(
            gearId: widget.item.id,
            startDate: _startDate,
            days: _days,
            paymentMethod: _paymentMethod,
          );
    if (!mounted) return;
    if (!msg.toLowerCase().contains('confirmed') &&
        !msg.toLowerCase().contains('pending') &&
        !msg.toLowerCase().contains('sent') &&
        !msg.toLowerCase().contains('purchased')) {
      setState(() {
        _busy = false;
        _errorMsg = msg;
      });
      return;
    }
    Navigator.of(context).pop();
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(msg)));
  }

  String _fmtDate(DateTime d) => '${d.day}/${d.month}';
}
