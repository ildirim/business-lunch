// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'qr_models.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$QrRef {

 String get id; String get name;
/// Create a copy of QrRef
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$QrRefCopyWith<QrRef> get copyWith => _$QrRefCopyWithImpl<QrRef>(this as QrRef, _$identity);

  /// Serializes this QrRef to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as QrRef;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is QrRef&&(identical(other.id, _this.id) || other.id == _this.id)&&(identical(other.name, _this.name) || other.name == _this.name));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as QrRef;
  return Object.hash(runtimeType,_this.id,_this.name);
}

@override
String toString() {
  final _this = this as QrRef;
  return 'QrRef(id: ${_this.id}, name: ${_this.name})';
}


}

/// @nodoc
abstract mixin class $QrRefCopyWith<$Res>  {
  factory $QrRefCopyWith(QrRef value, $Res Function(QrRef) _then) = _$QrRefCopyWithImpl;
@useResult
$Res call({
 String id, String name
});




}
/// @nodoc
class _$QrRefCopyWithImpl<$Res>
    implements $QrRefCopyWith<$Res> {
  _$QrRefCopyWithImpl(this._self, this._then);

  final QrRef _self;
  final $Res Function(QrRef) _then;

/// Create a copy of QrRef
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? name = null,}) {
  return _then(QrRef(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,name: null == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String,
  ));
}

}


/// Adds pattern-matching-related methods to [QrRef].
extension QrRefPatterns on QrRef {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _QrRef value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _QrRef() when $default != null:
return $default(_that);case _:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _QrRef value)  $default,){
final _that = this;
switch (_that) {
case _QrRef():
return $default(_that);case _:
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _QrRef value)?  $default,){
final _that = this;
switch (_that) {
case _QrRef() when $default != null:
return $default(_that);case _:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String id,  String name)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _QrRef() when $default != null:
return $default(_that.id,_that.name);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String id,  String name)  $default,) {final _that = this;
switch (_that) {
case _QrRef():
return $default(_that.id,_that.name);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String id,  String name)?  $default,) {final _that = this;
switch (_that) {
case _QrRef() when $default != null:
return $default(_that.id,_that.name);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _QrRef implements QrRef {
  const _QrRef({required this.id, required this.name});
  factory _QrRef.fromJson(Map<String, dynamic> json) => _$QrRefFromJson(json);

@override final  String id;
@override final  String name;

/// Create a copy of QrRef
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$QrRefCopyWith<_QrRef> get copyWith => __$QrRefCopyWithImpl<_QrRef>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$QrRefToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _QrRef&&(identical(other.id, id) || other.id == id)&&(identical(other.name, name) || other.name == name));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,id,name);
}

@override
String toString() {
    return 'QrRef(id: $id, name: $name)';
}


}

/// @nodoc
abstract mixin class _$QrRefCopyWith<$Res> implements $QrRefCopyWith<$Res> {
  factory _$QrRefCopyWith(_QrRef value, $Res Function(_QrRef) _then) = __$QrRefCopyWithImpl;
@override @useResult
$Res call({
 String id, String name
});




}
/// @nodoc
class __$QrRefCopyWithImpl<$Res>
    implements _$QrRefCopyWith<$Res> {
  __$QrRefCopyWithImpl(this._self, this._then);

  final _QrRef _self;
  final $Res Function(_QrRef) _then;

/// Create a copy of QrRef
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? name = null,}) {
  return _then(_QrRef(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,name: null == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String,
  ));
}


}


