// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'booking_provider.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$BookingFlowState {
  PlaceType? get selectedPlaceType;
  String? get selectedPlaceSize;
  Service? get selectedService;
  List<Addon> get selectedAddons;
  DateTime? get selectedDate;
  TimeSlot? get selectedTimeSlot;
  String? get accessNotes;
  PaymentMethod? get selectedPaymentMethod;
  String? get promoCode;
  String? get promoMessage;
  int get pendingDiscount;
  bool get isLoading;
  String? get error;
  Address? get selectedAddress;

  /// Create a copy of BookingFlowState
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  @pragma('vm:prefer-inline')
  $BookingFlowStateCopyWith<BookingFlowState> get copyWith =>
      _$BookingFlowStateCopyWithImpl<BookingFlowState>(
          this as BookingFlowState, _$identity);

  @override
  bool operator ==(Object other) {
    final _this = this as BookingFlowState;
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is BookingFlowState &&
            (identical(other.selectedPlaceType, _this.selectedPlaceType) ||
                other.selectedPlaceType == _this.selectedPlaceType) &&
            (identical(other.selectedPlaceSize, _this.selectedPlaceSize) ||
                other.selectedPlaceSize == _this.selectedPlaceSize) &&
            (identical(other.selectedService, _this.selectedService) ||
                other.selectedService == _this.selectedService) &&
            const DeepCollectionEquality()
                .equals(other.selectedAddons, _this.selectedAddons) &&
            (identical(other.selectedDate, _this.selectedDate) ||
                other.selectedDate == _this.selectedDate) &&
            (identical(other.selectedTimeSlot, _this.selectedTimeSlot) ||
                other.selectedTimeSlot == _this.selectedTimeSlot) &&
            (identical(other.accessNotes, _this.accessNotes) ||
                other.accessNotes == _this.accessNotes) &&
            (identical(
                    other.selectedPaymentMethod, _this.selectedPaymentMethod) ||
                other.selectedPaymentMethod == _this.selectedPaymentMethod) &&
            (identical(other.promoCode, _this.promoCode) ||
                other.promoCode == _this.promoCode) &&
            (identical(other.promoMessage, _this.promoMessage) ||
                other.promoMessage == _this.promoMessage) &&
            (identical(other.pendingDiscount, _this.pendingDiscount) ||
                other.pendingDiscount == _this.pendingDiscount) &&
            (identical(other.isLoading, _this.isLoading) ||
                other.isLoading == _this.isLoading) &&
            (identical(other.error, _this.error) ||
                other.error == _this.error) &&
            (identical(other.selectedAddress, _this.selectedAddress) ||
                other.selectedAddress == _this.selectedAddress));
  }

  @override
  int get hashCode {
    final _this = this as BookingFlowState;
    return Object.hash(
        runtimeType,
        _this.selectedPlaceType,
        _this.selectedPlaceSize,
        _this.selectedService,
        const DeepCollectionEquality().hash(_this.selectedAddons),
        _this.selectedDate,
        _this.selectedTimeSlot,
        _this.accessNotes,
        _this.selectedPaymentMethod,
        _this.promoCode,
        _this.promoMessage,
        _this.pendingDiscount,
        _this.isLoading,
        _this.error,
        _this.selectedAddress);
  }

  @override
  String toString() {
    final _this = this as BookingFlowState;
    return 'BookingFlowState(selectedPlaceType: ${_this.selectedPlaceType}, selectedPlaceSize: ${_this.selectedPlaceSize}, selectedService: ${_this.selectedService}, selectedAddons: ${_this.selectedAddons}, selectedDate: ${_this.selectedDate}, selectedTimeSlot: ${_this.selectedTimeSlot}, accessNotes: ${_this.accessNotes}, selectedPaymentMethod: ${_this.selectedPaymentMethod}, promoCode: ${_this.promoCode}, promoMessage: ${_this.promoMessage}, pendingDiscount: ${_this.pendingDiscount}, isLoading: ${_this.isLoading}, error: ${_this.error}, selectedAddress: ${_this.selectedAddress})';
  }
}

