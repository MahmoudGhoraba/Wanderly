// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'place_model.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$PlaceModel {
  String get id;
  String get name;
  String get description;
  double get lat;
  double get lng;
  String get geohash;
  String get category;
  double get rating;
  String? get imageUrl;
  String? get creatorUid;
  String get budgetRange;
  List<String> get tips;
  Map<String, dynamic>? get chatAvailability;

  /// Create a copy of PlaceModel
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  @pragma('vm:prefer-inline')
  $PlaceModelCopyWith<PlaceModel> get copyWith =>
      _$PlaceModelCopyWithImpl<PlaceModel>(this as PlaceModel, _$identity);

  /// Serializes this PlaceModel to a JSON map.
  Map<String, dynamic> toJson();

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is PlaceModel &&
            (identical(other.id, id) || other.id == id) &&
            (identical(other.name, name) || other.name == name) &&
            (identical(other.description, description) ||
                other.description == description) &&
            (identical(other.lat, lat) || other.lat == lat) &&
            (identical(other.lng, lng) || other.lng == lng) &&
            (identical(other.geohash, geohash) || other.geohash == geohash) &&
            (identical(other.category, category) ||
                other.category == category) &&
            (identical(other.rating, rating) || other.rating == rating) &&
            (identical(other.imageUrl, imageUrl) ||
                other.imageUrl == imageUrl) &&
            (identical(other.creatorUid, creatorUid) ||
                other.creatorUid == creatorUid) &&
            (identical(other.budgetRange, budgetRange) ||
                other.budgetRange == budgetRange) &&
            const DeepCollectionEquality().equals(other.tips, tips) &&
            const DeepCollectionEquality()
                .equals(other.chatAvailability, chatAvailability));
  }

  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  int get hashCode => Object.hash(
      runtimeType,
      id,
      name,
      description,
      lat,
      lng,
      geohash,
      category,
      rating,
      imageUrl,
      creatorUid,
      budgetRange,
      const DeepCollectionEquality().hash(tips),
      const DeepCollectionEquality().hash(chatAvailability));

  @override
  String toString() {
    return 'PlaceModel(id: $id, name: $name, description: $description, lat: $lat, lng: $lng, geohash: $geohash, category: $category, rating: $rating, imageUrl: $imageUrl, creatorUid: $creatorUid, budgetRange: $budgetRange, tips: $tips, chatAvailability: $chatAvailability)';
  }
}

/// @nodoc
abstract mixin class $PlaceModelCopyWith<$Res> {
  factory $PlaceModelCopyWith(
          PlaceModel value, $Res Function(PlaceModel) _then) =
      _$PlaceModelCopyWithImpl;
  @useResult
  $Res call(
      {String id,
      String name,
      String description,
      double lat,
      double lng,
      String geohash,
      String category,
      double rating,
      String? imageUrl,
      String? creatorUid,
      String budgetRange,
      List<String> tips,
      Map<String, dynamic>? chatAvailability});
}

/// @nodoc
class _$PlaceModelCopyWithImpl<$Res> implements $PlaceModelCopyWith<$Res> {
  _$PlaceModelCopyWithImpl(this._self, this._then);

  final PlaceModel _self;
  final $Res Function(PlaceModel) _then;

  /// Create a copy of PlaceModel
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? id = null,
    Object? name = null,
    Object? description = null,
    Object? lat = null,
    Object? lng = null,
    Object? geohash = null,
    Object? category = null,
    Object? rating = null,
    Object? imageUrl = freezed,
    Object? creatorUid = freezed,
    Object? budgetRange = null,
    Object? tips = null,
    Object? chatAvailability = freezed,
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
      lat: null == lat
          ? _self.lat
          : lat // ignore: cast_nullable_to_non_nullable
              as double,
      lng: null == lng
          ? _self.lng
          : lng // ignore: cast_nullable_to_non_nullable
              as double,
      geohash: null == geohash
          ? _self.geohash
          : geohash // ignore: cast_nullable_to_non_nullable
              as String,
      category: null == category
          ? _self.category
          : category // ignore: cast_nullable_to_non_nullable
              as String,
      rating: null == rating
          ? _self.rating
          : rating // ignore: cast_nullable_to_non_nullable
              as double,
      imageUrl: freezed == imageUrl
          ? _self.imageUrl
          : imageUrl // ignore: cast_nullable_to_non_nullable
              as String?,
      creatorUid: freezed == creatorUid
          ? _self.creatorUid
          : creatorUid // ignore: cast_nullable_to_non_nullable
              as String?,
      budgetRange: null == budgetRange
          ? _self.budgetRange
          : budgetRange // ignore: cast_nullable_to_non_nullable
              as String,
      tips: null == tips
          ? _self.tips
          : tips // ignore: cast_nullable_to_non_nullable
              as List<String>,
      chatAvailability: freezed == chatAvailability
          ? _self.chatAvailability
          : chatAvailability // ignore: cast_nullable_to_non_nullable
              as Map<String, dynamic>?,
    ));
  }
}

