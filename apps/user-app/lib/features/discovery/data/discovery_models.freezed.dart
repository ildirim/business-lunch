// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'discovery_models.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$CatalogContext {

 bool get hasActiveSubscription; String? get subscriptionId; String? get planId; String? get planName;
/// Create a copy of CatalogContext
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$CatalogContextCopyWith<CatalogContext> get copyWith => _$CatalogContextCopyWithImpl<CatalogContext>(this as CatalogContext, _$identity);

  /// Serializes this CatalogContext to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as CatalogContext;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is CatalogContext&&(identical(other.hasActiveSubscription, _this.hasActiveSubscription) || other.hasActiveSubscription == _this.hasActiveSubscription)&&(identical(other.subscriptionId, _this.subscriptionId) || other.subscriptionId == _this.subscriptionId)&&(identical(other.planId, _this.planId) || other.planId == _this.planId)&&(identical(other.planName, _this.planName) || other.planName == _this.planName));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as CatalogContext;
  return Object.hash(runtimeType,_this.hasActiveSubscription,_this.subscriptionId,_this.planId,_this.planName);
}

@override
String toString() {
  final _this = this as CatalogContext;
  return 'CatalogContext(hasActiveSubscription: ${_this.hasActiveSubscription}, subscriptionId: ${_this.subscriptionId}, planId: ${_this.planId}, planName: ${_this.planName})';
}


}

/// @nodoc
abstract mixin class $CatalogContextCopyWith<$Res>  {
  factory $CatalogContextCopyWith(CatalogContext value, $Res Function(CatalogContext) _then) = _$CatalogContextCopyWithImpl;
@useResult
$Res call({
 bool hasActiveSubscription, String? subscriptionId, String? planId, String? planName
});




}
/// @nodoc
class _$CatalogContextCopyWithImpl<$Res>
    implements $CatalogContextCopyWith<$Res> {
  _$CatalogContextCopyWithImpl(this._self, this._then);

  final CatalogContext _self;
  final $Res Function(CatalogContext) _then;

/// Create a copy of CatalogContext
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? hasActiveSubscription = null,Object? subscriptionId = freezed,Object? planId = freezed,Object? planName = freezed,}) {
  return _then(CatalogContext(
hasActiveSubscription: null == hasActiveSubscription ? _self.hasActiveSubscription : hasActiveSubscription // ignore: cast_nullable_to_non_nullable
as bool,subscriptionId: freezed == subscriptionId ? _self.subscriptionId : subscriptionId // ignore: cast_nullable_to_non_nullable
as String?,planId: freezed == planId ? _self.planId : planId // ignore: cast_nullable_to_non_nullable
as String?,planName: freezed == planName ? _self.planName : planName // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}

}


/// Adds pattern-matching-related methods to [CatalogContext].
extension CatalogContextPatterns on CatalogContext {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _CatalogContext value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _CatalogContext() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _CatalogContext value)  $default,){
final _that = this;
switch (_that) {
case _CatalogContext():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _CatalogContext value)?  $default,){
final _that = this;
switch (_that) {
case _CatalogContext() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( bool hasActiveSubscription,  String? subscriptionId,  String? planId,  String? planName)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _CatalogContext() when $default != null:
return $default(_that.hasActiveSubscription,_that.subscriptionId,_that.planId,_that.planName);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( bool hasActiveSubscription,  String? subscriptionId,  String? planId,  String? planName)  $default,) {final _that = this;
switch (_that) {
case _CatalogContext():
return $default(_that.hasActiveSubscription,_that.subscriptionId,_that.planId,_that.planName);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( bool hasActiveSubscription,  String? subscriptionId,  String? planId,  String? planName)?  $default,) {final _that = this;
switch (_that) {
case _CatalogContext() when $default != null:
return $default(_that.hasActiveSubscription,_that.subscriptionId,_that.planId,_that.planName);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _CatalogContext implements CatalogContext {
  const _CatalogContext({required this.hasActiveSubscription, this.subscriptionId, this.planId, this.planName});
  factory _CatalogContext.fromJson(Map<String, dynamic> json) => _$CatalogContextFromJson(json);

@override final  bool hasActiveSubscription;
@override final  String? subscriptionId;
@override final  String? planId;
@override final  String? planName;

/// Create a copy of CatalogContext
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$CatalogContextCopyWith<_CatalogContext> get copyWith => __$CatalogContextCopyWithImpl<_CatalogContext>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$CatalogContextToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _CatalogContext&&(identical(other.hasActiveSubscription, hasActiveSubscription) || other.hasActiveSubscription == hasActiveSubscription)&&(identical(other.subscriptionId, subscriptionId) || other.subscriptionId == subscriptionId)&&(identical(other.planId, planId) || other.planId == planId)&&(identical(other.planName, planName) || other.planName == planName));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,hasActiveSubscription,subscriptionId,planId,planName);
}

@override
String toString() {
    return 'CatalogContext(hasActiveSubscription: $hasActiveSubscription, subscriptionId: $subscriptionId, planId: $planId, planName: $planName)';
}


}

/// @nodoc
abstract mixin class _$CatalogContextCopyWith<$Res> implements $CatalogContextCopyWith<$Res> {
  factory _$CatalogContextCopyWith(_CatalogContext value, $Res Function(_CatalogContext) _then) = __$CatalogContextCopyWithImpl;
@override @useResult
$Res call({
 bool hasActiveSubscription, String? subscriptionId, String? planId, String? planName
});




}
/// @nodoc
class __$CatalogContextCopyWithImpl<$Res>
    implements _$CatalogContextCopyWith<$Res> {
  __$CatalogContextCopyWithImpl(this._self, this._then);

  final _CatalogContext _self;
  final $Res Function(_CatalogContext) _then;

/// Create a copy of CatalogContext
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? hasActiveSubscription = null,Object? subscriptionId = freezed,Object? planId = freezed,Object? planName = freezed,}) {
  return _then(_CatalogContext(
hasActiveSubscription: null == hasActiveSubscription ? _self.hasActiveSubscription : hasActiveSubscription // ignore: cast_nullable_to_non_nullable
as bool,subscriptionId: freezed == subscriptionId ? _self.subscriptionId : subscriptionId // ignore: cast_nullable_to_non_nullable
as String?,planId: freezed == planId ? _self.planId : planId // ignore: cast_nullable_to_non_nullable
as String?,planName: freezed == planName ? _self.planName : planName // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}


}


/// @nodoc
mixin _$NearestBranch {

 String get id; String get name; String get addressLine; String get city; String? get district; double get latitude; double get longitude; bool get isLunchAvailable; String get lunchStartTime; String get lunchEndTime;
/// Create a copy of NearestBranch
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$NearestBranchCopyWith<NearestBranch> get copyWith => _$NearestBranchCopyWithImpl<NearestBranch>(this as NearestBranch, _$identity);

  /// Serializes this NearestBranch to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as NearestBranch;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is NearestBranch&&(identical(other.id, _this.id) || other.id == _this.id)&&(identical(other.name, _this.name) || other.name == _this.name)&&(identical(other.addressLine, _this.addressLine) || other.addressLine == _this.addressLine)&&(identical(other.city, _this.city) || other.city == _this.city)&&(identical(other.district, _this.district) || other.district == _this.district)&&(identical(other.latitude, _this.latitude) || other.latitude == _this.latitude)&&(identical(other.longitude, _this.longitude) || other.longitude == _this.longitude)&&(identical(other.isLunchAvailable, _this.isLunchAvailable) || other.isLunchAvailable == _this.isLunchAvailable)&&(identical(other.lunchStartTime, _this.lunchStartTime) || other.lunchStartTime == _this.lunchStartTime)&&(identical(other.lunchEndTime, _this.lunchEndTime) || other.lunchEndTime == _this.lunchEndTime));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as NearestBranch;
  return Object.hash(runtimeType,_this.id,_this.name,_this.addressLine,_this.city,_this.district,_this.latitude,_this.longitude,_this.isLunchAvailable,_this.lunchStartTime,_this.lunchEndTime);
}

@override
String toString() {
  final _this = this as NearestBranch;
  return 'NearestBranch(id: ${_this.id}, name: ${_this.name}, addressLine: ${_this.addressLine}, city: ${_this.city}, district: ${_this.district}, latitude: ${_this.latitude}, longitude: ${_this.longitude}, isLunchAvailable: ${_this.isLunchAvailable}, lunchStartTime: ${_this.lunchStartTime}, lunchEndTime: ${_this.lunchEndTime})';
}


}

/// @nodoc
abstract mixin class $NearestBranchCopyWith<$Res>  {
  factory $NearestBranchCopyWith(NearestBranch value, $Res Function(NearestBranch) _then) = _$NearestBranchCopyWithImpl;
@useResult
$Res call({
 String id, String name, String addressLine, String city, String? district, double latitude, double longitude, bool isLunchAvailable, String lunchStartTime, String lunchEndTime
});




}
/// @nodoc
class _$NearestBranchCopyWithImpl<$Res>
    implements $NearestBranchCopyWith<$Res> {
  _$NearestBranchCopyWithImpl(this._self, this._then);

  final NearestBranch _self;
  final $Res Function(NearestBranch) _then;

/// Create a copy of NearestBranch
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? name = null,Object? addressLine = null,Object? city = null,Object? district = freezed,Object? latitude = null,Object? longitude = null,Object? isLunchAvailable = null,Object? lunchStartTime = null,Object? lunchEndTime = null,}) {
  return _then(NearestBranch(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,name: null == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String,addressLine: null == addressLine ? _self.addressLine : addressLine // ignore: cast_nullable_to_non_nullable
as String,city: null == city ? _self.city : city // ignore: cast_nullable_to_non_nullable
as String,district: freezed == district ? _self.district : district // ignore: cast_nullable_to_non_nullable
as String?,latitude: null == latitude ? _self.latitude : latitude // ignore: cast_nullable_to_non_nullable
as double,longitude: null == longitude ? _self.longitude : longitude // ignore: cast_nullable_to_non_nullable
as double,isLunchAvailable: null == isLunchAvailable ? _self.isLunchAvailable : isLunchAvailable // ignore: cast_nullable_to_non_nullable
as bool,lunchStartTime: null == lunchStartTime ? _self.lunchStartTime : lunchStartTime // ignore: cast_nullable_to_non_nullable
as String,lunchEndTime: null == lunchEndTime ? _self.lunchEndTime : lunchEndTime // ignore: cast_nullable_to_non_nullable
as String,
  ));
}

}


/// Adds pattern-matching-related methods to [NearestBranch].
extension NearestBranchPatterns on NearestBranch {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _NearestBranch value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _NearestBranch() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _NearestBranch value)  $default,){
final _that = this;
switch (_that) {
case _NearestBranch():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _NearestBranch value)?  $default,){
final _that = this;
switch (_that) {
case _NearestBranch() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String id,  String name,  String addressLine,  String city,  String? district,  double latitude,  double longitude,  bool isLunchAvailable,  String lunchStartTime,  String lunchEndTime)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _NearestBranch() when $default != null:
return $default(_that.id,_that.name,_that.addressLine,_that.city,_that.district,_that.latitude,_that.longitude,_that.isLunchAvailable,_that.lunchStartTime,_that.lunchEndTime);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String id,  String name,  String addressLine,  String city,  String? district,  double latitude,  double longitude,  bool isLunchAvailable,  String lunchStartTime,  String lunchEndTime)  $default,) {final _that = this;
switch (_that) {
case _NearestBranch():
return $default(_that.id,_that.name,_that.addressLine,_that.city,_that.district,_that.latitude,_that.longitude,_that.isLunchAvailable,_that.lunchStartTime,_that.lunchEndTime);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String id,  String name,  String addressLine,  String city,  String? district,  double latitude,  double longitude,  bool isLunchAvailable,  String lunchStartTime,  String lunchEndTime)?  $default,) {final _that = this;
switch (_that) {
case _NearestBranch() when $default != null:
return $default(_that.id,_that.name,_that.addressLine,_that.city,_that.district,_that.latitude,_that.longitude,_that.isLunchAvailable,_that.lunchStartTime,_that.lunchEndTime);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _NearestBranch implements NearestBranch {
  const _NearestBranch({required this.id, required this.name, required this.addressLine, required this.city, this.district, required this.latitude, required this.longitude, required this.isLunchAvailable, required this.lunchStartTime, required this.lunchEndTime});
  factory _NearestBranch.fromJson(Map<String, dynamic> json) => _$NearestBranchFromJson(json);

@override final  String id;
@override final  String name;
@override final  String addressLine;
@override final  String city;
@override final  String? district;
@override final  double latitude;
@override final  double longitude;
@override final  bool isLunchAvailable;
@override final  String lunchStartTime;
@override final  String lunchEndTime;

/// Create a copy of NearestBranch
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$NearestBranchCopyWith<_NearestBranch> get copyWith => __$NearestBranchCopyWithImpl<_NearestBranch>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$NearestBranchToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _NearestBranch&&(identical(other.id, id) || other.id == id)&&(identical(other.name, name) || other.name == name)&&(identical(other.addressLine, addressLine) || other.addressLine == addressLine)&&(identical(other.city, city) || other.city == city)&&(identical(other.district, district) || other.district == district)&&(identical(other.latitude, latitude) || other.latitude == latitude)&&(identical(other.longitude, longitude) || other.longitude == longitude)&&(identical(other.isLunchAvailable, isLunchAvailable) || other.isLunchAvailable == isLunchAvailable)&&(identical(other.lunchStartTime, lunchStartTime) || other.lunchStartTime == lunchStartTime)&&(identical(other.lunchEndTime, lunchEndTime) || other.lunchEndTime == lunchEndTime));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,id,name,addressLine,city,district,latitude,longitude,isLunchAvailable,lunchStartTime,lunchEndTime);
}

@override
String toString() {
    return 'NearestBranch(id: $id, name: $name, addressLine: $addressLine, city: $city, district: $district, latitude: $latitude, longitude: $longitude, isLunchAvailable: $isLunchAvailable, lunchStartTime: $lunchStartTime, lunchEndTime: $lunchEndTime)';
}


}

/// @nodoc
abstract mixin class _$NearestBranchCopyWith<$Res> implements $NearestBranchCopyWith<$Res> {
  factory _$NearestBranchCopyWith(_NearestBranch value, $Res Function(_NearestBranch) _then) = __$NearestBranchCopyWithImpl;
@override @useResult
$Res call({
 String id, String name, String addressLine, String city, String? district, double latitude, double longitude, bool isLunchAvailable, String lunchStartTime, String lunchEndTime
});




}
/// @nodoc
class __$NearestBranchCopyWithImpl<$Res>
    implements _$NearestBranchCopyWith<$Res> {
  __$NearestBranchCopyWithImpl(this._self, this._then);

  final _NearestBranch _self;
  final $Res Function(_NearestBranch) _then;

/// Create a copy of NearestBranch
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? name = null,Object? addressLine = null,Object? city = null,Object? district = freezed,Object? latitude = null,Object? longitude = null,Object? isLunchAvailable = null,Object? lunchStartTime = null,Object? lunchEndTime = null,}) {
  return _then(_NearestBranch(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,name: null == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String,addressLine: null == addressLine ? _self.addressLine : addressLine // ignore: cast_nullable_to_non_nullable
as String,city: null == city ? _self.city : city // ignore: cast_nullable_to_non_nullable
as String,district: freezed == district ? _self.district : district // ignore: cast_nullable_to_non_nullable
as String?,latitude: null == latitude ? _self.latitude : latitude // ignore: cast_nullable_to_non_nullable
as double,longitude: null == longitude ? _self.longitude : longitude // ignore: cast_nullable_to_non_nullable
as double,isLunchAvailable: null == isLunchAvailable ? _self.isLunchAvailable : isLunchAvailable // ignore: cast_nullable_to_non_nullable
as bool,lunchStartTime: null == lunchStartTime ? _self.lunchStartTime : lunchStartTime // ignore: cast_nullable_to_non_nullable
as String,lunchEndTime: null == lunchEndTime ? _self.lunchEndTime : lunchEndTime // ignore: cast_nullable_to_non_nullable
as String,
  ));
}


}


