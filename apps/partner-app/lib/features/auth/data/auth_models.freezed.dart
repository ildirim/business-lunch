// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'auth_models.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$RestaurantRef {

 String get id; String get name; String? get logoUrl;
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
  return identical(this, other) || (other.runtimeType == runtimeType&&other is RestaurantRef&&(identical(other.id, _this.id) || other.id == _this.id)&&(identical(other.name, _this.name) || other.name == _this.name)&&(identical(other.logoUrl, _this.logoUrl) || other.logoUrl == _this.logoUrl));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as RestaurantRef;
  return Object.hash(runtimeType,_this.id,_this.name,_this.logoUrl);
}

@override
String toString() {
  final _this = this as RestaurantRef;
  return 'RestaurantRef(id: ${_this.id}, name: ${_this.name}, logoUrl: ${_this.logoUrl})';
}


}

/// @nodoc
abstract mixin class $RestaurantRefCopyWith<$Res>  {
  factory $RestaurantRefCopyWith(RestaurantRef value, $Res Function(RestaurantRef) _then) = _$RestaurantRefCopyWithImpl;
@useResult
$Res call({
 String id, String name, String? logoUrl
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
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? name = null,Object? logoUrl = freezed,}) {
  return _then(RestaurantRef(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,name: null == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String,logoUrl: freezed == logoUrl ? _self.logoUrl : logoUrl // ignore: cast_nullable_to_non_nullable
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String id,  String name,  String? logoUrl)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _RestaurantRef() when $default != null:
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
case _RestaurantRef():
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
case _RestaurantRef() when $default != null:
return $default(_that.id,_that.name,_that.logoUrl);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _RestaurantRef implements RestaurantRef {
  const _RestaurantRef({required this.id, required this.name, this.logoUrl});
  factory _RestaurantRef.fromJson(Map<String, dynamic> json) => _$RestaurantRefFromJson(json);

@override final  String id;
@override final  String name;
@override final  String? logoUrl;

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
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _RestaurantRef&&(identical(other.id, id) || other.id == id)&&(identical(other.name, name) || other.name == name)&&(identical(other.logoUrl, logoUrl) || other.logoUrl == logoUrl));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,id,name,logoUrl);
}

@override
String toString() {
    return 'RestaurantRef(id: $id, name: $name, logoUrl: $logoUrl)';
}


}

