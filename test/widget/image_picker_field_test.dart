import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hunikos/core/i18n.dart';
import 'package:hunikos/core/theme.dart';
import 'package:hunikos/widgets/image_picker_field.dart';

// Label yang menempel di tombol galeri pernah terpotong ("Selfie memeg…")
// karena tombol kamera mengambil sebagian lebar baris. Label sekarang berdiri
// sendiri di atas tombol, dan uji ini menjaga susunan itu di layar sempit.
void main() {
  testWidgets('label foto tampil utuh di atas tombol, bukan di dalam tombol', (tester) async {
    await tester.binding.setSurfaceSize(const Size(320, 640));
    addTearDown(() => tester.binding.setSurfaceSize(null));

    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.build(ThemeMode.light),
        home: Scaffold(
          body: Padding(
            padding: const EdgeInsets.all(16),
            child: ImagePickerField(label: 'Selfie memegang KTP', onPicked: (_) {}),
          ),
        ),
      ),
    );
    await tester.pump();

    // Label ada, dan utuh sebagai satu widget teks di luar tombol.
    expect(find.text('Selfie memegang KTP'), findsOneWidget);
    expect(find.widgetWithText(OutlinedButton, 'Selfie memegang KTP'), findsNothing);
    expect(find.text(I18n.t('common.gallery')), findsOneWidget);
    expect(find.text(I18n.t('common.camera')), findsOneWidget);

    // Tidak ada luapan: pumpAndSettle gagal bila render flex meluap.
    expect(tester.takeException(), isNull);
  });
}
