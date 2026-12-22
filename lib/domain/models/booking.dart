import 'package:freezed_annotation/freezed_annotation.dart';
import 'addon.dart';

part 'booking.freezed.dart';

@freezed
abstract class BookingStatus with _$BookingStatus {
  const factory BookingStatus.confirmed() = BookingConfirmed;
  const factory BookingStatus.cleanerOnWay({required int etaMinutes}) = BookingCleanerOnWay;
  const factory BookingStatus.inProgress({required String estimatedDuration}) = BookingInProgress;
  const factory BookingStatus.completed() = BookingCompleted;
}

@freezed
abstract class Cleaner with _$Cleaner {
  const Cleaner._();

  const factory Cleaner({
    required String id,
    required String name,
    required double rating,
    required int jobsCompleted,
    required String avatarUrl,
    required bool isOnline,

    /// Rata-rata bintang dari ulasan pengguna (0 bila belum ada ulasan).
    /// Berbeda dari [rating] yang merupakan skor internal kualitas cleaner.
    @Default(0) double averageRating,

    /// Jumlah ulasan yang sudah masuk untuk cleaner ini.
    @Default(0) int totalReviews,
  }) = _Cleaner;

  /// Bintang yang ditampilkan di UI: pakai [averageRating] bila sudah ada
  /// ulasan, jika belum fallback ke [rating].
  double get displayRating => averageRating > 0 ? averageRating : rating;

  /// Jumlah ulasan untuk label UI, fallback ke jumlah pekerjaan bila kosong.
  int get displayTotalReviews => totalReviews > 0 ? totalReviews : jobsCompleted;
}

@freezed
abstract class ChecklistItem with _$ChecklistItem {
  const factory ChecklistItem({
    required String id,
    required String name,
    required bool isCompleted,
  }) = _ChecklistItem;
}

@freezed
abstract class Booking with _$Booking {
  const factory Booking({
    required String id,
    required String serviceName,
    required String placeType,
    required String placeSize,
    required DateTime scheduledAt,
    required int totalPrice,
    required BookingStatus status,
    required Cleaner cleaner,
    required List<ChecklistItem> checklist,
    required List<Addon> addons,
  }) = _Booking;
}

@freezed
abstract class TimeSlot with _$TimeSlot {
  const factory TimeSlot({
    required String id,
    required DateTime dateTime,
    required bool isAvailable,
  }) = _TimeSlot;
}

extension TimeSlotX on TimeSlot {
  String get displayTime {
    final hour = dateTime.hour.toString().padLeft(2, '0');
    final minute = dateTime.minute.toString().padLeft(2, '0');
    return '$hour:$minute';
  }
}

@freezed
abstract class PaymentMethod with _$PaymentMethod {
  const factory PaymentMethod.ewallet({
    required String id,
    required String name,
    required String description,
    required String iconPath,
    required List<String> providers,
  }) = EWallet;

  const factory PaymentMethod.virtualAccount({
    required String id,
    required String name,
    required String description,
    required String iconPath,
    required List<String> banks,
  }) = VirtualAccount;

  const factory PaymentMethod.qris({
    required String id,
    required String name,
    required String description,
    required String iconPath,
  }) = Qris;
}

const List<PaymentMethod> kPaymentMethods = [
  PaymentMethod.ewallet(
    id: 'ewallet',
    name: 'Dompet Digital',
    description: 'GoPay, OVO, DANA',
    iconPath: 'assets/icons/ewallet.svg',
    providers: ['GoPay', 'OVO', 'DANA'],
  ),
  PaymentMethod.virtualAccount(
    id: 'virtual_account',
    name: 'Virtual Account',
    description: 'BCA, Mandiri, BNI',
    iconPath: 'assets/icons/virtual_account.svg',
    banks: ['BCA', 'Mandiri', 'BNI'],
  ),
  PaymentMethod.qris(
    id: 'qris',
    name: 'QRIS',
    description: 'Pindai untuk bayar',
    iconPath: 'assets/icons/qris.svg',
  ),
];

@freezed
abstract class ChatMessage with _$ChatMessage {
  const factory ChatMessage({
    required String id,
    required String senderId,
    required String senderName,
    required String text,
    required DateTime timestamp,
    required bool isFromMe,
  }) = _ChatMessage;
}

final List<TimeSlot> kTimeSlots = [
  TimeSlot(id: 'slot_1', dateTime: DateTime(2024, 5, 17, 8, 0), isAvailable: true),
  TimeSlot(id: 'slot_2', dateTime: DateTime(2024, 5, 17, 10, 0), isAvailable: true),
  TimeSlot(id: 'slot_3', dateTime: DateTime(2024, 5, 17, 13, 0), isAvailable: true),
  TimeSlot(id: 'slot_4', dateTime: DateTime(2024, 5, 17, 16, 30), isAvailable: true),
  TimeSlot(id: 'slot_5', dateTime: DateTime(2024, 5, 18, 8, 0), isAvailable: true),
  TimeSlot(id: 'slot_6', dateTime: DateTime(2024, 5, 18, 10, 0), isAvailable: true),
  TimeSlot(id: 'slot_7', dateTime: DateTime(2024, 5, 18, 13, 0), isAvailable: true),
  TimeSlot(id: 'slot_8', dateTime: DateTime(2024, 5, 18, 16, 30), isAvailable: true),
  TimeSlot(id: 'slot_9', dateTime: DateTime(2024, 5, 19, 8, 0), isAvailable: true),
  TimeSlot(id: 'slot_10', dateTime: DateTime(2024, 5, 19, 10, 0), isAvailable: true),
  TimeSlot(id: 'slot_11', dateTime: DateTime(2024, 5, 19, 13, 0), isAvailable: true),
  TimeSlot(id: 'slot_12', dateTime: DateTime(2024, 5, 19, 16, 30), isAvailable: true),
  TimeSlot(id: 'slot_13', dateTime: DateTime(2024, 5, 20, 8, 0), isAvailable: true),
  TimeSlot(id: 'slot_14', dateTime: DateTime(2024, 5, 20, 10, 0), isAvailable: true),
  TimeSlot(id: 'slot_15', dateTime: DateTime(2024, 5, 20, 13, 0), isAvailable: true),
  TimeSlot(id: 'slot_16', dateTime: DateTime(2024, 5, 20, 16, 30), isAvailable: true),
];