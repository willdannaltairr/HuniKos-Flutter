import 'package:flutter_test/flutter_test.dart';
import 'package:hunikos/core/api_client.dart';
import 'package:hunikos/core/token_storage.dart';
import 'package:hunikos/models/booking.dart';
import 'package:hunikos/models/booking_detail.dart';
import 'package:hunikos/models/payment.dart';
import 'package:hunikos/providers/tenant_provider.dart';
import 'package:hunikos/services/tenant_service.dart';

// Regresi: percobaan bayar yang gagal di tengah meninggalkan baris PENDING
// tanpa token Midtrans dan tanpa bukti. Baris itu pernah dianggap "sedang
// dibayar", sehingga tombol Bayar dan Lanjutkan pembayaran sama-sama hilang
// dan pengguna tidak bisa membayar lagi.

Payment _payment({
  required String status,
  String? midtransOrderId,
  String? proofUrl,
}) {
  return Payment(
    id: 'pay-${midtransOrderId ?? proofUrl ?? status}',
    bookingId: 'bk1',
    amount: 1200000,
    status: status,
    bookingCode: 'BK-TEST',
    roomNumber: '101',
    propertyName: 'Kos Melati',
    tenantName: 'Andi',
    midtransOrderId: midtransOrderId,
    proofUrl: proofUrl,
  );
}

BookingDetail _detail(List<Payment> payments) {
  return BookingDetail(
    booking: const Booking(
      id: 'bk1',
      bookingCode: 'BK-TEST',
      status: 'AWAITING_PAYMENT',
      startDate: '2026-12-01',
      endDate: '2027-01-01',
      durationMonths: 1,
      rentalPriceSnapshot: 1200000,
      totalAmount: 1200000,
      room: BookingRoom(id: 'r1', roomNumber: '101', roomType: 'standard'),
      property: BookingProperty(id: 'p1', name: 'Kos Melati', city: 'Yogyakarta'),
      tenant: BookingTenant(id: 'u1', fullName: 'Andi'),
    ),
    payments: payments,
    history: const [],
  );
}

void main() {
  final provider = TenantProvider(TenantService(ApiClient(TokenStorage())));

  test('baris PENDING tanpa token dan tanpa bukti dikenali sebagai sisa percobaan', () {
    final yatim = _payment(status: 'PENDING');
    expect(yatim.isOrphanPending, isTrue);
    expect(yatim.fromMidtrans, isFalse);
    expect(yatim.hasProof, isFalse);
  });

  test('payment Midtrans dan bukti transfer bukan baris yatim', () {
    expect(_payment(status: 'PENDING', midtransOrderId: 'BK-1-ABC').isOrphanPending, isFalse);
    expect(_payment(status: 'PENDING', proofUrl: 'https://x/bukti.png').isOrphanPending, isFalse);
  });

  test('baris yatim tidak menyembunyikan tombol Bayar', () {
    final pending = provider.latestPendingPayment(_detail([_payment(status: 'PENDING')]));
    // null berarti layar menampilkan tombol "Bayar" lagi.
    expect(pending, isNull);
  });

  test('payment Midtrans tetap diprioritaskan untuk dilanjutkan', () {
    final pending = provider.latestPendingPayment(
      _detail([
        _payment(status: 'PENDING'),
        _payment(status: 'PENDING', midtransOrderId: 'BK-1-ABC'),
      ]),
    );
    expect(pending, isNotNull);
    expect(pending!.fromMidtrans, isTrue);
  });

  test('bukti yang menunggu verifikasi tidak memunculkan tombol Bayar', () {
    final pending = provider.latestPendingPayment(
      _detail([_payment(status: 'PENDING', proofUrl: 'https://x/bukti.png')]),
    );
    expect(pending, isNotNull);
    expect(pending!.hasProof, isTrue);
  });
}
