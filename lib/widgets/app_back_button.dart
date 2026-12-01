import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import '../core/role_home.dart';
import '../providers/auth_provider.dart';

/// Tombol kembali yang selalu ada di halaman non-tab.
///
/// `context.pop()` hanya bekerja bila ada riwayat. Halaman yang dibuka lewat
/// `context.go` (stack diganti), lewat URL web, atau lewat deep link tidak
/// punya riwayat, sehingga AppBar tidak menggambar tombol kembali sendiri dan
/// pengguna terjebak. Cadangannya diarahkan ke rute induk halaman itu; bila
/// tidak ditentukan, ke beranda sesuai peran pengguna.
class AppBackButton extends StatelessWidget {
  const AppBackButton({super.key, this.fallback});

  final String? fallback;

  @override
  Widget build(BuildContext context) {
    return IconButton(
      onPressed: () {
        if (context.canPop()) {
          context.pop();
          return;
        }
        final target = fallback ??
            homeForRole(context.read<AuthProvider>().user?.role ?? 'tenant');
        context.go(target);
      },
      icon: const Icon(Icons.arrow_back_rounded),
      tooltip: 'Kembali',
    );
  }
}
