// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'branch_models.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;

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
mixin _$Branch {

 String get id; String get restaurantId; String get name; String get addressLine; String get city; String? get district; double get latitude; double get longitude; String? get phone; String get timezone; List<OpeningHours> get openingHours; bool get isLunchAvailable; String get lunchStartTime; String get lunchEndTime; String get status;
/// Create a copy of Branch
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$BranchCopyWith<Branch> get copyWith => _$BranchCopyWithImpl<Branch>(this as Branch, _$identity);

  /// Serializes this Branch to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as Branch;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is Branch&&(identical(other.id, _this.id) || other.id == _this.id)&&(identical(other.restaurantId, _this.restaurantId) || other.restaurantId == _this.restaurantId)&&(identical(other.name, _this.name) || other.name == _this.name)&&(identical(other.addressLine, _this.addressLine) || other.addressLine == _this.addressLine)&&(identical(other.city, _this.city) || other.city == _this.city)&&(identical(other.district, _this.district) || other.district == _this.district)&&(identical(other.latitude, _this.latitude) || other.latitude == _this.latitude)&&(identical(other.longitude, _this.longitude) || other.longitude == _this.longitude)&&(identical(other.phone, _this.phone) || other.phone == _this.phone)&&(identical(other.timezone, _this.timezone) || other.timezone == _this.timezone)&&const DeepCollectionEquality().equals(other.openingHours, _this.openingHours)&&(identical(other.isLunchAvailable, _this.isLunchAvailable) || other.isLunchAvailable == _this.isLunchAvailable)&&(identical(other.lunchStartTime, _this.lunchStartTime) || other.lunchStartTime == _this.lunchStartTime)&&(identical(other.lunchEndTime, _this.lunchEndTime) || other.lunchEndTime == _this.lunchEndTime)&&(identical(other.status, _this.status) || other.status == _this.status));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as Branch;
  return Object.hash(runtimeType,_this.id,_this.restaurantId,_this.name,_this.addressLine,_this.city,_this.district,_this.latitude,_this.longitude,_this.phone,_this.timezone,const DeepCollectionEquality().hash(_this.openingHours),_this.isLunchAvailable,_this.lunchStartTime,_this.lunchEndTime,_this.status);
}

@override
String toString() {
  final _this = this as Branch;
  return 'Branch(id: ${_this.id}, restaurantId: ${_this.restaurantId}, name: ${_this.name}, addressLine: ${_this.addressLine}, city: ${_this.city}, district: ${_this.district}, latitude: ${_this.latitude}, longitude: ${_this.longitude}, phone: ${_this.phone}, timezone: ${_this.timezone}, openingHours: ${_this.openingHours}, isLunchAvailable: ${_this.isLunchAvailable}, lunchStartTime: ${_this.lunchStartTime}, lunchEndTime: ${_this.lunchEndTime}, status: ${_this.status})';
}


}

/// @nodoc
abstract mixin class $BranchCopyWith<$Res>  {
  factory $BranchCopyWith(Branch value, $Res Function(Branch) _then) = _$BranchCopyWithImpl;
@useResult
$Res call({
 String id, String restaurantId, String name, String addressLine, String city, String? district, double latitude, double longitude, String? phone, String timezone, List<OpeningHours> openingHours, bool isLunchAvailable, String lunchStartTime, String lunchEndTime, String status
});




}
/// @nodoc
class _$BranchCopyWithImpl<$Res>
    implements $BranchCopyWith<$Res> {
  _$BranchCopyWithImpl(this._self, this._then);

  final Branch _self;
  final $Res Function(Branch) _then;

/// Create a copy of Branch
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? restaurantId = null,Object? name = null,Object? addressLine = null,Object? city = null,Object? district = freezed,Object? latitude = null,Object? longitude = null,Object? phone = freezed,Object? timezone = null,Object? openingHours = null,Object? isLunchAvailable = null,Object? lunchStartTime = null,Object? lunchEndTime = null,Object? status = null,}) {
  return _then(Branch(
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
as String,status: null == status ? _self.status : status // ignore: cast_nullable_to_non_nullable
as String,
  ));
}

}


