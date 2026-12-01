import 'dart:math' as math;

import 'package:intl/intl.dart';

/// Perhitungan jarak antar dua koordinat.
///
/// Memakai rumus Haversine: jarak garis lurus di permukaan bumi. Rute
/// perjalanan sebenarnya selalu lebih panjang, jadi angkanya ditampilkan
/// sebagai perkiraan, bukan janji.
class Geo {
  const Geo._();

  /// Jari-jari rata-rata bumi dalam kilometer.
  static const double _earthRadiusKm = 6371.0088;

  static final NumberFormat _km = NumberFormat('#,##0.#', 'id_ID');

  static double _radians(double degrees) => degrees * math.pi / 180;

  static double distanceInKm({
    required double fromLat,
    required double fromLng,
    required double toLat,
    required double toLng,
  }) {
    final dLat = _radians(toLat - fromLat);
    final dLng = _radians(toLng - fromLng);
    final a = math.sin(dLat / 2) * math.sin(dLat / 2) +
        math.cos(_radians(fromLat)) *
            math.cos(_radians(toLat)) *
            math.sin(dLng / 2) *
            math.sin(dLng / 2);
    return 2 * _earthRadiusKm * math.asin(math.sqrt(a));
  }

  /// Satuan meter untuk jarak di bawah 1 km supaya angkanya tetap terbaca.
  static String formatDistance(double km) {
    if (km < 1) return '${(km * 1000).round()} m';
    return '${_km.format(km)} km';
  }
}
