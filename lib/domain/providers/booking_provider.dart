import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:freezed_annotation/freezed_annotation.dart';
import '../../core/utils/currency.dart';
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

/// Provider alur pemesanan.
///
/// **keepAlive wajib**: renderer Riverpod 4 membuat provider `@riverpod`
/// auto-dispose secara default. Tanpa ini, state alur (tipe tempat, layanan,
/// jadwal, metode bayar) dibuang begitu tidak ada layar yang mendengarkannya,
/// sehingga langkah berikutnya mewarisi state kosong.
@Riverpod(keepAlive: true)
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
    // Promo tetap dipakai; diskonnya dihitung ulang untuk layanan baru agar
    // nominal yang tampil selalu sesuai.
    state = state.copyWith(selectedService: service);
    _refreshPromoDiscount();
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
    // Add-on mengubah subtotal, jadi diskon promo ikut dihitung ulang.
    _refreshPromoDiscount();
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

  /// Kode promo yang sedang dipakai.
  ///
  /// Validasi memakai daftar promo lokal ([kPromos]) sehingga bisa berjalan
  /// sinkron tanpa menunggu jaringan. Setiap kegagalan tetap menyimpan pesan
  /// berbahasa Indonesia di [BookingFlowState.promoMessage].
  void setPromoCode(String code) {
    final normalized = code.trim().toUpperCase();
    if (normalized.isEmpty) {
      clearPromo();
      return;
    }

    final promo = _findPromo(normalized);
    if (promo == null) {
      state = state.copyWith(
        promoCode: normalized,
        promoMessage: 'Kode promo "$normalized" tidak ditemukan.',
        pendingDiscount: 0,
      );
      return;
    }

    void reject(String message) {
      state = state.copyWith(
        promoCode: normalized,
        promoMessage: message,
        pendingDiscount: 0,
      );
    }

    if (!promo.isActive) {
      reject('Promo "${promo.title}" sudah tidak aktif.');
      return;
    }
    if (promo.expiryDate != null && DateTime.now().isAfter(promo.expiryDate!)) {
      reject('Promo "${promo.title}" sudah kedaluwarsa.');
      return;
    }
    if (promo.applicableServiceId != null &&
        promo.applicableServiceId != state.selectedService?.id) {
      reject('Promo "${promo.title}" tidak berlaku untuk layanan ini.');
      return;
    }

    final subtotal = basePrice + addonsPrice;
    if (subtotal <= 0) {
      reject('Pilih layanan terlebih dahulu sebelum memakai promo.');
      return;
    }
    if (subtotal < promo.minOrder) {
      final gap = promo.minOrder - subtotal;
      reject('Minimal transaksi ${formatCurrency(promo.minOrder)}. '
          'Tambah ${formatCurrency(gap)} lagi untuk memakai promo ini.');
      return;
    }

    final discount = calculatePromoDiscount(
      promo,
      subtotal,
      serviceId: state.selectedService?.id,
    );
    if (discount <= 0) {
      reject('Promo "${promo.title}" tidak dapat dipakai untuk pesanan ini.');
      return;
    }

    state = state.copyWith(
      promoCode: promo.id,
      promoMessage: 'Promo "${promo.title}" berhasil dipakai. '
          'Kamu hemat ${formatCurrency(discount)}.',
      pendingDiscount: discount,
    );
  }

  /// Promo berdasarkan id (kode), tanpa memedulikan huruf besar/kecil.
  Promo? _findPromo(String code) {
    final normalized = code.trim().toUpperCase();
    for (final promo in kPromos) {
      if (promo.id.toUpperCase() == normalized) return promo;
    }
    return null;
  }

  /// Menerapkan nominal diskon yang sudah dihitung di luar notifier
  /// (dipakai layar promo agar tidak perlu memvalidasi dua kali).
  void applyPromoDiscount(int discount, {String? code, String? message}) {
    state = state.copyWith(
      promoCode: code ?? state.promoCode,
      promoMessage: message,
      pendingDiscount: discount < 0 ? 0 : discount,
    );
  }

  /// Hitung ulang diskon promo yang sedang dipakai setelah subtotal atau
  /// layanan berubah. Promo yang jadi tidak memenuhi syarat otomatis dilepas
  /// agar nominal diskon tidak pernah salah hitung.
  void _refreshPromoDiscount() {
    final code = state.promoCode;
    if (code == null) return;

    final promo = _findPromo(code);
    if (promo == null) {
      clearPromo();
      return;
    }

    final discount = calculatePromoDiscount(
      promo,
      basePrice + addonsPrice,
      serviceId: state.selectedService?.id,
    );

    if (discount <= 0) {
      clearPromo();
      return;
    }

    state = state.copyWith(pendingDiscount: discount);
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
    final service = state.selectedService;
    final placeType = state.selectedPlaceType;
    final placeSize = state.selectedPlaceSize;
    if (service == null || placeType == null || placeSize == null) return;

    // Idempoten: selama masih ada pesanan berjalan, konfirmasi ulang tidak
    // membuat pesanan kedua (mencegah pembayaran ganda membuat booking ganda).
    final existing = ref.read(activeBookingProvider);
    if (existing != null && existing.status is! BookingCompleted) return;

    final now = DateTime.now();
    final booking = Booking(
      id: 'BR-${_two(now.year % 100)}${_two(now.month)}${_two(now.day)}-'
          '${_two(now.hour)}${_two(now.minute)}${_two(now.second)}',
      serviceName: service.name,
      placeType: placeType.displayName,
      placeSize: placeSize,
      scheduledAt: selectedDateTime ?? now,
      totalPrice: totalPrice,
      status: const BookingStatus.cleanerOnWay(etaMinutes: 18),
      cleaner: const Cleaner(
        id: 'cleaner_1',
        name: 'Nadia A.',
        rating: 4.9,
        jobsCompleted: 428,
        avatarUrl: 'https://i.pravatar.cc/150?u=cleaner_1',
        isOnline: true,
      ),
      checklist: _checklistFor(placeSize),
      addons: state.selectedAddons,
    );

    ref.read(activeBookingProvider.notifier).setBooking(booking);
  }

  String _two(int value) => value.toString().padLeft(2, '0');

  /// Checklist standar per jenis tempat. Jumlah kamar dibaca dari
  /// [placeSize] ("3 rooms" -> 3 kamar), default satu kamar.
  List<ChecklistItem> _checklistFor(String placeSize) {
    final match = RegExp(r'\d+').firstMatch(placeSize);
    final rooms = int.tryParse(match?.group(0) ?? '') ?? 1;
    final names = <String>[
      'Living room',
      for (var i = 1; i <= (rooms < 1 ? 1 : rooms); i++) 'Bedroom $i',
      'Bathroom',
      'Kitchen',
    ];
    return [
      for (var i = 0; i < names.length; i++)
        ChecklistItem(id: 'check_${i + 1}', name: names[i], isCompleted: false),
    ];
  }
}

