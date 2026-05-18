// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'user_model.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$UserModel {
  String get uid;
  String get email;
  String? get displayName;
  String? get photoUrl;
  List<String> get favoriteIds;
  List<String> get preferredCategories;
  String get preferredLanguage;
  String get budgetRange;
  double get minRating;
  double get maxDistanceKm;
  int get contributionScore;
  int get placesCount;
  int get reviewsCount;
  int get chatsCount;
  int get helpfulCount;
  bool get isSuperUser;
  String get superTier;
  List<String> get superBadges;
  bool get isPremium;

  /// Create a copy of UserModel
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  @pragma('vm:prefer-inline')
  $UserModelCopyWith<UserModel> get copyWith =>
      _$UserModelCopyWithImpl<UserModel>(this as UserModel, _$identity);

  /// Serializes this UserModel to a JSON map.
  Map<String, dynamic> toJson();

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is UserModel &&
            (identical(other.uid, uid) || other.uid == uid) &&
            (identical(other.email, email) || other.email == email) &&
            (identical(other.displayName, displayName) ||
                other.displayName == displayName) &&
            (identical(other.photoUrl, photoUrl) ||
                other.photoUrl == photoUrl) &&
            const DeepCollectionEquality()
                .equals(other.favoriteIds, favoriteIds) &&
            const DeepCollectionEquality()
                .equals(other.preferredCategories, preferredCategories) &&
            (identical(other.preferredLanguage, preferredLanguage) ||
                other.preferredLanguage == preferredLanguage) &&
            (identical(other.budgetRange, budgetRange) ||
                other.budgetRange == budgetRange) &&
            (identical(other.minRating, minRating) ||
                other.minRating == minRating) &&
            (identical(other.maxDistanceKm, maxDistanceKm) ||
                other.maxDistanceKm == maxDistanceKm) &&
            (identical(other.contributionScore, contributionScore) ||
                other.contributionScore == contributionScore) &&
            (identical(other.placesCount, placesCount) ||
                other.placesCount == placesCount) &&
            (identical(other.reviewsCount, reviewsCount) ||
                other.reviewsCount == reviewsCount) &&
            (identical(other.chatsCount, chatsCount) ||
                other.chatsCount == chatsCount) &&
            (identical(other.helpfulCount, helpfulCount) ||
                other.helpfulCount == helpfulCount) &&
            (identical(other.isSuperUser, isSuperUser) ||
                other.isSuperUser == isSuperUser) &&
            (identical(other.superTier, superTier) ||
                other.superTier == superTier) &&
            const DeepCollectionEquality()
                .equals(other.superBadges, superBadges) &&
            (identical(other.isPremium, isPremium) ||
                other.isPremium == isPremium));
  }

  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  int get hashCode => Object.hashAll([
        runtimeType,
        uid,
        email,
        displayName,
        photoUrl,
        const DeepCollectionEquality().hash(favoriteIds),
        const DeepCollectionEquality().hash(preferredCategories),
        preferredLanguage,
        budgetRange,
        minRating,
        maxDistanceKm,
        contributionScore,
        placesCount,
        reviewsCount,
        chatsCount,
        helpfulCount,
        isSuperUser,
        superTier,
        const DeepCollectionEquality().hash(superBadges),
        isPremium
      ]);

  @override
  String toString() {
    return 'UserModel(uid: $uid, email: $email, displayName: $displayName, photoUrl: $photoUrl, favoriteIds: $favoriteIds, preferredCategories: $preferredCategories, preferredLanguage: $preferredLanguage, budgetRange: $budgetRange, minRating: $minRating, maxDistanceKm: $maxDistanceKm, contributionScore: $contributionScore, placesCount: $placesCount, reviewsCount: $reviewsCount, chatsCount: $chatsCount, helpfulCount: $helpfulCount, isSuperUser: $isSuperUser, superTier: $superTier, superBadges: $superBadges, isPremium: $isPremium)';
  }
}

/// @nodoc
abstract mixin class $UserModelCopyWith<$Res> {
  factory $UserModelCopyWith(UserModel value, $Res Function(UserModel) _then) =
      _$UserModelCopyWithImpl;
  @useResult
  $Res call(
      {String uid,
      String email,
      String? displayName,
      String? photoUrl,
      List<String> favoriteIds,
      List<String> preferredCategories,
      String preferredLanguage,
      String budgetRange,
      double minRating,
      double maxDistanceKm,
      int contributionScore,
      int placesCount,
      int reviewsCount,
      int chatsCount,
      int helpfulCount,
      bool isSuperUser,
      String superTier,
      List<String> superBadges,
      bool isPremium});
}