/// @nodoc
abstract mixin class $BookingFlowStateCopyWith<$Res> {
  factory $BookingFlowStateCopyWith(
          BookingFlowState value, $Res Function(BookingFlowState) _then) =
      _$BookingFlowStateCopyWithImpl;
  @useResult
  $Res call(
      {PlaceType? selectedPlaceType,
      String? selectedPlaceSize,
      Service? selectedService,
      List<Addon> selectedAddons,
      DateTime? selectedDate,
      TimeSlot? selectedTimeSlot,
      String? accessNotes,
      PaymentMethod? selectedPaymentMethod,
      String? promoCode,
      String? promoMessage,
      int pendingDiscount,
      bool isLoading,
      String? error,
      Address? selectedAddress});

  $PlaceTypeCopyWith<$Res>? get selectedPlaceType;
  $ServiceCopyWith<$Res>? get selectedService;
  $TimeSlotCopyWith<$Res>? get selectedTimeSlot;
  $PaymentMethodCopyWith<$Res>? get selectedPaymentMethod;
}

/// @nodoc
class _$BookingFlowStateCopyWithImpl<$Res>
    implements $BookingFlowStateCopyWith<$Res> {
  _$BookingFlowStateCopyWithImpl(this._self, this._then);

  final BookingFlowState _self;
  final $Res Function(BookingFlowState) _then;

  /// Create a copy of BookingFlowState
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? selectedPlaceType = freezed,
    Object? selectedPlaceSize = freezed,
    Object? selectedService = freezed,
    Object? selectedAddons = null,
    Object? selectedDate = freezed,
    Object? selectedTimeSlot = freezed,
    Object? accessNotes = freezed,
    Object? selectedPaymentMethod = freezed,
    Object? promoCode = freezed,
    Object? promoMessage = freezed,
    Object? pendingDiscount = null,
    Object? isLoading = null,
    Object? error = freezed,
    Object? selectedAddress = freezed,
  }) {
    return _then(BookingFlowState(
      selectedPlaceType: freezed == selectedPlaceType
          ? _self.selectedPlaceType
          : selectedPlaceType // ignore: cast_nullable_to_non_nullable
              as PlaceType?,
      selectedPlaceSize: freezed == selectedPlaceSize
          ? _self.selectedPlaceSize
          : selectedPlaceSize // ignore: cast_nullable_to_non_nullable
              as String?,
      selectedService: freezed == selectedService
          ? _self.selectedService
          : selectedService // ignore: cast_nullable_to_non_nullable
              as Service?,
      selectedAddons: null == selectedAddons
          ? _self.selectedAddons
          : selectedAddons // ignore: cast_nullable_to_non_nullable
              as List<Addon>,
      selectedDate: freezed == selectedDate
          ? _self.selectedDate
          : selectedDate // ignore: cast_nullable_to_non_nullable
              as DateTime?,
      selectedTimeSlot: freezed == selectedTimeSlot
          ? _self.selectedTimeSlot
          : selectedTimeSlot // ignore: cast_nullable_to_non_nullable
              as TimeSlot?,
      accessNotes: freezed == accessNotes
          ? _self.accessNotes
          : accessNotes // ignore: cast_nullable_to_non_nullable
              as String?,
      selectedPaymentMethod: freezed == selectedPaymentMethod
          ? _self.selectedPaymentMethod
          : selectedPaymentMethod // ignore: cast_nullable_to_non_nullable
              as PaymentMethod?,
      promoCode: freezed == promoCode
          ? _self.promoCode
          : promoCode // ignore: cast_nullable_to_non_nullable
              as String?,
      promoMessage: freezed == promoMessage
          ? _self.promoMessage
          : promoMessage // ignore: cast_nullable_to_non_nullable
              as String?,
      pendingDiscount: null == pendingDiscount
          ? _self.pendingDiscount
          : pendingDiscount // ignore: cast_nullable_to_non_nullable
              as int,
      isLoading: null == isLoading
          ? _self.isLoading
          : isLoading // ignore: cast_nullable_to_non_nullable
              as bool,
      error: freezed == error
          ? _self.error
          : error // ignore: cast_nullable_to_non_nullable
              as String?,
      selectedAddress: freezed == selectedAddress
          ? _self.selectedAddress
          : selectedAddress // ignore: cast_nullable_to_non_nullable
              as Address?,
    ));
  }

  /// Create a copy of BookingFlowState
  /// with the given fields replaced by the non-null parameter values.
  @override
  @pragma('vm:prefer-inline')
  $PlaceTypeCopyWith<$Res>? get selectedPlaceType {
    if (_self.selectedPlaceType == null) {
      return null;
    }

    return $PlaceTypeCopyWith<$Res>(_self.selectedPlaceType!, (value) {
      return _then(_self.copyWith(selectedPlaceType: value));
    });
  }

  /// Create a copy of BookingFlowState
  /// with the given fields replaced by the non-null parameter values.
  @override
  @pragma('vm:prefer-inline')
  $ServiceCopyWith<$Res>? get selectedService {
    if (_self.selectedService == null) {
      return null;
    }

    return $ServiceCopyWith<$Res>(_self.selectedService!, (value) {
      return _then(_self.copyWith(selectedService: value));
    });
  }

  /// Create a copy of BookingFlowState
  /// with the given fields replaced by the non-null parameter values.
  @override
  @pragma('vm:prefer-inline')
  $TimeSlotCopyWith<$Res>? get selectedTimeSlot {
    if (_self.selectedTimeSlot == null) {
      return null;
    }

    return $TimeSlotCopyWith<$Res>(_self.selectedTimeSlot!, (value) {
      return _then(_self.copyWith(selectedTimeSlot: value));
    });
  }

  /// Create a copy of BookingFlowState
  /// with the given fields replaced by the non-null parameter values.
  @override
  @pragma('vm:prefer-inline')
  $PaymentMethodCopyWith<$Res>? get selectedPaymentMethod {
    if (_self.selectedPaymentMethod == null) {
      return null;
    }

    return $PaymentMethodCopyWith<$Res>(_self.selectedPaymentMethod!, (value) {
      return _then(_self.copyWith(selectedPaymentMethod: value));
    });
  }
}

