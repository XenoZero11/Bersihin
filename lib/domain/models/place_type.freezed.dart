// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'place_type.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$PlaceType {
  String get id;
  String get name;
  String get subtitle;
  List<String> get options;

  /// Create a copy of PlaceType
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  @pragma('vm:prefer-inline')
  $PlaceTypeCopyWith<PlaceType> get copyWith =>
      _$PlaceTypeCopyWithImpl<PlaceType>(this as PlaceType, _$identity);

  @override
  bool operator ==(Object other) {
    final _this = this as PlaceType;
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is PlaceType &&
            (identical(other.id, _this.id) || other.id == _this.id) &&
            (identical(other.name, _this.name) || other.name == _this.name) &&
            (identical(other.subtitle, _this.subtitle) ||
                other.subtitle == _this.subtitle) &&
            const DeepCollectionEquality()
                .equals(other.options, _this.options));
  }

  @override
  int get hashCode {
    final _this = this as PlaceType;
    return Object.hash(runtimeType, _this.id, _this.name, _this.subtitle,
        const DeepCollectionEquality().hash(_this.options));
  }

  @override
  String toString() {
    final _this = this as PlaceType;
    return 'PlaceType(id: ${_this.id}, name: ${_this.name}, subtitle: ${_this.subtitle}, options: ${_this.options})';
  }
}

/// @nodoc
abstract mixin class $PlaceTypeCopyWith<$Res> {
  factory $PlaceTypeCopyWith(PlaceType value, $Res Function(PlaceType) _then) =
      _$PlaceTypeCopyWithImpl;
  @useResult
  $Res call({String id, String name, String subtitle, List<String> options});
}

/// @nodoc
class _$PlaceTypeCopyWithImpl<$Res> implements $PlaceTypeCopyWith<$Res> {
  _$PlaceTypeCopyWithImpl(this._self, this._then);

  final PlaceType _self;
  final $Res Function(PlaceType) _then;

  /// Create a copy of PlaceType
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? id = null,
    Object? name = null,
    Object? subtitle = null,
    Object? options = null,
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
      subtitle: null == subtitle
          ? _self.subtitle
          : subtitle // ignore: cast_nullable_to_non_nullable
              as String,
      options: null == options
          ? _self.options
          : options // ignore: cast_nullable_to_non_nullable
              as List<String>,
    ));
  }
}

/// Adds pattern-matching-related methods to [PlaceType].
extension PlaceTypePatterns on PlaceType {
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
    TResult Function(KosRoom value)? kosRoom,
    TResult Function(Apartment value)? apartment,
    TResult Function(House value)? house,
    required TResult orElse(),
  }) {
    final _that = this;
    switch (_that) {
      case KosRoom() when kosRoom != null:
        return kosRoom(_that);
      case Apartment() when apartment != null:
        return apartment(_that);
      case House() when house != null:
        return house(_that);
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
    required TResult Function(KosRoom value) kosRoom,
    required TResult Function(Apartment value) apartment,
    required TResult Function(House value) house,
  }) {
    final _that = this;
    switch (_that) {
      case KosRoom():
        return kosRoom(_that);
      case Apartment():
        return apartment(_that);
      case House():
        return house(_that);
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
    TResult? Function(KosRoom value)? kosRoom,
    TResult? Function(Apartment value)? apartment,
    TResult? Function(House value)? house,
  }) {
    final _that = this;
    switch (_that) {
      case KosRoom() when kosRoom != null:
        return kosRoom(_that);
      case Apartment() when apartment != null:
        return apartment(_that);
      case House() when house != null:
        return house(_that);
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
    TResult Function(
            String id, String name, String subtitle, List<String> options)?
        kosRoom,
    TResult Function(
            String id, String name, String subtitle, List<String> options)?
        apartment,
    TResult Function(
            String id, String name, String subtitle, List<String> options)?
        house,
    required TResult orElse(),
  }) {
    final _that = this;
    switch (_that) {
      case KosRoom() when kosRoom != null:
        return kosRoom(_that.id, _that.name, _that.subtitle, _that.options);
      case Apartment() when apartment != null:
        return apartment(_that.id, _that.name, _that.subtitle, _that.options);
      case House() when house != null:
        return house(_that.id, _that.name, _that.subtitle, _that.options);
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
    required TResult Function(
            String id, String name, String subtitle, List<String> options)
        kosRoom,
    required TResult Function(
            String id, String name, String subtitle, List<String> options)
        apartment,
    required TResult Function(
            String id, String name, String subtitle, List<String> options)
        house,
  }) {
    final _that = this;
    switch (_that) {
      case KosRoom():
        return kosRoom(_that.id, _that.name, _that.subtitle, _that.options);
      case Apartment():
        return apartment(_that.id, _that.name, _that.subtitle, _that.options);
      case House():
        return house(_that.id, _that.name, _that.subtitle, _that.options);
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
    TResult? Function(
            String id, String name, String subtitle, List<String> options)?
        kosRoom,
    TResult? Function(
            String id, String name, String subtitle, List<String> options)?
        apartment,
    TResult? Function(
            String id, String name, String subtitle, List<String> options)?
        house,
  }) {
    final _that = this;
    switch (_that) {
      case KosRoom() when kosRoom != null:
        return kosRoom(_that.id, _that.name, _that.subtitle, _that.options);
      case Apartment() when apartment != null:
        return apartment(_that.id, _that.name, _that.subtitle, _that.options);
      case House() when house != null:
        return house(_that.id, _that.name, _that.subtitle, _that.options);
      case _:
        return null;
    }
  }
}

