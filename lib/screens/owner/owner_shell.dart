import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import '../../core/app_settings.dart';
import '../../core/i18n.dart';
import '../../widgets/app_nav_bar.dart';

/// Kerangka area pemilik dengan navigasi bawah.
class OwnerShell extends StatelessWidget {
  const OwnerShell({super.key, required this.navigationShell});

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
            icon: Icons.apartment_outlined,
            activeIcon: Icons.apartment,
            label: I18n.t('nav.properties'),
          ),
          AppNavItem(
            icon: Icons.event_note_outlined,
            activeIcon: Icons.event_note,
            label: I18n.t('nav.bookings'),
          ),
          AppNavItem(
            icon: Icons.payments_outlined,
            activeIcon: Icons.payments,
            label: I18n.t('nav.payments'),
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