/// Adds pattern-matching-related methods to [PlaceModel].
extension PlaceModelPatterns on PlaceModel {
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
    TResult Function(_PlaceModel value)? $default, {
    required TResult orElse(),
  }) {
    final _that = this;
    switch (_that) {
      case _PlaceModel() when $default != null:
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
    TResult Function(_PlaceModel value) $default,
  ) {
    final _that = this;
    switch (_that) {
      case _PlaceModel():
        return $default(_that);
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
    TResult? Function(_PlaceModel value)? $default,
  ) {
    final _that = this;
    switch (_that) {
      case _PlaceModel() when $default != null:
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
            double lat,
            double lng,
            String geohash,
            String category,
            double rating,
            String? imageUrl,
            String? creatorUid,
            String budgetRange,
            List<String> tips,
            Map<String, dynamic>? chatAvailability)?
        $default, {
    required TResult orElse(),
  }) {
    final _that = this;
    switch (_that) {
      case _PlaceModel() when $default != null:
        return $default(
            _that.id,
            _that.name,
            _that.description,
            _that.lat,
            _that.lng,
            _that.geohash,
            _that.category,
            _that.rating,
            _that.imageUrl,
            _that.creatorUid,
            _that.budgetRange,
            _that.tips,
            _that.chatAvailability);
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
            double lat,
            double lng,
            String geohash,
            String category,
            double rating,
            String? imageUrl,
            String? creatorUid,
            String budgetRange,
            List<String> tips,
            Map<String, dynamic>? chatAvailability)
        $default,
  ) {
    final _that = this;
    switch (_that) {
      case _PlaceModel():
        return $default(
            _that.id,
            _that.name,
            _that.description,
            _that.lat,
            _that.lng,
            _that.geohash,
            _that.category,
            _that.rating,
            _that.imageUrl,
            _that.creatorUid,
            _that.budgetRange,
            _that.tips,
            _that.chatAvailability);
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
            double lat,
            double lng,
            String geohash,
            String category,
            double rating,
            String? imageUrl,
            String? creatorUid,
            String budgetRange,
            List<String> tips,
            Map<String, dynamic>? chatAvailability)?
        $default,
  ) {
    final _that = this;
    switch (_that) {
      case _PlaceModel() when $default != null:
        return $default(
            _that.id,
            _that.name,
            _that.description,
            _that.lat,
            _that.lng,
            _that.geohash,
            _that.category,
            _that.rating,
            _that.imageUrl,
            _that.creatorUid,
            _that.budgetRange,
            _that.tips,
            _that.chatAvailability);
      case _:
        return null;
    }
  }
}

/// @nodoc
@JsonSerializable()
class _PlaceModel extends PlaceModel {
  const _PlaceModel(
      {required this.id,
      required this.name,
      required this.description,
      required this.lat,
      required this.lng,
      this.geohash = '',
      required this.category,
      this.rating = 0.0,
      this.imageUrl,
      this.creatorUid,
      this.budgetRange = '',
      final List<String> tips = const [],
      final Map<String, dynamic>? chatAvailability})
      : _tips = tips,
        _chatAvailability = chatAvailability,
        super._();
  factory _PlaceModel.fromJson(Map<String, dynamic> json) =>
      _$PlaceModelFromJson(json);

  @override
  final String id;
  @override
  final String name;
  @override
  final String description;
  @override
  final double lat;
  @override
  final double lng;
  @override
  @JsonKey()
  final String geohash;
  @override
  final String category;
  @override
  @JsonKey()
  final double rating;
  @override
  final String? imageUrl;
  @override
  final String? creatorUid;
  @override
  @JsonKey()
  final String budgetRange;
  final List<String> _tips;
  @override
  @JsonKey()
  List<String> get tips {
    if (_tips is EqualUnmodifiableListView) return _tips;
    // ignore: implicit_dynamic_type
    return EqualUnmodifiableListView(_tips);
  }

  final Map<String, dynamic>? _chatAvailability;
  @override
  Map<String, dynamic>? get chatAvailability {
    final value = _chatAvailability;
    if (value == null) return null;
    if (_chatAvailability is EqualUnmodifiableMapView) return _chatAvailability;
    // ignore: implicit_dynamic_type
    return EqualUnmodifiableMapView(value);
  }

  /// Create a copy of PlaceModel
  /// with the given fields replaced by the non-null parameter values.
  @override
  @JsonKey(includeFromJson: false, includeToJson: false)
  @pragma('vm:prefer-inline')
  _$PlaceModelCopyWith<_PlaceModel> get copyWith =>
      __$PlaceModelCopyWithImpl<_PlaceModel>(this, _$identity);

  @override
  Map<String, dynamic> toJson() {
    return _$PlaceModelToJson(
      this,
    );
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is _PlaceModel &&
            (identical(other.id, id) || other.id == id) &&
            (identical(other.name, name) || other.name == name) &&
            (identical(other.description, description) ||
                other.description == description) &&
            (identical(other.lat, lat) || other.lat == lat) &&
            (identical(other.lng, lng) || other.lng == lng) &&
            (identical(other.geohash, geohash) || other.geohash == geohash) &&
            (identical(other.category, category) ||
                other.category == category) &&
            (identical(other.rating, rating) || other.rating == rating) &&
            (identical(other.imageUrl, imageUrl) ||
                other.imageUrl == imageUrl) &&
            (identical(other.creatorUid, creatorUid) ||
                other.creatorUid == creatorUid) &&
            (identical(other.budgetRange, budgetRange) ||
                other.budgetRange == budgetRange) &&
            const DeepCollectionEquality().equals(other._tips, _tips) &&
            const DeepCollectionEquality()
                .equals(other._chatAvailability, _chatAvailability));
  }

  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  int get hashCode => Object.hash(
      runtimeType,
      id,
      name,
      description,
      lat,
      lng,
      geohash,
      category,
      rating,
      imageUrl,
      creatorUid,
      budgetRange,
      const DeepCollectionEquality().hash(_tips),
      const DeepCollectionEquality().hash(_chatAvailability));

  @override
  String toString() {
    return 'PlaceModel(id: $id, name: $name, description: $description, lat: $lat, lng: $lng, geohash: $geohash, category: $category, rating: $rating, imageUrl: $imageUrl, creatorUid: $creatorUid, budgetRange: $budgetRange, tips: $tips, chatAvailability: $chatAvailability)';
  }
}