/// @nodoc
class _$UserModelCopyWithImpl<$Res> implements $UserModelCopyWith<$Res> {
  _$UserModelCopyWithImpl(this._self, this._then);

  final UserModel _self;
  final $Res Function(UserModel) _then;

  /// Create a copy of UserModel
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? uid = null,
    Object? email = null,
    Object? displayName = freezed,
    Object? photoUrl = freezed,
    Object? favoriteIds = null,
    Object? preferredCategories = null,
    Object? preferredLanguage = null,
    Object? budgetRange = null,
    Object? minRating = null,
    Object? maxDistanceKm = null,
    Object? contributionScore = null,
    Object? placesCount = null,
    Object? reviewsCount = null,
    Object? chatsCount = null,
    Object? helpfulCount = null,
    Object? isSuperUser = null,
    Object? superTier = null,
    Object? superBadges = null,
    Object? isPremium = null,
  }) {
    return _then(_self.copyWith(
      uid: null == uid
          ? _self.uid
          : uid // ignore: cast_nullable_to_non_nullable
              as String,
      email: null == email
          ? _self.email
          : email // ignore: cast_nullable_to_non_nullable
              as String,
      displayName: freezed == displayName
          ? _self.displayName
          : displayName // ignore: cast_nullable_to_non_nullable
              as String?,
      photoUrl: freezed == photoUrl
          ? _self.photoUrl
          : photoUrl // ignore: cast_nullable_to_non_nullable
              as String?,
      favoriteIds: null == favoriteIds
          ? _self.favoriteIds
          : favoriteIds // ignore: cast_nullable_to_non_nullable
              as List<String>,
      preferredCategories: null == preferredCategories
          ? _self.preferredCategories
          : preferredCategories // ignore: cast_nullable_to_non_nullable
              as List<String>,
      preferredLanguage: null == preferredLanguage
          ? _self.preferredLanguage
          : preferredLanguage // ignore: cast_nullable_to_non_nullable
              as String,
      budgetRange: null == budgetRange
          ? _self.budgetRange
          : budgetRange // ignore: cast_nullable_to_non_nullable
              as String,
      minRating: null == minRating
          ? _self.minRating
          : minRating // ignore: cast_nullable_to_non_nullable
              as double,
      maxDistanceKm: null == maxDistanceKm
          ? _self.maxDistanceKm
          : maxDistanceKm // ignore: cast_nullable_to_non_nullable
              as double,
      contributionScore: null == contributionScore
          ? _self.contributionScore
          : contributionScore // ignore: cast_nullable_to_non_nullable
              as int,
      placesCount: null == placesCount
          ? _self.placesCount
          : placesCount // ignore: cast_nullable_to_non_nullable
              as int,
      reviewsCount: null == reviewsCount
          ? _self.reviewsCount
          : reviewsCount // ignore: cast_nullable_to_non_nullable
              as int,
      chatsCount: null == chatsCount
          ? _self.chatsCount
          : chatsCount // ignore: cast_nullable_to_non_nullable
              as int,
      helpfulCount: null == helpfulCount
          ? _self.helpfulCount
          : helpfulCount // ignore: cast_nullable_to_non_nullable
              as int,
      isSuperUser: null == isSuperUser
          ? _self.isSuperUser
          : isSuperUser // ignore: cast_nullable_to_non_nullable
              as bool,
      superTier: null == superTier
          ? _self.superTier
          : superTier // ignore: cast_nullable_to_non_nullable
              as String,
      superBadges: null == superBadges
          ? _self.superBadges
          : superBadges // ignore: cast_nullable_to_non_nullable
              as List<String>,
      isPremium: null == isPremium
          ? _self.isPremium
          : isPremium // ignore: cast_nullable_to_non_nullable
              as bool,
    ));
  }
}

