import 'package:flutter/material.dart';

import '../models/yuni_models.dart';
import '../state/yuni_store.dart';
import '../theme/yuni_theme.dart';
import 'events_screen.dart';

/// Discover home: festival hero, upcoming campus events and build invitations.
class DiscoverScreen extends StatelessWidget {
  final YuniStore store;
  final YuniNavigator onNavigate;
  final VoidCallback onOpenGear;

  const DiscoverScreen({
    super.key,
    required this.store,
    required this.onNavigate,
    required this.onOpenGear,
  });

  static const List<_Palette> _palettes = [
    _Palette(Color(0xFFF0FDF4), Color(0xFFDCFCE7), Color(0xFFBBF7D0)),
    _Palette(Color(0xFFFFF7ED), Color(0xFFFFEDD5), Color(0xFFFED7AA)),
    _Palette(Color(0xFFF5F3FF), Color(0xFFEDE9FE), Color(0xFFDDD6FE)),
  ];

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: store,
      builder: (context, _) {
        final events = store.events;
        final comingUp = events.where((e) => !e.isBillboard).toList();
        return ListView(
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 100),
          children: [
            _greeting(),
            const SizedBox(height: 14),
            _hero(context, events),
            const SizedBox(height: 22),
            _SectionHeader(
              title: 'Coming up',
              action: 'See all',
              onAction: () => onNavigate(YuniTab.events),
            ),
            const SizedBox(height: 10),
            if (comingUp.isEmpty)
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(color: const Color(0xFFE2E8F0)),
                ),
                child: const Text(
                  'No upcoming student events yet. Request one in the Events tab!',
                  style: TextStyle(fontSize: 12.5, color: Color(0xFF64748B)),
                ),
              )
            else
              for (var i = 0; i < comingUp.length && i < 3; i++)
              Padding(
                padding: const EdgeInsets.only(bottom: 10),
                child: _EventMiniCard(
                  event: comingUp[i],
                  palette: _palettes[i % _palettes.length],
                  onTap: () {
                    Navigator.of(context).push(
                      MaterialPageRoute<void>(
                        builder: (_) => EventDetailPage(
                          store: store,
                          event: comingUp[i],
                        ),
                      ),
                    );
                  },
                ),
              ),
            const SizedBox(height: 8),
            const _SectionHeader(title: 'Build together'),
            const SizedBox(height: 10),
            IntrinsicHeight(
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Expanded(
                    child: _BuildCard(
                      icon: Icons.groups_rounded,
                      eyebrow: '${store.teams.length} open calls',
                      title: 'Find a teammate',
                      body: 'Join a squad shipping something this month.',
                      colors: const [Color(0xFFF0FDF4), Color(0xFFDCFCE7)],
                      border: YuniColors.mintBorder,
                      onTap: () => onNavigate(YuniTab.teams),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: _BuildCard(
                      icon: Icons.memory_rounded,
                      eyebrow: 'Refundable holds',
                      title: 'Borrow hardware',
                      body: 'Arduino, ESP32 and bench tools from the lab.',
                      colors: const [Color(0xFFF5F3FF), Color(0xFFEDE9FE)],
                      border: YuniColors.lilacBorder,
                      onTap: onOpenGear,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 18),
            _pulse(),
          ],
        );
      },
    );
  }

  Widget _greeting() {
    final firstName = store.currentUser.name.split(' ').first;
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Container(
                    width: 6,
                    height: 6,
                    decoration: const BoxDecoration(
                      color: YuniColors.emerald,
                      shape: BoxShape.circle,
                    ),
                  ),
                  const SizedBox(width: 6),
                  const Text(
                    'THURSDAY · 4 DEC',
                    style: TextStyle(
                      fontSize: 9.5,
                      fontWeight: FontWeight.w800,
                      letterSpacing: 1.35,
                      color: YuniColors.forest,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 5),
              Text(
                'Hey $firstName 👋',
                style: const TextStyle(
                  fontSize: 24,
                  fontWeight: FontWeight.w800,
                  letterSpacing: -0.6,
                  color: YuniColors.ink,
                ),
              ),
              const SizedBox(height: 2),
              const Text(
                'Here is what campus is building today.',
                style: TextStyle(fontSize: 12.5, color: YuniColors.mutedInk),
              ),
            ],
          ),
        ),
        const SizedBox(width: 10),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 7),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(99),
            border: Border.all(color: YuniColors.line),
            boxShadow: [
              BoxShadow(
                color: YuniColors.ink.withValues(alpha: 0.06),
                blurRadius: 10,
                offset: const Offset(0, 4),
              ),
            ],
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(
                Icons.bolt_rounded,
                size: 15,
                color: Color(0xFFB45309),
              ),
              const SizedBox(width: 2),
              Text(
                '${store.points} pts',
                style: const TextStyle(
                  fontSize: 12,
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

  Widget _hero(BuildContext context, List<CampusEvent> events) {
    final billboardEvents = events.where((e) => e.isBillboard).toList();
    final CampusEvent? featured =
        billboardEvents.isEmpty ? null : billboardEvents.first;
    if (featured == null) {
      return _emptyBillboard();
    }
    final heroScope = featured.campus;
    final heroDate = featured.date;
    final heroTitle = featured.title;
    final heroPlace = featured.place;
    final heroImageUrl = featured.imageUrl;

    return ClipRRect(
      borderRadius: BorderRadius.circular(24),
      child: AspectRatio(
        aspectRatio: 1.36,
        child: Stack(
          fit: StackFit.expand,
          children: [
            if (heroImageUrl != null && heroImageUrl.isNotEmpty)
              Image.network(
                heroImageUrl,
                fit: BoxFit.cover,
                errorBuilder: (_, _, _) => Image.asset(
                  'assets/images/festival-art.png',
                  fit: BoxFit.cover,
                ),
              )
            else
              Image.asset(
                'assets/images/festival-art.png',
                fit: BoxFit.cover,
                errorBuilder: (_, _, _) => const DecoratedBox(
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      colors: [Color(0xFF1D4B3B), YuniColors.teal],
                    ),
                  ),
                ),
              ),
            const DecoratedBox(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [
                    Color(0x00000000),
                    Color(0x33132A24),
                    Color(0xF2132A24),
                  ],
                  stops: [0.0, 0.5, 1.0],
                ),
              ),
            ),
            Positioned(
              top: 14,
              left: 14,
              right: 14,
              child: Row(
                children: [
                  Flexible(
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 5,
                      ),
                      decoration: BoxDecoration(
                        gradient: const LinearGradient(
                          colors: [Color(0xFFD1FAE5), YuniColors.amberSoft],
                        ),
                        borderRadius: BorderRadius.circular(99),
                        boxShadow: [
                          BoxShadow(
                            color: YuniColors.ink.withValues(alpha: 0.18),
                            blurRadius: 8,
                            offset: const Offset(0, 3),
                          ),
                        ],
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          const Icon(
                            Icons.public_rounded,
                            size: 12,
                            color: YuniColors.emeraldDark,
                          ),
                          const SizedBox(width: 4),
                          Flexible(
                            child: Text(
                              heroScope,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(
                                fontSize: 10,
                                fontWeight: FontWeight.w800,
                                color: YuniColors.emeraldDark,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 8,
                      vertical: 4,
                    ),
                    decoration: BoxDecoration(
                      color: Colors.white.withValues(alpha: 0.2),
                      borderRadius: BorderRadius.circular(99),
                      border: Border.all(
                        color: Colors.white.withValues(alpha: 0.3),
                      ),
                    ),
                    child: Text(
                      heroDate.toUpperCase(),
                      style: const TextStyle(
                        fontSize: 9.5,
                        fontWeight: FontWeight.w800,
                        letterSpacing: 0.6,
                        color: Colors.white,
                      ),
                    ),
                  ),
                ],
              ),
            ),
            Positioned(
              left: 16,
              right: 16,
              bottom: 14,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    heroTitle,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      fontSize: 22,
                      height: 1.1,
                      fontWeight: FontWeight.w800,
                      letterSpacing: -0.4,
                      color: Colors.white,
                    ),
                  ),
                  const SizedBox(height: 3),
                  Text(
                    '$heroDate · $heroPlace',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      fontSize: 12,
                      color: Color(0xC7FFFFFF),
                    ),
                  ),
                  const SizedBox(height: 11),
                  Material(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(12),
                    child: InkWell(
                      borderRadius: BorderRadius.circular(12),
                      onTap: () {
                        Navigator.of(context).push(
                          MaterialPageRoute<void>(
                            builder: (_) => EventDetailPage(
                              store: store,
                              event: featured,
                            ),
                          ),
                        );
                      },
                      child: const Padding(
                        padding: EdgeInsets.symmetric(
                          horizontal: 12,
                          vertical: 9,
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Text(
                              'Explore event',
                              style: TextStyle(
                                fontSize: 12,
                                fontWeight: FontWeight.w800,
                                color: YuniColors.emeraldDark,
                              ),
                            ),
                            SizedBox(width: 6),
                            Icon(
                              Icons.arrow_forward_rounded,
                              size: 14,
                              color: YuniColors.emeraldDark,
                            ),
                          ],
                        ),
                      ),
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

  Widget _emptyBillboard() {
    return Container(
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            Color(0xFFF5F3FF),
            Color(0xFFFFF7ED),
            Color(0xFFECFDF5),
          ],
        ),
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: const Color(0xFFDDD6FE), width: 1.5),
        boxShadow: [
          BoxShadow(
            color: const Color(0xFF7C3AED).withValues(alpha: 0.09),
            blurRadius: 24,
            offset: const Offset(0, 12),
          ),
        ],
      ),
      padding: const EdgeInsets.all(14),
      child: Column(
        children: [
          Row(
            children: [
              _emptyPill(
                icon: Icons.push_pin_rounded,
                label: 'Featured Billboard',
              ),
              const Spacer(),
              _emptyPill(label: 'EMPTY'),
            ],
          ),
          const SizedBox(height: 10),
          Container(
            width: double.infinity,
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 18),
            decoration: BoxDecoration(
              color: Colors.white.withValues(alpha: 0.68),
              borderRadius: BorderRadius.circular(18),
              border: Border.all(
                color: const Color(0xFF7C3AED).withValues(alpha: 0.22),
                width: 1.2,
              ),
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  width: 52,
                  height: 52,
                  decoration: const BoxDecoration(
                    shape: BoxShape.circle,
                    gradient: LinearGradient(
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                      colors: [Color(0xFFEDE9FE), Color(0xFFFFEDD5)],
                    ),
                  ),
                  child: const Icon(
                    Icons.eco_rounded,
                    size: 26,
                    color: Color(0xFF16A34A),
                  ),
                ),
                const SizedBox(height: 10),
                const Text(
                  'There is no event',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.w800,
                    color: Color(0xFF1E1B4B),
                    letterSpacing: -0.3,
                  ),
                ),
                const SizedBox(height: 4),
                const Text(
                  'Quiet day on the main stage. Browse student events below or request a new event!',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: 12,
                    height: 1.4,
                    color: Color(0xFF64748B),
                  ),
                ),
                const SizedBox(height: 12),
                FilledButton(
                  onPressed: () => onNavigate(YuniTab.events),
                  style: FilledButton.styleFrom(
                    backgroundColor: const Color(0xFF4F46E5),
                    padding: const EdgeInsets.symmetric(
                      horizontal: 16,
                      vertical: 10,
                    ),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(10),
                    ),
                  ),
                  child: const Text(
                    'View All Events →',
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _emptyPill({IconData? icon, required String label}) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.85),
        borderRadius: BorderRadius.circular(99),
        border: Border.all(color: const Color(0xFFDDD6FE)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (icon != null) ...[
            Icon(icon, size: 12, color: const Color(0xFF4F46E5)),
            const SizedBox(width: 4),
          ],
          Text(
            label,
            style: const TextStyle(
              fontSize: 10,
              fontWeight: FontWeight.w800,
              color: Color(0xFF1E1B4B),
            ),
          ),
        ],
      ),
    );
  }

  Widget _pulse() {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: YuniColors.line),
        boxShadow: [
          BoxShadow(
            color: YuniColors.ink.withValues(alpha: 0.05),
            blurRadius: 16,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      child: Row(
        children: [
          Expanded(
            child: _PulseStat(
              value: '${store.events.length}',
              label: 'events open',
            ),
          ),
          _pulseDivider(),
          Expanded(
            child: _PulseStat(
              value: '${store.teams.length}',
              label: 'teams recruiting',
            ),
          ),
          _pulseDivider(),
          Expanded(
            child: _PulseStat(
              value: '${store.gear.length}',
              label: 'kits in library',
            ),
          ),
        ],
      ),
    );
  }

  Widget _pulseDivider() {
    return Container(width: 1, height: 28, color: YuniColors.line);
  }
}