/// @nodoc
abstract mixin class _$PlaceModelCopyWith<$Res>
    implements $PlaceModelCopyWith<$Res> {
  factory _$PlaceModelCopyWith(
          _PlaceModel value, $Res Function(_PlaceModel) _then) =
      __$PlaceModelCopyWithImpl;
  @override
  @useResult
  $Res call(
      {String id,
      String name,
      String description,
      double lat,
      double lng,
      String geohash,
      String category,
      double rating,
      String? imageUrl,
      String? creatorUid,
      String budgetRange,
      List<String> tips,
      Map<String, dynamic>? chatAvailability});
}

/// @nodoc
class __$PlaceModelCopyWithImpl<$Res> implements _$PlaceModelCopyWith<$Res> {
  __$PlaceModelCopyWithImpl(this._self, this._then);

  final _PlaceModel _self;
  final $Res Function(_PlaceModel) _then;

  /// Create a copy of PlaceModel
  /// with the given fields replaced by the non-null parameter values.
  @override
  @pragma('vm:prefer-inline')
  $Res call({
    Object? id = null,
    Object? name = null,
    Object? description = null,
    Object? lat = null,
    Object? lng = null,
    Object? geohash = null,
    Object? category = null,
    Object? rating = null,
    Object? imageUrl = freezed,
    Object? creatorUid = freezed,
    Object? budgetRange = null,
    Object? tips = null,
    Object? chatAvailability = freezed,
  }) {
    return _then(_PlaceModel(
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
      lat: null == lat
          ? _self.lat
          : lat // ignore: cast_nullable_to_non_nullable
              as double,
      lng: null == lng
          ? _self.lng
          : lng // ignore: cast_nullable_to_non_nullable
              as double,
      geohash: null == geohash
          ? _self.geohash
          : geohash // ignore: cast_nullable_to_non_nullable
              as String,
      category: null == category
          ? _self.category
          : category // ignore: cast_nullable_to_non_nullable
              as String,
      rating: null == rating
          ? _self.rating
          : rating // ignore: cast_nullable_to_non_nullable
              as double,
      imageUrl: freezed == imageUrl
          ? _self.imageUrl
          : imageUrl // ignore: cast_nullable_to_non_nullable
              as String?,
      creatorUid: freezed == creatorUid
          ? _self.creatorUid
          : creatorUid // ignore: cast_nullable_to_non_nullable
              as String?,
      budgetRange: null == budgetRange
          ? _self.budgetRange
          : budgetRange // ignore: cast_nullable_to_non_nullable
              as String,
      tips: null == tips
          ? _self._tips
          : tips // ignore: cast_nullable_to_non_nullable
              as List<String>,
      chatAvailability: freezed == chatAvailability
          ? _self._chatAvailability
          : chatAvailability // ignore: cast_nullable_to_non_nullable
              as Map<String, dynamic>?,
    ));
  }
}

// dart format on
