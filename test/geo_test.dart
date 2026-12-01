import 'dart:async';
import 'dart:typed_data';

import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hunikos/core/geo.dart';
import 'package:hunikos/services/geocoding_service.dart';

/// Adapter Dio palsu: mengembalikan respons yang sudah disiapkan tanpa
/// menyentuh jaringan, supaya uji ini tidak bergantung pada Nominatim.
class _FakeAdapter implements HttpClientAdapter {
  _FakeAdapter(this.statusCode, this.body);

  final int statusCode;
  final Object? body;

  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<Uint8List>? requestStream,
    Future<void>? cancelFuture,
  ) async {
    return ResponseBody.fromString(
      body is String ? body as String : _json,
      statusCode,
      headers: {
        Headers.contentTypeHeader: [Headers.jsonContentType],
      },
    );
  }

  String get _json => '[]';

  @override
  void close({bool force = false}) {}
}

void main() {
  group('Geo.distanceInKm', () {
    test('jarak nol untuk titik yang sama', () {
      final km = Geo.distanceInKm(fromLat: -6.36, fromLng: 106.83, toLat: -6.36, toLng: 106.83);
      expect(km, closeTo(0, 0.0001));
    });

    test('satu derajat lintang sekitar 111 km', () {
      // Referensi: keliling bumi / 360 ≈ 111,19 km.
      final km = Geo.distanceInKm(fromLat: 0, fromLng: 0, toLat: 1, toLng: 0);
      expect(km, closeTo(111.19, 0.2));
    });

    test('jarak Depok ke Jakarta masuk akal (10-30 km)', () {
      // Universitas Indonesia (Depok) ke Monas (Jakarta Pusat).
      final km = Geo.distanceInKm(
        fromLat: -6.3600,
        fromLng: 106.8272,
        toLat: -6.1754,
        toLng: 106.8272,
      );
      expect(km, greaterThan(10));
      expect(km, lessThan(30));
    });
  });

  group('Geo.formatDistance', () {
    test('di bawah satu kilometer memakai meter', () {
      expect(Geo.formatDistance(0.35), '350 m');
    });

    test('satu kilometer ke atas memakai km', () {
      expect(Geo.formatDistance(12.4), contains('km'));
    });
  });

  group('GeocodingService', () {
    test('mengurai hasil pencarian menjadi koordinat', () async {
      final dio = Dio(BaseOptions(baseUrl: 'https://contoh.test'))
        ..httpClientAdapter = _FakeAdapter(
          200,
          '[{"display_name":"Kampus UI Depok","lat":"-6.3606","lon":"106.8272"}]',
        );

      final place = await GeocodingService(dio: dio).search('kampus ui');

      expect(place, isNotNull);
      expect(place!.name, 'Kampus UI Depok');
      expect(place.latitude, closeTo(-6.3606, 0.0001));
      expect(place.longitude, closeTo(106.8272, 0.0001));
    });

    test('daftar kosong berarti tempat tidak ditemukan', () async {
      final dio = Dio(BaseOptions(baseUrl: 'https://contoh.test'))
        ..httpClientAdapter = _FakeAdapter(200, '[]');

      expect(await GeocodingService(dio: dio).search('tempat ngawur'), isNull);
    });

    test('status selain 200 dilempar sebagai kesalahan yang bisa dibaca', () async {
      final dio = Dio(BaseOptions(baseUrl: 'https://contoh.test'))
        ..httpClientAdapter = _FakeAdapter(429, '[]');

      expect(
        () => GeocodingService(dio: dio).search('kampus'),
        throwsA(isA<GeocodingException>()),
      );
    });
  });
}