class _Palette {
  final Color start;
  final Color end;
  final Color border;

  const _Palette(this.start, this.end, this.border);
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
          Material(
            color: Colors.transparent,
            child: InkWell(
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
          ),
      ],
    );
  }
}

class _EventMiniCard extends StatelessWidget {
  final CampusEvent event;
  final _Palette palette;
  final VoidCallback onTap;

  const _EventMiniCard({
    required this.event,
    required this.palette,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final hasPhoto = event.imageUrl != null && event.imageUrl!.isNotEmpty;

    return Material(
      color: Colors.transparent,
      child: InkWell(
        borderRadius: BorderRadius.circular(18),
        onTap: onTap,
        child: Ink(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              colors: [palette.start, palette.end],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
            borderRadius: BorderRadius.circular(18),
            border: Border.all(color: palette.border),
          ),
          child: Padding(
            padding: const EdgeInsets.all(12),
            child: Row(
              children: [
                Container(
                  width: 64,
                  height: 64,
                  decoration: BoxDecoration(
                    color: Colors.white.withValues(alpha: 0.8),
                    borderRadius: BorderRadius.circular(14),
                    border: Border.all(
                      color: Colors.white.withValues(alpha: 0.9),
                    ),
                  ),
                  clipBehavior: Clip.antiAlias,
                  child: hasPhoto
                      ? Image.network(
                          event.imageUrl!,
                          fit: BoxFit.cover,
                          errorBuilder: (_, _, _) => const Icon(
                            Icons.event_rounded,
                            color: YuniColors.forest,
                            size: 26,
                          ),
                        )
                      : const Icon(
                          Icons.event_rounded,
                          color: YuniColors.forest,
                          size: 26,
                        ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        '${event.type.toUpperCase()} · ${event.campus.toUpperCase()}',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          fontSize: 9.5,
                          fontWeight: FontWeight.w800,
                          letterSpacing: 0.7,
                          color: YuniColors.forest,
                        ),
                      ),
                      const SizedBox(height: 3),
                      Text(
                        event.title,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          fontSize: 14.5,
                          fontWeight: FontWeight.w800,
                          color: YuniColors.ink,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Row(
                        children: [
                          const Icon(
                            Icons.calendar_today_rounded,
                            size: 11,
                            color: YuniColors.forest,
                          ),
                          const SizedBox(width: 4),
                          Expanded(
                            child: Text(
                              event.date,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(
                                fontSize: 11,
                                fontWeight: FontWeight.w700,
                                color: YuniColors.ink,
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
                const SizedBox(width: 6),
                Container(
                  width: 28,
                  height: 28,
                  decoration: BoxDecoration(
                    color: Colors.white.withValues(alpha: 0.68),
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(
                    Icons.arrow_forward_rounded,
                    size: 15,
                    color: YuniColors.ink,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _BuildCard extends StatelessWidget {
  final IconData icon;
  final String eyebrow;
  final String title;
  final String body;
  final List<Color> colors;
  final Color border;
  final VoidCallback onTap;

  const _BuildCard({
    required this.icon,
    required this.eyebrow,
    required this.title,
    required this.body,
    required this.colors,
    required this.border,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        borderRadius: BorderRadius.circular(20),
        onTap: onTap,
        child: Ink(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              colors: colors,
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
            borderRadius: BorderRadius.circular(20),
            border: Border.all(color: border),
          ),
          child: Padding(
            padding: const EdgeInsets.all(14),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  width: 38,
                  height: 38,
                  decoration: BoxDecoration(
                    color: Colors.white.withValues(alpha: 0.72),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Icon(icon, size: 20, color: YuniColors.forest),
                ),
                const SizedBox(height: 16),
                Text(
                  eyebrow.toUpperCase(),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontSize: 9,
                    fontWeight: FontWeight.w800,
                    letterSpacing: 0.8,
                    color: YuniColors.mutedInk,
                  ),
                ),
                const SizedBox(height: 3),
                Text(
                  title,
                  style: const TextStyle(
                    fontSize: 14.5,
                    fontWeight: FontWeight.w800,
                    color: YuniColors.ink,
                  ),
                ),
                const SizedBox(height: 3),
                Text(
                  body,
                  style: const TextStyle(
                    fontSize: 11,
                    height: 1.35,
                    color: YuniColors.mutedInk,
                  ),
                ),
                const SizedBox(height: 9),
                const Row(
                  children: [
                    Text(
                      'Open',
                      style: TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.w800,
                        color: YuniColors.forest,
                      ),
                    ),
                    SizedBox(width: 3),
                    Icon(
                      Icons.arrow_forward_rounded,
                      size: 12,
                      color: YuniColors.forest,
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _PulseStat extends StatelessWidget {
  final String value;
  final String label;

  const _PulseStat({required this.value, required this.label});

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Text(
          value,
          style: const TextStyle(
            fontSize: 17,
            fontWeight: FontWeight.w800,
            letterSpacing: -0.3,
            color: YuniColors.ink,
          ),
        ),
        const SizedBox(height: 1),
        Text(
          label,
          textAlign: TextAlign.center,
          style: const TextStyle(
            fontSize: 10,
            fontWeight: FontWeight.w600,
            color: YuniColors.mutedInk,
          ),
        ),
      ],
    );
  }
}
