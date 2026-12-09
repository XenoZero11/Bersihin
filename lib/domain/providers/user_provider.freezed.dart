// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'user_provider.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$User {
  String get id;
  String get name;
  String get email;
  String get phone;
  String get location;
  int get bookingsCount;
  double get rating;
  int get vouchersCount;
  String get avatarUrl;
  String get address;
  int get totalBookings;
  List<String> get vouchers;

  /// Create a copy of User
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  @pragma('vm:prefer-inline')
  $UserCopyWith<User> get copyWith =>
      _$UserCopyWithImpl<User>(this as User, _$identity);

  @override
  bool operator ==(Object other) {
    final _this = this as User;
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is User &&
            (identical(other.id, _this.id) || other.id == _this.id) &&
            (identical(other.name, _this.name) || other.name == _this.name) &&
            (identical(other.email, _this.email) ||
                other.email == _this.email) &&
            (identical(other.phone, _this.phone) ||
                other.phone == _this.phone) &&
            (identical(other.location, _this.location) ||
                other.location == _this.location) &&
            (identical(other.bookingsCount, _this.bookingsCount) ||
                other.bookingsCount == _this.bookingsCount) &&
            (identical(other.rating, _this.rating) ||
                other.rating == _this.rating) &&
            (identical(other.vouchersCount, _this.vouchersCount) ||
                other.vouchersCount == _this.vouchersCount) &&
            (identical(other.avatarUrl, _this.avatarUrl) ||
                other.avatarUrl == _this.avatarUrl) &&
            (identical(other.address, _this.address) ||
                other.address == _this.address) &&
            (identical(other.totalBookings, _this.totalBookings) ||
                other.totalBookings == _this.totalBookings) &&
            const DeepCollectionEquality()
                .equals(other.vouchers, _this.vouchers));
  }

  @override
  int get hashCode {
    final _this = this as User;
    return Object.hash(
        runtimeType,
        _this.id,
        _this.name,
        _this.email,
        _this.phone,
        _this.location,
        _this.bookingsCount,
        _this.rating,
        _this.vouchersCount,
        _this.avatarUrl,
        _this.address,
        _this.totalBookings,
        const DeepCollectionEquality().hash(_this.vouchers));
  }

  @override
  String toString() {
    final _this = this as User;
    return 'User(id: ${_this.id}, name: ${_this.name}, email: ${_this.email}, phone: ${_this.phone}, location: ${_this.location}, bookingsCount: ${_this.bookingsCount}, rating: ${_this.rating}, vouchersCount: ${_this.vouchersCount}, avatarUrl: ${_this.avatarUrl}, address: ${_this.address}, totalBookings: ${_this.totalBookings}, vouchers: ${_this.vouchers})';
  }
}

/// @nodoc
abstract mixin class $UserCopyWith<$Res> {
  factory $UserCopyWith(User value, $Res Function(User) _then) =
      _$UserCopyWithImpl;
  @useResult
  $Res call(
      {String id,
      String name,
      String email,
      String phone,
      String location,
      int bookingsCount,
      double rating,
      int vouchersCount,
      String avatarUrl,
      String address,
      int totalBookings,
      List<String> vouchers});
}

/// @nodoc
class _$UserCopyWithImpl<$Res> implements $UserCopyWith<$Res> {
  _$UserCopyWithImpl(this._self, this._then);

  final User _self;
  final $Res Function(User) _then;

  /// Create a copy of User
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? id = null,
    Object? name = null,
    Object? email = null,
    Object? phone = null,
    Object? location = null,
    Object? bookingsCount = null,
    Object? rating = null,
    Object? vouchersCount = null,
    Object? avatarUrl = null,
    Object? address = null,
    Object? totalBookings = null,
    Object? vouchers = null,
  }) {
    return _then(User(
      id: null == id
          ? _self.id
          : id // ignore: cast_nullable_to_non_nullable
              as String,
      name: null == name
          ? _self.name
          : name // ignore: cast_nullable_to_non_nullable
              as String,
      email: null == email
          ? _self.email
          : email // ignore: cast_nullable_to_non_nullable
              as String,
      phone: null == phone
          ? _self.phone
          : phone // ignore: cast_nullable_to_non_nullable
              as String,
      location: null == location
          ? _self.location
          : location // ignore: cast_nullable_to_non_nullable
              as String,
      bookingsCount: null == bookingsCount
          ? _self.bookingsCount
          : bookingsCount // ignore: cast_nullable_to_non_nullable
              as int,
      rating: null == rating
          ? _self.rating
          : rating // ignore: cast_nullable_to_non_nullable
              as double,
      vouchersCount: null == vouchersCount
          ? _self.vouchersCount
          : vouchersCount // ignore: cast_nullable_to_non_nullable
              as int,
      avatarUrl: null == avatarUrl
          ? _self.avatarUrl
          : avatarUrl // ignore: cast_nullable_to_non_nullable
              as String,
      address: null == address
          ? _self.address
          : address // ignore: cast_nullable_to_non_nullable
              as String,
      totalBookings: null == totalBookings
          ? _self.totalBookings
          : totalBookings // ignore: cast_nullable_to_non_nullable
              as int,
      vouchers: null == vouchers
          ? _self.vouchers
          : vouchers // ignore: cast_nullable_to_non_nullable
              as List<String>,
    ));
  }
}