/// @nodoc
abstract mixin class _$RestaurantRefCopyWith<$Res> implements $RestaurantRefCopyWith<$Res> {
  factory _$RestaurantRefCopyWith(_RestaurantRef value, $Res Function(_RestaurantRef) _then) = __$RestaurantRefCopyWithImpl;
@override @useResult
$Res call({
 String id, String name, String? logoUrl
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
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? name = null,Object? logoUrl = freezed,}) {
  return _then(_RestaurantRef(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,name: null == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String,logoUrl: freezed == logoUrl ? _self.logoUrl : logoUrl // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}


}


/// @nodoc
mixin _$AssignedBranch {

 String get id; String get name; String? get addressLine; String? get city; String? get status;
/// Create a copy of AssignedBranch
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$AssignedBranchCopyWith<AssignedBranch> get copyWith => _$AssignedBranchCopyWithImpl<AssignedBranch>(this as AssignedBranch, _$identity);

  /// Serializes this AssignedBranch to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as AssignedBranch;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is AssignedBranch&&(identical(other.id, _this.id) || other.id == _this.id)&&(identical(other.name, _this.name) || other.name == _this.name)&&(identical(other.addressLine, _this.addressLine) || other.addressLine == _this.addressLine)&&(identical(other.city, _this.city) || other.city == _this.city)&&(identical(other.status, _this.status) || other.status == _this.status));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as AssignedBranch;
  return Object.hash(runtimeType,_this.id,_this.name,_this.addressLine,_this.city,_this.status);
}

@override
String toString() {
  final _this = this as AssignedBranch;
  return 'AssignedBranch(id: ${_this.id}, name: ${_this.name}, addressLine: ${_this.addressLine}, city: ${_this.city}, status: ${_this.status})';
}


}

/// @nodoc
abstract mixin class $AssignedBranchCopyWith<$Res>  {
  factory $AssignedBranchCopyWith(AssignedBranch value, $Res Function(AssignedBranch) _then) = _$AssignedBranchCopyWithImpl;
@useResult
$Res call({
 String id, String name, String? addressLine, String? city, String? status
});




}
/// @nodoc
class _$AssignedBranchCopyWithImpl<$Res>
    implements $AssignedBranchCopyWith<$Res> {
  _$AssignedBranchCopyWithImpl(this._self, this._then);

  final AssignedBranch _self;
  final $Res Function(AssignedBranch) _then;

/// Create a copy of AssignedBranch
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? name = null,Object? addressLine = freezed,Object? city = freezed,Object? status = freezed,}) {
  return _then(AssignedBranch(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,name: null == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String,addressLine: freezed == addressLine ? _self.addressLine : addressLine // ignore: cast_nullable_to_non_nullable
as String?,city: freezed == city ? _self.city : city // ignore: cast_nullable_to_non_nullable
as String?,status: freezed == status ? _self.status : status // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}

}


/// Adds pattern-matching-related methods to [AssignedBranch].
extension AssignedBranchPatterns on AssignedBranch {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _AssignedBranch value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _AssignedBranch() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _AssignedBranch value)  $default,){
final _that = this;
switch (_that) {
case _AssignedBranch():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _AssignedBranch value)?  $default,){
final _that = this;
switch (_that) {
case _AssignedBranch() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String id,  String name,  String? addressLine,  String? city,  String? status)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _AssignedBranch() when $default != null:
return $default(_that.id,_that.name,_that.addressLine,_that.city,_that.status);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String id,  String name,  String? addressLine,  String? city,  String? status)  $default,) {final _that = this;
switch (_that) {
case _AssignedBranch():
return $default(_that.id,_that.name,_that.addressLine,_that.city,_that.status);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String id,  String name,  String? addressLine,  String? city,  String? status)?  $default,) {final _that = this;
switch (_that) {
case _AssignedBranch() when $default != null:
return $default(_that.id,_that.name,_that.addressLine,_that.city,_that.status);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _AssignedBranch implements AssignedBranch {
  const _AssignedBranch({required this.id, required this.name, this.addressLine, this.city, this.status});
  factory _AssignedBranch.fromJson(Map<String, dynamic> json) => _$AssignedBranchFromJson(json);

@override final  String id;
@override final  String name;
@override final  String? addressLine;
@override final  String? city;
@override final  String? status;

/// Create a copy of AssignedBranch
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$AssignedBranchCopyWith<_AssignedBranch> get copyWith => __$AssignedBranchCopyWithImpl<_AssignedBranch>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$AssignedBranchToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _AssignedBranch&&(identical(other.id, id) || other.id == id)&&(identical(other.name, name) || other.name == name)&&(identical(other.addressLine, addressLine) || other.addressLine == addressLine)&&(identical(other.city, city) || other.city == city)&&(identical(other.status, status) || other.status == status));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,id,name,addressLine,city,status);
}

@override
String toString() {
    return 'AssignedBranch(id: $id, name: $name, addressLine: $addressLine, city: $city, status: $status)';
}


}