/// @nodoc
mixin _$QrToken {

 String get tokenId; String get qrPayload; DateTime get expiresAt; int get ttlSeconds; QrRef get branch; QrRef get menu; double get distanceMeters; Remaining get remaining;
/// Create a copy of QrToken
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$QrTokenCopyWith<QrToken> get copyWith => _$QrTokenCopyWithImpl<QrToken>(this as QrToken, _$identity);

  /// Serializes this QrToken to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as QrToken;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is QrToken&&(identical(other.tokenId, _this.tokenId) || other.tokenId == _this.tokenId)&&(identical(other.qrPayload, _this.qrPayload) || other.qrPayload == _this.qrPayload)&&(identical(other.expiresAt, _this.expiresAt) || other.expiresAt == _this.expiresAt)&&(identical(other.ttlSeconds, _this.ttlSeconds) || other.ttlSeconds == _this.ttlSeconds)&&(identical(other.branch, _this.branch) || other.branch == _this.branch)&&(identical(other.menu, _this.menu) || other.menu == _this.menu)&&(identical(other.distanceMeters, _this.distanceMeters) || other.distanceMeters == _this.distanceMeters)&&(identical(other.remaining, _this.remaining) || other.remaining == _this.remaining));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as QrToken;
  return Object.hash(runtimeType,_this.tokenId,_this.qrPayload,_this.expiresAt,_this.ttlSeconds,_this.branch,_this.menu,_this.distanceMeters,_this.remaining);
}

@override
String toString() {
  final _this = this as QrToken;
  return 'QrToken(tokenId: ${_this.tokenId}, qrPayload: ${_this.qrPayload}, expiresAt: ${_this.expiresAt}, ttlSeconds: ${_this.ttlSeconds}, branch: ${_this.branch}, menu: ${_this.menu}, distanceMeters: ${_this.distanceMeters}, remaining: ${_this.remaining})';
}


}

/// @nodoc
abstract mixin class $QrTokenCopyWith<$Res>  {
  factory $QrTokenCopyWith(QrToken value, $Res Function(QrToken) _then) = _$QrTokenCopyWithImpl;
@useResult
$Res call({
 String tokenId, String qrPayload, DateTime expiresAt, int ttlSeconds, QrRef branch, QrRef menu, double distanceMeters, Remaining remaining
});


$QrRefCopyWith<$Res> get branch;$QrRefCopyWith<$Res> get menu;$RemainingCopyWith<$Res> get remaining;

}
/// @nodoc
class _$QrTokenCopyWithImpl<$Res>
    implements $QrTokenCopyWith<$Res> {
  _$QrTokenCopyWithImpl(this._self, this._then);

  final QrToken _self;
  final $Res Function(QrToken) _then;

/// Create a copy of QrToken
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? tokenId = null,Object? qrPayload = null,Object? expiresAt = null,Object? ttlSeconds = null,Object? branch = null,Object? menu = null,Object? distanceMeters = null,Object? remaining = null,}) {
  return _then(QrToken(
tokenId: null == tokenId ? _self.tokenId : tokenId // ignore: cast_nullable_to_non_nullable
as String,qrPayload: null == qrPayload ? _self.qrPayload : qrPayload // ignore: cast_nullable_to_non_nullable
as String,expiresAt: null == expiresAt ? _self.expiresAt : expiresAt // ignore: cast_nullable_to_non_nullable
as DateTime,ttlSeconds: null == ttlSeconds ? _self.ttlSeconds : ttlSeconds // ignore: cast_nullable_to_non_nullable
as int,branch: null == branch ? _self.branch : branch // ignore: cast_nullable_to_non_nullable
as QrRef,menu: null == menu ? _self.menu : menu // ignore: cast_nullable_to_non_nullable
as QrRef,distanceMeters: null == distanceMeters ? _self.distanceMeters : distanceMeters // ignore: cast_nullable_to_non_nullable
as double,remaining: null == remaining ? _self.remaining : remaining // ignore: cast_nullable_to_non_nullable
as Remaining,
  ));
}
/// Create a copy of QrToken
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$QrRefCopyWith<$Res> get branch {
  
  return $QrRefCopyWith<$Res>(_self.branch, (value) {
    return _then(_self.copyWith(branch: value));
  });
}/// Create a copy of QrToken
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$QrRefCopyWith<$Res> get menu {
  
  return $QrRefCopyWith<$Res>(_self.menu, (value) {
    return _then(_self.copyWith(menu: value));
  });
}/// Create a copy of QrToken
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$RemainingCopyWith<$Res> get remaining {
  
  return $RemainingCopyWith<$Res>(_self.remaining, (value) {
    return _then(_self.copyWith(remaining: value));
  });
}
}


