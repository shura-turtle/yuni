import 'package:flutter/material.dart';

import '../models/yuni_models.dart';
import '../state/yuni_store.dart';
import '../theme/yuni_theme.dart';
import '../widgets/yuni_avatar.dart';
import '../widgets/yuni_glass_card.dart';
import 'arcade_screen.dart';
import 'profile_view_edit_screen.dart';
import 'study_focus_screen.dart';

/// Fancy Profile UI with RPG-meets-Fintech hero card, live XP bar,
/// dark emerald balances card, and color-coded gradient shortcut tiles.
class ProfileScreen extends StatelessWidget {
  final YuniStore store;
  final YuniNavigator onNavigate;
  final VoidCallback onOpenGear;
  final VoidCallback? onOpenHighPrivilege;

  const ProfileScreen({
    super.key,
    required this.store,
    required this.onNavigate,
    required this.onOpenGear,
    this.onOpenHighPrivilege,
  });

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: store,
      builder: (context, _) {
        final user = store.currentUser;
        final xp = store.currentXp;
        final xpPct = (xp / 1000.0).clamp(0.0, 1.0);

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
              padding: const EdgeInsets.fromLTRB(16, 14, 16, 100),
              children: [
                // Calm Frosted-Glass Profile Hero Card with Pixel Sprites
                YuniLiquidGlassCard(
                  padding: const EdgeInsets.fromLTRB(16, 18, 16, 15),
                  borderRadius: 24,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          // Glowing Pixel Avatar Frame + LVL Pill
                          Stack(
                            clipBehavior: Clip.none,
                            alignment: Alignment.bottomCenter,
                            children: [
                              Container(
                                width: 64,
                                height: 64,
                                padding: const EdgeInsets.all(3),
                                decoration: BoxDecoration(
                                  borderRadius: BorderRadius.circular(20),
                                  gradient: const LinearGradient(
                                    colors: [
                                      Color(0xFF34D399),
                                      YuniColors.amber,
                                      YuniColors.coral,
                                    ],
                                  ),
                                ),
                                child: YuniAvatar(
                                  avatarUrl: store.myProfile?.avatarUrl,
                                  size: 58,
                                  radius: 17,
                                  tapToView: true,
                                  viewerTitle: user.name,
                                ),
                              ),
                              Positioned(
                                bottom: -7,
                                child: Container(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 7,
                                    vertical: 2,
                                  ),
                                  decoration: BoxDecoration(
                                    borderRadius: BorderRadius.circular(99),
                                    gradient: const LinearGradient(
                                      colors: [
                                        YuniColors.amber,
                                        Color(0xFFF97316),
                                      ],
                                    ),
                                    border: Border.all(
                                      color: Colors.white,
                                      width: 1.5,
                                    ),
                                  ),
                                  child: Text(
                                    'LVL ${user.level}',
                                    style: const TextStyle(
                                      fontSize: 9.5,
                                      fontWeight: FontWeight.w900,
                                      color: Color(0xFF111827),
                                    ),
                                  ),
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(width: 14),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Row(
                                  children: [
                                    Flexible(
                                      child: Text(
                                        user.name,
                                        maxLines: 1,
                                        overflow: TextOverflow.ellipsis,
                                        style: const TextStyle(
                                          fontSize: 21,
                                          fontWeight: FontWeight.w800,
                                          color: YuniColors.ink,
                                          letterSpacing: -0.3,
                                        ),
                                      ),
                                    ),
                                    const SizedBox(width: 6),
                                    Container(
                                      width: 18,
                                      height: 18,
                                      alignment: Alignment.center,
                                      decoration: BoxDecoration(
                                        color: const Color(0xFF10B981)
                                            .withValues(alpha: 0.16),
                                        shape: BoxShape.circle,
                                      ),
                                      child: const Text(
                                        '★',
                                        style: TextStyle(
                                          fontSize: 10.5,
                                          fontWeight: FontWeight.w900,
                                          color: YuniColors.forest,
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                                const SizedBox(height: 2),
                                Text(
                                  '${user.campus} · ${user.major}',
                                  style: const TextStyle(
                                    fontSize: 12,
                                    color: Color(0xFF475569),
                                    fontWeight: FontWeight.w500,
                                  ),
                                ),
                                const SizedBox(height: 6),
                                Container(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 8,
                                    vertical: 3,
                                  ),
                                  decoration: BoxDecoration(
                                    color: Colors.white.withValues(alpha: 0.72),
                                    borderRadius: BorderRadius.circular(8),
                                    border: Border.all(
                                      color: const Color(0xFFA7F3D0),
                                    ),
                                  ),
                                  child: Text(
                                    user.studentTag,
                                    style: const TextStyle(
                                      fontSize: 10.5,
                                      fontWeight: FontWeight.w700,
                                      color: YuniColors.forest,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 16),

                      // Campus XP Progress Bar
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          const Text(
                            'Campus XP',
                            style: TextStyle(
                              fontSize: 11.5,
                              fontWeight: FontWeight.w600,
                              color: Color(0xFF475569),
                            ),
                          ),
                          Text(
                            '$xp / 1,000 XP',
                            style: const TextStyle(
                              fontSize: 11.5,
                              fontWeight: FontWeight.w800,
                              color: YuniColors.forest,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 6),
                      ClipRRect(
                        borderRadius: BorderRadius.circular(99),
                        child: LinearProgressIndicator(
                          value: xpPct,
                          minHeight: 7,
                          backgroundColor:
                              const Color(0xFF0F766E).withValues(alpha: 0.12),
                          valueColor: const AlwaysStoppedAnimation<Color>(
                            Color(0xFF10B981),
                          ),
                        ),
                      ),
                      const SizedBox(height: 12),

                      // Live Vibe Badges
                      Wrap(
                        spacing: 6,
                        runSpacing: 6,
                        children: [
                          _heroPill('⚡ ${store.points} PTS'),
                          _heroPill(
                              '🎟 ${store.registeredEventIds.length} Events'),
                          _heroPill('🔧 ${store.loanedGearIds.length} Gear'),
                        ],
                      ),
                      const SizedBox(height: 14),
                      Row(
                        children: [
                          Expanded(
                            child: OutlinedButton.icon(
                              onPressed: () {
                                final p = store.myProfile ??
                                    StudentProfile(
                                      id: store.currentAuthUid,
                                      username: user.name
                                          .toLowerCase()
                                          .replaceAll(' ', ''),
                                      displayName: user.name,
                                      campus: user.campus,
                                      major: user.major,
                                      studentTag: user.studentTag,
                                      points: store.points,
                                    );
                                Navigator.of(context).push(
                                  MaterialPageRoute(
                                    builder: (_) => ViewProfileScreen(
                                      store: store,
                                      profile: p,
                                    ),
                                  ),
                                );
                              },
                              icon: const Icon(
                                Icons.visibility_rounded,
                                size: 16,
                                color: YuniColors.forest,
                              ),
                              label: const Text(
                                'View profile',
                                style: TextStyle(
                                  color: YuniColors.forest,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                              style: OutlinedButton.styleFrom(
                                backgroundColor:
                                    Colors.white.withValues(alpha: 0.85),
                                foregroundColor: YuniColors.forest,
                                side: const BorderSide(
                                  color: Color(0xFF6EE7B7),
                                ),
                                padding:
                                    const EdgeInsets.symmetric(vertical: 10),
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(12),
                                ),
                              ),
                            ),
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: FilledButton.icon(
                              onPressed: () {
                                Navigator.of(context).push(
                                  MaterialPageRoute(
                                    builder: (_) =>
                                        EditProfileScreen(store: store),
                                  ),
                                );
                              },
                              icon: const Icon(
                                Icons.edit_rounded,
                                size: 16,
                                color: Color(0xFF111827),
                              ),
                              label: const Text(
                                'Edit profile',
                                style: TextStyle(
                                  color: Color(0xFF111827),
                                  fontWeight: FontWeight.w800,
                                ),
                              ),
                              style: FilledButton.styleFrom(
                                backgroundColor: YuniColors.amberSoft,
                                padding:
                                    const EdgeInsets.symmetric(vertical: 10),
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(12),
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
            const SizedBox(height: 12),

            if (store.isHighPrivilege && onOpenHighPrivilege != null) ...[
              Container(
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: const Color(0xFFEEF2FF),
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: const Color(0xFFC7D2FE)),
                ),
                child: Row(
                  children: [
                    const Icon(
                      Icons.admin_panel_settings_rounded,
                      color: Color(0xFF4338CA),
                    ),
                    const SizedBox(width: 10),
                    const Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'High Privilege Console',
                            style: TextStyle(
                              fontWeight: FontWeight.w800,
                              fontSize: 13.5,
                              color: Color(0xFF312E81),
                            ),
                          ),
                          Text(
                            'Manage gear stock, bookings & approve events',
                            style: TextStyle(
                              fontSize: 11.5,
                              color: Color(0xFF4338CA),
                            ),
                          ),
                        ],
                      ),
                    ),
                    FilledButton(
                      onPressed: onOpenHighPrivilege,
                      style: FilledButton.styleFrom(
                        backgroundColor: const Color(0xFF4F46E5),
                        padding: const EdgeInsets.symmetric(
                          horizontal: 12,
                          vertical: 8,
                        ),
                      ),
                      child: const Text('Open'),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 12),
            ],

            Text(
              'Student services',
              style: Theme.of(context).textTheme.titleMedium,
            ),
            const SizedBox(height: 8),
            _shortcutGrid([
              _ShortcutSpec(
                'Events',
                Icons.calendar_month_rounded,
                const Color(0xFFFFE4E6),
                const Color(0xFFBE123C),
                () => onNavigate(YuniTab.events),
              ),
              _ShortcutSpec(
                'My tickets',
                Icons.confirmation_num_rounded,
                const Color(0xFFFEF9C3),
                const Color(0xFFA16207),
                () => onNavigate(
                  YuniTab.wallet,
                  walletSubView: WalletSubView.tickets,
                ),
              ),
              _ShortcutSpec(
                'Teams',
                Icons.groups_rounded,
                const Color(0xFFCCFBF1),
                const Color(0xFF0F766E),
                () => onNavigate(YuniTab.teams),
              ),
              _ShortcutSpec(
                'Gear library',
                Icons.memory_rounded,
                const Color(0xFFE0E7FF),
                const Color(0xFF4338CA),
                onOpenGear,
              ),
              _ShortcutSpec(
                'Awards',
                Icons.emoji_events_rounded,
                const Color(0xFFFFEDD5),
                const Color(0xFFC2410C),
                () => onNavigate(
                  YuniTab.wallet,
                  walletSubView: WalletSubView.awards,
                ),
              ),
              _ShortcutSpec(
                'Rewards',
                Icons.card_giftcard_rounded,
                const Color(0xFFFCE7F3),
                const Color(0xFFBE185D),
                () => onNavigate(
                  YuniTab.wallet,
                  walletSubView: WalletSubView.rewards,
                ),
              ),
              _ShortcutSpec(
                'Arcade',
                Icons.sports_esports_rounded,
                const Color(0xFFEDE9FE),
                const Color(0xFF6D28D9),
                () => Navigator.of(context).push(
                  MaterialPageRoute<void>(
                    builder: (_) => const ArcadeScreen(),
                  ),
                ),
              ),
              _ShortcutSpec(
                'Study Focus',
                Icons.headphones_rounded,
                const Color(0xFFE0F2FE),
                const Color(0xFF0284C7),
                () => Navigator.of(context).push(
                  MaterialPageRoute<void>(
                    builder: (_) => const StudyFocusScreen(),
                  ),
                ),
              ),
              _ShortcutSpec(
                'Sign out',
                Icons.logout_rounded,
                const Color(0xFFF1F5F9),
                const Color(0xFF334155),
                store.logout,
              ),
            ]),
          ],
        ),
          ],
        );
      },
    );
  }

  Widget _heroPill(String text) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 4),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.72),
        borderRadius: BorderRadius.circular(99),
        border: Border.all(color: Colors.white),
      ),
      child: Text(
        text,
        style: const TextStyle(
          fontSize: 11,
          fontWeight: FontWeight.w700,
          color: YuniColors.ink,
        ),
      ),
    );
  }

  Widget _shortcutGrid(List<_ShortcutSpec> specs) {
    return YuniLiquidGlassCard(
      showPixels: false,
      borderRadius: 20,
      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 10),
      tintColors: [
        Colors.white.withValues(alpha: 0.78),
        Colors.white.withValues(alpha: 0.65),
      ],
      child: GridView.builder(
        padding: EdgeInsets.zero,
        shrinkWrap: true,
        physics: const NeverScrollableScrollPhysics(),
        itemCount: specs.length,
        gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
          crossAxisCount: 4,
          childAspectRatio: 0.92,
          mainAxisSpacing: 4,
        ),
        itemBuilder: (_, i) {
          final item = specs[i];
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
                        color: item.fg.withValues(alpha: 0.15),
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

class _ShortcutSpec {
  final String label;
  final IconData icon;
  final Color bg;
  final Color fg;
  final VoidCallback onTap;

  const _ShortcutSpec(this.label, this.icon, this.bg, this.fg, this.onTap);
}
