// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'history_models.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$StaffRef {

 String get id; String get fullName;
/// Create a copy of StaffRef
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$StaffRefCopyWith<StaffRef> get copyWith => _$StaffRefCopyWithImpl<StaffRef>(this as StaffRef, _$identity);

  /// Serializes this StaffRef to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as StaffRef;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is StaffRef&&(identical(other.id, _this.id) || other.id == _this.id)&&(identical(other.fullName, _this.fullName) || other.fullName == _this.fullName));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as StaffRef;
  return Object.hash(runtimeType,_this.id,_this.fullName);
}

@override
String toString() {
  final _this = this as StaffRef;
  return 'StaffRef(id: ${_this.id}, fullName: ${_this.fullName})';
}


}

/// @nodoc
abstract mixin class $StaffRefCopyWith<$Res>  {
  factory $StaffRefCopyWith(StaffRef value, $Res Function(StaffRef) _then) = _$StaffRefCopyWithImpl;
@useResult
$Res call({
 String id, String fullName
});




}
/// @nodoc
class _$StaffRefCopyWithImpl<$Res>
    implements $StaffRefCopyWith<$Res> {
  _$StaffRefCopyWithImpl(this._self, this._then);

  final StaffRef _self;
  final $Res Function(StaffRef) _then;

/// Create a copy of StaffRef
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? fullName = null,}) {
  return _then(StaffRef(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,fullName: null == fullName ? _self.fullName : fullName // ignore: cast_nullable_to_non_nullable
as String,
  ));
}

}


/// Adds pattern-matching-related methods to [StaffRef].
extension StaffRefPatterns on StaffRef {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _StaffRef value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _StaffRef() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _StaffRef value)  $default,){
final _that = this;
switch (_that) {
case _StaffRef():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _StaffRef value)?  $default,){
final _that = this;
switch (_that) {
case _StaffRef() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String id,  String fullName)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _StaffRef() when $default != null:
return $default(_that.id,_that.fullName);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String id,  String fullName)  $default,) {final _that = this;
switch (_that) {
case _StaffRef():
return $default(_that.id,_that.fullName);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String id,  String fullName)?  $default,) {final _that = this;
switch (_that) {
case _StaffRef() when $default != null:
return $default(_that.id,_that.fullName);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _StaffRef implements StaffRef {
  const _StaffRef({required this.id, required this.fullName});
  factory _StaffRef.fromJson(Map<String, dynamic> json) => _$StaffRefFromJson(json);

@override final  String id;
@override final  String fullName;

/// Create a copy of StaffRef
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$StaffRefCopyWith<_StaffRef> get copyWith => __$StaffRefCopyWithImpl<_StaffRef>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$StaffRefToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _StaffRef&&(identical(other.id, id) || other.id == id)&&(identical(other.fullName, fullName) || other.fullName == fullName));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,id,fullName);
}

@override
String toString() {
    return 'StaffRef(id: $id, fullName: $fullName)';
}


}

/// @nodoc
abstract mixin class _$StaffRefCopyWith<$Res> implements $StaffRefCopyWith<$Res> {
  factory _$StaffRefCopyWith(_StaffRef value, $Res Function(_StaffRef) _then) = __$StaffRefCopyWithImpl;
@override @useResult
$Res call({
 String id, String fullName
});




}
/// @nodoc
class __$StaffRefCopyWithImpl<$Res>
    implements _$StaffRefCopyWith<$Res> {
  __$StaffRefCopyWithImpl(this._self, this._then);

  final _StaffRef _self;
  final $Res Function(_StaffRef) _then;

/// Create a copy of StaffRef
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? fullName = null,}) {
  return _then(_StaffRef(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,fullName: null == fullName ? _self.fullName : fullName // ignore: cast_nullable_to_non_nullable
as String,
  ));
}


}


