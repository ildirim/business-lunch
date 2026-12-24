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
mixin _$HistoryRestaurant {

 String get id; String get name; String? get logoUrl;
/// Create a copy of HistoryRestaurant
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$HistoryRestaurantCopyWith<HistoryRestaurant> get copyWith => _$HistoryRestaurantCopyWithImpl<HistoryRestaurant>(this as HistoryRestaurant, _$identity);

  /// Serializes this HistoryRestaurant to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as HistoryRestaurant;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is HistoryRestaurant&&(identical(other.id, _this.id) || other.id == _this.id)&&(identical(other.name, _this.name) || other.name == _this.name)&&(identical(other.logoUrl, _this.logoUrl) || other.logoUrl == _this.logoUrl));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as HistoryRestaurant;
  return Object.hash(runtimeType,_this.id,_this.name,_this.logoUrl);
}

@override
String toString() {
  final _this = this as HistoryRestaurant;
  return 'HistoryRestaurant(id: ${_this.id}, name: ${_this.name}, logoUrl: ${_this.logoUrl})';
}


}

/// @nodoc
abstract mixin class $HistoryRestaurantCopyWith<$Res>  {
  factory $HistoryRestaurantCopyWith(HistoryRestaurant value, $Res Function(HistoryRestaurant) _then) = _$HistoryRestaurantCopyWithImpl;
@useResult
$Res call({
 String id, String name, String? logoUrl
});




}
/// @nodoc
class _$HistoryRestaurantCopyWithImpl<$Res>
    implements $HistoryRestaurantCopyWith<$Res> {
  _$HistoryRestaurantCopyWithImpl(this._self, this._then);

  final HistoryRestaurant _self;
  final $Res Function(HistoryRestaurant) _then;

/// Create a copy of HistoryRestaurant
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? name = null,Object? logoUrl = freezed,}) {
  return _then(HistoryRestaurant(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,name: null == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String,logoUrl: freezed == logoUrl ? _self.logoUrl : logoUrl // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}

}


/// Adds pattern-matching-related methods to [HistoryRestaurant].
extension HistoryRestaurantPatterns on HistoryRestaurant {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _HistoryRestaurant value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _HistoryRestaurant() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _HistoryRestaurant value)  $default,){
final _that = this;
switch (_that) {
case _HistoryRestaurant():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _HistoryRestaurant value)?  $default,){
final _that = this;
switch (_that) {
case _HistoryRestaurant() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String id,  String name,  String? logoUrl)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _HistoryRestaurant() when $default != null:
return $default(_that.id,_that.name,_that.logoUrl);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String id,  String name,  String? logoUrl)  $default,) {final _that = this;
switch (_that) {
case _HistoryRestaurant():
return $default(_that.id,_that.name,_that.logoUrl);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String id,  String name,  String? logoUrl)?  $default,) {final _that = this;
switch (_that) {
case _HistoryRestaurant() when $default != null:
return $default(_that.id,_that.name,_that.logoUrl);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _HistoryRestaurant implements HistoryRestaurant {
  const _HistoryRestaurant({required this.id, required this.name, this.logoUrl});
  factory _HistoryRestaurant.fromJson(Map<String, dynamic> json) => _$HistoryRestaurantFromJson(json);

@override final  String id;
@override final  String name;
@override final  String? logoUrl;

/// Create a copy of HistoryRestaurant
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$HistoryRestaurantCopyWith<_HistoryRestaurant> get copyWith => __$HistoryRestaurantCopyWithImpl<_HistoryRestaurant>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$HistoryRestaurantToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _HistoryRestaurant&&(identical(other.id, id) || other.id == id)&&(identical(other.name, name) || other.name == name)&&(identical(other.logoUrl, logoUrl) || other.logoUrl == logoUrl));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,id,name,logoUrl);
}

@override
String toString() {
    return 'HistoryRestaurant(id: $id, name: $name, logoUrl: $logoUrl)';
}


}

