// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'booking_provider.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning

@ProviderFor(BookingFlowNotifier)
final bookingFlowProvider = BookingFlowNotifierProvider._();

final class BookingFlowNotifierProvider
    extends $NotifierProvider<BookingFlowNotifier, BookingFlowState> {
  BookingFlowNotifierProvider._()
      : super(
          from: null,
          argument: null,
          retry: null,
          name: r'bookingFlowProvider',
          isAutoDispose: true,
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
    r'b05b67207150f4c69b77a2289961905911253c34';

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

@ProviderFor(ActiveBookingNotifier)
final activeBookingProvider = ActiveBookingNotifierProvider._();

final class ActiveBookingNotifierProvider
    extends $NotifierProvider<ActiveBookingNotifier, Booking?> {
  ActiveBookingNotifierProvider._()
      : super(
          from: null,
          argument: null,
          retry: null,
          name: r'activeBookingProvider',
          isAutoDispose: true,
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
    r'9bb31b9723d01deeccc51b20b07a9b0c4a5577f6';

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