/// @nodoc
mixin _$PartnerRedemption {

 String get id; String get transactionReference; String get status; DateTime get redemptionDate; DateTime get redeemedAt; String get restaurantPayoutAmountSnapshot; String get currency; String get menuNameSnapshot; String? get lunchMenuId; String? get cancellationReason; Ref get branch; Customer? get user; StaffRef? get staff;
/// Create a copy of PartnerRedemption
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$PartnerRedemptionCopyWith<PartnerRedemption> get copyWith => _$PartnerRedemptionCopyWithImpl<PartnerRedemption>(this as PartnerRedemption, _$identity);

  /// Serializes this PartnerRedemption to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as PartnerRedemption;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is PartnerRedemption&&(identical(other.id, _this.id) || other.id == _this.id)&&(identical(other.transactionReference, _this.transactionReference) || other.transactionReference == _this.transactionReference)&&(identical(other.status, _this.status) || other.status == _this.status)&&(identical(other.redemptionDate, _this.redemptionDate) || other.redemptionDate == _this.redemptionDate)&&(identical(other.redeemedAt, _this.redeemedAt) || other.redeemedAt == _this.redeemedAt)&&(identical(other.restaurantPayoutAmountSnapshot, _this.restaurantPayoutAmountSnapshot) || other.restaurantPayoutAmountSnapshot == _this.restaurantPayoutAmountSnapshot)&&(identical(other.currency, _this.currency) || other.currency == _this.currency)&&(identical(other.menuNameSnapshot, _this.menuNameSnapshot) || other.menuNameSnapshot == _this.menuNameSnapshot)&&(identical(other.lunchMenuId, _this.lunchMenuId) || other.lunchMenuId == _this.lunchMenuId)&&(identical(other.cancellationReason, _this.cancellationReason) || other.cancellationReason == _this.cancellationReason)&&(identical(other.branch, _this.branch) || other.branch == _this.branch)&&(identical(other.user, _this.user) || other.user == _this.user)&&(identical(other.staff, _this.staff) || other.staff == _this.staff));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as PartnerRedemption;
  return Object.hash(runtimeType,_this.id,_this.transactionReference,_this.status,_this.redemptionDate,_this.redeemedAt,_this.restaurantPayoutAmountSnapshot,_this.currency,_this.menuNameSnapshot,_this.lunchMenuId,_this.cancellationReason,_this.branch,_this.user,_this.staff);
}

@override
String toString() {
  final _this = this as PartnerRedemption;
  return 'PartnerRedemption(id: ${_this.id}, transactionReference: ${_this.transactionReference}, status: ${_this.status}, redemptionDate: ${_this.redemptionDate}, redeemedAt: ${_this.redeemedAt}, restaurantPayoutAmountSnapshot: ${_this.restaurantPayoutAmountSnapshot}, currency: ${_this.currency}, menuNameSnapshot: ${_this.menuNameSnapshot}, lunchMenuId: ${_this.lunchMenuId}, cancellationReason: ${_this.cancellationReason}, branch: ${_this.branch}, user: ${_this.user}, staff: ${_this.staff})';
}


}