/// @nodoc
abstract mixin class _$AssignedBranchCopyWith<$Res> implements $AssignedBranchCopyWith<$Res> {
  factory _$AssignedBranchCopyWith(_AssignedBranch value, $Res Function(_AssignedBranch) _then) = __$AssignedBranchCopyWithImpl;
@override @useResult
$Res call({
 String id, String name, String? addressLine, String? city, String? status
});




}
/// @nodoc
class __$AssignedBranchCopyWithImpl<$Res>
    implements _$AssignedBranchCopyWith<$Res> {
  __$AssignedBranchCopyWithImpl(this._self, this._then);

  final _AssignedBranch _self;
  final $Res Function(_AssignedBranch) _then;

/// Create a copy of AssignedBranch
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? name = null,Object? addressLine = freezed,Object? city = freezed,Object? status = freezed,}) {
  return _then(_AssignedBranch(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,name: null == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String,addressLine: freezed == addressLine ? _self.addressLine : addressLine // ignore: cast_nullable_to_non_nullable
as String?,city: freezed == city ? _self.city : city // ignore: cast_nullable_to_non_nullable
as String?,status: freezed == status ? _self.status : status // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}


}


/// @nodoc
mixin _$StaffProfile {

 String get id; String get fullName; String get phone; String? get email; String get role; RestaurantRef get restaurant; List<AssignedBranch> get branches; List<String> get permissions;
/// Create a copy of StaffProfile
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$StaffProfileCopyWith<StaffProfile> get copyWith => _$StaffProfileCopyWithImpl<StaffProfile>(this as StaffProfile, _$identity);

  /// Serializes this StaffProfile to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as StaffProfile;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is StaffProfile&&(identical(other.id, _this.id) || other.id == _this.id)&&(identical(other.fullName, _this.fullName) || other.fullName == _this.fullName)&&(identical(other.phone, _this.phone) || other.phone == _this.phone)&&(identical(other.email, _this.email) || other.email == _this.email)&&(identical(other.role, _this.role) || other.role == _this.role)&&(identical(other.restaurant, _this.restaurant) || other.restaurant == _this.restaurant)&&const DeepCollectionEquality().equals(other.branches, _this.branches)&&const DeepCollectionEquality().equals(other.permissions, _this.permissions));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as StaffProfile;
  return Object.hash(runtimeType,_this.id,_this.fullName,_this.phone,_this.email,_this.role,_this.restaurant,const DeepCollectionEquality().hash(_this.branches),const DeepCollectionEquality().hash(_this.permissions));
}

@override
String toString() {
  final _this = this as StaffProfile;
  return 'StaffProfile(id: ${_this.id}, fullName: ${_this.fullName}, phone: ${_this.phone}, email: ${_this.email}, role: ${_this.role}, restaurant: ${_this.restaurant}, branches: ${_this.branches}, permissions: ${_this.permissions})';
}


}

/// @nodoc
abstract mixin class $StaffProfileCopyWith<$Res>  {
  factory $StaffProfileCopyWith(StaffProfile value, $Res Function(StaffProfile) _then) = _$StaffProfileCopyWithImpl;
@useResult
$Res call({
 String id, String fullName, String phone, String? email, String role, RestaurantRef restaurant, List<AssignedBranch> branches, List<String> permissions
});


$RestaurantRefCopyWith<$Res> get restaurant;

}
/// @nodoc
class _$StaffProfileCopyWithImpl<$Res>
    implements $StaffProfileCopyWith<$Res> {
  _$StaffProfileCopyWithImpl(this._self, this._then);

  final StaffProfile _self;
  final $Res Function(StaffProfile) _then;

/// Create a copy of StaffProfile
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? fullName = null,Object? phone = null,Object? email = freezed,Object? role = null,Object? restaurant = null,Object? branches = null,Object? permissions = null,}) {
  return _then(StaffProfile(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,fullName: null == fullName ? _self.fullName : fullName // ignore: cast_nullable_to_non_nullable
as String,phone: null == phone ? _self.phone : phone // ignore: cast_nullable_to_non_nullable
as String,email: freezed == email ? _self.email : email // ignore: cast_nullable_to_non_nullable
as String?,role: null == role ? _self.role : role // ignore: cast_nullable_to_non_nullable
as String,restaurant: null == restaurant ? _self.restaurant : restaurant // ignore: cast_nullable_to_non_nullable
as RestaurantRef,branches: null == branches ? _self.branches : branches // ignore: cast_nullable_to_non_nullable
as List<AssignedBranch>,permissions: null == permissions ? _self.permissions : permissions // ignore: cast_nullable_to_non_nullable
as List<String>,
  ));
}
/// Create a copy of StaffProfile
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$RestaurantRefCopyWith<$Res> get restaurant {
  
  return $RestaurantRefCopyWith<$Res>(_self.restaurant, (value) {
    return _then(_self.copyWith(restaurant: value));
  });
}
}


