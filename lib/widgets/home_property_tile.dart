import 'package:flutter/material.dart';

import '../core/formatters.dart';
import '../core/i18n.dart';
import '../core/theme.dart';
import '../models/property.dart';
import 'network_image_view.dart';

/// Kartu kos untuk deretan beranda, mengikuti kartu "Best Offers":
/// latar krem, badge tipe di kiri atas foto, lalu nama kos, harga besar,
/// lokasi, dan deretan pill informasi.
///
/// Tidak ada ikon hati: kontrak API belum punya fitur favorit, jadi tombol
/// itu hanya akan menyesatkan pengguna.
class HomePropertyTile extends StatelessWidget {
  const HomePropertyTile({
    super.key,
    required this.property,
    required this.width,
    this.onTap,
  });

  final PropertyItem property;
  final double width;
  final VoidCallback? onTap;

  /// Tinggi kartu dipakai juga oleh pemanggil saat menyiapkan deretan.
  ///
  /// Angkanya sedikit lega karena di layar sempit dua pill bisa turun ke baris
  /// kedua dan font pengganti saat uji lebih tinggi daripada font aslinya.
  /// Tanpa ruang ini isi kartu meluap; terlalu lega membuat sisa kosong besar
  /// di bawah pill, jadi nilainya dijaga di antara keduanya.
  static double heightFor(double width) => width * 0.60 + 140;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: width,
      height: heightFor(width),
      child: Material(
        color: AppColors.paperSoft,
        borderRadius: BorderRadius.circular(24),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(24),
          child: Padding(
            padding: const EdgeInsets.all(8),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Stack(
                  children: [
                    ClipRRect(
                      borderRadius: BorderRadius.circular(18),
                      child: SizedBox(
                        width: double.infinity,
                        height: width * 0.60,
                        child: NetworkImageView(
                          url: property.coverImageUrl,
                          borderRadius: 0,
                        ),
                      ),
                    ),
                    Positioned(
                      left: 8,
                      top: 8,
                      child: Container(
                        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                        decoration: BoxDecoration(
                          color: AppColors.paper,
                          borderRadius: BorderRadius.circular(999),
                        ),
                        child: Text(
                          property.typeLabel,
                          style: AppFonts.label(11.5, weight: FontWeight.w600),
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 10),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 6),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        crossAxisAlignment: CrossAxisAlignment.end,
                        children: [
                          Expanded(
                            child: Text(
                              property.name,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: AppFonts.title(15, weight: FontWeight.w700),
                            ),
                          ),
                          const SizedBox(width: 8),
                          // Harga dibatasi sebagian lebar kartu lalu diskalakan
                          // turun bila perlu, supaya nominalnya tetap utuh dan
                          // barisnya tidak meluap di layar sempit.
                          ConstrainedBox(
                            constraints: BoxConstraints(maxWidth: width * 0.52),
                            child: FittedBox(
                              fit: BoxFit.scaleDown,
                              alignment: Alignment.centerRight,
                              child: Text(
                                Formatters.rupiah(property.minPrice),
                                maxLines: 1,
                                style: AppFonts.title(16, weight: FontWeight.w700),
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 3),
                      Text(
                        I18n.t('explore.location', {'city': property.city}),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: AppFonts.label(11.5, color: AppColors.textSecondary),
                      ),
                      const SizedBox(height: 9),
                      Wrap(
                        spacing: 6,
                        runSpacing: 6,
                        children: [
                          _InfoPill(
                            icon: Icons.meeting_room_outlined,
                            label: property.availableRooms > 0
                                ? I18n.t('explore.roomsLeftShort', {
                                    'count': '${property.availableRooms}',
                                  })
                                : I18n.t('explore.full'),
                          ),
                          _InfoPill(
                            icon: Icons.apartment_outlined,
                            label: I18n.t('explore.roomsTotal', {'count': '${property.totalRooms}'}),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// Pill kecil berlatar putih di bawah kartu, seperti "3 Beds" pada rujukan.
class _InfoPill extends StatelessWidget {
  const _InfoPill({required this.icon, required this.label});

  final IconData icon;
  final String label;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: AppColors.paper,
        borderRadius: BorderRadius.circular(999),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 13, color: AppColors.textSecondary),
          const SizedBox(width: 5),
          Text(
            label,
            style: AppFonts.label(11, weight: FontWeight.w600, color: AppColors.textSecondary),
          ),
        ],
      ),
    );
  }
}
