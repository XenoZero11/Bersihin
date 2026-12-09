// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'booking.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$BookingStatus {
  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType && other is BookingStatus);
  }

  @override
  int get hashCode => runtimeType.hashCode;

  @override
  String toString() {
    return 'BookingStatus()';
  }
}

/// @nodoc
class $BookingStatusCopyWith<$Res> {
  $BookingStatusCopyWith(BookingStatus _, $Res Function(BookingStatus) __);
}

/// Adds pattern-matching-related methods to [BookingStatus].
extension BookingStatusPatterns on BookingStatus {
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
  TResult maybeMap<TResult extends Object?>({
    TResult Function(BookingConfirmed value)? confirmed,
    TResult Function(BookingCleanerOnWay value)? cleanerOnWay,
    TResult Function(BookingInProgress value)? inProgress,
    TResult Function(BookingCompleted value)? completed,
    required TResult orElse(),
  }) {
    final _that = this;
    switch (_that) {
      case BookingConfirmed() when confirmed != null:
        return confirmed(_that);
      case BookingCleanerOnWay() when cleanerOnWay != null:
        return cleanerOnWay(_that);
      case BookingInProgress() when inProgress != null:
        return inProgress(_that);
      case BookingCompleted() when completed != null:
        return completed(_that);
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
  TResult map<TResult extends Object?>({
    required TResult Function(BookingConfirmed value) confirmed,
    required TResult Function(BookingCleanerOnWay value) cleanerOnWay,
    required TResult Function(BookingInProgress value) inProgress,
    required TResult Function(BookingCompleted value) completed,
  }) {
    final _that = this;
    switch (_that) {
      case BookingConfirmed():
        return confirmed(_that);
      case BookingCleanerOnWay():
        return cleanerOnWay(_that);
      case BookingInProgress():
        return inProgress(_that);
      case BookingCompleted():
        return completed(_that);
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
  TResult? mapOrNull<TResult extends Object?>({
    TResult? Function(BookingConfirmed value)? confirmed,
    TResult? Function(BookingCleanerOnWay value)? cleanerOnWay,
    TResult? Function(BookingInProgress value)? inProgress,
    TResult? Function(BookingCompleted value)? completed,
  }) {
    final _that = this;
    switch (_that) {
      case BookingConfirmed() when confirmed != null:
        return confirmed(_that);
      case BookingCleanerOnWay() when cleanerOnWay != null:
        return cleanerOnWay(_that);
      case BookingInProgress() when inProgress != null:
        return inProgress(_that);
      case BookingCompleted() when completed != null:
        return completed(_that);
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
  TResult maybeWhen<TResult extends Object?>({
    TResult Function()? confirmed,
    TResult Function(int etaMinutes)? cleanerOnWay,
    TResult Function(String estimatedDuration)? inProgress,
    TResult Function()? completed,
    required TResult orElse(),
  }) {
    final _that = this;
    switch (_that) {
      case BookingConfirmed() when confirmed != null:
        return confirmed();
      case BookingCleanerOnWay() when cleanerOnWay != null:
        return cleanerOnWay(_that.etaMinutes);
      case BookingInProgress() when inProgress != null:
        return inProgress(_that.estimatedDuration);
      case BookingCompleted() when completed != null:
        return completed();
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
  TResult when<TResult extends Object?>({
    required TResult Function() confirmed,
    required TResult Function(int etaMinutes) cleanerOnWay,
    required TResult Function(String estimatedDuration) inProgress,
    required TResult Function() completed,
  }) {
    final _that = this;
    switch (_that) {
      case BookingConfirmed():
        return confirmed();
      case BookingCleanerOnWay():
        return cleanerOnWay(_that.etaMinutes);
      case BookingInProgress():
        return inProgress(_that.estimatedDuration);
      case BookingCompleted():
        return completed();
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
  TResult? whenOrNull<TResult extends Object?>({
    TResult? Function()? confirmed,
    TResult? Function(int etaMinutes)? cleanerOnWay,
    TResult? Function(String estimatedDuration)? inProgress,
    TResult? Function()? completed,
  }) {
    final _that = this;
    switch (_that) {
      case BookingConfirmed() when confirmed != null:
        return confirmed();
      case BookingCleanerOnWay() when cleanerOnWay != null:
        return cleanerOnWay(_that.etaMinutes);
      case BookingInProgress() when inProgress != null:
        return inProgress(_that.estimatedDuration);
      case BookingCompleted() when completed != null:
        return completed();
      case _:
        return null;
    }
  }
}

/// @nodoc

class BookingConfirmed implements BookingStatus {
  const BookingConfirmed();

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType && other is BookingConfirmed);
  }

  @override
  int get hashCode => runtimeType.hashCode;

  @override
  String toString() {
    return 'BookingStatus.confirmed()';
  }
}

/// @nodoc

class BookingCleanerOnWay implements BookingStatus {
  const BookingCleanerOnWay({required this.etaMinutes});

  final int etaMinutes;

  /// Create a copy of BookingStatus
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  @pragma('vm:prefer-inline')
  $BookingCleanerOnWayCopyWith<BookingCleanerOnWay> get copyWith =>
      _$BookingCleanerOnWayCopyWithImpl<BookingCleanerOnWay>(this, _$identity);

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is BookingCleanerOnWay &&
            (identical(other.etaMinutes, etaMinutes) ||
                other.etaMinutes == etaMinutes));
  }

  @override
  int get hashCode {
    return Object.hash(runtimeType, etaMinutes);
  }

  @override
  String toString() {
    return 'BookingStatus.cleanerOnWay(etaMinutes: $etaMinutes)';
  }
}

/// @nodoc
abstract mixin class $BookingCleanerOnWayCopyWith<$Res>
    implements $BookingStatusCopyWith<$Res> {
  factory $BookingCleanerOnWayCopyWith(
          BookingCleanerOnWay value, $Res Function(BookingCleanerOnWay) _then) =
      _$BookingCleanerOnWayCopyWithImpl;
  @useResult
  $Res call({int etaMinutes});
}

/// @nodoc
class _$BookingCleanerOnWayCopyWithImpl<$Res>
    implements $BookingCleanerOnWayCopyWith<$Res> {
  _$BookingCleanerOnWayCopyWithImpl(this._self, this._then);

  final BookingCleanerOnWay _self;
  final $Res Function(BookingCleanerOnWay) _then;

  /// Create a copy of BookingStatus
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  $Res call({
    Object? etaMinutes = null,
  }) {
    return _then(BookingCleanerOnWay(
      etaMinutes: null == etaMinutes
          ? _self.etaMinutes
          : etaMinutes // ignore: cast_nullable_to_non_nullable
              as int,
    ));
  }
}

/// @nodoc

class BookingInProgress implements BookingStatus {
  const BookingInProgress({required this.estimatedDuration});

  final String estimatedDuration;

  /// Create a copy of BookingStatus
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  @pragma('vm:prefer-inline')
  $BookingInProgressCopyWith<BookingInProgress> get copyWith =>
      _$BookingInProgressCopyWithImpl<BookingInProgress>(this, _$identity);

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is BookingInProgress &&
            (identical(other.estimatedDuration, estimatedDuration) ||
                other.estimatedDuration == estimatedDuration));
  }

  @override
  int get hashCode {
    return Object.hash(runtimeType, estimatedDuration);
  }

  @override
  String toString() {
    return 'BookingStatus.inProgress(estimatedDuration: $estimatedDuration)';
  }
}

/// @nodoc
abstract mixin class $BookingInProgressCopyWith<$Res>
    implements $BookingStatusCopyWith<$Res> {
  factory $BookingInProgressCopyWith(
          BookingInProgress value, $Res Function(BookingInProgress) _then) =
      _$BookingInProgressCopyWithImpl;
  @useResult
  $Res call({String estimatedDuration});
}

/// @nodoc
class _$BookingInProgressCopyWithImpl<$Res>
    implements $BookingInProgressCopyWith<$Res> {
  _$BookingInProgressCopyWithImpl(this._self, this._then);

  final BookingInProgress _self;
  final $Res Function(BookingInProgress) _then;

  /// Create a copy of BookingStatus
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  $Res call({
    Object? estimatedDuration = null,
  }) {
    return _then(BookingInProgress(
      estimatedDuration: null == estimatedDuration
          ? _self.estimatedDuration
          : estimatedDuration // ignore: cast_nullable_to_non_nullable
              as String,
    ));
  }
}

/// @nodoc

class BookingCompleted implements BookingStatus {
  const BookingCompleted();

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType && other is BookingCompleted);
  }

  @override
  int get hashCode => runtimeType.hashCode;

  @override
  String toString() {
    return 'BookingStatus.completed()';
  }
}

/// @nodoc
mixin _$Cleaner {
  String get id;
  String get name;
  double get rating;
  int get jobsCompleted;
  String get avatarUrl;
  bool get isOnline;

  /// Rata-rata bintang dari ulasan pengguna (0 bila belum ada ulasan).
  /// Berbeda dari [rating] yang merupakan skor internal kualitas cleaner.
  double get averageRating;

  /// Jumlah ulasan yang sudah masuk untuk cleaner ini.
  int get totalReviews;

  /// Create a copy of Cleaner
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  @pragma('vm:prefer-inline')
  $CleanerCopyWith<Cleaner> get copyWith =>
      _$CleanerCopyWithImpl<Cleaner>(this as Cleaner, _$identity);

  @override
  bool operator ==(Object other) {
    final _this = this as Cleaner;
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is Cleaner &&
            (identical(other.id, _this.id) || other.id == _this.id) &&
            (identical(other.name, _this.name) || other.name == _this.name) &&
            (identical(other.rating, _this.rating) ||
                other.rating == _this.rating) &&
            (identical(other.jobsCompleted, _this.jobsCompleted) ||
                other.jobsCompleted == _this.jobsCompleted) &&
            (identical(other.avatarUrl, _this.avatarUrl) ||
                other.avatarUrl == _this.avatarUrl) &&
            (identical(other.isOnline, _this.isOnline) ||
                other.isOnline == _this.isOnline) &&
            (identical(other.averageRating, _this.averageRating) ||
                other.averageRating == _this.averageRating) &&
            (identical(other.totalReviews, _this.totalReviews) ||
                other.totalReviews == _this.totalReviews));
  }

  @override
  int get hashCode {
    final _this = this as Cleaner;
    return Object.hash(
        runtimeType,
        _this.id,
        _this.name,
        _this.rating,
        _this.jobsCompleted,
        _this.avatarUrl,
        _this.isOnline,
        _this.averageRating,
        _this.totalReviews);
  }

  @override
  String toString() {
    final _this = this as Cleaner;
    return 'Cleaner(id: ${_this.id}, name: ${_this.name}, rating: ${_this.rating}, jobsCompleted: ${_this.jobsCompleted}, avatarUrl: ${_this.avatarUrl}, isOnline: ${_this.isOnline}, averageRating: ${_this.averageRating}, totalReviews: ${_this.totalReviews})';
  }
}

/// @nodoc
abstract mixin class $CleanerCopyWith<$Res> {
  factory $CleanerCopyWith(Cleaner value, $Res Function(Cleaner) _then) =
      _$CleanerCopyWithImpl;
  @useResult
  $Res call(
      {String id,
      String name,
      double rating,
      int jobsCompleted,
      String avatarUrl,
      bool isOnline,
      double averageRating,
      int totalReviews});
}

/// @nodoc
class _$CleanerCopyWithImpl<$Res> implements $CleanerCopyWith<$Res> {
  _$CleanerCopyWithImpl(this._self, this._then);

