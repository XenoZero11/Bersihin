/// Model penilaian (rating) untuk cleaner setelah booking selesai.
library;

/// Rating satu booking.
class Rating {
  const Rating({
    required this.bookingId,
    required this.cleanerId,
    required this.stars,
    this.cleanerName = '',
    this.comment = '',
    required this.createdAt,
    this.tags = const [],
  });

  final String bookingId;
  final String cleanerId;
  final String cleanerName;

  /// 1 sampai 5 bintang.
  final int stars;

  final String comment;
  final DateTime createdAt;

  /// Label cepat yang dipilih pengguna, mis. "Tepat waktu", "Ramah".
  final List<String> tags;

  bool get isValid => stars >= 1 && stars <= 5 && bookingId.isNotEmpty;

  /// Deskripsi teks untuk bintang (bahasa Indonesia).
  String get starsLabel {
    switch (stars) {
      case 1:
        return 'Sangat buruk';
      case 2:
        return 'Kurang';
      case 3:
        return 'Cukup';
      case 4:
        return 'Bagus';
      case 5:
        return 'Sangat bagus';
      default:
        return 'Belum dinilai';
    }
  }

  String get formattedDate {
    const months = [
      'Jan',
      'Feb',
      'Mar',
      'Apr',
      'Mei',
      'Jun',
      'Jul',
      'Agu',
      'Sep',
      'Okt',
      'Nov',
      'Des',
    ];
    return '${createdAt.day} ${months[createdAt.month - 1]} ${createdAt.year}';
  }

  Rating copyWith({
    String? bookingId,
    String? cleanerId,
    String? cleanerName,
    int? stars,
    String? comment,
    DateTime? createdAt,
    List<String>? tags,
  }) {
    return Rating(
      bookingId: bookingId ?? this.bookingId,
      cleanerId: cleanerId ?? this.cleanerId,
      cleanerName: cleanerName ?? this.cleanerName,
      stars: stars ?? this.stars,
      comment: comment ?? this.comment,
      createdAt: createdAt ?? this.createdAt,
      tags: tags ?? this.tags,
    );
  }

  Map<String, dynamic> toJson() => {
        'bookingId': bookingId,
        'cleanerId': cleanerId,
        'cleanerName': cleanerName,
        'stars': stars,
        'comment': comment,
        'createdAt': createdAt.toIso8601String(),
        'tags': tags,
      };

  factory Rating.fromJson(Map<String, dynamic> json) {
    return Rating(
      bookingId: json['bookingId'] as String? ?? '',
      cleanerId: json['cleanerId'] as String? ?? '',
      cleanerName: json['cleanerName'] as String? ?? '',
      stars: (json['stars'] as num?)?.toInt() ?? 0,
      comment: json['comment'] as String? ?? '',
      createdAt: DateTime.tryParse(json['createdAt'] as String? ?? '') ??
          DateTime.now(),
      tags: (json['tags'] as List<dynamic>? ?? const [])
          .map((item) => item.toString())
          .toList(),
    );
  }

  @override
  String toString() => 'Rating($bookingId, $stars★)';

  @override
  bool operator ==(Object other) =>
      other is Rating &&
      other.bookingId == bookingId &&
      other.cleanerId == cleanerId &&
      other.stars == stars &&
      other.comment == comment &&
      other.tags.length == tags.length;

  @override
  int get hashCode =>
      Object.hash(bookingId, cleanerId, stars, comment, tags.length);
}

/// Ringkasan rating seorang cleaner.
class CleanerRatingSummary {
  const CleanerRatingSummary({
    required this.cleanerId,
    required this.averageRating,
    required this.totalReviews,
    this.distribution = const {},
    this.recent = const [],
  });

  const CleanerRatingSummary.empty(this.cleanerId)
      : averageRating = 0,
        totalReviews = 0,
        distribution = const {},
        recent = const [];

  final String cleanerId;
  final double averageRating;
  final int totalReviews;

  /// Jumlah review per bintang: {5: 12, 4: 3, ...}
  final Map<int, int> distribution;

  final List<Rating> recent;

  /// Persentase batang distribusi untuk satu nilai bintang (0..1).
  double ratioFor(int stars) {
    if (totalReviews == 0) return 0;
    return (distribution[stars] ?? 0) / totalReviews;
  }

  @override
  String toString() =>
      'CleanerRatingSummary($cleanerId, ${averageRating.toStringAsFixed(1)}, '
      '$totalReviews reviews)';
}

/// Tag cepat yang bisa dipilih saat memberi rating.
const List<String> kRatingTags = [
  'Tepat waktu',
  'Ramah',
  'Bersih & rapi',
  'Cepat',
  'Peralatan lengkap',
  'Komunikatif',
];

/// Rating contoh (dipakai sebagai fallback saat backend belum tersedia).
final List<Rating> kSeedRatings = [
  Rating(
    bookingId: 'demo-booking-1',
    cleanerId: 'cleaner_1',
    cleanerName: 'Siti Rahayu',
    stars: 5,
    comment: 'Kamar mandi jadi kinclong, ramah dan tepat waktu.',
    createdAt: DateTime(2026, 11, 20),
    tags: const ['Tepat waktu', 'Ramah', 'Bersih & rapi'],
  ),
  Rating(
    bookingId: 'demo-booking-2',
    cleanerId: 'cleaner_2',
    cleanerName: 'Dewi Lestari',
    stars: 4,
    comment: 'Hasil bagus, cuma agak telat 10 menit.',
    createdAt: DateTime(2026, 11, 5),
    tags: const ['Bersih & rapi'],
  ),
];
