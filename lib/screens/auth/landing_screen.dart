import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../core/i18n.dart';
import '../../core/theme.dart';

/// Pintu masuk aplikasi: foto rumah menutupi layar, lembar melengkung di
/// bawah berisi sapaan dan satu tombol untuk mulai masuk.
class LandingScreen extends StatelessWidget {
  const LandingScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Stack(
        fit: StackFit.expand,
        children: [
          Image.asset(
            'assets/images/landing_house.jpg',
            fit: BoxFit.cover,
            alignment: Alignment.center,
          ),
          // Lapisan gelap di bagian atas supaya tulisan putih tetap terbaca,
          // termasuk saat foto memuat langit cerah.
          const DecoratedBox(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [Color(0xA6000000), Color(0x40000000), Color(0x00000000)],
                stops: [0, 0.4, 0.72],
              ),
            ),
          ),
          Column(
            children: [
              const Expanded(child: _Branding()),
              _WelcomeSheet(),
            ],
          ),
        ],
      ),
    );
  }
}

/// Tanda tangan aplikasi di atas foto.
class _Branding extends StatelessWidget {
  const _Branding();

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      bottom: false,
      child: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 74,
              height: 74,
              decoration: BoxDecoration(
                color: Colors.white.withValues(alpha: 0.94),
                shape: BoxShape.circle,
              ),
              child: Icon(
                Icons.home_work_rounded,
                size: 34,
                color: AppColors.ink,
              ),
            ),
            const SizedBox(height: 14),
            Text(
              I18n.t('landing.brand'),
              style: AppFonts.title(30, weight: FontWeight.w700, color: Colors.white).copyWith(
                shadows: const [Shadow(color: Color(0x66000000), blurRadius: 10)],
              ),
            ),
            const SizedBox(height: 4),
            Text(
              I18n.t('landing.tagline'),
              style: AppFonts.label(
                12.5,
                weight: FontWeight.w500,
                color: Colors.white,
              ).copyWith(shadows: const [Shadow(color: Color(0x66000000), blurRadius: 8)]),
            ),
          ],
        ),
      ),
    );
  }
}

/// Lembar putih dengan tepi atas melengkung, seperti pada rujukan.
class _WelcomeSheet extends StatelessWidget {
  const _WelcomeSheet();

  @override
  Widget build(BuildContext context) {
    final width = MediaQuery.sizeOf(context).width;
    final dome = width * 0.13;

    return Container(
      width: double.infinity,
      decoration: BoxDecoration(
        color: AppColors.paper,
        borderRadius: BorderRadius.only(
          topLeft: Radius.elliptical(width / 2, dome),
          topRight: Radius.elliptical(width / 2, dome),
        ),
      ),
      child: SafeArea(
        top: false,
        child: Padding(
          padding: EdgeInsets.fromLTRB(24, dome + 18, 24, 22),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                I18n.t('landing.title'),
                textAlign: TextAlign.center,
                style: AppFonts.title(25, weight: FontWeight.w800),
              ),
              const SizedBox(height: 10),
              Text(
                I18n.t('landing.subtitle1'),
                textAlign: TextAlign.center,
                style: AppFonts.label(13, color: AppColors.textSecondary),
              ),
              Text(
                I18n.t('landing.subtitle2'),
                textAlign: TextAlign.center,
                style: AppFonts.label(13, color: AppColors.textSecondary),
              ),
              const SizedBox(height: 20),
              SizedBox(
                width: double.infinity,
                child: FilledButton(
                  onPressed: () => context.go('/login'),
                  style: FilledButton.styleFrom(minimumSize: const Size.fromHeight(52)),
                  child: Text(I18n.t('landing.getStarted')),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