/// @nodoc
mixin _$RestaurantSummary {

 String get id; String get name; String? get description; String? get logoUrl; int? get distanceMeters; String get nearestBranchId; NearestBranch? get nearestBranch; int get branchCount; bool get hasEligibleMenus; int get eligibleMenuCount; int get eligibleMenusAvailableNow; bool get servingLunchNow;
/// Create a copy of RestaurantSummary
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$RestaurantSummaryCopyWith<RestaurantSummary> get copyWith => _$RestaurantSummaryCopyWithImpl<RestaurantSummary>(this as RestaurantSummary, _$identity);

  /// Serializes this RestaurantSummary to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as RestaurantSummary;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is RestaurantSummary&&(identical(other.id, _this.id) || other.id == _this.id)&&(identical(other.name, _this.name) || other.name == _this.name)&&(identical(other.description, _this.description) || other.description == _this.description)&&(identical(other.logoUrl, _this.logoUrl) || other.logoUrl == _this.logoUrl)&&(identical(other.distanceMeters, _this.distanceMeters) || other.distanceMeters == _this.distanceMeters)&&(identical(other.nearestBranchId, _this.nearestBranchId) || other.nearestBranchId == _this.nearestBranchId)&&(identical(other.nearestBranch, _this.nearestBranch) || other.nearestBranch == _this.nearestBranch)&&(identical(other.branchCount, _this.branchCount) || other.branchCount == _this.branchCount)&&(identical(other.hasEligibleMenus, _this.hasEligibleMenus) || other.hasEligibleMenus == _this.hasEligibleMenus)&&(identical(other.eligibleMenuCount, _this.eligibleMenuCount) || other.eligibleMenuCount == _this.eligibleMenuCount)&&(identical(other.eligibleMenusAvailableNow, _this.eligibleMenusAvailableNow) || other.eligibleMenusAvailableNow == _this.eligibleMenusAvailableNow)&&(identical(other.servingLunchNow, _this.servingLunchNow) || other.servingLunchNow == _this.servingLunchNow));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as RestaurantSummary;
  return Object.hash(runtimeType,_this.id,_this.name,_this.description,_this.logoUrl,_this.distanceMeters,_this.nearestBranchId,_this.nearestBranch,_this.branchCount,_this.hasEligibleMenus,_this.eligibleMenuCount,_this.eligibleMenusAvailableNow,_this.servingLunchNow);
}

@override
String toString() {
  final _this = this as RestaurantSummary;
  return 'RestaurantSummary(id: ${_this.id}, name: ${_this.name}, description: ${_this.description}, logoUrl: ${_this.logoUrl}, distanceMeters: ${_this.distanceMeters}, nearestBranchId: ${_this.nearestBranchId}, nearestBranch: ${_this.nearestBranch}, branchCount: ${_this.branchCount}, hasEligibleMenus: ${_this.hasEligibleMenus}, eligibleMenuCount: ${_this.eligibleMenuCount}, eligibleMenusAvailableNow: ${_this.eligibleMenusAvailableNow}, servingLunchNow: ${_this.servingLunchNow})';
}


}

/// @nodoc
abstract mixin class $RestaurantSummaryCopyWith<$Res>  {
  factory $RestaurantSummaryCopyWith(RestaurantSummary value, $Res Function(RestaurantSummary) _then) = _$RestaurantSummaryCopyWithImpl;
@useResult
$Res call({
 String id, String name, String? description, String? logoUrl, int? distanceMeters, String nearestBranchId, NearestBranch? nearestBranch, int branchCount, bool hasEligibleMenus, int eligibleMenuCount, int eligibleMenusAvailableNow, bool servingLunchNow
});


$NearestBranchCopyWith<$Res>? get nearestBranch;

}
/// @nodoc
class _$RestaurantSummaryCopyWithImpl<$Res>
    implements $RestaurantSummaryCopyWith<$Res> {
  _$RestaurantSummaryCopyWithImpl(this._self, this._then);

  final RestaurantSummary _self;
  final $Res Function(RestaurantSummary) _then;

/// Create a copy of RestaurantSummary
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? name = null,Object? description = freezed,Object? logoUrl = freezed,Object? distanceMeters = freezed,Object? nearestBranchId = null,Object? nearestBranch = freezed,Object? branchCount = null,Object? hasEligibleMenus = null,Object? eligibleMenuCount = null,Object? eligibleMenusAvailableNow = null,Object? servingLunchNow = null,}) {
  return _then(RestaurantSummary(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,name: null == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String,description: freezed == description ? _self.description : description // ignore: cast_nullable_to_non_nullable
as String?,logoUrl: freezed == logoUrl ? _self.logoUrl : logoUrl // ignore: cast_nullable_to_non_nullable
as String?,distanceMeters: freezed == distanceMeters ? _self.distanceMeters : distanceMeters // ignore: cast_nullable_to_non_nullable
as int?,nearestBranchId: null == nearestBranchId ? _self.nearestBranchId : nearestBranchId // ignore: cast_nullable_to_non_nullable
as String,nearestBranch: freezed == nearestBranch ? _self.nearestBranch : nearestBranch // ignore: cast_nullable_to_non_nullable
as NearestBranch?,branchCount: null == branchCount ? _self.branchCount : branchCount // ignore: cast_nullable_to_non_nullable
as int,hasEligibleMenus: null == hasEligibleMenus ? _self.hasEligibleMenus : hasEligibleMenus // ignore: cast_nullable_to_non_nullable
as bool,eligibleMenuCount: null == eligibleMenuCount ? _self.eligibleMenuCount : eligibleMenuCount // ignore: cast_nullable_to_non_nullable
as int,eligibleMenusAvailableNow: null == eligibleMenusAvailableNow ? _self.eligibleMenusAvailableNow : eligibleMenusAvailableNow // ignore: cast_nullable_to_non_nullable
as int,servingLunchNow: null == servingLunchNow ? _self.servingLunchNow : servingLunchNow // ignore: cast_nullable_to_non_nullable
as bool,
  ));
}
/// Create a copy of RestaurantSummary
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$NearestBranchCopyWith<$Res>? get nearestBranch {
    if (_self.nearestBranch == null) {
    return null;
  }

  return $NearestBranchCopyWith<$Res>(_self.nearestBranch!, (value) {
    return _then(_self.copyWith(nearestBranch: value));
  });
}
}


/// Adds pattern-matching-related methods to [RestaurantSummary].
extension RestaurantSummaryPatterns on RestaurantSummary {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _RestaurantSummary value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _RestaurantSummary() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _RestaurantSummary value)  $default,){
final _that = this;
switch (_that) {
case _RestaurantSummary():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _RestaurantSummary value)?  $default,){
final _that = this;
switch (_that) {
case _RestaurantSummary() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String id,  String name,  String? description,  String? logoUrl,  int? distanceMeters,  String nearestBranchId,  NearestBranch? nearestBranch,  int branchCount,  bool hasEligibleMenus,  int eligibleMenuCount,  int eligibleMenusAvailableNow,  bool servingLunchNow)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _RestaurantSummary() when $default != null:
return $default(_that.id,_that.name,_that.description,_that.logoUrl,_that.distanceMeters,_that.nearestBranchId,_that.nearestBranch,_that.branchCount,_that.hasEligibleMenus,_that.eligibleMenuCount,_that.eligibleMenusAvailableNow,_that.servingLunchNow);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String id,  String name,  String? description,  String? logoUrl,  int? distanceMeters,  String nearestBranchId,  NearestBranch? nearestBranch,  int branchCount,  bool hasEligibleMenus,  int eligibleMenuCount,  int eligibleMenusAvailableNow,  bool servingLunchNow)  $default,) {final _that = this;
switch (_that) {
case _RestaurantSummary():
return $default(_that.id,_that.name,_that.description,_that.logoUrl,_that.distanceMeters,_that.nearestBranchId,_that.nearestBranch,_that.branchCount,_that.hasEligibleMenus,_that.eligibleMenuCount,_that.eligibleMenusAvailableNow,_that.servingLunchNow);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String id,  String name,  String? description,  String? logoUrl,  int? distanceMeters,  String nearestBranchId,  NearestBranch? nearestBranch,  int branchCount,  bool hasEligibleMenus,  int eligibleMenuCount,  int eligibleMenusAvailableNow,  bool servingLunchNow)?  $default,) {final _that = this;
switch (_that) {
case _RestaurantSummary() when $default != null:
return $default(_that.id,_that.name,_that.description,_that.logoUrl,_that.distanceMeters,_that.nearestBranchId,_that.nearestBranch,_that.branchCount,_that.hasEligibleMenus,_that.eligibleMenuCount,_that.eligibleMenusAvailableNow,_that.servingLunchNow);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _RestaurantSummary implements RestaurantSummary {
  const _RestaurantSummary({required this.id, required this.name, this.description, this.logoUrl, this.distanceMeters, required this.nearestBranchId, this.nearestBranch, required this.branchCount, required this.hasEligibleMenus, this.eligibleMenuCount = 0, this.eligibleMenusAvailableNow = 0, required this.servingLunchNow});
  factory _RestaurantSummary.fromJson(Map<String, dynamic> json) => _$RestaurantSummaryFromJson(json);

@override final  String id;
@override final  String name;
@override final  String? description;
@override final  String? logoUrl;
@override final  int? distanceMeters;
@override final  String nearestBranchId;
@override final  NearestBranch? nearestBranch;
@override final  int branchCount;
@override final  bool hasEligibleMenus;
@override@JsonKey() final  int eligibleMenuCount;
@override@JsonKey() final  int eligibleMenusAvailableNow;
@override final  bool servingLunchNow;

/// Create a copy of RestaurantSummary
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$RestaurantSummaryCopyWith<_RestaurantSummary> get copyWith => __$RestaurantSummaryCopyWithImpl<_RestaurantSummary>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$RestaurantSummaryToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _RestaurantSummary&&(identical(other.id, id) || other.id == id)&&(identical(other.name, name) || other.name == name)&&(identical(other.description, description) || other.description == description)&&(identical(other.logoUrl, logoUrl) || other.logoUrl == logoUrl)&&(identical(other.distanceMeters, distanceMeters) || other.distanceMeters == distanceMeters)&&(identical(other.nearestBranchId, nearestBranchId) || other.nearestBranchId == nearestBranchId)&&(identical(other.nearestBranch, nearestBranch) || other.nearestBranch == nearestBranch)&&(identical(other.branchCount, branchCount) || other.branchCount == branchCount)&&(identical(other.hasEligibleMenus, hasEligibleMenus) || other.hasEligibleMenus == hasEligibleMenus)&&(identical(other.eligibleMenuCount, eligibleMenuCount) || other.eligibleMenuCount == eligibleMenuCount)&&(identical(other.eligibleMenusAvailableNow, eligibleMenusAvailableNow) || other.eligibleMenusAvailableNow == eligibleMenusAvailableNow)&&(identical(other.servingLunchNow, servingLunchNow) || other.servingLunchNow == servingLunchNow));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,id,name,description,logoUrl,distanceMeters,nearestBranchId,nearestBranch,branchCount,hasEligibleMenus,eligibleMenuCount,eligibleMenusAvailableNow,servingLunchNow);
}

@override
String toString() {
    return 'RestaurantSummary(id: $id, name: $name, description: $description, logoUrl: $logoUrl, distanceMeters: $distanceMeters, nearestBranchId: $nearestBranchId, nearestBranch: $nearestBranch, branchCount: $branchCount, hasEligibleMenus: $hasEligibleMenus, eligibleMenuCount: $eligibleMenuCount, eligibleMenusAvailableNow: $eligibleMenusAvailableNow, servingLunchNow: $servingLunchNow)';
}


}

/// @nodoc
abstract mixin class _$RestaurantSummaryCopyWith<$Res> implements $RestaurantSummaryCopyWith<$Res> {
  factory _$RestaurantSummaryCopyWith(_RestaurantSummary value, $Res Function(_RestaurantSummary) _then) = __$RestaurantSummaryCopyWithImpl;
@override @useResult
$Res call({
 String id, String name, String? description, String? logoUrl, int? distanceMeters, String nearestBranchId, NearestBranch? nearestBranch, int branchCount, bool hasEligibleMenus, int eligibleMenuCount, int eligibleMenusAvailableNow, bool servingLunchNow
});


@override $NearestBranchCopyWith<$Res>? get nearestBranch;

}
/// @nodoc
class __$RestaurantSummaryCopyWithImpl<$Res>
    implements _$RestaurantSummaryCopyWith<$Res> {
  __$RestaurantSummaryCopyWithImpl(this._self, this._then);

  final _RestaurantSummary _self;
  final $Res Function(_RestaurantSummary) _then;

/// Create a copy of RestaurantSummary
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? name = null,Object? description = freezed,Object? logoUrl = freezed,Object? distanceMeters = freezed,Object? nearestBranchId = null,Object? nearestBranch = freezed,Object? branchCount = null,Object? hasEligibleMenus = null,Object? eligibleMenuCount = null,Object? eligibleMenusAvailableNow = null,Object? servingLunchNow = null,}) {
  return _then(_RestaurantSummary(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,name: null == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String,description: freezed == description ? _self.description : description // ignore: cast_nullable_to_non_nullable
as String?,logoUrl: freezed == logoUrl ? _self.logoUrl : logoUrl // ignore: cast_nullable_to_non_nullable
as String?,distanceMeters: freezed == distanceMeters ? _self.distanceMeters : distanceMeters // ignore: cast_nullable_to_non_nullable
as int?,nearestBranchId: null == nearestBranchId ? _self.nearestBranchId : nearestBranchId // ignore: cast_nullable_to_non_nullable
as String,nearestBranch: freezed == nearestBranch ? _self.nearestBranch : nearestBranch // ignore: cast_nullable_to_non_nullable
as NearestBranch?,branchCount: null == branchCount ? _self.branchCount : branchCount // ignore: cast_nullable_to_non_nullable
as int,hasEligibleMenus: null == hasEligibleMenus ? _self.hasEligibleMenus : hasEligibleMenus // ignore: cast_nullable_to_non_nullable
as bool,eligibleMenuCount: null == eligibleMenuCount ? _self.eligibleMenuCount : eligibleMenuCount // ignore: cast_nullable_to_non_nullable
as int,eligibleMenusAvailableNow: null == eligibleMenusAvailableNow ? _self.eligibleMenusAvailableNow : eligibleMenusAvailableNow // ignore: cast_nullable_to_non_nullable
as int,servingLunchNow: null == servingLunchNow ? _self.servingLunchNow : servingLunchNow // ignore: cast_nullable_to_non_nullable
as bool,
  ));
}

/// Create a copy of RestaurantSummary
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$NearestBranchCopyWith<$Res>? get nearestBranch {
    if (_self.nearestBranch == null) {
    return null;
  }

  return $NearestBranchCopyWith<$Res>(_self.nearestBranch!, (value) {
    return _then(_self.copyWith(nearestBranch: value));
  });
}
}


/// @nodoc
mixin _$OpeningHours {

 int get day; String get open; String get close;
/// Create a copy of OpeningHours
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$OpeningHoursCopyWith<OpeningHours> get copyWith => _$OpeningHoursCopyWithImpl<OpeningHours>(this as OpeningHours, _$identity);

  /// Serializes this OpeningHours to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as OpeningHours;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is OpeningHours&&(identical(other.day, _this.day) || other.day == _this.day)&&(identical(other.open, _this.open) || other.open == _this.open)&&(identical(other.close, _this.close) || other.close == _this.close));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as OpeningHours;
  return Object.hash(runtimeType,_this.day,_this.open,_this.close);
}

@override
String toString() {
  final _this = this as OpeningHours;
  return 'OpeningHours(day: ${_this.day}, open: ${_this.open}, close: ${_this.close})';
}


}