/// @nodoc
abstract mixin class $PartnerRedemptionCopyWith<$Res>  {
  factory $PartnerRedemptionCopyWith(PartnerRedemption value, $Res Function(PartnerRedemption) _then) = _$PartnerRedemptionCopyWithImpl;
@useResult
$Res call({
 String id, String transactionReference, String status, DateTime redemptionDate, DateTime redeemedAt, String restaurantPayoutAmountSnapshot, String currency, String menuNameSnapshot, String? lunchMenuId, String? cancellationReason, Ref branch, Customer? user, StaffRef? staff
});


$RefCopyWith<$Res> get branch;$CustomerCopyWith<$Res>? get user;$StaffRefCopyWith<$Res>? get staff;

}
/// @nodoc
class _$PartnerRedemptionCopyWithImpl<$Res>
    implements $PartnerRedemptionCopyWith<$Res> {
  _$PartnerRedemptionCopyWithImpl(this._self, this._then);

  final PartnerRedemption _self;
  final $Res Function(PartnerRedemption) _then;

/// Create a copy of PartnerRedemption
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? transactionReference = null,Object? status = null,Object? redemptionDate = null,Object? redeemedAt = null,Object? restaurantPayoutAmountSnapshot = null,Object? currency = null,Object? menuNameSnapshot = null,Object? lunchMenuId = freezed,Object? cancellationReason = freezed,Object? branch = null,Object? user = freezed,Object? staff = freezed,}) {
  return _then(PartnerRedemption(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,transactionReference: null == transactionReference ? _self.transactionReference : transactionReference // ignore: cast_nullable_to_non_nullable
as String,status: null == status ? _self.status : status // ignore: cast_nullable_to_non_nullable
as String,redemptionDate: null == redemptionDate ? _self.redemptionDate : redemptionDate // ignore: cast_nullable_to_non_nullable
as DateTime,redeemedAt: null == redeemedAt ? _self.redeemedAt : redeemedAt // ignore: cast_nullable_to_non_nullable
as DateTime,restaurantPayoutAmountSnapshot: null == restaurantPayoutAmountSnapshot ? _self.restaurantPayoutAmountSnapshot : restaurantPayoutAmountSnapshot // ignore: cast_nullable_to_non_nullable
as String,currency: null == currency ? _self.currency : currency // ignore: cast_nullable_to_non_nullable
as String,menuNameSnapshot: null == menuNameSnapshot ? _self.menuNameSnapshot : menuNameSnapshot // ignore: cast_nullable_to_non_nullable
as String,lunchMenuId: freezed == lunchMenuId ? _self.lunchMenuId : lunchMenuId // ignore: cast_nullable_to_non_nullable
as String?,cancellationReason: freezed == cancellationReason ? _self.cancellationReason : cancellationReason // ignore: cast_nullable_to_non_nullable
as String?,branch: null == branch ? _self.branch : branch // ignore: cast_nullable_to_non_nullable
as Ref,user: freezed == user ? _self.user : user // ignore: cast_nullable_to_non_nullable
as Customer?,staff: freezed == staff ? _self.staff : staff // ignore: cast_nullable_to_non_nullable
as StaffRef?,
  ));
}
/// Create a copy of PartnerRedemption
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$RefCopyWith<$Res> get branch {
  
  return $RefCopyWith<$Res>(_self.branch, (value) {
    return _then(_self.copyWith(branch: value));
  });
}/// Create a copy of PartnerRedemption
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$CustomerCopyWith<$Res>? get user {
    if (_self.user == null) {
    return null;
  }

  return $CustomerCopyWith<$Res>(_self.user!, (value) {
    return _then(_self.copyWith(user: value));
  });
}/// Create a copy of PartnerRedemption
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$StaffRefCopyWith<$Res>? get staff {
    if (_self.staff == null) {
    return null;
  }

  return $StaffRefCopyWith<$Res>(_self.staff!, (value) {
    return _then(_self.copyWith(staff: value));
  });
}
}