/// @nodoc
abstract mixin class _$HistoryRestaurantCopyWith<$Res> implements $HistoryRestaurantCopyWith<$Res> {
  factory _$HistoryRestaurantCopyWith(_HistoryRestaurant value, $Res Function(_HistoryRestaurant) _then) = __$HistoryRestaurantCopyWithImpl;
@override @useResult
$Res call({
 String id, String name, String? logoUrl
});




}
/// @nodoc
class __$HistoryRestaurantCopyWithImpl<$Res>
    implements _$HistoryRestaurantCopyWith<$Res> {
  __$HistoryRestaurantCopyWithImpl(this._self, this._then);

  final _HistoryRestaurant _self;
  final $Res Function(_HistoryRestaurant) _then;

/// Create a copy of HistoryRestaurant
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? name = null,Object? logoUrl = freezed,}) {
  return _then(_HistoryRestaurant(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,name: null == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String,logoUrl: freezed == logoUrl ? _self.logoUrl : logoUrl // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}


}


/// @nodoc
mixin _$HistoryBranch {

 String get id; String get name; String? get addressLine; String? get city;
/// Create a copy of HistoryBranch
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$HistoryBranchCopyWith<HistoryBranch> get copyWith => _$HistoryBranchCopyWithImpl<HistoryBranch>(this as HistoryBranch, _$identity);

  /// Serializes this HistoryBranch to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as HistoryBranch;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is HistoryBranch&&(identical(other.id, _this.id) || other.id == _this.id)&&(identical(other.name, _this.name) || other.name == _this.name)&&(identical(other.addressLine, _this.addressLine) || other.addressLine == _this.addressLine)&&(identical(other.city, _this.city) || other.city == _this.city));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as HistoryBranch;
  return Object.hash(runtimeType,_this.id,_this.name,_this.addressLine,_this.city);
}

@override
String toString() {
  final _this = this as HistoryBranch;
  return 'HistoryBranch(id: ${_this.id}, name: ${_this.name}, addressLine: ${_this.addressLine}, city: ${_this.city})';
}


}

/// @nodoc
abstract mixin class $HistoryBranchCopyWith<$Res>  {
  factory $HistoryBranchCopyWith(HistoryBranch value, $Res Function(HistoryBranch) _then) = _$HistoryBranchCopyWithImpl;
@useResult
$Res call({
 String id, String name, String? addressLine, String? city
});




}
/// @nodoc
class _$HistoryBranchCopyWithImpl<$Res>
    implements $HistoryBranchCopyWith<$Res> {
  _$HistoryBranchCopyWithImpl(this._self, this._then);

  final HistoryBranch _self;
  final $Res Function(HistoryBranch) _then;

/// Create a copy of HistoryBranch
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? name = null,Object? addressLine = freezed,Object? city = freezed,}) {
  return _then(HistoryBranch(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,name: null == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String,addressLine: freezed == addressLine ? _self.addressLine : addressLine // ignore: cast_nullable_to_non_nullable
as String?,city: freezed == city ? _self.city : city // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}

}


/// Adds pattern-matching-related methods to [HistoryBranch].
extension HistoryBranchPatterns on HistoryBranch {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _HistoryBranch value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _HistoryBranch() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _HistoryBranch value)  $default,){
final _that = this;
switch (_that) {
case _HistoryBranch():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _HistoryBranch value)?  $default,){
final _that = this;
switch (_that) {
case _HistoryBranch() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String id,  String name,  String? addressLine,  String? city)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _HistoryBranch() when $default != null:
return $default(_that.id,_that.name,_that.addressLine,_that.city);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String id,  String name,  String? addressLine,  String? city)  $default,) {final _that = this;
switch (_that) {
case _HistoryBranch():
return $default(_that.id,_that.name,_that.addressLine,_that.city);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String id,  String name,  String? addressLine,  String? city)?  $default,) {final _that = this;
switch (_that) {
case _HistoryBranch() when $default != null:
return $default(_that.id,_that.name,_that.addressLine,_that.city);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _HistoryBranch implements HistoryBranch {
  const _HistoryBranch({required this.id, required this.name, this.addressLine, this.city});
  factory _HistoryBranch.fromJson(Map<String, dynamic> json) => _$HistoryBranchFromJson(json);

@override final  String id;
@override final  String name;
@override final  String? addressLine;
@override final  String? city;

/// Create a copy of HistoryBranch
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$HistoryBranchCopyWith<_HistoryBranch> get copyWith => __$HistoryBranchCopyWithImpl<_HistoryBranch>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$HistoryBranchToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _HistoryBranch&&(identical(other.id, id) || other.id == id)&&(identical(other.name, name) || other.name == name)&&(identical(other.addressLine, addressLine) || other.addressLine == addressLine)&&(identical(other.city, city) || other.city == city));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,id,name,addressLine,city);
}