/// @nodoc
abstract mixin class $OpeningHoursCopyWith<$Res>  {
  factory $OpeningHoursCopyWith(OpeningHours value, $Res Function(OpeningHours) _then) = _$OpeningHoursCopyWithImpl;
@useResult
$Res call({
 int day, String open, String close
});




}
/// @nodoc
class _$OpeningHoursCopyWithImpl<$Res>
    implements $OpeningHoursCopyWith<$Res> {
  _$OpeningHoursCopyWithImpl(this._self, this._then);

  final OpeningHours _self;
  final $Res Function(OpeningHours) _then;

/// Create a copy of OpeningHours
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? day = null,Object? open = null,Object? close = null,}) {
  return _then(OpeningHours(
day: null == day ? _self.day : day // ignore: cast_nullable_to_non_nullable
as int,open: null == open ? _self.open : open // ignore: cast_nullable_to_non_nullable
as String,close: null == close ? _self.close : close // ignore: cast_nullable_to_non_nullable
as String,
  ));
}

}


/// Adds pattern-matching-related methods to [OpeningHours].
extension OpeningHoursPatterns on OpeningHours {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _OpeningHours value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _OpeningHours() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _OpeningHours value)  $default,){
final _that = this;
switch (_that) {
case _OpeningHours():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _OpeningHours value)?  $default,){
final _that = this;
switch (_that) {
case _OpeningHours() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( int day,  String open,  String close)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _OpeningHours() when $default != null:
return $default(_that.day,_that.open,_that.close);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( int day,  String open,  String close)  $default,) {final _that = this;
switch (_that) {
case _OpeningHours():
return $default(_that.day,_that.open,_that.close);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( int day,  String open,  String close)?  $default,) {final _that = this;
switch (_that) {
case _OpeningHours() when $default != null:
return $default(_that.day,_that.open,_that.close);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _OpeningHours implements OpeningHours {
  const _OpeningHours({required this.day, required this.open, required this.close});
  factory _OpeningHours.fromJson(Map<String, dynamic> json) => _$OpeningHoursFromJson(json);

@override final  int day;
@override final  String open;
@override final  String close;

/// Create a copy of OpeningHours
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$OpeningHoursCopyWith<_OpeningHours> get copyWith => __$OpeningHoursCopyWithImpl<_OpeningHours>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$OpeningHoursToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _OpeningHours&&(identical(other.day, day) || other.day == day)&&(identical(other.open, open) || other.open == open)&&(identical(other.close, close) || other.close == close));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,day,open,close);
}

@override
String toString() {
    return 'OpeningHours(day: $day, open: $open, close: $close)';
}


}

/// @nodoc
abstract mixin class _$OpeningHoursCopyWith<$Res> implements $OpeningHoursCopyWith<$Res> {
  factory _$OpeningHoursCopyWith(_OpeningHours value, $Res Function(_OpeningHours) _then) = __$OpeningHoursCopyWithImpl;
@override @useResult
$Res call({
 int day, String open, String close
});




}
/// @nodoc
class __$OpeningHoursCopyWithImpl<$Res>
    implements _$OpeningHoursCopyWith<$Res> {
  __$OpeningHoursCopyWithImpl(this._self, this._then);

  final _OpeningHours _self;
  final $Res Function(_OpeningHours) _then;

/// Create a copy of OpeningHours
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? day = null,Object? open = null,Object? close = null,}) {
  return _then(_OpeningHours(
day: null == day ? _self.day : day // ignore: cast_nullable_to_non_nullable
as int,open: null == open ? _self.open : open // ignore: cast_nullable_to_non_nullable
as String,close: null == close ? _self.close : close // ignore: cast_nullable_to_non_nullable
as String,
  ));
}


}


/// @nodoc
mixin _$BranchSummary {

 String get id; String get restaurantId; String get name; String get addressLine; String get city; String? get district; double get latitude; double get longitude; String? get phone; String get timezone; List<OpeningHours> get openingHours; bool get isLunchAvailable; String get lunchStartTime; String get lunchEndTime; int? get distanceMeters;
/// Create a copy of BranchSummary
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$BranchSummaryCopyWith<BranchSummary> get copyWith => _$BranchSummaryCopyWithImpl<BranchSummary>(this as BranchSummary, _$identity);

  /// Serializes this BranchSummary to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as BranchSummary;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is BranchSummary&&(identical(other.id, _this.id) || other.id == _this.id)&&(identical(other.restaurantId, _this.restaurantId) || other.restaurantId == _this.restaurantId)&&(identical(other.name, _this.name) || other.name == _this.name)&&(identical(other.addressLine, _this.addressLine) || other.addressLine == _this.addressLine)&&(identical(other.city, _this.city) || other.city == _this.city)&&(identical(other.district, _this.district) || other.district == _this.district)&&(identical(other.latitude, _this.latitude) || other.latitude == _this.latitude)&&(identical(other.longitude, _this.longitude) || other.longitude == _this.longitude)&&(identical(other.phone, _this.phone) || other.phone == _this.phone)&&(identical(other.timezone, _this.timezone) || other.timezone == _this.timezone)&&const DeepCollectionEquality().equals(other.openingHours, _this.openingHours)&&(identical(other.isLunchAvailable, _this.isLunchAvailable) || other.isLunchAvailable == _this.isLunchAvailable)&&(identical(other.lunchStartTime, _this.lunchStartTime) || other.lunchStartTime == _this.lunchStartTime)&&(identical(other.lunchEndTime, _this.lunchEndTime) || other.lunchEndTime == _this.lunchEndTime)&&(identical(other.distanceMeters, _this.distanceMeters) || other.distanceMeters == _this.distanceMeters));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as BranchSummary;
  return Object.hash(runtimeType,_this.id,_this.restaurantId,_this.name,_this.addressLine,_this.city,_this.district,_this.latitude,_this.longitude,_this.phone,_this.timezone,const DeepCollectionEquality().hash(_this.openingHours),_this.isLunchAvailable,_this.lunchStartTime,_this.lunchEndTime,_this.distanceMeters);
}

@override
String toString() {
  final _this = this as BranchSummary;
  return 'BranchSummary(id: ${_this.id}, restaurantId: ${_this.restaurantId}, name: ${_this.name}, addressLine: ${_this.addressLine}, city: ${_this.city}, district: ${_this.district}, latitude: ${_this.latitude}, longitude: ${_this.longitude}, phone: ${_this.phone}, timezone: ${_this.timezone}, openingHours: ${_this.openingHours}, isLunchAvailable: ${_this.isLunchAvailable}, lunchStartTime: ${_this.lunchStartTime}, lunchEndTime: ${_this.lunchEndTime}, distanceMeters: ${_this.distanceMeters})';
}


}

/// @nodoc
abstract mixin class $BranchSummaryCopyWith<$Res>  {
  factory $BranchSummaryCopyWith(BranchSummary value, $Res Function(BranchSummary) _then) = _$BranchSummaryCopyWithImpl;
@useResult
$Res call({
 String id, String restaurantId, String name, String addressLine, String city, String? district, double latitude, double longitude, String? phone, String timezone, List<OpeningHours> openingHours, bool isLunchAvailable, String lunchStartTime, String lunchEndTime, int? distanceMeters
});




}
/// @nodoc
class _$BranchSummaryCopyWithImpl<$Res>
    implements $BranchSummaryCopyWith<$Res> {
  _$BranchSummaryCopyWithImpl(this._self, this._then);

  final BranchSummary _self;
  final $Res Function(BranchSummary) _then;

/// Create a copy of BranchSummary
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? restaurantId = null,Object? name = null,Object? addressLine = null,Object? city = null,Object? district = freezed,Object? latitude = null,Object? longitude = null,Object? phone = freezed,Object? timezone = null,Object? openingHours = null,Object? isLunchAvailable = null,Object? lunchStartTime = null,Object? lunchEndTime = null,Object? distanceMeters = freezed,}) {
  return _then(BranchSummary(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,restaurantId: null == restaurantId ? _self.restaurantId : restaurantId // ignore: cast_nullable_to_non_nullable
as String,name: null == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String,addressLine: null == addressLine ? _self.addressLine : addressLine // ignore: cast_nullable_to_non_nullable
as String,city: null == city ? _self.city : city // ignore: cast_nullable_to_non_nullable
as String,district: freezed == district ? _self.district : district // ignore: cast_nullable_to_non_nullable
as String?,latitude: null == latitude ? _self.latitude : latitude // ignore: cast_nullable_to_non_nullable
as double,longitude: null == longitude ? _self.longitude : longitude // ignore: cast_nullable_to_non_nullable
as double,phone: freezed == phone ? _self.phone : phone // ignore: cast_nullable_to_non_nullable
as String?,timezone: null == timezone ? _self.timezone : timezone // ignore: cast_nullable_to_non_nullable
as String,openingHours: null == openingHours ? _self.openingHours : openingHours // ignore: cast_nullable_to_non_nullable
as List<OpeningHours>,isLunchAvailable: null == isLunchAvailable ? _self.isLunchAvailable : isLunchAvailable // ignore: cast_nullable_to_non_nullable
as bool,lunchStartTime: null == lunchStartTime ? _self.lunchStartTime : lunchStartTime // ignore: cast_nullable_to_non_nullable
as String,lunchEndTime: null == lunchEndTime ? _self.lunchEndTime : lunchEndTime // ignore: cast_nullable_to_non_nullable
as String,distanceMeters: freezed == distanceMeters ? _self.distanceMeters : distanceMeters // ignore: cast_nullable_to_non_nullable
as int?,
  ));
}

}


/// Adds pattern-matching-related methods to [BranchSummary].
extension BranchSummaryPatterns on BranchSummary {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _BranchSummary value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _BranchSummary() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _BranchSummary value)  $default,){
final _that = this;
switch (_that) {
case _BranchSummary():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _BranchSummary value)?  $default,){
final _that = this;
switch (_that) {
case _BranchSummary() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String id,  String restaurantId,  String name,  String addressLine,  String city,  String? district,  double latitude,  double longitude,  String? phone,  String timezone,  List<OpeningHours> openingHours,  bool isLunchAvailable,  String lunchStartTime,  String lunchEndTime,  int? distanceMeters)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _BranchSummary() when $default != null:
return $default(_that.id,_that.restaurantId,_that.name,_that.addressLine,_that.city,_that.district,_that.latitude,_that.longitude,_that.phone,_that.timezone,_that.openingHours,_that.isLunchAvailable,_that.lunchStartTime,_that.lunchEndTime,_that.distanceMeters);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String id,  String restaurantId,  String name,  String addressLine,  String city,  String? district,  double latitude,  double longitude,  String? phone,  String timezone,  List<OpeningHours> openingHours,  bool isLunchAvailable,  String lunchStartTime,  String lunchEndTime,  int? distanceMeters)  $default,) {final _that = this;
switch (_that) {
case _BranchSummary():
return $default(_that.id,_that.restaurantId,_that.name,_that.addressLine,_that.city,_that.district,_that.latitude,_that.longitude,_that.phone,_that.timezone,_that.openingHours,_that.isLunchAvailable,_that.lunchStartTime,_that.lunchEndTime,_that.distanceMeters);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String id,  String restaurantId,  String name,  String addressLine,  String city,  String? district,  double latitude,  double longitude,  String? phone,  String timezone,  List<OpeningHours> openingHours,  bool isLunchAvailable,  String lunchStartTime,  String lunchEndTime,  int? distanceMeters)?  $default,) {final _that = this;
switch (_that) {
case _BranchSummary() when $default != null:
return $default(_that.id,_that.restaurantId,_that.name,_that.addressLine,_that.city,_that.district,_that.latitude,_that.longitude,_that.phone,_that.timezone,_that.openingHours,_that.isLunchAvailable,_that.lunchStartTime,_that.lunchEndTime,_that.distanceMeters);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _BranchSummary implements BranchSummary {
  const _BranchSummary({required this.id, required this.restaurantId, required this.name, required this.addressLine, required this.city, this.district, required this.latitude, required this.longitude, this.phone, required this.timezone,  List<OpeningHours> openingHours = const <OpeningHours>[], required this.isLunchAvailable, required this.lunchStartTime, required this.lunchEndTime, this.distanceMeters}): _openingHours = openingHours;
  factory _BranchSummary.fromJson(Map<String, dynamic> json) => _$BranchSummaryFromJson(json);

@override final  String id;
@override final  String restaurantId;
@override final  String name;
@override final  String addressLine;
@override final  String city;
@override final  String? district;
@override final  double latitude;
@override final  double longitude;
@override final  String? phone;
@override final  String timezone;
 final  List<OpeningHours> _openingHours;
@override@JsonKey() List<OpeningHours> get openingHours {
  if (_openingHours is EqualUnmodifiableListView) return _openingHours;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_openingHours);
}

@override final  bool isLunchAvailable;
@override final  String lunchStartTime;
@override final  String lunchEndTime;
@override final  int? distanceMeters;

/// Create a copy of BranchSummary
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$BranchSummaryCopyWith<_BranchSummary> get copyWith => __$BranchSummaryCopyWithImpl<_BranchSummary>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$BranchSummaryToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _BranchSummary&&(identical(other.id, id) || other.id == id)&&(identical(other.restaurantId, restaurantId) || other.restaurantId == restaurantId)&&(identical(other.name, name) || other.name == name)&&(identical(other.addressLine, addressLine) || other.addressLine == addressLine)&&(identical(other.city, city) || other.city == city)&&(identical(other.district, district) || other.district == district)&&(identical(other.latitude, latitude) || other.latitude == latitude)&&(identical(other.longitude, longitude) || other.longitude == longitude)&&(identical(other.phone, phone) || other.phone == phone)&&(identical(other.timezone, timezone) || other.timezone == timezone)&&const DeepCollectionEquality().equals(other.openingHours, _openingHours)&&(identical(other.isLunchAvailable, isLunchAvailable) || other.isLunchAvailable == isLunchAvailable)&&(identical(other.lunchStartTime, lunchStartTime) || other.lunchStartTime == lunchStartTime)&&(identical(other.lunchEndTime, lunchEndTime) || other.lunchEndTime == lunchEndTime)&&(identical(other.distanceMeters, distanceMeters) || other.distanceMeters == distanceMeters));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,id,restaurantId,name,addressLine,city,district,latitude,longitude,phone,timezone,const DeepCollectionEquality().hash(_openingHours),isLunchAvailable,lunchStartTime,lunchEndTime,distanceMeters);
}

@override
String toString() {
    return 'BranchSummary(id: $id, restaurantId: $restaurantId, name: $name, addressLine: $addressLine, city: $city, district: $district, latitude: $latitude, longitude: $longitude, phone: $phone, timezone: $timezone, openingHours: $openingHours, isLunchAvailable: $isLunchAvailable, lunchStartTime: $lunchStartTime, lunchEndTime: $lunchEndTime, distanceMeters: $distanceMeters)';
}


}

