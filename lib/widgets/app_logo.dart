import 'package:flutter/material.dart';

/// Lambang HuniKos yang mengikuti mode warna aplikasi.
///
/// Mode terang memakai hijau di atas putih, mode gelap memakai putih di atas
/// hijau. [inverted] dipakai di atas foto/background hijau yang sudah gelap,
/// supaya logo tetap putih apa pun tema yang aktif.
class AppLogo extends StatelessWidget {
  const AppLogo({super.key, this.size = 88, this.inverted = false});

  final double size;
  final bool inverted;

  @override
  Widget build(BuildContext context) {
    final gelap = Theme.of(context).brightness == Brightness.dark;
    return Image.asset(
      gelap || inverted
          ? 'assets/images/logo_white.png'
          : 'assets/images/logo_green.png',
      width: size,
      height: size,
      fit: BoxFit.contain,
      semanticLabel: 'Logo HuniKos',
    );
  }
}