/// Booking yang sedang berjalan.
///
/// **keepAlive wajib**: sama seperti [BookingFlowNotifier], booking aktif harus
/// bertahan saat pengguna berpindah layar (track -> bookings -> rating).
@Riverpod(keepAlive: true)
class ActiveBookingNotifier extends _$ActiveBookingNotifier {
  @override
  Booking? build() => null;

  Booking? get current => state;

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

  /// Memajukan status pesanan satu tahap:
  /// confirmed -> cleanerOnWay -> inProgress -> completed.
  ///
  /// Status `completed` bersifat final: pemanggilan berikutnya tidak mengubah
  /// apa pun, sehingga timer di layar track aman terus berjalan.
  Booking? advanceStatus() {
    final current = state;
    if (current == null) return null;

    final BookingStatus next = switch (current.status) {
      BookingConfirmed() => const BookingStatus.cleanerOnWay(etaMinutes: 18),
      BookingCleanerOnWay() =>
        const BookingStatus.inProgress(estimatedDuration: '2 jam'),
      BookingInProgress() => const BookingStatus.completed(),
      BookingCompleted() => current.status,
      _ => current.status,
    };

    final checklist = switch (next) {
      BookingCompleted() => [
          for (final item in current.checklist)
            item.copyWith(isCompleted: true),
        ],
      BookingInProgress() => [
          for (var i = 0; i < current.checklist.length; i++)
            current.checklist[i].copyWith(isCompleted: i == 0),
        ],
      _ => current.checklist,
    };

    state = current.copyWith(status: next, checklist: checklist);
    return state;
  }

  void clear() {
    state = null;
  }
}