/// Adds pattern-matching-related methods to [BookingFlowState].
extension BookingFlowStatePatterns on BookingFlowState {
  /// A variant of `map` that fallback to returning `orElse`.
  ///
  /// It is equivalent to doing:
  /// ```dart
  /// switch (sealedClass) {
  ///   case final Subclass value:
  ///     return ...;
  ///   case _:
  ///     return orElse();
  /// }
  /// ```

  @optionalTypeArgs
  TResult maybeMap<TResult extends Object?>(
    TResult Function(_BookingFlowState value)? $default, {
    required TResult orElse(),
  }) {
    final _that = this;
    switch (_that) {
      case _BookingFlowState() when $default != null:
        return $default(_that);
      case _:
        return orElse();
    }
  }

  /// A `switch`-like method, using callbacks.
  ///
  /// Callbacks receives the raw object, upcasted.
  /// It is equivalent to doing:
  /// ```dart
  /// switch (sealedClass) {
  ///   case final Subclass value:
  ///     return ...;
  ///   case final Subclass2 value:
  ///     return ...;
  /// }
  /// ```

  @optionalTypeArgs
  TResult map<TResult extends Object?>(
    TResult Function(_BookingFlowState value) $default,
  ) {
    final _that = this;
    switch (_that) {
      case _BookingFlowState():
        return $default(_that);
      case _:
        throw StateError('Unexpected subclass');
    }
  }

  /// A variant of `map` that fallback to returning `null`.
  ///
  /// It is equivalent to doing:
  /// ```dart
  /// switch (sealedClass) {
  ///   case final Subclass value:
  ///     return ...;
  ///   case _:
  ///     return null;
  /// }
  /// ```

