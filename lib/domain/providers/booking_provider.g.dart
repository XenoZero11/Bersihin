// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'booking_provider.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning
/// Provider alur pemesanan.
///
/// **keepAlive wajib**: renderer Riverpod 4 membuat provider `@riverpod`
/// auto-dispose secara default. Tanpa ini, state alur (tipe tempat, layanan,
/// jadwal, metode bayar) dibuang begitu tidak ada layar yang mendengarkannya,
/// sehingga langkah berikutnya mewarisi state kosong.

@ProviderFor(BookingFlowNotifier)
final bookingFlowProvider = BookingFlowNotifierProvider._();

/// Provider alur pemesanan.
///
/// **keepAlive wajib**: renderer Riverpod 4 membuat provider `@riverpod`
/// auto-dispose secara default. Tanpa ini, state alur (tipe tempat, layanan,
/// jadwal, metode bayar) dibuang begitu tidak ada layar yang mendengarkannya,
/// sehingga langkah berikutnya mewarisi state kosong.
final class BookingFlowNotifierProvider
    extends $NotifierProvider<BookingFlowNotifier, BookingFlowState> {
  /// Provider alur pemesanan.
  ///
  /// **keepAlive wajib**: renderer Riverpod 4 membuat provider `@riverpod`
  /// auto-dispose secara default. Tanpa ini, state alur (tipe tempat, layanan,
  /// jadwal, metode bayar) dibuang begitu tidak ada layar yang mendengarkannya,
  /// sehingga langkah berikutnya mewarisi state kosong.
  BookingFlowNotifierProvider._()
      : super(
          from: null,
          argument: null,
          retry: null,
          name: r'bookingFlowProvider',
          isAutoDispose: false,
          dependencies: null,
          $allTransitiveDependencies: null,
        );

  @override
  String debugGetCreateSourceHash() => _$bookingFlowNotifierHash();

  @$internal
  @override
  BookingFlowNotifier create() => BookingFlowNotifier();

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(BookingFlowState value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<BookingFlowState>(value),
    );
  }
}

String _$bookingFlowNotifierHash() =>
    r'27730886d0adbf763098529cccda62220100fa00';

/// Provider alur pemesanan.
///
/// **keepAlive wajib**: renderer Riverpod 4 membuat provider `@riverpod`
/// auto-dispose secara default. Tanpa ini, state alur (tipe tempat, layanan,
/// jadwal, metode bayar) dibuang begitu tidak ada layar yang mendengarkannya,
/// sehingga langkah berikutnya mewarisi state kosong.

abstract class _$BookingFlowNotifier extends $Notifier<BookingFlowState> {
  BookingFlowState build();
  @$mustCallSuper
  @override
  WhenComplete runBuild() {
    final ref = this.ref as $Ref<BookingFlowState, BookingFlowState>;
    final element = ref.element as $ClassProviderElement<
        AnyNotifier<BookingFlowState, BookingFlowState>,
        BookingFlowState,
        Object?,
        Object?>;
    return element.handleCreate(ref, build);
  }
}

/// Booking yang sedang berjalan.
///
/// **keepAlive wajib**: sama seperti [BookingFlowNotifier], booking aktif harus
/// bertahan saat pengguna berpindah layar (track -> bookings -> rating).

@ProviderFor(ActiveBookingNotifier)
final activeBookingProvider = ActiveBookingNotifierProvider._();

/// Booking yang sedang berjalan.
///
/// **keepAlive wajib**: sama seperti [BookingFlowNotifier], booking aktif harus
/// bertahan saat pengguna berpindah layar (track -> bookings -> rating).
final class ActiveBookingNotifierProvider
    extends $NotifierProvider<ActiveBookingNotifier, Booking?> {
  /// Booking yang sedang berjalan.
  ///
  /// **keepAlive wajib**: sama seperti [BookingFlowNotifier], booking aktif harus
  /// bertahan saat pengguna berpindah layar (track -> bookings -> rating).
  ActiveBookingNotifierProvider._()
      : super(
          from: null,
          argument: null,
          retry: null,
          name: r'activeBookingProvider',
          isAutoDispose: false,
          dependencies: null,
          $allTransitiveDependencies: null,
        );

  @override
  String debugGetCreateSourceHash() => _$activeBookingNotifierHash();

  @$internal
  @override
  ActiveBookingNotifier create() => ActiveBookingNotifier();

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(Booking? value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<Booking?>(value),
    );
  }
}

String _$activeBookingNotifierHash() =>
    r'e2083764712c75b68f22f1cd5a35b61c6e5fed7b';

/// Booking yang sedang berjalan.
///
/// **keepAlive wajib**: sama seperti [BookingFlowNotifier], booking aktif harus
/// bertahan saat pengguna berpindah layar (track -> bookings -> rating).

abstract class _$ActiveBookingNotifier extends $Notifier<Booking?> {
  Booking? build();
  @$mustCallSuper
  @override
  WhenComplete runBuild() {
    final ref = this.ref as $Ref<Booking?, Booking?>;
    final element = ref.element as $ClassProviderElement<
        AnyNotifier<Booking?, Booking?>, Booking?, Object?, Object?>;
    return element.handleCreate(ref, build);
  }
}
