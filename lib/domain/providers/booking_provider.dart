import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:freezed_annotation/freezed_annotation.dart';
import '../../data/repositories/voucher_repository.dart';
import '../models/index.dart';

part 'booking_provider.freezed.dart';
part 'booking_provider.g.dart';

@freezed
abstract class BookingFlowState with _$BookingFlowState {
  const factory BookingFlowState({
    @Default(null) PlaceType? selectedPlaceType,
    @Default(null) String? selectedPlaceSize,
    @Default(null) Service? selectedService,
    @Default([]) List<Addon> selectedAddons,
    @Default(null) DateTime? selectedDate,
    @Default(null) TimeSlot? selectedTimeSlot,
    @Default(null) String? accessNotes,
    @Default(null) PaymentMethod? selectedPaymentMethod,
    @Default(null) String? promoCode,
    @Default(null) String? promoMessage,
    @Default(0) int pendingDiscount,
    @Default(false) bool isLoading,
    @Default(null) String? error,
    @Default(null) Address? selectedAddress,
  }) = _BookingFlowState;
}

@riverpod
class BookingFlowNotifier extends _$BookingFlowNotifier {
  @override
  BookingFlowState build() => const BookingFlowState();

  void selectPlaceType(PlaceType type) {
    state = state.copyWith(
      selectedPlaceType: type,
      selectedPlaceSize: type.options.isNotEmpty ? type.options.first : null,
    );
  }

  void selectPlaceSize(String size) {
    state = state.copyWith(selectedPlaceSize: size);
  }

  void selectService(Service service) {
    // Voucher bisa dibatasi untuk layanan tertentu — buang promo saat ganti
    // layanan agar diskon yang tampil tidak pernah salah hitung.
    state = state.copyWith(
      selectedService: service,
      promoCode: null,
      promoMessage: null,
      pendingDiscount: 0,
    );
  }

  /// Menyimpan alamat yang dipilih pada langkah pemilihan lokasi.
  void selectAddress(Address address) {
    state = state.copyWith(selectedAddress: address);
  }

  void toggleAddon(Addon addon) {
    final current = state.selectedAddons;
    if (current.contains(addon)) {
      state = state.copyWith(selectedAddons: current.where((a) => a.id != addon.id).toList());
    } else {
      state = state.copyWith(selectedAddons: [...current, addon]);
    }
  }

  void selectDate(DateTime date) {
    state = state.copyWith(selectedDate: date);
  }

  void selectTimeSlot(TimeSlot timeSlot) {
    state = state.copyWith(selectedTimeSlot: timeSlot);
  }

  void setAccessNotes(String notes) {
    state = state.copyWith(accessNotes: notes);
  }

  void selectPaymentMethod(PaymentMethod method) {
    state = state.copyWith(selectedPaymentMethod: method);
  }

  /// Kode promo yang sedang dipakai. Memvalidasi lewat [VoucherRepository]
  /// lalu menyimpan nominal diskonnya di state.
  void setPromoCode(String code) {
    final trimmed = code.trim().toUpperCase();
    if (trimmed.isEmpty) {
      clearPromo();
      return;
    }

    final result = ref
        .read(voucherRepositoryProvider)
        .checkCode(
          trimmed,
          subtotal: basePrice + addonsPrice,
          serviceId: state.selectedService?.id,
        );

    state = state.copyWith(
      promoCode: trimmed,
      promoMessage: result.message,
      pendingDiscount: result.isValid ? result.discount : 0,
    );
  }

  /// Menerapkan nominal diskon yang sudah dihitung di luar notifier
  /// (dipakai halaman voucher agar tidak perlu memvalidasi dua kali).
  void applyPromoDiscount(int discount, {String? code, String? message}) {
    state = state.copyWith(
      promoCode: code ?? state.promoCode,
      promoMessage: message,
      pendingDiscount: discount < 0 ? 0 : discount,
    );
  }

  void clearPromo() {
    state = state.copyWith(
      promoCode: null,
      promoMessage: null,
      pendingDiscount: 0,
    );
  }

  void reset() {
    state = const BookingFlowState();
  }

  int get subtotal {
    return basePrice + addonsPrice + platformFee;
  }

  int get totalPrice {
    final net = subtotal - discount;
    return net < 0 ? 0 : net;
  }

  int get basePrice {
    return state.selectedService?.basePrice ?? 0;
  }

  int get addonsPrice {
    return state.selectedAddons.fold<int>(0, (sum, a) => sum + a.price);
  }

  int get platformFee {
    return 0; // Free platform fee
  }

  /// Diskon tidak pernah melebihi subtotal (tanpa biaya platform).
  int get discount {
    final value = state.pendingDiscount;
    final maxDiscount = basePrice + addonsPrice;
    if (value <= 0) return 0;
    return value > maxDiscount ? maxDiscount : value;
  }

  bool get hasPromo => discount > 0;

  /// Semua langkah sebelum layar /checkout sudah lengkap.
  ///
  /// Metode pembayaran **tidak** termasuk: metode pembayaran dipilih di layar
  /// /checkout sendiri, sehingga memasukkannya di sini akan mengunci halaman
  /// tersebut (deadlock: gerbang butuh isian yang baru tersedia di dalam).
  bool get canOpenCheckout {
    return state.selectedPlaceType != null &&
           state.selectedPlaceSize != null &&
           state.selectedService != null &&
           state.selectedDate != null &&
           state.selectedTimeSlot != null;
  }

  /// Pesanan siap dibayar: langkah sebelumnya lengkap dan metode bayar dipilih.
  bool get isReadyToPay => canOpenCheckout && state.selectedPaymentMethod != null;

  DateTime? get selectedDateTime {
    if (state.selectedDate != null && state.selectedTimeSlot != null) {
      return DateTime(
        state.selectedDate!.year,
        state.selectedDate!.month,
        state.selectedDate!.day,
        state.selectedTimeSlot!.dateTime.hour,
        state.selectedTimeSlot!.dateTime.minute,
      );
    }
    return null;
  }

  void confirmBooking() {
    // In a real app, this would create the booking via API
    // For now, we just navigate to tracking - handled in UI
  }
}

@riverpod
class ActiveBookingNotifier extends _$ActiveBookingNotifier {
  @override
  Booking? build() => null;

  void setBooking(Booking booking) {
    state = booking;
  }

  void updateStatus(BookingStatus status) {
    if (state != null) {
      state = state!.copyWith(status: status);
    }
  }

  void updateCleanerEta(int etaMinutes) {
    if (state != null && state!.status is BookingCleanerOnWay) {
      state = state!.copyWith(status: BookingCleanerOnWay(etaMinutes: etaMinutes));
    }
  }

  void clear() {
    state = null;
  }
}