/// Adds pattern-matching-related methods to [QrToken].
extension QrTokenPatterns on QrToken {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _QrToken value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _QrToken() when $default != null:
return $default(_that);case _:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _QrToken value)  $default,){
final _that = this;
switch (_that) {
case _QrToken():
return $default(_that);case _:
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _QrToken value)?  $default,){
final _that = this;
switch (_that) {
case _QrToken() when $default != null:
return $default(_that);case _:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String tokenId,  String qrPayload,  DateTime expiresAt,  int ttlSeconds,  QrRef branch,  QrRef menu,  double distanceMeters,  Remaining remaining)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _QrToken() when $default != null:
return $default(_that.tokenId,_that.qrPayload,_that.expiresAt,_that.ttlSeconds,_that.branch,_that.menu,_that.distanceMeters,_that.remaining);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String tokenId,  String qrPayload,  DateTime expiresAt,  int ttlSeconds,  QrRef branch,  QrRef menu,  double distanceMeters,  Remaining remaining)  $default,) {final _that = this;
switch (_that) {
case _QrToken():
return $default(_that.tokenId,_that.qrPayload,_that.expiresAt,_that.ttlSeconds,_that.branch,_that.menu,_that.distanceMeters,_that.remaining);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String tokenId,  String qrPayload,  DateTime expiresAt,  int ttlSeconds,  QrRef branch,  QrRef menu,  double distanceMeters,  Remaining remaining)?  $default,) {final _that = this;
switch (_that) {
case _QrToken() when $default != null:
return $default(_that.tokenId,_that.qrPayload,_that.expiresAt,_that.ttlSeconds,_that.branch,_that.menu,_that.distanceMeters,_that.remaining);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _QrToken implements QrToken {
  const _QrToken({required this.tokenId, required this.qrPayload, required this.expiresAt, required this.ttlSeconds, required this.branch, required this.menu, required this.distanceMeters, required this.remaining});
  factory _QrToken.fromJson(Map<String, dynamic> json) => _$QrTokenFromJson(json);

@override final  String tokenId;
@override final  String qrPayload;
@override final  DateTime expiresAt;
@override final  int ttlSeconds;
@override final  QrRef branch;
@override final  QrRef menu;
@override final  double distanceMeters;
@override final  Remaining remaining;

/// Create a copy of QrToken
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$QrTokenCopyWith<_QrToken> get copyWith => __$QrTokenCopyWithImpl<_QrToken>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$QrTokenToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _QrToken&&(identical(other.tokenId, tokenId) || other.tokenId == tokenId)&&(identical(other.qrPayload, qrPayload) || other.qrPayload == qrPayload)&&(identical(other.expiresAt, expiresAt) || other.expiresAt == expiresAt)&&(identical(other.ttlSeconds, ttlSeconds) || other.ttlSeconds == ttlSeconds)&&(identical(other.branch, branch) || other.branch == branch)&&(identical(other.menu, menu) || other.menu == menu)&&(identical(other.distanceMeters, distanceMeters) || other.distanceMeters == distanceMeters)&&(identical(other.remaining, remaining) || other.remaining == remaining));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,tokenId,qrPayload,expiresAt,ttlSeconds,branch,menu,distanceMeters,remaining);
}

@override
String toString() {
    return 'QrToken(tokenId: $tokenId, qrPayload: $qrPayload, expiresAt: $expiresAt, ttlSeconds: $ttlSeconds, branch: $branch, menu: $menu, distanceMeters: $distanceMeters, remaining: $remaining)';
}


}

