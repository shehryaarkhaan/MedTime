import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../router/app_router.dart';
import '../theme/app_colors.dart';
import '../theme/app_icons.dart';

/// Hosts the persistent `.bottom-nav`.
class MainShell extends StatelessWidget {
  const MainShell({super.key, required this.location, required this.child});

  final String location;
  final Widget child;

  static const _tabs = <_NavTab>[
    _NavTab('Home', AppIcons.home, AppRoutes.home),
    _NavTab('Medicines', AppIcons.list, AppRoutes.medicines),
    _NavTab('History', AppIcons.history, AppRoutes.history),
    _NavTab('Profile', AppIcons.user, AppRoutes.profile),
  ];

  @override
  Widget build(BuildContext context) {
    // Only the exact tab routes are highlighted (like the HTML prototype,
    // where Add / Details / Settings pages have no active tab).
    final active = _tabs.indexWhere((t) => t.route == location);

    return Scaffold(
      body: child,
      bottomNavigationBar: DecoratedBox(
        decoration: const BoxDecoration(
          color: AppColors.navBackground,
          border: Border(top: BorderSide(color: AppColors.line)),
        ),
        child: SafeArea(
          top: false,
          child: SizedBox(
            height: 64,
            child: Row(
              children: [
                for (var i = 0; i < _tabs.length; i++)
                  Expanded(
                    child: _NavItem(
                      tab: _tabs[i],
                      active: i == active,
                      onTap: () => context.go(_tabs[i].route),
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

class _NavTab {
  const _NavTab(this.label, this.icon, this.route);
  final String label;
  final IconData icon;
  final String route;
}

class _NavItem extends StatelessWidget {
  const _NavItem({required this.tab, required this.active, required this.onTap});

  final _NavTab tab;
  final bool active;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final color = active ? AppColors.primary : AppColors.navInactive;
    return InkWell(
      onTap: onTap,
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(tab.icon, size: 22, color: color),
          const SizedBox(height: 3),
          Text(
            tab.label,
            style: TextStyle(
              fontSize: 10,
              fontWeight: FontWeight.w600,
              color: color,
            ),
          ),
        ],
      ),
    );
  }
}
