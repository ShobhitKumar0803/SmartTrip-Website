import 'package:flutter/material.dart';

import '../state/app_state.dart';
import '../theme/app_theme.dart';
import 'ai_planner_screen.dart';
import 'compare_screen.dart';
import 'explore_screen.dart';
import 'profile_screen.dart';
import 'saved_screen.dart';

class MainShell extends StatelessWidget {
  const MainShell({super.key});

  static const List<_NavItem> _items = [
    _NavItem(
      label: 'Explore',
      icon: Icons.explore_outlined,
      activeIcon: Icons.explore,
    ),
    _NavItem(
      label: 'Compare',
      icon: Icons.compare_arrows_outlined,
      activeIcon: Icons.compare_arrows,
    ),
    _NavItem(
      label: 'AI Planner',
      icon: Icons.auto_awesome_outlined,
      activeIcon: Icons.auto_awesome,
    ),
    _NavItem(
      label: 'Saved',
      icon: Icons.favorite_border,
      activeIcon: Icons.favorite,
    ),
    _NavItem(
      label: 'Profile',
      icon: Icons.person_outline,
      activeIcon: Icons.person,
    ),
  ];

  @override
  Widget build(BuildContext context) {
    final appState = AppScope.of(context);
    final currentIndex = appState.currentTabIndex;
    final syncError = appState.syncErrorMessage;
    if (syncError != null) {
      appState.clearSyncError();
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (!context.mounted) {
          return;
        }
        ScaffoldMessenger.of(context)
          ..hideCurrentSnackBar()
          ..showSnackBar(
            SnackBar(
              content: Text(syncError),
              behavior: SnackBarBehavior.floating,
            ),
          );
      });
    }

    const screens = [
      ExploreScreen(),
      CompareScreen(),
      AiPlannerScreen(),
      SavedScreen(),
      ProfileScreen(),
    ];

    return Scaffold(
      body: IndexedStack(
        index: currentIndex,
        children: screens,
      ),
      bottomNavigationBar: Container(
        decoration: const BoxDecoration(
          color: AppColors.surface,
          border: Border(top: BorderSide(color: AppColors.line)),
        ),
        child: SafeArea(
          top: false,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 8),
            child: Row(
              children: List.generate(_items.length, (index) {
                final item = _items[index];
                final active = index == currentIndex;
                return Expanded(
                  child: InkWell(
                    borderRadius: BorderRadius.circular(AppRadii.control),
                    onTap: () => appState.setTabIndex(index),
                    child: Padding(
                      padding: const EdgeInsets.symmetric(vertical: 4),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          AnimatedContainer(
                            duration: const Duration(milliseconds: 180),
                            padding: const EdgeInsets.symmetric(
                              horizontal: 14,
                              vertical: 4,
                            ),
                            decoration: BoxDecoration(
                              color: active ? AppColors.mint : Colors.transparent,
                              borderRadius: BorderRadius.circular(AppRadii.pill),
                            ),
                            child: Icon(
                              active ? item.activeIcon : item.icon,
                              size: 20,
                              color: active ? AppColors.teal : AppColors.muted,
                            ),
                          ),
                          const SizedBox(height: 3),
                          Text(
                            item.label,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              fontSize: 11,
                              fontWeight:
                                  active ? FontWeight.w800 : FontWeight.w600,
                              color: active ? AppColors.teal : AppColors.muted,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                );
              }),
            ),
          ),
        ),
      ),
    );
  }
}

class _NavItem {
  final String label;
  final IconData icon;
  final IconData activeIcon;

  const _NavItem({
    required this.label,
    required this.icon,
    required this.activeIcon,
  });
}
