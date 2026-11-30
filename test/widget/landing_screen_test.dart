import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hunikos/core/theme.dart';
import 'package:hunikos/screens/auth/landing_screen.dart';

void main() {
  testWidgets('landing menampilkan tiga slide dengan tombol yang berubah', (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.build(ThemeMode.light),
        home: const LandingScreen(),
      ),
    );
    await tester.pumpAndSettle();

    // Slide pertama: promosi pencarian dan tombol lanjut.
    expect(find.text('TEMUKAN KOS YANG TEPAT'), findsOneWidget);
    expect(find.text('Selanjutnya'), findsOneWidget);
    expect(find.text('Mulai'), findsNothing);
    expect(find.byType(PageView), findsOneWidget);
    expect(find.byType(FilledButton), findsOneWidget);

    // Tombol lanjut membawa ke slide kedua.
    await tester.tap(find.text('Selanjutnya'));
    await tester.pumpAndSettle();
    expect(find.text('PESAN DAN BAYAR MUDAH'), findsOneWidget);
    expect(find.text('Selanjutnya'), findsOneWidget);

    // Tombol lanjut berikutnya membawa ke slide terakhir.
    await tester.tap(find.text('Selanjutnya'));
    await tester.pumpAndSettle();
    expect(find.text('KELOLA DAN LAPOR'), findsOneWidget);
    expect(find.text('Mulai'), findsOneWidget);
    expect(find.text('Selanjutnya'), findsNothing);
  });
}
