// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'chat_meta.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$ChatMeta {
  String get id;
  List<String> get participantIds;
  String get lastMessage;
  DateTime get lastMessageAt;
  String? get placeId;
  String? get placeName;
  String? get lastSenderId;
  String? get ownerId;
  List<String> get blockedUserIds;

  /// Create a copy of ChatMeta
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  @pragma('vm:prefer-inline')
  $ChatMetaCopyWith<ChatMeta> get copyWith =>
      _$ChatMetaCopyWithImpl<ChatMeta>(this as ChatMeta, _$identity);

  /// Serializes this ChatMeta to a JSON map.
  Map<String, dynamic> toJson();

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is ChatMeta &&
            (identical(other.id, id) || other.id == id) &&
            const DeepCollectionEquality()
                .equals(other.participantIds, participantIds) &&
            (identical(other.lastMessage, lastMessage) ||
                other.lastMessage == lastMessage) &&
            (identical(other.lastMessageAt, lastMessageAt) ||
                other.lastMessageAt == lastMessageAt) &&
            (identical(other.placeId, placeId) || other.placeId == placeId) &&
            (identical(other.placeName, placeName) ||
                other.placeName == placeName) &&
            (identical(other.lastSenderId, lastSenderId) ||
                other.lastSenderId == lastSenderId) &&
            (identical(other.ownerId, ownerId) || other.ownerId == ownerId) &&
            const DeepCollectionEquality()
                .equals(other.blockedUserIds, blockedUserIds));
  }

  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  int get hashCode => Object.hash(
      runtimeType,
      id,
      const DeepCollectionEquality().hash(participantIds),
      lastMessage,
      lastMessageAt,
      placeId,
      placeName,
      lastSenderId,
      ownerId,
      const DeepCollectionEquality().hash(blockedUserIds));

  @override
  String toString() {
    return 'ChatMeta(id: $id, participantIds: $participantIds, lastMessage: $lastMessage, lastMessageAt: $lastMessageAt, placeId: $placeId, placeName: $placeName, lastSenderId: $lastSenderId, ownerId: $ownerId, blockedUserIds: $blockedUserIds)';
  }
}

/// @nodoc
abstract mixin class $ChatMetaCopyWith<$Res> {
  factory $ChatMetaCopyWith(ChatMeta value, $Res Function(ChatMeta) _then) =
      _$ChatMetaCopyWithImpl;
  @useResult
  $Res call(
      {String id,
      List<String> participantIds,
      String lastMessage,
      DateTime lastMessageAt,
      String? placeId,
      String? placeName,
      String? lastSenderId,
      String? ownerId,
      List<String> blockedUserIds});
}

/// @nodoc
class _$ChatMetaCopyWithImpl<$Res> implements $ChatMetaCopyWith<$Res> {
  _$ChatMetaCopyWithImpl(this._self, this._then);

  final ChatMeta _self;
  final $Res Function(ChatMeta) _then;

  /// Create a copy of ChatMeta
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? id = null,
    Object? participantIds = null,
    Object? lastMessage = null,
    Object? lastMessageAt = null,
    Object? placeId = freezed,
    Object? placeName = freezed,
    Object? lastSenderId = freezed,
    Object? ownerId = freezed,
    Object? blockedUserIds = null,
  }) {
    return _then(_self.copyWith(
      id: null == id
          ? _self.id
          : id // ignore: cast_nullable_to_non_nullable
              as String,
      participantIds: null == participantIds
          ? _self.participantIds
          : participantIds // ignore: cast_nullable_to_non_nullable
              as List<String>,
      lastMessage: null == lastMessage
          ? _self.lastMessage
          : lastMessage // ignore: cast_nullable_to_non_nullable
              as String,
      lastMessageAt: null == lastMessageAt
          ? _self.lastMessageAt
          : lastMessageAt // ignore: cast_nullable_to_non_nullable
              as DateTime,
      placeId: freezed == placeId
          ? _self.placeId
          : placeId // ignore: cast_nullable_to_non_nullable
              as String?,
      placeName: freezed == placeName
          ? _self.placeName
          : placeName // ignore: cast_nullable_to_non_nullable
              as String?,
      lastSenderId: freezed == lastSenderId
          ? _self.lastSenderId
          : lastSenderId // ignore: cast_nullable_to_non_nullable
              as String?,
      ownerId: freezed == ownerId
          ? _self.ownerId
          : ownerId // ignore: cast_nullable_to_non_nullable
              as String?,
      blockedUserIds: null == blockedUserIds
          ? _self.blockedUserIds
          : blockedUserIds // ignore: cast_nullable_to_non_nullable
              as List<String>,
    ));
  }
}