/// Adds pattern-matching-related methods to [Branch].
extension BranchPatterns on Branch {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _Branch value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _Branch() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _Branch value)  $default,){
final _that = this;
switch (_that) {
case _Branch():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _Branch value)?  $default,){
final _that = this;
switch (_that) {
case _Branch() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String id,  String restaurantId,  String name,  String addressLine,  String city,  String? district,  double latitude,  double longitude,  String? phone,  String timezone,  List<OpeningHours> openingHours,  bool isLunchAvailable,  String lunchStartTime,  String lunchEndTime,  String status)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _Branch() when $default != null:
return $default(_that.id,_that.restaurantId,_that.name,_that.addressLine,_that.city,_that.district,_that.latitude,_that.longitude,_that.phone,_that.timezone,_that.openingHours,_that.isLunchAvailable,_that.lunchStartTime,_that.lunchEndTime,_that.status);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String id,  String restaurantId,  String name,  String addressLine,  String city,  String? district,  double latitude,  double longitude,  String? phone,  String timezone,  List<OpeningHours> openingHours,  bool isLunchAvailable,  String lunchStartTime,  String lunchEndTime,  String status)  $default,) {final _that = this;
switch (_that) {
case _Branch():
return $default(_that.id,_that.restaurantId,_that.name,_that.addressLine,_that.city,_that.district,_that.latitude,_that.longitude,_that.phone,_that.timezone,_that.openingHours,_that.isLunchAvailable,_that.lunchStartTime,_that.lunchEndTime,_that.status);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String id,  String restaurantId,  String name,  String addressLine,  String city,  String? district,  double latitude,  double longitude,  String? phone,  String timezone,  List<OpeningHours> openingHours,  bool isLunchAvailable,  String lunchStartTime,  String lunchEndTime,  String status)?  $default,) {final _that = this;
switch (_that) {
case _Branch() when $default != null:
return $default(_that.id,_that.restaurantId,_that.name,_that.addressLine,_that.city,_that.district,_that.latitude,_that.longitude,_that.phone,_that.timezone,_that.openingHours,_that.isLunchAvailable,_that.lunchStartTime,_that.lunchEndTime,_that.status);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _Branch implements Branch {
  const _Branch({required this.id, required this.restaurantId, required this.name, required this.addressLine, required this.city, this.district, required this.latitude, required this.longitude, this.phone, required this.timezone,  List<OpeningHours> openingHours = const <OpeningHours>[], required this.isLunchAvailable, required this.lunchStartTime, required this.lunchEndTime, this.status = 'ACTIVE'}): _openingHours = openingHours;
  factory _Branch.fromJson(Map<String, dynamic> json) => _$BranchFromJson(json);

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
@override@JsonKey() final  String status;

/// Create a copy of Branch
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$BranchCopyWith<_Branch> get copyWith => __$BranchCopyWithImpl<_Branch>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$BranchToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _Branch&&(identical(other.id, id) || other.id == id)&&(identical(other.restaurantId, restaurantId) || other.restaurantId == restaurantId)&&(identical(other.name, name) || other.name == name)&&(identical(other.addressLine, addressLine) || other.addressLine == addressLine)&&(identical(other.city, city) || other.city == city)&&(identical(other.district, district) || other.district == district)&&(identical(other.latitude, latitude) || other.latitude == latitude)&&(identical(other.longitude, longitude) || other.longitude == longitude)&&(identical(other.phone, phone) || other.phone == phone)&&(identical(other.timezone, timezone) || other.timezone == timezone)&&const DeepCollectionEquality().equals(other.openingHours, _openingHours)&&(identical(other.isLunchAvailable, isLunchAvailable) || other.isLunchAvailable == isLunchAvailable)&&(identical(other.lunchStartTime, lunchStartTime) || other.lunchStartTime == lunchStartTime)&&(identical(other.lunchEndTime, lunchEndTime) || other.lunchEndTime == lunchEndTime)&&(identical(other.status, status) || other.status == status));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,id,restaurantId,name,addressLine,city,district,latitude,longitude,phone,timezone,const DeepCollectionEquality().hash(_openingHours),isLunchAvailable,lunchStartTime,lunchEndTime,status);
}

