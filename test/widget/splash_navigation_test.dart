import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
import 'package:hunikos/core/api_client.dart';
import 'package:hunikos/core/theme.dart';
import 'package:hunikos/core/token_storage.dart';
import 'package:hunikos/providers/auth_provider.dart';
import 'package:hunikos/screens/auth/splash_screen.dart';

/// Token kosong membuat bootstrap selesai tanpa memanggil jaringan.
class _TokenKosong extends TokenStorage {
  @override
  Future<String?> read() async => null;
}

void main() {
  testWidgets('splash berpindah ke landing setelah sesi selesai', (tester) async {
    final tokens = _TokenKosong();
    final auth = AuthProvider(api: ApiClient(tokens), tokenStore: tokens);
    await auth.bootstrap();

    final router = GoRouter(
      initialLocation: '/splash',
      routes: [
        GoRoute(
          path: '/splash',
          builder: (context, state) => const SplashScreen(),
        ),
        GoRoute(
          path: '/',
          builder: (context, state) => const Text('HALAMAN SAMBUTAN'),
        ),
      ],
    );

    await tester.pumpWidget(
      ChangeNotifierProvider<AuthProvider>.value(
        value: auth,
        child: MaterialApp.router(
          theme: AppTheme.build(ThemeMode.light),
          routerConfig: router,
        ),
      ),
    );

    // Animasi selesai lalu splash menyerahkan layar ke rute sambutan.
    await tester.pumpAndSettle(const Duration(milliseconds: 100));

    expect(find.text('HALAMAN SAMBUTAN'), findsOneWidget);
    expect(find.byType(SplashScreen), findsNothing);
  });
}