/// Adds pattern-matching-related methods to [StaffProfile].
extension StaffProfilePatterns on StaffProfile {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _StaffProfile value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _StaffProfile() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _StaffProfile value)  $default,){
final _that = this;
switch (_that) {
case _StaffProfile():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _StaffProfile value)?  $default,){
final _that = this;
switch (_that) {
case _StaffProfile() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String id,  String fullName,  String phone,  String? email,  String role,  RestaurantRef restaurant,  List<AssignedBranch> branches,  List<String> permissions)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _StaffProfile() when $default != null:
return $default(_that.id,_that.fullName,_that.phone,_that.email,_that.role,_that.restaurant,_that.branches,_that.permissions);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String id,  String fullName,  String phone,  String? email,  String role,  RestaurantRef restaurant,  List<AssignedBranch> branches,  List<String> permissions)  $default,) {final _that = this;
switch (_that) {
case _StaffProfile():
return $default(_that.id,_that.fullName,_that.phone,_that.email,_that.role,_that.restaurant,_that.branches,_that.permissions);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String id,  String fullName,  String phone,  String? email,  String role,  RestaurantRef restaurant,  List<AssignedBranch> branches,  List<String> permissions)?  $default,) {final _that = this;
switch (_that) {
case _StaffProfile() when $default != null:
return $default(_that.id,_that.fullName,_that.phone,_that.email,_that.role,_that.restaurant,_that.branches,_that.permissions);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _StaffProfile extends StaffProfile {
  const _StaffProfile({required this.id, required this.fullName, required this.phone, this.email, required this.role, required this.restaurant,  List<AssignedBranch> branches = const <AssignedBranch>[],  List<String> permissions = const <String>[]}): _branches = branches,_permissions = permissions,super._();
  factory _StaffProfile.fromJson(Map<String, dynamic> json) => _$StaffProfileFromJson(json);

@override final  String id;
@override final  String fullName;
@override final  String phone;
@override final  String? email;
@override final  String role;
@override final  RestaurantRef restaurant;
 final  List<AssignedBranch> _branches;
@override@JsonKey() List<AssignedBranch> get branches {
  if (_branches is EqualUnmodifiableListView) return _branches;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_branches);
}

 final  List<String> _permissions;
@override@JsonKey() List<String> get permissions {
  if (_permissions is EqualUnmodifiableListView) return _permissions;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_permissions);
}


/// Create a copy of StaffProfile
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$StaffProfileCopyWith<_StaffProfile> get copyWith => __$StaffProfileCopyWithImpl<_StaffProfile>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$StaffProfileToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _StaffProfile&&(identical(other.id, id) || other.id == id)&&(identical(other.fullName, fullName) || other.fullName == fullName)&&(identical(other.phone, phone) || other.phone == phone)&&(identical(other.email, email) || other.email == email)&&(identical(other.role, role) || other.role == role)&&(identical(other.restaurant, restaurant) || other.restaurant == restaurant)&&const DeepCollectionEquality().equals(other.branches, _branches)&&const DeepCollectionEquality().equals(other.permissions, _permissions));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,id,fullName,phone,email,role,restaurant,const DeepCollectionEquality().hash(_branches),const DeepCollectionEquality().hash(_permissions));
}

@override
String toString() {
    return 'StaffProfile(id: $id, fullName: $fullName, phone: $phone, email: $email, role: $role, restaurant: $restaurant, branches: $branches, permissions: $permissions)';
}


}

