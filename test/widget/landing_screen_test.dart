import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hunikos/core/theme.dart';
import 'package:hunikos/screens/auth/landing_screen.dart';

void main() {
  testWidgets('landing menampilkan sapaan dan satu tombol Mulai', (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.build(ThemeMode.light),
        home: const LandingScreen(),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('SELAMAT DATANG'), findsOneWidget);
    expect(find.text('Mulai'), findsOneWidget);
    expect(find.byType(FilledButton), findsOneWidget);
    expect(find.byType(Image), findsWidgets);
  });
}