/// @nodoc
abstract mixin class _$BranchSummaryCopyWith<$Res> implements $BranchSummaryCopyWith<$Res> {
  factory _$BranchSummaryCopyWith(_BranchSummary value, $Res Function(_BranchSummary) _then) = __$BranchSummaryCopyWithImpl;
@override @useResult
$Res call({
 String id, String restaurantId, String name, String addressLine, String city, String? district, double latitude, double longitude, String? phone, String timezone, List<OpeningHours> openingHours, bool isLunchAvailable, String lunchStartTime, String lunchEndTime, int? distanceMeters
});




}
/// @nodoc
class __$BranchSummaryCopyWithImpl<$Res>
    implements _$BranchSummaryCopyWith<$Res> {
  __$BranchSummaryCopyWithImpl(this._self, this._then);

  final _BranchSummary _self;
  final $Res Function(_BranchSummary) _then;

/// Create a copy of BranchSummary
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? restaurantId = null,Object? name = null,Object? addressLine = null,Object? city = null,Object? district = freezed,Object? latitude = null,Object? longitude = null,Object? phone = freezed,Object? timezone = null,Object? openingHours = null,Object? isLunchAvailable = null,Object? lunchStartTime = null,Object? lunchEndTime = null,Object? distanceMeters = freezed,}) {
  return _then(_BranchSummary(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,restaurantId: null == restaurantId ? _self.restaurantId : restaurantId // ignore: cast_nullable_to_non_nullable
as String,name: null == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String,addressLine: null == addressLine ? _self.addressLine : addressLine // ignore: cast_nullable_to_non_nullable
as String,city: null == city ? _self.city : city // ignore: cast_nullable_to_non_nullable
as String,district: freezed == district ? _self.district : district // ignore: cast_nullable_to_non_nullable
as String?,latitude: null == latitude ? _self.latitude : latitude // ignore: cast_nullable_to_non_nullable
as double,longitude: null == longitude ? _self.longitude : longitude // ignore: cast_nullable_to_non_nullable
as double,phone: freezed == phone ? _self.phone : phone // ignore: cast_nullable_to_non_nullable
as String?,timezone: null == timezone ? _self.timezone : timezone // ignore: cast_nullable_to_non_nullable
as String,openingHours: null == openingHours ? _self._openingHours : openingHours // ignore: cast_nullable_to_non_nullable
as List<OpeningHours>,isLunchAvailable: null == isLunchAvailable ? _self.isLunchAvailable : isLunchAvailable // ignore: cast_nullable_to_non_nullable
as bool,lunchStartTime: null == lunchStartTime ? _self.lunchStartTime : lunchStartTime // ignore: cast_nullable_to_non_nullable
as String,lunchEndTime: null == lunchEndTime ? _self.lunchEndTime : lunchEndTime // ignore: cast_nullable_to_non_nullable
as String,distanceMeters: freezed == distanceMeters ? _self.distanceMeters : distanceMeters // ignore: cast_nullable_to_non_nullable
as int?,
  ));
}


}


/// @nodoc
mixin _$RestaurantRef {

 String get id; String get name; String? get logoUrl; String? get description;
/// Create a copy of RestaurantRef
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$RestaurantRefCopyWith<RestaurantRef> get copyWith => _$RestaurantRefCopyWithImpl<RestaurantRef>(this as RestaurantRef, _$identity);

  /// Serializes this RestaurantRef to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as RestaurantRef;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is RestaurantRef&&(identical(other.id, _this.id) || other.id == _this.id)&&(identical(other.name, _this.name) || other.name == _this.name)&&(identical(other.logoUrl, _this.logoUrl) || other.logoUrl == _this.logoUrl)&&(identical(other.description, _this.description) || other.description == _this.description));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as RestaurantRef;
  return Object.hash(runtimeType,_this.id,_this.name,_this.logoUrl,_this.description);
}

@override
String toString() {
  final _this = this as RestaurantRef;
  return 'RestaurantRef(id: ${_this.id}, name: ${_this.name}, logoUrl: ${_this.logoUrl}, description: ${_this.description})';
}


}

/// @nodoc
abstract mixin class $RestaurantRefCopyWith<$Res>  {
  factory $RestaurantRefCopyWith(RestaurantRef value, $Res Function(RestaurantRef) _then) = _$RestaurantRefCopyWithImpl;
@useResult
$Res call({
 String id, String name, String? logoUrl, String? description
});




}
/// @nodoc
class _$RestaurantRefCopyWithImpl<$Res>
    implements $RestaurantRefCopyWith<$Res> {
  _$RestaurantRefCopyWithImpl(this._self, this._then);

  final RestaurantRef _self;
  final $Res Function(RestaurantRef) _then;

/// Create a copy of RestaurantRef
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? name = null,Object? logoUrl = freezed,Object? description = freezed,}) {
  return _then(RestaurantRef(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,name: null == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String,logoUrl: freezed == logoUrl ? _self.logoUrl : logoUrl // ignore: cast_nullable_to_non_nullable
as String?,description: freezed == description ? _self.description : description // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}

}


/// Adds pattern-matching-related methods to [RestaurantRef].
extension RestaurantRefPatterns on RestaurantRef {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _RestaurantRef value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _RestaurantRef() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _RestaurantRef value)  $default,){
final _that = this;
switch (_that) {
case _RestaurantRef():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _RestaurantRef value)?  $default,){
final _that = this;
switch (_that) {
case _RestaurantRef() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String id,  String name,  String? logoUrl,  String? description)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _RestaurantRef() when $default != null:
return $default(_that.id,_that.name,_that.logoUrl,_that.description);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String id,  String name,  String? logoUrl,  String? description)  $default,) {final _that = this;
switch (_that) {
case _RestaurantRef():
return $default(_that.id,_that.name,_that.logoUrl,_that.description);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String id,  String name,  String? logoUrl,  String? description)?  $default,) {final _that = this;
switch (_that) {
case _RestaurantRef() when $default != null:
return $default(_that.id,_that.name,_that.logoUrl,_that.description);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _RestaurantRef implements RestaurantRef {
  const _RestaurantRef({required this.id, required this.name, this.logoUrl, this.description});
  factory _RestaurantRef.fromJson(Map<String, dynamic> json) => _$RestaurantRefFromJson(json);

@override final  String id;
@override final  String name;
@override final  String? logoUrl;
@override final  String? description;

/// Create a copy of RestaurantRef
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$RestaurantRefCopyWith<_RestaurantRef> get copyWith => __$RestaurantRefCopyWithImpl<_RestaurantRef>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$RestaurantRefToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _RestaurantRef&&(identical(other.id, id) || other.id == id)&&(identical(other.name, name) || other.name == name)&&(identical(other.logoUrl, logoUrl) || other.logoUrl == logoUrl)&&(identical(other.description, description) || other.description == description));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,id,name,logoUrl,description);
}

@override
String toString() {
    return 'RestaurantRef(id: $id, name: $name, logoUrl: $logoUrl, description: $description)';
}


}

/// @nodoc
abstract mixin class _$RestaurantRefCopyWith<$Res> implements $RestaurantRefCopyWith<$Res> {
  factory _$RestaurantRefCopyWith(_RestaurantRef value, $Res Function(_RestaurantRef) _then) = __$RestaurantRefCopyWithImpl;
@override @useResult
$Res call({
 String id, String name, String? logoUrl, String? description
});




}
/// @nodoc
class __$RestaurantRefCopyWithImpl<$Res>
    implements _$RestaurantRefCopyWith<$Res> {
  __$RestaurantRefCopyWithImpl(this._self, this._then);

  final _RestaurantRef _self;
  final $Res Function(_RestaurantRef) _then;

/// Create a copy of RestaurantRef
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? name = null,Object? logoUrl = freezed,Object? description = freezed,}) {
  return _then(_RestaurantRef(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,name: null == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String,logoUrl: freezed == logoUrl ? _self.logoUrl : logoUrl // ignore: cast_nullable_to_non_nullable
as String?,description: freezed == description ? _self.description : description // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}


}


/// @nodoc
mixin _$RestaurantDetail {

 String get id; String get name; String? get description; String? get logoUrl; String? get contactEmail; String? get contactPhone; String? get website; List<BranchSummary> get branches; CatalogContext get context;
/// Create a copy of RestaurantDetail
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$RestaurantDetailCopyWith<RestaurantDetail> get copyWith => _$RestaurantDetailCopyWithImpl<RestaurantDetail>(this as RestaurantDetail, _$identity);

  /// Serializes this RestaurantDetail to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as RestaurantDetail;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is RestaurantDetail&&(identical(other.id, _this.id) || other.id == _this.id)&&(identical(other.name, _this.name) || other.name == _this.name)&&(identical(other.description, _this.description) || other.description == _this.description)&&(identical(other.logoUrl, _this.logoUrl) || other.logoUrl == _this.logoUrl)&&(identical(other.contactEmail, _this.contactEmail) || other.contactEmail == _this.contactEmail)&&(identical(other.contactPhone, _this.contactPhone) || other.contactPhone == _this.contactPhone)&&(identical(other.website, _this.website) || other.website == _this.website)&&const DeepCollectionEquality().equals(other.branches, _this.branches)&&(identical(other.context, _this.context) || other.context == _this.context));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as RestaurantDetail;
  return Object.hash(runtimeType,_this.id,_this.name,_this.description,_this.logoUrl,_this.contactEmail,_this.contactPhone,_this.website,const DeepCollectionEquality().hash(_this.branches),_this.context);
}

@override
String toString() {
  final _this = this as RestaurantDetail;
  return 'RestaurantDetail(id: ${_this.id}, name: ${_this.name}, description: ${_this.description}, logoUrl: ${_this.logoUrl}, contactEmail: ${_this.contactEmail}, contactPhone: ${_this.contactPhone}, website: ${_this.website}, branches: ${_this.branches}, context: ${_this.context})';
}


}

/// @nodoc
abstract mixin class $RestaurantDetailCopyWith<$Res>  {
  factory $RestaurantDetailCopyWith(RestaurantDetail value, $Res Function(RestaurantDetail) _then) = _$RestaurantDetailCopyWithImpl;
@useResult
$Res call({
 String id, String name, String? description, String? logoUrl, String? contactEmail, String? contactPhone, String? website, List<BranchSummary> branches, CatalogContext context
});


$CatalogContextCopyWith<$Res> get context;

}
/// @nodoc
class _$RestaurantDetailCopyWithImpl<$Res>
    implements $RestaurantDetailCopyWith<$Res> {
  _$RestaurantDetailCopyWithImpl(this._self, this._then);

  final RestaurantDetail _self;
  final $Res Function(RestaurantDetail) _then;

/// Create a copy of RestaurantDetail
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? name = null,Object? description = freezed,Object? logoUrl = freezed,Object? contactEmail = freezed,Object? contactPhone = freezed,Object? website = freezed,Object? branches = null,Object? context = null,}) {
  return _then(RestaurantDetail(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,name: null == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String,description: freezed == description ? _self.description : description // ignore: cast_nullable_to_non_nullable
as String?,logoUrl: freezed == logoUrl ? _self.logoUrl : logoUrl // ignore: cast_nullable_to_non_nullable
as String?,contactEmail: freezed == contactEmail ? _self.contactEmail : contactEmail // ignore: cast_nullable_to_non_nullable
as String?,contactPhone: freezed == contactPhone ? _self.contactPhone : contactPhone // ignore: cast_nullable_to_non_nullable
as String?,website: freezed == website ? _self.website : website // ignore: cast_nullable_to_non_nullable
as String?,branches: null == branches ? _self.branches : branches // ignore: cast_nullable_to_non_nullable
as List<BranchSummary>,context: null == context ? _self.context : context // ignore: cast_nullable_to_non_nullable
as CatalogContext,
  ));
}
/// Create a copy of RestaurantDetail
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$CatalogContextCopyWith<$Res> get context {
  
  return $CatalogContextCopyWith<$Res>(_self.context, (value) {
    return _then(_self.copyWith(context: value));
  });
}
}


/// Adds pattern-matching-related methods to [RestaurantDetail].
extension RestaurantDetailPatterns on RestaurantDetail {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _RestaurantDetail value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _RestaurantDetail() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _RestaurantDetail value)  $default,){
final _that = this;
switch (_that) {
case _RestaurantDetail():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _RestaurantDetail value)?  $default,){
final _that = this;
switch (_that) {
case _RestaurantDetail() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String id,  String name,  String? description,  String? logoUrl,  String? contactEmail,  String? contactPhone,  String? website,  List<BranchSummary> branches,  CatalogContext context)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _RestaurantDetail() when $default != null:
return $default(_that.id,_that.name,_that.description,_that.logoUrl,_that.contactEmail,_that.contactPhone,_that.website,_that.branches,_that.context);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String id,  String name,  String? description,  String? logoUrl,  String? contactEmail,  String? contactPhone,  String? website,  List<BranchSummary> branches,  CatalogContext context)  $default,) {final _that = this;
switch (_that) {
case _RestaurantDetail():
return $default(_that.id,_that.name,_that.description,_that.logoUrl,_that.contactEmail,_that.contactPhone,_that.website,_that.branches,_that.context);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String id,  String name,  String? description,  String? logoUrl,  String? contactEmail,  String? contactPhone,  String? website,  List<BranchSummary> branches,  CatalogContext context)?  $default,) {final _that = this;
switch (_that) {
case _RestaurantDetail() when $default != null:
return $default(_that.id,_that.name,_that.description,_that.logoUrl,_that.contactEmail,_that.contactPhone,_that.website,_that.branches,_that.context);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _RestaurantDetail implements RestaurantDetail {
  const _RestaurantDetail({required this.id, required this.name, this.description, this.logoUrl, this.contactEmail, this.contactPhone, this.website,  List<BranchSummary> branches = const <BranchSummary>[], required this.context}): _branches = branches;
  factory _RestaurantDetail.fromJson(Map<String, dynamic> json) => _$RestaurantDetailFromJson(json);

@override final  String id;
@override final  String name;
@override final  String? description;
@override final  String? logoUrl;
@override final  String? contactEmail;
@override final  String? contactPhone;
@override final  String? website;
 final  List<BranchSummary> _branches;
@override@JsonKey() List<BranchSummary> get branches {
  if (_branches is EqualUnmodifiableListView) return _branches;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_branches);
}

@override final  CatalogContext context;

/// Create a copy of RestaurantDetail
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$RestaurantDetailCopyWith<_RestaurantDetail> get copyWith => __$RestaurantDetailCopyWithImpl<_RestaurantDetail>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$RestaurantDetailToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _RestaurantDetail&&(identical(other.id, id) || other.id == id)&&(identical(other.name, name) || other.name == name)&&(identical(other.description, description) || other.description == description)&&(identical(other.logoUrl, logoUrl) || other.logoUrl == logoUrl)&&(identical(other.contactEmail, contactEmail) || other.contactEmail == contactEmail)&&(identical(other.contactPhone, contactPhone) || other.contactPhone == contactPhone)&&(identical(other.website, website) || other.website == website)&&const DeepCollectionEquality().equals(other.branches, _branches)&&(identical(other.context, context) || other.context == context));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,id,name,description,logoUrl,contactEmail,contactPhone,website,const DeepCollectionEquality().hash(_branches),context);
}

@override
String toString() {
    return 'RestaurantDetail(id: $id, name: $name, description: $description, logoUrl: $logoUrl, contactEmail: $contactEmail, contactPhone: $contactPhone, website: $website, branches: $branches, context: $context)';
}


}

/// @nodoc
abstract mixin class _$RestaurantDetailCopyWith<$Res> implements $RestaurantDetailCopyWith<$Res> {
  factory _$RestaurantDetailCopyWith(_RestaurantDetail value, $Res Function(_RestaurantDetail) _then) = __$RestaurantDetailCopyWithImpl;
@override @useResult
$Res call({
 String id, String name, String? description, String? logoUrl, String? contactEmail, String? contactPhone, String? website, List<BranchSummary> branches, CatalogContext context
});


@override $CatalogContextCopyWith<$Res> get context;

}
/// @nodoc
class __$RestaurantDetailCopyWithImpl<$Res>
    implements _$RestaurantDetailCopyWith<$Res> {
  __$RestaurantDetailCopyWithImpl(this._self, this._then);

  final _RestaurantDetail _self;
  final $Res Function(_RestaurantDetail) _then;

/// Create a copy of RestaurantDetail
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? name = null,Object? description = freezed,Object? logoUrl = freezed,Object? contactEmail = freezed,Object? contactPhone = freezed,Object? website = freezed,Object? branches = null,Object? context = null,}) {
  return _then(_RestaurantDetail(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,name: null == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String,description: freezed == description ? _self.description : description // ignore: cast_nullable_to_non_nullable
as String?,logoUrl: freezed == logoUrl ? _self.logoUrl : logoUrl // ignore: cast_nullable_to_non_nullable
as String?,contactEmail: freezed == contactEmail ? _self.contactEmail : contactEmail // ignore: cast_nullable_to_non_nullable
as String?,contactPhone: freezed == contactPhone ? _self.contactPhone : contactPhone // ignore: cast_nullable_to_non_nullable
as String?,website: freezed == website ? _self.website : website // ignore: cast_nullable_to_non_nullable
as String?,branches: null == branches ? _self._branches : branches // ignore: cast_nullable_to_non_nullable
as List<BranchSummary>,context: null == context ? _self.context : context // ignore: cast_nullable_to_non_nullable
as CatalogContext,
  ));
}

