// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'service.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$Service {
  String get id;
  String get name;
  String get description;
  int get basePrice;
  String get iconPath;
  bool get isPopular;
  String get estimatedDuration;
  String get details;

  /// Create a copy of Service
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  @pragma('vm:prefer-inline')
  $ServiceCopyWith<Service> get copyWith =>
      _$ServiceCopyWithImpl<Service>(this as Service, _$identity);

  @override
  bool operator ==(Object other) {
    final _this = this as Service;
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is Service &&
            (identical(other.id, _this.id) || other.id == _this.id) &&
            (identical(other.name, _this.name) || other.name == _this.name) &&
            (identical(other.description, _this.description) ||
                other.description == _this.description) &&
            (identical(other.basePrice, _this.basePrice) ||
                other.basePrice == _this.basePrice) &&
            (identical(other.iconPath, _this.iconPath) ||
                other.iconPath == _this.iconPath) &&
            (identical(other.isPopular, _this.isPopular) ||
                other.isPopular == _this.isPopular) &&
            (identical(other.estimatedDuration, _this.estimatedDuration) ||
                other.estimatedDuration == _this.estimatedDuration) &&
            (identical(other.details, _this.details) ||
                other.details == _this.details));
  }

  @override
  int get hashCode {
    final _this = this as Service;
    return Object.hash(
        runtimeType,
        _this.id,
        _this.name,
        _this.description,
        _this.basePrice,
        _this.iconPath,
        _this.isPopular,
        _this.estimatedDuration,
        _this.details);
  }

  @override
  String toString() {
    final _this = this as Service;
    return 'Service(id: ${_this.id}, name: ${_this.name}, description: ${_this.description}, basePrice: ${_this.basePrice}, iconPath: ${_this.iconPath}, isPopular: ${_this.isPopular}, estimatedDuration: ${_this.estimatedDuration}, details: ${_this.details})';
  }
}

/// @nodoc
abstract mixin class $ServiceCopyWith<$Res> {
  factory $ServiceCopyWith(Service value, $Res Function(Service) _then) =
      _$ServiceCopyWithImpl;
  @useResult
  $Res call(
      {String id,
      String name,
      String description,
      int basePrice,
      String iconPath,
      bool isPopular,
      String estimatedDuration,
      String details});
}

/// @nodoc
class _$ServiceCopyWithImpl<$Res> implements $ServiceCopyWith<$Res> {
  _$ServiceCopyWithImpl(this._self, this._then);

  final Service _self;
  final $Res Function(Service) _then;

  /// Create a copy of Service
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? id = null,
    Object? name = null,
    Object? description = null,
    Object? basePrice = null,
    Object? iconPath = null,
    Object? isPopular = null,
    Object? estimatedDuration = null,
    Object? details = null,
  }) {
    return _then(Service(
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
      basePrice: null == basePrice
          ? _self.basePrice
          : basePrice // ignore: cast_nullable_to_non_nullable
              as int,
      iconPath: null == iconPath
          ? _self.iconPath
          : iconPath // ignore: cast_nullable_to_non_nullable
              as String,
      isPopular: null == isPopular
          ? _self.isPopular
          : isPopular // ignore: cast_nullable_to_non_nullable
              as bool,
      estimatedDuration: null == estimatedDuration
          ? _self.estimatedDuration
          : estimatedDuration // ignore: cast_nullable_to_non_nullable
              as String,
      details: null == details
          ? _self.details
          : details // ignore: cast_nullable_to_non_nullable
              as String,
    ));
  }
}

