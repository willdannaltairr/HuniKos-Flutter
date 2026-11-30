import 'package:flutter/material.dart';

import '../core/formatters.dart';
import '../core/i18n.dart';
import '../core/theme.dart';
import '../models/property.dart';
import 'network_image_view.dart';

/// Kartu kos untuk dua deretan halaman depan: foto lebar, ikon hati, judul,
/// status ketersediaan, dan harga dalam satu permukaan kartu.
///
/// Favorit hanya disimpan di perangkat karena kontrak API belum menyediakan
/// endpoint simpan/favorit, jadi tidak ada angka ulasan rekaan di sini.
class HomePropertyTile extends StatelessWidget {
  const HomePropertyTile({
    super.key,
    required this.property,
    required this.width,
    this.isFavorite = false,
    this.onFavoriteTap,
    this.onTap,
  });

  final PropertyItem property;
  final double width;
  final bool isFavorite;
  final VoidCallback? onFavoriteTap;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: width,
      child: Material(
        color: AppColors.paper,
        borderRadius: BorderRadius.circular(20),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(20),
          child: Padding(
            padding: const EdgeInsets.all(8),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                ClipRRect(
                  borderRadius: BorderRadius.circular(14),
                  child: Stack(
                    children: [
                      SizedBox(
                        width: double.infinity,
                        height: width * 0.70,
                        child: NetworkImageView(
                          url: property.coverImageUrl,
                          borderRadius: 0,
                        ),
                      ),
                      Positioned(
                        right: 8,
                        top: 8,
                        child: Material(
                          color: Colors.black.withValues(alpha: 0.28),
                          shape: const CircleBorder(
                            side: BorderSide(color: Colors.white, width: 1.5),
                          ),
                          child: InkWell(
                            customBorder: const CircleBorder(),
                            onTap: onFavoriteTap,
                            child: Padding(
                              padding: const EdgeInsets.all(6),
                              child: Icon(
                                isFavorite ? Icons.favorite : Icons.favorite_border,
                                size: 16,
                                color: isFavorite ? Colors.redAccent : Colors.white,
                              ),
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 8),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 2),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        property.name,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: AppFonts.label(14, weight: FontWeight.w700),
                      ),
                      const SizedBox(height: 2),
                      Row(
                        children: [
                          Icon(Icons.star_rounded, size: 14, color: AppColors.goldDeep),
                          const SizedBox(width: 3),
                          Text(
                            property.availableRooms > 0
                                ? I18n.t('explore.available')
                                : I18n.t('explore.full'),
                            style: AppFonts.label(12, weight: FontWeight.w600),
                          ),
                        ],
                      ),
                      const SizedBox(height: 2),
                      Text(
                        '${property.city} · ${property.availableRooms}/${property.totalRooms} kamar',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: AppFonts.label(11.5, color: AppColors.textSecondary),
                      ),
                      const SizedBox(height: 4),
                      Text.rich(
                        TextSpan(
                          style: AppFonts.label(12.5, weight: FontWeight.w700),
                          children: [
                            TextSpan(text: Formatters.rupiah(property.minPrice)),
                            TextSpan(
                              text: ' /bulan',
                              style: AppFonts.label(
                                11,
                                weight: FontWeight.w500,
                                color: AppColors.textSecondary,
                              ),
                            ),
                          ],
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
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