/// Adds pattern-matching-related methods to [User].
extension UserPatterns on User {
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
    TResult Function(_User value)? $default, {
    required TResult orElse(),
  }) {
    final _that = this;
    switch (_that) {
      case _User() when $default != null:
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
    TResult Function(_User value) $default,
  ) {
    final _that = this;
    switch (_that) {
      case _User():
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
    TResult? Function(_User value)? $default,
  ) {
    final _that = this;
    switch (_that) {
      case _User() when $default != null:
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
            String name,
            String email,
            String phone,
            String location,
            int bookingsCount,
            double rating,
            int vouchersCount,
            String avatarUrl,
            String address,
            int totalBookings,
            List<String> vouchers)?
        $default, {
    required TResult orElse(),
  }) {
    final _that = this;
    switch (_that) {
      case _User() when $default != null:
        return $default(
            _that.id,
            _that.name,
            _that.email,
            _that.phone,
            _that.location,
            _that.bookingsCount,
            _that.rating,
            _that.vouchersCount,
            _that.avatarUrl,
            _that.address,
            _that.totalBookings,
            _that.vouchers);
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
            String name,
            String email,
            String phone,
            String location,
            int bookingsCount,
            double rating,
            int vouchersCount,
            String avatarUrl,
            String address,
            int totalBookings,
            List<String> vouchers)
        $default,
  ) {
    final _that = this;
    switch (_that) {
      case _User():
        return $default(
            _that.id,
            _that.name,
            _that.email,
            _that.phone,
            _that.location,
            _that.bookingsCount,
            _that.rating,
            _that.vouchersCount,
            _that.avatarUrl,
            _that.address,
            _that.totalBookings,
            _that.vouchers);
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
            String name,
            String email,
            String phone,
            String location,
            int bookingsCount,
            double rating,
            int vouchersCount,
            String avatarUrl,
            String address,
            int totalBookings,
            List<String> vouchers)?
        $default,
  ) {
    final _that = this;
    switch (_that) {
      case _User() when $default != null:
        return $default(
            _that.id,
            _that.name,
            _that.email,
            _that.phone,
            _that.location,
            _that.bookingsCount,
            _that.rating,
            _that.vouchersCount,
            _that.avatarUrl,
            _that.address,
            _that.totalBookings,
            _that.vouchers);
      case _:
        return null;
    }
  }
}

/// @nodoc

class _User implements User {
  const _User(
      {required this.id,
      required this.name,
      required this.email,
      required this.phone,
      required this.location,
      required this.bookingsCount,
      required this.rating,
      required this.vouchersCount,
      required this.avatarUrl,
      required this.address,
      required this.totalBookings,
      required List<String> vouchers})
      : _vouchers = vouchers;

  @override
  final String id;
  @override
  final String name;
  @override
  final String email;
  @override
  final String phone;
  @override
  final String location;
  @override
  final int bookingsCount;
  @override
  final double rating;
  @override
  final int vouchersCount;
  @override
  final String avatarUrl;
  @override
  final String address;
  @override
  final int totalBookings;
  final List<String> _vouchers;
  @override
  List<String> get vouchers {
    if (_vouchers is EqualUnmodifiableListView) return _vouchers;
    // ignore: implicit_dynamic_type
    return EqualUnmodifiableListView(_vouchers);
  }

  /// Create a copy of User
  /// with the given fields replaced by the non-null parameter values.
  @override
  @JsonKey(includeFromJson: false, includeToJson: false)
  @pragma('vm:prefer-inline')
  _$UserCopyWith<_User> get copyWith =>
      __$UserCopyWithImpl<_User>(this, _$identity);

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is _User &&
            (identical(other.id, id) || other.id == id) &&
            (identical(other.name, name) || other.name == name) &&
            (identical(other.email, email) || other.email == email) &&
            (identical(other.phone, phone) || other.phone == phone) &&
            (identical(other.location, location) ||
                other.location == location) &&
            (identical(other.bookingsCount, bookingsCount) ||
                other.bookingsCount == bookingsCount) &&
            (identical(other.rating, rating) || other.rating == rating) &&
            (identical(other.vouchersCount, vouchersCount) ||
                other.vouchersCount == vouchersCount) &&
            (identical(other.avatarUrl, avatarUrl) ||
                other.avatarUrl == avatarUrl) &&
            (identical(other.address, address) || other.address == address) &&
            (identical(other.totalBookings, totalBookings) ||
                other.totalBookings == totalBookings) &&
            const DeepCollectionEquality().equals(other.vouchers, _vouchers));
  }

  @override
  int get hashCode {
    return Object.hash(
        runtimeType,
        id,
        name,
        email,
        phone,
        location,
        bookingsCount,
        rating,
        vouchersCount,
        avatarUrl,
        address,
        totalBookings,
        const DeepCollectionEquality().hash(_vouchers));
  }

  @override
  String toString() {
    return 'User(id: $id, name: $name, email: $email, phone: $phone, location: $location, bookingsCount: $bookingsCount, rating: $rating, vouchersCount: $vouchersCount, avatarUrl: $avatarUrl, address: $address, totalBookings: $totalBookings, vouchers: $vouchers)';
  }
}