  final Cleaner _self;
  final $Res Function(Cleaner) _then;

  /// Create a copy of Cleaner
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? id = null,
    Object? name = null,
    Object? rating = null,
    Object? jobsCompleted = null,
    Object? avatarUrl = null,
    Object? isOnline = null,
    Object? averageRating = null,
    Object? totalReviews = null,
  }) {
    return _then(Cleaner(
      id: null == id
          ? _self.id
          : id // ignore: cast_nullable_to_non_nullable
              as String,
      name: null == name
          ? _self.name
          : name // ignore: cast_nullable_to_non_nullable
              as String,
      rating: null == rating
          ? _self.rating
          : rating // ignore: cast_nullable_to_non_nullable
              as double,
      jobsCompleted: null == jobsCompleted
          ? _self.jobsCompleted
          : jobsCompleted // ignore: cast_nullable_to_non_nullable
              as int,
      avatarUrl: null == avatarUrl
          ? _self.avatarUrl
          : avatarUrl // ignore: cast_nullable_to_non_nullable
              as String,
      isOnline: null == isOnline
          ? _self.isOnline
          : isOnline // ignore: cast_nullable_to_non_nullable
              as bool,
      averageRating: null == averageRating
          ? _self.averageRating
          : averageRating // ignore: cast_nullable_to_non_nullable
              as double,
      totalReviews: null == totalReviews
          ? _self.totalReviews
          : totalReviews // ignore: cast_nullable_to_non_nullable
              as int,
    ));
  }
}

/// Adds pattern-matching-related methods to [Cleaner].
extension CleanerPatterns on Cleaner {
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
    TResult Function(_Cleaner value)? $default, {
    required TResult orElse(),
  }) {
    final _that = this;
    switch (_that) {
      case _Cleaner() when $default != null:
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
    TResult Function(_Cleaner value) $default,
  ) {
    final _that = this;
    switch (_that) {
      case _Cleaner():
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
    TResult? Function(_Cleaner value)? $default,
  ) {
    final _that = this;
    switch (_that) {
      case _Cleaner() when $default != null:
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
            double rating,
            int jobsCompleted,
            String avatarUrl,
            bool isOnline,
            double averageRating,
            int totalReviews)?
        $default, {
    required TResult orElse(),
  }) {
    final _that = this;
    switch (_that) {
      case _Cleaner() when $default != null:
        return $default(
            _that.id,
            _that.name,
            _that.rating,
            _that.jobsCompleted,
            _that.avatarUrl,
            _that.isOnline,
            _that.averageRating,
            _that.totalReviews);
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
            double rating,
            int jobsCompleted,
            String avatarUrl,
            bool isOnline,
            double averageRating,
            int totalReviews)
        $default,
  ) {
    final _that = this;
    switch (_that) {
      case _Cleaner():
        return $default(
            _that.id,
            _that.name,
            _that.rating,
            _that.jobsCompleted,
            _that.avatarUrl,
            _that.isOnline,
            _that.averageRating,
            _that.totalReviews);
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
            double rating,
            int jobsCompleted,
            String avatarUrl,
            bool isOnline,
            double averageRating,
            int totalReviews)?
        $default,
  ) {
    final _that = this;
    switch (_that) {
      case _Cleaner() when $default != null:
        return $default(
            _that.id,
            _that.name,
            _that.rating,
            _that.jobsCompleted,
            _that.avatarUrl,
            _that.isOnline,
            _that.averageRating,
            _that.totalReviews);
      case _:
        return null;
    }
  }
}

/// @nodoc

class _Cleaner extends Cleaner {
  const _Cleaner(
      {required this.id,
      required this.name,
      required this.rating,
      required this.jobsCompleted,
      required this.avatarUrl,
      required this.isOnline,
      this.averageRating = 0,
      this.totalReviews = 0})
      : super._();

  @override
  final String id;
  @override
  final String name;
  @override
  final double rating;
  @override
  final int jobsCompleted;
  @override
  final String avatarUrl;
  @override
  final bool isOnline;

  /// Rata-rata bintang dari ulasan pengguna (0 bila belum ada ulasan).
  /// Berbeda dari [rating] yang merupakan skor internal kualitas cleaner.
  @override
  @JsonKey()
  final double averageRating;

  /// Jumlah ulasan yang sudah masuk untuk cleaner ini.
  @override
  @JsonKey()
  final int totalReviews;

  /// Create a copy of Cleaner
  /// with the given fields replaced by the non-null parameter values.
  @override
  @JsonKey(includeFromJson: false, includeToJson: false)
  @pragma('vm:prefer-inline')
  _$CleanerCopyWith<_Cleaner> get copyWith =>
      __$CleanerCopyWithImpl<_Cleaner>(this, _$identity);

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is _Cleaner &&
            (identical(other.id, id) || other.id == id) &&
            (identical(other.name, name) || other.name == name) &&
            (identical(other.rating, rating) || other.rating == rating) &&
            (identical(other.jobsCompleted, jobsCompleted) ||
                other.jobsCompleted == jobsCompleted) &&
            (identical(other.avatarUrl, avatarUrl) ||
                other.avatarUrl == avatarUrl) &&
            (identical(other.isOnline, isOnline) ||
                other.isOnline == isOnline) &&
            (identical(other.averageRating, averageRating) ||
                other.averageRating == averageRating) &&
            (identical(other.totalReviews, totalReviews) ||
                other.totalReviews == totalReviews));
  }

  @override
  int get hashCode {
    return Object.hash(runtimeType, id, name, rating, jobsCompleted, avatarUrl,
        isOnline, averageRating, totalReviews);
  }

  @override
  String toString() {
    return 'Cleaner(id: $id, name: $name, rating: $rating, jobsCompleted: $jobsCompleted, avatarUrl: $avatarUrl, isOnline: $isOnline, averageRating: $averageRating, totalReviews: $totalReviews)';
  }
}

