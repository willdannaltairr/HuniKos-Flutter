import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../core/i18n.dart';
import '../../core/theme.dart';

/// Halaman "get started" berisi tiga slide yang menjelaskan keunggulan
/// HuniKos. Foto menutupi layar, lembar melengkung memuat penjelasan, dan
/// satu tombol di bagian bawah: Selanjutnya pada dua slide pertama, lalu
/// Mulai di slide terakhir.
class LandingScreen extends StatefulWidget {
  const LandingScreen({super.key});

  @override
  State<LandingScreen> createState() => _LandingScreenState();
}

class _OnboardingSlide {
  const _OnboardingSlide({
    required this.image,
    required this.titleKey,
    required this.bodyKey,
    required this.icon,
  });

  final String image;
  final String titleKey;
  final String bodyKey;
  final IconData icon;
}

class _LandingScreenState extends State<LandingScreen> {
  final PageController _controller = PageController();
  int _halaman = 0;

  static const _slides = [
    _OnboardingSlide(
      image: 'assets/images/landing_house.jpg',
      titleKey: 'onboarding.searchTitle',
      bodyKey: 'onboarding.searchBody',
      icon: Icons.search_rounded,
    ),
    _OnboardingSlide(
      image: 'assets/images/onboarding_keys.jpg',
      titleKey: 'onboarding.bookTitle',
      bodyKey: 'onboarding.bookBody',
      icon: Icons.event_available_outlined,
    ),
    _OnboardingSlide(
      image: 'assets/images/onboarding_room.jpg',
      titleKey: 'onboarding.manageTitle',
      bodyKey: 'onboarding.manageBody',
      icon: Icons.meeting_room_outlined,
    ),
  ];

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _keHalaman(int index) {
    _controller.animateToPage(
      index,
      duration: const Duration(milliseconds: 420),
      curve: Curves.easeOut,
    );
  }

  void _lanjut() {
    if (_halaman < _slides.length - 1) {
      _keHalaman(_halaman + 1);
      return;
    }
    context.go('/login');
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Stack(
        fit: StackFit.expand,
        children: [
          PageView.builder(
            controller: _controller,
            onPageChanged: (index) => setState(() => _halaman = index),
            itemCount: _slides.length,
            itemBuilder: (context, index) => _SlidePhoto(slide: _slides[index]),
          ),
          // Gelap di atas supaya tulisan merek terbaca di foto apa pun.
          const IgnorePointer(
            child: DecoratedBox(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [Color(0xA6000000), Color(0x40000000), Color(0x00000000)],
                  stops: [0, 0.4, 0.72],
                ),
              ),
            ),
          ),
          SafeArea(
            child: Column(
              children: [
                // Area atas hanya hiasan: geseran diteruskan ke PageView.
                const Expanded(child: IgnorePointer(child: _Branding())),
                _InfoSheet(
                  slide: _slides[_halaman],
                  halaman: _halaman,
                  total: _slides.length,
                  onDotTap: _keHalaman,
                  onLanjut: _lanjut,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// Satu foto penuh untuk slide.
class _SlidePhoto extends StatelessWidget {
  const _SlidePhoto({required this.slide});

  final _OnboardingSlide slide;

  @override
  Widget build(BuildContext context) {
    return Image.asset(
      slide.image,
      fit: BoxFit.cover,
      alignment: Alignment.center,
    );
  }
}

/// Tanda tangan aplikasi yang tetap tampil di semua slide.
class _Branding extends StatelessWidget {
  const _Branding();

  @override
  Widget build(BuildContext context) {
    return Center(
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
            child: Icon(Icons.home_work_rounded, size: 34, color: AppColors.ink),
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
            style: AppFonts.label(12.5, weight: FontWeight.w500, color: Colors.white)
                .copyWith(shadows: const [Shadow(color: Color(0x66000000), blurRadius: 8)]),
          ),
        ],
      ),
    );
  }
}

/// Lembar putih melengkung berisi judul, penjelasan, titik halaman, dan tombol.
class _InfoSheet extends StatelessWidget {
  const _InfoSheet({
    required this.slide,
    required this.halaman,
    required this.total,
    required this.onDotTap,
    required this.onLanjut,
  });

  final _OnboardingSlide slide;
  final int halaman;
  final int total;
  final ValueChanged<int> onDotTap;
  final VoidCallback onLanjut;

  @override
  Widget build(BuildContext context) {
    final width = MediaQuery.sizeOf(context).width;
    final dome = width * 0.13;
    final terakhir = halaman == total - 1;

    return Container(
      width: double.infinity,
      decoration: BoxDecoration(
        color: AppColors.paper,
        borderRadius: BorderRadius.only(
          topLeft: Radius.elliptical(width / 2, dome),
          topRight: Radius.elliptical(width / 2, dome),
        ),
      ),
      child: Padding(
        padding: EdgeInsets.fromLTRB(24, dome + 18, 24, 22),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            AnimatedSwitcher(
              duration: const Duration(milliseconds: 220),
              child: _SlideCopy(key: ValueKey(halaman), slide: slide),
            ),
            const SizedBox(height: 18),
            _Dots(halaman: halaman, total: total, onTap: onDotTap),
            const SizedBox(height: 18),
            SizedBox(
              width: double.infinity,
              child: FilledButton(
                onPressed: onLanjut,
                style: FilledButton.styleFrom(minimumSize: const Size.fromHeight(52)),
                child: Text(
                  terakhir
                      ? I18n.t('landing.getStarted')
                      : I18n.t('onboarding.next'),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Teks slide yang berganti dengan animasi singkat.
class _SlideCopy extends StatelessWidget {
  const _SlideCopy({super.key, required this.slide});

  final _OnboardingSlide slide;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Container(
          width: 48,
          height: 48,
          decoration: BoxDecoration(
            color: AppColors.paperSoft,
            borderRadius: BorderRadius.circular(15),
          ),
          child: Icon(slide.icon, size: 23, color: AppColors.ink),
        ),
        const SizedBox(height: 12),
        Text(
          I18n.t(slide.titleKey),
          textAlign: TextAlign.center,
          style: AppFonts.title(20, weight: FontWeight.w800),
        ),
        const SizedBox(height: 8),
        Text(
          I18n.t(slide.bodyKey),
          textAlign: TextAlign.center,
          style: AppFonts.label(13, color: AppColors.textSecondary),
        ),
      ],
    );
  }
}

/// Titik penanda halaman; bisa diketuk untuk loncat ke slide tertentu.
class _Dots extends StatelessWidget {
  const _Dots({required this.halaman, required this.total, required this.onTap});

  final int halaman;
  final int total;
  final ValueChanged<int> onTap;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        for (var i = 0; i < total; i++)
          GestureDetector(
            onTap: () => onTap(i),
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 220),
              margin: const EdgeInsets.symmetric(horizontal: 4),
              width: i == halaman ? 24 : 8,
              height: 8,
              decoration: BoxDecoration(
                color: i == halaman ? AppColors.ink : AppColors.border,
                borderRadius: BorderRadius.circular(999),
              ),
            ),
          ),
      ],
    );
  }
}