/// @nodoc
abstract mixin class _$UserCopyWith<$Res> implements $UserCopyWith<$Res> {
  factory _$UserCopyWith(_User value, $Res Function(_User) _then) =
      __$UserCopyWithImpl;
  @override
  @useResult
  $Res call(
      {String id,
      String name,
      String email,
      String phone,
      String location,
      int bookingsCount,
      double rating,
      int vouchersCount,
      String avatarUrl,
      String address,
      int totalBookings,
      List<String> vouchers});
}

/// @nodoc
class __$UserCopyWithImpl<$Res> implements _$UserCopyWith<$Res> {
  __$UserCopyWithImpl(this._self, this._then);

  final _User _self;
  final $Res Function(_User) _then;

  /// Create a copy of User
  /// with the given fields replaced by the non-null parameter values.
  @override
  @pragma('vm:prefer-inline')
  $Res call({
    Object? id = null,
    Object? name = null,
    Object? email = null,
    Object? phone = null,
    Object? location = null,
    Object? bookingsCount = null,
    Object? rating = null,
    Object? vouchersCount = null,
    Object? avatarUrl = null,
    Object? address = null,
    Object? totalBookings = null,
    Object? vouchers = null,
  }) {
    return _then(_User(
      id: null == id
          ? _self.id
          : id // ignore: cast_nullable_to_non_nullable
              as String,
      name: null == name
          ? _self.name
          : name // ignore: cast_nullable_to_non_nullable
              as String,
      email: null == email
          ? _self.email
          : email // ignore: cast_nullable_to_non_nullable
              as String,
      phone: null == phone
          ? _self.phone
          : phone // ignore: cast_nullable_to_non_nullable
              as String,
      location: null == location
          ? _self.location
          : location // ignore: cast_nullable_to_non_nullable
              as String,
      bookingsCount: null == bookingsCount
          ? _self.bookingsCount
          : bookingsCount // ignore: cast_nullable_to_non_nullable
              as int,
      rating: null == rating
          ? _self.rating
          : rating // ignore: cast_nullable_to_non_nullable
              as double,
      vouchersCount: null == vouchersCount
          ? _self.vouchersCount
          : vouchersCount // ignore: cast_nullable_to_non_nullable
              as int,
      avatarUrl: null == avatarUrl
          ? _self.avatarUrl
          : avatarUrl // ignore: cast_nullable_to_non_nullable
              as String,
      address: null == address
          ? _self.address
          : address // ignore: cast_nullable_to_non_nullable
              as String,
      totalBookings: null == totalBookings
          ? _self.totalBookings
          : totalBookings // ignore: cast_nullable_to_non_nullable
              as int,
      vouchers: null == vouchers
          ? _self._vouchers
          : vouchers // ignore: cast_nullable_to_non_nullable
              as List<String>,
    ));
  }
}

// dart format on