/// @nodoc
abstract mixin class _$StaffProfileCopyWith<$Res> implements $StaffProfileCopyWith<$Res> {
  factory _$StaffProfileCopyWith(_StaffProfile value, $Res Function(_StaffProfile) _then) = __$StaffProfileCopyWithImpl;
@override @useResult
$Res call({
 String id, String fullName, String phone, String? email, String role, RestaurantRef restaurant, List<AssignedBranch> branches, List<String> permissions
});


@override $RestaurantRefCopyWith<$Res> get restaurant;

}
/// @nodoc
class __$StaffProfileCopyWithImpl<$Res>
    implements _$StaffProfileCopyWith<$Res> {
  __$StaffProfileCopyWithImpl(this._self, this._then);

  final _StaffProfile _self;
  final $Res Function(_StaffProfile) _then;

/// Create a copy of StaffProfile
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? fullName = null,Object? phone = null,Object? email = freezed,Object? role = null,Object? restaurant = null,Object? branches = null,Object? permissions = null,}) {
  return _then(_StaffProfile(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,fullName: null == fullName ? _self.fullName : fullName // ignore: cast_nullable_to_non_nullable
as String,phone: null == phone ? _self.phone : phone // ignore: cast_nullable_to_non_nullable
as String,email: freezed == email ? _self.email : email // ignore: cast_nullable_to_non_nullable
as String?,role: null == role ? _self.role : role // ignore: cast_nullable_to_non_nullable
as String,restaurant: null == restaurant ? _self.restaurant : restaurant // ignore: cast_nullable_to_non_nullable
as RestaurantRef,branches: null == branches ? _self._branches : branches // ignore: cast_nullable_to_non_nullable
as List<AssignedBranch>,permissions: null == permissions ? _self._permissions : permissions // ignore: cast_nullable_to_non_nullable
as List<String>,
  ));
}

/// Create a copy of StaffProfile
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$RestaurantRefCopyWith<$Res> get restaurant {
  
  return $RestaurantRefCopyWith<$Res>(_self.restaurant, (value) {
    return _then(_self.copyWith(restaurant: value));
  });
}
}


/// @nodoc
mixin _$TokenPair {

 String get accessToken; String get refreshToken;
/// Create a copy of TokenPair
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$TokenPairCopyWith<TokenPair> get copyWith => _$TokenPairCopyWithImpl<TokenPair>(this as TokenPair, _$identity);

  /// Serializes this TokenPair to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as TokenPair;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is TokenPair&&(identical(other.accessToken, _this.accessToken) || other.accessToken == _this.accessToken)&&(identical(other.refreshToken, _this.refreshToken) || other.refreshToken == _this.refreshToken));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as TokenPair;
  return Object.hash(runtimeType,_this.accessToken,_this.refreshToken);
}

@override
String toString() {
  final _this = this as TokenPair;
  return 'TokenPair(accessToken: ${_this.accessToken}, refreshToken: ${_this.refreshToken})';
}


}

/// @nodoc
abstract mixin class $TokenPairCopyWith<$Res>  {
  factory $TokenPairCopyWith(TokenPair value, $Res Function(TokenPair) _then) = _$TokenPairCopyWithImpl;
@useResult
$Res call({
 String accessToken, String refreshToken
});




}
/// @nodoc
class _$TokenPairCopyWithImpl<$Res>
    implements $TokenPairCopyWith<$Res> {
  _$TokenPairCopyWithImpl(this._self, this._then);

  final TokenPair _self;
  final $Res Function(TokenPair) _then;

/// Create a copy of TokenPair
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? accessToken = null,Object? refreshToken = null,}) {
  return _then(TokenPair(
accessToken: null == accessToken ? _self.accessToken : accessToken // ignore: cast_nullable_to_non_nullable
as String,refreshToken: null == refreshToken ? _self.refreshToken : refreshToken // ignore: cast_nullable_to_non_nullable
as String,
  ));
}

}