/// @nodoc
abstract mixin class _$QrTokenCopyWith<$Res> implements $QrTokenCopyWith<$Res> {
  factory _$QrTokenCopyWith(_QrToken value, $Res Function(_QrToken) _then) = __$QrTokenCopyWithImpl;
@override @useResult
$Res call({
 String tokenId, String qrPayload, DateTime expiresAt, int ttlSeconds, QrRef branch, QrRef menu, double distanceMeters, Remaining remaining
});


@override $QrRefCopyWith<$Res> get branch;@override $QrRefCopyWith<$Res> get menu;@override $RemainingCopyWith<$Res> get remaining;

}
/// @nodoc
class __$QrTokenCopyWithImpl<$Res>
    implements _$QrTokenCopyWith<$Res> {
  __$QrTokenCopyWithImpl(this._self, this._then);

  final _QrToken _self;
  final $Res Function(_QrToken) _then;

/// Create a copy of QrToken
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? tokenId = null,Object? qrPayload = null,Object? expiresAt = null,Object? ttlSeconds = null,Object? branch = null,Object? menu = null,Object? distanceMeters = null,Object? remaining = null,}) {
  return _then(_QrToken(
tokenId: null == tokenId ? _self.tokenId : tokenId // ignore: cast_nullable_to_non_nullable
as String,qrPayload: null == qrPayload ? _self.qrPayload : qrPayload // ignore: cast_nullable_to_non_nullable
as String,expiresAt: null == expiresAt ? _self.expiresAt : expiresAt // ignore: cast_nullable_to_non_nullable
as DateTime,ttlSeconds: null == ttlSeconds ? _self.ttlSeconds : ttlSeconds // ignore: cast_nullable_to_non_nullable
as int,branch: null == branch ? _self.branch : branch // ignore: cast_nullable_to_non_nullable
as QrRef,menu: null == menu ? _self.menu : menu // ignore: cast_nullable_to_non_nullable
as QrRef,distanceMeters: null == distanceMeters ? _self.distanceMeters : distanceMeters // ignore: cast_nullable_to_non_nullable
as double,remaining: null == remaining ? _self.remaining : remaining // ignore: cast_nullable_to_non_nullable
as Remaining,
  ));
}

/// Create a copy of QrToken
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$QrRefCopyWith<$Res> get branch {
  
  return $QrRefCopyWith<$Res>(_self.branch, (value) {
    return _then(_self.copyWith(branch: value));
  });
}/// Create a copy of QrToken
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$QrRefCopyWith<$Res> get menu {
  
  return $QrRefCopyWith<$Res>(_self.menu, (value) {
    return _then(_self.copyWith(menu: value));
  });
}/// Create a copy of QrToken
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$RemainingCopyWith<$Res> get remaining {
  
  return $RemainingCopyWith<$Res>(_self.remaining, (value) {
    return _then(_self.copyWith(remaining: value));
  });
}
}


/// @nodoc
mixin _$QrStatus {

 String get tokenId; String get status; DateTime get expiresAt; String? get redemptionId;
/// Create a copy of QrStatus
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$QrStatusCopyWith<QrStatus> get copyWith => _$QrStatusCopyWithImpl<QrStatus>(this as QrStatus, _$identity);

  /// Serializes this QrStatus to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as QrStatus;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is QrStatus&&(identical(other.tokenId, _this.tokenId) || other.tokenId == _this.tokenId)&&(identical(other.status, _this.status) || other.status == _this.status)&&(identical(other.expiresAt, _this.expiresAt) || other.expiresAt == _this.expiresAt)&&(identical(other.redemptionId, _this.redemptionId) || other.redemptionId == _this.redemptionId));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as QrStatus;
  return Object.hash(runtimeType,_this.tokenId,_this.status,_this.expiresAt,_this.redemptionId);
}

@override
String toString() {
  final _this = this as QrStatus;
  return 'QrStatus(tokenId: ${_this.tokenId}, status: ${_this.status}, expiresAt: ${_this.expiresAt}, redemptionId: ${_this.redemptionId})';
}


}