/// Create a copy of RestaurantDetail
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$CatalogContextCopyWith<$Res> get context {
  
  return $CatalogContextCopyWith<$Res>(_self.context, (value) {
    return _then(_self.copyWith(context: value));
  });
}
}


/// @nodoc
mixin _$MenuItemView {

 String get id; String get name; String? get description; String? get imageUrl; int get displayOrder;
/// Create a copy of MenuItemView
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$MenuItemViewCopyWith<MenuItemView> get copyWith => _$MenuItemViewCopyWithImpl<MenuItemView>(this as MenuItemView, _$identity);

  /// Serializes this MenuItemView to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as MenuItemView;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is MenuItemView&&(identical(other.id, _this.id) || other.id == _this.id)&&(identical(other.name, _this.name) || other.name == _this.name)&&(identical(other.description, _this.description) || other.description == _this.description)&&(identical(other.imageUrl, _this.imageUrl) || other.imageUrl == _this.imageUrl)&&(identical(other.displayOrder, _this.displayOrder) || other.displayOrder == _this.displayOrder));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as MenuItemView;
  return Object.hash(runtimeType,_this.id,_this.name,_this.description,_this.imageUrl,_this.displayOrder);
}

@override
String toString() {
  final _this = this as MenuItemView;
  return 'MenuItemView(id: ${_this.id}, name: ${_this.name}, description: ${_this.description}, imageUrl: ${_this.imageUrl}, displayOrder: ${_this.displayOrder})';
}


}

/// @nodoc
abstract mixin class $MenuItemViewCopyWith<$Res>  {
  factory $MenuItemViewCopyWith(MenuItemView value, $Res Function(MenuItemView) _then) = _$MenuItemViewCopyWithImpl;
@useResult
$Res call({
 String id, String name, String? description, String? imageUrl, int displayOrder
});




}
/// @nodoc
class _$MenuItemViewCopyWithImpl<$Res>
    implements $MenuItemViewCopyWith<$Res> {
  _$MenuItemViewCopyWithImpl(this._self, this._then);

  final MenuItemView _self;
  final $Res Function(MenuItemView) _then;

/// Create a copy of MenuItemView
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? name = null,Object? description = freezed,Object? imageUrl = freezed,Object? displayOrder = null,}) {
  return _then(MenuItemView(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,name: null == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String,description: freezed == description ? _self.description : description // ignore: cast_nullable_to_non_nullable
as String?,imageUrl: freezed == imageUrl ? _self.imageUrl : imageUrl // ignore: cast_nullable_to_non_nullable
as String?,displayOrder: null == displayOrder ? _self.displayOrder : displayOrder // ignore: cast_nullable_to_non_nullable
as int,
  ));
}

}


/// Adds pattern-matching-related methods to [MenuItemView].
extension MenuItemViewPatterns on MenuItemView {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _MenuItemView value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _MenuItemView() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _MenuItemView value)  $default,){
final _that = this;
switch (_that) {
case _MenuItemView():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _MenuItemView value)?  $default,){
final _that = this;
switch (_that) {
case _MenuItemView() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String id,  String name,  String? description,  String? imageUrl,  int displayOrder)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _MenuItemView() when $default != null:
return $default(_that.id,_that.name,_that.description,_that.imageUrl,_that.displayOrder);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String id,  String name,  String? description,  String? imageUrl,  int displayOrder)  $default,) {final _that = this;
switch (_that) {
case _MenuItemView():
return $default(_that.id,_that.name,_that.description,_that.imageUrl,_that.displayOrder);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String id,  String name,  String? description,  String? imageUrl,  int displayOrder)?  $default,) {final _that = this;
switch (_that) {
case _MenuItemView() when $default != null:
return $default(_that.id,_that.name,_that.description,_that.imageUrl,_that.displayOrder);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _MenuItemView implements MenuItemView {
  const _MenuItemView({required this.id, required this.name, this.description, this.imageUrl, required this.displayOrder});
  factory _MenuItemView.fromJson(Map<String, dynamic> json) => _$MenuItemViewFromJson(json);

@override final  String id;
@override final  String name;
@override final  String? description;
@override final  String? imageUrl;
@override final  int displayOrder;

/// Create a copy of MenuItemView
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$MenuItemViewCopyWith<_MenuItemView> get copyWith => __$MenuItemViewCopyWithImpl<_MenuItemView>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$MenuItemViewToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _MenuItemView&&(identical(other.id, id) || other.id == id)&&(identical(other.name, name) || other.name == name)&&(identical(other.description, description) || other.description == description)&&(identical(other.imageUrl, imageUrl) || other.imageUrl == imageUrl)&&(identical(other.displayOrder, displayOrder) || other.displayOrder == displayOrder));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,id,name,description,imageUrl,displayOrder);
}

@override
String toString() {
    return 'MenuItemView(id: $id, name: $name, description: $description, imageUrl: $imageUrl, displayOrder: $displayOrder)';
}


}

/// @nodoc
abstract mixin class _$MenuItemViewCopyWith<$Res> implements $MenuItemViewCopyWith<$Res> {
  factory _$MenuItemViewCopyWith(_MenuItemView value, $Res Function(_MenuItemView) _then) = __$MenuItemViewCopyWithImpl;
@override @useResult
$Res call({
 String id, String name, String? description, String? imageUrl, int displayOrder
});




}
/// @nodoc
class __$MenuItemViewCopyWithImpl<$Res>
    implements _$MenuItemViewCopyWith<$Res> {
  __$MenuItemViewCopyWithImpl(this._self, this._then);

  final _MenuItemView _self;
  final $Res Function(_MenuItemView) _then;

/// Create a copy of MenuItemView
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? name = null,Object? description = freezed,Object? imageUrl = freezed,Object? displayOrder = null,}) {
  return _then(_MenuItemView(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,name: null == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String,description: freezed == description ? _self.description : description // ignore: cast_nullable_to_non_nullable
as String?,imageUrl: freezed == imageUrl ? _self.imageUrl : imageUrl // ignore: cast_nullable_to_non_nullable
as String?,displayOrder: null == displayOrder ? _self.displayOrder : displayOrder // ignore: cast_nullable_to_non_nullable
as int,
  ));
}


}


/// @nodoc
mixin _$MenuEligibility {

 bool get eligible; String? get reason; String? get planName;
/// Create a copy of MenuEligibility
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$MenuEligibilityCopyWith<MenuEligibility> get copyWith => _$MenuEligibilityCopyWithImpl<MenuEligibility>(this as MenuEligibility, _$identity);

  /// Serializes this MenuEligibility to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as MenuEligibility;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is MenuEligibility&&(identical(other.eligible, _this.eligible) || other.eligible == _this.eligible)&&(identical(other.reason, _this.reason) || other.reason == _this.reason)&&(identical(other.planName, _this.planName) || other.planName == _this.planName));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as MenuEligibility;
  return Object.hash(runtimeType,_this.eligible,_this.reason,_this.planName);
}

@override
String toString() {
  final _this = this as MenuEligibility;
  return 'MenuEligibility(eligible: ${_this.eligible}, reason: ${_this.reason}, planName: ${_this.planName})';
}


}

/// @nodoc
abstract mixin class $MenuEligibilityCopyWith<$Res>  {
  factory $MenuEligibilityCopyWith(MenuEligibility value, $Res Function(MenuEligibility) _then) = _$MenuEligibilityCopyWithImpl;
@useResult
$Res call({
 bool eligible, String? reason, String? planName
});




}
/// @nodoc
class _$MenuEligibilityCopyWithImpl<$Res>
    implements $MenuEligibilityCopyWith<$Res> {
  _$MenuEligibilityCopyWithImpl(this._self, this._then);

  final MenuEligibility _self;
  final $Res Function(MenuEligibility) _then;

/// Create a copy of MenuEligibility
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? eligible = null,Object? reason = freezed,Object? planName = freezed,}) {
  return _then(MenuEligibility(
eligible: null == eligible ? _self.eligible : eligible // ignore: cast_nullable_to_non_nullable
as bool,reason: freezed == reason ? _self.reason : reason // ignore: cast_nullable_to_non_nullable
as String?,planName: freezed == planName ? _self.planName : planName // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}

}


/// Adds pattern-matching-related methods to [MenuEligibility].
extension MenuEligibilityPatterns on MenuEligibility {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _MenuEligibility value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _MenuEligibility() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _MenuEligibility value)  $default,){
final _that = this;
switch (_that) {
case _MenuEligibility():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _MenuEligibility value)?  $default,){
final _that = this;
switch (_that) {
case _MenuEligibility() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( bool eligible,  String? reason,  String? planName)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _MenuEligibility() when $default != null:
return $default(_that.eligible,_that.reason,_that.planName);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( bool eligible,  String? reason,  String? planName)  $default,) {final _that = this;
switch (_that) {
case _MenuEligibility():
return $default(_that.eligible,_that.reason,_that.planName);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( bool eligible,  String? reason,  String? planName)?  $default,) {final _that = this;
switch (_that) {
case _MenuEligibility() when $default != null:
return $default(_that.eligible,_that.reason,_that.planName);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _MenuEligibility implements MenuEligibility {
  const _MenuEligibility({required this.eligible, this.reason, this.planName});
  factory _MenuEligibility.fromJson(Map<String, dynamic> json) => _$MenuEligibilityFromJson(json);

@override final  bool eligible;
@override final  String? reason;
@override final  String? planName;

/// Create a copy of MenuEligibility
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$MenuEligibilityCopyWith<_MenuEligibility> get copyWith => __$MenuEligibilityCopyWithImpl<_MenuEligibility>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$MenuEligibilityToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _MenuEligibility&&(identical(other.eligible, eligible) || other.eligible == eligible)&&(identical(other.reason, reason) || other.reason == reason)&&(identical(other.planName, planName) || other.planName == planName));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,eligible,reason,planName);
}

@override
String toString() {
    return 'MenuEligibility(eligible: $eligible, reason: $reason, planName: $planName)';
}


}

/// @nodoc
abstract mixin class _$MenuEligibilityCopyWith<$Res> implements $MenuEligibilityCopyWith<$Res> {
  factory _$MenuEligibilityCopyWith(_MenuEligibility value, $Res Function(_MenuEligibility) _then) = __$MenuEligibilityCopyWithImpl;
@override @useResult
$Res call({
 bool eligible, String? reason, String? planName
});




}
/// @nodoc
class __$MenuEligibilityCopyWithImpl<$Res>
    implements _$MenuEligibilityCopyWith<$Res> {
  __$MenuEligibilityCopyWithImpl(this._self, this._then);

  final _MenuEligibility _self;
  final $Res Function(_MenuEligibility) _then;

/// Create a copy of MenuEligibility
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? eligible = null,Object? reason = freezed,Object? planName = freezed,}) {
  return _then(_MenuEligibility(
eligible: null == eligible ? _self.eligible : eligible // ignore: cast_nullable_to_non_nullable
as bool,reason: freezed == reason ? _self.reason : reason // ignore: cast_nullable_to_non_nullable
as String?,planName: freezed == planName ? _self.planName : planName // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}


}


/// @nodoc
mixin _$MenuAvailability {

 bool get availableNow; List<String> get reasons; String get branchLocalTime; String get branchLocalDate;
/// Create a copy of MenuAvailability
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$MenuAvailabilityCopyWith<MenuAvailability> get copyWith => _$MenuAvailabilityCopyWithImpl<MenuAvailability>(this as MenuAvailability, _$identity);

  /// Serializes this MenuAvailability to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as MenuAvailability;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is MenuAvailability&&(identical(other.availableNow, _this.availableNow) || other.availableNow == _this.availableNow)&&const DeepCollectionEquality().equals(other.reasons, _this.reasons)&&(identical(other.branchLocalTime, _this.branchLocalTime) || other.branchLocalTime == _this.branchLocalTime)&&(identical(other.branchLocalDate, _this.branchLocalDate) || other.branchLocalDate == _this.branchLocalDate));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as MenuAvailability;
  return Object.hash(runtimeType,_this.availableNow,const DeepCollectionEquality().hash(_this.reasons),_this.branchLocalTime,_this.branchLocalDate);
}

@override
String toString() {
  final _this = this as MenuAvailability;
  return 'MenuAvailability(availableNow: ${_this.availableNow}, reasons: ${_this.reasons}, branchLocalTime: ${_this.branchLocalTime}, branchLocalDate: ${_this.branchLocalDate})';
}


}

/// @nodoc
abstract mixin class $MenuAvailabilityCopyWith<$Res>  {
  factory $MenuAvailabilityCopyWith(MenuAvailability value, $Res Function(MenuAvailability) _then) = _$MenuAvailabilityCopyWithImpl;
@useResult
$Res call({
 bool availableNow, List<String> reasons, String branchLocalTime, String branchLocalDate
});




}
/// @nodoc
class _$MenuAvailabilityCopyWithImpl<$Res>
    implements $MenuAvailabilityCopyWith<$Res> {
  _$MenuAvailabilityCopyWithImpl(this._self, this._then);

  final MenuAvailability _self;
  final $Res Function(MenuAvailability) _then;

/// Create a copy of MenuAvailability
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? availableNow = null,Object? reasons = null,Object? branchLocalTime = null,Object? branchLocalDate = null,}) {
  return _then(MenuAvailability(
availableNow: null == availableNow ? _self.availableNow : availableNow // ignore: cast_nullable_to_non_nullable
as bool,reasons: null == reasons ? _self.reasons : reasons // ignore: cast_nullable_to_non_nullable
as List<String>,branchLocalTime: null == branchLocalTime ? _self.branchLocalTime : branchLocalTime // ignore: cast_nullable_to_non_nullable
as String,branchLocalDate: null == branchLocalDate ? _self.branchLocalDate : branchLocalDate // ignore: cast_nullable_to_non_nullable
as String,
  ));
}

}


/// Adds pattern-matching-related methods to [MenuAvailability].
extension MenuAvailabilityPatterns on MenuAvailability {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _MenuAvailability value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _MenuAvailability() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _MenuAvailability value)  $default,){
final _that = this;
switch (_that) {
case _MenuAvailability():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _MenuAvailability value)?  $default,){
final _that = this;
switch (_that) {
case _MenuAvailability() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( bool availableNow,  List<String> reasons,  String branchLocalTime,  String branchLocalDate)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _MenuAvailability() when $default != null:
return $default(_that.availableNow,_that.reasons,_that.branchLocalTime,_that.branchLocalDate);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( bool availableNow,  List<String> reasons,  String branchLocalTime,  String branchLocalDate)  $default,) {final _that = this;
switch (_that) {
case _MenuAvailability():
return $default(_that.availableNow,_that.reasons,_that.branchLocalTime,_that.branchLocalDate);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( bool availableNow,  List<String> reasons,  String branchLocalTime,  String branchLocalDate)?  $default,) {final _that = this;
switch (_that) {
case _MenuAvailability() when $default != null:
return $default(_that.availableNow,_that.reasons,_that.branchLocalTime,_that.branchLocalDate);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _MenuAvailability implements MenuAvailability {
  const _MenuAvailability({required this.availableNow,  List<String> reasons = const <String>[], required this.branchLocalTime, required this.branchLocalDate}): _reasons = reasons;
  factory _MenuAvailability.fromJson(Map<String, dynamic> json) => _$MenuAvailabilityFromJson(json);

@override final  bool availableNow;
 final  List<String> _reasons;
@override@JsonKey() List<String> get reasons {
  if (_reasons is EqualUnmodifiableListView) return _reasons;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_reasons);
}

@override final  String branchLocalTime;
@override final  String branchLocalDate;

/// Create a copy of MenuAvailability
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$MenuAvailabilityCopyWith<_MenuAvailability> get copyWith => __$MenuAvailabilityCopyWithImpl<_MenuAvailability>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$MenuAvailabilityToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _MenuAvailability&&(identical(other.availableNow, availableNow) || other.availableNow == availableNow)&&const DeepCollectionEquality().equals(other.reasons, _reasons)&&(identical(other.branchLocalTime, branchLocalTime) || other.branchLocalTime == branchLocalTime)&&(identical(other.branchLocalDate, branchLocalDate) || other.branchLocalDate == branchLocalDate));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,availableNow,const DeepCollectionEquality().hash(_reasons),branchLocalTime,branchLocalDate);
}

@override
String toString() {
    return 'MenuAvailability(availableNow: $availableNow, reasons: $reasons, branchLocalTime: $branchLocalTime, branchLocalDate: $branchLocalDate)';
}


}

