import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../domain/models/rating.dart';

/// Penyimpanan rating & ulasan cleaner.
///
/// Data masih in-memory (di-seed dari [kSeedRatings]) karena endpoint review
/// belum tersedia. Ketika backend siap, hanya [_load] dan [submit] yang perlu
/// diganti dengan panggilan HTTP.
class RatingRepository {
  RatingRepository() {
    _ratings.addAll(kSeedRatings);
  }

  final List<Rating> _ratings = [];

  /// Semua rating milik [cleanerId], terbaru lebih dulu.
  Future<List<Rating>> fetchForCleaner(String cleanerId) async {
    final result = _ratings.where((r) => r.cleanerId == cleanerId).toList()
      ..sort((a, b) => b.createdAt.compareTo(a.createdAt));
    return result;
  }

  /// Ringkasan rata-rata bintang + distribusi untuk satu cleaner.
  Future<CleanerRatingSummary> fetchSummary(String cleanerId) async {
    final ratings = await fetchForCleaner(cleanerId);
    if (ratings.isEmpty) return CleanerRatingSummary.empty(cleanerId);

    final distribution = <int, int>{};
    var total = 0;
    for (final rating in ratings) {
      total += rating.stars;
      distribution.update(rating.stars, (value) => value + 1, ifAbsent: () => 1);
    }

    return CleanerRatingSummary(
      cleanerId: cleanerId,
      averageRating: total / ratings.length,
      totalReviews: ratings.length,
      distribution: distribution,
      recent: ratings.take(5).toList(),
    );
  }

  /// Rata-rata bintang saja (0 bila belum ada ulasan).
  Future<double> fetchAverage(String cleanerId) async {
    final summary = await fetchSummary(cleanerId);
    return summary.averageRating;
  }

  /// Menyimpan rating baru. Mengembalikan `false` bila input tidak valid atau
  /// booking tersebut sudah pernah dinilai.
  Future<bool> submit(Rating rating) async {
    if (!rating.isValid) return false;
    final alreadyRated = _ratings.any((r) => r.bookingId == rating.bookingId);
    if (alreadyRated) return false;

    _ratings.add(rating);
    return true;
  }

  /// Apakah booking [bookingId] sudah memiliki rating.
  Future<bool> hasRated(String bookingId) async {
    return _ratings.any((r) => r.bookingId == bookingId);
  }
}

final ratingRepositoryProvider = Provider<RatingRepository>((ref) {
  final repository = RatingRepository();
  ref.onDispose(() {});
  return repository;
});

/// Ringkasan rating per cleaner, dipakai halaman detail & kartu cleaner.
final cleanerRatingSummaryProvider =
    FutureProvider.autoDispose.family<CleanerRatingSummary, String>((ref, cleanerId) {
  return ref.watch(ratingRepositoryProvider).fetchSummary(cleanerId);
});
