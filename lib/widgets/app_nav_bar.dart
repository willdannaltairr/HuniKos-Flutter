import 'package:convex_bottom_bar/convex_bottom_bar.dart';
import 'package:flutter/material.dart';

import '../core/theme.dart';

/// Navigasi bawah cembung yang dipakai semua peran.
///
/// TabController dipakai supaya bar mengikuti perubahan index dari luar
/// (tombol kembali atau deep link), bukan hanya ketukan pada bar sendiri.
class AppNavBar extends StatefulWidget {
  const AppNavBar({
    super.key,
    required this.items,
    required this.currentIndex,
    required this.onTap,
  });

  final List<AppNavItem> items;
  final int currentIndex;
  final ValueChanged<int> onTap;

  @override
  State<AppNavBar> createState() => _AppNavBarState();
}

class _AppNavBarState extends State<AppNavBar> with SingleTickerProviderStateMixin {
  late final TabController _controller;

  TabController _makeController() {
    final controller = TabController(length: widget.items.length, vsync: this);
    controller.index = widget.currentIndex.clamp(0, widget.items.length - 1);
    return controller;
  }

  @override
  void initState() {
    super.initState();
    _controller = _makeController();
  }

  @override
  void didUpdateWidget(AppNavBar oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.items.length != oldWidget.items.length) {
      // Jumlah tab berubah saat berpindah peran, controller lama tidak cocok.
      _controller.dispose();
      _controller = _makeController();
    } else if (widget.currentIndex != _controller.index) {
      // Navigasi dari luar bar tidak menggerakkan controller, jadi samakan di
      // sini. Durasi nol membuat perubahan cepat tidak tertinggal animasi.
      _controller.animateTo(widget.currentIndex, duration: Duration.zero);
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return StyleProvider(
      // Font dan ukuran label mengikuti aplikasi. Ukuran bawaan paket kekecilan
      // untuk enam menu pemilik di layar ponsel.
      style: _NavStyle(),
      child: ConvexAppBar(
        controller: _controller,
        disableDefaultTabController: true,
        items: [
          for (final item in widget.items)
            TabItem(
              icon: item.icon,
              activeIcon: item.activeIcon,
              title: item.label,
            ),
        ],
        onTap: widget.onTap,
        style: TabStyle.reactCircle,
        backgroundColor: AppColors.navBar,
        // Bar gelap di kedua mode, jadi putih lebih kontras daripada paper
        // (paper ikut gelap saat mode gelap dan hampir tak terlihat).
        color: Colors.white.withValues(alpha: 0.62),
        activeColor: Colors.white,
        shadowColor: AppColors.border,
        height: 62,
        curveSize: 72,
        top: -26,
        elevation: 0,
      ),
    );
  }
}

class AppNavItem {
  const AppNavItem({
    required this.icon,
    required this.activeIcon,
    required this.label,
  });

  final IconData icon;
  final IconData activeIcon;
  final String label;
}

class _NavStyle extends StyleHook {
  _NavStyle();

  @override
  double? get iconSize => 19;

  @override
  double get activeIconMargin => 4;

  @override
  double get activeIconSize => 30;

  @override
  TextStyle textStyle(Color color, String? fontFamily) {
    // 9px menyisakan ruang untuk enam tab pemilik di layar 375px.
    return AppFonts.label(9, weight: FontWeight.w600, color: color);
  }
}