@override
String toString() {
    return 'Branch(id: $id, restaurantId: $restaurantId, name: $name, addressLine: $addressLine, city: $city, district: $district, latitude: $latitude, longitude: $longitude, phone: $phone, timezone: $timezone, openingHours: $openingHours, isLunchAvailable: $isLunchAvailable, lunchStartTime: $lunchStartTime, lunchEndTime: $lunchEndTime, status: $status)';
}


}

/// @nodoc
abstract mixin class _$BranchCopyWith<$Res> implements $BranchCopyWith<$Res> {
  factory _$BranchCopyWith(_Branch value, $Res Function(_Branch) _then) = __$BranchCopyWithImpl;
@override @useResult
$Res call({
 String id, String restaurantId, String name, String addressLine, String city, String? district, double latitude, double longitude, String? phone, String timezone, List<OpeningHours> openingHours, bool isLunchAvailable, String lunchStartTime, String lunchEndTime, String status
});




}
/// @nodoc
class __$BranchCopyWithImpl<$Res>
    implements _$BranchCopyWith<$Res> {
  __$BranchCopyWithImpl(this._self, this._then);

  final _Branch _self;
  final $Res Function(_Branch) _then;

/// Create a copy of Branch
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? restaurantId = null,Object? name = null,Object? addressLine = null,Object? city = null,Object? district = freezed,Object? latitude = null,Object? longitude = null,Object? phone = freezed,Object? timezone = null,Object? openingHours = null,Object? isLunchAvailable = null,Object? lunchStartTime = null,Object? lunchEndTime = null,Object? status = null,}) {
  return _then(_Branch(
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
as String,status: null == status ? _self.status : status // ignore: cast_nullable_to_non_nullable
as String,
  ));
}


}


/// @nodoc
mixin _$MenuItemView {

 String get id; String get name; String? get description; int get displayOrder;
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
  return identical(this, other) || (other.runtimeType == runtimeType&&other is MenuItemView&&(identical(other.id, _this.id) || other.id == _this.id)&&(identical(other.name, _this.name) || other.name == _this.name)&&(identical(other.description, _this.description) || other.description == _this.description)&&(identical(other.displayOrder, _this.displayOrder) || other.displayOrder == _this.displayOrder));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as MenuItemView;
  return Object.hash(runtimeType,_this.id,_this.name,_this.description,_this.displayOrder);
}

@override
String toString() {
  final _this = this as MenuItemView;
  return 'MenuItemView(id: ${_this.id}, name: ${_this.name}, description: ${_this.description}, displayOrder: ${_this.displayOrder})';
}


}

/// @nodoc
abstract mixin class $MenuItemViewCopyWith<$Res>  {
  factory $MenuItemViewCopyWith(MenuItemView value, $Res Function(MenuItemView) _then) = _$MenuItemViewCopyWithImpl;
@useResult
$Res call({
 String id, String name, String? description, int displayOrder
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
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? name = null,Object? description = freezed,Object? displayOrder = null,}) {
  return _then(MenuItemView(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,name: null == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String,description: freezed == description ? _self.description : description // ignore: cast_nullable_to_non_nullable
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String id,  String name,  String? description,  int displayOrder)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _MenuItemView() when $default != null:
return $default(_that.id,_that.name,_that.description,_that.displayOrder);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String id,  String name,  String? description,  int displayOrder)  $default,) {final _that = this;
switch (_that) {
case _MenuItemView():
return $default(_that.id,_that.name,_that.description,_that.displayOrder);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String id,  String name,  String? description,  int displayOrder)?  $default,) {final _that = this;
switch (_that) {
case _MenuItemView() when $default != null:
return $default(_that.id,_that.name,_that.description,_that.displayOrder);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _MenuItemView implements MenuItemView {
  const _MenuItemView({required this.id, required this.name, this.description, this.displayOrder = 0});
  factory _MenuItemView.fromJson(Map<String, dynamic> json) => _$MenuItemViewFromJson(json);

@override final  String id;
@override final  String name;
@override final  String? description;
@override@JsonKey() final  int displayOrder;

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
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _MenuItemView&&(identical(other.id, id) || other.id == id)&&(identical(other.name, name) || other.name == name)&&(identical(other.description, description) || other.description == description)&&(identical(other.displayOrder, displayOrder) || other.displayOrder == displayOrder));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,id,name,description,displayOrder);
}

@override
String toString() {
    return 'MenuItemView(id: $id, name: $name, description: $description, displayOrder: $displayOrder)';
}


}