/// Adds pattern-matching-related methods to [UserModel].
extension UserModelPatterns on UserModel {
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
    TResult Function(_UserModel value)? $default, {
    required TResult orElse(),
  }) {
    final _that = this;
    switch (_that) {
      case _UserModel() when $default != null:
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
    TResult Function(_UserModel value) $default,
  ) {
    final _that = this;
    switch (_that) {
      case _UserModel():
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
    TResult? Function(_UserModel value)? $default,
  ) {
    final _that = this;
    switch (_that) {
      case _UserModel() when $default != null:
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
            String uid,
            String email,
            String? displayName,
            String? photoUrl,
            List<String> favoriteIds,
            List<String> preferredCategories,
            String preferredLanguage,
            String budgetRange,
            double minRating,
            double maxDistanceKm,
            int contributionScore,
            int placesCount,
            int reviewsCount,
            int chatsCount,
            int helpfulCount,
            bool isSuperUser,
            String superTier,
            List<String> superBadges,
            bool isPremium)?
        $default, {
    required TResult orElse(),
  }) {
    final _that = this;
    switch (_that) {
      case _UserModel() when $default != null:
        return $default(
            _that.uid,
            _that.email,
            _that.displayName,
            _that.photoUrl,
            _that.favoriteIds,
            _that.preferredCategories,
            _that.preferredLanguage,
            _that.budgetRange,
            _that.minRating,
            _that.maxDistanceKm,
            _that.contributionScore,
            _that.placesCount,
            _that.reviewsCount,
            _that.chatsCount,
            _that.helpfulCount,
            _that.isSuperUser,
            _that.superTier,
            _that.superBadges,
            _that.isPremium);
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
            String uid,
            String email,
            String? displayName,
            String? photoUrl,
            List<String> favoriteIds,
            List<String> preferredCategories,
            String preferredLanguage,
            String budgetRange,
            double minRating,
            double maxDistanceKm,
            int contributionScore,
            int placesCount,
            int reviewsCount,
            int chatsCount,
            int helpfulCount,
            bool isSuperUser,
            String superTier,
            List<String> superBadges,
            bool isPremium)
        $default,
  ) {
    final _that = this;
    switch (_that) {
      case _UserModel():
        return $default(
            _that.uid,
            _that.email,
            _that.displayName,
            _that.photoUrl,
            _that.favoriteIds,
            _that.preferredCategories,
            _that.preferredLanguage,
            _that.budgetRange,
            _that.minRating,
            _that.maxDistanceKm,
            _that.contributionScore,
            _that.placesCount,
            _that.reviewsCount,
            _that.chatsCount,
            _that.helpfulCount,
            _that.isSuperUser,
            _that.superTier,
            _that.superBadges,
            _that.isPremium);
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
            String uid,
            String email,
            String? displayName,
            String? photoUrl,
            List<String> favoriteIds,
            List<String> preferredCategories,
            String preferredLanguage,
            String budgetRange,
            double minRating,
            double maxDistanceKm,
            int contributionScore,
            int placesCount,
            int reviewsCount,
            int chatsCount,
            int helpfulCount,
            bool isSuperUser,
            String superTier,
            List<String> superBadges,
            bool isPremium)?
        $default,
  ) {
    final _that = this;
    switch (_that) {
      case _UserModel() when $default != null:
        return $default(
            _that.uid,
            _that.email,
            _that.displayName,
            _that.photoUrl,
            _that.favoriteIds,
            _that.preferredCategories,
            _that.preferredLanguage,
            _that.budgetRange,
            _that.minRating,
            _that.maxDistanceKm,
            _that.contributionScore,
            _that.placesCount,
            _that.reviewsCount,
            _that.chatsCount,
            _that.helpfulCount,
            _that.isSuperUser,
            _that.superTier,
            _that.superBadges,
            _that.isPremium);
      case _:
        return null;
    }
  }
}

/// @nodoc
@JsonSerializable()
class _UserModel implements UserModel {
  const _UserModel(
      {required this.uid,
      required this.email,
      this.displayName,
      this.photoUrl,
      final List<String> favoriteIds = const [],
      final List<String> preferredCategories = const [],
      this.preferredLanguage = '',
      this.budgetRange = '',
      this.minRating = 0,
      this.maxDistanceKm = 500,
      this.contributionScore = 0,
      this.placesCount = 0,
      this.reviewsCount = 0,
      this.chatsCount = 0,
      this.helpfulCount = 0,
      this.isSuperUser = false,
      this.superTier = '',
      final List<String> superBadges = const [],
      this.isPremium = false})
      : _favoriteIds = favoriteIds,
        _preferredCategories = preferredCategories,
        _superBadges = superBadges;
  factory _UserModel.fromJson(Map<String, dynamic> json) =>
      _$UserModelFromJson(json);

  @override
  final String uid;
  @override
  final String email;
  @override
  final String? displayName;
  @override
  final String? photoUrl;
  final List<String> _favoriteIds;
  @override
  @JsonKey()
  List<String> get favoriteIds {
    if (_favoriteIds is EqualUnmodifiableListView) return _favoriteIds;
    // ignore: implicit_dynamic_type
    return EqualUnmodifiableListView(_favoriteIds);
  }

  final List<String> _preferredCategories;
  @override
  @JsonKey()
  List<String> get preferredCategories {
    if (_preferredCategories is EqualUnmodifiableListView)
      return _preferredCategories;
    // ignore: implicit_dynamic_type
    return EqualUnmodifiableListView(_preferredCategories);
  }

  @override
  @JsonKey()
  final String preferredLanguage;
  @override
  @JsonKey()
  final String budgetRange;
  @override
  @JsonKey()
  final double minRating;
  @override
  @JsonKey()
  final double maxDistanceKm;
  @override
  @JsonKey()
  final int contributionScore;
  @override
  @JsonKey()
  final int placesCount;
  @override
  @JsonKey()
  final int reviewsCount;
  @override
  @JsonKey()
  final int chatsCount;
  @override
  @JsonKey()
  final int helpfulCount;
  @override
  @JsonKey()
  final bool isSuperUser;
  @override
  @JsonKey()
  final String superTier;
  final List<String> _superBadges;
  @override
  @JsonKey()
  List<String> get superBadges {
    if (_superBadges is EqualUnmodifiableListView) return _superBadges;
    // ignore: implicit_dynamic_type
    return EqualUnmodifiableListView(_superBadges);
  }

  @override
  @JsonKey()
  final bool isPremium;

  /// Create a copy of UserModel
  /// with the given fields replaced by the non-null parameter values.
  @override
  @JsonKey(includeFromJson: false, includeToJson: false)
  @pragma('vm:prefer-inline')
  _$UserModelCopyWith<_UserModel> get copyWith =>
      __$UserModelCopyWithImpl<_UserModel>(this, _$identity);

  @override
  Map<String, dynamic> toJson() {
    return _$UserModelToJson(
      this,
    );
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is _UserModel &&
            (identical(other.uid, uid) || other.uid == uid) &&
            (identical(other.email, email) || other.email == email) &&
            (identical(other.displayName, displayName) ||
                other.displayName == displayName) &&
            (identical(other.photoUrl, photoUrl) ||
                other.photoUrl == photoUrl) &&
            const DeepCollectionEquality()
                .equals(other._favoriteIds, _favoriteIds) &&
            const DeepCollectionEquality()
                .equals(other._preferredCategories, _preferredCategories) &&
            (identical(other.preferredLanguage, preferredLanguage) ||
                other.preferredLanguage == preferredLanguage) &&
            (identical(other.budgetRange, budgetRange) ||
                other.budgetRange == budgetRange) &&
            (identical(other.minRating, minRating) ||
                other.minRating == minRating) &&
            (identical(other.maxDistanceKm, maxDistanceKm) ||
                other.maxDistanceKm == maxDistanceKm) &&
            (identical(other.contributionScore, contributionScore) ||
                other.contributionScore == contributionScore) &&
            (identical(other.placesCount, placesCount) ||
                other.placesCount == placesCount) &&
            (identical(other.reviewsCount, reviewsCount) ||
                other.reviewsCount == reviewsCount) &&
            (identical(other.chatsCount, chatsCount) ||
                other.chatsCount == chatsCount) &&
            (identical(other.helpfulCount, helpfulCount) ||
                other.helpfulCount == helpfulCount) &&
            (identical(other.isSuperUser, isSuperUser) ||
                other.isSuperUser == isSuperUser) &&
            (identical(other.superTier, superTier) ||
                other.superTier == superTier) &&
            const DeepCollectionEquality()
                .equals(other._superBadges, _superBadges) &&
            (identical(other.isPremium, isPremium) ||
                other.isPremium == isPremium));
  }

  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  int get hashCode => Object.hashAll([
        runtimeType,
        uid,
        email,
        displayName,
        photoUrl,
        const DeepCollectionEquality().hash(_favoriteIds),
        const DeepCollectionEquality().hash(_preferredCategories),
        preferredLanguage,
        budgetRange,
        minRating,
        maxDistanceKm,
        contributionScore,
        placesCount,
        reviewsCount,
        chatsCount,
        helpfulCount,
        isSuperUser,
        superTier,
        const DeepCollectionEquality().hash(_superBadges),
        isPremium
      ]);

  @override
  String toString() {
    return 'UserModel(uid: $uid, email: $email, displayName: $displayName, photoUrl: $photoUrl, favoriteIds: $favoriteIds, preferredCategories: $preferredCategories, preferredLanguage: $preferredLanguage, budgetRange: $budgetRange, minRating: $minRating, maxDistanceKm: $maxDistanceKm, contributionScore: $contributionScore, placesCount: $placesCount, reviewsCount: $reviewsCount, chatsCount: $chatsCount, helpfulCount: $helpfulCount, isSuperUser: $isSuperUser, superTier: $superTier, superBadges: $superBadges, isPremium: $isPremium)';
  }
}

