import 'package:flutter/material.dart';

import '../core/i18n.dart';
import '../core/theme.dart';

/// Kepala halaman depan: foto penuh lebar, lokasi, tombol profil, sapaan
/// dua baris, dan bilah cari transparan seperti pada rujukan visual.
class HomeHeroHeader extends StatelessWidget {
  const HomeHeroHeader({
    super.key,
    required this.firstName,
    required this.city,
    required this.query,
    required this.filterCount,
    required this.avatarUrl,
    required this.initials,
    required this.onSearch,
    required this.onFilter,
    required this.onProfile,
    this.coverUrl,
  });

  final String firstName;
  final String? city;
  final String query;
  final int filterCount;
  final String? avatarUrl;
  final String initials;
  final VoidCallback onSearch;
  final VoidCallback onFilter;
  final VoidCallback onProfile;
  final String? coverUrl;

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      // Sudut bawah melengkung mengikuti rujukan visual, bukan potongan lurus.
      borderRadius: const BorderRadius.vertical(bottom: Radius.circular(28)),
      child: SizedBox(
        height: 280,
        width: double.infinity,
        child: Stack(
          fit: StackFit.expand,
          children: [
            _Photo(url: coverUrl),
            // Scrim lembut supaya foto tetap terlihat; lapisan hitam pekat
            // di bagian bawah sebelumnya tampak seperti pita hitam.
            const DecoratedBox(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [Color(0x99000000), Color(0x26000000), Color(0x8A000000)],
                  stops: [0, 0.42, 1],
                ),
              ),
            ),
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 12, 20, 18),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    const Icon(Icons.place_outlined, size: 14, color: Colors.white),
                    const SizedBox(width: 3),
                    Text(
                      city ?? I18n.t('explore.allCities'),
                      style: AppFonts.label(12, weight: FontWeight.w600, color: Colors.white),
                    ),
                    const Spacer(),
                    GestureDetector(
                      onTap: onProfile,
                      child: CircleAvatar(
                        radius: 16,
                        backgroundColor: Colors.white.withValues(alpha: 0.9),
                        foregroundImage: avatarUrl == null || avatarUrl!.isEmpty
                            ? null
                            : NetworkImage(avatarUrl!),
                        child: avatarUrl == null || avatarUrl!.isEmpty
                            ? Text(initials, style: AppFonts.label(11, color: AppColors.brand))
                            : null,
                      ),
                    ),
                  ],
                ),
                const Spacer(),
                Text(
                  I18n.t('explore.greeting', {'name': firstName}),
                  maxLines: 2,
                  style: AppFonts.title(
                    25,
                    weight: FontWeight.w700,
                    color: Colors.white,
                  ).copyWith(height: 1.2),
                ),
                const SizedBox(height: 16),
                _SearchPill(
                  query: query,
                  filterCount: filterCount,
                  onSearch: onSearch,
                  onFilter: onFilter,
                ),
              ],
            ),
          ),
        ],
      ),
    ),
  );
}
}

class _Photo extends StatelessWidget {
  const _Photo({required this.url});

  final String? url;

  @override
  Widget build(BuildContext context) {
    if (url == null || url!.isEmpty) {
      return Image.asset(
        'assets/images/landing_house.jpg',
        fit: BoxFit.cover,
        errorBuilder: (_, _, _) => Container(color: AppColors.brand),
      );
    }
    return Image.network(
      url!,
      fit: BoxFit.cover,
      errorBuilder: (_, _, _) => Image.asset(
        'assets/images/landing_house.jpg',
        fit: BoxFit.cover,
        errorBuilder: (_, _, _) => Container(color: AppColors.brand),
      ),
    );
  }
}

class _SearchPill extends StatelessWidget {
  const _SearchPill({
    required this.query,
    required this.filterCount,
    required this.onSearch,
    required this.onFilter,
  });

  final String query;
  final int filterCount;
  final VoidCallback onSearch;
  final VoidCallback onFilter;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.22),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: Colors.white.withValues(alpha: 0.35)),
      ),
      child: Row(
        children: [
          const Icon(Icons.search_rounded, size: 20, color: Colors.white),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                GestureDetector(
                  onTap: onSearch,
                  child: Text(
                    query.isEmpty ? I18n.t('explore.searchPlaces') : query,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: AppFonts.label(13, weight: FontWeight.w700, color: Colors.white),
                  ),
                ),
                const SizedBox(height: 2),
                GestureDetector(
                  onTap: onFilter,
                  child: Text(
                    I18n.t('explore.stayDetails'),
                    style: AppFonts.label(11, color: Colors.white.withValues(alpha: 0.82)),
                  ),
                ),
              ],
            ),
          ),
          // Filter tetap bisa dibuka lewat baris kedua; angka ini hanya
          // penanda jumlah filter aktif tanpa mengubah bentuk pil.
          if (filterCount > 0)
            Text(
              '$filterCount',
              style: AppFonts.label(11, weight: FontWeight.w700, color: Colors.white),
            ),
        ],
      ),
    );
  }
}