/// @nodoc
abstract mixin class _$MenuItemViewCopyWith<$Res> implements $MenuItemViewCopyWith<$Res> {
  factory _$MenuItemViewCopyWith(_MenuItemView value, $Res Function(_MenuItemView) _then) = __$MenuItemViewCopyWithImpl;
@override @useResult
$Res call({
 String id, String name, String? description, int displayOrder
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
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? name = null,Object? description = freezed,Object? displayOrder = null,}) {
  return _then(_MenuItemView(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,name: null == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String,description: freezed == description ? _self.description : description // ignore: cast_nullable_to_non_nullable
as String?,displayOrder: null == displayOrder ? _self.displayOrder : displayOrder // ignore: cast_nullable_to_non_nullable
as int,
  ));
}


}


/// @nodoc
mixin _$MenuAvailability {

 bool get availableNow; List<String> get reasons; String? get branchLocalTime;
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
  return identical(this, other) || (other.runtimeType == runtimeType&&other is MenuAvailability&&(identical(other.availableNow, _this.availableNow) || other.availableNow == _this.availableNow)&&const DeepCollectionEquality().equals(other.reasons, _this.reasons)&&(identical(other.branchLocalTime, _this.branchLocalTime) || other.branchLocalTime == _this.branchLocalTime));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as MenuAvailability;
  return Object.hash(runtimeType,_this.availableNow,const DeepCollectionEquality().hash(_this.reasons),_this.branchLocalTime);
}

@override
String toString() {
  final _this = this as MenuAvailability;
  return 'MenuAvailability(availableNow: ${_this.availableNow}, reasons: ${_this.reasons}, branchLocalTime: ${_this.branchLocalTime})';
}


}