/// @nodoc
abstract mixin class _$MenuAvailabilityCopyWith<$Res> implements $MenuAvailabilityCopyWith<$Res> {
  factory _$MenuAvailabilityCopyWith(_MenuAvailability value, $Res Function(_MenuAvailability) _then) = __$MenuAvailabilityCopyWithImpl;
@override @useResult
$Res call({
 bool availableNow, List<String> reasons, String branchLocalTime, String branchLocalDate
});




}
/// @nodoc
class __$MenuAvailabilityCopyWithImpl<$Res>
    implements _$MenuAvailabilityCopyWith<$Res> {
  __$MenuAvailabilityCopyWithImpl(this._self, this._then);

  final _MenuAvailability _self;
  final $Res Function(_MenuAvailability) _then;

/// Create a copy of MenuAvailability
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? availableNow = null,Object? reasons = null,Object? branchLocalTime = null,Object? branchLocalDate = null,}) {
  return _then(_MenuAvailability(
availableNow: null == availableNow ? _self.availableNow : availableNow // ignore: cast_nullable_to_non_nullable
as bool,reasons: null == reasons ? _self._reasons : reasons // ignore: cast_nullable_to_non_nullable
as List<String>,branchLocalTime: null == branchLocalTime ? _self.branchLocalTime : branchLocalTime // ignore: cast_nullable_to_non_nullable
as String,branchLocalDate: null == branchLocalDate ? _self.branchLocalDate : branchLocalDate // ignore: cast_nullable_to_non_nullable
as String,
  ));
}


}


/// @nodoc
mixin _$MenuView {

 String get id; String get branchId; String get name; String? get description; String? get imageUrl; String get regularPrice; String get currency; List<int> get availableDays; String get startTime; String get endTime; DateTime? get validFrom; DateTime? get validUntil; List<MenuItemView> get items; MenuEligibility get eligibility; MenuAvailability get availability; BranchRef? get branch; RestaurantRef? get restaurant;
/// Create a copy of MenuView
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$MenuViewCopyWith<MenuView> get copyWith => _$MenuViewCopyWithImpl<MenuView>(this as MenuView, _$identity);

  /// Serializes this MenuView to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as MenuView;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is MenuView&&(identical(other.id, _this.id) || other.id == _this.id)&&(identical(other.branchId, _this.branchId) || other.branchId == _this.branchId)&&(identical(other.name, _this.name) || other.name == _this.name)&&(identical(other.description, _this.description) || other.description == _this.description)&&(identical(other.imageUrl, _this.imageUrl) || other.imageUrl == _this.imageUrl)&&(identical(other.regularPrice, _this.regularPrice) || other.regularPrice == _this.regularPrice)&&(identical(other.currency, _this.currency) || other.currency == _this.currency)&&const DeepCollectionEquality().equals(other.availableDays, _this.availableDays)&&(identical(other.startTime, _this.startTime) || other.startTime == _this.startTime)&&(identical(other.endTime, _this.endTime) || other.endTime == _this.endTime)&&(identical(other.validFrom, _this.validFrom) || other.validFrom == _this.validFrom)&&(identical(other.validUntil, _this.validUntil) || other.validUntil == _this.validUntil)&&const DeepCollectionEquality().equals(other.items, _this.items)&&(identical(other.eligibility, _this.eligibility) || other.eligibility == _this.eligibility)&&(identical(other.availability, _this.availability) || other.availability == _this.availability)&&(identical(other.branch, _this.branch) || other.branch == _this.branch)&&(identical(other.restaurant, _this.restaurant) || other.restaurant == _this.restaurant));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as MenuView;
  return Object.hash(runtimeType,_this.id,_this.branchId,_this.name,_this.description,_this.imageUrl,_this.regularPrice,_this.currency,const DeepCollectionEquality().hash(_this.availableDays),_this.startTime,_this.endTime,_this.validFrom,_this.validUntil,const DeepCollectionEquality().hash(_this.items),_this.eligibility,_this.availability,_this.branch,_this.restaurant);
}

@override
String toString() {
  final _this = this as MenuView;
  return 'MenuView(id: ${_this.id}, branchId: ${_this.branchId}, name: ${_this.name}, description: ${_this.description}, imageUrl: ${_this.imageUrl}, regularPrice: ${_this.regularPrice}, currency: ${_this.currency}, availableDays: ${_this.availableDays}, startTime: ${_this.startTime}, endTime: ${_this.endTime}, validFrom: ${_this.validFrom}, validUntil: ${_this.validUntil}, items: ${_this.items}, eligibility: ${_this.eligibility}, availability: ${_this.availability}, branch: ${_this.branch}, restaurant: ${_this.restaurant})';
}


}

/// @nodoc
abstract mixin class $MenuViewCopyWith<$Res>  {
  factory $MenuViewCopyWith(MenuView value, $Res Function(MenuView) _then) = _$MenuViewCopyWithImpl;
@useResult
$Res call({
 String id, String branchId, String name, String? description, String? imageUrl, String regularPrice, String currency, List<int> availableDays, String startTime, String endTime, DateTime? validFrom, DateTime? validUntil, List<MenuItemView> items, MenuEligibility eligibility, MenuAvailability availability, BranchRef? branch, RestaurantRef? restaurant
});


$MenuEligibilityCopyWith<$Res> get eligibility;$MenuAvailabilityCopyWith<$Res> get availability;$BranchRefCopyWith<$Res>? get branch;$RestaurantRefCopyWith<$Res>? get restaurant;

}
/// @nodoc
class _$MenuViewCopyWithImpl<$Res>
    implements $MenuViewCopyWith<$Res> {
  _$MenuViewCopyWithImpl(this._self, this._then);

  final MenuView _self;
  final $Res Function(MenuView) _then;

/// Create a copy of MenuView
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? branchId = null,Object? name = null,Object? description = freezed,Object? imageUrl = freezed,Object? regularPrice = null,Object? currency = null,Object? availableDays = null,Object? startTime = null,Object? endTime = null,Object? validFrom = freezed,Object? validUntil = freezed,Object? items = null,Object? eligibility = null,Object? availability = null,Object? branch = freezed,Object? restaurant = freezed,}) {
  return _then(MenuView(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,branchId: null == branchId ? _self.branchId : branchId // ignore: cast_nullable_to_non_nullable
as String,name: null == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String,description: freezed == description ? _self.description : description // ignore: cast_nullable_to_non_nullable
as String?,imageUrl: freezed == imageUrl ? _self.imageUrl : imageUrl // ignore: cast_nullable_to_non_nullable
as String?,regularPrice: null == regularPrice ? _self.regularPrice : regularPrice // ignore: cast_nullable_to_non_nullable
as String,currency: null == currency ? _self.currency : currency // ignore: cast_nullable_to_non_nullable
as String,availableDays: null == availableDays ? _self.availableDays : availableDays // ignore: cast_nullable_to_non_nullable
as List<int>,startTime: null == startTime ? _self.startTime : startTime // ignore: cast_nullable_to_non_nullable
as String,endTime: null == endTime ? _self.endTime : endTime // ignore: cast_nullable_to_non_nullable
as String,validFrom: freezed == validFrom ? _self.validFrom : validFrom // ignore: cast_nullable_to_non_nullable
as DateTime?,validUntil: freezed == validUntil ? _self.validUntil : validUntil // ignore: cast_nullable_to_non_nullable
as DateTime?,items: null == items ? _self.items : items // ignore: cast_nullable_to_non_nullable
as List<MenuItemView>,eligibility: null == eligibility ? _self.eligibility : eligibility // ignore: cast_nullable_to_non_nullable
as MenuEligibility,availability: null == availability ? _self.availability : availability // ignore: cast_nullable_to_non_nullable
as MenuAvailability,branch: freezed == branch ? _self.branch : branch // ignore: cast_nullable_to_non_nullable
as BranchRef?,restaurant: freezed == restaurant ? _self.restaurant : restaurant // ignore: cast_nullable_to_non_nullable
as RestaurantRef?,
  ));
}
/// Create a copy of MenuView
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$MenuEligibilityCopyWith<$Res> get eligibility {
  
  return $MenuEligibilityCopyWith<$Res>(_self.eligibility, (value) {
    return _then(_self.copyWith(eligibility: value));
  });
}/// Create a copy of MenuView
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$MenuAvailabilityCopyWith<$Res> get availability {
  
  return $MenuAvailabilityCopyWith<$Res>(_self.availability, (value) {
    return _then(_self.copyWith(availability: value));
  });
}/// Create a copy of MenuView
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$BranchRefCopyWith<$Res>? get branch {
    if (_self.branch == null) {
    return null;
  }

  return $BranchRefCopyWith<$Res>(_self.branch!, (value) {
    return _then(_self.copyWith(branch: value));
  });
}/// Create a copy of MenuView
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$RestaurantRefCopyWith<$Res>? get restaurant {
    if (_self.restaurant == null) {
    return null;
  }

  return $RestaurantRefCopyWith<$Res>(_self.restaurant!, (value) {
    return _then(_self.copyWith(restaurant: value));
  });
}
}


/// Adds pattern-matching-related methods to [MenuView].
extension MenuViewPatterns on MenuView {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _MenuView value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _MenuView() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _MenuView value)  $default,){
final _that = this;
switch (_that) {
case _MenuView():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _MenuView value)?  $default,){
final _that = this;
switch (_that) {
case _MenuView() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String id,  String branchId,  String name,  String? description,  String? imageUrl,  String regularPrice,  String currency,  List<int> availableDays,  String startTime,  String endTime,  DateTime? validFrom,  DateTime? validUntil,  List<MenuItemView> items,  MenuEligibility eligibility,  MenuAvailability availability,  BranchRef? branch,  RestaurantRef? restaurant)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _MenuView() when $default != null:
return $default(_that.id,_that.branchId,_that.name,_that.description,_that.imageUrl,_that.regularPrice,_that.currency,_that.availableDays,_that.startTime,_that.endTime,_that.validFrom,_that.validUntil,_that.items,_that.eligibility,_that.availability,_that.branch,_that.restaurant);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String id,  String branchId,  String name,  String? description,  String? imageUrl,  String regularPrice,  String currency,  List<int> availableDays,  String startTime,  String endTime,  DateTime? validFrom,  DateTime? validUntil,  List<MenuItemView> items,  MenuEligibility eligibility,  MenuAvailability availability,  BranchRef? branch,  RestaurantRef? restaurant)  $default,) {final _that = this;
switch (_that) {
case _MenuView():
return $default(_that.id,_that.branchId,_that.name,_that.description,_that.imageUrl,_that.regularPrice,_that.currency,_that.availableDays,_that.startTime,_that.endTime,_that.validFrom,_that.validUntil,_that.items,_that.eligibility,_that.availability,_that.branch,_that.restaurant);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String id,  String branchId,  String name,  String? description,  String? imageUrl,  String regularPrice,  String currency,  List<int> availableDays,  String startTime,  String endTime,  DateTime? validFrom,  DateTime? validUntil,  List<MenuItemView> items,  MenuEligibility eligibility,  MenuAvailability availability,  BranchRef? branch,  RestaurantRef? restaurant)?  $default,) {final _that = this;
switch (_that) {
case _MenuView() when $default != null:
return $default(_that.id,_that.branchId,_that.name,_that.description,_that.imageUrl,_that.regularPrice,_that.currency,_that.availableDays,_that.startTime,_that.endTime,_that.validFrom,_that.validUntil,_that.items,_that.eligibility,_that.availability,_that.branch,_that.restaurant);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _MenuView extends MenuView {
  const _MenuView({required this.id, required this.branchId, required this.name, this.description, this.imageUrl, required this.regularPrice, required this.currency,  List<int> availableDays = const <int>[], required this.startTime, required this.endTime, this.validFrom, this.validUntil,  List<MenuItemView> items = const <MenuItemView>[], required this.eligibility, required this.availability, this.branch, this.restaurant}): _availableDays = availableDays,_items = items,super._();
  factory _MenuView.fromJson(Map<String, dynamic> json) => _$MenuViewFromJson(json);

@override final  String id;
@override final  String branchId;
@override final  String name;
@override final  String? description;
@override final  String? imageUrl;
@override final  String regularPrice;
@override final  String currency;
 final  List<int> _availableDays;
@override@JsonKey() List<int> get availableDays {
  if (_availableDays is EqualUnmodifiableListView) return _availableDays;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_availableDays);
}

@override final  String startTime;
@override final  String endTime;
@override final  DateTime? validFrom;
@override final  DateTime? validUntil;
 final  List<MenuItemView> _items;
@override@JsonKey() List<MenuItemView> get items {
  if (_items is EqualUnmodifiableListView) return _items;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_items);
}

@override final  MenuEligibility eligibility;
@override final  MenuAvailability availability;
@override final  BranchRef? branch;
@override final  RestaurantRef? restaurant;

/// Create a copy of MenuView
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$MenuViewCopyWith<_MenuView> get copyWith => __$MenuViewCopyWithImpl<_MenuView>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$MenuViewToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _MenuView&&(identical(other.id, id) || other.id == id)&&(identical(other.branchId, branchId) || other.branchId == branchId)&&(identical(other.name, name) || other.name == name)&&(identical(other.description, description) || other.description == description)&&(identical(other.imageUrl, imageUrl) || other.imageUrl == imageUrl)&&(identical(other.regularPrice, regularPrice) || other.regularPrice == regularPrice)&&(identical(other.currency, currency) || other.currency == currency)&&const DeepCollectionEquality().equals(other.availableDays, _availableDays)&&(identical(other.startTime, startTime) || other.startTime == startTime)&&(identical(other.endTime, endTime) || other.endTime == endTime)&&(identical(other.validFrom, validFrom) || other.validFrom == validFrom)&&(identical(other.validUntil, validUntil) || other.validUntil == validUntil)&&const DeepCollectionEquality().equals(other.items, _items)&&(identical(other.eligibility, eligibility) || other.eligibility == eligibility)&&(identical(other.availability, availability) || other.availability == availability)&&(identical(other.branch, branch) || other.branch == branch)&&(identical(other.restaurant, restaurant) || other.restaurant == restaurant));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,id,branchId,name,description,imageUrl,regularPrice,currency,const DeepCollectionEquality().hash(_availableDays),startTime,endTime,validFrom,validUntil,const DeepCollectionEquality().hash(_items),eligibility,availability,branch,restaurant);
}

@override
String toString() {
    return 'MenuView(id: $id, branchId: $branchId, name: $name, description: $description, imageUrl: $imageUrl, regularPrice: $regularPrice, currency: $currency, availableDays: $availableDays, startTime: $startTime, endTime: $endTime, validFrom: $validFrom, validUntil: $validUntil, items: $items, eligibility: $eligibility, availability: $availability, branch: $branch, restaurant: $restaurant)';
}


}

