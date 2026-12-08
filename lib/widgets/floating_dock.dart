import 'dart:ui';
import 'package:flutter/material.dart';

import '../models/yuni_models.dart';
import '../theme/yuni_theme.dart';

/// Floating glassmorphic bottom dock matching the refreshed Yuni mobile UI.
class FloatingDock extends StatelessWidget {
  final YuniTab currentTab;
  final ValueChanged<YuniTab> onSelect;
  final int teamsBadge;
  final int chatBadge;

  const FloatingDock({
    super.key,
    required this.currentTab,
    required this.onSelect,
    this.teamsBadge = 0,
    this.chatBadge = 0,
  });

  @override
  Widget build(BuildContext context) {
    const items = [
      (YuniTab.discover, 'Discover', Icons.auto_awesome_rounded),
      (YuniTab.events, 'Events', Icons.event_available_rounded),
      (YuniTab.teams, 'Teams', Icons.groups_rounded),
      (YuniTab.chat, 'Chat', Icons.forum_rounded),
      (YuniTab.wallet, 'Wallet', Icons.account_balance_wallet_rounded),
      (YuniTab.profile, 'Profile', Icons.stars_rounded),
    ];

    return SafeArea(
      top: false,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(12, 0, 12, 8),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(24),
          child: BackdropFilter(
            filter: ImageFilter.blur(sigmaX: 16, sigmaY: 16),
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 6),
              decoration: BoxDecoration(
                color: Colors.white.withValues(alpha: 0.88),
                borderRadius: BorderRadius.circular(24),
                border: Border.all(
                  color: YuniColors.ink.withValues(alpha: 0.08),
                ),
                boxShadow: [
                  BoxShadow(
                    color: YuniColors.emeraldDark.withValues(alpha: 0.18),
                    blurRadius: 24,
                    offset: const Offset(0, 10),
                  ),
                ],
              ),
              child: Row(
                children: items.map((item) {
                  final (tab, label, icon) = item;
                  final active = tab == currentTab;
                  final badgeCount = switch (tab) {
                    YuniTab.teams => teamsBadge,
                    YuniTab.chat => chatBadge,
                    _ => 0,
                  };
                  return Expanded(
                    child: InkWell(
                      onTap: () => onSelect(tab),
                      borderRadius: BorderRadius.circular(18),
                      child: AnimatedContainer(
                        duration: const Duration(milliseconds: 180),
                        curve: Curves.easeOut,
                        padding: const EdgeInsets.symmetric(vertical: 7),
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(18),
                          gradient: active
                              ? const LinearGradient(
                                  colors: [
                                    Color(0xFFD1FAE5),
                                    Color(0xFFE0F2FE),
                                  ],
                                )
                              : null,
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
                                  color: active
                                      ? const Color(0xFF065F46)
                                      : const Color(0xFF575267),
                                ),
                                if (badgeCount > 0)
                                  Positioned(
                                    top: -5,
                                    right: -9,
                                    child: Container(
                                      padding: const EdgeInsets.symmetric(
                                        horizontal: 5,
                                        vertical: 1.5,
                                      ),
                                      constraints: const BoxConstraints(
                                        minWidth: 16,
                                        minHeight: 16,
                                      ),
                                      decoration: const BoxDecoration(
                                        color: Color(0xFFEF4444),
                                        shape: BoxShape.circle,
                                      ),
                                      alignment: Alignment.center,
                                      child: Text(
                                        '$badgeCount',
                                        style: const TextStyle(
                                          color: Colors.white,
                                          fontSize: 10,
                                          fontWeight: FontWeight.w800,
                                          height: 1,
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
                                fontSize: 11,
                                fontWeight:
                                    active ? FontWeight.w700 : FontWeight.w600,
                                color: active
                                    ? const Color(0xFF065F46)
                                    : const Color(0xFF575267),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  );
                }).toList(),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
