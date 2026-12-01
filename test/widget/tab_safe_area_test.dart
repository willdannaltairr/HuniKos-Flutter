import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hunikos/core/api_client.dart';
import 'package:hunikos/core/theme.dart';
import 'package:hunikos/core/token_storage.dart';
import 'package:hunikos/providers/tenant_provider.dart';
import 'package:hunikos/screens/tenant/my_bookings_screen.dart';
import 'package:hunikos/services/tenant_service.dart';
import 'package:provider/provider.dart';

// Chip filter di tab Booking pernah menempel ke tepi atas karena halaman tab
// tidak punya AppBar dan isinya tidak dibungkus SafeArea. Uji ini memasang
// status bar setinggi 44 px lalu memastikan chip bergeser di bawahnya.
void main() {
  testWidgets('chip filter turun di bawah status bar saat halaman menjadi tab',
      (tester) async {
    tester.view.physicalSize = const Size(1080, 2400);
    tester.view.devicePixelRatio = 3.0;
    tester.view.padding = const FakeViewPadding(top: 132); // 132 / 3 = 44 px
    addTearDown(tester.view.reset);

    final provider = TenantProvider(TenantService(ApiClient(TokenStorage())));

    await tester.pumpWidget(
      ChangeNotifierProvider<TenantProvider>.value(
        value: provider,
        child: MaterialApp(
          theme: AppTheme.build(ThemeMode.light),
          home: const MyBookingsScreen(embedded: true),
        ),
      ),
    );
    await tester.pump();

    final chipTop = tester.getTopLeft(find.byType(ChoiceChip).first).dy;
    expect(chipTop, greaterThanOrEqualTo(44));

    // Halaman meminta daftar booking lewat jaringan saat dibuka. Bongkar dulu
    // lalu habiskan waktu tunggu request supaya tidak ada timer yang tertinggal
    // ketika uji selesai.
    await tester.pumpWidget(const SizedBox.shrink());
    await tester.pump(const Duration(seconds: 40));
  });
}
