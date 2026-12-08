import 'package:flutter/material.dart';
import 'package:qr_flutter/qr_flutter.dart';

import '../models/yuni_models.dart';
import '../state/yuni_store.dart';
import '../theme/yuni_theme.dart';
import '../widgets/yuni_glass_card.dart';

/// Campus wallet: demo money, points, tickets, awards, rewards and widgets.
class WalletScreen extends StatefulWidget {
  final YuniStore store;
  final YuniNavigator onNavigate;
  final VoidCallback onOpenGear;
  final WalletSubView? initialSubView;
  final VoidCallback? onClearSubView;

  const WalletScreen({
    super.key,
    required this.store,
    required this.onNavigate,
    required this.onOpenGear,
    this.initialSubView,
    this.onClearSubView,
  });

  @override
  State<WalletScreen> createState() => _WalletScreenState();
}

class _WalletScreenState extends State<WalletScreen> {
  WalletSubView? _view;

  YuniStore get _store => widget.store;

  @override
  void initState() {
    super.initState();
    _view = widget.initialSubView;
  }

  @override
  void didUpdateWidget(covariant WalletScreen oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.initialSubView != oldWidget.initialSubView) {
      _view = widget.initialSubView;
    }
  }

  void _open(WalletSubView view) {
    setState(() => _view = view);
    widget.onNavigate(YuniTab.wallet, walletSubView: view);
  }

  void _back() {
    setState(() => _view = null);
    widget.onClearSubView?.call();
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: _store,
      builder: (context, _) {
        final view = _view;
        if (view == null) {
          return _overview(context);
        }
        return _subView(context, view);
      },
    );
  }

  // ---------------------------------------------------------------------------
  // Overview
  // ---------------------------------------------------------------------------

  Widget _overview(BuildContext context) {
    return Stack(
      children: [
        const Positioned.fill(
          child: IgnorePointer(
            child: CustomPaint(
              painter: YuniLiquidBackdropPainter(),
            ),
          ),
        ),
        ListView(
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 100),
          children: [
        const Text(
          'STUDENT WALLET',
          style: TextStyle(
            fontSize: 9.5,
            fontWeight: FontWeight.w800,
            letterSpacing: 1.4,
            color: YuniColors.forest,
          ),
        ),
        const SizedBox(height: 4),
        Text(
          'Campus wallet',
          style: Theme.of(context).textTheme.headlineMedium,
        ),
        const SizedBox(height: 2),
        const Text(
          'Demo money, points, passes and perks in one place.',
          style: TextStyle(fontSize: 12.5, color: YuniColors.mutedInk),
        ),
        const SizedBox(height: 14),
        _balancesCard(),
        const SizedBox(height: 12),
        _awardBanner(),
        const SizedBox(height: 18),
        const _SectionHeader(title: 'Wallet tools'),
        const SizedBox(height: 8),
        _ToolsGrid(
          items: [
            _ToolItem(
              'Payments',
              Icons.credit_card_rounded,
              const Color(0xFFDCFCE7),
              const Color(0xFF15803D),
              () => _open(WalletSubView.money),
            ),
            _ToolItem(
              'My points',
              Icons.monetization_on_rounded,
              const Color(0xFFFEF3C7),
              const Color(0xFFB45309),
              () => _open(WalletSubView.points),
            ),
            _ToolItem(
              'Exchange',
              Icons.swap_horiz_rounded,
              const Color(0xFFE0F2FE),
              const Color(0xFF0369A1),
              () => _open(WalletSubView.exchange),
            ),
            _ToolItem(
              'Awards',
              Icons.emoji_events_rounded,
              const Color(0xFFFFEDD5),
              const Color(0xFFC2410C),
              () => _open(WalletSubView.awards),
            ),
          ],
        ),
        const SizedBox(height: 10),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            _QuickChip(
              icon: Icons.confirmation_num_rounded,
              label: 'My tickets',
              onTap: () => _open(WalletSubView.tickets),
            ),
            _QuickChip(
              icon: Icons.card_giftcard_rounded,
              label: 'Rewards',
              onTap: () => _open(WalletSubView.rewards),
            ),
            _QuickChip(
              icon: Icons.widgets_rounded,
              label: 'Widgets',
              onTap: () => _open(WalletSubView.widgets),
            ),
            _QuickChip(
              icon: Icons.history_rounded,
              label: 'All activity',
              onTap: () => _open(WalletSubView.history),
            ),
          ],
        ),
        const SizedBox(height: 18),
        _SectionHeader(
          title: 'Activity',
          action: 'See all',
          onAction: () => _open(WalletSubView.history),
        ),
        const SizedBox(height: 8),
        _LedgerCard(entries: _store.ledger.take(4).toList()),
          ],
        ),
      ],
    );
  }

  Widget _balancesCard() {
    final total = _store.points + _store.pointsOnHold;
    return Container(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(26),
        gradient: const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            Color(0xFFCDE9FF),
            Color(0xFFE6FAFF),
            Color(0xFFF3E8FF),
            Color(0xFFD1FAE5),
          ],
          stops: [0.0, 0.35, 0.7, 1.0],
        ),
        border: Border.all(
          color: Colors.white.withValues(alpha: 0.9),
          width: 2,
        ),
        boxShadow: [
          BoxShadow(
            color: const Color(0xFF38BDF8).withValues(alpha: 0.22),
            blurRadius: 26,
            offset: const Offset(0, 12),
          ),
          BoxShadow(
            color: const Color(0xFFA78BFA).withValues(alpha: 0.14),
            blurRadius: 18,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(24),
        child: Stack(
          children: [
            Positioned(
              top: -36,
              right: -24,
              child: Container(
                width: 148,
                height: 148,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  gradient: RadialGradient(
                    colors: [
                      const Color(0xFF67E8F9).withValues(alpha: 0.45),
                      const Color(0xFF67E8F9).withValues(alpha: 0.0),
                    ],
                  ),
                ),
              ),
            ),
            Positioned(
              bottom: -44,
              left: 36,
              child: Container(
                width: 165,
                height: 165,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  gradient: RadialGradient(
                    colors: [
                      const Color(0xFFC4B5FD).withValues(alpha: 0.42),
                      const Color(0xFFC4B5FD).withValues(alpha: 0.0),
                    ],
                  ),
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(18),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Container(
                        width: 34,
                        height: 34,
                        alignment: Alignment.center,
                        decoration: BoxDecoration(
                          color: Colors.white.withValues(alpha: 0.72),
                          borderRadius: BorderRadius.circular(11),
                          border: Border.all(
                            color: Colors.white.withValues(alpha: 0.95),
                          ),
                        ),
                        child: const Text(
                          'V.',
                          style: TextStyle(
                            fontSize: 13.5,
                            fontWeight: FontWeight.w900,
                            color: Color(0xFF1E293B),
                          ),
                        ),
                      ),
                      const SizedBox(width: 10),
                      const Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'YUNI CAMPUS CARD',
                            style: TextStyle(
                              fontSize: 12.5,
                              fontWeight: FontWeight.w800,
                              letterSpacing: 0.7,
                              color: Color(0xFF1E293B),
                            ),
                          ),
                          Text(
                            'PIXEL WALLET EDITION',
                            style: TextStyle(
                              fontSize: 9,
                              fontWeight: FontWeight.w700,
                              letterSpacing: 1.0,
                              color: Color(0xFF475569),
                            ),
                          ),
                        ],
                      ),
                      const Spacer(),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 11,
                          vertical: 6,
                        ),
                        decoration: BoxDecoration(
                          color: Colors.white.withValues(alpha: 0.78),
                          borderRadius: BorderRadius.circular(99),
                          border: Border.all(
                            color: Colors.white.withValues(alpha: 0.95),
                          ),
                          boxShadow: [
                            BoxShadow(
                              color: const Color(0xFF0F172A)
                                  .withValues(alpha: 0.06),
                              blurRadius: 8,
                              offset: const Offset(0, 3),
                            ),
                          ],
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            const Icon(
                              Icons.star_rounded,
                              size: 15,
                              color: Color(0xFF475569),
                            ),
                            const SizedBox(width: 4),
                            Text(
                              'Points: ${_store.points}',
                              style: const TextStyle(
                                fontSize: 11,
                                fontWeight: FontWeight.w800,
                                color: Color(0xFF1E293B),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.center,
                    children: [
                      Expanded(
                        flex: 5,
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Text(
                              'DEMO MONEY',
                              style: TextStyle(
                                fontSize: 9,
                                fontWeight: FontWeight.w800,
                                letterSpacing: 1.1,
                                color: Color(0xFF475569),
                              ),
                            ),
                            const SizedBox(height: 4),
                            FittedBox(
                              fit: BoxFit.scaleDown,
                              alignment: Alignment.centerLeft,
                              child: RichText(
                                text: TextSpan(
                                  text: _fmtMmk(_store.moneyMmk),
                                  style: const TextStyle(
                                    fontSize: 25,
                                    fontWeight: FontWeight.w900,
                                    letterSpacing: -0.6,
                                    color: Color(0xFF0F172A),
                                  ),
                                  children: const [
                                    TextSpan(
                                      text: ' MMK',
                                      style: TextStyle(
                                        fontSize: 11,
                                        fontWeight: FontWeight.w800,
                                        color: Color(0xFF334155),
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                      Container(
                        width: 1,
                        height: 40,
                        margin: const EdgeInsets.symmetric(horizontal: 10),
                        color: const Color(0xFF0F172A).withValues(alpha: 0.10),
                      ),
                      Expanded(
                        flex: 4,
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Text(
                              'AVAILABLE POINTS',
                              style: TextStyle(
                                fontSize: 9,
                                fontWeight: FontWeight.w800,
                                letterSpacing: 1.1,
                                color: Color(0xFF475569),
                              ),
                            ),
                            const SizedBox(height: 4),
                            FittedBox(
                              fit: BoxFit.scaleDown,
                              alignment: Alignment.centerLeft,
                              child: RichText(
                                text: TextSpan(
                                  text: _fmtMmk(_store.points),
                                  style: const TextStyle(
                                    fontSize: 25,
                                    fontWeight: FontWeight.w900,
                                    letterSpacing: -0.6,
                                    color: Color(0xFF0F172A),
                                  ),
                                  children: const [
                                    TextSpan(
                                      text: ' pts',
                                      style: TextStyle(
                                        fontSize: 11,
                                        fontWeight: FontWeight.w800,
                                        color: Color(0xFF334155),
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(width: 8),
                      _holographicEmblem(),
                    ],
                  ),
                  const SizedBox(height: 16),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 10,
                    ),
                    decoration: BoxDecoration(
                      color: Colors.white.withValues(alpha: 0.65),
                      borderRadius: BorderRadius.circular(14),
                      border: Border.all(
                        color: Colors.white.withValues(alpha: 0.9),
                      ),
                    ),
                    child: Row(
                      children: [
                        const Icon(
                          Icons.lock_clock_rounded,
                          size: 14,
                          color: Color(0xFF475569),
                        ),
                        const SizedBox(width: 6),
                        Expanded(
                          child: Text(
                            '${_store.pointsOnHold} pts on refundable holds',
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                              fontSize: 11,
                              fontWeight: FontWeight.w600,
                              color: Color(0xFF334155),
                            ),
                          ),
                        ),
                        Text(
                          'Total ${_fmtMmk(total)}',
                          style: const TextStyle(
                            fontSize: 11,
                            fontWeight: FontWeight.w800,
                            color: Color(0xFF0F766E),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _holographicEmblem() {
    return SizedBox(
      width: 68,
      height: 68,
      child: Stack(
        alignment: Alignment.center,
        children: [
          Container(
            width: 56,
            height: 56,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(18),
              gradient: const LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [
                  Color(0xFFA5F3FC),
                  Color(0xFFDDD6FE),
                  Color(0xFFFDE68A),
                ],
              ),
              border: Border.all(
                color: Colors.white.withValues(alpha: 0.95),
                width: 1.6,
              ),
              boxShadow: [
                BoxShadow(
                  color: const Color(0xFF818CF8).withValues(alpha: 0.25),
                  blurRadius: 12,
                  offset: const Offset(0, 5),
                ),
              ],
            ),
            child: const Stack(
              alignment: Alignment.center,
              children: [
                Icon(
                  Icons.contactless_rounded,
                  size: 28,
                  color: Color(0xFF1E293B),
                ),
              ],
            ),
          ),
          const Positioned(
            top: 2,
            right: 2,
            child: Icon(
              Icons.auto_awesome_rounded,
              size: 15,
              color: Color(0xFFF59E0B),
            ),
          ),
          const Positioned(
            bottom: 3,
            left: 3,
            child: Icon(
              Icons.star_rounded,
              size: 13,
              color: Color(0xFF10B981),
            ),
          ),
        ],
      ),
    );
  }

  Widget _glow(double size, double opacity) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: Colors.white.withValues(alpha: opacity),
      ),
    );
  }

  Widget _awardBanner() {
    final claimed = _store.claimedAward;
    return Material(
      color: Colors.transparent,
      child: InkWell(
        borderRadius: BorderRadius.circular(18),
        onTap: () => _open(WalletSubView.awards),
        child: Ink(
          decoration: BoxDecoration(
            gradient: const LinearGradient(
              colors: [Color(0xFFFEF3C7), Color(0xFFFFEDD5)],
            ),
            borderRadius: BorderRadius.circular(18),
            border: Border.all(color: YuniColors.peachBorder),
          ),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
            child: Row(
              children: [
                Container(
                  width: 38,
                  height: 38,
                  decoration: BoxDecoration(
                    color: Colors.white.withValues(alpha: 0.72),
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(
                    Icons.emoji_events_rounded,
                    size: 20,
                    color: Color(0xFFB45309),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        claimed == null ? 'AWARD READY' : 'AWARD CLAIMED',
                        style: const TextStyle(
                          fontSize: 8.5,
                          fontWeight: FontWeight.w800,
                          letterSpacing: 1,
                          color: Color(0xFFC2410C),
                        ),
                      ),
                      const SizedBox(height: 2),
                      const Text(
                        'Robotics club award',
                        style: TextStyle(
                          fontSize: 13.5,
                          fontWeight: FontWeight.w800,
                          color: YuniColors.ink,
                        ),
                      ),
                      Text(
                        claimed == null
                            ? 'Choose 50 pts or 5,000 MMK'
                            : 'In your wallet · $claimed',
                        style: const TextStyle(
                          fontSize: 10.5,
                          color: YuniColors.mutedInk,
                        ),
                      ),
                    ],
                  ),
                ),
                const Icon(
                  Icons.chevron_right_rounded,
                  size: 20,
                  color: Color(0xFFB45309),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  // ---------------------------------------------------------------------------
  // Sub-view chrome
  // ---------------------------------------------------------------------------

  Widget _subView(BuildContext context, WalletSubView view) {
    final (eyebrow, title, subtitle) = _metaFor(view);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(8, 6, 14, 0),
          child: Row(
            children: [
              Material(
                color: Colors.transparent,
                child: InkWell(
                  borderRadius: BorderRadius.circular(12),
                  onTap: _back,
                  child: const Padding(
                    padding: EdgeInsets.symmetric(
                      horizontal: 8,
                      vertical: 8,
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(
                          Icons.arrow_back_ios_new_rounded,
                          size: 13,
                          color: YuniColors.forest,
                        ),
                        SizedBox(width: 5),
                        Text(
                          'Back to Wallet',
                          style: TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w800,
                            color: YuniColors.forest,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
              const Spacer(),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 9,
                  vertical: 6,
                ),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(99),
                  border: Border.all(color: YuniColors.line),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(
                      Icons.bolt_rounded,
                      size: 14,
                      color: Color(0xFFB45309),
                    ),
                    const SizedBox(width: 2),
                    Text(
                      '${_store.points} pts',
                      style: const TextStyle(
                        fontSize: 11.5,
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
        Expanded(
          child: ListView(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 100),
            children: [
              Text(
                eyebrow,
                style: const TextStyle(
                  fontSize: 9.5,
                  fontWeight: FontWeight.w800,
                  letterSpacing: 1.4,
                  color: YuniColors.forest,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                title,
                style: const TextStyle(
                  fontSize: 24,
                  fontWeight: FontWeight.w800,
                  letterSpacing: -0.6,
                  color: YuniColors.ink,
                ),
              ),
              const SizedBox(height: 3),
              Text(
                subtitle,
                style: const TextStyle(
                  fontSize: 12.5,
                  color: YuniColors.mutedInk,
                ),
              ),
              const SizedBox(height: 16),
              ..._contentFor(view),
            ],
          ),
        ),
      ],
    );
  }

  (String, String, String) _metaFor(WalletSubView view) {
    switch (view) {
      case WalletSubView.money:
        return (
          'DEMO MONEY',
          'Payments',
          'Pay for campus essentials with demo money.',
        );
      case WalletSubView.points:
        return (
          'SCHOOL POINTS',
          'My points',
          'Earn, hold and spend points across campus.',
        );
      case WalletSubView.exchange:
        return (
          'POINTS → MMK',
          'Exchange',
          'Turn points into demo money instantly.',
        );
      case WalletSubView.history:
        return (
          'LEDGER',
          'Activity',
          'Every credit and debit, newest first.',
        );
      case WalletSubView.tickets:
        return (
          'ENTRY PASSES',
          'My tickets',
          'Your QR passes for registered events.',
        );
      case WalletSubView.awards:
        return (
          'RECOGNITION',
          'Awards',
          'Competition prizes ready to claim.',
        );
      case WalletSubView.rewards:
        return (
          'REDEEM',
          'Rewards',
          'Redeem perks and collect pickup passes.',
        );
      case WalletSubView.widgets:
        return (
          'HOME SCREEN',
          'Phone widgets',
          'Preview Yuni widgets on your phone.',
        );
    }
  }

  List<Widget> _contentFor(WalletSubView view) {
    switch (view) {
      case WalletSubView.money:
        return _moneyContent();
      case WalletSubView.points:
        return _pointsContent();
      case WalletSubView.exchange:
        return _exchangeContent();
      case WalletSubView.history:
        return _historyContent();
      case WalletSubView.tickets:
        return _ticketsContent();
      case WalletSubView.awards:
        return _awardsContent();
      case WalletSubView.rewards:
        return _rewardsContent();
      case WalletSubView.widgets:
        return _widgetsContent();
    }
  }

  // ---------------------------------------------------------------------------
  // Payments
  // ---------------------------------------------------------------------------

  List<Widget> _moneyContent() {
    final after = _store.moneyMmk >= 1500 ? _store.moneyMmk - 1500 : 0;
    return [
      Container(
        padding: const EdgeInsets.all(16),
        decoration: _cardDecoration(),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(
                  width: 46,
                  height: 46,
                  decoration: BoxDecoration(
                    gradient: const LinearGradient(
                      colors: [Color(0xFFF0FDF4), YuniColors.mintBg],
                    ),
                    borderRadius: BorderRadius.circular(14),
                    border: Border.all(color: YuniColors.mintBorder),
                  ),
                  child: const Icon(
                    Icons.developer_board_rounded,
                    size: 22,
                    color: YuniColors.forest,
                  ),
                ),
                const SizedBox(width: 12),
                const Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Breadboard · electronics kit',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.w800,
                          color: YuniColors.ink,
                        ),
                      ),
                      SizedBox(height: 2),
                      Text(
                        'Campus shop · Block B',
                        style: TextStyle(
                          fontSize: 11,
                          color: YuniColors.mutedInk,
                        ),
                      ),
                    ],
                  ),
                ),
                const Column(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Text(
                      '1,500',
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w800,
                        color: YuniColors.ink,
                      ),
                    ),
                    Text(
                      'MMK',
                      style: TextStyle(
                        fontSize: 9.5,
                        fontWeight: FontWeight.w700,
                        color: YuniColors.mutedInk,
                      ),
                    ),
                  ],
                ),
              ],
            ),
            const SizedBox(height: 14),
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: YuniColors.paper,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: YuniColors.line),
              ),
              child: Column(
                children: [
                  _kvRow(
                    'Demo money balance',
                    '${_fmtMmk(_store.moneyMmk)} MMK',
                  ),
                  const SizedBox(height: 7),
                  _kvRow(
                    'After payment',
                    '${_fmtMmk(after)} MMK',
                    valueColor: YuniColors.mutedInk,
                  ),
                ],
              ),
            ),
            const SizedBox(height: 14),
            SizedBox(
              width: double.infinity,
              child: FilledButton.icon(
                onPressed: () {
                  final message = _store.payCampusShop();
                  _snack(message);
                },
                icon: const Icon(Icons.payments_rounded, size: 17),
                label: const Text('Pay 1,500 MMK'),
                style: FilledButton.styleFrom(
                  padding: const EdgeInsets.symmetric(vertical: 13),
                ),
              ),
            ),
            const SizedBox(height: 9),
            const Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(
                  Icons.lock_outline_rounded,
                  size: 12,
                  color: YuniColors.mutedInk,
                ),
                SizedBox(width: 4),
                Text(
                  'Demo checkout · no real money moves',
                  style: TextStyle(
                    fontSize: 10.5,
                    color: YuniColors.mutedInk,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
      const SizedBox(height: 18),
      Text('Recent activity', style: Theme.of(context).textTheme.titleMedium),
      const SizedBox(height: 8),
      _LedgerCard(entries: _store.ledger.take(3).toList()),
    ];
  }

  // ---------------------------------------------------------------------------
  // My points
  // ---------------------------------------------------------------------------

  List<Widget> _pointsContent() {
    final total = _store.points + _store.pointsOnHold;
    return [
      Container(
        padding: const EdgeInsets.fromLTRB(14, 16, 14, 14),
        decoration: _cardDecoration(),
        child: Column(
          children: [
            Row(
              children: [
                Expanded(
                  child: _PointStat(
                    label: 'Available',
                    value: '${_store.points}',
                    suffix: 'pts',
                  ),
                ),
                Container(width: 1, height: 38, color: YuniColors.line),
                Expanded(
                  child: _PointStat(
                    label: 'On hold',
                    value: '${_store.pointsOnHold}',
                    suffix: 'pts',
                  ),
                ),
                Container(width: 1, height: 38, color: YuniColors.line),
                Expanded(
                  child: _PointStat(
                    label: 'Total',
                    value: '$total',
                    suffix: 'pts',
                  ),
                ),
              ],
            ),
            const SizedBox(height: 14),
            Container(
              padding: const EdgeInsets.all(11),
              decoration: BoxDecoration(
                gradient: const LinearGradient(
                  colors: [Color(0xFFF0FDF4), YuniColors.mintBg],
                ),
                borderRadius: BorderRadius.circular(13),
                border: Border.all(color: YuniColors.mintBorder),
              ),
              child: const Row(
                children: [
                  Icon(
                    Icons.bolt_rounded,
                    size: 15,
                    color: Color(0xFFB45309),
                  ),
                  SizedBox(width: 6),
                  Expanded(
                    child: Text(
                      'Points on hold are refundable — return gear to release them.',
                      style: TextStyle(
                        fontSize: 10.5,
                        height: 1.35,
                        color: YuniColors.ink,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
      const SizedBox(height: 14),
      _ToolsGrid(
        items: [
          _ToolItem(
            'Exchange',
            Icons.swap_horiz_rounded,
            const Color(0xFFE0F2FE),
            const Color(0xFF0369A1),
            () => _open(WalletSubView.exchange),
          ),
          _ToolItem(
            'Rewards',
            Icons.card_giftcard_rounded,
            const Color(0xFFFCE7F3),
            const Color(0xFFBE185D),
            () => _open(WalletSubView.rewards),
          ),
          _ToolItem(
            'Gear holds',
            Icons.memory_rounded,
            const Color(0xFFE0E7FF),
            const Color(0xFF4338CA),
            widget.onOpenGear,
          ),
        ],
      ),
      const SizedBox(height: 16),
      Container(
        padding: const EdgeInsets.all(15),
        decoration: _cardDecoration(),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Ways to earn',
              style: TextStyle(
                fontSize: 13.5,
                fontWeight: FontWeight.w800,
                color: YuniColors.ink,
              ),
            ),
            const SizedBox(height: 10),
            _earnRow(
              Icons.event_available_rounded,
              'Join campus events',
              'Registration fees never touch your points.',
            ),
            _earnRow(
              Icons.assignment_return_rounded,
              'Return a gear kit',
              'Holds come straight back to your balance.',
            ),
            _earnRow(
              Icons.emoji_events_rounded,
              'Claim club awards',
              'One competition award per season.',
            ),
          ],
        ),
      ),
    ];
  }

  Widget _earnRow(IconData icon, String title, String body) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 30,
            height: 30,
            decoration: const BoxDecoration(
              color: YuniColors.mintBg,
              shape: BoxShape.circle,
            ),
            child: Icon(icon, size: 15, color: YuniColors.forest),
          ),
          const SizedBox(width: 9),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: const TextStyle(
                    fontSize: 11.5,
                    fontWeight: FontWeight.w800,
                    color: YuniColors.ink,
                  ),
                ),
                Text(
                  body,
                  style: const TextStyle(
                    fontSize: 10.5,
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

  // ---------------------------------------------------------------------------
  // Exchange
  // ---------------------------------------------------------------------------

  List<Widget> _exchangeContent() {
    return [
      Container(
        padding: const EdgeInsets.all(18),
        decoration: _cardDecoration(),
        child: Column(
          children: [
            Row(
              children: [
                const Expanded(
                  child: _ExchangeBox(
                    label: 'YOU SPEND',
                    value: '20 pts',
                    icon: Icons.bolt_rounded,
                    start: Color(0xFFF0FDF4),
                    end: Color(0xFFDCFCE7),
                    border: YuniColors.mintBorder,
                    fg: Color(0xFF047857),
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 8),
                  child: Container(
                    width: 34,
                    height: 34,
                    decoration: const BoxDecoration(
                      color: YuniColors.forest,
                      shape: BoxShape.circle,
                    ),
                    child: const Icon(
                      Icons.swap_horiz_rounded,
                      size: 18,
                      color: Colors.white,
                    ),
                  ),
                ),
                const Expanded(
                  child: _ExchangeBox(
                    label: 'YOU GET',
                    value: '1,000 MMK',
                    icon: Icons.payments_rounded,
                    start: Color(0xFFFFF7ED),
                    end: Color(0xFFFFEDD5),
                    border: YuniColors.peachBorder,
                    fg: Color(0xFFB45309),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: YuniColors.paper,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: YuniColors.line),
              ),
              child: Column(
                children: [
                  _kvRow('Available points', '${_fmtMmk(_store.points)} pts'),
                  const SizedBox(height: 7),
                  _kvRow(
                    'Demo money',
                    '${_fmtMmk(_store.moneyMmk)} MMK',
                  ),
                ],
              ),
            ),
            const SizedBox(height: 14),
            SizedBox(
              width: double.infinity,
              child: FilledButton.icon(
                onPressed: () {
                  final message = _store.exchangePointsToMmk();
                  _snack(message);
                },
                icon: const Icon(Icons.swap_horiz_rounded, size: 17),
                label: const Text('Exchange 20 pts'),
                style: FilledButton.styleFrom(
                  padding: const EdgeInsets.symmetric(vertical: 13),
                ),
              ),
            ),
            const SizedBox(height: 8),
            const Text(
              'Fixed demo rate · 20 pts = 1,000 MMK',
              style: TextStyle(fontSize: 10.5, color: YuniColors.mutedInk),
            ),
          ],
        ),
      ),
      const SizedBox(height: 14),
      Container(
        padding: const EdgeInsets.all(13),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: YuniColors.line),
        ),
        child: const Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Icon(
              Icons.receipt_long_outlined,
              size: 16,
              color: YuniColors.mutedInk,
            ),
            SizedBox(width: 8),
            Expanded(
              child: Text(
                'Each exchange posts one combined ledger row so the activity list stays clean.',
                style: TextStyle(
                  fontSize: 11,
                  height: 1.4,
                  color: YuniColors.mutedInk,
                ),
              ),
            ),
          ],
        ),
      ),
    ];
  }

  // ---------------------------------------------------------------------------
  // Activity
  // ---------------------------------------------------------------------------

  List<Widget> _historyContent() {
    return [
      Row(
        children: [
          Text(
            '${_store.ledger.length} transactions',
            style: const TextStyle(
              fontSize: 11.5,
              fontWeight: FontWeight.w700,
              color: YuniColors.mutedInk,
            ),
          ),
          const Spacer(),
          const Icon(
            Icons.sort_rounded,
            size: 15,
            color: YuniColors.mutedInk,
          ),
          const SizedBox(width: 3),
          const Text(
            'Newest first',
            style: TextStyle(
              fontSize: 10.5,
              color: YuniColors.mutedInk,
            ),
          ),
        ],
      ),
      const SizedBox(height: 8),
      _LedgerCard(entries: _store.ledger),
    ];
  }

  // ---------------------------------------------------------------------------
  // My tickets
  // ---------------------------------------------------------------------------

  List<Widget> _ticketsContent() {
    final ticketed = _store.events
        .where((e) => _store.registeredEventIds.contains(e.id))
        .toList();
    if (ticketed.isEmpty) {
      return [
        _EmptyCard(
          icon: Icons.confirmation_num_outlined,
          title: 'No tickets yet',
          body:
              'Register for a campus event and your QR pass appears here instantly.',
          actionLabel: 'Browse events',
          onAction: () => widget.onNavigate(YuniTab.events),
        ),
      ];
    }
    return [
      for (final event in ticketed)
        Padding(
          padding: const EdgeInsets.only(bottom: 12),
          child: _TicketCard(
            event: event,
            code: _store.ticketCodeFor(event.id),
          ),
        ),
      const SizedBox(height: 2),
      const Center(
        child: Text(
          'Show the QR at the door · passes stay in this wallet',
          textAlign: TextAlign.center,
          style: TextStyle(fontSize: 10.5, color: YuniColors.mutedInk),
        ),
      ),
    ];
  }

  // ---------------------------------------------------------------------------
  // Awards
  // ---------------------------------------------------------------------------

  List<Widget> _awardsContent() {
    final claimed = _store.claimedAward;
    return [
      Container(
        padding: const EdgeInsets.all(18),
        decoration: BoxDecoration(
          gradient: const LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [Color(0xFFFEF3C7), Color(0xFFFFEDD5)],
          ),
          borderRadius: BorderRadius.circular(22),
          border: Border.all(color: YuniColors.peachBorder),
          boxShadow: [
            BoxShadow(
              color: const Color(0xFFB45309).withValues(alpha: 0.12),
              blurRadius: 20,
              offset: const Offset(0, 10),
            ),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(
                  width: 56,
                  height: 56,
                  decoration: BoxDecoration(
                    color: Colors.white.withValues(alpha: 0.65),
                    shape: BoxShape.circle,
                    border: Border.all(
                      color: Colors.white.withValues(alpha: 0.9),
                    ),
                  ),
                  child: const Icon(
                    Icons.emoji_events_rounded,
                    size: 28,
                    color: Color(0xFFB45309),
                  ),
                ),
                const SizedBox(width: 12),
                const Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'MIIT ROBOTICS CLUB · SEASON 3',
                        style: TextStyle(
                          fontSize: 8.5,
                          fontWeight: FontWeight.w800,
                          letterSpacing: 0.8,
                          color: Color(0xFFC2410C),
                        ),
                      ),
                      SizedBox(height: 3),
                      Text(
                        'Robotics club award',
                        style: TextStyle(
                          fontSize: 17,
                          fontWeight: FontWeight.w800,
                          letterSpacing: -0.3,
                          color: YuniColors.ink,
                        ),
                      ),
                      SizedBox(height: 2),
                      Text(
                        'Runner-up · campus rover track',
                        style: TextStyle(
                          fontSize: 11,
                          color: YuniColors.mutedInk,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 14),
            Container(
              padding: const EdgeInsets.all(11),
              decoration: BoxDecoration(
                color: Colors.white.withValues(alpha: 0.58),
                borderRadius: BorderRadius.circular(13),
              ),
              child: const Row(
                children: [
                  Icon(
                    Icons.stars_rounded,
                    size: 16,
                    color: Color(0xFFB45309),
                  ),
                  SizedBox(width: 7),
                  Expanded(
                    child: Text(
                      'Choose points or demo money. You can claim this award once.',
                      style: TextStyle(
                        fontSize: 11,
                        height: 1.4,
                        color: YuniColors.ink,
                      ),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 14),
            if (claimed == null)
              Row(
                children: [
                  Expanded(
                    child: FilledButton(
                      onPressed: () {
                        final message = _store.claimClubAward(asPoints: true);
                        _snack(message);
                      },
                      style: FilledButton.styleFrom(
                        padding: const EdgeInsets.symmetric(vertical: 12),
                      ),
                      child: const Text('Claim 50 pts'),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: OutlinedButton(
                      onPressed: () {
                        final message =
                            _store.claimClubAward(asPoints: false);
                        _snack(message);
                      },
                      style: OutlinedButton.styleFrom(
                        padding: const EdgeInsets.symmetric(vertical: 12),
                        backgroundColor: Colors.white.withValues(alpha: 0.65),
                      ),
                      child: const Text('Claim 5,000 MMK'),
                    ),
                  ),
                ],
              )
            else
              Container(
                padding: const EdgeInsets.all(11),
                decoration: BoxDecoration(
                  color: YuniColors.mintBg,
                  borderRadius: BorderRadius.circular(13),
                  border: Border.all(color: YuniColors.mintBorder),
                ),
                child: Row(
                  children: [
                    const Icon(
                      Icons.check_circle_rounded,
                      size: 17,
                      color: Color(0xFF047857),
                    ),
                    const SizedBox(width: 7),
                    Expanded(
                      child: Text(
                        'Claimed · $claimed — already in your wallet.',
                        style: const TextStyle(
                          fontSize: 11.5,
                          fontWeight: FontWeight.w700,
                          color: Color(0xFF047857),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
          ],
        ),
      ),
      const SizedBox(height: 16),
      Container(
        padding: const EdgeInsets.all(15),
        decoration: _cardDecoration(),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'How awards work',
              style: TextStyle(
                fontSize: 13.5,
                fontWeight: FontWeight.w800,
                color: YuniColors.ink,
              ),
            ),
            const SizedBox(height: 9),
            _awardRule('Coordinators issue awards after each campus season.'),
            _awardRule('Claim once — points or demo money, your choice.'),
            _awardRule('Credits land in the wallet ledger immediately.'),
          ],
        ),
      ),
    ];
  }

  Widget _awardRule(String text) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 7),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            margin: const EdgeInsets.only(top: 5),
            width: 5,
            height: 5,
            decoration: const BoxDecoration(
              color: YuniColors.emerald,
              shape: BoxShape.circle,
            ),
          ),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              text,
              style: const TextStyle(
                fontSize: 11,
                height: 1.4,
                color: YuniColors.mutedInk,
              ),
            ),
          ),
        ],
      ),
    );
  }

  // ---------------------------------------------------------------------------
  // Rewards
  // ---------------------------------------------------------------------------

  List<Widget> _rewardsContent() {
    return [
      for (var i = 0; i < _store.rewards.length; i++)
        Padding(
          padding: const EdgeInsets.only(bottom: 10),
          child: _RewardCard(
            reward: _store.rewards[i],
            palette: _walletPalettes[i % _walletPalettes.length],
            onRedeem: () {
              final message = _store.redeemReward(_store.rewards[i].id);
              _snack(message);
            },
          ),
        ),
      if (_store.redeemedRewardIds.isNotEmpty) ...[
        const SizedBox(height: 8),
        Text(
          'Pickup passes',
          style: Theme.of(context).textTheme.titleMedium,
        ),
        const SizedBox(height: 8),
        Container(
          decoration: _cardDecoration(),
          child: Column(
            children: [
              for (var i = 0;
                  i < _store.redeemedRewardIds.length;
                  i++) ...[
                if (i > 0)
                  const Divider(
                    height: 1,
                    indent: 60,
                    color: YuniColors.line,
                  ),
                Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 13,
                    vertical: 11,
                  ),
                  child: Row(
                    children: [
                      Container(
                        width: 36,
                        height: 36,
                        decoration: BoxDecoration(
                          color: YuniColors.lilacBg,
                          borderRadius: BorderRadius.circular(11),
                        ),
                        child: const Icon(
                          Icons.qr_code_2_rounded,
                          size: 18,
                          color: Color(0xFF6D28D9),
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              _store.pickupPassFor(i),
                              style: const TextStyle(
                                fontSize: 13,
                                fontWeight: FontWeight.w800,
                                letterSpacing: 0.8,
                                color: YuniColors.ink,
                              ),
                            ),
                            Text(
                              '${_rewardName(_store.redeemedRewardIds[i])} · pickup',
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(
                                fontSize: 10.5,
                                color: YuniColors.mutedInk,
                              ),
                            ),
                          ],
                        ),
                      ),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 7,
                          vertical: 3,
                        ),
                        decoration: BoxDecoration(
                          color: YuniColors.mintBg,
                          borderRadius: BorderRadius.circular(99),
                        ),
                        child: const Text(
                          'Ready',
                          style: TextStyle(
                            fontSize: 9.5,
                            fontWeight: FontWeight.w800,
                            color: Color(0xFF047857),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ],
          ),
        ),
      ] else
        Container(
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: YuniColors.line),
          ),
          child: const Row(
            children: [
              Icon(
                Icons.local_mall_outlined,
                size: 17,
                color: YuniColors.mutedInk,
              ),
              SizedBox(width: 8),
              Expanded(
                child: Text(
                  'No pickup passes yet — redeem a perk above to create one.',
                  style: TextStyle(
                    fontSize: 11,
                    color: YuniColors.mutedInk,
                  ),
                ),
              ),
            ],
          ),
        ),
      const SizedBox(height: 10),
      const Center(
        child: Text(
          'Pickup passes are issued in order: YU-1001, YU-1002, …',
          style: TextStyle(fontSize: 10.5, color: YuniColors.mutedInk),
        ),
      ),
    ];
  }

  String _rewardName(String id) {
    for (final reward in _store.rewards) {
      if (reward.id == id) return reward.name;
    }
    return 'Campus perk';
  }

  // ---------------------------------------------------------------------------
  // Phone widgets
  // ---------------------------------------------------------------------------

  List<Widget> _widgetsContent() {
    return [
      Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          gradient: const LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [YuniColors.emeraldDark, Color(0xFF1D4B3B), YuniColors.teal],
          ),
          borderRadius: BorderRadius.circular(26),
          boxShadow: [
            BoxShadow(
              color: YuniColors.emeraldDark.withValues(alpha: 0.32),
              blurRadius: 22,
              offset: const Offset(0, 10),
            ),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        '09:41',
                        style: TextStyle(
                          fontSize: 38,
                          height: 1.0,
                          fontWeight: FontWeight.w800,
                          letterSpacing: -1.4,
                          color: Colors.white,
                        ),
                      ),
                      SizedBox(height: 4),
                      Text(
                        'Thursday, 4 Dec',
                        style: TextStyle(
                          fontSize: 11,
                          color: Color(0xFFA7F3D0),
                        ),
                      ),
                    ],
                  ),
                ),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 9,
                    vertical: 5,
                  ),
                  decoration: BoxDecoration(
                    color: Colors.white.withValues(alpha: 0.12),
                    borderRadius: BorderRadius.circular(99),
                    border: Border.all(
                      color: Colors.white.withValues(alpha: 0.16),
                    ),
                  ),
                  child: const Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(
                        Icons.bolt_rounded,
                        size: 12,
                        color: YuniColors.amberSoft,
                      ),
                      SizedBox(width: 3),
                      Text(
                        'Campus mode',
                        style: TextStyle(
                          fontSize: 9.5,
                          fontWeight: FontWeight.w700,
                          color: Colors.white,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            const _WidgetCard(
              eyebrow: 'NEXT EVENT',
              title: 'Rooftop Robotics Jam',
              detail: '12 Dec · MIIT engineering lab',
              start: Color(0xFFF0FDF4),
              end: Color(0xFFDCFCE7),
              border: YuniColors.mintBorder,
              fg: Color(0xFF047857),
            ),
            const SizedBox(height: 10),
            Row(
              children: [
                Expanded(
                  child: _WidgetCard(
                    eyebrow: 'POINTS',
                    title: '${_fmtMmk(_store.points)} pts',
                    detail: 'Available now',
                    start: const Color(0xFFFFF7ED),
                    end: const Color(0xFFFFEDD5),
                    border: YuniColors.peachBorder,
                    fg: const Color(0xFFB45309),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: _WidgetCard(
                    eyebrow: 'ON HOLD',
                    title: '${_fmtMmk(_store.pointsOnHold)} pts',
                    detail: 'Refundable',
                    start: const Color(0xFFF5F3FF),
                    end: const Color(0xFFEDE9FE),
                    border: YuniColors.lilacBorder,
                    fg: const Color(0xFF6D28D9),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 10),
            _WidgetCard(
              eyebrow: 'GEAR DUE',
              title: _loanedGearLabel(),
              detail: 'Tap to open the gear library',
              start: const Color(0xFFECFDF5),
              end: const Color(0xFFD1FAE5),
              border: const Color(0xFFA7F3D0),
              fg: const Color(0xFF047857),
              onTap: widget.onOpenGear,
            ),
          ],
        ),
      ),
      const SizedBox(height: 16),
      Container(
        padding: const EdgeInsets.all(15),
        decoration: _cardDecoration(),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Add to your home screen',
              style: TextStyle(
                fontSize: 13.5,
                fontWeight: FontWeight.w800,
                color: YuniColors.ink,
              ),
            ),
            const SizedBox(height: 5),
            const Text(
              'This is a live preview. Points, holds and the next event update as you use the demo wallet.',
              style: TextStyle(
                fontSize: 11.5,
                height: 1.45,
                color: YuniColors.mutedInk,
              ),
            ),
            const SizedBox(height: 10),
            Row(
              children: [
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 8,
                    vertical: 4,
                  ),
                  decoration: BoxDecoration(
                    color: YuniColors.mintBg,
                    borderRadius: BorderRadius.circular(99),
                  ),
                  child: const Text(
                    'LIVE PREVIEW',
                    style: TextStyle(
                      fontSize: 8.5,
                      fontWeight: FontWeight.w800,
                      letterSpacing: 0.6,
                      color: Color(0xFF047857),
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                const Expanded(
                  child: Text(
                    'No native setup required for the hackathon demo.',
                    style: TextStyle(
                      fontSize: 10.5,
                      color: YuniColors.mutedInk,
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    ];
  }

  String _loanedGearLabel() {
    for (final item in _store.gear) {
      if (_store.loanedGearIds.contains(item.id)) return item.name;
    }
    return 'No kit checked out';
  }

  // ---------------------------------------------------------------------------
  // Shared bits
  // ---------------------------------------------------------------------------

  BoxDecoration _cardDecoration() {
    return BoxDecoration(
      color: Colors.white,
      borderRadius: BorderRadius.circular(20),
      border: Border.all(color: YuniColors.line),
      boxShadow: [
        BoxShadow(
          color: YuniColors.ink.withValues(alpha: 0.05),
          blurRadius: 16,
          offset: const Offset(0, 6),
        ),
      ],
    );
  }

  Widget _kvRow(String label, String value, {Color? valueColor}) {
    return Row(
      children: [
        Expanded(
          child: Text(
            label,
            style: const TextStyle(
              fontSize: 11.5,
              color: YuniColors.mutedInk,
            ),
          ),
        ),
        Text(
          value,
          style: TextStyle(
            fontSize: 11.5,
            fontWeight: FontWeight.w800,
            color: valueColor ?? YuniColors.ink,
          ),
        ),
      ],
    );
  }

  void _snack(String message) {
    final messenger = ScaffoldMessenger.of(context);
    messenger
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          behavior: SnackBarBehavior.floating,
          backgroundColor: YuniColors.emeraldDark,
          margin: const EdgeInsets.fromLTRB(16, 0, 16, 96),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(14),
          ),
          content: Row(
            children: [
              const Icon(
                Icons.check_circle_rounded,
                color: Color(0xFF6EE7B7),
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

// -----------------------------------------------------------------------------
// Support widgets
// -----------------------------------------------------------------------------

class _PulseDot extends StatelessWidget {
  const _PulseDot();

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 5,
      height: 5,
      decoration: const BoxDecoration(
        color: Color(0xFF6EE7B7),
        shape: BoxShape.circle,
      ),
    );
  }
}

class _SectionHeader extends StatelessWidget {
  final String title;
  final String? action;
  final VoidCallback? onAction;

  const _SectionHeader({required this.title, this.action, this.onAction});

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Text(title, style: Theme.of(context).textTheme.titleMedium),
        const Spacer(),
        if (action != null)
          InkWell(
            borderRadius: BorderRadius.circular(8),
            onTap: onAction,
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 3),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    action!,
                    style: const TextStyle(
                      fontSize: 11.5,
                      fontWeight: FontWeight.w800,
                      color: YuniColors.forest,
                    ),
                  ),
                  const Icon(
                    Icons.chevron_right_rounded,
                    size: 15,
                    color: YuniColors.forest,
                  ),
                ],
              ),
            ),
          ),
      ],
    );
  }
}

class _ToolItem {
  final String label;
  final IconData icon;
  final Color bg;
  final Color fg;
  final VoidCallback onTap;

  const _ToolItem(this.label, this.icon, this.bg, this.fg, this.onTap);
}

class _ToolsGrid extends StatelessWidget {
  final List<_ToolItem> items;

  const _ToolsGrid({required this.items});

  @override
  Widget build(BuildContext context) {
    final columns = items.length >= 4 ? 4 : items.length;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: const Color(0xFFE2E8E4)),
        boxShadow: [
          BoxShadow(
            color: YuniColors.ink.withValues(alpha: 0.06),
            blurRadius: 16,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      child: GridView.builder(
        padding: EdgeInsets.zero,
        shrinkWrap: true,
        physics: const NeverScrollableScrollPhysics(),
        itemCount: items.length,
        gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
          crossAxisCount: columns,
          childAspectRatio: columns == 3 ? 1.05 : 0.92,
          mainAxisSpacing: 4,
        ),
        itemBuilder: (_, i) {
          final item = items[i];
          return InkWell(
            onTap: item.onTap,
            borderRadius: BorderRadius.circular(14),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Container(
                  width: 38,
                  height: 38,
                  decoration: BoxDecoration(
                    color: item.bg,
                    borderRadius: BorderRadius.circular(12),
                    boxShadow: [
                      BoxShadow(
                        color: item.fg.withValues(alpha: 0.14),
                        blurRadius: 6,
                        offset: const Offset(0, 3),
                      ),
                    ],
                  ),
                  child: Icon(item.icon, size: 20, color: item.fg),
                ),
                const SizedBox(height: 5),
                Text(
                  item.label,
                  textAlign: TextAlign.center,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.w600,
                    color: Color(0xFF34443B),
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}

class _QuickChip extends StatelessWidget {
  final IconData icon;
  final String label;
  final VoidCallback onTap;

  const _QuickChip({
    required this.icon,
    required this.label,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.white,
      borderRadius: BorderRadius.circular(99),
      child: InkWell(
        borderRadius: BorderRadius.circular(99),
        onTap: onTap,
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 9),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(99),
            border: Border.all(color: YuniColors.line),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(icon, size: 15, color: YuniColors.forest),
              const SizedBox(width: 5),
              Text(
                label,
                style: const TextStyle(
                  fontSize: 11.5,
                  fontWeight: FontWeight.w600,
                  color: YuniColors.ink,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _LedgerCard extends StatelessWidget {
  final List<LedgerEntry> entries;

  const _LedgerCard({required this.entries});

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: YuniColors.line),
        boxShadow: [
          BoxShadow(
            color: YuniColors.ink.withValues(alpha: 0.05),
            blurRadius: 16,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      child: Column(
        children: [
          for (var i = 0; i < entries.length; i++) ...[
            if (i > 0)
              const Divider(height: 1, indent: 62, color: YuniColors.line),
            _LedgerRow(entry: entries[i]),
          ],
        ],
      ),
    );
  }
}

class _LedgerRow extends StatelessWidget {
  final LedgerEntry entry;

  const _LedgerRow({required this.entry});

  @override
  Widget build(BuildContext context) {
    final credit = entry.isCredit;
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 13, vertical: 11),
      child: Row(
        children: [
          Container(
            width: 34,
            height: 34,
            decoration: BoxDecoration(
              color: credit ? YuniColors.mintBg : YuniColors.peachBg,
              borderRadius: BorderRadius.circular(11),
            ),
            child: Icon(
              credit
                  ? Icons.south_west_rounded
                  : Icons.north_east_rounded,
              size: 16,
              color: credit
                  ? const Color(0xFF047857)
                  : const Color(0xFFC2410C),
            ),
          ),
          const SizedBox(width: 11),
          Expanded(
            child: Text(
              entry.label,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(
                fontSize: 12.5,
                fontWeight: FontWeight.w700,
                color: YuniColors.ink,
              ),
            ),
          ),
          const SizedBox(width: 8),
          Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Text(
                entry.amountDisplay,
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w800,
                  color: credit ? const Color(0xFF047857) : YuniColors.ink,
                ),
              ),
              Text(
                credit ? 'Credit' : 'Debit',
                style: const TextStyle(
                  fontSize: 9,
                  color: YuniColors.mutedInk,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _PointStat extends StatelessWidget {
  final String label;
  final String value;
  final String suffix;

  const _PointStat({
    required this.label,
    required this.value,
    required this.suffix,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Text(
          label,
          style: const TextStyle(
            fontSize: 9.5,
            fontWeight: FontWeight.w800,
            letterSpacing: 0.7,
            color: YuniColors.mutedInk,
          ),
        ),
        const SizedBox(height: 4),
        FittedBox(
          fit: BoxFit.scaleDown,
          child: RichText(
            text: TextSpan(
              text: value,
              style: const TextStyle(
                fontSize: 19,
                fontWeight: FontWeight.w800,
                letterSpacing: -0.4,
                color: YuniColors.ink,
              ),
              children: [
                TextSpan(
                  text: ' $suffix',
                  style: const TextStyle(
                    fontSize: 9.5,
                    fontWeight: FontWeight.w700,
                    color: YuniColors.mutedInk,
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}

class _ExchangeBox extends StatelessWidget {
  final String label;
  final String value;
  final IconData icon;
  final Color start;
  final Color end;
  final Color border;
  final Color fg;

  const _ExchangeBox({
    required this.label,
    required this.value,
    required this.icon,
    required this.start,
    required this.end,
    required this.border,
    required this.fg,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        gradient: LinearGradient(colors: [start, end]),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, size: 16, color: fg),
          const SizedBox(height: 7),
          Text(
            label,
            style: const TextStyle(
              fontSize: 8.5,
              fontWeight: FontWeight.w800,
              letterSpacing: 0.7,
              color: YuniColors.mutedInk,
            ),
          ),
          const SizedBox(height: 2),
          FittedBox(
            fit: BoxFit.scaleDown,
            alignment: Alignment.centerLeft,
            child: Text(
              value,
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w800,
                letterSpacing: -0.3,
                color: fg,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _EmptyCard extends StatelessWidget {
  final IconData icon;
  final String title;
  final String body;
  final String actionLabel;
  final VoidCallback onAction;

  const _EmptyCard({
    required this.icon,
    required this.title,
    required this.body,
    required this.actionLabel,
    required this.onAction,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.fromLTRB(20, 26, 20, 22),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: YuniColors.line),
      ),
      child: Column(
        children: [
          Container(
            width: 52,
            height: 52,
            decoration: const BoxDecoration(
              color: YuniColors.mintBg,
              shape: BoxShape.circle,
            ),
            child: Icon(icon, size: 25, color: YuniColors.forest),
          ),
          const SizedBox(height: 12),
          Text(
            title,
            style: const TextStyle(
              fontSize: 15.5,
              fontWeight: FontWeight.w800,
              color: YuniColors.ink,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            body,
            textAlign: TextAlign.center,
            style: const TextStyle(
              fontSize: 12,
              height: 1.4,
              color: YuniColors.mutedInk,
            ),
          ),
          const SizedBox(height: 12),
          OutlinedButton(onPressed: onAction, child: Text(actionLabel)),
        ],
      ),
    );
  }
}

class _TicketCard extends StatelessWidget {
  final CampusEvent event;
  final String code;

  const _TicketCard({required this.event, required this.code});

  @override
  Widget build(BuildContext context) {
    final fee = event.feeMmk == 0
        ? 'Free entry'
        : '${_fmtMmk(event.feeMmk)} MMK';
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: YuniColors.line),
        boxShadow: [
          BoxShadow(
            color: YuniColors.ink.withValues(alpha: 0.05),
            blurRadius: 16,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(14, 13, 14, 13),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 7,
                        vertical: 3,
                      ),
                      decoration: BoxDecoration(
                        color: YuniColors.mintBg,
                        borderRadius: BorderRadius.circular(99),
                      ),
                      child: Text(
                        event.type,
                        style: const TextStyle(
                          fontSize: 9.5,
                          fontWeight: FontWeight.w800,
                          color: YuniColors.forest,
                        ),
                      ),
                    ),
                    const Spacer(),
                    Text(
                      fee,
                      style: const TextStyle(
                        fontSize: 10.5,
                        fontWeight: FontWeight.w800,
                        color: YuniColors.mutedInk,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                Text(
                  event.title,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w800,
                    letterSpacing: -0.2,
                    color: YuniColors.ink,
                  ),
                ),
                const SizedBox(height: 4),
                Row(
                  children: [
                    const Icon(
                      Icons.schedule_rounded,
                      size: 12,
                      color: YuniColors.mutedInk,
                    ),
                    const SizedBox(width: 3),
                    Expanded(
                      child: Text(
                        '${event.date} · ${event.time}',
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
                const SizedBox(height: 2),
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
                        event.place,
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
              ],
            ),
          ),
          const _DashedLine(),
          Padding(
            padding: const EdgeInsets.all(14),
            child: Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(14),
                    border: Border.all(color: YuniColors.line),
                  ),
                  child: QrImageView(
                    data: code,
                    size: 104,
                    backgroundColor: Colors.white,
                  ),
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'ENTRY PASS',
                        style: TextStyle(
                          fontSize: 9,
                          fontWeight: FontWeight.w800,
                          letterSpacing: 1.2,
                          color: YuniColors.mutedInk,
                        ),
                      ),
                      const SizedBox(height: 3),
                      Text(
                        code,
                        style: const TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.w800,
                          letterSpacing: 1.4,
                          color: YuniColors.ink,
                        ),
                      ),
                      const SizedBox(height: 2),
                      const Text(
                        'Scan at the door',
                        style: TextStyle(
                          fontSize: 10.5,
                          color: YuniColors.mutedInk,
                        ),
                      ),
                      const SizedBox(height: 7),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 7,
                          vertical: 3,
                        ),
                        decoration: BoxDecoration(
                          color: YuniColors.mintBg,
                          borderRadius: BorderRadius.circular(99),
                        ),
                        child: const Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(
                              Icons.check_rounded,
                              size: 11,
                              color: Color(0xFF047857),
                            ),
                            SizedBox(width: 3),
                            Text(
                              'Ticket secured',
                              style: TextStyle(
                                fontSize: 9,
                                fontWeight: FontWeight.w800,
                                color: Color(0xFF047857),
                              ),
                            ),
                          ],
                        ),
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
  }
}

class _DashedLine extends StatelessWidget {
  const _DashedLine();

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: double.infinity,
      height: 1,
      child: CustomPaint(painter: _DashPainter()),
    );
  }
}

class _DashPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = YuniColors.line
      ..strokeWidth = 1.2;
    const dash = 5.0;
    const gap = 4.0;
    var x = 0.0;
    while (x < size.width) {
      canvas.drawLine(Offset(x, 0), Offset(x + dash, 0), paint);
      x += dash + gap;
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

class _RewardCard extends StatelessWidget {
  final RewardItem reward;
  final _WalletPalette palette;
  final VoidCallback onRedeem;

  const _RewardCard({
    required this.reward,
    required this.palette,
    required this.onRedeem,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(13),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: YuniColors.line),
        boxShadow: [
          BoxShadow(
            color: YuniColors.ink.withValues(alpha: 0.04),
            blurRadius: 12,
            offset: const Offset(0, 5),
          ),
        ],
      ),
      child: Row(
        children: [
          Container(
            width: 44,
            height: 44,
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: [palette.start, palette.end],
              ),
              borderRadius: BorderRadius.circular(13),
              border: Border.all(color: palette.border),
            ),
            child: Icon(
              Icons.card_giftcard_rounded,
              size: 21,
              color: palette.fg,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  reward.name,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w800,
                    color: YuniColors.ink,
                  ),
                ),
                const SizedBox(height: 2),
                Row(
                  children: [
                    const Icon(
                      Icons.place_outlined,
                      size: 11,
                      color: YuniColors.mutedInk,
                    ),
                    const SizedBox(width: 3),
                    Expanded(
                      child: Text(
                        reward.pickupPlace,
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
                const SizedBox(height: 3),
                Text(
                  '${reward.costPoints} pts',
                  style: const TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.w800,
                    color: Color(0xFFB45309),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 8),
          FilledButton(
            onPressed: onRedeem,
            style: FilledButton.styleFrom(
              backgroundColor: YuniColors.forest,
              padding: const EdgeInsets.symmetric(
                horizontal: 12,
                vertical: 9,
              ),
              textStyle: const TextStyle(
                fontSize: 11.5,
                fontWeight: FontWeight.w800,
              ),
            ),
            child: const Text('Redeem'),
          ),
        ],
      ),
    );
  }
}

class _WalletPalette {
  final Color start;
  final Color end;
  final Color border;
  final Color fg;

  const _WalletPalette(this.start, this.end, this.border, this.fg);
}

const List<_WalletPalette> _walletPalettes = [
  _WalletPalette(
    Color(0xFFF0FDF4),
    Color(0xFFDCFCE7),
    Color(0xFFBBF7D0),
    Color(0xFF047857),
  ),
  _WalletPalette(
    Color(0xFFFFF7ED),
    Color(0xFFFFEDD5),
    Color(0xFFFED7AA),
    Color(0xFFB45309),
  ),
  _WalletPalette(
    Color(0xFFF5F3FF),
    Color(0xFFEDE9FE),
    Color(0xFFDDD6FE),
    Color(0xFF6D28D9),
  ),
];

class _WidgetCard extends StatelessWidget {
  final String eyebrow;
  final String title;
  final String detail;
  final Color start;
  final Color end;
  final Color border;
  final Color fg;
  final VoidCallback? onTap;

  const _WidgetCard({
    required this.eyebrow,
    required this.title,
    required this.detail,
    required this.start,
    required this.end,
    required this.border,
    required this.fg,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final card = Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        gradient: LinearGradient(colors: [start, end]),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            eyebrow,
            style: TextStyle(
              fontSize: 8.5,
              fontWeight: FontWeight.w800,
              letterSpacing: 0.9,
              color: fg,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            title,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.w800,
              letterSpacing: -0.2,
              color: YuniColors.ink,
            ),
          ),
          const SizedBox(height: 2),
          Text(
            detail,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(fontSize: 10.5, color: YuniColors.ink),
          ),
        ],
      ),
    );
    if (onTap == null) return card;
    return Material(
      color: Colors.transparent,
      child: InkWell(
        borderRadius: BorderRadius.circular(16),
        onTap: onTap,
        child: card,
      ),
    );
  }
}

String _fmtMmk(int n) {
  final s = n.toString();
  final buf = StringBuffer();
  for (var i = 0; i < s.length; i++) {
    final revIdx = s.length - i;
    if (i > 0 && revIdx % 3 == 0) buf.write(',');
    buf.write(s[i]);
  }
  return buf.toString();
}