/// @nodoc

class KosRoom implements PlaceType {
  const KosRoom(
      {required this.id,
      required this.name,
      required this.subtitle,
      required List<String> options})
      : _options = options;

  @override
  final String id;
  @override
  final String name;
  @override
  final String subtitle;
  final List<String> _options;
  @override
  List<String> get options {
    if (_options is EqualUnmodifiableListView) return _options;
    // ignore: implicit_dynamic_type
    return EqualUnmodifiableListView(_options);
  }

  /// Create a copy of PlaceType
  /// with the given fields replaced by the non-null parameter values.
  @override
  @JsonKey(includeFromJson: false, includeToJson: false)
  @pragma('vm:prefer-inline')
  $KosRoomCopyWith<KosRoom> get copyWith =>
      _$KosRoomCopyWithImpl<KosRoom>(this, _$identity);

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is KosRoom &&
            (identical(other.id, id) || other.id == id) &&
            (identical(other.name, name) || other.name == name) &&
            (identical(other.subtitle, subtitle) ||
                other.subtitle == subtitle) &&
            const DeepCollectionEquality().equals(other.options, _options));
  }

  @override
  int get hashCode {
    return Object.hash(runtimeType, id, name, subtitle,
        const DeepCollectionEquality().hash(_options));
  }

  @override
  String toString() {
    return 'PlaceType.kosRoom(id: $id, name: $name, subtitle: $subtitle, options: $options)';
  }
}

/// @nodoc
abstract mixin class $KosRoomCopyWith<$Res>
    implements $PlaceTypeCopyWith<$Res> {
  factory $KosRoomCopyWith(KosRoom value, $Res Function(KosRoom) _then) =
      _$KosRoomCopyWithImpl;
  @override
  @useResult
  $Res call({String id, String name, String subtitle, List<String> options});
}

/// @nodoc
class _$KosRoomCopyWithImpl<$Res> implements $KosRoomCopyWith<$Res> {
  _$KosRoomCopyWithImpl(this._self, this._then);

  final KosRoom _self;
  final $Res Function(KosRoom) _then;

  /// Create a copy of PlaceType
  /// with the given fields replaced by the non-null parameter values.
  @override
  @pragma('vm:prefer-inline')
  $Res call({
    Object? id = null,
    Object? name = null,
    Object? subtitle = null,
    Object? options = null,
  }) {
    return _then(KosRoom(
      id: null == id
          ? _self.id
          : id // ignore: cast_nullable_to_non_nullable
              as String,
      name: null == name
          ? _self.name
          : name // ignore: cast_nullable_to_non_nullable
              as String,
      subtitle: null == subtitle
          ? _self.subtitle
          : subtitle // ignore: cast_nullable_to_non_nullable
              as String,
      options: null == options
          ? _self._options
          : options // ignore: cast_nullable_to_non_nullable
              as List<String>,
    ));
  }
}

/// @nodoc

class Apartment implements PlaceType {
  const Apartment(
      {required this.id,
      required this.name,
      required this.subtitle,
      required List<String> options})
      : _options = options;

  @override
  final String id;
  @override
  final String name;
  @override
  final String subtitle;
  final List<String> _options;
  @override
  List<String> get options {
    if (_options is EqualUnmodifiableListView) return _options;
    // ignore: implicit_dynamic_type
    return EqualUnmodifiableListView(_options);
  }