/// Adds pattern-matching-related methods to [ChatMeta].
extension ChatMetaPatterns on ChatMeta {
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
    TResult Function(_ChatMeta value)? $default, {
    required TResult orElse(),
  }) {
    final _that = this;
    switch (_that) {
      case _ChatMeta() when $default != null:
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
    TResult Function(_ChatMeta value) $default,
  ) {
    final _that = this;
    switch (_that) {
      case _ChatMeta():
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
    TResult? Function(_ChatMeta value)? $default,
  ) {
    final _that = this;
    switch (_that) {
      case _ChatMeta() when $default != null:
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
            List<String> participantIds,
            String lastMessage,
            DateTime lastMessageAt,
            String? placeId,
            String? placeName,
            String? lastSenderId,
            String? ownerId,
            List<String> blockedUserIds)?
        $default, {
    required TResult orElse(),
  }) {
    final _that = this;
    switch (_that) {
      case _ChatMeta() when $default != null:
        return $default(
            _that.id,
            _that.participantIds,
            _that.lastMessage,
            _that.lastMessageAt,
            _that.placeId,
            _that.placeName,
            _that.lastSenderId,
            _that.ownerId,
            _that.blockedUserIds);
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
            List<String> participantIds,
            String lastMessage,
            DateTime lastMessageAt,
            String? placeId,
            String? placeName,
            String? lastSenderId,
            String? ownerId,
            List<String> blockedUserIds)
        $default,
  ) {
    final _that = this;
    switch (_that) {
      case _ChatMeta():
        return $default(
            _that.id,
            _that.participantIds,
            _that.lastMessage,
            _that.lastMessageAt,
            _that.placeId,
            _that.placeName,
            _that.lastSenderId,
            _that.ownerId,
            _that.blockedUserIds);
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
            List<String> participantIds,
            String lastMessage,
            DateTime lastMessageAt,
            String? placeId,
            String? placeName,
            String? lastSenderId,
            String? ownerId,
            List<String> blockedUserIds)?
        $default,
  ) {
    final _that = this;
    switch (_that) {
      case _ChatMeta() when $default != null:
        return $default(
            _that.id,
            _that.participantIds,
            _that.lastMessage,
            _that.lastMessageAt,
            _that.placeId,
            _that.placeName,
            _that.lastSenderId,
            _that.ownerId,
            _that.blockedUserIds);
      case _:
        return null;
    }
  }
}

/// @nodoc
@JsonSerializable()
class _ChatMeta extends ChatMeta {
  const _ChatMeta(
      {required this.id,
      required final List<String> participantIds,
      this.lastMessage = '',
      required this.lastMessageAt,
      this.placeId,
      this.placeName,
      this.lastSenderId,
      this.ownerId,
      final List<String> blockedUserIds = const []})
      : _participantIds = participantIds,
        _blockedUserIds = blockedUserIds,
        super._();
  factory _ChatMeta.fromJson(Map<String, dynamic> json) =>
      _$ChatMetaFromJson(json);

  @override
  final String id;
  final List<String> _participantIds;
  @override
  List<String> get participantIds {
    if (_participantIds is EqualUnmodifiableListView) return _participantIds;
    // ignore: implicit_dynamic_type
    return EqualUnmodifiableListView(_participantIds);
  }

  @override
  @JsonKey()
  final String lastMessage;
  @override
  final DateTime lastMessageAt;
  @override
  final String? placeId;
  @override
  final String? placeName;
  @override
  final String? lastSenderId;
  @override
  final String? ownerId;
  final List<String> _blockedUserIds;
  @override
  @JsonKey()
  List<String> get blockedUserIds {
    if (_blockedUserIds is EqualUnmodifiableListView) return _blockedUserIds;
    // ignore: implicit_dynamic_type
    return EqualUnmodifiableListView(_blockedUserIds);
  }

  /// Create a copy of ChatMeta
  /// with the given fields replaced by the non-null parameter values.
  @override
  @JsonKey(includeFromJson: false, includeToJson: false)
  @pragma('vm:prefer-inline')
  _$ChatMetaCopyWith<_ChatMeta> get copyWith =>
      __$ChatMetaCopyWithImpl<_ChatMeta>(this, _$identity);

  @override
  Map<String, dynamic> toJson() {
    return _$ChatMetaToJson(
      this,
    );
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is _ChatMeta &&
            (identical(other.id, id) || other.id == id) &&
            const DeepCollectionEquality()
                .equals(other._participantIds, _participantIds) &&
            (identical(other.lastMessage, lastMessage) ||
                other.lastMessage == lastMessage) &&
            (identical(other.lastMessageAt, lastMessageAt) ||
                other.lastMessageAt == lastMessageAt) &&
            (identical(other.placeId, placeId) || other.placeId == placeId) &&
            (identical(other.placeName, placeName) ||
                other.placeName == placeName) &&
            (identical(other.lastSenderId, lastSenderId) ||
                other.lastSenderId == lastSenderId) &&
            (identical(other.ownerId, ownerId) || other.ownerId == ownerId) &&
            const DeepCollectionEquality()
                .equals(other._blockedUserIds, _blockedUserIds));
  }

  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  int get hashCode => Object.hash(
      runtimeType,
      id,
      const DeepCollectionEquality().hash(_participantIds),
      lastMessage,
      lastMessageAt,
      placeId,
      placeName,
      lastSenderId,
      ownerId,
      const DeepCollectionEquality().hash(_blockedUserIds));

  @override
  String toString() {
    return 'ChatMeta(id: $id, participantIds: $participantIds, lastMessage: $lastMessage, lastMessageAt: $lastMessageAt, placeId: $placeId, placeName: $placeName, lastSenderId: $lastSenderId, ownerId: $ownerId, blockedUserIds: $blockedUserIds)';
  }
}