@override
String toString() {
    return 'HistoryBranch(id: $id, name: $name, addressLine: $addressLine, city: $city)';
}


}

/// @nodoc
abstract mixin class _$HistoryBranchCopyWith<$Res> implements $HistoryBranchCopyWith<$Res> {
  factory _$HistoryBranchCopyWith(_HistoryBranch value, $Res Function(_HistoryBranch) _then) = __$HistoryBranchCopyWithImpl;
@override @useResult
$Res call({
 String id, String name, String? addressLine, String? city
});




}
/// @nodoc
class __$HistoryBranchCopyWithImpl<$Res>
    implements _$HistoryBranchCopyWith<$Res> {
  __$HistoryBranchCopyWithImpl(this._self, this._then);

  final _HistoryBranch _self;
  final $Res Function(_HistoryBranch) _then;

/// Create a copy of HistoryBranch
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? name = null,Object? addressLine = freezed,Object? city = freezed,}) {
  return _then(_HistoryBranch(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,name: null == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String,addressLine: freezed == addressLine ? _self.addressLine : addressLine // ignore: cast_nullable_to_non_nullable
as String?,city: freezed == city ? _self.city : city // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}


}


/// @nodoc
mixin _$Redemption {

 String get id; String get transactionReference; String get status; DateTime get redemptionDate; DateTime get redeemedAt; String get menuNameSnapshot; String get regularPriceSnapshot; String get currency; String? get lunchMenuId; HistoryRestaurant get restaurant; HistoryBranch get branch;
/// Create a copy of Redemption
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$RedemptionCopyWith<Redemption> get copyWith => _$RedemptionCopyWithImpl<Redemption>(this as Redemption, _$identity);

  /// Serializes this Redemption to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as Redemption;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is Redemption&&(identical(other.id, _this.id) || other.id == _this.id)&&(identical(other.transactionReference, _this.transactionReference) || other.transactionReference == _this.transactionReference)&&(identical(other.status, _this.status) || other.status == _this.status)&&(identical(other.redemptionDate, _this.redemptionDate) || other.redemptionDate == _this.redemptionDate)&&(identical(other.redeemedAt, _this.redeemedAt) || other.redeemedAt == _this.redeemedAt)&&(identical(other.menuNameSnapshot, _this.menuNameSnapshot) || other.menuNameSnapshot == _this.menuNameSnapshot)&&(identical(other.regularPriceSnapshot, _this.regularPriceSnapshot) || other.regularPriceSnapshot == _this.regularPriceSnapshot)&&(identical(other.currency, _this.currency) || other.currency == _this.currency)&&(identical(other.lunchMenuId, _this.lunchMenuId) || other.lunchMenuId == _this.lunchMenuId)&&(identical(other.restaurant, _this.restaurant) || other.restaurant == _this.restaurant)&&(identical(other.branch, _this.branch) || other.branch == _this.branch));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as Redemption;
  return Object.hash(runtimeType,_this.id,_this.transactionReference,_this.status,_this.redemptionDate,_this.redeemedAt,_this.menuNameSnapshot,_this.regularPriceSnapshot,_this.currency,_this.lunchMenuId,_this.restaurant,_this.branch);
}

@override
String toString() {
  final _this = this as Redemption;
  return 'Redemption(id: ${_this.id}, transactionReference: ${_this.transactionReference}, status: ${_this.status}, redemptionDate: ${_this.redemptionDate}, redeemedAt: ${_this.redeemedAt}, menuNameSnapshot: ${_this.menuNameSnapshot}, regularPriceSnapshot: ${_this.regularPriceSnapshot}, currency: ${_this.currency}, lunchMenuId: ${_this.lunchMenuId}, restaurant: ${_this.restaurant}, branch: ${_this.branch})';
}


}

/// @nodoc
abstract mixin class $RedemptionCopyWith<$Res>  {
  factory $RedemptionCopyWith(Redemption value, $Res Function(Redemption) _then) = _$RedemptionCopyWithImpl;
@useResult
$Res call({
 String id, String transactionReference, String status, DateTime redemptionDate, DateTime redeemedAt, String menuNameSnapshot, String regularPriceSnapshot, String currency, String? lunchMenuId, HistoryRestaurant restaurant, HistoryBranch branch
});


$HistoryRestaurantCopyWith<$Res> get restaurant;$HistoryBranchCopyWith<$Res> get branch;

}
/// @nodoc
class _$RedemptionCopyWithImpl<$Res>
    implements $RedemptionCopyWith<$Res> {
  _$RedemptionCopyWithImpl(this._self, this._then);

  final Redemption _self;
  final $Res Function(Redemption) _then;

/// Create a copy of Redemption
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? transactionReference = null,Object? status = null,Object? redemptionDate = null,Object? redeemedAt = null,Object? menuNameSnapshot = null,Object? regularPriceSnapshot = null,Object? currency = null,Object? lunchMenuId = freezed,Object? restaurant = null,Object? branch = null,}) {
  return _then(Redemption(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,transactionReference: null == transactionReference ? _self.transactionReference : transactionReference // ignore: cast_nullable_to_non_nullable
as String,status: null == status ? _self.status : status // ignore: cast_nullable_to_non_nullable
as String,redemptionDate: null == redemptionDate ? _self.redemptionDate : redemptionDate // ignore: cast_nullable_to_non_nullable
as DateTime,redeemedAt: null == redeemedAt ? _self.redeemedAt : redeemedAt // ignore: cast_nullable_to_non_nullable
as DateTime,menuNameSnapshot: null == menuNameSnapshot ? _self.menuNameSnapshot : menuNameSnapshot // ignore: cast_nullable_to_non_nullable
as String,regularPriceSnapshot: null == regularPriceSnapshot ? _self.regularPriceSnapshot : regularPriceSnapshot // ignore: cast_nullable_to_non_nullable
as String,currency: null == currency ? _self.currency : currency // ignore: cast_nullable_to_non_nullable
as String,lunchMenuId: freezed == lunchMenuId ? _self.lunchMenuId : lunchMenuId // ignore: cast_nullable_to_non_nullable
as String?,restaurant: null == restaurant ? _self.restaurant : restaurant // ignore: cast_nullable_to_non_nullable
as HistoryRestaurant,branch: null == branch ? _self.branch : branch // ignore: cast_nullable_to_non_nullable
as HistoryBranch,
  ));
}
/// Create a copy of Redemption
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$HistoryRestaurantCopyWith<$Res> get restaurant {
  
  return $HistoryRestaurantCopyWith<$Res>(_self.restaurant, (value) {
    return _then(_self.copyWith(restaurant: value));
  });
}/// Create a copy of Redemption
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$HistoryBranchCopyWith<$Res> get branch {
  
  return $HistoryBranchCopyWith<$Res>(_self.branch, (value) {
    return _then(_self.copyWith(branch: value));
  });
}
}


