// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'addon.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$Addon {
  String get id;
  String get name;
  String get description;
  int get price;
  String get iconPath;

  /// Create a copy of Addon
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  @pragma('vm:prefer-inline')
  $AddonCopyWith<Addon> get copyWith =>
      _$AddonCopyWithImpl<Addon>(this as Addon, _$identity);

  @override
  bool operator ==(Object other) {
    final _this = this as Addon;
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is Addon &&
            (identical(other.id, _this.id) || other.id == _this.id) &&
            (identical(other.name, _this.name) || other.name == _this.name) &&
            (identical(other.description, _this.description) ||
                other.description == _this.description) &&
            (identical(other.price, _this.price) ||
                other.price == _this.price) &&
            (identical(other.iconPath, _this.iconPath) ||
                other.iconPath == _this.iconPath));
  }

  @override
  int get hashCode {
    final _this = this as Addon;
    return Object.hash(runtimeType, _this.id, _this.name, _this.description,
        _this.price, _this.iconPath);
  }

  @override
  String toString() {
    final _this = this as Addon;
    return 'Addon(id: ${_this.id}, name: ${_this.name}, description: ${_this.description}, price: ${_this.price}, iconPath: ${_this.iconPath})';
  }
}

/// @nodoc
abstract mixin class $AddonCopyWith<$Res> {
  factory $AddonCopyWith(Addon value, $Res Function(Addon) _then) =
      _$AddonCopyWithImpl;
  @useResult
  $Res call(
      {String id, String name, String description, int price, String iconPath});
}

/// @nodoc
class _$AddonCopyWithImpl<$Res> implements $AddonCopyWith<$Res> {
  _$AddonCopyWithImpl(this._self, this._then);

  final Addon _self;
  final $Res Function(Addon) _then;

  /// Create a copy of Addon
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? id = null,
    Object? name = null,
    Object? description = null,
    Object? price = null,
    Object? iconPath = null,
  }) {
    return _then(Addon(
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
      price: null == price
          ? _self.price
          : price // ignore: cast_nullable_to_non_nullable
              as int,
      iconPath: null == iconPath
          ? _self.iconPath
          : iconPath // ignore: cast_nullable_to_non_nullable
              as String,
    ));
  }
}

/// Adds pattern-matching-related methods to [Addon].
extension AddonPatterns on Addon {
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
    TResult Function(_Addon value)? $default, {
    required TResult orElse(),
  }) {
    final _that = this;
    switch (_that) {
      case _Addon() when $default != null:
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
    TResult Function(_Addon value) $default,
  ) {
    final _that = this;
    switch (_that) {
      case _Addon():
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
    TResult? Function(_Addon value)? $default,
  ) {
    final _that = this;
    switch (_that) {
      case _Addon() when $default != null:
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
    TResult Function(String id, String name, String description, int price,
            String iconPath)?
        $default, {
    required TResult orElse(),
  }) {
    final _that = this;
    switch (_that) {
      case _Addon() when $default != null:
        return $default(_that.id, _that.name, _that.description, _that.price,
            _that.iconPath);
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
    TResult Function(String id, String name, String description, int price,
            String iconPath)
        $default,
  ) {
    final _that = this;
    switch (_that) {
      case _Addon():
        return $default(_that.id, _that.name, _that.description, _that.price,
            _that.iconPath);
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
    TResult? Function(String id, String name, String description, int price,
            String iconPath)?
        $default,
  ) {
    final _that = this;
    switch (_that) {
      case _Addon() when $default != null:
        return $default(_that.id, _that.name, _that.description, _that.price,
            _that.iconPath);
      case _:
        return null;
    }
  }
}

/// @nodoc

class _Addon implements Addon {
  const _Addon(
      {required this.id,
      required this.name,
      required this.description,
      required this.price,
      required this.iconPath});

  @override
  final String id;
  @override
  final String name;
  @override
  final String description;
  @override
  final int price;
  @override
  final String iconPath;

  /// Create a copy of Addon
  /// with the given fields replaced by the non-null parameter values.
  @override
  @JsonKey(includeFromJson: false, includeToJson: false)
  @pragma('vm:prefer-inline')
  _$AddonCopyWith<_Addon> get copyWith =>
      __$AddonCopyWithImpl<_Addon>(this, _$identity);

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is _Addon &&
            (identical(other.id, id) || other.id == id) &&
            (identical(other.name, name) || other.name == name) &&
            (identical(other.description, description) ||
                other.description == description) &&
            (identical(other.price, price) || other.price == price) &&
            (identical(other.iconPath, iconPath) ||
                other.iconPath == iconPath));
  }

  @override
  int get hashCode {
    return Object.hash(runtimeType, id, name, description, price, iconPath);
  }

  @override
  String toString() {
    return 'Addon(id: $id, name: $name, description: $description, price: $price, iconPath: $iconPath)';
  }
}

/// @nodoc
abstract mixin class _$AddonCopyWith<$Res> implements $AddonCopyWith<$Res> {
  factory _$AddonCopyWith(_Addon value, $Res Function(_Addon) _then) =
      __$AddonCopyWithImpl;
  @override
  @useResult
  $Res call(
      {String id, String name, String description, int price, String iconPath});
}

/// @nodoc
class __$AddonCopyWithImpl<$Res> implements _$AddonCopyWith<$Res> {
  __$AddonCopyWithImpl(this._self, this._then);

  final _Addon _self;
  final $Res Function(_Addon) _then;

  /// Create a copy of Addon
  /// with the given fields replaced by the non-null parameter values.
  @override
  @pragma('vm:prefer-inline')
  $Res call({
    Object? id = null,
    Object? name = null,
    Object? description = null,
    Object? price = null,
    Object? iconPath = null,
  }) {
    return _then(_Addon(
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
      price: null == price
          ? _self.price
          : price // ignore: cast_nullable_to_non_nullable
              as int,
      iconPath: null == iconPath
          ? _self.iconPath
          : iconPath // ignore: cast_nullable_to_non_nullable
              as String,
    ));
  }
}

// dart format on
