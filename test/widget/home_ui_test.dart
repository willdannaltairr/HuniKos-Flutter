import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hunikos/core/api_client.dart';
import 'package:hunikos/core/i18n.dart';
import 'package:hunikos/core/theme.dart';
import 'package:hunikos/core/token_storage.dart';
import 'package:hunikos/models/property.dart';
import 'package:hunikos/providers/owner_provider.dart';
import 'package:hunikos/screens/owner/property_form_screen.dart';
import 'package:hunikos/services/owner_service.dart';
import 'package:hunikos/widgets/home_hero_header.dart';
import 'package:hunikos/widgets/home_property_tile.dart';
import 'package:provider/provider.dart';

PropertyItem _property() => const PropertyItem(
      id: 'p1',
      name: 'Kos Putri Anggrek',
      city: 'Yogyakarta',
      address: 'Jl. Anggrek No. 5',
      propertyType: 'putri',
      availableRooms: 2,
      totalRooms: 3,
      minPrice: 750000,
    );

void main() {
  testWidgets('kartu home menampilkan info kos dan hati bisa diubah', (tester) async {
    var favorited = false;

    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.build(ThemeMode.light),
        home: Scaffold(
          body: StatefulBuilder(
            builder: (context, setState) {
              return HomePropertyTile(
                property: _property(),
                width: 188,
                isFavorite: favorited,
                onFavoriteTap: () => setState(() => favorited = !favorited),
              );
            },
          ),
        ),
      ),
    );
    await tester.pump();

    expect(find.text('Kos Putri Anggrek'), findsOneWidget);
    expect(find.textContaining('Yogyakarta'), findsOneWidget);
    expect(find.textContaining('Rp'), findsOneWidget);
    expect(find.byIcon(Icons.favorite_border), findsOneWidget);

    await tester.tap(find.byIcon(Icons.favorite_border));
    await tester.pump();
    expect(find.byIcon(Icons.favorite), findsOneWidget);
  });

  testWidgets('hero home menampilkan sapaan dan bilah cari dua baris', (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.build(ThemeMode.light),
        home: Scaffold(
          body: HomeHeroHeader(
            firstName: 'Martin',
            city: 'Yogyakarta',
            query: '',
            filterCount: 2,
            avatarUrl: null,
            initials: 'MD',
            onSearch: () {},
            onFilter: () {},
            onProfile: () {},
          ),
        ),
      ),
    );
    await tester.pump();

    expect(find.textContaining('Martin'), findsOneWidget);
    expect(find.text('Yogyakarta'), findsOneWidget);
    expect(find.text(I18n.t('explore.searchPlaces')), findsOneWidget);
    expect(find.text(I18n.t('explore.stayDetails')), findsOneWidget);
    // Filter tetap bisa dibuka lewat baris kedua; jumlah aktif ditampilkan.
    expect(find.text('2'), findsOneWidget);
  });

  testWidgets('form kos menyediakan input foto', (tester) async {
    final owner = OwnerProvider(OwnerService(ApiClient(TokenStorage())));

    await tester.pumpWidget(
      ChangeNotifierProvider<OwnerProvider>.value(
        value: owner,
        child: const MaterialApp(home: PropertyFormScreen()),
      ),
    );
    await tester.pump();

    // Form memakai ListView yang membangun anak secara lazily, jadi field
    // foto yang berada di bawah lipatan perlu digulir sampai terlihat.
    await tester.scrollUntilVisible(
      find.text('Tambah foto kos'),
      500,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.pump();

    expect(find.text('Foto kos'), findsOneWidget);
    expect(find.text('Tambah foto kos'), findsOneWidget);
    expect(find.textContaining('Maksimal 5 foto'), findsOneWidget);
  });
}
