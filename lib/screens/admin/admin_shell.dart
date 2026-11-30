import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import '../../core/app_settings.dart';
import '../../core/i18n.dart';
import '../../widgets/app_nav_bar.dart';

/// Kerangka area admin dengan navigasi bawah.
class AdminShell extends StatelessWidget {
  const AdminShell({super.key, required this.navigationShell});

  final StatefulNavigationShell navigationShell;

  @override
  Widget build(BuildContext context) {
    // Dengarkan pengaturan supaya label nav ikut berganti saat bahasa diubah.
    context.watch<AppSettings>();
    return Scaffold(
      body: navigationShell,
      bottomNavigationBar: AppNavBar(
        currentIndex: navigationShell.currentIndex,
        onTap: (index) {
          navigationShell.goBranch(
            index,
            initialLocation: index == navigationShell.currentIndex,
          );
        },
        items: [
          AppNavItem(
            icon: Icons.space_dashboard_outlined,
            activeIcon: Icons.space_dashboard,
            label: I18n.t('nav.dashboard'),
          ),
          AppNavItem(
            icon: Icons.verified_outlined,
            activeIcon: Icons.verified,
            label: I18n.t('nav.verification'),
          ),
          AppNavItem(
            icon: Icons.people_outline,
            activeIcon: Icons.people,
            label: I18n.t('nav.users'),
          ),
          AppNavItem(
            icon: Icons.person_outline,
            activeIcon: Icons.person,
            label: I18n.t('nav.profile'),
          ),
        ],
      ),
    );
  }
}