/// @nodoc
abstract mixin class _$MenuViewCopyWith<$Res> implements $MenuViewCopyWith<$Res> {
  factory _$MenuViewCopyWith(_MenuView value, $Res Function(_MenuView) _then) = __$MenuViewCopyWithImpl;
@override @useResult
$Res call({
 String id, String branchId, String name, String? description, String? imageUrl, String regularPrice, String currency, List<int> availableDays, String startTime, String endTime, DateTime? validFrom, DateTime? validUntil, List<MenuItemView> items, MenuEligibility eligibility, MenuAvailability availability, BranchRef? branch, RestaurantRef? restaurant
});


@override $MenuEligibilityCopyWith<$Res> get eligibility;@override $MenuAvailabilityCopyWith<$Res> get availability;@override $BranchRefCopyWith<$Res>? get branch;@override $RestaurantRefCopyWith<$Res>? get restaurant;

}
/// @nodoc
class __$MenuViewCopyWithImpl<$Res>
    implements _$MenuViewCopyWith<$Res> {
  __$MenuViewCopyWithImpl(this._self, this._then);

  final _MenuView _self;
  final $Res Function(_MenuView) _then;

/// Create a copy of MenuView
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? branchId = null,Object? name = null,Object? description = freezed,Object? imageUrl = freezed,Object? regularPrice = null,Object? currency = null,Object? availableDays = null,Object? startTime = null,Object? endTime = null,Object? validFrom = freezed,Object? validUntil = freezed,Object? items = null,Object? eligibility = null,Object? availability = null,Object? branch = freezed,Object? restaurant = freezed,}) {
  return _then(_MenuView(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,branchId: null == branchId ? _self.branchId : branchId // ignore: cast_nullable_to_non_nullable
as String,name: null == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String,description: freezed == description ? _self.description : description // ignore: cast_nullable_to_non_nullable
as String?,imageUrl: freezed == imageUrl ? _self.imageUrl : imageUrl // ignore: cast_nullable_to_non_nullable
as String?,regularPrice: null == regularPrice ? _self.regularPrice : regularPrice // ignore: cast_nullable_to_non_nullable
as String,currency: null == currency ? _self.currency : currency // ignore: cast_nullable_to_non_nullable
as String,availableDays: null == availableDays ? _self._availableDays : availableDays // ignore: cast_nullable_to_non_nullable
as List<int>,startTime: null == startTime ? _self.startTime : startTime // ignore: cast_nullable_to_non_nullable
as String,endTime: null == endTime ? _self.endTime : endTime // ignore: cast_nullable_to_non_nullable
as String,validFrom: freezed == validFrom ? _self.validFrom : validFrom // ignore: cast_nullable_to_non_nullable
as DateTime?,validUntil: freezed == validUntil ? _self.validUntil : validUntil // ignore: cast_nullable_to_non_nullable
as DateTime?,items: null == items ? _self._items : items // ignore: cast_nullable_to_non_nullable
as List<MenuItemView>,eligibility: null == eligibility ? _self.eligibility : eligibility // ignore: cast_nullable_to_non_nullable
as MenuEligibility,availability: null == availability ? _self.availability : availability // ignore: cast_nullable_to_non_nullable
as MenuAvailability,branch: freezed == branch ? _self.branch : branch // ignore: cast_nullable_to_non_nullable
as BranchRef?,restaurant: freezed == restaurant ? _self.restaurant : restaurant // ignore: cast_nullable_to_non_nullable
as RestaurantRef?,
  ));
}

/// Create a copy of MenuView
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$MenuEligibilityCopyWith<$Res> get eligibility {
  
  return $MenuEligibilityCopyWith<$Res>(_self.eligibility, (value) {
    return _then(_self.copyWith(eligibility: value));
  });
}/// Create a copy of MenuView
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$MenuAvailabilityCopyWith<$Res> get availability {
  
  return $MenuAvailabilityCopyWith<$Res>(_self.availability, (value) {
    return _then(_self.copyWith(availability: value));
  });
}/// Create a copy of MenuView
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$BranchRefCopyWith<$Res>? get branch {
    if (_self.branch == null) {
    return null;
  }

  return $BranchRefCopyWith<$Res>(_self.branch!, (value) {
    return _then(_self.copyWith(branch: value));
  });
}/// Create a copy of MenuView
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$RestaurantRefCopyWith<$Res>? get restaurant {
    if (_self.restaurant == null) {
    return null;
  }

  return $RestaurantRefCopyWith<$Res>(_self.restaurant!, (value) {
    return _then(_self.copyWith(restaurant: value));
  });
}
}


/// @nodoc
mixin _$BranchRef {

 String get id; String get name; String? get addressLine; String? get city;
/// Create a copy of BranchRef
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$BranchRefCopyWith<BranchRef> get copyWith => _$BranchRefCopyWithImpl<BranchRef>(this as BranchRef, _$identity);

  /// Serializes this BranchRef to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as BranchRef;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is BranchRef&&(identical(other.id, _this.id) || other.id == _this.id)&&(identical(other.name, _this.name) || other.name == _this.name)&&(identical(other.addressLine, _this.addressLine) || other.addressLine == _this.addressLine)&&(identical(other.city, _this.city) || other.city == _this.city));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as BranchRef;
  return Object.hash(runtimeType,_this.id,_this.name,_this.addressLine,_this.city);
}

@override
String toString() {
  final _this = this as BranchRef;
  return 'BranchRef(id: ${_this.id}, name: ${_this.name}, addressLine: ${_this.addressLine}, city: ${_this.city})';
}


}

/// @nodoc
abstract mixin class $BranchRefCopyWith<$Res>  {
  factory $BranchRefCopyWith(BranchRef value, $Res Function(BranchRef) _then) = _$BranchRefCopyWithImpl;
@useResult
$Res call({
 String id, String name, String? addressLine, String? city
});




}
/// @nodoc
class _$BranchRefCopyWithImpl<$Res>
    implements $BranchRefCopyWith<$Res> {
  _$BranchRefCopyWithImpl(this._self, this._then);

  final BranchRef _self;
  final $Res Function(BranchRef) _then;

/// Create a copy of BranchRef
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? name = null,Object? addressLine = freezed,Object? city = freezed,}) {
  return _then(BranchRef(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,name: null == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String,addressLine: freezed == addressLine ? _self.addressLine : addressLine // ignore: cast_nullable_to_non_nullable
as String?,city: freezed == city ? _self.city : city // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}

}


/// Adds pattern-matching-related methods to [BranchRef].
extension BranchRefPatterns on BranchRef {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _BranchRef value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _BranchRef() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _BranchRef value)  $default,){
final _that = this;
switch (_that) {
case _BranchRef():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _BranchRef value)?  $default,){
final _that = this;
switch (_that) {
case _BranchRef() when $default != null:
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
case _BranchRef() when $default != null:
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
case _BranchRef():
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
case _BranchRef() when $default != null:
return $default(_that.id,_that.name,_that.addressLine,_that.city);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _BranchRef implements BranchRef {
  const _BranchRef({required this.id, required this.name, this.addressLine, this.city});
  factory _BranchRef.fromJson(Map<String, dynamic> json) => _$BranchRefFromJson(json);

@override final  String id;
@override final  String name;
@override final  String? addressLine;
@override final  String? city;

/// Create a copy of BranchRef
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$BranchRefCopyWith<_BranchRef> get copyWith => __$BranchRefCopyWithImpl<_BranchRef>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$BranchRefToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _BranchRef&&(identical(other.id, id) || other.id == id)&&(identical(other.name, name) || other.name == name)&&(identical(other.addressLine, addressLine) || other.addressLine == addressLine)&&(identical(other.city, city) || other.city == city));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,id,name,addressLine,city);
}

@override
String toString() {
    return 'BranchRef(id: $id, name: $name, addressLine: $addressLine, city: $city)';
}


}

/// @nodoc
abstract mixin class _$BranchRefCopyWith<$Res> implements $BranchRefCopyWith<$Res> {
  factory _$BranchRefCopyWith(_BranchRef value, $Res Function(_BranchRef) _then) = __$BranchRefCopyWithImpl;
@override @useResult
$Res call({
 String id, String name, String? addressLine, String? city
});




}
/// @nodoc
class __$BranchRefCopyWithImpl<$Res>
    implements _$BranchRefCopyWith<$Res> {
  __$BranchRefCopyWithImpl(this._self, this._then);

  final _BranchRef _self;
  final $Res Function(_BranchRef) _then;

/// Create a copy of BranchRef
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? name = null,Object? addressLine = freezed,Object? city = freezed,}) {
  return _then(_BranchRef(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,name: null == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String,addressLine: freezed == addressLine ? _self.addressLine : addressLine // ignore: cast_nullable_to_non_nullable
as String?,city: freezed == city ? _self.city : city // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}


}


/// @nodoc
mixin _$BranchMenus {

 CatalogContext get context; List<MenuView> get items;
/// Create a copy of BranchMenus
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$BranchMenusCopyWith<BranchMenus> get copyWith => _$BranchMenusCopyWithImpl<BranchMenus>(this as BranchMenus, _$identity);

  /// Serializes this BranchMenus to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as BranchMenus;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is BranchMenus&&(identical(other.context, _this.context) || other.context == _this.context)&&const DeepCollectionEquality().equals(other.items, _this.items));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as BranchMenus;
  return Object.hash(runtimeType,_this.context,const DeepCollectionEquality().hash(_this.items));
}

@override
String toString() {
  final _this = this as BranchMenus;
  return 'BranchMenus(context: ${_this.context}, items: ${_this.items})';
}


}

/// @nodoc
abstract mixin class $BranchMenusCopyWith<$Res>  {
  factory $BranchMenusCopyWith(BranchMenus value, $Res Function(BranchMenus) _then) = _$BranchMenusCopyWithImpl;
@useResult
$Res call({
 CatalogContext context, List<MenuView> items
});


$CatalogContextCopyWith<$Res> get context;

}
/// @nodoc
class _$BranchMenusCopyWithImpl<$Res>
    implements $BranchMenusCopyWith<$Res> {
  _$BranchMenusCopyWithImpl(this._self, this._then);

  final BranchMenus _self;
  final $Res Function(BranchMenus) _then;

/// Create a copy of BranchMenus
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? context = null,Object? items = null,}) {
  return _then(BranchMenus(
context: null == context ? _self.context : context // ignore: cast_nullable_to_non_nullable
as CatalogContext,items: null == items ? _self.items : items // ignore: cast_nullable_to_non_nullable
as List<MenuView>,
  ));
}
/// Create a copy of BranchMenus
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$CatalogContextCopyWith<$Res> get context {
  
  return $CatalogContextCopyWith<$Res>(_self.context, (value) {
    return _then(_self.copyWith(context: value));
  });
}
}


/// Adds pattern-matching-related methods to [BranchMenus].
extension BranchMenusPatterns on BranchMenus {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _BranchMenus value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _BranchMenus() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _BranchMenus value)  $default,){
final _that = this;
switch (_that) {
case _BranchMenus():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _BranchMenus value)?  $default,){
final _that = this;
switch (_that) {
case _BranchMenus() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( CatalogContext context,  List<MenuView> items)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _BranchMenus() when $default != null:
return $default(_that.context,_that.items);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( CatalogContext context,  List<MenuView> items)  $default,) {final _that = this;
switch (_that) {
case _BranchMenus():
return $default(_that.context,_that.items);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( CatalogContext context,  List<MenuView> items)?  $default,) {final _that = this;
switch (_that) {
case _BranchMenus() when $default != null:
return $default(_that.context,_that.items);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _BranchMenus implements BranchMenus {
  const _BranchMenus({required this.context,  List<MenuView> items = const <MenuView>[]}): _items = items;
  factory _BranchMenus.fromJson(Map<String, dynamic> json) => _$BranchMenusFromJson(json);

@override final  CatalogContext context;
 final  List<MenuView> _items;
@override@JsonKey() List<MenuView> get items {
  if (_items is EqualUnmodifiableListView) return _items;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_items);
}


/// Create a copy of BranchMenus
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$BranchMenusCopyWith<_BranchMenus> get copyWith => __$BranchMenusCopyWithImpl<_BranchMenus>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$BranchMenusToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _BranchMenus&&(identical(other.context, context) || other.context == context)&&const DeepCollectionEquality().equals(other.items, _items));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,context,const DeepCollectionEquality().hash(_items));
}

@override
String toString() {
    return 'BranchMenus(context: $context, items: $items)';
}


}

/// @nodoc
abstract mixin class _$BranchMenusCopyWith<$Res> implements $BranchMenusCopyWith<$Res> {
  factory _$BranchMenusCopyWith(_BranchMenus value, $Res Function(_BranchMenus) _then) = __$BranchMenusCopyWithImpl;
@override @useResult
$Res call({
 CatalogContext context, List<MenuView> items
});


@override $CatalogContextCopyWith<$Res> get context;

}
/// @nodoc
class __$BranchMenusCopyWithImpl<$Res>
    implements _$BranchMenusCopyWith<$Res> {
  __$BranchMenusCopyWithImpl(this._self, this._then);

  final _BranchMenus _self;
  final $Res Function(_BranchMenus) _then;

/// Create a copy of BranchMenus
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? context = null,Object? items = null,}) {
  return _then(_BranchMenus(
context: null == context ? _self.context : context // ignore: cast_nullable_to_non_nullable
as CatalogContext,items: null == items ? _self._items : items // ignore: cast_nullable_to_non_nullable
as List<MenuView>,
  ));
}

/// Create a copy of BranchMenus
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$CatalogContextCopyWith<$Res> get context {
  
  return $CatalogContextCopyWith<$Res>(_self.context, (value) {
    return _then(_self.copyWith(context: value));
  });
}
}


/// @nodoc
mixin _$BranchDetail {

 String get id; String get restaurantId; String get name; String get addressLine; String get city; String? get district; double get latitude; double get longitude; String? get phone; String get timezone; List<OpeningHours> get openingHours; bool get isLunchAvailable; String get lunchStartTime; String get lunchEndTime; int? get distanceMeters; RestaurantRef get restaurant; CatalogContext get eligibility; List<MenuView> get menus;
/// Create a copy of BranchDetail
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$BranchDetailCopyWith<BranchDetail> get copyWith => _$BranchDetailCopyWithImpl<BranchDetail>(this as BranchDetail, _$identity);

  /// Serializes this BranchDetail to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as BranchDetail;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is BranchDetail&&(identical(other.id, _this.id) || other.id == _this.id)&&(identical(other.restaurantId, _this.restaurantId) || other.restaurantId == _this.restaurantId)&&(identical(other.name, _this.name) || other.name == _this.name)&&(identical(other.addressLine, _this.addressLine) || other.addressLine == _this.addressLine)&&(identical(other.city, _this.city) || other.city == _this.city)&&(identical(other.district, _this.district) || other.district == _this.district)&&(identical(other.latitude, _this.latitude) || other.latitude == _this.latitude)&&(identical(other.longitude, _this.longitude) || other.longitude == _this.longitude)&&(identical(other.phone, _this.phone) || other.phone == _this.phone)&&(identical(other.timezone, _this.timezone) || other.timezone == _this.timezone)&&const DeepCollectionEquality().equals(other.openingHours, _this.openingHours)&&(identical(other.isLunchAvailable, _this.isLunchAvailable) || other.isLunchAvailable == _this.isLunchAvailable)&&(identical(other.lunchStartTime, _this.lunchStartTime) || other.lunchStartTime == _this.lunchStartTime)&&(identical(other.lunchEndTime, _this.lunchEndTime) || other.lunchEndTime == _this.lunchEndTime)&&(identical(other.distanceMeters, _this.distanceMeters) || other.distanceMeters == _this.distanceMeters)&&(identical(other.restaurant, _this.restaurant) || other.restaurant == _this.restaurant)&&(identical(other.eligibility, _this.eligibility) || other.eligibility == _this.eligibility)&&const DeepCollectionEquality().equals(other.menus, _this.menus));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as BranchDetail;
  return Object.hash(runtimeType,_this.id,_this.restaurantId,_this.name,_this.addressLine,_this.city,_this.district,_this.latitude,_this.longitude,_this.phone,_this.timezone,const DeepCollectionEquality().hash(_this.openingHours),_this.isLunchAvailable,_this.lunchStartTime,_this.lunchEndTime,_this.distanceMeters,_this.restaurant,_this.eligibility,const DeepCollectionEquality().hash(_this.menus));
}