/// @nodoc
abstract mixin class _$CleanerCopyWith<$Res> implements $CleanerCopyWith<$Res> {
  factory _$CleanerCopyWith(_Cleaner value, $Res Function(_Cleaner) _then) =
      __$CleanerCopyWithImpl;
  @override
  @useResult
  $Res call(
      {String id,
      String name,
      double rating,
      int jobsCompleted,
      String avatarUrl,
      bool isOnline,
      double averageRating,
      int totalReviews});
}

/// @nodoc
class __$CleanerCopyWithImpl<$Res> implements _$CleanerCopyWith<$Res> {
  __$CleanerCopyWithImpl(this._self, this._then);

  final _Cleaner _self;
  final $Res Function(_Cleaner) _then;

  /// Create a copy of Cleaner
  /// with the given fields replaced by the non-null parameter values.
  @override
  @pragma('vm:prefer-inline')
  $Res call({
    Object? id = null,
    Object? name = null,
    Object? rating = null,
    Object? jobsCompleted = null,
    Object? avatarUrl = null,
    Object? isOnline = null,
    Object? averageRating = null,
    Object? totalReviews = null,
  }) {
    return _then(_Cleaner(
      id: null == id
          ? _self.id
          : id // ignore: cast_nullable_to_non_nullable
              as String,
      name: null == name
          ? _self.name
          : name // ignore: cast_nullable_to_non_nullable
              as String,
      rating: null == rating
          ? _self.rating
          : rating // ignore: cast_nullable_to_non_nullable
              as double,
      jobsCompleted: null == jobsCompleted
          ? _self.jobsCompleted
          : jobsCompleted // ignore: cast_nullable_to_non_nullable
              as int,
      avatarUrl: null == avatarUrl
          ? _self.avatarUrl
          : avatarUrl // ignore: cast_nullable_to_non_nullable
              as String,
      isOnline: null == isOnline
          ? _self.isOnline
          : isOnline // ignore: cast_nullable_to_non_nullable
              as bool,
      averageRating: null == averageRating
          ? _self.averageRating
          : averageRating // ignore: cast_nullable_to_non_nullable
              as double,
      totalReviews: null == totalReviews
          ? _self.totalReviews
          : totalReviews // ignore: cast_nullable_to_non_nullable
              as int,
    ));
  }
}

/// @nodoc
mixin _$ChecklistItem {
  String get id;
  String get name;
  bool get isCompleted;

  /// Create a copy of ChecklistItem
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  @pragma('vm:prefer-inline')
  $ChecklistItemCopyWith<ChecklistItem> get copyWith =>
      _$ChecklistItemCopyWithImpl<ChecklistItem>(
          this as ChecklistItem, _$identity);

  @override
  bool operator ==(Object other) {
    final _this = this as ChecklistItem;
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is ChecklistItem &&
            (identical(other.id, _this.id) || other.id == _this.id) &&
            (identical(other.name, _this.name) || other.name == _this.name) &&
            (identical(other.isCompleted, _this.isCompleted) ||
                other.isCompleted == _this.isCompleted));
  }

  @override
  int get hashCode {
    final _this = this as ChecklistItem;
    return Object.hash(runtimeType, _this.id, _this.name, _this.isCompleted);
  }

  @override
  String toString() {
    final _this = this as ChecklistItem;
    return 'ChecklistItem(id: ${_this.id}, name: ${_this.name}, isCompleted: ${_this.isCompleted})';
  }
}

/// @nodoc
abstract mixin class $ChecklistItemCopyWith<$Res> {
  factory $ChecklistItemCopyWith(
          ChecklistItem value, $Res Function(ChecklistItem) _then) =
      _$ChecklistItemCopyWithImpl;
  @useResult
  $Res call({String id, String name, bool isCompleted});
}

/// @nodoc
class _$ChecklistItemCopyWithImpl<$Res>
    implements $ChecklistItemCopyWith<$Res> {
  _$ChecklistItemCopyWithImpl(this._self, this._then);

  final ChecklistItem _self;
  final $Res Function(ChecklistItem) _then;

  /// Create a copy of ChecklistItem
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? id = null,
    Object? name = null,
    Object? isCompleted = null,
  }) {
    return _then(ChecklistItem(
      id: null == id
          ? _self.id
          : id // ignore: cast_nullable_to_non_nullable
              as String,
      name: null == name
          ? _self.name
          : name // ignore: cast_nullable_to_non_nullable
              as String,
      isCompleted: null == isCompleted
          ? _self.isCompleted
          : isCompleted // ignore: cast_nullable_to_non_nullable
              as bool,
    ));
  }
}