  @optionalTypeArgs
  TResult? mapOrNull<TResult extends Object?>(
    TResult? Function(_BookingFlowState value)? $default,
  ) {
    final _that = this;
    switch (_that) {
      case _BookingFlowState() when $default != null:
        return $default(_that);
      case _:
        return null;
    }
  }

  /// A variant of `when` that fallback to an `orElse` callback.
  ///
  /// It is equivalent to doing:
  /// ```dart
  /// switch (sealedClass) {
  ///   case Subclass(:final field):
  ///     return ...;
  ///   case _:
  ///     return orElse();
  /// }
  /// ```

  @optionalTypeArgs
  TResult maybeWhen<TResult extends Object?>(
    TResult Function(
            PlaceType? selectedPlaceType,
            String? selectedPlaceSize,
            Service? selectedService,
            List<Addon> selectedAddons,
            DateTime? selectedDate,
            TimeSlot? selectedTimeSlot,
            String? accessNotes,
            PaymentMethod? selectedPaymentMethod,
            String? promoCode,
            String? promoMessage,
            int pendingDiscount,
            bool isLoading,
            String? error,
            Address? selectedAddress)?
        $default, {
    required TResult orElse(),
  }) {
    final _that = this;
    switch (_that) {
      case _BookingFlowState() when $default != null:
        return $default(
            _that.selectedPlaceType,
            _that.selectedPlaceSize,
            _that.selectedService,
            _that.selectedAddons,
            _that.selectedDate,
            _that.selectedTimeSlot,
            _that.accessNotes,
            _that.selectedPaymentMethod,
            _that.promoCode,
            _that.promoMessage,
            _that.pendingDiscount,
            _that.isLoading,
            _that.error,
            _that.selectedAddress);
      case _:
        return orElse();
    }
  }

  /// A `switch`-like method, using callbacks.
  ///
  /// As opposed to `map`, this offers destructuring.
  /// It is equivalent to doing:
  /// ```dart
  /// switch (sealedClass) {
  ///   case Subclass(:final field):
  ///     return ...;
  ///   case Subclass2(:final field2):
  ///     return ...;
  /// }
  /// ```

  @optionalTypeArgs
  TResult when<TResult extends Object?>(
    TResult Function(
            PlaceType? selectedPlaceType,
            String? selectedPlaceSize,
            Service? selectedService,
            List<Addon> selectedAddons,
            DateTime? selectedDate,
            TimeSlot? selectedTimeSlot,
            String? accessNotes,
            PaymentMethod? selectedPaymentMethod,
            String? promoCode,
            String? promoMessage,
            int pendingDiscount,
            bool isLoading,
            String? error,
            Address? selectedAddress)
        $default,
  ) {
    final _that = this;
    switch (_that) {
      case _BookingFlowState():
        return $default(
            _that.selectedPlaceType,
            _that.selectedPlaceSize,
            _that.selectedService,
            _that.selectedAddons,
            _that.selectedDate,
            _that.selectedTimeSlot,
            _that.accessNotes,
            _that.selectedPaymentMethod,
            _that.promoCode,
            _that.promoMessage,
            _that.pendingDiscount,
            _that.isLoading,
            _that.error,
            _that.selectedAddress);
      case _:
        throw StateError('Unexpected subclass');
    }
  }

  /// A variant of `when` that fallback to returning `null`
  ///
  /// It is equivalent to doing:
  /// ```dart
  /// switch (sealedClass) {
  ///   case Subclass(:final field):
  ///     return ...;
  ///   case _:
  ///     return null;
  /// }
  /// ```