/// Adds pattern-matching-related methods to [Service].
extension ServicePatterns on Service {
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
    TResult Function(_Service value)? $default, {
    required TResult orElse(),
  }) {
    final _that = this;
    switch (_that) {
      case _Service() when $default != null:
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
    TResult Function(_Service value) $default,
  ) {
    final _that = this;
    switch (_that) {
      case _Service():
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
    TResult? Function(_Service value)? $default,
  ) {
    final _that = this;
    switch (_that) {
      case _Service() when $default != null:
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
            String description,
            int basePrice,
            String iconPath,
            bool isPopular,
            String estimatedDuration,
            String details)?
        $default, {
    required TResult orElse(),
  }) {
    final _that = this;
    switch (_that) {
      case _Service() when $default != null:
        return $default(
            _that.id,
            _that.name,
            _that.description,
            _that.basePrice,
            _that.iconPath,
            _that.isPopular,
            _that.estimatedDuration,
            _that.details);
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
            String description,
            int basePrice,
            String iconPath,
            bool isPopular,
            String estimatedDuration,
            String details)
        $default,
  ) {
    final _that = this;
    switch (_that) {
      case _Service():
        return $default(
            _that.id,
            _that.name,
            _that.description,
            _that.basePrice,
            _that.iconPath,
            _that.isPopular,
            _that.estimatedDuration,
            _that.details);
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
            String description,
            int basePrice,
            String iconPath,
            bool isPopular,
            String estimatedDuration,
            String details)?
        $default,
  ) {
    final _that = this;
    switch (_that) {
      case _Service() when $default != null:
        return $default(
            _that.id,
            _that.name,
            _that.description,
            _that.basePrice,
            _that.iconPath,
            _that.isPopular,
            _that.estimatedDuration,
            _that.details);
      case _:
        return null;
    }
  }
}

/// @nodoc

class _Service implements Service {
  const _Service(
      {required this.id,
      required this.name,
      required this.description,
      required this.basePrice,
      required this.iconPath,
      required this.isPopular,
      required this.estimatedDuration,
      required this.details});

  @override
  final String id;
  @override
  final String name;
  @override
  final String description;
  @override
  final int basePrice;
  @override
  final String iconPath;
  @override
  final bool isPopular;
  @override
  final String estimatedDuration;
  @override
  final String details;

  /// Create a copy of Service
  /// with the given fields replaced by the non-null parameter values.
  @override
  @JsonKey(includeFromJson: false, includeToJson: false)
  @pragma('vm:prefer-inline')
  _$ServiceCopyWith<_Service> get copyWith =>
      __$ServiceCopyWithImpl<_Service>(this, _$identity);

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is _Service &&
            (identical(other.id, id) || other.id == id) &&
            (identical(other.name, name) || other.name == name) &&
            (identical(other.description, description) ||
                other.description == description) &&
            (identical(other.basePrice, basePrice) ||
                other.basePrice == basePrice) &&
            (identical(other.iconPath, iconPath) ||
                other.iconPath == iconPath) &&
            (identical(other.isPopular, isPopular) ||
                other.isPopular == isPopular) &&
            (identical(other.estimatedDuration, estimatedDuration) ||
                other.estimatedDuration == estimatedDuration) &&
            (identical(other.details, details) || other.details == details));
  }

  @override
  int get hashCode {
    return Object.hash(runtimeType, id, name, description, basePrice, iconPath,
        isPopular, estimatedDuration, details);
  }

  @override
  String toString() {
    return 'Service(id: $id, name: $name, description: $description, basePrice: $basePrice, iconPath: $iconPath, isPopular: $isPopular, estimatedDuration: $estimatedDuration, details: $details)';
  }
}

/// @nodoc
abstract mixin class _$ServiceCopyWith<$Res> implements $ServiceCopyWith<$Res> {
  factory _$ServiceCopyWith(_Service value, $Res Function(_Service) _then) =
      __$ServiceCopyWithImpl;
  @override
  @useResult
  $Res call(
      {String id,
      String name,
      String description,
      int basePrice,
      String iconPath,
      bool isPopular,
      String estimatedDuration,
      String details});
}

/// @nodoc
class __$ServiceCopyWithImpl<$Res> implements _$ServiceCopyWith<$Res> {
  __$ServiceCopyWithImpl(this._self, this._then);

  final _Service _self;
  final $Res Function(_Service) _then;

  /// Create a copy of Service
  /// with the given fields replaced by the non-null parameter values.
  @override
  @pragma('vm:prefer-inline')
  $Res call({
    Object? id = null,
    Object? name = null,
    Object? description = null,
    Object? basePrice = null,
    Object? iconPath = null,
    Object? isPopular = null,
    Object? estimatedDuration = null,
    Object? details = null,
  }) {
    return _then(_Service(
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
      basePrice: null == basePrice
          ? _self.basePrice
          : basePrice // ignore: cast_nullable_to_non_nullable
              as int,
      iconPath: null == iconPath
          ? _self.iconPath
          : iconPath // ignore: cast_nullable_to_non_nullable
              as String,
      isPopular: null == isPopular
          ? _self.isPopular
          : isPopular // ignore: cast_nullable_to_non_nullable
              as bool,
      estimatedDuration: null == estimatedDuration
          ? _self.estimatedDuration
          : estimatedDuration // ignore: cast_nullable_to_non_nullable
              as String,
      details: null == details
          ? _self.details
          : details // ignore: cast_nullable_to_non_nullable
              as String,
    ));
  }
}

// dart format on
