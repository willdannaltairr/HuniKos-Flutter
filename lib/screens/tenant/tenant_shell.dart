import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import 'package:provider/provider.dart';

import '../../core/app_settings.dart';
import '../../core/i18n.dart';
import '../../widgets/app_nav_bar.dart';

/// Kerangka area penyewa: navigasi bawah tetap terlihat di semua tab.
class TenantShell extends StatelessWidget {
  const TenantShell({super.key, required this.navigationShell});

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
          // goBranch mempertahankan tumpukan halaman tiap tab.
          navigationShell.goBranch(
            index,
            initialLocation: index == navigationShell.currentIndex,
          );
        },
        items: [
          AppNavItem(
            icon: Icons.explore_outlined,
            activeIcon: Icons.explore,
            label: I18n.t('nav.explore'),
          ),
          AppNavItem(
            icon: Icons.receipt_long_outlined,
            activeIcon: Icons.receipt_long,
            label: I18n.t('nav.bookings'),
          ),
          AppNavItem(
            icon: Icons.build_outlined,
            activeIcon: Icons.build,
            label: I18n.t('nav.reports'),
          ),
          AppNavItem(
            icon: Icons.chat_bubble_outline,
            activeIcon: Icons.chat_bubble,
            label: I18n.t('nav.chat'),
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