/// Adds pattern-matching-related methods to [TokenPair].
extension TokenPairPatterns on TokenPair {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _TokenPair value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _TokenPair() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _TokenPair value)  $default,){
final _that = this;
switch (_that) {
case _TokenPair():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _TokenPair value)?  $default,){
final _that = this;
switch (_that) {
case _TokenPair() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String accessToken,  String refreshToken)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _TokenPair() when $default != null:
return $default(_that.accessToken,_that.refreshToken);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String accessToken,  String refreshToken)  $default,) {final _that = this;
switch (_that) {
case _TokenPair():
return $default(_that.accessToken,_that.refreshToken);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String accessToken,  String refreshToken)?  $default,) {final _that = this;
switch (_that) {
case _TokenPair() when $default != null:
return $default(_that.accessToken,_that.refreshToken);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _TokenPair implements TokenPair {
  const _TokenPair({required this.accessToken, required this.refreshToken});
  factory _TokenPair.fromJson(Map<String, dynamic> json) => _$TokenPairFromJson(json);

@override final  String accessToken;
@override final  String refreshToken;

/// Create a copy of TokenPair
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$TokenPairCopyWith<_TokenPair> get copyWith => __$TokenPairCopyWithImpl<_TokenPair>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$TokenPairToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _TokenPair&&(identical(other.accessToken, accessToken) || other.accessToken == accessToken)&&(identical(other.refreshToken, refreshToken) || other.refreshToken == refreshToken));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,accessToken,refreshToken);
}

@override
String toString() {
    return 'TokenPair(accessToken: $accessToken, refreshToken: $refreshToken)';
}


}

/// @nodoc
abstract mixin class _$TokenPairCopyWith<$Res> implements $TokenPairCopyWith<$Res> {
  factory _$TokenPairCopyWith(_TokenPair value, $Res Function(_TokenPair) _then) = __$TokenPairCopyWithImpl;
@override @useResult
$Res call({
 String accessToken, String refreshToken
});




}
/// @nodoc
class __$TokenPairCopyWithImpl<$Res>
    implements _$TokenPairCopyWith<$Res> {
  __$TokenPairCopyWithImpl(this._self, this._then);

  final _TokenPair _self;
  final $Res Function(_TokenPair) _then;

/// Create a copy of TokenPair
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? accessToken = null,Object? refreshToken = null,}) {
  return _then(_TokenPair(
accessToken: null == accessToken ? _self.accessToken : accessToken // ignore: cast_nullable_to_non_nullable
as String,refreshToken: null == refreshToken ? _self.refreshToken : refreshToken // ignore: cast_nullable_to_non_nullable
as String,
  ));
}


}


/// @nodoc
mixin _$StaffLogin {

 TokenPair get tokens; StaffProfile get staff;
/// Create a copy of StaffLogin
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$StaffLoginCopyWith<StaffLogin> get copyWith => _$StaffLoginCopyWithImpl<StaffLogin>(this as StaffLogin, _$identity);

  /// Serializes this StaffLogin to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as StaffLogin;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is StaffLogin&&(identical(other.tokens, _this.tokens) || other.tokens == _this.tokens)&&(identical(other.staff, _this.staff) || other.staff == _this.staff));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as StaffLogin;
  return Object.hash(runtimeType,_this.tokens,_this.staff);
}

@override
String toString() {
  final _this = this as StaffLogin;
  return 'StaffLogin(tokens: ${_this.tokens}, staff: ${_this.staff})';
}


}

/// @nodoc
abstract mixin class $StaffLoginCopyWith<$Res>  {
  factory $StaffLoginCopyWith(StaffLogin value, $Res Function(StaffLogin) _then) = _$StaffLoginCopyWithImpl;
@useResult
$Res call({
 TokenPair tokens, StaffProfile staff
});


$TokenPairCopyWith<$Res> get tokens;$StaffProfileCopyWith<$Res> get staff;

}
/// @nodoc
class _$StaffLoginCopyWithImpl<$Res>
    implements $StaffLoginCopyWith<$Res> {
  _$StaffLoginCopyWithImpl(this._self, this._then);

  final StaffLogin _self;
  final $Res Function(StaffLogin) _then;

/// Create a copy of StaffLogin
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? tokens = null,Object? staff = null,}) {
  return _then(StaffLogin(
tokens: null == tokens ? _self.tokens : tokens // ignore: cast_nullable_to_non_nullable
as TokenPair,staff: null == staff ? _self.staff : staff // ignore: cast_nullable_to_non_nullable
as StaffProfile,
  ));
}
/// Create a copy of StaffLogin
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$TokenPairCopyWith<$Res> get tokens {
  
  return $TokenPairCopyWith<$Res>(_self.tokens, (value) {
    return _then(_self.copyWith(tokens: value));
  });
}/// Create a copy of StaffLogin
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$StaffProfileCopyWith<$Res> get staff {
  
  return $StaffProfileCopyWith<$Res>(_self.staff, (value) {
    return _then(_self.copyWith(staff: value));
  });
}
}