@override
String toString() {
  final _this = this as BranchDetail;
  return 'BranchDetail(id: ${_this.id}, restaurantId: ${_this.restaurantId}, name: ${_this.name}, addressLine: ${_this.addressLine}, city: ${_this.city}, district: ${_this.district}, latitude: ${_this.latitude}, longitude: ${_this.longitude}, phone: ${_this.phone}, timezone: ${_this.timezone}, openingHours: ${_this.openingHours}, isLunchAvailable: ${_this.isLunchAvailable}, lunchStartTime: ${_this.lunchStartTime}, lunchEndTime: ${_this.lunchEndTime}, distanceMeters: ${_this.distanceMeters}, restaurant: ${_this.restaurant}, eligibility: ${_this.eligibility}, menus: ${_this.menus})';
}


}

/// @nodoc
abstract mixin class $BranchDetailCopyWith<$Res>  {
  factory $BranchDetailCopyWith(BranchDetail value, $Res Function(BranchDetail) _then) = _$BranchDetailCopyWithImpl;
@useResult
$Res call({
 String id, String restaurantId, String name, String addressLine, String city, String? district, double latitude, double longitude, String? phone, String timezone, List<OpeningHours> openingHours, bool isLunchAvailable, String lunchStartTime, String lunchEndTime, int? distanceMeters, RestaurantRef restaurant, CatalogContext eligibility, List<MenuView> menus
});


$RestaurantRefCopyWith<$Res> get restaurant;$CatalogContextCopyWith<$Res> get eligibility;

}
/// @nodoc
class _$BranchDetailCopyWithImpl<$Res>
    implements $BranchDetailCopyWith<$Res> {
  _$BranchDetailCopyWithImpl(this._self, this._then);

  final BranchDetail _self;
  final $Res Function(BranchDetail) _then;

/// Create a copy of BranchDetail
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? restaurantId = null,Object? name = null,Object? addressLine = null,Object? city = null,Object? district = freezed,Object? latitude = null,Object? longitude = null,Object? phone = freezed,Object? timezone = null,Object? openingHours = null,Object? isLunchAvailable = null,Object? lunchStartTime = null,Object? lunchEndTime = null,Object? distanceMeters = freezed,Object? restaurant = null,Object? eligibility = null,Object? menus = null,}) {
  return _then(BranchDetail(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,restaurantId: null == restaurantId ? _self.restaurantId : restaurantId // ignore: cast_nullable_to_non_nullable
as String,name: null == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String,addressLine: null == addressLine ? _self.addressLine : addressLine // ignore: cast_nullable_to_non_nullable
as String,city: null == city ? _self.city : city // ignore: cast_nullable_to_non_nullable
as String,district: freezed == district ? _self.district : district // ignore: cast_nullable_to_non_nullable
as String?,latitude: null == latitude ? _self.latitude : latitude // ignore: cast_nullable_to_non_nullable
as double,longitude: null == longitude ? _self.longitude : longitude // ignore: cast_nullable_to_non_nullable
as double,phone: freezed == phone ? _self.phone : phone // ignore: cast_nullable_to_non_nullable
as String?,timezone: null == timezone ? _self.timezone : timezone // ignore: cast_nullable_to_non_nullable
as String,openingHours: null == openingHours ? _self.openingHours : openingHours // ignore: cast_nullable_to_non_nullable
as List<OpeningHours>,isLunchAvailable: null == isLunchAvailable ? _self.isLunchAvailable : isLunchAvailable // ignore: cast_nullable_to_non_nullable
as bool,lunchStartTime: null == lunchStartTime ? _self.lunchStartTime : lunchStartTime // ignore: cast_nullable_to_non_nullable
as String,lunchEndTime: null == lunchEndTime ? _self.lunchEndTime : lunchEndTime // ignore: cast_nullable_to_non_nullable
as String,distanceMeters: freezed == distanceMeters ? _self.distanceMeters : distanceMeters // ignore: cast_nullable_to_non_nullable
as int?,restaurant: null == restaurant ? _self.restaurant : restaurant // ignore: cast_nullable_to_non_nullable
as RestaurantRef,eligibility: null == eligibility ? _self.eligibility : eligibility // ignore: cast_nullable_to_non_nullable
as CatalogContext,menus: null == menus ? _self.menus : menus // ignore: cast_nullable_to_non_nullable
as List<MenuView>,
  ));
}
/// Create a copy of BranchDetail
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$RestaurantRefCopyWith<$Res> get restaurant {
  
  return $RestaurantRefCopyWith<$Res>(_self.restaurant, (value) {
    return _then(_self.copyWith(restaurant: value));
  });
}/// Create a copy of BranchDetail
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$CatalogContextCopyWith<$Res> get eligibility {
  
  return $CatalogContextCopyWith<$Res>(_self.eligibility, (value) {
    return _then(_self.copyWith(eligibility: value));
  });
}
}


/// Adds pattern-matching-related methods to [BranchDetail].
extension BranchDetailPatterns on BranchDetail {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _BranchDetail value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _BranchDetail() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _BranchDetail value)  $default,){
final _that = this;
switch (_that) {
case _BranchDetail():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _BranchDetail value)?  $default,){
final _that = this;
switch (_that) {
case _BranchDetail() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String id,  String restaurantId,  String name,  String addressLine,  String city,  String? district,  double latitude,  double longitude,  String? phone,  String timezone,  List<OpeningHours> openingHours,  bool isLunchAvailable,  String lunchStartTime,  String lunchEndTime,  int? distanceMeters,  RestaurantRef restaurant,  CatalogContext eligibility,  List<MenuView> menus)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _BranchDetail() when $default != null:
return $default(_that.id,_that.restaurantId,_that.name,_that.addressLine,_that.city,_that.district,_that.latitude,_that.longitude,_that.phone,_that.timezone,_that.openingHours,_that.isLunchAvailable,_that.lunchStartTime,_that.lunchEndTime,_that.distanceMeters,_that.restaurant,_that.eligibility,_that.menus);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String id,  String restaurantId,  String name,  String addressLine,  String city,  String? district,  double latitude,  double longitude,  String? phone,  String timezone,  List<OpeningHours> openingHours,  bool isLunchAvailable,  String lunchStartTime,  String lunchEndTime,  int? distanceMeters,  RestaurantRef restaurant,  CatalogContext eligibility,  List<MenuView> menus)  $default,) {final _that = this;
switch (_that) {
case _BranchDetail():
return $default(_that.id,_that.restaurantId,_that.name,_that.addressLine,_that.city,_that.district,_that.latitude,_that.longitude,_that.phone,_that.timezone,_that.openingHours,_that.isLunchAvailable,_that.lunchStartTime,_that.lunchEndTime,_that.distanceMeters,_that.restaurant,_that.eligibility,_that.menus);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String id,  String restaurantId,  String name,  String addressLine,  String city,  String? district,  double latitude,  double longitude,  String? phone,  String timezone,  List<OpeningHours> openingHours,  bool isLunchAvailable,  String lunchStartTime,  String lunchEndTime,  int? distanceMeters,  RestaurantRef restaurant,  CatalogContext eligibility,  List<MenuView> menus)?  $default,) {final _that = this;
switch (_that) {
case _BranchDetail() when $default != null:
return $default(_that.id,_that.restaurantId,_that.name,_that.addressLine,_that.city,_that.district,_that.latitude,_that.longitude,_that.phone,_that.timezone,_that.openingHours,_that.isLunchAvailable,_that.lunchStartTime,_that.lunchEndTime,_that.distanceMeters,_that.restaurant,_that.eligibility,_that.menus);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _BranchDetail implements BranchDetail {
  const _BranchDetail({required this.id, required this.restaurantId, required this.name, required this.addressLine, required this.city, this.district, required this.latitude, required this.longitude, this.phone, required this.timezone,  List<OpeningHours> openingHours = const <OpeningHours>[], required this.isLunchAvailable, required this.lunchStartTime, required this.lunchEndTime, this.distanceMeters, required this.restaurant, required this.eligibility,  List<MenuView> menus = const <MenuView>[]}): _openingHours = openingHours,_menus = menus;
  factory _BranchDetail.fromJson(Map<String, dynamic> json) => _$BranchDetailFromJson(json);

@override final  String id;
@override final  String restaurantId;
@override final  String name;
@override final  String addressLine;
@override final  String city;
@override final  String? district;
@override final  double latitude;
@override final  double longitude;
@override final  String? phone;
@override final  String timezone;
 final  List<OpeningHours> _openingHours;
@override@JsonKey() List<OpeningHours> get openingHours {
  if (_openingHours is EqualUnmodifiableListView) return _openingHours;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_openingHours);
}

@override final  bool isLunchAvailable;
@override final  String lunchStartTime;
@override final  String lunchEndTime;
@override final  int? distanceMeters;
@override final  RestaurantRef restaurant;
@override final  CatalogContext eligibility;
 final  List<MenuView> _menus;
@override@JsonKey() List<MenuView> get menus {
  if (_menus is EqualUnmodifiableListView) return _menus;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_menus);
}


/// Create a copy of BranchDetail
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$BranchDetailCopyWith<_BranchDetail> get copyWith => __$BranchDetailCopyWithImpl<_BranchDetail>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$BranchDetailToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _BranchDetail&&(identical(other.id, id) || other.id == id)&&(identical(other.restaurantId, restaurantId) || other.restaurantId == restaurantId)&&(identical(other.name, name) || other.name == name)&&(identical(other.addressLine, addressLine) || other.addressLine == addressLine)&&(identical(other.city, city) || other.city == city)&&(identical(other.district, district) || other.district == district)&&(identical(other.latitude, latitude) || other.latitude == latitude)&&(identical(other.longitude, longitude) || other.longitude == longitude)&&(identical(other.phone, phone) || other.phone == phone)&&(identical(other.timezone, timezone) || other.timezone == timezone)&&const DeepCollectionEquality().equals(other.openingHours, _openingHours)&&(identical(other.isLunchAvailable, isLunchAvailable) || other.isLunchAvailable == isLunchAvailable)&&(identical(other.lunchStartTime, lunchStartTime) || other.lunchStartTime == lunchStartTime)&&(identical(other.lunchEndTime, lunchEndTime) || other.lunchEndTime == lunchEndTime)&&(identical(other.distanceMeters, distanceMeters) || other.distanceMeters == distanceMeters)&&(identical(other.restaurant, restaurant) || other.restaurant == restaurant)&&(identical(other.eligibility, eligibility) || other.eligibility == eligibility)&&const DeepCollectionEquality().equals(other.menus, _menus));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,id,restaurantId,name,addressLine,city,district,latitude,longitude,phone,timezone,const DeepCollectionEquality().hash(_openingHours),isLunchAvailable,lunchStartTime,lunchEndTime,distanceMeters,restaurant,eligibility,const DeepCollectionEquality().hash(_menus));
}

@override
String toString() {
    return 'BranchDetail(id: $id, restaurantId: $restaurantId, name: $name, addressLine: $addressLine, city: $city, district: $district, latitude: $latitude, longitude: $longitude, phone: $phone, timezone: $timezone, openingHours: $openingHours, isLunchAvailable: $isLunchAvailable, lunchStartTime: $lunchStartTime, lunchEndTime: $lunchEndTime, distanceMeters: $distanceMeters, restaurant: $restaurant, eligibility: $eligibility, menus: $menus)';
}


}

/// @nodoc
abstract mixin class _$BranchDetailCopyWith<$Res> implements $BranchDetailCopyWith<$Res> {
  factory _$BranchDetailCopyWith(_BranchDetail value, $Res Function(_BranchDetail) _then) = __$BranchDetailCopyWithImpl;
@override @useResult
$Res call({
 String id, String restaurantId, String name, String addressLine, String city, String? district, double latitude, double longitude, String? phone, String timezone, List<OpeningHours> openingHours, bool isLunchAvailable, String lunchStartTime, String lunchEndTime, int? distanceMeters, RestaurantRef restaurant, CatalogContext eligibility, List<MenuView> menus
});


@override $RestaurantRefCopyWith<$Res> get restaurant;@override $CatalogContextCopyWith<$Res> get eligibility;

}
/// @nodoc
class __$BranchDetailCopyWithImpl<$Res>
    implements _$BranchDetailCopyWith<$Res> {
  __$BranchDetailCopyWithImpl(this._self, this._then);

  final _BranchDetail _self;
  final $Res Function(_BranchDetail) _then;

/// Create a copy of BranchDetail
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? restaurantId = null,Object? name = null,Object? addressLine = null,Object? city = null,Object? district = freezed,Object? latitude = null,Object? longitude = null,Object? phone = freezed,Object? timezone = null,Object? openingHours = null,Object? isLunchAvailable = null,Object? lunchStartTime = null,Object? lunchEndTime = null,Object? distanceMeters = freezed,Object? restaurant = null,Object? eligibility = null,Object? menus = null,}) {
  return _then(_BranchDetail(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,restaurantId: null == restaurantId ? _self.restaurantId : restaurantId // ignore: cast_nullable_to_non_nullable
as String,name: null == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String,addressLine: null == addressLine ? _self.addressLine : addressLine // ignore: cast_nullable_to_non_nullable
as String,city: null == city ? _self.city : city // ignore: cast_nullable_to_non_nullable
as String,district: freezed == district ? _self.district : district // ignore: cast_nullable_to_non_nullable
as String?,latitude: null == latitude ? _self.latitude : latitude // ignore: cast_nullable_to_non_nullable
as double,longitude: null == longitude ? _self.longitude : longitude // ignore: cast_nullable_to_non_nullable
as double,phone: freezed == phone ? _self.phone : phone // ignore: cast_nullable_to_non_nullable
as String?,timezone: null == timezone ? _self.timezone : timezone // ignore: cast_nullable_to_non_nullable
as String,openingHours: null == openingHours ? _self._openingHours : openingHours // ignore: cast_nullable_to_non_nullable
as List<OpeningHours>,isLunchAvailable: null == isLunchAvailable ? _self.isLunchAvailable : isLunchAvailable // ignore: cast_nullable_to_non_nullable
as bool,lunchStartTime: null == lunchStartTime ? _self.lunchStartTime : lunchStartTime // ignore: cast_nullable_to_non_nullable
as String,lunchEndTime: null == lunchEndTime ? _self.lunchEndTime : lunchEndTime // ignore: cast_nullable_to_non_nullable
as String,distanceMeters: freezed == distanceMeters ? _self.distanceMeters : distanceMeters // ignore: cast_nullable_to_non_nullable
as int?,restaurant: null == restaurant ? _self.restaurant : restaurant // ignore: cast_nullable_to_non_nullable
as RestaurantRef,eligibility: null == eligibility ? _self.eligibility : eligibility // ignore: cast_nullable_to_non_nullable
as CatalogContext,menus: null == menus ? _self._menus : menus // ignore: cast_nullable_to_non_nullable
as List<MenuView>,
  ));
}

/// Create a copy of BranchDetail
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$RestaurantRefCopyWith<$Res> get restaurant {
  
  return $RestaurantRefCopyWith<$Res>(_self.restaurant, (value) {
    return _then(_self.copyWith(restaurant: value));
  });
}/// Create a copy of BranchDetail
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$CatalogContextCopyWith<$Res> get eligibility {
  
  return $CatalogContextCopyWith<$Res>(_self.eligibility, (value) {
    return _then(_self.copyWith(eligibility: value));
  });
}
}

// dart format on
