import 'api_exception.dart';

/// Penentu apakah kegagalan sebuah panggilan API dianggap "jaringan", yaitu
/// kondisi offline yang boleh dilayani dari cache Isar.
///
/// Selain [ApiException.isNetworkError] (dio tidak mendapat respons), backend
/// tiruan (`dummy`) dan kegagalan yang tidak bisa dihubungi juga dianggap
/// offline supaya aplikasi tetap berjalan tanpa server.
abstract final class OfflineDetector {
  /// Path/URL backend tiruan yang dipakai sebagai placeholder proyek.
  static const List<String> _placeholderHosts = <String>['example.com'];

  /// Kegagalan yang layak ditukar dengan data cache.
  static bool isOffline(Object error) {
    if (error is ApiException) {
      if (error.isNetworkError) return true;
      final statusCode = error.statusCode ?? 0;
      // 502/503/504: server tidak tersedia.
      if (statusCode >= 502 && statusCode <= 504) return true;
      return error.code == ApiErrorCode.unknown;
    }
    // Kesalahan waktu proses jaringan (mis. `SocketException` terbungkus).
    final name = error.runtimeType.toString();
    return name.contains('Socket') ||
        name.contains('Timeout') ||
        name.contains('Handshake');
  }

  /// `true` bila [url] menunjuk backend tiruan sehingga hasil API tidak berarti.
  static bool isPlaceholder(String url) =>
      _placeholderHosts.any(url.contains);
}

/// Hasil operasi baca repository beserta asal datanya.
///
/// [fromCache] bernilai `true` ketika hasil diambil dari Isar karena server
/// tidak bisa dihubungi — UI bisa memakainya untuk menampilkan penanda
/// "mode offline" tanpa mengubah model domain.
class ApiResult<T> {
  const ApiResult({
    required this.data,
    this.fromCache = false,
    this.syncedAt,
    this.isStale = false,
  });

  /// Data hasil operasi.
  final T data;

  /// `true` bila data berasal dari cache lokal.
  final bool fromCache;

  /// Kapan data ini terakhir diperbarui dari server.
  final DateTime? syncedAt;

  /// `true` bila datanya sudah melewati batas umurnya (cache kedaluwarsa).
  final bool isStale;

  ApiResult<T> copyWith({
    T? data,
    bool? fromCache,
    DateTime? syncedAt,
    bool? isStale,
  }) {
    return ApiResult<T>(
      data: data ?? this.data,
      fromCache: fromCache ?? this.fromCache,
      syncedAt: syncedAt ?? this.syncedAt,
      isStale: isStale ?? this.isStale,
    );
  }

  @override
  String toString() =>
      'ApiResult(fromCache: $fromCache, isStale: $isStale, syncedAt: $syncedAt)';
}

/// Batas umur cache per entitas.
abstract final class CacheTtl {
  /// Daftar layanan dan add-on jarang berubah.
  static const Duration catalogue = Duration(hours: 6);

  /// Slot waktu cepat berubah karena bisa dipesan orang lain.
  static const Duration timeSlots = Duration(minutes: 15);

  /// Profil pengguna.
  static const Duration profile = Duration(hours: 12);
}