/// Adds pattern-matching-related methods to [ChecklistItem].
extension ChecklistItemPatterns on ChecklistItem {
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
    TResult Function(_ChecklistItem value)? $default, {
    required TResult orElse(),
  }) {
    final _that = this;
    switch (_that) {
      case _ChecklistItem() when $default != null:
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
    TResult Function(_ChecklistItem value) $default,
  ) {
    final _that = this;
    switch (_that) {
      case _ChecklistItem():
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
    TResult? Function(_ChecklistItem value)? $default,
  ) {
    final _that = this;
    switch (_that) {
      case _ChecklistItem() when $default != null:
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
    TResult Function(String id, String name, bool isCompleted)? $default, {
    required TResult orElse(),
  }) {
    final _that = this;
    switch (_that) {
      case _ChecklistItem() when $default != null:
        return $default(_that.id, _that.name, _that.isCompleted);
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
    TResult Function(String id, String name, bool isCompleted) $default,
  ) {
    final _that = this;
    switch (_that) {
      case _ChecklistItem():
        return $default(_that.id, _that.name, _that.isCompleted);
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
    TResult? Function(String id, String name, bool isCompleted)? $default,
  ) {
    final _that = this;
    switch (_that) {
      case _ChecklistItem() when $default != null:
        return $default(_that.id, _that.name, _that.isCompleted);
      case _:
        return null;
    }
  }
}

/// @nodoc

class _ChecklistItem implements ChecklistItem {
  const _ChecklistItem(
      {required this.id, required this.name, required this.isCompleted});

  @override
  final String id;
  @override
  final String name;
  @override
  final bool isCompleted;

  /// Create a copy of ChecklistItem
  /// with the given fields replaced by the non-null parameter values.
  @override
  @JsonKey(includeFromJson: false, includeToJson: false)
  @pragma('vm:prefer-inline')
  _$ChecklistItemCopyWith<_ChecklistItem> get copyWith =>
      __$ChecklistItemCopyWithImpl<_ChecklistItem>(this, _$identity);

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is _ChecklistItem &&
            (identical(other.id, id) || other.id == id) &&
            (identical(other.name, name) || other.name == name) &&
            (identical(other.isCompleted, isCompleted) ||
                other.isCompleted == isCompleted));
  }

  @override
  int get hashCode {
    return Object.hash(runtimeType, id, name, isCompleted);
  }

  @override
  String toString() {
    return 'ChecklistItem(id: $id, name: $name, isCompleted: $isCompleted)';
  }
}

/// @nodoc
abstract mixin class _$ChecklistItemCopyWith<$Res>
    implements $ChecklistItemCopyWith<$Res> {
  factory _$ChecklistItemCopyWith(
          _ChecklistItem value, $Res Function(_ChecklistItem) _then) =
      __$ChecklistItemCopyWithImpl;
  @override
  @useResult
  $Res call({String id, String name, bool isCompleted});
}

/// @nodoc
class __$ChecklistItemCopyWithImpl<$Res>
    implements _$ChecklistItemCopyWith<$Res> {
  __$ChecklistItemCopyWithImpl(this._self, this._then);

  final _ChecklistItem _self;
  final $Res Function(_ChecklistItem) _then;

  /// Create a copy of ChecklistItem
  /// with the given fields replaced by the non-null parameter values.
  @override
  @pragma('vm:prefer-inline')
  $Res call({
    Object? id = null,
    Object? name = null,
    Object? isCompleted = null,
  }) {
    return _then(_ChecklistItem(
      id: null == id
          ? _self.id
          : id // ignore: cast_nullable_to_non_nullable
              as String,
      name: null == name
          ? _self.name
          : name // ignore: cast_nullable_to_non_nullable
              as String,
      isCompleted: null == isCompleted
          ? _self.isCompleted
          : isCompleted // ignore: cast_nullable_to_non_nullable
              as bool,
    ));
  }
}

/// @nodoc
mixin _$Booking {
  String get id;
  String get serviceName;
  String get placeType;
  String get placeSize;
  DateTime get scheduledAt;
  int get totalPrice;
  BookingStatus get status;
  Cleaner get cleaner;
  List<ChecklistItem> get checklist;
  List<Addon> get addons;

  /// Create a copy of Booking
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  @pragma('vm:prefer-inline')
  $BookingCopyWith<Booking> get copyWith =>
      _$BookingCopyWithImpl<Booking>(this as Booking, _$identity);

  @override
  bool operator ==(Object other) {
    final _this = this as Booking;
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is Booking &&
            (identical(other.id, _this.id) || other.id == _this.id) &&
            (identical(other.serviceName, _this.serviceName) ||
                other.serviceName == _this.serviceName) &&
            (identical(other.placeType, _this.placeType) ||
                other.placeType == _this.placeType) &&
            (identical(other.placeSize, _this.placeSize) ||
                other.placeSize == _this.placeSize) &&
            (identical(other.scheduledAt, _this.scheduledAt) ||
                other.scheduledAt == _this.scheduledAt) &&
            (identical(other.totalPrice, _this.totalPrice) ||
                other.totalPrice == _this.totalPrice) &&
            (identical(other.status, _this.status) ||
                other.status == _this.status) &&
            (identical(other.cleaner, _this.cleaner) ||
                other.cleaner == _this.cleaner) &&
            const DeepCollectionEquality()
                .equals(other.checklist, _this.checklist) &&
            const DeepCollectionEquality().equals(other.addons, _this.addons));
  }

  @override
  int get hashCode {
    final _this = this as Booking;
    return Object.hash(
        runtimeType,
        _this.id,
        _this.serviceName,
        _this.placeType,
        _this.placeSize,
        _this.scheduledAt,
        _this.totalPrice,
        _this.status,
        _this.cleaner,
        const DeepCollectionEquality().hash(_this.checklist),
        const DeepCollectionEquality().hash(_this.addons));
  }

  @override
  String toString() {
    final _this = this as Booking;
    return 'Booking(id: ${_this.id}, serviceName: ${_this.serviceName}, placeType: ${_this.placeType}, placeSize: ${_this.placeSize}, scheduledAt: ${_this.scheduledAt}, totalPrice: ${_this.totalPrice}, status: ${_this.status}, cleaner: ${_this.cleaner}, checklist: ${_this.checklist}, addons: ${_this.addons})';
  }
}

/// @nodoc
abstract mixin class $BookingCopyWith<$Res> {
  factory $BookingCopyWith(Booking value, $Res Function(Booking) _then) =
      _$BookingCopyWithImpl;
  @useResult
  $Res call(
      {String id,
      String serviceName,
      String placeType,
      String placeSize,
      DateTime scheduledAt,
      int totalPrice,
      BookingStatus status,
      Cleaner cleaner,
      List<ChecklistItem> checklist,
      List<Addon> addons});

  $BookingStatusCopyWith<$Res> get status;
  $CleanerCopyWith<$Res> get cleaner;
}

/// @nodoc
class _$BookingCopyWithImpl<$Res> implements $BookingCopyWith<$Res> {
  _$BookingCopyWithImpl(this._self, this._then);

  final Booking _self;
  final $Res Function(Booking) _then;

  /// Create a copy of Booking
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? id = null,
    Object? serviceName = null,
    Object? placeType = null,
    Object? placeSize = null,
    Object? scheduledAt = null,
    Object? totalPrice = null,
    Object? status = null,
    Object? cleaner = null,
    Object? checklist = null,
    Object? addons = null,
  }) {
    return _then(Booking(
      id: null == id
          ? _self.id
          : id // ignore: cast_nullable_to_non_nullable
              as String,
      serviceName: null == serviceName
          ? _self.serviceName
          : serviceName // ignore: cast_nullable_to_non_nullable
              as String,
      placeType: null == placeType
          ? _self.placeType
          : placeType // ignore: cast_nullable_to_non_nullable
              as String,
      placeSize: null == placeSize
          ? _self.placeSize
          : placeSize // ignore: cast_nullable_to_non_nullable
              as String,
      scheduledAt: null == scheduledAt
          ? _self.scheduledAt
          : scheduledAt // ignore: cast_nullable_to_non_nullable
              as DateTime,
      totalPrice: null == totalPrice
          ? _self.totalPrice
          : totalPrice // ignore: cast_nullable_to_non_nullable
              as int,
      status: null == status
          ? _self.status
          : status // ignore: cast_nullable_to_non_nullable
              as BookingStatus,
      cleaner: null == cleaner
          ? _self.cleaner
          : cleaner // ignore: cast_nullable_to_non_nullable
              as Cleaner,
      checklist: null == checklist
          ? _self.checklist
          : checklist // ignore: cast_nullable_to_non_nullable
              as List<ChecklistItem>,
      addons: null == addons
          ? _self.addons
          : addons // ignore: cast_nullable_to_non_nullable
              as List<Addon>,
    ));
  }

  /// Create a copy of Booking
  /// with the given fields replaced by the non-null parameter values.
  @override
  @pragma('vm:prefer-inline')
  $BookingStatusCopyWith<$Res> get status {
    return $BookingStatusCopyWith<$Res>(_self.status, (value) {
      return _then(_self.copyWith(status: value));
    });
  }

  /// Create a copy of Booking
  /// with the given fields replaced by the non-null parameter values.
  @override
  @pragma('vm:prefer-inline')
  $CleanerCopyWith<$Res> get cleaner {
    return $CleanerCopyWith<$Res>(_self.cleaner, (value) {
      return _then(_self.copyWith(cleaner: value));
    });
  }
}

/// Adds pattern-matching-related methods to [Booking].
extension BookingPatterns on Booking {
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
    TResult Function(_Booking value)? $default, {
    required TResult orElse(),
  }) {
    final _that = this;
    switch (_that) {
      case _Booking() when $default != null:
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
    TResult Function(_Booking value) $default,
  ) {
    final _that = this;
    switch (_that) {
      case _Booking():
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
    TResult? Function(_Booking value)? $default,
  ) {
    final _that = this;
    switch (_that) {
      case _Booking() when $default != null:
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
            String serviceName,
            String placeType,
            String placeSize,
            DateTime scheduledAt,
            int totalPrice,
            BookingStatus status,
            Cleaner cleaner,
            List<ChecklistItem> checklist,
            List<Addon> addons)?
        $default, {
    required TResult orElse(),
  }) {
    final _that = this;
    switch (_that) {
      case _Booking() when $default != null:
        return $default(
            _that.id,
            _that.serviceName,
            _that.placeType,
            _that.placeSize,
            _that.scheduledAt,
            _that.totalPrice,
            _that.status,
            _that.cleaner,
            _that.checklist,
            _that.addons);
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
            String serviceName,
            String placeType,
            String placeSize,
            DateTime scheduledAt,
            int totalPrice,
            BookingStatus status,
            Cleaner cleaner,
            List<ChecklistItem> checklist,
            List<Addon> addons)
        $default,
  ) {
    final _that = this;
    switch (_that) {
      case _Booking():
        return $default(
            _that.id,
            _that.serviceName,
            _that.placeType,
            _that.placeSize,
            _that.scheduledAt,
            _that.totalPrice,
            _that.status,
            _that.cleaner,
            _that.checklist,
            _that.addons);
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
            String serviceName,
            String placeType,
            String placeSize,
            DateTime scheduledAt,
            int totalPrice,
            BookingStatus status,
            Cleaner cleaner,
            List<ChecklistItem> checklist,
            List<Addon> addons)?
        $default,
  ) {
    final _that = this;
    switch (_that) {
      case _Booking() when $default != null:
        return $default(
            _that.id,
            _that.serviceName,
            _that.placeType,
            _that.placeSize,
            _that.scheduledAt,
            _that.totalPrice,
            _that.status,
            _that.cleaner,
            _that.checklist,
            _that.addons);
      case _:
        return null;
    }
  }
}

/// @nodoc

class _Booking implements Booking {
  const _Booking(
      {required this.id,
      required this.serviceName,
      required this.placeType,
      required this.placeSize,
      required this.scheduledAt,
      required this.totalPrice,
      required this.status,
      required this.cleaner,
      required List<ChecklistItem> checklist,
      required List<Addon> addons})
      : _checklist = checklist,
        _addons = addons;

  @override
  final String id;
  @override
  final String serviceName;
  @override
  final String placeType;
  @override
  final String placeSize;
  @override
  final DateTime scheduledAt;
  @override
  final int totalPrice;
  @override
  final BookingStatus status;
  @override
  final Cleaner cleaner;
  final List<ChecklistItem> _checklist;
  @override
  List<ChecklistItem> get checklist {
    if (_checklist is EqualUnmodifiableListView) return _checklist;
    // ignore: implicit_dynamic_type
    return EqualUnmodifiableListView(_checklist);
  }

  final List<Addon> _addons;
  @override
  List<Addon> get addons {
    if (_addons is EqualUnmodifiableListView) return _addons;
    // ignore: implicit_dynamic_type
    return EqualUnmodifiableListView(_addons);
  }

  /// Create a copy of Booking
  /// with the given fields replaced by the non-null parameter values.
  @override
  @JsonKey(includeFromJson: false, includeToJson: false)
  @pragma('vm:prefer-inline')
  _$BookingCopyWith<_Booking> get copyWith =>
      __$BookingCopyWithImpl<_Booking>(this, _$identity);

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is _Booking &&
            (identical(other.id, id) || other.id == id) &&
            (identical(other.serviceName, serviceName) ||
                other.serviceName == serviceName) &&
            (identical(other.placeType, placeType) ||
                other.placeType == placeType) &&
            (identical(other.placeSize, placeSize) ||
                other.placeSize == placeSize) &&
            (identical(other.scheduledAt, scheduledAt) ||
                other.scheduledAt == scheduledAt) &&
            (identical(other.totalPrice, totalPrice) ||
                other.totalPrice == totalPrice) &&
            (identical(other.status, status) || other.status == status) &&
            (identical(other.cleaner, cleaner) || other.cleaner == cleaner) &&
            const DeepCollectionEquality()
                .equals(other.checklist, _checklist) &&
            const DeepCollectionEquality().equals(other.addons, _addons));
  }

  @override
  int get hashCode {
    return Object.hash(
        runtimeType,
        id,
        serviceName,
        placeType,
        placeSize,
        scheduledAt,
        totalPrice,
        status,
        cleaner,
        const DeepCollectionEquality().hash(_checklist),
        const DeepCollectionEquality().hash(_addons));
  }

  @override
  String toString() {
    return 'Booking(id: $id, serviceName: $serviceName, placeType: $placeType, placeSize: $placeSize, scheduledAt: $scheduledAt, totalPrice: $totalPrice, status: $status, cleaner: $cleaner, checklist: $checklist, addons: $addons)';
  }
}