/// Adds pattern-matching-related methods to [PartnerRedemption].
extension PartnerRedemptionPatterns on PartnerRedemption {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _PartnerRedemption value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _PartnerRedemption() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _PartnerRedemption value)  $default,){
final _that = this;
switch (_that) {
case _PartnerRedemption():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _PartnerRedemption value)?  $default,){
final _that = this;
switch (_that) {
case _PartnerRedemption() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String id,  String transactionReference,  String status,  DateTime redemptionDate,  DateTime redeemedAt,  String restaurantPayoutAmountSnapshot,  String currency,  String menuNameSnapshot,  String? lunchMenuId,  String? cancellationReason,  Ref branch,  Customer? user,  StaffRef? staff)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _PartnerRedemption() when $default != null:
return $default(_that.id,_that.transactionReference,_that.status,_that.redemptionDate,_that.redeemedAt,_that.restaurantPayoutAmountSnapshot,_that.currency,_that.menuNameSnapshot,_that.lunchMenuId,_that.cancellationReason,_that.branch,_that.user,_that.staff);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String id,  String transactionReference,  String status,  DateTime redemptionDate,  DateTime redeemedAt,  String restaurantPayoutAmountSnapshot,  String currency,  String menuNameSnapshot,  String? lunchMenuId,  String? cancellationReason,  Ref branch,  Customer? user,  StaffRef? staff)  $default,) {final _that = this;
switch (_that) {
case _PartnerRedemption():
return $default(_that.id,_that.transactionReference,_that.status,_that.redemptionDate,_that.redeemedAt,_that.restaurantPayoutAmountSnapshot,_that.currency,_that.menuNameSnapshot,_that.lunchMenuId,_that.cancellationReason,_that.branch,_that.user,_that.staff);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String id,  String transactionReference,  String status,  DateTime redemptionDate,  DateTime redeemedAt,  String restaurantPayoutAmountSnapshot,  String currency,  String menuNameSnapshot,  String? lunchMenuId,  String? cancellationReason,  Ref branch,  Customer? user,  StaffRef? staff)?  $default,) {final _that = this;
switch (_that) {
case _PartnerRedemption() when $default != null:
return $default(_that.id,_that.transactionReference,_that.status,_that.redemptionDate,_that.redeemedAt,_that.restaurantPayoutAmountSnapshot,_that.currency,_that.menuNameSnapshot,_that.lunchMenuId,_that.cancellationReason,_that.branch,_that.user,_that.staff);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _PartnerRedemption implements PartnerRedemption {
  const _PartnerRedemption({required this.id, required this.transactionReference, required this.status, required this.redemptionDate, required this.redeemedAt, required this.restaurantPayoutAmountSnapshot, required this.currency, required this.menuNameSnapshot, this.lunchMenuId, this.cancellationReason, required this.branch, this.user, this.staff});
  factory _PartnerRedemption.fromJson(Map<String, dynamic> json) => _$PartnerRedemptionFromJson(json);

@override final  String id;
@override final  String transactionReference;
@override final  String status;
@override final  DateTime redemptionDate;
@override final  DateTime redeemedAt;
@override final  String restaurantPayoutAmountSnapshot;
@override final  String currency;
@override final  String menuNameSnapshot;
@override final  String? lunchMenuId;
@override final  String? cancellationReason;
@override final  Ref branch;
@override final  Customer? user;
@override final  StaffRef? staff;

/// Create a copy of PartnerRedemption
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$PartnerRedemptionCopyWith<_PartnerRedemption> get copyWith => __$PartnerRedemptionCopyWithImpl<_PartnerRedemption>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$PartnerRedemptionToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _PartnerRedemption&&(identical(other.id, id) || other.id == id)&&(identical(other.transactionReference, transactionReference) || other.transactionReference == transactionReference)&&(identical(other.status, status) || other.status == status)&&(identical(other.redemptionDate, redemptionDate) || other.redemptionDate == redemptionDate)&&(identical(other.redeemedAt, redeemedAt) || other.redeemedAt == redeemedAt)&&(identical(other.restaurantPayoutAmountSnapshot, restaurantPayoutAmountSnapshot) || other.restaurantPayoutAmountSnapshot == restaurantPayoutAmountSnapshot)&&(identical(other.currency, currency) || other.currency == currency)&&(identical(other.menuNameSnapshot, menuNameSnapshot) || other.menuNameSnapshot == menuNameSnapshot)&&(identical(other.lunchMenuId, lunchMenuId) || other.lunchMenuId == lunchMenuId)&&(identical(other.cancellationReason, cancellationReason) || other.cancellationReason == cancellationReason)&&(identical(other.branch, branch) || other.branch == branch)&&(identical(other.user, user) || other.user == user)&&(identical(other.staff, staff) || other.staff == staff));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,id,transactionReference,status,redemptionDate,redeemedAt,restaurantPayoutAmountSnapshot,currency,menuNameSnapshot,lunchMenuId,cancellationReason,branch,user,staff);
}

@override
String toString() {
    return 'PartnerRedemption(id: $id, transactionReference: $transactionReference, status: $status, redemptionDate: $redemptionDate, redeemedAt: $redeemedAt, restaurantPayoutAmountSnapshot: $restaurantPayoutAmountSnapshot, currency: $currency, menuNameSnapshot: $menuNameSnapshot, lunchMenuId: $lunchMenuId, cancellationReason: $cancellationReason, branch: $branch, user: $user, staff: $staff)';
}


}

