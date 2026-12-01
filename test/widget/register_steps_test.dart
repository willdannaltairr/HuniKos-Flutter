import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hunikos/core/api_client.dart';
import 'package:hunikos/core/i18n.dart';
import 'package:hunikos/core/theme.dart';
import 'package:hunikos/core/token_storage.dart';
import 'package:hunikos/providers/auth_provider.dart';
import 'package:hunikos/screens/auth/register_choice_row.dart';
import 'package:hunikos/screens/auth/register_screen.dart';
import 'package:provider/provider.dart';

/// Menghitung isian yang terlihat di halaman aktif: kolom teks, baris pilihan
/// (jenis kelamin / pekerjaan), dan pemilih peran.
///
/// Tombol foto tidak dihitung sebagai isian teks, tapi keberadaannya tetap
/// menentukan halaman terakhir.
int _fieldCount(WidgetTester tester) {
  return find.byType(TextField).evaluate().length +
      find.byType(ChoiceRow).evaluate().length +
      find.text(I18n.t('auth.registerAs')).evaluate().length;
}

Future<void> _pumpRegister(WidgetTester tester) async {
  // Layar tinggi supaya form tidak perlu digulir saat diperiksa.
  await tester.binding.setSurfaceSize(const Size(390, 1400));
  addTearDown(() => tester.binding.setSurfaceSize(null));

  final tokens = TokenStorage();
  await tester.pumpWidget(
    ChangeNotifierProvider<AuthProvider>(
      create: (_) => AuthProvider(api: ApiClient(tokens), tokenStore: tokens),
      child: MaterialApp(
        theme: AppTheme.build(ThemeMode.light),
        home: const RegisterScreen(),
      ),
    ),
  );
  await tester.pump();
}

/// Mengisi tiga kolom teks halaman akun dengan data yang lolos validasi.
Future<void> _fillAccountPage(WidgetTester tester) async {
  final fields = find.byType(TextField);
  await tester.enterText(fields.at(0), 'Andi Pratama');
  await tester.enterText(fields.at(1), 'andi@contoh.test');
  await tester.enterText(fields.at(2), '+6281234567890');
  await tester.pump();
}

void main() {
  testWidgets('halaman akun penyewa berisi empat isian tanpa password', (tester) async {
    await _pumpRegister(tester);

    // Peran, nama, email, dan nomor telepon.
    expect(_fieldCount(tester), 4);
    expect(find.text('Password'), findsNothing);
  });

  testWidgets('halaman identitas penyewa tetap empat isian dan memuat password', (tester) async {
    await _pumpRegister(tester);
    await _fillAccountPage(tester);

    await tester.tap(find.text(I18n.t('auth.next')));
    await tester.pumpAndSettle();

    // Password, jenis kelamin, pekerjaan, dan nama kontak darurat.
    expect(_fieldCount(tester), 4);
    expect(find.text(I18n.t('auth.password')), findsOneWidget);
    expect(find.text(I18n.t('auth.gender')), findsOneWidget);
    expect(find.text(I18n.t('auth.occupation')), findsOneWidget);
    expect(find.text(I18n.t('auth.emergencyName')), findsOneWidget);
    expect(find.text('Langkah 2 dari 3'), findsOneWidget);
  });

  testWidgets('pemilik hanya dua halaman dan tetap mengisi password', (tester) async {
    await _pumpRegister(tester);

    await tester.tap(find.text(I18n.t('auth.owner')));
    await tester.pump();
    expect(_fieldCount(tester), 4);

    await _fillAccountPage(tester);
    await tester.tap(find.text(I18n.t('auth.next')));
    await tester.pumpAndSettle();

    // Halaman terakhir pemilik: password dan dua foto KTP.
    expect(find.text('Langkah 2 dari 2'), findsOneWidget);
    expect(find.text(I18n.t('auth.password')), findsOneWidget);
    expect(find.text(I18n.t('auth.ktpPhoto')), findsOneWidget);
    expect(find.text(I18n.t('auth.ktpSelfie')), findsOneWidget);
    expect(find.widgetWithText(FilledButton, I18n.t('auth.tabRegister')), findsOneWidget);
  });
}