/// @nodoc
abstract mixin class $QrStatusCopyWith<$Res>  {
  factory $QrStatusCopyWith(QrStatus value, $Res Function(QrStatus) _then) = _$QrStatusCopyWithImpl;
@useResult
$Res call({
 String tokenId, String status, DateTime expiresAt, String? redemptionId
});




}
/// @nodoc
class _$QrStatusCopyWithImpl<$Res>
    implements $QrStatusCopyWith<$Res> {
  _$QrStatusCopyWithImpl(this._self, this._then);

  final QrStatus _self;
  final $Res Function(QrStatus) _then;

/// Create a copy of QrStatus
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? tokenId = null,Object? status = null,Object? expiresAt = null,Object? redemptionId = freezed,}) {
  return _then(QrStatus(
tokenId: null == tokenId ? _self.tokenId : tokenId // ignore: cast_nullable_to_non_nullable
as String,status: null == status ? _self.status : status // ignore: cast_nullable_to_non_nullable
as String,expiresAt: null == expiresAt ? _self.expiresAt : expiresAt // ignore: cast_nullable_to_non_nullable
as DateTime,redemptionId: freezed == redemptionId ? _self.redemptionId : redemptionId // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}

}


/// Adds pattern-matching-related methods to [QrStatus].
extension QrStatusPatterns on QrStatus {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _QrStatus value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _QrStatus() when $default != null:
return $default(_that);case _:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _QrStatus value)  $default,){
final _that = this;
switch (_that) {
case _QrStatus():
return $default(_that);case _:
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _QrStatus value)?  $default,){
final _that = this;
switch (_that) {
case _QrStatus() when $default != null:
return $default(_that);case _:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String tokenId,  String status,  DateTime expiresAt,  String? redemptionId)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _QrStatus() when $default != null:
return $default(_that.tokenId,_that.status,_that.expiresAt,_that.redemptionId);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String tokenId,  String status,  DateTime expiresAt,  String? redemptionId)  $default,) {final _that = this;
switch (_that) {
case _QrStatus():
return $default(_that.tokenId,_that.status,_that.expiresAt,_that.redemptionId);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String tokenId,  String status,  DateTime expiresAt,  String? redemptionId)?  $default,) {final _that = this;
switch (_that) {
case _QrStatus() when $default != null:
return $default(_that.tokenId,_that.status,_that.expiresAt,_that.redemptionId);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _QrStatus implements QrStatus {
  const _QrStatus({required this.tokenId, required this.status, required this.expiresAt, this.redemptionId});
  factory _QrStatus.fromJson(Map<String, dynamic> json) => _$QrStatusFromJson(json);

@override final  String tokenId;
@override final  String status;
@override final  DateTime expiresAt;
@override final  String? redemptionId;

/// Create a copy of QrStatus
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$QrStatusCopyWith<_QrStatus> get copyWith => __$QrStatusCopyWithImpl<_QrStatus>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$QrStatusToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _QrStatus&&(identical(other.tokenId, tokenId) || other.tokenId == tokenId)&&(identical(other.status, status) || other.status == status)&&(identical(other.expiresAt, expiresAt) || other.expiresAt == expiresAt)&&(identical(other.redemptionId, redemptionId) || other.redemptionId == redemptionId));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,tokenId,status,expiresAt,redemptionId);
}

@override
String toString() {
    return 'QrStatus(tokenId: $tokenId, status: $status, expiresAt: $expiresAt, redemptionId: $redemptionId)';
}


}

/// @nodoc
abstract mixin class _$QrStatusCopyWith<$Res> implements $QrStatusCopyWith<$Res> {
  factory _$QrStatusCopyWith(_QrStatus value, $Res Function(_QrStatus) _then) = __$QrStatusCopyWithImpl;
@override @useResult
$Res call({
 String tokenId, String status, DateTime expiresAt, String? redemptionId
});




}
/// @nodoc
class __$QrStatusCopyWithImpl<$Res>
    implements _$QrStatusCopyWith<$Res> {
  __$QrStatusCopyWithImpl(this._self, this._then);

  final _QrStatus _self;
  final $Res Function(_QrStatus) _then;

/// Create a copy of QrStatus
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? tokenId = null,Object? status = null,Object? expiresAt = null,Object? redemptionId = freezed,}) {
  return _then(_QrStatus(
tokenId: null == tokenId ? _self.tokenId : tokenId // ignore: cast_nullable_to_non_nullable
as String,status: null == status ? _self.status : status // ignore: cast_nullable_to_non_nullable
as String,expiresAt: null == expiresAt ? _self.expiresAt : expiresAt // ignore: cast_nullable_to_non_nullable
as DateTime,redemptionId: freezed == redemptionId ? _self.redemptionId : redemptionId // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}


}

// dart format on
