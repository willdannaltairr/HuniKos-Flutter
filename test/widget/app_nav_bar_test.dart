import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hunikos/core/theme.dart';
import 'package:hunikos/widgets/app_nav_bar.dart';

void main() {
  List<AppNavItem> items() => const [
        AppNavItem(
          icon: Icons.explore_outlined,
          activeIcon: Icons.explore,
          label: 'Jelajah',
        ),
        AppNavItem(
          icon: Icons.person_outline,
          activeIcon: Icons.person,
          label: 'Profil',
        ),
      ];

  List<AppNavItem> ownerItems() => const [
        AppNavItem(
          icon: Icons.space_dashboard_outlined,
          activeIcon: Icons.space_dashboard,
          label: 'Dasbor',
        ),
        AppNavItem(
          icon: Icons.apartment_outlined,
          activeIcon: Icons.apartment,
          label: 'Properti',
        ),
        AppNavItem(
          icon: Icons.event_note_outlined,
          activeIcon: Icons.event_note,
          label: 'Booking',
        ),
        AppNavItem(
          icon: Icons.payments_outlined,
          activeIcon: Icons.payments,
          label: 'Bayar',
        ),
        AppNavItem(
          icon: Icons.chat_bubble_outline,
          activeIcon: Icons.chat_bubble,
          label: 'Chat',
        ),
        AppNavItem(
          icon: Icons.person_outline,
          activeIcon: Icons.person,
          label: 'Profil',
        ),
      ];

  testWidgets('nav cembung meneruskan ketukan', (tester) async {
    final tapped = <int>[];

    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.build(ThemeMode.light),
        home: Scaffold(
          bottomNavigationBar: AppNavBar(
            items: items(),
            currentIndex: 0,
            onTap: tapped.add,
          ),
          body: const SizedBox.shrink(),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Profil'), findsOneWidget);
    await tester.tap(find.text('Profil'));
    await tester.pumpAndSettle();
    expect(tapped, [1]);
  });

  testWidgets('nav mengikuti index dari luar tanpa ketukan', (tester) async {
    var index = 0;

    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.build(ThemeMode.light),
        home: StatefulBuilder(
          builder: (context, setState) {
            return Scaffold(
              bottomNavigationBar: AppNavBar(
                items: items(),
                currentIndex: index,
                onTap: (_) {},
              ),
              body: TextButton(
                onPressed: () => setState(() => index = 1),
                child: const Text('Pindah'),
              ),
            );
          },
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Profil'), findsOneWidget);
    await tester.tap(find.text('Pindah'));
    await tester.pumpAndSettle();
    // Tab aktif jadi lingkaran ikon, jadi labelnya hilang dari bar.
    expect(find.text('Profil'), findsNothing);
    expect(find.text('Jelajah'), findsOneWidget);
  });

  testWidgets('enam tab pemilik muat di layar 375px', (tester) async {
    tester.view.physicalSize = const Size(750, 1624);
    tester.view.devicePixelRatio = 2.0;
    addTearDown(() => tester.view.resetPhysicalSize());

    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.build(ThemeMode.light),
        home: Scaffold(
          bottomNavigationBar: AppNavBar(
            items: ownerItems(),
            currentIndex: 0,
            onTap: (_) {},
          ),
          body: const SizedBox.shrink(),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(tester.takeException(), isNull);
    expect(find.byType(AppNavBar), findsOneWidget);
  });
}