/// @nodoc
abstract mixin class _$BookingCopyWith<$Res> implements $BookingCopyWith<$Res> {
  factory _$BookingCopyWith(_Booking value, $Res Function(_Booking) _then) =
      __$BookingCopyWithImpl;
  @override
  @useResult
  $Res call(
      {String id,
      String serviceName,
      String placeType,
      String placeSize,
      DateTime scheduledAt,
      int totalPrice,
      BookingStatus status,
      Cleaner cleaner,
      List<ChecklistItem> checklist,
      List<Addon> addons});

  @override
  $BookingStatusCopyWith<$Res> get status;
  @override
  $CleanerCopyWith<$Res> get cleaner;
}

/// @nodoc
class __$BookingCopyWithImpl<$Res> implements _$BookingCopyWith<$Res> {
  __$BookingCopyWithImpl(this._self, this._then);

  final _Booking _self;
  final $Res Function(_Booking) _then;

  /// Create a copy of Booking
  /// with the given fields replaced by the non-null parameter values.
  @override
  @pragma('vm:prefer-inline')
  $Res call({
    Object? id = null,
    Object? serviceName = null,
    Object? placeType = null,
    Object? placeSize = null,
    Object? scheduledAt = null,
    Object? totalPrice = null,
    Object? status = null,
    Object? cleaner = null,
    Object? checklist = null,
    Object? addons = null,
  }) {
    return _then(_Booking(
      id: null == id
          ? _self.id
          : id // ignore: cast_nullable_to_non_nullable
              as String,
      serviceName: null == serviceName
          ? _self.serviceName
          : serviceName // ignore: cast_nullable_to_non_nullable
              as String,
      placeType: null == placeType
          ? _self.placeType
          : placeType // ignore: cast_nullable_to_non_nullable
              as String,
      placeSize: null == placeSize
          ? _self.placeSize
          : placeSize // ignore: cast_nullable_to_non_nullable
              as String,
      scheduledAt: null == scheduledAt
          ? _self.scheduledAt
          : scheduledAt // ignore: cast_nullable_to_non_nullable
              as DateTime,
      totalPrice: null == totalPrice
          ? _self.totalPrice
          : totalPrice // ignore: cast_nullable_to_non_nullable
              as int,
      status: null == status
          ? _self.status
          : status // ignore: cast_nullable_to_non_nullable
              as BookingStatus,
      cleaner: null == cleaner
          ? _self.cleaner
          : cleaner // ignore: cast_nullable_to_non_nullable
              as Cleaner,
      checklist: null == checklist
          ? _self._checklist
          : checklist // ignore: cast_nullable_to_non_nullable
              as List<ChecklistItem>,
      addons: null == addons
          ? _self._addons
          : addons // ignore: cast_nullable_to_non_nullable
              as List<Addon>,
    ));
  }

  /// Create a copy of Booking
  /// with the given fields replaced by the non-null parameter values.
  @override
  @pragma('vm:prefer-inline')
  $BookingStatusCopyWith<$Res> get status {
    return $BookingStatusCopyWith<$Res>(_self.status, (value) {
      return _then(_self.copyWith(status: value));
    });
  }

  /// Create a copy of Booking
  /// with the given fields replaced by the non-null parameter values.
  @override
  @pragma('vm:prefer-inline')
  $CleanerCopyWith<$Res> get cleaner {
    return $CleanerCopyWith<$Res>(_self.cleaner, (value) {
      return _then(_self.copyWith(cleaner: value));
    });
  }
}

/// @nodoc
mixin _$TimeSlot {
  String get id;
  DateTime get dateTime;
  bool get isAvailable;

  /// Create a copy of TimeSlot
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  @pragma('vm:prefer-inline')
  $TimeSlotCopyWith<TimeSlot> get copyWith =>
      _$TimeSlotCopyWithImpl<TimeSlot>(this as TimeSlot, _$identity);

  @override
  bool operator ==(Object other) {
    final _this = this as TimeSlot;
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is TimeSlot &&
            (identical(other.id, _this.id) || other.id == _this.id) &&
            (identical(other.dateTime, _this.dateTime) ||
                other.dateTime == _this.dateTime) &&
            (identical(other.isAvailable, _this.isAvailable) ||
                other.isAvailable == _this.isAvailable));
  }

  @override
  int get hashCode {
    final _this = this as TimeSlot;
    return Object.hash(
        runtimeType, _this.id, _this.dateTime, _this.isAvailable);
  }

  @override
  String toString() {
    final _this = this as TimeSlot;
    return 'TimeSlot(id: ${_this.id}, dateTime: ${_this.dateTime}, isAvailable: ${_this.isAvailable})';
  }
}

/// @nodoc
abstract mixin class $TimeSlotCopyWith<$Res> {
  factory $TimeSlotCopyWith(TimeSlot value, $Res Function(TimeSlot) _then) =
      _$TimeSlotCopyWithImpl;
  @useResult
  $Res call({String id, DateTime dateTime, bool isAvailable});
}

/// @nodoc
class _$TimeSlotCopyWithImpl<$Res> implements $TimeSlotCopyWith<$Res> {
  _$TimeSlotCopyWithImpl(this._self, this._then);

  final TimeSlot _self;
  final $Res Function(TimeSlot) _then;

  /// Create a copy of TimeSlot
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? id = null,
    Object? dateTime = null,
    Object? isAvailable = null,
  }) {
    return _then(TimeSlot(
      id: null == id
          ? _self.id
          : id // ignore: cast_nullable_to_non_nullable
              as String,
      dateTime: null == dateTime
          ? _self.dateTime
          : dateTime // ignore: cast_nullable_to_non_nullable
              as DateTime,
      isAvailable: null == isAvailable
          ? _self.isAvailable
          : isAvailable // ignore: cast_nullable_to_non_nullable
              as bool,
    ));
  }
}

