// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'promo.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$Promo {
  String get id;
  String get title;
  String get description;
  int get discountPercent;
  int get flatDiscount;
  int get minOrder;
  DateTime? get expiryDate;
  String? get imageUrl;
  bool get isActive;
  String? get applicableServiceId;

  /// Create a copy of Promo
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  @pragma('vm:prefer-inline')
  $PromoCopyWith<Promo> get copyWith =>
      _$PromoCopyWithImpl<Promo>(this as Promo, _$identity);

  @override
  bool operator ==(Object other) {
    final _this = this as Promo;
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is Promo &&
            (identical(other.id, _this.id) || other.id == _this.id) &&
            (identical(other.title, _this.title) ||
                other.title == _this.title) &&
            (identical(other.description, _this.description) ||
                other.description == _this.description) &&
            (identical(other.discountPercent, _this.discountPercent) ||
                other.discountPercent == _this.discountPercent) &&
            (identical(other.flatDiscount, _this.flatDiscount) ||
                other.flatDiscount == _this.flatDiscount) &&
            (identical(other.minOrder, _this.minOrder) ||
                other.minOrder == _this.minOrder) &&
            (identical(other.expiryDate, _this.expiryDate) ||
                other.expiryDate == _this.expiryDate) &&
            (identical(other.imageUrl, _this.imageUrl) ||
                other.imageUrl == _this.imageUrl) &&
            (identical(other.isActive, _this.isActive) ||
                other.isActive == _this.isActive) &&
            (identical(other.applicableServiceId, _this.applicableServiceId) ||
                other.applicableServiceId == _this.applicableServiceId));
  }

  @override
  int get hashCode {
    final _this = this as Promo;
    return Object.hash(
        runtimeType,
        _this.id,
        _this.title,
        _this.description,
        _this.discountPercent,
        _this.flatDiscount,
        _this.minOrder,
        _this.expiryDate,
        _this.imageUrl,
        _this.isActive,
        _this.applicableServiceId);
  }

  @override
  String toString() {
    final _this = this as Promo;
    return 'Promo(id: ${_this.id}, title: ${_this.title}, description: ${_this.description}, discountPercent: ${_this.discountPercent}, flatDiscount: ${_this.flatDiscount}, minOrder: ${_this.minOrder}, expiryDate: ${_this.expiryDate}, imageUrl: ${_this.imageUrl}, isActive: ${_this.isActive}, applicableServiceId: ${_this.applicableServiceId})';
  }
}

/// @nodoc
abstract mixin class $PromoCopyWith<$Res> {
  factory $PromoCopyWith(Promo value, $Res Function(Promo) _then) =
      _$PromoCopyWithImpl;
  @useResult
  $Res call(
      {String id,
      String title,
      String description,
      int discountPercent,
      int flatDiscount,
      int minOrder,
      DateTime? expiryDate,
      String? imageUrl,
      bool isActive,
      String? applicableServiceId});
}

/// @nodoc
class _$PromoCopyWithImpl<$Res> implements $PromoCopyWith<$Res> {
  _$PromoCopyWithImpl(this._self, this._then);

  final Promo _self;
  final $Res Function(Promo) _then;

  /// Create a copy of Promo
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? id = null,
    Object? title = null,
    Object? description = null,
    Object? discountPercent = null,
    Object? flatDiscount = null,
    Object? minOrder = null,
    Object? expiryDate = freezed,
    Object? imageUrl = freezed,
    Object? isActive = null,
    Object? applicableServiceId = freezed,
  }) {
    return _then(Promo(
      id: null == id
          ? _self.id
          : id // ignore: cast_nullable_to_non_nullable
              as String,
      title: null == title
          ? _self.title
          : title // ignore: cast_nullable_to_non_nullable
              as String,
      description: null == description
          ? _self.description
          : description // ignore: cast_nullable_to_non_nullable
              as String,
      discountPercent: null == discountPercent
          ? _self.discountPercent
          : discountPercent // ignore: cast_nullable_to_non_nullable
              as int,
      flatDiscount: null == flatDiscount
          ? _self.flatDiscount
          : flatDiscount // ignore: cast_nullable_to_non_nullable
              as int,
      minOrder: null == minOrder
          ? _self.minOrder
          : minOrder // ignore: cast_nullable_to_non_nullable
              as int,
      expiryDate: freezed == expiryDate
          ? _self.expiryDate
          : expiryDate // ignore: cast_nullable_to_non_nullable
              as DateTime?,
      imageUrl: freezed == imageUrl
          ? _self.imageUrl
          : imageUrl // ignore: cast_nullable_to_non_nullable
              as String?,
      isActive: null == isActive
          ? _self.isActive
          : isActive // ignore: cast_nullable_to_non_nullable
              as bool,
      applicableServiceId: freezed == applicableServiceId
          ? _self.applicableServiceId
          : applicableServiceId // ignore: cast_nullable_to_non_nullable
              as String?,
    ));
  }
}