/// @nodoc
abstract mixin class _$PartnerRedemptionCopyWith<$Res> implements $PartnerRedemptionCopyWith<$Res> {
  factory _$PartnerRedemptionCopyWith(_PartnerRedemption value, $Res Function(_PartnerRedemption) _then) = __$PartnerRedemptionCopyWithImpl;
@override @useResult
$Res call({
 String id, String transactionReference, String status, DateTime redemptionDate, DateTime redeemedAt, String restaurantPayoutAmountSnapshot, String currency, String menuNameSnapshot, String? lunchMenuId, String? cancellationReason, Ref branch, Customer? user, StaffRef? staff
});


@override $RefCopyWith<$Res> get branch;@override $CustomerCopyWith<$Res>? get user;@override $StaffRefCopyWith<$Res>? get staff;

}
/// @nodoc
class __$PartnerRedemptionCopyWithImpl<$Res>
    implements _$PartnerRedemptionCopyWith<$Res> {
  __$PartnerRedemptionCopyWithImpl(this._self, this._then);

  final _PartnerRedemption _self;
  final $Res Function(_PartnerRedemption) _then;

/// Create a copy of PartnerRedemption
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? transactionReference = null,Object? status = null,Object? redemptionDate = null,Object? redeemedAt = null,Object? restaurantPayoutAmountSnapshot = null,Object? currency = null,Object? menuNameSnapshot = null,Object? lunchMenuId = freezed,Object? cancellationReason = freezed,Object? branch = null,Object? user = freezed,Object? staff = freezed,}) {
  return _then(_PartnerRedemption(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,transactionReference: null == transactionReference ? _self.transactionReference : transactionReference // ignore: cast_nullable_to_non_nullable
as String,status: null == status ? _self.status : status // ignore: cast_nullable_to_non_nullable
as String,redemptionDate: null == redemptionDate ? _self.redemptionDate : redemptionDate // ignore: cast_nullable_to_non_nullable
as DateTime,redeemedAt: null == redeemedAt ? _self.redeemedAt : redeemedAt // ignore: cast_nullable_to_non_nullable
as DateTime,restaurantPayoutAmountSnapshot: null == restaurantPayoutAmountSnapshot ? _self.restaurantPayoutAmountSnapshot : restaurantPayoutAmountSnapshot // ignore: cast_nullable_to_non_nullable
as String,currency: null == currency ? _self.currency : currency // ignore: cast_nullable_to_non_nullable
as String,menuNameSnapshot: null == menuNameSnapshot ? _self.menuNameSnapshot : menuNameSnapshot // ignore: cast_nullable_to_non_nullable
as String,lunchMenuId: freezed == lunchMenuId ? _self.lunchMenuId : lunchMenuId // ignore: cast_nullable_to_non_nullable
as String?,cancellationReason: freezed == cancellationReason ? _self.cancellationReason : cancellationReason // ignore: cast_nullable_to_non_nullable
as String?,branch: null == branch ? _self.branch : branch // ignore: cast_nullable_to_non_nullable
as Ref,user: freezed == user ? _self.user : user // ignore: cast_nullable_to_non_nullable
as Customer?,staff: freezed == staff ? _self.staff : staff // ignore: cast_nullable_to_non_nullable
as StaffRef?,
  ));
}

/// Create a copy of PartnerRedemption
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$RefCopyWith<$Res> get branch {
  
  return $RefCopyWith<$Res>(_self.branch, (value) {
    return _then(_self.copyWith(branch: value));
  });
}/// Create a copy of PartnerRedemption
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$CustomerCopyWith<$Res>? get user {
    if (_self.user == null) {
    return null;
  }

  return $CustomerCopyWith<$Res>(_self.user!, (value) {
    return _then(_self.copyWith(user: value));
  });
}/// Create a copy of PartnerRedemption
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$StaffRefCopyWith<$Res>? get staff {
    if (_self.staff == null) {
    return null;
  }

  return $StaffRefCopyWith<$Res>(_self.staff!, (value) {
    return _then(_self.copyWith(staff: value));
  });
}
}

// dart format on
