import 'package:flutter/material.dart';
import 'package:map_launcher/map_launcher.dart';

import '../core/geo.dart';
import '../core/i18n.dart';
import '../core/theme.dart';
import '../services/geocoding_service.dart';

/// Kartu "Bandingkan jarak": pengguna mengetik tempat tujuan (misalnya nama
/// kampus), aplikasi mencari koordinatnya lalu menghitung jarak garis lurus
/// dari kos ini. Tombol rute membuka aplikasi peta lewat map_launcher.
///
/// Jarak yang ditampilkan adalah perkiraan Haversine, bukan panjang rute
/// perjalanan, jadi angkanya selalu lebih pendek daripada jarak berkendara.
class DistanceCompareCard extends StatefulWidget {
  const DistanceCompareCard({
    super.key,
    required this.propertyName,
    required this.latitude,
    required this.longitude,
    this.geocoding,
  });

  final String propertyName;
  final double latitude;
  final double longitude;

  /// Disuntikkan saat uji supaya tidak memanggil jaringan.
  final GeocodingService? geocoding;

  @override
  State<DistanceCompareCard> createState() => _DistanceCompareCardState();
}

class _DistanceCompareCardState extends State<DistanceCompareCard> {
  final _controller = TextEditingController();
  late final GeocodingService _geocoding = widget.geocoding ?? GeocodingService();

  bool _loading = false;
  String? _error;
  GeocodedPlace? _place;
  double? _distanceKm;

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  Future<void> _search() async {
    final query = _controller.text.trim();
    if (query.isEmpty || _loading) return;

    FocusScope.of(context).unfocus();
    setState(() {
      _loading = true;
      _error = null;
      _place = null;
      _distanceKm = null;
    });

    try {
      final place = await _geocoding.search(query);
      if (!mounted) return;
      if (place == null) {
        setState(() {
          _loading = false;
          _error = I18n.t('distance.notFound');
        });
        return;
      }

      setState(() {
        _loading = false;
        _place = place;
        _distanceKm = Geo.distanceInKm(
          fromLat: widget.latitude,
          fromLng: widget.longitude,
          toLat: place.latitude,
          toLng: place.longitude,
        );
      });
    } on GeocodingException {
      if (!mounted) return;
      setState(() {
        _loading = false;
        _error = I18n.t('distance.failed');
      });
    }
  }

  /// Membuka rute kos → tujuan di aplikasi peta yang tersedia.
  Future<void> _openRoute() async {
    final place = _place;
    if (place == null) return;

    try {
      await MapLauncher.directions(
        Location.coords(place.latitude, place.longitude, title: place.name),
        from: Location.coords(widget.latitude, widget.longitude, title: widget.propertyName),
        mode: TravelMode.driving,
      ).show();
    } on MapLaunchException {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(I18n.t('distance.noRoute'))),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final place = _place;
    final distance = _distanceKm;

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.paperSoft,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 34,
                height: 34,
                decoration: BoxDecoration(
                  color: AppColors.paper,
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Icon(Icons.route_outlined, size: 18, color: AppColors.inkSoft),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(I18n.t('distance.title'), style: AppFonts.title(15, weight: FontWeight.w700)),
                    Text(
                      I18n.t('distance.subtitle'),
                      style: AppFonts.label(11.5, color: AppColors.textSecondary),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: TextField(
                  controller: _controller,
                  textInputAction: TextInputAction.search,
                  onSubmitted: (_) => _search(),
                  style: AppFonts.label(13.5, weight: FontWeight.w500),
                  decoration: InputDecoration(
                    hintText: I18n.t('distance.hint'),
                    hintStyle: AppFonts.label(12.5, color: AppColors.textSecondary),
                    prefixIcon: const Icon(Icons.search_rounded, size: 19),
                    isDense: true,
                    contentPadding: const EdgeInsets.symmetric(vertical: 12),
                  ),
                ),
              ),
              const SizedBox(width: 8),
              SizedBox(
                height: 46,
                child: FilledButton(
                  onPressed: _loading ? null : _search,
                  style: FilledButton.styleFrom(
                    minimumSize: const Size(0, 46),
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                  ),
                  child: _loading
                      ? const SizedBox(
                          width: 16,
                          height: 16,
                          child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white),
                        )
                      : Text(I18n.t('distance.search')),
                ),
              ),
            ],
          ),
          if (_loading) ...[
            const SizedBox(height: 10),
            Text(
              I18n.t('distance.searching'),
              style: AppFonts.label(11.5, color: AppColors.textSecondary),
            ),
          ],
          if (_error != null) ...[
            const SizedBox(height: 10),
            Text(
              _error!,
              style: AppFonts.label(12, weight: FontWeight.w600, color: AppColors.dangerText),
            ),
          ],
          if (place != null && distance != null) ...[
            const SizedBox(height: 12),
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: AppColors.paper,
                borderRadius: BorderRadius.circular(14),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    I18n.t('distance.to', {'place': place.name}),
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: AppFonts.label(12, weight: FontWeight.w600),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    I18n.t('distance.value', {'distance': Geo.formatDistance(distance)}),
                    style: AppFonts.title(19, weight: FontWeight.w700),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    I18n.t('distance.note'),
                    style: AppFonts.label(10.5, color: AppColors.textSecondary),
                  ),
                  const SizedBox(height: 10),
                  SizedBox(
                    width: double.infinity,
                    child: OutlinedButton.icon(
                      onPressed: _openRoute,
                      icon: const Icon(Icons.map_outlined, size: 18),
                      label: Text(I18n.t('distance.openRoute')),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ],
      ),
    );
  }
}