/// @nodoc
abstract mixin class $MenuAvailabilityCopyWith<$Res>  {
  factory $MenuAvailabilityCopyWith(MenuAvailability value, $Res Function(MenuAvailability) _then) = _$MenuAvailabilityCopyWithImpl;
@useResult
$Res call({
 bool availableNow, List<String> reasons, String? branchLocalTime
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
@pragma('vm:prefer-inline') @override $Res call({Object? availableNow = null,Object? reasons = null,Object? branchLocalTime = freezed,}) {
  return _then(MenuAvailability(
availableNow: null == availableNow ? _self.availableNow : availableNow // ignore: cast_nullable_to_non_nullable
as bool,reasons: null == reasons ? _self.reasons : reasons // ignore: cast_nullable_to_non_nullable
as List<String>,branchLocalTime: freezed == branchLocalTime ? _self.branchLocalTime : branchLocalTime // ignore: cast_nullable_to_non_nullable
as String?,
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( bool availableNow,  List<String> reasons,  String? branchLocalTime)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _MenuAvailability() when $default != null:
return $default(_that.availableNow,_that.reasons,_that.branchLocalTime);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( bool availableNow,  List<String> reasons,  String? branchLocalTime)  $default,) {final _that = this;
switch (_that) {
case _MenuAvailability():
return $default(_that.availableNow,_that.reasons,_that.branchLocalTime);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( bool availableNow,  List<String> reasons,  String? branchLocalTime)?  $default,) {final _that = this;
switch (_that) {
case _MenuAvailability() when $default != null:
return $default(_that.availableNow,_that.reasons,_that.branchLocalTime);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _MenuAvailability implements MenuAvailability {
  const _MenuAvailability({required this.availableNow,  List<String> reasons = const <String>[], this.branchLocalTime}): _reasons = reasons;
  factory _MenuAvailability.fromJson(Map<String, dynamic> json) => _$MenuAvailabilityFromJson(json);

@override final  bool availableNow;
 final  List<String> _reasons;
@override@JsonKey() List<String> get reasons {
  if (_reasons is EqualUnmodifiableListView) return _reasons;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_reasons);
}

@override final  String? branchLocalTime;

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
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _MenuAvailability&&(identical(other.availableNow, availableNow) || other.availableNow == availableNow)&&const DeepCollectionEquality().equals(other.reasons, _reasons)&&(identical(other.branchLocalTime, branchLocalTime) || other.branchLocalTime == branchLocalTime));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,availableNow,const DeepCollectionEquality().hash(_reasons),branchLocalTime);
}

@override
String toString() {
    return 'MenuAvailability(availableNow: $availableNow, reasons: $reasons, branchLocalTime: $branchLocalTime)';
}


}

/// @nodoc
abstract mixin class _$MenuAvailabilityCopyWith<$Res> implements $MenuAvailabilityCopyWith<$Res> {
  factory _$MenuAvailabilityCopyWith(_MenuAvailability value, $Res Function(_MenuAvailability) _then) = __$MenuAvailabilityCopyWithImpl;
@override @useResult
$Res call({
 bool availableNow, List<String> reasons, String? branchLocalTime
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
@override @pragma('vm:prefer-inline') $Res call({Object? availableNow = null,Object? reasons = null,Object? branchLocalTime = freezed,}) {
  return _then(_MenuAvailability(
availableNow: null == availableNow ? _self.availableNow : availableNow // ignore: cast_nullable_to_non_nullable
as bool,reasons: null == reasons ? _self._reasons : reasons // ignore: cast_nullable_to_non_nullable
as List<String>,branchLocalTime: freezed == branchLocalTime ? _self.branchLocalTime : branchLocalTime // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}


}


/// @nodoc
mixin _$BranchMenu {

 String get id; String get branchId; String get name; String? get description; String? get imageUrl; String get regularPrice; String get currency; List<int> get availableDays; String get startTime; String get endTime; String get status; List<MenuItemView> get items; MenuAvailability get availability;
/// Create a copy of BranchMenu
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$BranchMenuCopyWith<BranchMenu> get copyWith => _$BranchMenuCopyWithImpl<BranchMenu>(this as BranchMenu, _$identity);

  /// Serializes this BranchMenu to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as BranchMenu;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is BranchMenu&&(identical(other.id, _this.id) || other.id == _this.id)&&(identical(other.branchId, _this.branchId) || other.branchId == _this.branchId)&&(identical(other.name, _this.name) || other.name == _this.name)&&(identical(other.description, _this.description) || other.description == _this.description)&&(identical(other.imageUrl, _this.imageUrl) || other.imageUrl == _this.imageUrl)&&(identical(other.regularPrice, _this.regularPrice) || other.regularPrice == _this.regularPrice)&&(identical(other.currency, _this.currency) || other.currency == _this.currency)&&const DeepCollectionEquality().equals(other.availableDays, _this.availableDays)&&(identical(other.startTime, _this.startTime) || other.startTime == _this.startTime)&&(identical(other.endTime, _this.endTime) || other.endTime == _this.endTime)&&(identical(other.status, _this.status) || other.status == _this.status)&&const DeepCollectionEquality().equals(other.items, _this.items)&&(identical(other.availability, _this.availability) || other.availability == _this.availability));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as BranchMenu;
  return Object.hash(runtimeType,_this.id,_this.branchId,_this.name,_this.description,_this.imageUrl,_this.regularPrice,_this.currency,const DeepCollectionEquality().hash(_this.availableDays),_this.startTime,_this.endTime,_this.status,const DeepCollectionEquality().hash(_this.items),_this.availability);
}

@override
String toString() {
  final _this = this as BranchMenu;
  return 'BranchMenu(id: ${_this.id}, branchId: ${_this.branchId}, name: ${_this.name}, description: ${_this.description}, imageUrl: ${_this.imageUrl}, regularPrice: ${_this.regularPrice}, currency: ${_this.currency}, availableDays: ${_this.availableDays}, startTime: ${_this.startTime}, endTime: ${_this.endTime}, status: ${_this.status}, items: ${_this.items}, availability: ${_this.availability})';
}


}

/// @nodoc
abstract mixin class $BranchMenuCopyWith<$Res>  {
  factory $BranchMenuCopyWith(BranchMenu value, $Res Function(BranchMenu) _then) = _$BranchMenuCopyWithImpl;
@useResult
$Res call({
 String id, String branchId, String name, String? description, String? imageUrl, String regularPrice, String currency, List<int> availableDays, String startTime, String endTime, String status, List<MenuItemView> items, MenuAvailability availability
});


$MenuAvailabilityCopyWith<$Res> get availability;

}
/// @nodoc
class _$BranchMenuCopyWithImpl<$Res>
    implements $BranchMenuCopyWith<$Res> {
  _$BranchMenuCopyWithImpl(this._self, this._then);

  final BranchMenu _self;
  final $Res Function(BranchMenu) _then;

/// Create a copy of BranchMenu
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? branchId = null,Object? name = null,Object? description = freezed,Object? imageUrl = freezed,Object? regularPrice = null,Object? currency = null,Object? availableDays = null,Object? startTime = null,Object? endTime = null,Object? status = null,Object? items = null,Object? availability = null,}) {
  return _then(BranchMenu(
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
as String,status: null == status ? _self.status : status // ignore: cast_nullable_to_non_nullable
as String,items: null == items ? _self.items : items // ignore: cast_nullable_to_non_nullable
as List<MenuItemView>,availability: null == availability ? _self.availability : availability // ignore: cast_nullable_to_non_nullable
as MenuAvailability,
  ));
}
/// Create a copy of BranchMenu
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$MenuAvailabilityCopyWith<$Res> get availability {
  
  return $MenuAvailabilityCopyWith<$Res>(_self.availability, (value) {
    return _then(_self.copyWith(availability: value));
  });
}
}


/// Adds pattern-matching-related methods to [BranchMenu].
extension BranchMenuPatterns on BranchMenu {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _BranchMenu value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _BranchMenu() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _BranchMenu value)  $default,){
final _that = this;
switch (_that) {
case _BranchMenu():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _BranchMenu value)?  $default,){
final _that = this;
switch (_that) {
case _BranchMenu() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String id,  String branchId,  String name,  String? description,  String? imageUrl,  String regularPrice,  String currency,  List<int> availableDays,  String startTime,  String endTime,  String status,  List<MenuItemView> items,  MenuAvailability availability)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _BranchMenu() when $default != null:
return $default(_that.id,_that.branchId,_that.name,_that.description,_that.imageUrl,_that.regularPrice,_that.currency,_that.availableDays,_that.startTime,_that.endTime,_that.status,_that.items,_that.availability);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String id,  String branchId,  String name,  String? description,  String? imageUrl,  String regularPrice,  String currency,  List<int> availableDays,  String startTime,  String endTime,  String status,  List<MenuItemView> items,  MenuAvailability availability)  $default,) {final _that = this;
switch (_that) {
case _BranchMenu():
return $default(_that.id,_that.branchId,_that.name,_that.description,_that.imageUrl,_that.regularPrice,_that.currency,_that.availableDays,_that.startTime,_that.endTime,_that.status,_that.items,_that.availability);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String id,  String branchId,  String name,  String? description,  String? imageUrl,  String regularPrice,  String currency,  List<int> availableDays,  String startTime,  String endTime,  String status,  List<MenuItemView> items,  MenuAvailability availability)?  $default,) {final _that = this;
switch (_that) {
case _BranchMenu() when $default != null:
return $default(_that.id,_that.branchId,_that.name,_that.description,_that.imageUrl,_that.regularPrice,_that.currency,_that.availableDays,_that.startTime,_that.endTime,_that.status,_that.items,_that.availability);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _BranchMenu implements BranchMenu {
  const _BranchMenu({required this.id, required this.branchId, required this.name, this.description, this.imageUrl, required this.regularPrice, required this.currency,  List<int> availableDays = const <int>[], required this.startTime, required this.endTime, required this.status,  List<MenuItemView> items = const <MenuItemView>[], required this.availability}): _availableDays = availableDays,_items = items;
  factory _BranchMenu.fromJson(Map<String, dynamic> json) => _$BranchMenuFromJson(json);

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
@override final  String status;
 final  List<MenuItemView> _items;
@override@JsonKey() List<MenuItemView> get items {
  if (_items is EqualUnmodifiableListView) return _items;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_items);
}

@override final  MenuAvailability availability;

/// Create a copy of BranchMenu
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$BranchMenuCopyWith<_BranchMenu> get copyWith => __$BranchMenuCopyWithImpl<_BranchMenu>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$BranchMenuToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _BranchMenu&&(identical(other.id, id) || other.id == id)&&(identical(other.branchId, branchId) || other.branchId == branchId)&&(identical(other.name, name) || other.name == name)&&(identical(other.description, description) || other.description == description)&&(identical(other.imageUrl, imageUrl) || other.imageUrl == imageUrl)&&(identical(other.regularPrice, regularPrice) || other.regularPrice == regularPrice)&&(identical(other.currency, currency) || other.currency == currency)&&const DeepCollectionEquality().equals(other.availableDays, _availableDays)&&(identical(other.startTime, startTime) || other.startTime == startTime)&&(identical(other.endTime, endTime) || other.endTime == endTime)&&(identical(other.status, status) || other.status == status)&&const DeepCollectionEquality().equals(other.items, _items)&&(identical(other.availability, availability) || other.availability == availability));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,id,branchId,name,description,imageUrl,regularPrice,currency,const DeepCollectionEquality().hash(_availableDays),startTime,endTime,status,const DeepCollectionEquality().hash(_items),availability);
}

@override
String toString() {
    return 'BranchMenu(id: $id, branchId: $branchId, name: $name, description: $description, imageUrl: $imageUrl, regularPrice: $regularPrice, currency: $currency, availableDays: $availableDays, startTime: $startTime, endTime: $endTime, status: $status, items: $items, availability: $availability)';
}


}

/// @nodoc
abstract mixin class _$BranchMenuCopyWith<$Res> implements $BranchMenuCopyWith<$Res> {
  factory _$BranchMenuCopyWith(_BranchMenu value, $Res Function(_BranchMenu) _then) = __$BranchMenuCopyWithImpl;
@override @useResult
$Res call({
 String id, String branchId, String name, String? description, String? imageUrl, String regularPrice, String currency, List<int> availableDays, String startTime, String endTime, String status, List<MenuItemView> items, MenuAvailability availability
});


@override $MenuAvailabilityCopyWith<$Res> get availability;

}
/// @nodoc
class __$BranchMenuCopyWithImpl<$Res>
    implements _$BranchMenuCopyWith<$Res> {
  __$BranchMenuCopyWithImpl(this._self, this._then);

  final _BranchMenu _self;
  final $Res Function(_BranchMenu) _then;

/// Create a copy of BranchMenu
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? branchId = null,Object? name = null,Object? description = freezed,Object? imageUrl = freezed,Object? regularPrice = null,Object? currency = null,Object? availableDays = null,Object? startTime = null,Object? endTime = null,Object? status = null,Object? items = null,Object? availability = null,}) {
  return _then(_BranchMenu(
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
as String,status: null == status ? _self.status : status // ignore: cast_nullable_to_non_nullable
as String,items: null == items ? _self._items : items // ignore: cast_nullable_to_non_nullable
as List<MenuItemView>,availability: null == availability ? _self.availability : availability // ignore: cast_nullable_to_non_nullable
as MenuAvailability,
  ));
}

/// Create a copy of BranchMenu
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$MenuAvailabilityCopyWith<$Res> get availability {
  
  return $MenuAvailabilityCopyWith<$Res>(_self.availability, (value) {
    return _then(_self.copyWith(availability: value));
  });
}
}

// dart format on