  /// Create a copy of PlaceType
  /// with the given fields replaced by the non-null parameter values.
  @override
  @JsonKey(includeFromJson: false, includeToJson: false)
  @pragma('vm:prefer-inline')
  $ApartmentCopyWith<Apartment> get copyWith =>
      _$ApartmentCopyWithImpl<Apartment>(this, _$identity);

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is Apartment &&
            (identical(other.id, id) || other.id == id) &&
            (identical(other.name, name) || other.name == name) &&
            (identical(other.subtitle, subtitle) ||
                other.subtitle == subtitle) &&
            const DeepCollectionEquality().equals(other.options, _options));
  }

  @override
  int get hashCode {
    return Object.hash(runtimeType, id, name, subtitle,
        const DeepCollectionEquality().hash(_options));
  }

  @override
  String toString() {
    return 'PlaceType.apartment(id: $id, name: $name, subtitle: $subtitle, options: $options)';
  }
}

/// @nodoc
abstract mixin class $ApartmentCopyWith<$Res>
    implements $PlaceTypeCopyWith<$Res> {
  factory $ApartmentCopyWith(Apartment value, $Res Function(Apartment) _then) =
      _$ApartmentCopyWithImpl;
  @override
  @useResult
  $Res call({String id, String name, String subtitle, List<String> options});
}

/// @nodoc
class _$ApartmentCopyWithImpl<$Res> implements $ApartmentCopyWith<$Res> {
  _$ApartmentCopyWithImpl(this._self, this._then);

  final Apartment _self;
  final $Res Function(Apartment) _then;

  /// Create a copy of PlaceType
  /// with the given fields replaced by the non-null parameter values.
  @override
  @pragma('vm:prefer-inline')
  $Res call({
    Object? id = null,
    Object? name = null,
    Object? subtitle = null,
    Object? options = null,
  }) {
    return _then(Apartment(
      id: null == id
          ? _self.id
          : id // ignore: cast_nullable_to_non_nullable
              as String,
      name: null == name
          ? _self.name
          : name // ignore: cast_nullable_to_non_nullable
              as String,
      subtitle: null == subtitle
          ? _self.subtitle
          : subtitle // ignore: cast_nullable_to_non_nullable
              as String,
      options: null == options
          ? _self._options
          : options // ignore: cast_nullable_to_non_nullable
              as List<String>,
    ));
  }
}

/// @nodoc

class House implements PlaceType {
  const House(
      {required this.id,
      required this.name,
      required this.subtitle,
      required List<String> options})
      : _options = options;

  @override
  final String id;
  @override
  final String name;
  @override
  final String subtitle;
  final List<String> _options;
  @override
  List<String> get options {
    if (_options is EqualUnmodifiableListView) return _options;
    // ignore: implicit_dynamic_type
    return EqualUnmodifiableListView(_options);
  }

  /// Create a copy of PlaceType
  /// with the given fields replaced by the non-null parameter values.
  @override
  @JsonKey(includeFromJson: false, includeToJson: false)
  @pragma('vm:prefer-inline')
  $HouseCopyWith<House> get copyWith =>
      _$HouseCopyWithImpl<House>(this, _$identity);

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is House &&
            (identical(other.id, id) || other.id == id) &&
            (identical(other.name, name) || other.name == name) &&
            (identical(other.subtitle, subtitle) ||
                other.subtitle == subtitle) &&
            const DeepCollectionEquality().equals(other.options, _options));
  }

  @override
  int get hashCode {
    return Object.hash(runtimeType, id, name, subtitle,
        const DeepCollectionEquality().hash(_options));
  }

  @override
  String toString() {
    return 'PlaceType.house(id: $id, name: $name, subtitle: $subtitle, options: $options)';
  }
}

/// @nodoc
abstract mixin class $HouseCopyWith<$Res> implements $PlaceTypeCopyWith<$Res> {
  factory $HouseCopyWith(House value, $Res Function(House) _then) =
      _$HouseCopyWithImpl;
  @override
  @useResult
  $Res call({String id, String name, String subtitle, List<String> options});
}

/// @nodoc
class _$HouseCopyWithImpl<$Res> implements $HouseCopyWith<$Res> {
  _$HouseCopyWithImpl(this._self, this._then);

  final House _self;
  final $Res Function(House) _then;

  /// Create a copy of PlaceType
  /// with the given fields replaced by the non-null parameter values.
  @override
  @pragma('vm:prefer-inline')
  $Res call({
    Object? id = null,
    Object? name = null,
    Object? subtitle = null,
    Object? options = null,
  }) {
    return _then(House(
      id: null == id
          ? _self.id
          : id // ignore: cast_nullable_to_non_nullable
              as String,
      name: null == name
          ? _self.name
          : name // ignore: cast_nullable_to_non_nullable
              as String,
      subtitle: null == subtitle
          ? _self.subtitle
          : subtitle // ignore: cast_nullable_to_non_nullable
              as String,
      options: null == options
          ? _self._options
          : options // ignore: cast_nullable_to_non_nullable
              as List<String>,
    ));
  }
}

// dart format on