  @optionalTypeArgs
  TResult? whenOrNull<TResult extends Object?>(
    TResult? Function(
            PlaceType? selectedPlaceType,
            String? selectedPlaceSize,
            Service? selectedService,
            List<Addon> selectedAddons,
            DateTime? selectedDate,
            TimeSlot? selectedTimeSlot,
            String? accessNotes,
            PaymentMethod? selectedPaymentMethod,
            String? promoCode,
            String? promoMessage,
            int pendingDiscount,
            bool isLoading,
            String? error,
            Address? selectedAddress)?
        $default,
  ) {
    final _that = this;
    switch (_that) {
      case _BookingFlowState() when $default != null:
        return $default(
            _that.selectedPlaceType,
            _that.selectedPlaceSize,
            _that.selectedService,
            _that.selectedAddons,
            _that.selectedDate,
            _that.selectedTimeSlot,
            _that.accessNotes,
            _that.selectedPaymentMethod,
            _that.promoCode,
            _that.promoMessage,
            _that.pendingDiscount,
            _that.isLoading,
            _that.error,
            _that.selectedAddress);
      case _:
        return null;
    }
  }
}

/// @nodoc

class _BookingFlowState implements BookingFlowState {
  const _BookingFlowState(
      {this.selectedPlaceType = null,
      this.selectedPlaceSize = null,
      this.selectedService = null,
      List<Addon> selectedAddons = const [],
      this.selectedDate = null,
      this.selectedTimeSlot = null,
      this.accessNotes = null,
      this.selectedPaymentMethod = null,
      this.promoCode = null,
      this.promoMessage = null,
      this.pendingDiscount = 0,
      this.isLoading = false,
      this.error = null,
      this.selectedAddress = null})
      : _selectedAddons = selectedAddons;

  @override
  @JsonKey()
  final PlaceType? selectedPlaceType;
  @override
  @JsonKey()
  final String? selectedPlaceSize;
  @override
  @JsonKey()
  final Service? selectedService;
  final List<Addon> _selectedAddons;
  @override
  @JsonKey()
  List<Addon> get selectedAddons {
    if (_selectedAddons is EqualUnmodifiableListView) return _selectedAddons;
    // ignore: implicit_dynamic_type
    return EqualUnmodifiableListView(_selectedAddons);
  }

  @override
  @JsonKey()
  final DateTime? selectedDate;
  @override
  @JsonKey()
  final TimeSlot? selectedTimeSlot;
  @override
  @JsonKey()
  final String? accessNotes;
  @override
  @JsonKey()
  final PaymentMethod? selectedPaymentMethod;
  @override
  @JsonKey()
  final String? promoCode;
  @override
  @JsonKey()
  final String? promoMessage;
  @override
  @JsonKey()
  final int pendingDiscount;
  @override
  @JsonKey()
  final bool isLoading;
  @override
  @JsonKey()
  final String? error;
  @override
  @JsonKey()
  final Address? selectedAddress;

  /// Create a copy of BookingFlowState
  /// with the given fields replaced by the non-null parameter values.
  @override
  @JsonKey(includeFromJson: false, includeToJson: false)
  @pragma('vm:prefer-inline')
  _$BookingFlowStateCopyWith<_BookingFlowState> get copyWith =>
      __$BookingFlowStateCopyWithImpl<_BookingFlowState>(this, _$identity);

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is _BookingFlowState &&
            (identical(other.selectedPlaceType, selectedPlaceType) ||
                other.selectedPlaceType == selectedPlaceType) &&
            (identical(other.selectedPlaceSize, selectedPlaceSize) ||
                other.selectedPlaceSize == selectedPlaceSize) &&
            (identical(other.selectedService, selectedService) ||
                other.selectedService == selectedService) &&
            const DeepCollectionEquality()
                .equals(other.selectedAddons, _selectedAddons) &&
            (identical(other.selectedDate, selectedDate) ||
                other.selectedDate == selectedDate) &&
            (identical(other.selectedTimeSlot, selectedTimeSlot) ||
                other.selectedTimeSlot == selectedTimeSlot) &&
            (identical(other.accessNotes, accessNotes) ||
                other.accessNotes == accessNotes) &&
            (identical(other.selectedPaymentMethod, selectedPaymentMethod) ||
                other.selectedPaymentMethod == selectedPaymentMethod) &&
            (identical(other.promoCode, promoCode) ||
                other.promoCode == promoCode) &&
            (identical(other.promoMessage, promoMessage) ||
                other.promoMessage == promoMessage) &&
            (identical(other.pendingDiscount, pendingDiscount) ||
                other.pendingDiscount == pendingDiscount) &&
            (identical(other.isLoading, isLoading) ||
                other.isLoading == isLoading) &&
            (identical(other.error, error) || other.error == error) &&
            (identical(other.selectedAddress, selectedAddress) ||
                other.selectedAddress == selectedAddress));
  }

  @override
  int get hashCode {
    return Object.hash(
        runtimeType,
        selectedPlaceType,
        selectedPlaceSize,
        selectedService,
        const DeepCollectionEquality().hash(_selectedAddons),
        selectedDate,
        selectedTimeSlot,
        accessNotes,
        selectedPaymentMethod,
        promoCode,
        promoMessage,
        pendingDiscount,
        isLoading,
        error,
        selectedAddress);
  }

  @override
  String toString() {
    return 'BookingFlowState(selectedPlaceType: $selectedPlaceType, selectedPlaceSize: $selectedPlaceSize, selectedService: $selectedService, selectedAddons: $selectedAddons, selectedDate: $selectedDate, selectedTimeSlot: $selectedTimeSlot, accessNotes: $accessNotes, selectedPaymentMethod: $selectedPaymentMethod, promoCode: $promoCode, promoMessage: $promoMessage, pendingDiscount: $pendingDiscount, isLoading: $isLoading, error: $error, selectedAddress: $selectedAddress)';
  }
}