/// Adds pattern-matching-related methods to [StaffLogin].
extension StaffLoginPatterns on StaffLogin {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _StaffLogin value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _StaffLogin() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _StaffLogin value)  $default,){
final _that = this;
switch (_that) {
case _StaffLogin():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _StaffLogin value)?  $default,){
final _that = this;
switch (_that) {
case _StaffLogin() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( TokenPair tokens,  StaffProfile staff)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _StaffLogin() when $default != null:
return $default(_that.tokens,_that.staff);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( TokenPair tokens,  StaffProfile staff)  $default,) {final _that = this;
switch (_that) {
case _StaffLogin():
return $default(_that.tokens,_that.staff);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( TokenPair tokens,  StaffProfile staff)?  $default,) {final _that = this;
switch (_that) {
case _StaffLogin() when $default != null:
return $default(_that.tokens,_that.staff);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _StaffLogin implements StaffLogin {
  const _StaffLogin({required this.tokens, required this.staff});
  factory _StaffLogin.fromJson(Map<String, dynamic> json) => _$StaffLoginFromJson(json);

@override final  TokenPair tokens;
@override final  StaffProfile staff;

/// Create a copy of StaffLogin
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$StaffLoginCopyWith<_StaffLogin> get copyWith => __$StaffLoginCopyWithImpl<_StaffLogin>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$StaffLoginToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _StaffLogin&&(identical(other.tokens, tokens) || other.tokens == tokens)&&(identical(other.staff, staff) || other.staff == staff));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,tokens,staff);
}

@override
String toString() {
    return 'StaffLogin(tokens: $tokens, staff: $staff)';
}


}

/// @nodoc
abstract mixin class _$StaffLoginCopyWith<$Res> implements $StaffLoginCopyWith<$Res> {
  factory _$StaffLoginCopyWith(_StaffLogin value, $Res Function(_StaffLogin) _then) = __$StaffLoginCopyWithImpl;
@override @useResult
$Res call({
 TokenPair tokens, StaffProfile staff
});


@override $TokenPairCopyWith<$Res> get tokens;@override $StaffProfileCopyWith<$Res> get staff;

}
/// @nodoc
class __$StaffLoginCopyWithImpl<$Res>
    implements _$StaffLoginCopyWith<$Res> {
  __$StaffLoginCopyWithImpl(this._self, this._then);

  final _StaffLogin _self;
  final $Res Function(_StaffLogin) _then;

/// Create a copy of StaffLogin
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? tokens = null,Object? staff = null,}) {
  return _then(_StaffLogin(
tokens: null == tokens ? _self.tokens : tokens // ignore: cast_nullable_to_non_nullable
as TokenPair,staff: null == staff ? _self.staff : staff // ignore: cast_nullable_to_non_nullable
as StaffProfile,
  ));
}

/// Create a copy of StaffLogin
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$TokenPairCopyWith<$Res> get tokens {
  
  return $TokenPairCopyWith<$Res>(_self.tokens, (value) {
    return _then(_self.copyWith(tokens: value));
  });
}/// Create a copy of StaffLogin
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$StaffProfileCopyWith<$Res> get staff {
  
  return $StaffProfileCopyWith<$Res>(_self.staff, (value) {
    return _then(_self.copyWith(staff: value));
  });
}
}

// dart format on