/// Adds pattern-matching-related methods to [Redemption].
extension RedemptionPatterns on Redemption {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _Redemption value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _Redemption() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _Redemption value)  $default,){
final _that = this;
switch (_that) {
case _Redemption():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _Redemption value)?  $default,){
final _that = this;
switch (_that) {
case _Redemption() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String id,  String transactionReference,  String status,  DateTime redemptionDate,  DateTime redeemedAt,  String menuNameSnapshot,  String regularPriceSnapshot,  String currency,  String? lunchMenuId,  HistoryRestaurant restaurant,  HistoryBranch branch)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _Redemption() when $default != null:
return $default(_that.id,_that.transactionReference,_that.status,_that.redemptionDate,_that.redeemedAt,_that.menuNameSnapshot,_that.regularPriceSnapshot,_that.currency,_that.lunchMenuId,_that.restaurant,_that.branch);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String id,  String transactionReference,  String status,  DateTime redemptionDate,  DateTime redeemedAt,  String menuNameSnapshot,  String regularPriceSnapshot,  String currency,  String? lunchMenuId,  HistoryRestaurant restaurant,  HistoryBranch branch)  $default,) {final _that = this;
switch (_that) {
case _Redemption():
return $default(_that.id,_that.transactionReference,_that.status,_that.redemptionDate,_that.redeemedAt,_that.menuNameSnapshot,_that.regularPriceSnapshot,_that.currency,_that.lunchMenuId,_that.restaurant,_that.branch);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String id,  String transactionReference,  String status,  DateTime redemptionDate,  DateTime redeemedAt,  String menuNameSnapshot,  String regularPriceSnapshot,  String currency,  String? lunchMenuId,  HistoryRestaurant restaurant,  HistoryBranch branch)?  $default,) {final _that = this;
switch (_that) {
case _Redemption() when $default != null:
return $default(_that.id,_that.transactionReference,_that.status,_that.redemptionDate,_that.redeemedAt,_that.menuNameSnapshot,_that.regularPriceSnapshot,_that.currency,_that.lunchMenuId,_that.restaurant,_that.branch);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _Redemption implements Redemption {
  const _Redemption({required this.id, required this.transactionReference, required this.status, required this.redemptionDate, required this.redeemedAt, required this.menuNameSnapshot, required this.regularPriceSnapshot, required this.currency, this.lunchMenuId, required this.restaurant, required this.branch});
  factory _Redemption.fromJson(Map<String, dynamic> json) => _$RedemptionFromJson(json);

@override final  String id;
@override final  String transactionReference;
@override final  String status;
@override final  DateTime redemptionDate;
@override final  DateTime redeemedAt;
@override final  String menuNameSnapshot;
@override final  String regularPriceSnapshot;
@override final  String currency;
@override final  String? lunchMenuId;
@override final  HistoryRestaurant restaurant;
@override final  HistoryBranch branch;

/// Create a copy of Redemption
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$RedemptionCopyWith<_Redemption> get copyWith => __$RedemptionCopyWithImpl<_Redemption>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$RedemptionToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _Redemption&&(identical(other.id, id) || other.id == id)&&(identical(other.transactionReference, transactionReference) || other.transactionReference == transactionReference)&&(identical(other.status, status) || other.status == status)&&(identical(other.redemptionDate, redemptionDate) || other.redemptionDate == redemptionDate)&&(identical(other.redeemedAt, redeemedAt) || other.redeemedAt == redeemedAt)&&(identical(other.menuNameSnapshot, menuNameSnapshot) || other.menuNameSnapshot == menuNameSnapshot)&&(identical(other.regularPriceSnapshot, regularPriceSnapshot) || other.regularPriceSnapshot == regularPriceSnapshot)&&(identical(other.currency, currency) || other.currency == currency)&&(identical(other.lunchMenuId, lunchMenuId) || other.lunchMenuId == lunchMenuId)&&(identical(other.restaurant, restaurant) || other.restaurant == restaurant)&&(identical(other.branch, branch) || other.branch == branch));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,id,transactionReference,status,redemptionDate,redeemedAt,menuNameSnapshot,regularPriceSnapshot,currency,lunchMenuId,restaurant,branch);
}

