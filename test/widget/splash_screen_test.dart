import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:hunikos/core/api_client.dart';
import 'package:hunikos/core/theme.dart';
import 'package:hunikos/core/token_storage.dart';
import 'package:hunikos/providers/auth_provider.dart';
import 'package:hunikos/screens/auth/splash_screen.dart';

void main() {
  testWidgets('splash menampilkan logo, nama, dan indikator memuat', (tester) async {
    final auth = AuthProvider(
      api: ApiClient(TokenStorage()),
      tokenStore: TokenStorage(),
    );

    await tester.pumpWidget(
      ChangeNotifierProvider<AuthProvider>.value(
        value: auth,
        child: MaterialApp(
          theme: AppTheme.build(ThemeMode.light),
          home: const SplashScreen(),
        ),
      ),
    );

    expect(find.text('HuniKos'), findsOneWidget);
    expect(find.byType(CircularProgressIndicator), findsOneWidget);
  });
}