/// @nodoc
abstract mixin class _$ChatMetaCopyWith<$Res>
    implements $ChatMetaCopyWith<$Res> {
  factory _$ChatMetaCopyWith(_ChatMeta value, $Res Function(_ChatMeta) _then) =
      __$ChatMetaCopyWithImpl;
  @override
  @useResult
  $Res call(
      {String id,
      List<String> participantIds,
      String lastMessage,
      DateTime lastMessageAt,
      String? placeId,
      String? placeName,
      String? lastSenderId,
      String? ownerId,
      List<String> blockedUserIds});
}

/// @nodoc
class __$ChatMetaCopyWithImpl<$Res> implements _$ChatMetaCopyWith<$Res> {
  __$ChatMetaCopyWithImpl(this._self, this._then);

  final _ChatMeta _self;
  final $Res Function(_ChatMeta) _then;

  /// Create a copy of ChatMeta
  /// with the given fields replaced by the non-null parameter values.
  @override
  @pragma('vm:prefer-inline')
  $Res call({
    Object? id = null,
    Object? participantIds = null,
    Object? lastMessage = null,
    Object? lastMessageAt = null,
    Object? placeId = freezed,
    Object? placeName = freezed,
    Object? lastSenderId = freezed,
    Object? ownerId = freezed,
    Object? blockedUserIds = null,
  }) {
    return _then(_ChatMeta(
      id: null == id
          ? _self.id
          : id // ignore: cast_nullable_to_non_nullable
              as String,
      participantIds: null == participantIds
          ? _self._participantIds
          : participantIds // ignore: cast_nullable_to_non_nullable
              as List<String>,
      lastMessage: null == lastMessage
          ? _self.lastMessage
          : lastMessage // ignore: cast_nullable_to_non_nullable
              as String,
      lastMessageAt: null == lastMessageAt
          ? _self.lastMessageAt
          : lastMessageAt // ignore: cast_nullable_to_non_nullable
              as DateTime,
      placeId: freezed == placeId
          ? _self.placeId
          : placeId // ignore: cast_nullable_to_non_nullable
              as String?,
      placeName: freezed == placeName
          ? _self.placeName
          : placeName // ignore: cast_nullable_to_non_nullable
              as String?,
      lastSenderId: freezed == lastSenderId
          ? _self.lastSenderId
          : lastSenderId // ignore: cast_nullable_to_non_nullable
              as String?,
      ownerId: freezed == ownerId
          ? _self.ownerId
          : ownerId // ignore: cast_nullable_to_non_nullable
              as String?,
      blockedUserIds: null == blockedUserIds
          ? _self._blockedUserIds
          : blockedUserIds // ignore: cast_nullable_to_non_nullable
              as List<String>,
    ));
  }
}

// dart format on
