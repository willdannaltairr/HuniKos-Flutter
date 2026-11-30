import 'dart:async';

import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import '../../core/i18n.dart';
import '../../core/theme.dart';
import '../../providers/auth_provider.dart';

/// Layar pembuka. Logo dan nama aplikasi muncul perlahan, lalu layar pindah
/// ke sambutan begitu sesi selesai dibaca (atau setelah batas waktu).
class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;
  late final Animation<double> _fade;
  late final Animation<double> _scale;
  late final AuthProvider _auth;
  Timer? _timer;
  bool _berangkat = false;
  bool _terpasang = false;

  /// Batas tunggu: backend gratis bisa tidur, jadi splash tidak boleh
  /// menggantung selamanya meski pembacaan sesi masih berjalan.
  static const _batasTunggu = Duration(seconds: 6);

  @override
  void initState() {
    super.initState();

    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 900),
    );
    _fade = CurvedAnimation(parent: _controller, curve: Curves.easeOut);
    _scale = Tween<double>(begin: 0.82, end: 1).animate(
      CurvedAnimation(parent: _controller, curve: Curves.easeOutBack),
    );
    _controller.forward();

    // Pengaman waktu dipasang di sini; pembacaan provider dilakukan di
    // didChangeDependencies agar masih memakai context yang aktif.
    _timer = Timer(_batasTunggu, _lanjut);
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_terpasang) return;
    _terpasang = true;

    // Simpan referensinya: context tidak boleh dibaca lagi di dispose().
    _auth = context.read<AuthProvider>();
    _auth.addListener(_cekSesi);
    _cekSesi();
  }

  @override
  void dispose() {
    if (_terpasang) _auth.removeListener(_cekSesi);
    _timer?.cancel();
    _controller.dispose();
    super.dispose();
  }

  void _cekSesi() {
    if (_auth.status != AuthStatus.checking) _lanjut();
  }

  void _lanjut() {
    if (_berangkat || !mounted) return;
    _berangkat = true;
    // Tampilkan animasi minimal satu putaran penuh sebelum berpindah.
    _controller.forward().then((_) {
      if (!mounted) return;
      context.go('/');
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        width: double.infinity,
        height: double.infinity,
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [Color(0xFF222222), Color(0xFF3A3A3A)],
          ),
        ),
        child: SafeArea(
          child: FadeTransition(
            opacity: _fade,
            child: ScaleTransition(
              scale: _scale,
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Container(
                    width: 88,
                    height: 88,
                    decoration: BoxDecoration(
                      color: Colors.white.withValues(alpha: 0.95),
                      borderRadius: BorderRadius.circular(26),
                    ),
                    child: Icon(
                      Icons.home_work_rounded,
                      size: 42,
                      color: const Color(0xFF222222),
                    ),
                  ),
                  const SizedBox(height: 20),
                  Text(
                    I18n.t('landing.brand'),
                    style: AppFonts.title(
                      30,
                      weight: FontWeight.w800,
                      color: Colors.white,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    I18n.t('landing.tagline'),
                    style: AppFonts.label(
                      12.5,
                      weight: FontWeight.w500,
                      color: Colors.white.withValues(alpha: 0.78),
                    ),
                  ),
                  const SizedBox(height: 34),
                  const SizedBox(
                    width: 26,
                    height: 26,
                    child: CircularProgressIndicator(
                      strokeWidth: 2.4,
                      color: Colors.white,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