/// @nodoc
abstract mixin class _$UserModelCopyWith<$Res>
    implements $UserModelCopyWith<$Res> {
  factory _$UserModelCopyWith(
          _UserModel value, $Res Function(_UserModel) _then) =
      __$UserModelCopyWithImpl;
  @override
  @useResult
  $Res call(
      {String uid,
      String email,
      String? displayName,
      String? photoUrl,
      List<String> favoriteIds,
      List<String> preferredCategories,
      String preferredLanguage,
      String budgetRange,
      double minRating,
      double maxDistanceKm,
      int contributionScore,
      int placesCount,
      int reviewsCount,
      int chatsCount,
      int helpfulCount,
      bool isSuperUser,
      String superTier,
      List<String> superBadges,
      bool isPremium});
}

/// @nodoc
class __$UserModelCopyWithImpl<$Res> implements _$UserModelCopyWith<$Res> {
  __$UserModelCopyWithImpl(this._self, this._then);

  final _UserModel _self;
  final $Res Function(_UserModel) _then;

  /// Create a copy of UserModel
  /// with the given fields replaced by the non-null parameter values.
  @override
  @pragma('vm:prefer-inline')
  $Res call({
    Object? uid = null,
    Object? email = null,
    Object? displayName = freezed,
    Object? photoUrl = freezed,
    Object? favoriteIds = null,
    Object? preferredCategories = null,
    Object? preferredLanguage = null,
    Object? budgetRange = null,
    Object? minRating = null,
    Object? maxDistanceKm = null,
    Object? contributionScore = null,
    Object? placesCount = null,
    Object? reviewsCount = null,
    Object? chatsCount = null,
    Object? helpfulCount = null,
    Object? isSuperUser = null,
    Object? superTier = null,
    Object? superBadges = null,
    Object? isPremium = null,
  }) {
    return _then(_UserModel(
      uid: null == uid
          ? _self.uid
          : uid // ignore: cast_nullable_to_non_nullable
              as String,
      email: null == email
          ? _self.email
          : email // ignore: cast_nullable_to_non_nullable
              as String,
      displayName: freezed == displayName
          ? _self.displayName
          : displayName // ignore: cast_nullable_to_non_nullable
              as String?,
      photoUrl: freezed == photoUrl
          ? _self.photoUrl
          : photoUrl // ignore: cast_nullable_to_non_nullable
              as String?,
      favoriteIds: null == favoriteIds
          ? _self._favoriteIds
          : favoriteIds // ignore: cast_nullable_to_non_nullable
              as List<String>,
      preferredCategories: null == preferredCategories
          ? _self._preferredCategories
          : preferredCategories // ignore: cast_nullable_to_non_nullable
              as List<String>,
      preferredLanguage: null == preferredLanguage
          ? _self.preferredLanguage
          : preferredLanguage // ignore: cast_nullable_to_non_nullable
              as String,
      budgetRange: null == budgetRange
          ? _self.budgetRange
          : budgetRange // ignore: cast_nullable_to_non_nullable
              as String,
      minRating: null == minRating
          ? _self.minRating
          : minRating // ignore: cast_nullable_to_non_nullable
              as double,
      maxDistanceKm: null == maxDistanceKm
          ? _self.maxDistanceKm
          : maxDistanceKm // ignore: cast_nullable_to_non_nullable
              as double,
      contributionScore: null == contributionScore
          ? _self.contributionScore
          : contributionScore // ignore: cast_nullable_to_non_nullable
              as int,
      placesCount: null == placesCount
          ? _self.placesCount
          : placesCount // ignore: cast_nullable_to_non_nullable
              as int,
      reviewsCount: null == reviewsCount
          ? _self.reviewsCount
          : reviewsCount // ignore: cast_nullable_to_non_nullable
              as int,
      chatsCount: null == chatsCount
          ? _self.chatsCount
          : chatsCount // ignore: cast_nullable_to_non_nullable
              as int,
      helpfulCount: null == helpfulCount
          ? _self.helpfulCount
          : helpfulCount // ignore: cast_nullable_to_non_nullable
              as int,
      isSuperUser: null == isSuperUser
          ? _self.isSuperUser
          : isSuperUser // ignore: cast_nullable_to_non_nullable
              as bool,
      superTier: null == superTier
          ? _self.superTier
          : superTier // ignore: cast_nullable_to_non_nullable
              as String,
      superBadges: null == superBadges
          ? _self._superBadges
          : superBadges // ignore: cast_nullable_to_non_nullable
              as List<String>,
      isPremium: null == isPremium
          ? _self.isPremium
          : isPremium // ignore: cast_nullable_to_non_nullable
              as bool,
    ));
  }
}

// dart format on