/// @nodoc
abstract mixin class _$BookingFlowStateCopyWith<$Res>
    implements $BookingFlowStateCopyWith<$Res> {
  factory _$BookingFlowStateCopyWith(
          _BookingFlowState value, $Res Function(_BookingFlowState) _then) =
      __$BookingFlowStateCopyWithImpl;
  @override
  @useResult
  $Res call(
      {PlaceType? selectedPlaceType,
      String? selectedPlaceSize,
      Service? selectedService,
      List<Addon> selectedAddons,
      DateTime? selectedDate,
      TimeSlot? selectedTimeSlot,
      String? accessNotes,
      PaymentMethod? selectedPaymentMethod,
      String? promoCode,
      String? promoMessage,
      int pendingDiscount,
      bool isLoading,
      String? error,
      Address? selectedAddress});

  @override
  $PlaceTypeCopyWith<$Res>? get selectedPlaceType;
  @override
  $ServiceCopyWith<$Res>? get selectedService;
  @override
  $TimeSlotCopyWith<$Res>? get selectedTimeSlot;
  @override
  $PaymentMethodCopyWith<$Res>? get selectedPaymentMethod;
}

/// @nodoc
class __$BookingFlowStateCopyWithImpl<$Res>
    implements _$BookingFlowStateCopyWith<$Res> {
  __$BookingFlowStateCopyWithImpl(this._self, this._then);

  final _BookingFlowState _self;
  final $Res Function(_BookingFlowState) _then;

  /// Create a copy of BookingFlowState
  /// with the given fields replaced by the non-null parameter values.
  @override
  @pragma('vm:prefer-inline')
  $Res call({
    Object? selectedPlaceType = freezed,
    Object? selectedPlaceSize = freezed,
    Object? selectedService = freezed,
    Object? selectedAddons = null,
    Object? selectedDate = freezed,
    Object? selectedTimeSlot = freezed,
    Object? accessNotes = freezed,
    Object? selectedPaymentMethod = freezed,
    Object? promoCode = freezed,
    Object? promoMessage = freezed,
    Object? pendingDiscount = null,
    Object? isLoading = null,
    Object? error = freezed,
    Object? selectedAddress = freezed,
  }) {
    return _then(_BookingFlowState(
      selectedPlaceType: freezed == selectedPlaceType
          ? _self.selectedPlaceType
          : selectedPlaceType // ignore: cast_nullable_to_non_nullable
              as PlaceType?,
      selectedPlaceSize: freezed == selectedPlaceSize
          ? _self.selectedPlaceSize
          : selectedPlaceSize // ignore: cast_nullable_to_non_nullable
              as String?,
      selectedService: freezed == selectedService
          ? _self.selectedService
          : selectedService // ignore: cast_nullable_to_non_nullable
              as Service?,
      selectedAddons: null == selectedAddons
          ? _self._selectedAddons
          : selectedAddons // ignore: cast_nullable_to_non_nullable
              as List<Addon>,
      selectedDate: freezed == selectedDate
          ? _self.selectedDate
          : selectedDate // ignore: cast_nullable_to_non_nullable
              as DateTime?,
      selectedTimeSlot: freezed == selectedTimeSlot
          ? _self.selectedTimeSlot
          : selectedTimeSlot // ignore: cast_nullable_to_non_nullable
              as TimeSlot?,
      accessNotes: freezed == accessNotes
          ? _self.accessNotes
          : accessNotes // ignore: cast_nullable_to_non_nullable
              as String?,
      selectedPaymentMethod: freezed == selectedPaymentMethod
          ? _self.selectedPaymentMethod
          : selectedPaymentMethod // ignore: cast_nullable_to_non_nullable
              as PaymentMethod?,
      promoCode: freezed == promoCode
          ? _self.promoCode
          : promoCode // ignore: cast_nullable_to_non_nullable
              as String?,
      promoMessage: freezed == promoMessage
          ? _self.promoMessage
          : promoMessage // ignore: cast_nullable_to_non_nullable
              as String?,
      pendingDiscount: null == pendingDiscount
          ? _self.pendingDiscount
          : pendingDiscount // ignore: cast_nullable_to_non_nullable
              as int,
      isLoading: null == isLoading
          ? _self.isLoading
          : isLoading // ignore: cast_nullable_to_non_nullable
              as bool,
      error: freezed == error
          ? _self.error
          : error // ignore: cast_nullable_to_non_nullable
              as String?,
      selectedAddress: freezed == selectedAddress
          ? _self.selectedAddress
          : selectedAddress // ignore: cast_nullable_to_non_nullable
              as Address?,
    ));
  }

  /// Create a copy of BookingFlowState
  /// with the given fields replaced by the non-null parameter values.
  @override
  @pragma('vm:prefer-inline')
  $PlaceTypeCopyWith<$Res>? get selectedPlaceType {
    if (_self.selectedPlaceType == null) {
      return null;
    }

    return $PlaceTypeCopyWith<$Res>(_self.selectedPlaceType!, (value) {
      return _then(_self.copyWith(selectedPlaceType: value));
    });
  }

  /// Create a copy of BookingFlowState
  /// with the given fields replaced by the non-null parameter values.
  @override
  @pragma('vm:prefer-inline')
  $ServiceCopyWith<$Res>? get selectedService {
    if (_self.selectedService == null) {
      return null;
    }

    return $ServiceCopyWith<$Res>(_self.selectedService!, (value) {
      return _then(_self.copyWith(selectedService: value));
    });
  }

  /// Create a copy of BookingFlowState
  /// with the given fields replaced by the non-null parameter values.
  @override
  @pragma('vm:prefer-inline')
  $TimeSlotCopyWith<$Res>? get selectedTimeSlot {
    if (_self.selectedTimeSlot == null) {
      return null;
    }

    return $TimeSlotCopyWith<$Res>(_self.selectedTimeSlot!, (value) {
      return _then(_self.copyWith(selectedTimeSlot: value));
    });
  }

  /// Create a copy of BookingFlowState
  /// with the given fields replaced by the non-null parameter values.
  @override
  @pragma('vm:prefer-inline')
  $PaymentMethodCopyWith<$Res>? get selectedPaymentMethod {
    if (_self.selectedPaymentMethod == null) {
      return null;
    }

    return $PaymentMethodCopyWith<$Res>(_self.selectedPaymentMethod!, (value) {
      return _then(_self.copyWith(selectedPaymentMethod: value));
    });
  }
}

// dart format on