/// Adds pattern-matching-related methods to [Promo].
extension PromoPatterns on Promo {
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
    TResult Function(_Promo value)? $default, {
    required TResult orElse(),
  }) {
    final _that = this;
    switch (_that) {
      case _Promo() when $default != null:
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
    TResult Function(_Promo value) $default,
  ) {
    final _that = this;
    switch (_that) {
      case _Promo():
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
    TResult? Function(_Promo value)? $default,
  ) {
    final _that = this;
    switch (_that) {
      case _Promo() when $default != null:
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
            String id,
            String title,
            String description,
            int discountPercent,
            int flatDiscount,
            int minOrder,
            DateTime? expiryDate,
            String? imageUrl,
            bool isActive,
            String? applicableServiceId)?
        $default, {
    required TResult orElse(),
  }) {
    final _that = this;
    switch (_that) {
      case _Promo() when $default != null:
        return $default(
            _that.id,
            _that.title,
            _that.description,
            _that.discountPercent,
            _that.flatDiscount,
            _that.minOrder,
            _that.expiryDate,
            _that.imageUrl,
            _that.isActive,
            _that.applicableServiceId);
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
            String id,
            String title,
            String description,
            int discountPercent,
            int flatDiscount,
            int minOrder,
            DateTime? expiryDate,
            String? imageUrl,
            bool isActive,
            String? applicableServiceId)
        $default,
  ) {
    final _that = this;
    switch (_that) {
      case _Promo():
        return $default(
            _that.id,
            _that.title,
            _that.description,
            _that.discountPercent,
            _that.flatDiscount,
            _that.minOrder,
            _that.expiryDate,
            _that.imageUrl,
            _that.isActive,
            _that.applicableServiceId);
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
            String id,
            String title,
            String description,
            int discountPercent,
            int flatDiscount,
            int minOrder,
            DateTime? expiryDate,
            String? imageUrl,
            bool isActive,
            String? applicableServiceId)?
        $default,
  ) {
    final _that = this;
    switch (_that) {
      case _Promo() when $default != null:
        return $default(
            _that.id,
            _that.title,
            _that.description,
            _that.discountPercent,
            _that.flatDiscount,
            _that.minOrder,
            _that.expiryDate,
            _that.imageUrl,
            _that.isActive,
            _that.applicableServiceId);
      case _:
        return null;
    }
  }
}

/// @nodoc

class _Promo implements Promo {
  const _Promo(
      {required this.id,
      required this.title,
      required this.description,
      required this.discountPercent,
      this.flatDiscount = 0,
      required this.minOrder,
      this.expiryDate,
      this.imageUrl,
      required this.isActive,
      this.applicableServiceId});

  @override
  final String id;
  @override
  final String title;
  @override
  final String description;
  @override
  final int discountPercent;
  @override
  @JsonKey()
  final int flatDiscount;
  @override
  final int minOrder;
  @override
  final DateTime? expiryDate;
  @override
  final String? imageUrl;
  @override
  final bool isActive;
  @override
  final String? applicableServiceId;

  /// Create a copy of Promo
  /// with the given fields replaced by the non-null parameter values.
  @override
  @JsonKey(includeFromJson: false, includeToJson: false)
  @pragma('vm:prefer-inline')
  _$PromoCopyWith<_Promo> get copyWith =>
      __$PromoCopyWithImpl<_Promo>(this, _$identity);

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is _Promo &&
            (identical(other.id, id) || other.id == id) &&
            (identical(other.title, title) || other.title == title) &&
            (identical(other.description, description) ||
                other.description == description) &&
            (identical(other.discountPercent, discountPercent) ||
                other.discountPercent == discountPercent) &&
            (identical(other.flatDiscount, flatDiscount) ||
                other.flatDiscount == flatDiscount) &&
            (identical(other.minOrder, minOrder) ||
                other.minOrder == minOrder) &&
            (identical(other.expiryDate, expiryDate) ||
                other.expiryDate == expiryDate) &&
            (identical(other.imageUrl, imageUrl) ||
                other.imageUrl == imageUrl) &&
            (identical(other.isActive, isActive) ||
                other.isActive == isActive) &&
            (identical(other.applicableServiceId, applicableServiceId) ||
                other.applicableServiceId == applicableServiceId));
  }

  @override
  int get hashCode {
    return Object.hash(
        runtimeType,
        id,
        title,
        description,
        discountPercent,
        flatDiscount,
        minOrder,
        expiryDate,
        imageUrl,
        isActive,
        applicableServiceId);
  }

  @override
  String toString() {
    return 'Promo(id: $id, title: $title, description: $description, discountPercent: $discountPercent, flatDiscount: $flatDiscount, minOrder: $minOrder, expiryDate: $expiryDate, imageUrl: $imageUrl, isActive: $isActive, applicableServiceId: $applicableServiceId)';
  }
}