/// Adds pattern-matching-related methods to [TimeSlot].
extension TimeSlotPatterns on TimeSlot {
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
    TResult Function(_TimeSlot value)? $default, {
    required TResult orElse(),
  }) {
    final _that = this;
    switch (_that) {
      case _TimeSlot() when $default != null:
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
    TResult Function(_TimeSlot value) $default,
  ) {
    final _that = this;
    switch (_that) {
      case _TimeSlot():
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
    TResult? Function(_TimeSlot value)? $default,
  ) {
    final _that = this;
    switch (_that) {
      case _TimeSlot() when $default != null:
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
    TResult Function(String id, DateTime dateTime, bool isAvailable)?
        $default, {
    required TResult orElse(),
  }) {
    final _that = this;
    switch (_that) {
      case _TimeSlot() when $default != null:
        return $default(_that.id, _that.dateTime, _that.isAvailable);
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
    TResult Function(String id, DateTime dateTime, bool isAvailable) $default,
  ) {
    final _that = this;
    switch (_that) {
      case _TimeSlot():
        return $default(_that.id, _that.dateTime, _that.isAvailable);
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
    TResult? Function(String id, DateTime dateTime, bool isAvailable)? $default,
  ) {
    final _that = this;
    switch (_that) {
      case _TimeSlot() when $default != null:
        return $default(_that.id, _that.dateTime, _that.isAvailable);
      case _:
        return null;
    }
  }
}

/// @nodoc

class _TimeSlot implements TimeSlot {
  const _TimeSlot(
      {required this.id, required this.dateTime, required this.isAvailable});

  @override
  final String id;
  @override
  final DateTime dateTime;
  @override
  final bool isAvailable;

  /// Create a copy of TimeSlot
  /// with the given fields replaced by the non-null parameter values.
  @override
  @JsonKey(includeFromJson: false, includeToJson: false)
  @pragma('vm:prefer-inline')
  _$TimeSlotCopyWith<_TimeSlot> get copyWith =>
      __$TimeSlotCopyWithImpl<_TimeSlot>(this, _$identity);

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is _TimeSlot &&
            (identical(other.id, id) || other.id == id) &&
            (identical(other.dateTime, dateTime) ||
                other.dateTime == dateTime) &&
            (identical(other.isAvailable, isAvailable) ||
                other.isAvailable == isAvailable));
  }

  @override
  int get hashCode {
    return Object.hash(runtimeType, id, dateTime, isAvailable);
  }

  @override
  String toString() {
    return 'TimeSlot(id: $id, dateTime: $dateTime, isAvailable: $isAvailable)';
  }
}

/// @nodoc
abstract mixin class _$TimeSlotCopyWith<$Res>
    implements $TimeSlotCopyWith<$Res> {
  factory _$TimeSlotCopyWith(_TimeSlot value, $Res Function(_TimeSlot) _then) =
      __$TimeSlotCopyWithImpl;
  @override
  @useResult
  $Res call({String id, DateTime dateTime, bool isAvailable});
}

/// @nodoc
class __$TimeSlotCopyWithImpl<$Res> implements _$TimeSlotCopyWith<$Res> {
  __$TimeSlotCopyWithImpl(this._self, this._then);

  final _TimeSlot _self;
  final $Res Function(_TimeSlot) _then;

  /// Create a copy of TimeSlot
  /// with the given fields replaced by the non-null parameter values.
  @override
  @pragma('vm:prefer-inline')
  $Res call({
    Object? id = null,
    Object? dateTime = null,
    Object? isAvailable = null,
  }) {
    return _then(_TimeSlot(
      id: null == id
          ? _self.id
          : id // ignore: cast_nullable_to_non_nullable
              as String,
      dateTime: null == dateTime
          ? _self.dateTime
          : dateTime // ignore: cast_nullable_to_non_nullable
              as DateTime,
      isAvailable: null == isAvailable
          ? _self.isAvailable
          : isAvailable // ignore: cast_nullable_to_non_nullable
              as bool,
    ));
  }
}

/// @nodoc
mixin _$PaymentMethod {
  String get id;
  String get name;
  String get description;
  String get iconPath;

  /// Create a copy of PaymentMethod
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  @pragma('vm:prefer-inline')
  $PaymentMethodCopyWith<PaymentMethod> get copyWith =>
      _$PaymentMethodCopyWithImpl<PaymentMethod>(
          this as PaymentMethod, _$identity);

  @override
  bool operator ==(Object other) {
    final _this = this as PaymentMethod;
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is PaymentMethod &&
            (identical(other.id, _this.id) || other.id == _this.id) &&
            (identical(other.name, _this.name) || other.name == _this.name) &&
            (identical(other.description, _this.description) ||
                other.description == _this.description) &&
            (identical(other.iconPath, _this.iconPath) ||
                other.iconPath == _this.iconPath));
  }

  @override
  int get hashCode {
    final _this = this as PaymentMethod;
    return Object.hash(
        runtimeType, _this.id, _this.name, _this.description, _this.iconPath);
  }

  @override
  String toString() {
    final _this = this as PaymentMethod;
    return 'PaymentMethod(id: ${_this.id}, name: ${_this.name}, description: ${_this.description}, iconPath: ${_this.iconPath})';
  }
}

/// @nodoc
abstract mixin class $PaymentMethodCopyWith<$Res> {
  factory $PaymentMethodCopyWith(
          PaymentMethod value, $Res Function(PaymentMethod) _then) =
      _$PaymentMethodCopyWithImpl;
  @useResult
  $Res call({String id, String name, String description, String iconPath});
}

/// @nodoc
class _$PaymentMethodCopyWithImpl<$Res>
    implements $PaymentMethodCopyWith<$Res> {
  _$PaymentMethodCopyWithImpl(this._self, this._then);

  final PaymentMethod _self;
  final $Res Function(PaymentMethod) _then;

  /// Create a copy of PaymentMethod
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? id = null,
    Object? name = null,
    Object? description = null,
    Object? iconPath = null,
  }) {
    return _then(_self.copyWith(
      id: null == id
          ? _self.id
          : id // ignore: cast_nullable_to_non_nullable
              as String,
      name: null == name
          ? _self.name
          : name // ignore: cast_nullable_to_non_nullable
              as String,
      description: null == description
          ? _self.description
          : description // ignore: cast_nullable_to_non_nullable
              as String,
      iconPath: null == iconPath
          ? _self.iconPath
          : iconPath // ignore: cast_nullable_to_non_nullable
              as String,
    ));
  }
}

