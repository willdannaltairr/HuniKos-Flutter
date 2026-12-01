import 'dart:convert';

import 'package:dio/dio.dart';

/// Satu tempat hasil pencarian alamat.
class GeocodedPlace {
  const GeocodedPlace({
    required this.name,
    required this.latitude,
    required this.longitude,
  });

  final String name;
  final double latitude;
  final double longitude;
}

/// Mencari koordinat dari nama tempat lewat Nominatim (OpenStreetMap).
///
/// Sengaja tidak memakai ApiClient HuniKos karena alamatnya berbeda dan
/// permintaan ini tidak butuh token. Hasilnya dipakai menghitung jarak dari
/// kos ke tempat tujuan yang diketik pengguna.
class GeocodingService {
  GeocodingService({Dio? dio})
      : _dio = dio ??
            Dio(
              BaseOptions(
                baseUrl: 'https://nominatim.openstreetmap.org',
                connectTimeout: const Duration(seconds: 12),
                receiveTimeout: const Duration(seconds: 12),
                headers: {
                  'Accept': 'application/json',
                  // Aturan Nominatim meminta identitas aplikasi. Browser
                  // mengabaikan header ini, tapi Android memakainya.
                  'User-Agent': 'HuniKos/1.0 (proyek siswa)',
                },
                // Status non-2xx ditangani sendiri supaya pesannya jelas.
                validateStatus: (_) => true,
              ),
            );

  final Dio _dio;

  /// Mengembalikan null bila tidak ada hasil, melempar bila gagal terhubung.
  Future<GeocodedPlace?> search(String query) async {
    final Response<dynamic> response;
    try {
      response = await _dio.get(
        '/search',
        queryParameters: {
          'q': query,
          'format': 'jsonv2',
          'limit': 1,
          // Hasil di luar Indonesia tidak relevan untuk pencarian kos.
          'countrycodes': 'id',
        },
      );
    } on DioException {
      throw const GeocodingException('Tidak bisa terhubung ke layanan peta.');
    }

    if (response.statusCode != 200) {
      throw GeocodingException('Layanan peta menolak permintaan (${response.statusCode}).');
    }

    final data = response.data;
    final List<dynamic> list;
    if (data is List) {
      list = data;
    } else if (data is String) {
      list = jsonDecode(data) as List<dynamic>;
    } else {
      list = const [];
    }
    if (list.isEmpty) return null;

    final first = list.first;
    if (first is! Map) return null;
    final latitude = double.tryParse('${first['lat']}');
    final longitude = double.tryParse('${first['lon']}');
    if (latitude == null || longitude == null) return null;

    return GeocodedPlace(
      name: '${first['display_name'] ?? query}',
      latitude: latitude,
      longitude: longitude,
    );
  }
}

/// Pesan kesalahan yang bisa langsung ditampilkan ke pengguna.
class GeocodingException implements Exception {
  const GeocodingException(this.message);

  final String message;

  @override
  String toString() => message;
}
