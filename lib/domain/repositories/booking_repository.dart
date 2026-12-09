import '../models/index.dart';

/// Kontrak data booking dengan dukungan offline.
///
/// Booking yang dibuat saat offline disimpan sebagai draf lokal lalu dikirim
/// oleh `SyncService` ketika jaringan tersedia. Implementasi bertanggung jawab
/// menyembunyikan detail sinkronisasi dari UI.
abstract interface class BookingRepository {
  /// Daftar booking pengguna, terbaru lebih dulu.
  ///
  /// Saat offline, hasil diambil dari cache Isar (termasuk draf yang belum
  /// tersinkron) sehingga layar riwayat tetap terisi.
  Future<List<Booking>> fetchBookings({bool forceRefresh = false});

  /// Booking berjalan (belum selesai), dipakai layar pelacakan.
  Future<Booking?> fetchActiveBooking();

  /// Satu booking berdasarkan id.
  Future<Booking?> findById(String bookingId);

  /// Membuat booking.
  ///
  /// Draf selalu disimpan ke Isar lebih dulu. Bila server dapat dihubungi,
  /// draf langsung dikirim dan status sinkronnya diperbarui; bila tidak, draf
  /// tetap menunggu di antrean `SyncService` dan dikembalikan dengan status
  /// `confirmed` lokal agar alur UI tidak terputus.
  Future<Booking> createBooking({
    required Service service,
    required PlaceType placeType,
    required String placeSize,
    required DateTime scheduledAt,
    required List<Addon> addons,
    required PaymentMethod paymentMethod,
    required Address? address,
    String? accessNotes,
    int discount = 0,
  });

  /// Menyimpan perubahan status booking (dipakai layar pelacakan).
  Future<void> updateStatus(String bookingId, BookingStatus status);
}
