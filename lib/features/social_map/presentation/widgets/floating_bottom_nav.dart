import 'package:flutter/material.dart';

import '../../../../core/theme/app_theme.dart';
import 'glass_panel.dart';

class FloatingBottomNav extends StatelessWidget {
  const FloatingBottomNav({
    super.key,
    required this.currentIndex,
    required this.onTap,
  });

  final int currentIndex;
  final ValueChanged<int> onTap;

  @override
  Widget build(BuildContext context) {
    const items = [
      _NavItemData(label: 'Explore', icon: Icons.explore_rounded),
      _NavItemData(label: 'Messages', icon: Icons.chat_bubble_rounded, badgeCount: 3),
      _NavItemData(label: 'Map', icon: Icons.map_rounded),
      _NavItemData(label: 'Profile', icon: Icons.person_rounded),
    ];

    return GlassPanel(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 10),
      borderRadius: BorderRadius.circular(30),
      backgroundColor: const Color(0xC2141B2B),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: List.generate(items.length, (index) {
          final item = items[index];
          final isActive = currentIndex == index;

          return Expanded(
            child: InkWell(
              borderRadius: BorderRadius.circular(22),
              onTap: () => onTap(index),
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 240),
                curve: Curves.easeOutCubic,
                padding: const EdgeInsets.symmetric(vertical: 10),
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(22),
                  color: isActive
                      ? Colors.white.withValues(alpha: 0.10)
                      : Colors.transparent,
                  boxShadow: isActive
                      ? const [
                          BoxShadow(
                            color: Color(0x554DA3FF),
                            blurRadius: 24,
                            spreadRadius: 1,
                          ),
                        ]
                      : const [],
                ),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Stack(
                      clipBehavior: Clip.none,
                      children: [
                        Icon(
                          item.icon,
                          color: isActive ? AppTheme.neonBlue : Colors.white70,
                        ),
                        if (item.badgeCount > 0)
                          Positioned(
                            top: -5,
                            right: -10,
                            child: Container(
                              padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 1),
                              decoration: BoxDecoration(
                                color: AppTheme.neonPink,
                                borderRadius: BorderRadius.circular(20),
                              ),
                              child: Text(
                                '${item.badgeCount}',
                                style: const TextStyle(
                                  color: Colors.white,
                                  fontSize: 10,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                            ),
                          ),
                      ],
                    ),
                    const SizedBox(height: 4),
                    Text(
                      item.label,
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: isActive ? FontWeight.w700 : FontWeight.w500,
                        color: isActive ? Colors.white : Colors.white70,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          );
        }),
      ),
    );
  }
}

class _NavItemData {
  const _NavItemData({
    required this.label,
    required this.icon,
    this.badgeCount = 0,
  });

  final String label;
  final IconData icon;
  final int badgeCount;
}