/// @nodoc
abstract mixin class _$PromoCopyWith<$Res> implements $PromoCopyWith<$Res> {
  factory _$PromoCopyWith(_Promo value, $Res Function(_Promo) _then) =
      __$PromoCopyWithImpl;
  @override
  @useResult
  $Res call(
      {String id,
      String title,
      String description,
      int discountPercent,
      int flatDiscount,
      int minOrder,
      DateTime? expiryDate,
      String? imageUrl,
      bool isActive,
      String? applicableServiceId});
}

/// @nodoc
class __$PromoCopyWithImpl<$Res> implements _$PromoCopyWith<$Res> {
  __$PromoCopyWithImpl(this._self, this._then);

  final _Promo _self;
  final $Res Function(_Promo) _then;

  /// Create a copy of Promo
  /// with the given fields replaced by the non-null parameter values.
  @override
  @pragma('vm:prefer-inline')
  $Res call({
    Object? id = null,
    Object? title = null,
    Object? description = null,
    Object? discountPercent = null,
    Object? flatDiscount = null,
    Object? minOrder = null,
    Object? expiryDate = freezed,
    Object? imageUrl = freezed,
    Object? isActive = null,
    Object? applicableServiceId = freezed,
  }) {
    return _then(_Promo(
      id: null == id
          ? _self.id
          : id // ignore: cast_nullable_to_non_nullable
              as String,
      title: null == title
          ? _self.title
          : title // ignore: cast_nullable_to_non_nullable
              as String,
      description: null == description
          ? _self.description
          : description // ignore: cast_nullable_to_non_nullable
              as String,
      discountPercent: null == discountPercent
          ? _self.discountPercent
          : discountPercent // ignore: cast_nullable_to_non_nullable
              as int,
      flatDiscount: null == flatDiscount
          ? _self.flatDiscount
          : flatDiscount // ignore: cast_nullable_to_non_nullable
              as int,
      minOrder: null == minOrder
          ? _self.minOrder
          : minOrder // ignore: cast_nullable_to_non_nullable
              as int,
      expiryDate: freezed == expiryDate
          ? _self.expiryDate
          : expiryDate // ignore: cast_nullable_to_non_nullable
              as DateTime?,
      imageUrl: freezed == imageUrl
          ? _self.imageUrl
          : imageUrl // ignore: cast_nullable_to_non_nullable
              as String?,
      isActive: null == isActive
          ? _self.isActive
          : isActive // ignore: cast_nullable_to_non_nullable
              as bool,
      applicableServiceId: freezed == applicableServiceId
          ? _self.applicableServiceId
          : applicableServiceId // ignore: cast_nullable_to_non_nullable
              as String?,
    ));
  }
}

// dart format on