/// Adds pattern-matching-related methods to [PaymentMethod].
extension PaymentMethodPatterns on PaymentMethod {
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
  TResult maybeMap<TResult extends Object?>({
    TResult Function(EWallet value)? ewallet,
    TResult Function(VirtualAccount value)? virtualAccount,
    TResult Function(Qris value)? qris,
    required TResult orElse(),
  }) {
    final _that = this;
    switch (_that) {
      case EWallet() when ewallet != null:
        return ewallet(_that);
      case VirtualAccount() when virtualAccount != null:
        return virtualAccount(_that);
      case Qris() when qris != null:
        return qris(_that);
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
  TResult map<TResult extends Object?>({
    required TResult Function(EWallet value) ewallet,
    required TResult Function(VirtualAccount value) virtualAccount,
    required TResult Function(Qris value) qris,
  }) {
    final _that = this;
    switch (_that) {
      case EWallet():
        return ewallet(_that);
      case VirtualAccount():
        return virtualAccount(_that);
      case Qris():
        return qris(_that);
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
  TResult? mapOrNull<TResult extends Object?>({
    TResult? Function(EWallet value)? ewallet,
    TResult? Function(VirtualAccount value)? virtualAccount,
    TResult? Function(Qris value)? qris,
  }) {
    final _that = this;
    switch (_that) {
      case EWallet() when ewallet != null:
        return ewallet(_that);
      case VirtualAccount() when virtualAccount != null:
        return virtualAccount(_that);
      case Qris() when qris != null:
        return qris(_that);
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
  TResult maybeWhen<TResult extends Object?>({
    TResult Function(String id, String name, String description,
            String iconPath, List<String> providers)?
        ewallet,
    TResult Function(String id, String name, String description,
            String iconPath, List<String> banks)?
        virtualAccount,
    TResult Function(
            String id, String name, String description, String iconPath)?
        qris,
    required TResult orElse(),
  }) {
    final _that = this;
    switch (_that) {
      case EWallet() when ewallet != null:
        return ewallet(_that.id, _that.name, _that.description, _that.iconPath,
            _that.providers);
      case VirtualAccount() when virtualAccount != null:
        return virtualAccount(_that.id, _that.name, _that.description,
            _that.iconPath, _that.banks);
      case Qris() when qris != null:
        return qris(_that.id, _that.name, _that.description, _that.iconPath);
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
  TResult when<TResult extends Object?>({
    required TResult Function(String id, String name, String description,
            String iconPath, List<String> providers)
        ewallet,
    required TResult Function(String id, String name, String description,
            String iconPath, List<String> banks)
        virtualAccount,
    required TResult Function(
            String id, String name, String description, String iconPath)
        qris,
  }) {
    final _that = this;
    switch (_that) {
      case EWallet():
        return ewallet(_that.id, _that.name, _that.description, _that.iconPath,
            _that.providers);
      case VirtualAccount():
        return virtualAccount(_that.id, _that.name, _that.description,
            _that.iconPath, _that.banks);
      case Qris():
        return qris(_that.id, _that.name, _that.description, _that.iconPath);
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
  TResult? whenOrNull<TResult extends Object?>({
    TResult? Function(String id, String name, String description,
            String iconPath, List<String> providers)?
        ewallet,
    TResult? Function(String id, String name, String description,
            String iconPath, List<String> banks)?
        virtualAccount,
    TResult? Function(
            String id, String name, String description, String iconPath)?
        qris,
  }) {
    final _that = this;
    switch (_that) {
      case EWallet() when ewallet != null:
        return ewallet(_that.id, _that.name, _that.description, _that.iconPath,
            _that.providers);
      case VirtualAccount() when virtualAccount != null:
        return virtualAccount(_that.id, _that.name, _that.description,
            _that.iconPath, _that.banks);
      case Qris() when qris != null:
        return qris(_that.id, _that.name, _that.description, _that.iconPath);
      case _:
        return null;
    }
  }
}

/// @nodoc

class EWallet implements PaymentMethod {
  const EWallet(
      {required this.id,
      required this.name,
      required this.description,
      required this.iconPath,
      required List<String> providers})
      : _providers = providers;

  @override
  final String id;
  @override
  final String name;
  @override
  final String description;
  @override
  final String iconPath;
  final List<String> _providers;
  List<String> get providers {
    if (_providers is EqualUnmodifiableListView) return _providers;
    // ignore: implicit_dynamic_type
    return EqualUnmodifiableListView(_providers);
  }

  /// Create a copy of PaymentMethod
  /// with the given fields replaced by the non-null parameter values.
  @override
  @JsonKey(includeFromJson: false, includeToJson: false)
  @pragma('vm:prefer-inline')
  $EWalletCopyWith<EWallet> get copyWith =>
      _$EWalletCopyWithImpl<EWallet>(this, _$identity);

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is EWallet &&
            (identical(other.id, id) || other.id == id) &&
            (identical(other.name, name) || other.name == name) &&
            (identical(other.description, description) ||
                other.description == description) &&
            (identical(other.iconPath, iconPath) ||
                other.iconPath == iconPath) &&
            const DeepCollectionEquality().equals(other.providers, _providers));
  }

  @override
  int get hashCode {
    return Object.hash(runtimeType, id, name, description, iconPath,
        const DeepCollectionEquality().hash(_providers));
  }

  @override
  String toString() {
    return 'PaymentMethod.ewallet(id: $id, name: $name, description: $description, iconPath: $iconPath, providers: $providers)';
  }
}

/// @nodoc
abstract mixin class $EWalletCopyWith<$Res>
    implements $PaymentMethodCopyWith<$Res> {
  factory $EWalletCopyWith(EWallet value, $Res Function(EWallet) _then) =
      _$EWalletCopyWithImpl;
  @override
  @useResult
  $Res call(
      {String id,
      String name,
      String description,
      String iconPath,
      List<String> providers});
}

/// @nodoc
class _$EWalletCopyWithImpl<$Res> implements $EWalletCopyWith<$Res> {
  _$EWalletCopyWithImpl(this._self, this._then);

  final EWallet _self;
  final $Res Function(EWallet) _then;

  /// Create a copy of PaymentMethod
  /// with the given fields replaced by the non-null parameter values.
  @override
  @pragma('vm:prefer-inline')
  $Res call({
    Object? id = null,
    Object? name = null,
    Object? description = null,
    Object? iconPath = null,
    Object? providers = null,
  }) {
    return _then(EWallet(
      id: null == id
          ? _self.id
          : id // ignore: cast_nullable_to_non_nullable
              as String,
      name: null == name
          ? _self.name
          : name // ignore: cast_nullable_to_non_nullable
              as String,
      description: null == description
          ? _self.description
          : description // ignore: cast_nullable_to_non_nullable
              as String,
      iconPath: null == iconPath
          ? _self.iconPath
          : iconPath // ignore: cast_nullable_to_non_nullable
              as String,
      providers: null == providers
          ? _self._providers
          : providers // ignore: cast_nullable_to_non_nullable
              as List<String>,
    ));
  }
}

/// @nodoc

class VirtualAccount implements PaymentMethod {
  const VirtualAccount(
      {required this.id,
      required this.name,
      required this.description,
      required this.iconPath,
      required List<String> banks})
      : _banks = banks;

  @override
  final String id;
  @override
  final String name;
  @override
  final String description;
  @override
  final String iconPath;
  final List<String> _banks;
  List<String> get banks {
    if (_banks is EqualUnmodifiableListView) return _banks;
    // ignore: implicit_dynamic_type
    return EqualUnmodifiableListView(_banks);
  }

  /// Create a copy of PaymentMethod
  /// with the given fields replaced by the non-null parameter values.
  @override
  @JsonKey(includeFromJson: false, includeToJson: false)
  @pragma('vm:prefer-inline')
  $VirtualAccountCopyWith<VirtualAccount> get copyWith =>
      _$VirtualAccountCopyWithImpl<VirtualAccount>(this, _$identity);

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is VirtualAccount &&
            (identical(other.id, id) || other.id == id) &&
            (identical(other.name, name) || other.name == name) &&
            (identical(other.description, description) ||
                other.description == description) &&
            (identical(other.iconPath, iconPath) ||
                other.iconPath == iconPath) &&
            const DeepCollectionEquality().equals(other.banks, _banks));
  }

  @override
  int get hashCode {
    return Object.hash(runtimeType, id, name, description, iconPath,
        const DeepCollectionEquality().hash(_banks));
  }

  @override
  String toString() {
    return 'PaymentMethod.virtualAccount(id: $id, name: $name, description: $description, iconPath: $iconPath, banks: $banks)';
  }
}

/// @nodoc
abstract mixin class $VirtualAccountCopyWith<$Res>
    implements $PaymentMethodCopyWith<$Res> {
  factory $VirtualAccountCopyWith(
          VirtualAccount value, $Res Function(VirtualAccount) _then) =
      _$VirtualAccountCopyWithImpl;
  @override
  @useResult
  $Res call(
      {String id,
      String name,
      String description,
      String iconPath,
      List<String> banks});
}

/// @nodoc
class _$VirtualAccountCopyWithImpl<$Res>
    implements $VirtualAccountCopyWith<$Res> {
  _$VirtualAccountCopyWithImpl(this._self, this._then);

  final VirtualAccount _self;
  final $Res Function(VirtualAccount) _then;

  /// Create a copy of PaymentMethod
  /// with the given fields replaced by the non-null parameter values.
  @override
  @pragma('vm:prefer-inline')
  $Res call({
    Object? id = null,
    Object? name = null,
    Object? description = null,
    Object? iconPath = null,
    Object? banks = null,
  }) {
    return _then(VirtualAccount(
      id: null == id
          ? _self.id
          : id // ignore: cast_nullable_to_non_nullable
              as String,
      name: null == name
          ? _self.name
          : name // ignore: cast_nullable_to_non_nullable
              as String,
      description: null == description
          ? _self.description
          : description // ignore: cast_nullable_to_non_nullable
              as String,
      iconPath: null == iconPath
          ? _self.iconPath
          : iconPath // ignore: cast_nullable_to_non_nullable
              as String,
      banks: null == banks
          ? _self._banks
          : banks // ignore: cast_nullable_to_non_nullable
              as List<String>,
    ));
  }
}

/// @nodoc

class Qris implements PaymentMethod {
  const Qris(
      {required this.id,
      required this.name,
      required this.description,
      required this.iconPath});

  @override
  final String id;
  @override
  final String name;
  @override
  final String description;
  @override
  final String iconPath;

  /// Create a copy of PaymentMethod
  /// with the given fields replaced by the non-null parameter values.
  @override
  @JsonKey(includeFromJson: false, includeToJson: false)
  @pragma('vm:prefer-inline')
  $QrisCopyWith<Qris> get copyWith =>
      _$QrisCopyWithImpl<Qris>(this, _$identity);

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is Qris &&
            (identical(other.id, id) || other.id == id) &&
            (identical(other.name, name) || other.name == name) &&
            (identical(other.description, description) ||
                other.description == description) &&
            (identical(other.iconPath, iconPath) ||
                other.iconPath == iconPath));
  }

  @override
  int get hashCode {
    return Object.hash(runtimeType, id, name, description, iconPath);
  }

  @override
  String toString() {
    return 'PaymentMethod.qris(id: $id, name: $name, description: $description, iconPath: $iconPath)';
  }
}

/// @nodoc
abstract mixin class $QrisCopyWith<$Res>
    implements $PaymentMethodCopyWith<$Res> {
  factory $QrisCopyWith(Qris value, $Res Function(Qris) _then) =
      _$QrisCopyWithImpl;
  @override
  @useResult
  $Res call({String id, String name, String description, String iconPath});
}

/// @nodoc
class _$QrisCopyWithImpl<$Res> implements $QrisCopyWith<$Res> {
  _$QrisCopyWithImpl(this._self, this._then);

  final Qris _self;
  final $Res Function(Qris) _then;

  /// Create a copy of PaymentMethod
  /// with the given fields replaced by the non-null parameter values.
  @override
  @pragma('vm:prefer-inline')
  $Res call({
    Object? id = null,
    Object? name = null,
    Object? description = null,
    Object? iconPath = null,
  }) {
    return _then(Qris(
      id: null == id
          ? _self.id
          : id // ignore: cast_nullable_to_non_nullable
              as String,
      name: null == name
          ? _self.name
          : name // ignore: cast_nullable_to_non_nullable
              as String,
      description: null == description
          ? _self.description
          : description // ignore: cast_nullable_to_non_nullable
              as String,
      iconPath: null == iconPath
          ? _self.iconPath
          : iconPath // ignore: cast_nullable_to_non_nullable
              as String,
    ));
  }
}

/// @nodoc
mixin _$ChatMessage {
  String get id;
  String get senderId;
  String get senderName;
  String get text;
  DateTime get timestamp;
  bool get isFromMe;

  /// Create a copy of ChatMessage
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  @pragma('vm:prefer-inline')
  $ChatMessageCopyWith<ChatMessage> get copyWith =>
      _$ChatMessageCopyWithImpl<ChatMessage>(this as ChatMessage, _$identity);

  @override
  bool operator ==(Object other) {
    final _this = this as ChatMessage;
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is ChatMessage &&
            (identical(other.id, _this.id) || other.id == _this.id) &&
            (identical(other.senderId, _this.senderId) ||
                other.senderId == _this.senderId) &&
            (identical(other.senderName, _this.senderName) ||
                other.senderName == _this.senderName) &&
            (identical(other.text, _this.text) || other.text == _this.text) &&
            (identical(other.timestamp, _this.timestamp) ||
                other.timestamp == _this.timestamp) &&
            (identical(other.isFromMe, _this.isFromMe) ||
                other.isFromMe == _this.isFromMe));
  }

  @override
  int get hashCode {
    final _this = this as ChatMessage;
    return Object.hash(runtimeType, _this.id, _this.senderId, _this.senderName,
        _this.text, _this.timestamp, _this.isFromMe);
  }

  @override
  String toString() {
    final _this = this as ChatMessage;
    return 'ChatMessage(id: ${_this.id}, senderId: ${_this.senderId}, senderName: ${_this.senderName}, text: ${_this.text}, timestamp: ${_this.timestamp}, isFromMe: ${_this.isFromMe})';
  }
}

/// @nodoc
abstract mixin class $ChatMessageCopyWith<$Res> {
  factory $ChatMessageCopyWith(
          ChatMessage value, $Res Function(ChatMessage) _then) =
      _$ChatMessageCopyWithImpl;
  @useResult
  $Res call(
      {String id,
      String senderId,
      String senderName,
      String text,
      DateTime timestamp,
      bool isFromMe});
}

/// @nodoc
class _$ChatMessageCopyWithImpl<$Res> implements $ChatMessageCopyWith<$Res> {
  _$ChatMessageCopyWithImpl(this._self, this._then);

  final ChatMessage _self;
  final $Res Function(ChatMessage) _then;

  /// Create a copy of ChatMessage
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? id = null,
    Object? senderId = null,
    Object? senderName = null,
    Object? text = null,
    Object? timestamp = null,
    Object? isFromMe = null,
  }) {
    return _then(ChatMessage(
      id: null == id
          ? _self.id
          : id // ignore: cast_nullable_to_non_nullable
              as String,
      senderId: null == senderId
          ? _self.senderId
          : senderId // ignore: cast_nullable_to_non_nullable
              as String,
      senderName: null == senderName
          ? _self.senderName
          : senderName // ignore: cast_nullable_to_non_nullable
              as String,
      text: null == text
          ? _self.text
          : text // ignore: cast_nullable_to_non_nullable
              as String,
      timestamp: null == timestamp
          ? _self.timestamp
          : timestamp // ignore: cast_nullable_to_non_nullable
              as DateTime,
      isFromMe: null == isFromMe
          ? _self.isFromMe
          : isFromMe // ignore: cast_nullable_to_non_nullable
              as bool,
    ));
  }
}

/// Adds pattern-matching-related methods to [ChatMessage].
extension ChatMessagePatterns on ChatMessage {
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
    TResult Function(_ChatMessage value)? $default, {
    required TResult orElse(),
  }) {
    final _that = this;
    switch (_that) {
      case _ChatMessage() when $default != null:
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
    TResult Function(_ChatMessage value) $default,
  ) {
    final _that = this;
    switch (_that) {
      case _ChatMessage():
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
    TResult? Function(_ChatMessage value)? $default,
  ) {
    final _that = this;
    switch (_that) {
      case _ChatMessage() when $default != null:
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
    TResult Function(String id, String senderId, String senderName, String text,
            DateTime timestamp, bool isFromMe)?
        $default, {
    required TResult orElse(),
  }) {
    final _that = this;
    switch (_that) {
      case _ChatMessage() when $default != null:
        return $default(_that.id, _that.senderId, _that.senderName, _that.text,
            _that.timestamp, _that.isFromMe);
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
    TResult Function(String id, String senderId, String senderName, String text,
            DateTime timestamp, bool isFromMe)
        $default,
  ) {
    final _that = this;
    switch (_that) {
      case _ChatMessage():
        return $default(_that.id, _that.senderId, _that.senderName, _that.text,
            _that.timestamp, _that.isFromMe);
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
    TResult? Function(String id, String senderId, String senderName,
            String text, DateTime timestamp, bool isFromMe)?
        $default,
  ) {
    final _that = this;
    switch (_that) {
      case _ChatMessage() when $default != null:
        return $default(_that.id, _that.senderId, _that.senderName, _that.text,
            _that.timestamp, _that.isFromMe);
      case _:
        return null;
    }
  }
}

/// @nodoc

class _ChatMessage implements ChatMessage {
  const _ChatMessage(
      {required this.id,
      required this.senderId,
      required this.senderName,
      required this.text,
      required this.timestamp,
      required this.isFromMe});

  @override
  final String id;
  @override
  final String senderId;
  @override
  final String senderName;
  @override
  final String text;
  @override
  final DateTime timestamp;
  @override
  final bool isFromMe;

  /// Create a copy of ChatMessage
  /// with the given fields replaced by the non-null parameter values.
  @override
  @JsonKey(includeFromJson: false, includeToJson: false)
  @pragma('vm:prefer-inline')
  _$ChatMessageCopyWith<_ChatMessage> get copyWith =>
      __$ChatMessageCopyWithImpl<_ChatMessage>(this, _$identity);

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is _ChatMessage &&
            (identical(other.id, id) || other.id == id) &&
            (identical(other.senderId, senderId) ||
                other.senderId == senderId) &&
            (identical(other.senderName, senderName) ||
                other.senderName == senderName) &&
            (identical(other.text, text) || other.text == text) &&
            (identical(other.timestamp, timestamp) ||
                other.timestamp == timestamp) &&
            (identical(other.isFromMe, isFromMe) ||
                other.isFromMe == isFromMe));
  }

  @override
  int get hashCode {
    return Object.hash(
        runtimeType, id, senderId, senderName, text, timestamp, isFromMe);
  }

  @override
  String toString() {
    return 'ChatMessage(id: $id, senderId: $senderId, senderName: $senderName, text: $text, timestamp: $timestamp, isFromMe: $isFromMe)';
  }
}

/// @nodoc
abstract mixin class _$ChatMessageCopyWith<$Res>
    implements $ChatMessageCopyWith<$Res> {
  factory _$ChatMessageCopyWith(
          _ChatMessage value, $Res Function(_ChatMessage) _then) =
      __$ChatMessageCopyWithImpl;
  @override
  @useResult
  $Res call(
      {String id,
      String senderId,
      String senderName,
      String text,
      DateTime timestamp,
      bool isFromMe});
}

/// @nodoc
class __$ChatMessageCopyWithImpl<$Res> implements _$ChatMessageCopyWith<$Res> {
  __$ChatMessageCopyWithImpl(this._self, this._then);

  final _ChatMessage _self;
  final $Res Function(_ChatMessage) _then;

  /// Create a copy of ChatMessage
  /// with the given fields replaced by the non-null parameter values.
  @override
  @pragma('vm:prefer-inline')
  $Res call({
    Object? id = null,
    Object? senderId = null,
    Object? senderName = null,
    Object? text = null,
    Object? timestamp = null,
    Object? isFromMe = null,
  }) {
    return _then(_ChatMessage(
      id: null == id
          ? _self.id
          : id // ignore: cast_nullable_to_non_nullable
              as String,
      senderId: null == senderId
          ? _self.senderId
          : senderId // ignore: cast_nullable_to_non_nullable
              as String,
      senderName: null == senderName
          ? _self.senderName
          : senderName // ignore: cast_nullable_to_non_nullable
              as String,
      text: null == text
          ? _self.text
          : text // ignore: cast_nullable_to_non_nullable
              as String,
      timestamp: null == timestamp
          ? _self.timestamp
          : timestamp // ignore: cast_nullable_to_non_nullable
              as DateTime,
      isFromMe: null == isFromMe
          ? _self.isFromMe
          : isFromMe // ignore: cast_nullable_to_non_nullable
              as bool,
    ));
  }
}

// dart format on