@override
String toString() {
    return 'Redemption(id: $id, transactionReference: $transactionReference, status: $status, redemptionDate: $redemptionDate, redeemedAt: $redeemedAt, menuNameSnapshot: $menuNameSnapshot, regularPriceSnapshot: $regularPriceSnapshot, currency: $currency, lunchMenuId: $lunchMenuId, restaurant: $restaurant, branch: $branch)';
}


}

/// @nodoc
abstract mixin class _$RedemptionCopyWith<$Res> implements $RedemptionCopyWith<$Res> {
  factory _$RedemptionCopyWith(_Redemption value, $Res Function(_Redemption) _then) = __$RedemptionCopyWithImpl;
@override @useResult
$Res call({
 String id, String transactionReference, String status, DateTime redemptionDate, DateTime redeemedAt, String menuNameSnapshot, String regularPriceSnapshot, String currency, String? lunchMenuId, HistoryRestaurant restaurant, HistoryBranch branch
});


@override $HistoryRestaurantCopyWith<$Res> get restaurant;@override $HistoryBranchCopyWith<$Res> get branch;

}
/// @nodoc
class __$RedemptionCopyWithImpl<$Res>
    implements _$RedemptionCopyWith<$Res> {
  __$RedemptionCopyWithImpl(this._self, this._then);

  final _Redemption _self;
  final $Res Function(_Redemption) _then;

/// Create a copy of Redemption
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? transactionReference = null,Object? status = null,Object? redemptionDate = null,Object? redeemedAt = null,Object? menuNameSnapshot = null,Object? regularPriceSnapshot = null,Object? currency = null,Object? lunchMenuId = freezed,Object? restaurant = null,Object? branch = null,}) {
  return _then(_Redemption(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,transactionReference: null == transactionReference ? _self.transactionReference : transactionReference // ignore: cast_nullable_to_non_nullable
as String,status: null == status ? _self.status : status // ignore: cast_nullable_to_non_nullable
as String,redemptionDate: null == redemptionDate ? _self.redemptionDate : redemptionDate // ignore: cast_nullable_to_non_nullable
as DateTime,redeemedAt: null == redeemedAt ? _self.redeemedAt : redeemedAt // ignore: cast_nullable_to_non_nullable
as DateTime,menuNameSnapshot: null == menuNameSnapshot ? _self.menuNameSnapshot : menuNameSnapshot // ignore: cast_nullable_to_non_nullable
as String,regularPriceSnapshot: null == regularPriceSnapshot ? _self.regularPriceSnapshot : regularPriceSnapshot // ignore: cast_nullable_to_non_nullable
as String,currency: null == currency ? _self.currency : currency // ignore: cast_nullable_to_non_nullable
as String,lunchMenuId: freezed == lunchMenuId ? _self.lunchMenuId : lunchMenuId // ignore: cast_nullable_to_non_nullable
as String?,restaurant: null == restaurant ? _self.restaurant : restaurant // ignore: cast_nullable_to_non_nullable
as HistoryRestaurant,branch: null == branch ? _self.branch : branch // ignore: cast_nullable_to_non_nullable
as HistoryBranch,
  ));
}

/// Create a copy of Redemption
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$HistoryRestaurantCopyWith<$Res> get restaurant {
  
  return $HistoryRestaurantCopyWith<$Res>(_self.restaurant, (value) {
    return _then(_self.copyWith(restaurant: value));
  });
}/// Create a copy of Redemption
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$HistoryBranchCopyWith<$Res> get branch {
  
  return $HistoryBranchCopyWith<$Res>(_self.branch, (value) {
    return _then(_self.copyWith(branch: value));
  });
}
}

// dart format on
