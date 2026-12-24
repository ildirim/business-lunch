// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'subscription_models.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$Plan {

 String get id; String get name; String? get description; String get price; String get currency; int get durationMonths; int? get totalLunchLimit; int? get dailyLunchLimit; int? get monthlyLunchLimit; bool get isActive; int? get menuCount; List<PlanMenu> get menus;
/// Create a copy of Plan
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$PlanCopyWith<Plan> get copyWith => _$PlanCopyWithImpl<Plan>(this as Plan, _$identity);

  /// Serializes this Plan to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as Plan;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is Plan&&(identical(other.id, _this.id) || other.id == _this.id)&&(identical(other.name, _this.name) || other.name == _this.name)&&(identical(other.description, _this.description) || other.description == _this.description)&&(identical(other.price, _this.price) || other.price == _this.price)&&(identical(other.currency, _this.currency) || other.currency == _this.currency)&&(identical(other.durationMonths, _this.durationMonths) || other.durationMonths == _this.durationMonths)&&(identical(other.totalLunchLimit, _this.totalLunchLimit) || other.totalLunchLimit == _this.totalLunchLimit)&&(identical(other.dailyLunchLimit, _this.dailyLunchLimit) || other.dailyLunchLimit == _this.dailyLunchLimit)&&(identical(other.monthlyLunchLimit, _this.monthlyLunchLimit) || other.monthlyLunchLimit == _this.monthlyLunchLimit)&&(identical(other.isActive, _this.isActive) || other.isActive == _this.isActive)&&(identical(other.menuCount, _this.menuCount) || other.menuCount == _this.menuCount)&&const DeepCollectionEquality().equals(other.menus, _this.menus));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as Plan;
  return Object.hash(runtimeType,_this.id,_this.name,_this.description,_this.price,_this.currency,_this.durationMonths,_this.totalLunchLimit,_this.dailyLunchLimit,_this.monthlyLunchLimit,_this.isActive,_this.menuCount,const DeepCollectionEquality().hash(_this.menus));
}

@override
String toString() {
  final _this = this as Plan;
  return 'Plan(id: ${_this.id}, name: ${_this.name}, description: ${_this.description}, price: ${_this.price}, currency: ${_this.currency}, durationMonths: ${_this.durationMonths}, totalLunchLimit: ${_this.totalLunchLimit}, dailyLunchLimit: ${_this.dailyLunchLimit}, monthlyLunchLimit: ${_this.monthlyLunchLimit}, isActive: ${_this.isActive}, menuCount: ${_this.menuCount}, menus: ${_this.menus})';
}


}

/// @nodoc
abstract mixin class $PlanCopyWith<$Res>  {
  factory $PlanCopyWith(Plan value, $Res Function(Plan) _then) = _$PlanCopyWithImpl;
@useResult
$Res call({
 String id, String name, String? description, String price, String currency, int durationMonths, int? totalLunchLimit, int? dailyLunchLimit, int? monthlyLunchLimit, bool isActive, int? menuCount, List<PlanMenu> menus
});




}
/// @nodoc
class _$PlanCopyWithImpl<$Res>
    implements $PlanCopyWith<$Res> {
  _$PlanCopyWithImpl(this._self, this._then);

  final Plan _self;
  final $Res Function(Plan) _then;

/// Create a copy of Plan
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? name = null,Object? description = freezed,Object? price = null,Object? currency = null,Object? durationMonths = null,Object? totalLunchLimit = freezed,Object? dailyLunchLimit = freezed,Object? monthlyLunchLimit = freezed,Object? isActive = null,Object? menuCount = freezed,Object? menus = null,}) {
  return _then(Plan(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,name: null == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String,description: freezed == description ? _self.description : description // ignore: cast_nullable_to_non_nullable
as String?,price: null == price ? _self.price : price // ignore: cast_nullable_to_non_nullable
as String,currency: null == currency ? _self.currency : currency // ignore: cast_nullable_to_non_nullable
as String,durationMonths: null == durationMonths ? _self.durationMonths : durationMonths // ignore: cast_nullable_to_non_nullable
as int,totalLunchLimit: freezed == totalLunchLimit ? _self.totalLunchLimit : totalLunchLimit // ignore: cast_nullable_to_non_nullable
as int?,dailyLunchLimit: freezed == dailyLunchLimit ? _self.dailyLunchLimit : dailyLunchLimit // ignore: cast_nullable_to_non_nullable
as int?,monthlyLunchLimit: freezed == monthlyLunchLimit ? _self.monthlyLunchLimit : monthlyLunchLimit // ignore: cast_nullable_to_non_nullable
as int?,isActive: null == isActive ? _self.isActive : isActive // ignore: cast_nullable_to_non_nullable
as bool,menuCount: freezed == menuCount ? _self.menuCount : menuCount // ignore: cast_nullable_to_non_nullable
as int?,menus: null == menus ? _self.menus : menus // ignore: cast_nullable_to_non_nullable
as List<PlanMenu>,
  ));
}

}


/// Adds pattern-matching-related methods to [Plan].
extension PlanPatterns on Plan {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _Plan value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _Plan() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _Plan value)  $default,){
final _that = this;
switch (_that) {
case _Plan():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _Plan value)?  $default,){
final _that = this;
switch (_that) {
case _Plan() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String id,  String name,  String? description,  String price,  String currency,  int durationMonths,  int? totalLunchLimit,  int? dailyLunchLimit,  int? monthlyLunchLimit,  bool isActive,  int? menuCount,  List<PlanMenu> menus)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _Plan() when $default != null:
return $default(_that.id,_that.name,_that.description,_that.price,_that.currency,_that.durationMonths,_that.totalLunchLimit,_that.dailyLunchLimit,_that.monthlyLunchLimit,_that.isActive,_that.menuCount,_that.menus);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String id,  String name,  String? description,  String price,  String currency,  int durationMonths,  int? totalLunchLimit,  int? dailyLunchLimit,  int? monthlyLunchLimit,  bool isActive,  int? menuCount,  List<PlanMenu> menus)  $default,) {final _that = this;
switch (_that) {
case _Plan():
return $default(_that.id,_that.name,_that.description,_that.price,_that.currency,_that.durationMonths,_that.totalLunchLimit,_that.dailyLunchLimit,_that.monthlyLunchLimit,_that.isActive,_that.menuCount,_that.menus);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String id,  String name,  String? description,  String price,  String currency,  int durationMonths,  int? totalLunchLimit,  int? dailyLunchLimit,  int? monthlyLunchLimit,  bool isActive,  int? menuCount,  List<PlanMenu> menus)?  $default,) {final _that = this;
switch (_that) {
case _Plan() when $default != null:
return $default(_that.id,_that.name,_that.description,_that.price,_that.currency,_that.durationMonths,_that.totalLunchLimit,_that.dailyLunchLimit,_that.monthlyLunchLimit,_that.isActive,_that.menuCount,_that.menus);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _Plan implements Plan {
  const _Plan({required this.id, required this.name, this.description, required this.price, required this.currency, required this.durationMonths, this.totalLunchLimit, this.dailyLunchLimit, this.monthlyLunchLimit, this.isActive = true, this.menuCount,  List<PlanMenu> menus = const <PlanMenu>[]}): _menus = menus;
  factory _Plan.fromJson(Map<String, dynamic> json) => _$PlanFromJson(json);

@override final  String id;
@override final  String name;
@override final  String? description;
@override final  String price;
@override final  String currency;
@override final  int durationMonths;
@override final  int? totalLunchLimit;
@override final  int? dailyLunchLimit;
@override final  int? monthlyLunchLimit;
@override@JsonKey() final  bool isActive;
@override final  int? menuCount;
 final  List<PlanMenu> _menus;
@override@JsonKey() List<PlanMenu> get menus {
  if (_menus is EqualUnmodifiableListView) return _menus;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_menus);
}


/// Create a copy of Plan
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$PlanCopyWith<_Plan> get copyWith => __$PlanCopyWithImpl<_Plan>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$PlanToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _Plan&&(identical(other.id, id) || other.id == id)&&(identical(other.name, name) || other.name == name)&&(identical(other.description, description) || other.description == description)&&(identical(other.price, price) || other.price == price)&&(identical(other.currency, currency) || other.currency == currency)&&(identical(other.durationMonths, durationMonths) || other.durationMonths == durationMonths)&&(identical(other.totalLunchLimit, totalLunchLimit) || other.totalLunchLimit == totalLunchLimit)&&(identical(other.dailyLunchLimit, dailyLunchLimit) || other.dailyLunchLimit == dailyLunchLimit)&&(identical(other.monthlyLunchLimit, monthlyLunchLimit) || other.monthlyLunchLimit == monthlyLunchLimit)&&(identical(other.isActive, isActive) || other.isActive == isActive)&&(identical(other.menuCount, menuCount) || other.menuCount == menuCount)&&const DeepCollectionEquality().equals(other.menus, _menus));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,id,name,description,price,currency,durationMonths,totalLunchLimit,dailyLunchLimit,monthlyLunchLimit,isActive,menuCount,const DeepCollectionEquality().hash(_menus));
}

@override
String toString() {
    return 'Plan(id: $id, name: $name, description: $description, price: $price, currency: $currency, durationMonths: $durationMonths, totalLunchLimit: $totalLunchLimit, dailyLunchLimit: $dailyLunchLimit, monthlyLunchLimit: $monthlyLunchLimit, isActive: $isActive, menuCount: $menuCount, menus: $menus)';
}


}

/// @nodoc
abstract mixin class _$PlanCopyWith<$Res> implements $PlanCopyWith<$Res> {
  factory _$PlanCopyWith(_Plan value, $Res Function(_Plan) _then) = __$PlanCopyWithImpl;
@override @useResult
$Res call({
 String id, String name, String? description, String price, String currency, int durationMonths, int? totalLunchLimit, int? dailyLunchLimit, int? monthlyLunchLimit, bool isActive, int? menuCount, List<PlanMenu> menus
});




}
/// @nodoc
class __$PlanCopyWithImpl<$Res>
    implements _$PlanCopyWith<$Res> {
  __$PlanCopyWithImpl(this._self, this._then);

  final _Plan _self;
  final $Res Function(_Plan) _then;

/// Create a copy of Plan
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? name = null,Object? description = freezed,Object? price = null,Object? currency = null,Object? durationMonths = null,Object? totalLunchLimit = freezed,Object? dailyLunchLimit = freezed,Object? monthlyLunchLimit = freezed,Object? isActive = null,Object? menuCount = freezed,Object? menus = null,}) {
  return _then(_Plan(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,name: null == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String,description: freezed == description ? _self.description : description // ignore: cast_nullable_to_non_nullable
as String?,price: null == price ? _self.price : price // ignore: cast_nullable_to_non_nullable
as String,currency: null == currency ? _self.currency : currency // ignore: cast_nullable_to_non_nullable
as String,durationMonths: null == durationMonths ? _self.durationMonths : durationMonths // ignore: cast_nullable_to_non_nullable
as int,totalLunchLimit: freezed == totalLunchLimit ? _self.totalLunchLimit : totalLunchLimit // ignore: cast_nullable_to_non_nullable
as int?,dailyLunchLimit: freezed == dailyLunchLimit ? _self.dailyLunchLimit : dailyLunchLimit // ignore: cast_nullable_to_non_nullable
as int?,monthlyLunchLimit: freezed == monthlyLunchLimit ? _self.monthlyLunchLimit : monthlyLunchLimit // ignore: cast_nullable_to_non_nullable
as int?,isActive: null == isActive ? _self.isActive : isActive // ignore: cast_nullable_to_non_nullable
as bool,menuCount: freezed == menuCount ? _self.menuCount : menuCount // ignore: cast_nullable_to_non_nullable
as int?,menus: null == menus ? _self._menus : menus // ignore: cast_nullable_to_non_nullable
as List<PlanMenu>,
  ));
}


}


/// @nodoc
mixin _$PlanMenuRestaurant {

 String get id; String get name; String? get logoUrl;
/// Create a copy of PlanMenuRestaurant
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$PlanMenuRestaurantCopyWith<PlanMenuRestaurant> get copyWith => _$PlanMenuRestaurantCopyWithImpl<PlanMenuRestaurant>(this as PlanMenuRestaurant, _$identity);

  /// Serializes this PlanMenuRestaurant to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as PlanMenuRestaurant;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is PlanMenuRestaurant&&(identical(other.id, _this.id) || other.id == _this.id)&&(identical(other.name, _this.name) || other.name == _this.name)&&(identical(other.logoUrl, _this.logoUrl) || other.logoUrl == _this.logoUrl));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as PlanMenuRestaurant;
  return Object.hash(runtimeType,_this.id,_this.name,_this.logoUrl);
}

@override
String toString() {
  final _this = this as PlanMenuRestaurant;
  return 'PlanMenuRestaurant(id: ${_this.id}, name: ${_this.name}, logoUrl: ${_this.logoUrl})';
}


}

/// @nodoc
abstract mixin class $PlanMenuRestaurantCopyWith<$Res>  {
  factory $PlanMenuRestaurantCopyWith(PlanMenuRestaurant value, $Res Function(PlanMenuRestaurant) _then) = _$PlanMenuRestaurantCopyWithImpl;
@useResult
$Res call({
 String id, String name, String? logoUrl
});




}
/// @nodoc
class _$PlanMenuRestaurantCopyWithImpl<$Res>
    implements $PlanMenuRestaurantCopyWith<$Res> {
  _$PlanMenuRestaurantCopyWithImpl(this._self, this._then);

  final PlanMenuRestaurant _self;
  final $Res Function(PlanMenuRestaurant) _then;

/// Create a copy of PlanMenuRestaurant
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? name = null,Object? logoUrl = freezed,}) {
  return _then(PlanMenuRestaurant(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,name: null == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String,logoUrl: freezed == logoUrl ? _self.logoUrl : logoUrl // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}

}


/// Adds pattern-matching-related methods to [PlanMenuRestaurant].
extension PlanMenuRestaurantPatterns on PlanMenuRestaurant {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _PlanMenuRestaurant value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _PlanMenuRestaurant() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _PlanMenuRestaurant value)  $default,){
final _that = this;
switch (_that) {
case _PlanMenuRestaurant():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _PlanMenuRestaurant value)?  $default,){
final _that = this;
switch (_that) {
case _PlanMenuRestaurant() when $default != null:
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
case _PlanMenuRestaurant() when $default != null:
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
case _PlanMenuRestaurant():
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
case _PlanMenuRestaurant() when $default != null:
return $default(_that.id,_that.name,_that.logoUrl);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _PlanMenuRestaurant implements PlanMenuRestaurant {
  const _PlanMenuRestaurant({required this.id, required this.name, this.logoUrl});
  factory _PlanMenuRestaurant.fromJson(Map<String, dynamic> json) => _$PlanMenuRestaurantFromJson(json);

@override final  String id;
@override final  String name;
@override final  String? logoUrl;

/// Create a copy of PlanMenuRestaurant
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$PlanMenuRestaurantCopyWith<_PlanMenuRestaurant> get copyWith => __$PlanMenuRestaurantCopyWithImpl<_PlanMenuRestaurant>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$PlanMenuRestaurantToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _PlanMenuRestaurant&&(identical(other.id, id) || other.id == id)&&(identical(other.name, name) || other.name == name)&&(identical(other.logoUrl, logoUrl) || other.logoUrl == logoUrl));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,id,name,logoUrl);
}

@override
String toString() {
    return 'PlanMenuRestaurant(id: $id, name: $name, logoUrl: $logoUrl)';
}


}

/// @nodoc
abstract mixin class _$PlanMenuRestaurantCopyWith<$Res> implements $PlanMenuRestaurantCopyWith<$Res> {
  factory _$PlanMenuRestaurantCopyWith(_PlanMenuRestaurant value, $Res Function(_PlanMenuRestaurant) _then) = __$PlanMenuRestaurantCopyWithImpl;
@override @useResult
$Res call({
 String id, String name, String? logoUrl
});




}
/// @nodoc
class __$PlanMenuRestaurantCopyWithImpl<$Res>
    implements _$PlanMenuRestaurantCopyWith<$Res> {
  __$PlanMenuRestaurantCopyWithImpl(this._self, this._then);

  final _PlanMenuRestaurant _self;
  final $Res Function(_PlanMenuRestaurant) _then;

/// Create a copy of PlanMenuRestaurant
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? name = null,Object? logoUrl = freezed,}) {
  return _then(_PlanMenuRestaurant(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,name: null == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String,logoUrl: freezed == logoUrl ? _self.logoUrl : logoUrl // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}


}


/// @nodoc
mixin _$PlanMenuBranch {

 String get id; String get name; String get city; PlanMenuRestaurant get restaurant;
/// Create a copy of PlanMenuBranch
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$PlanMenuBranchCopyWith<PlanMenuBranch> get copyWith => _$PlanMenuBranchCopyWithImpl<PlanMenuBranch>(this as PlanMenuBranch, _$identity);

  /// Serializes this PlanMenuBranch to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as PlanMenuBranch;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is PlanMenuBranch&&(identical(other.id, _this.id) || other.id == _this.id)&&(identical(other.name, _this.name) || other.name == _this.name)&&(identical(other.city, _this.city) || other.city == _this.city)&&(identical(other.restaurant, _this.restaurant) || other.restaurant == _this.restaurant));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as PlanMenuBranch;
  return Object.hash(runtimeType,_this.id,_this.name,_this.city,_this.restaurant);
}

@override
String toString() {
  final _this = this as PlanMenuBranch;
  return 'PlanMenuBranch(id: ${_this.id}, name: ${_this.name}, city: ${_this.city}, restaurant: ${_this.restaurant})';
}


}

/// @nodoc
abstract mixin class $PlanMenuBranchCopyWith<$Res>  {
  factory $PlanMenuBranchCopyWith(PlanMenuBranch value, $Res Function(PlanMenuBranch) _then) = _$PlanMenuBranchCopyWithImpl;
@useResult
$Res call({
 String id, String name, String city, PlanMenuRestaurant restaurant
});


$PlanMenuRestaurantCopyWith<$Res> get restaurant;

}
/// @nodoc
class _$PlanMenuBranchCopyWithImpl<$Res>
    implements $PlanMenuBranchCopyWith<$Res> {
  _$PlanMenuBranchCopyWithImpl(this._self, this._then);

  final PlanMenuBranch _self;
  final $Res Function(PlanMenuBranch) _then;

/// Create a copy of PlanMenuBranch
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? name = null,Object? city = null,Object? restaurant = null,}) {
  return _then(PlanMenuBranch(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,name: null == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String,city: null == city ? _self.city : city // ignore: cast_nullable_to_non_nullable
as String,restaurant: null == restaurant ? _self.restaurant : restaurant // ignore: cast_nullable_to_non_nullable
as PlanMenuRestaurant,
  ));
}
/// Create a copy of PlanMenuBranch
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$PlanMenuRestaurantCopyWith<$Res> get restaurant {
  
  return $PlanMenuRestaurantCopyWith<$Res>(_self.restaurant, (value) {
    return _then(_self.copyWith(restaurant: value));
  });
}
}


/// Adds pattern-matching-related methods to [PlanMenuBranch].
extension PlanMenuBranchPatterns on PlanMenuBranch {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _PlanMenuBranch value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _PlanMenuBranch() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _PlanMenuBranch value)  $default,){
final _that = this;
switch (_that) {
case _PlanMenuBranch():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _PlanMenuBranch value)?  $default,){
final _that = this;
switch (_that) {
case _PlanMenuBranch() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String id,  String name,  String city,  PlanMenuRestaurant restaurant)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _PlanMenuBranch() when $default != null:
return $default(_that.id,_that.name,_that.city,_that.restaurant);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String id,  String name,  String city,  PlanMenuRestaurant restaurant)  $default,) {final _that = this;
switch (_that) {
case _PlanMenuBranch():
return $default(_that.id,_that.name,_that.city,_that.restaurant);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String id,  String name,  String city,  PlanMenuRestaurant restaurant)?  $default,) {final _that = this;
switch (_that) {
case _PlanMenuBranch() when $default != null:
return $default(_that.id,_that.name,_that.city,_that.restaurant);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _PlanMenuBranch implements PlanMenuBranch {
  const _PlanMenuBranch({required this.id, required this.name, required this.city, required this.restaurant});
  factory _PlanMenuBranch.fromJson(Map<String, dynamic> json) => _$PlanMenuBranchFromJson(json);

@override final  String id;
@override final  String name;
@override final  String city;
@override final  PlanMenuRestaurant restaurant;

/// Create a copy of PlanMenuBranch
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$PlanMenuBranchCopyWith<_PlanMenuBranch> get copyWith => __$PlanMenuBranchCopyWithImpl<_PlanMenuBranch>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$PlanMenuBranchToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _PlanMenuBranch&&(identical(other.id, id) || other.id == id)&&(identical(other.name, name) || other.name == name)&&(identical(other.city, city) || other.city == city)&&(identical(other.restaurant, restaurant) || other.restaurant == restaurant));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,id,name,city,restaurant);
}

@override
String toString() {
    return 'PlanMenuBranch(id: $id, name: $name, city: $city, restaurant: $restaurant)';
}


}

/// @nodoc
abstract mixin class _$PlanMenuBranchCopyWith<$Res> implements $PlanMenuBranchCopyWith<$Res> {
  factory _$PlanMenuBranchCopyWith(_PlanMenuBranch value, $Res Function(_PlanMenuBranch) _then) = __$PlanMenuBranchCopyWithImpl;
@override @useResult
$Res call({
 String id, String name, String city, PlanMenuRestaurant restaurant
});


@override $PlanMenuRestaurantCopyWith<$Res> get restaurant;

}
/// @nodoc
class __$PlanMenuBranchCopyWithImpl<$Res>
    implements _$PlanMenuBranchCopyWith<$Res> {
  __$PlanMenuBranchCopyWithImpl(this._self, this._then);

  final _PlanMenuBranch _self;
  final $Res Function(_PlanMenuBranch) _then;

/// Create a copy of PlanMenuBranch
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? name = null,Object? city = null,Object? restaurant = null,}) {
  return _then(_PlanMenuBranch(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,name: null == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String,city: null == city ? _self.city : city // ignore: cast_nullable_to_non_nullable
as String,restaurant: null == restaurant ? _self.restaurant : restaurant // ignore: cast_nullable_to_non_nullable
as PlanMenuRestaurant,
  ));
}

/// Create a copy of PlanMenuBranch
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$PlanMenuRestaurantCopyWith<$Res> get restaurant {
  
  return $PlanMenuRestaurantCopyWith<$Res>(_self.restaurant, (value) {
    return _then(_self.copyWith(restaurant: value));
  });
}
}


/// @nodoc
mixin _$PlanMenu {

 String get id; String get name; String? get description; String? get imageUrl; String get regularPrice; String get currency; PlanMenuBranch get branch;
/// Create a copy of PlanMenu
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$PlanMenuCopyWith<PlanMenu> get copyWith => _$PlanMenuCopyWithImpl<PlanMenu>(this as PlanMenu, _$identity);

  /// Serializes this PlanMenu to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as PlanMenu;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is PlanMenu&&(identical(other.id, _this.id) || other.id == _this.id)&&(identical(other.name, _this.name) || other.name == _this.name)&&(identical(other.description, _this.description) || other.description == _this.description)&&(identical(other.imageUrl, _this.imageUrl) || other.imageUrl == _this.imageUrl)&&(identical(other.regularPrice, _this.regularPrice) || other.regularPrice == _this.regularPrice)&&(identical(other.currency, _this.currency) || other.currency == _this.currency)&&(identical(other.branch, _this.branch) || other.branch == _this.branch));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as PlanMenu;
  return Object.hash(runtimeType,_this.id,_this.name,_this.description,_this.imageUrl,_this.regularPrice,_this.currency,_this.branch);
}

@override
String toString() {
  final _this = this as PlanMenu;
  return 'PlanMenu(id: ${_this.id}, name: ${_this.name}, description: ${_this.description}, imageUrl: ${_this.imageUrl}, regularPrice: ${_this.regularPrice}, currency: ${_this.currency}, branch: ${_this.branch})';
}


}

/// @nodoc
abstract mixin class $PlanMenuCopyWith<$Res>  {
  factory $PlanMenuCopyWith(PlanMenu value, $Res Function(PlanMenu) _then) = _$PlanMenuCopyWithImpl;
@useResult
$Res call({
 String id, String name, String? description, String? imageUrl, String regularPrice, String currency, PlanMenuBranch branch
});


$PlanMenuBranchCopyWith<$Res> get branch;

}
/// @nodoc
class _$PlanMenuCopyWithImpl<$Res>
    implements $PlanMenuCopyWith<$Res> {
  _$PlanMenuCopyWithImpl(this._self, this._then);

  final PlanMenu _self;
  final $Res Function(PlanMenu) _then;

/// Create a copy of PlanMenu
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? name = null,Object? description = freezed,Object? imageUrl = freezed,Object? regularPrice = null,Object? currency = null,Object? branch = null,}) {
  return _then(PlanMenu(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,name: null == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String,description: freezed == description ? _self.description : description // ignore: cast_nullable_to_non_nullable
as String?,imageUrl: freezed == imageUrl ? _self.imageUrl : imageUrl // ignore: cast_nullable_to_non_nullable
as String?,regularPrice: null == regularPrice ? _self.regularPrice : regularPrice // ignore: cast_nullable_to_non_nullable
as String,currency: null == currency ? _self.currency : currency // ignore: cast_nullable_to_non_nullable
as String,branch: null == branch ? _self.branch : branch // ignore: cast_nullable_to_non_nullable
as PlanMenuBranch,
  ));
}
/// Create a copy of PlanMenu
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$PlanMenuBranchCopyWith<$Res> get branch {
  
  return $PlanMenuBranchCopyWith<$Res>(_self.branch, (value) {
    return _then(_self.copyWith(branch: value));
  });
}
}


/// Adds pattern-matching-related methods to [PlanMenu].
extension PlanMenuPatterns on PlanMenu {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _PlanMenu value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _PlanMenu() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _PlanMenu value)  $default,){
final _that = this;
switch (_that) {
case _PlanMenu():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _PlanMenu value)?  $default,){
final _that = this;
switch (_that) {
case _PlanMenu() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String id,  String name,  String? description,  String? imageUrl,  String regularPrice,  String currency,  PlanMenuBranch branch)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _PlanMenu() when $default != null:
return $default(_that.id,_that.name,_that.description,_that.imageUrl,_that.regularPrice,_that.currency,_that.branch);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String id,  String name,  String? description,  String? imageUrl,  String regularPrice,  String currency,  PlanMenuBranch branch)  $default,) {final _that = this;
switch (_that) {
case _PlanMenu():
return $default(_that.id,_that.name,_that.description,_that.imageUrl,_that.regularPrice,_that.currency,_that.branch);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String id,  String name,  String? description,  String? imageUrl,  String regularPrice,  String currency,  PlanMenuBranch branch)?  $default,) {final _that = this;
switch (_that) {
case _PlanMenu() when $default != null:
return $default(_that.id,_that.name,_that.description,_that.imageUrl,_that.regularPrice,_that.currency,_that.branch);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _PlanMenu implements PlanMenu {
  const _PlanMenu({required this.id, required this.name, this.description, this.imageUrl, required this.regularPrice, required this.currency, required this.branch});
  factory _PlanMenu.fromJson(Map<String, dynamic> json) => _$PlanMenuFromJson(json);

@override final  String id;
@override final  String name;
@override final  String? description;
@override final  String? imageUrl;
@override final  String regularPrice;
@override final  String currency;
@override final  PlanMenuBranch branch;

/// Create a copy of PlanMenu
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$PlanMenuCopyWith<_PlanMenu> get copyWith => __$PlanMenuCopyWithImpl<_PlanMenu>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$PlanMenuToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _PlanMenu&&(identical(other.id, id) || other.id == id)&&(identical(other.name, name) || other.name == name)&&(identical(other.description, description) || other.description == description)&&(identical(other.imageUrl, imageUrl) || other.imageUrl == imageUrl)&&(identical(other.regularPrice, regularPrice) || other.regularPrice == regularPrice)&&(identical(other.currency, currency) || other.currency == currency)&&(identical(other.branch, branch) || other.branch == branch));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,id,name,description,imageUrl,regularPrice,currency,branch);
}

@override
String toString() {
    return 'PlanMenu(id: $id, name: $name, description: $description, imageUrl: $imageUrl, regularPrice: $regularPrice, currency: $currency, branch: $branch)';
}


}

/// @nodoc
abstract mixin class _$PlanMenuCopyWith<$Res> implements $PlanMenuCopyWith<$Res> {
  factory _$PlanMenuCopyWith(_PlanMenu value, $Res Function(_PlanMenu) _then) = __$PlanMenuCopyWithImpl;
@override @useResult
$Res call({
 String id, String name, String? description, String? imageUrl, String regularPrice, String currency, PlanMenuBranch branch
});


@override $PlanMenuBranchCopyWith<$Res> get branch;

}
/// @nodoc
class __$PlanMenuCopyWithImpl<$Res>
    implements _$PlanMenuCopyWith<$Res> {
  __$PlanMenuCopyWithImpl(this._self, this._then);

  final _PlanMenu _self;
  final $Res Function(_PlanMenu) _then;

/// Create a copy of PlanMenu
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? name = null,Object? description = freezed,Object? imageUrl = freezed,Object? regularPrice = null,Object? currency = null,Object? branch = null,}) {
  return _then(_PlanMenu(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,name: null == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String,description: freezed == description ? _self.description : description // ignore: cast_nullable_to_non_nullable
as String?,imageUrl: freezed == imageUrl ? _self.imageUrl : imageUrl // ignore: cast_nullable_to_non_nullable
as String?,regularPrice: null == regularPrice ? _self.regularPrice : regularPrice // ignore: cast_nullable_to_non_nullable
as String,currency: null == currency ? _self.currency : currency // ignore: cast_nullable_to_non_nullable
as String,branch: null == branch ? _self.branch : branch // ignore: cast_nullable_to_non_nullable
as PlanMenuBranch,
  ));
}

/// Create a copy of PlanMenu
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$PlanMenuBranchCopyWith<$Res> get branch {
  
  return $PlanMenuBranchCopyWith<$Res>(_self.branch, (value) {
    return _then(_self.copyWith(branch: value));
  });
}
}


/// @nodoc
mixin _$Remaining {

 int? get today; int? get thisMonth; int? get total;
/// Create a copy of Remaining
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$RemainingCopyWith<Remaining> get copyWith => _$RemainingCopyWithImpl<Remaining>(this as Remaining, _$identity);

  /// Serializes this Remaining to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as Remaining;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is Remaining&&(identical(other.today, _this.today) || other.today == _this.today)&&(identical(other.thisMonth, _this.thisMonth) || other.thisMonth == _this.thisMonth)&&(identical(other.total, _this.total) || other.total == _this.total));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as Remaining;
  return Object.hash(runtimeType,_this.today,_this.thisMonth,_this.total);
}

@override
String toString() {
  final _this = this as Remaining;
  return 'Remaining(today: ${_this.today}, thisMonth: ${_this.thisMonth}, total: ${_this.total})';
}


}

/// @nodoc
abstract mixin class $RemainingCopyWith<$Res>  {
  factory $RemainingCopyWith(Remaining value, $Res Function(Remaining) _then) = _$RemainingCopyWithImpl;
@useResult
$Res call({
 int? today, int? thisMonth, int? total
});




}
/// @nodoc
class _$RemainingCopyWithImpl<$Res>
    implements $RemainingCopyWith<$Res> {
  _$RemainingCopyWithImpl(this._self, this._then);

  final Remaining _self;
  final $Res Function(Remaining) _then;

/// Create a copy of Remaining
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? today = freezed,Object? thisMonth = freezed,Object? total = freezed,}) {
  return _then(Remaining(
today: freezed == today ? _self.today : today // ignore: cast_nullable_to_non_nullable
as int?,thisMonth: freezed == thisMonth ? _self.thisMonth : thisMonth // ignore: cast_nullable_to_non_nullable
as int?,total: freezed == total ? _self.total : total // ignore: cast_nullable_to_non_nullable
as int?,
  ));
}

}


/// Adds pattern-matching-related methods to [Remaining].
extension RemainingPatterns on Remaining {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _Remaining value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _Remaining() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _Remaining value)  $default,){
final _that = this;
switch (_that) {
case _Remaining():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _Remaining value)?  $default,){
final _that = this;
switch (_that) {
case _Remaining() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( int? today,  int? thisMonth,  int? total)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _Remaining() when $default != null:
return $default(_that.today,_that.thisMonth,_that.total);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( int? today,  int? thisMonth,  int? total)  $default,) {final _that = this;
switch (_that) {
case _Remaining():
return $default(_that.today,_that.thisMonth,_that.total);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( int? today,  int? thisMonth,  int? total)?  $default,) {final _that = this;
switch (_that) {
case _Remaining() when $default != null:
return $default(_that.today,_that.thisMonth,_that.total);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _Remaining implements Remaining {
  const _Remaining({this.today, this.thisMonth, this.total});
  factory _Remaining.fromJson(Map<String, dynamic> json) => _$RemainingFromJson(json);

@override final  int? today;
@override final  int? thisMonth;
@override final  int? total;

/// Create a copy of Remaining
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$RemainingCopyWith<_Remaining> get copyWith => __$RemainingCopyWithImpl<_Remaining>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$RemainingToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _Remaining&&(identical(other.today, today) || other.today == today)&&(identical(other.thisMonth, thisMonth) || other.thisMonth == thisMonth)&&(identical(other.total, total) || other.total == total));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,today,thisMonth,total);
}

@override
String toString() {
    return 'Remaining(today: $today, thisMonth: $thisMonth, total: $total)';
}


}

/// @nodoc
abstract mixin class _$RemainingCopyWith<$Res> implements $RemainingCopyWith<$Res> {
  factory _$RemainingCopyWith(_Remaining value, $Res Function(_Remaining) _then) = __$RemainingCopyWithImpl;
@override @useResult
$Res call({
 int? today, int? thisMonth, int? total
});




}
/// @nodoc
class __$RemainingCopyWithImpl<$Res>
    implements _$RemainingCopyWith<$Res> {
  __$RemainingCopyWithImpl(this._self, this._then);

  final _Remaining _self;
  final $Res Function(_Remaining) _then;

/// Create a copy of Remaining
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? today = freezed,Object? thisMonth = freezed,Object? total = freezed,}) {
  return _then(_Remaining(
today: freezed == today ? _self.today : today // ignore: cast_nullable_to_non_nullable
as int?,thisMonth: freezed == thisMonth ? _self.thisMonth : thisMonth // ignore: cast_nullable_to_non_nullable
as int?,total: freezed == total ? _self.total : total // ignore: cast_nullable_to_non_nullable
as int?,
  ));
}


}


/// @nodoc
mixin _$Usage {

 int get todayUtc; int get thisMonth; int get total; Remaining get remaining;
/// Create a copy of Usage
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$UsageCopyWith<Usage> get copyWith => _$UsageCopyWithImpl<Usage>(this as Usage, _$identity);

  /// Serializes this Usage to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as Usage;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is Usage&&(identical(other.todayUtc, _this.todayUtc) || other.todayUtc == _this.todayUtc)&&(identical(other.thisMonth, _this.thisMonth) || other.thisMonth == _this.thisMonth)&&(identical(other.total, _this.total) || other.total == _this.total)&&(identical(other.remaining, _this.remaining) || other.remaining == _this.remaining));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as Usage;
  return Object.hash(runtimeType,_this.todayUtc,_this.thisMonth,_this.total,_this.remaining);
}

@override
String toString() {
  final _this = this as Usage;
  return 'Usage(todayUtc: ${_this.todayUtc}, thisMonth: ${_this.thisMonth}, total: ${_this.total}, remaining: ${_this.remaining})';
}


}

/// @nodoc
abstract mixin class $UsageCopyWith<$Res>  {
  factory $UsageCopyWith(Usage value, $Res Function(Usage) _then) = _$UsageCopyWithImpl;
@useResult
$Res call({
 int todayUtc, int thisMonth, int total, Remaining remaining
});


$RemainingCopyWith<$Res> get remaining;

}
/// @nodoc
class _$UsageCopyWithImpl<$Res>
    implements $UsageCopyWith<$Res> {
  _$UsageCopyWithImpl(this._self, this._then);

  final Usage _self;
  final $Res Function(Usage) _then;

/// Create a copy of Usage
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? todayUtc = null,Object? thisMonth = null,Object? total = null,Object? remaining = null,}) {
  return _then(Usage(
todayUtc: null == todayUtc ? _self.todayUtc : todayUtc // ignore: cast_nullable_to_non_nullable
as int,thisMonth: null == thisMonth ? _self.thisMonth : thisMonth // ignore: cast_nullable_to_non_nullable
as int,total: null == total ? _self.total : total // ignore: cast_nullable_to_non_nullable
as int,remaining: null == remaining ? _self.remaining : remaining // ignore: cast_nullable_to_non_nullable
as Remaining,
  ));
}
/// Create a copy of Usage
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$RemainingCopyWith<$Res> get remaining {
  
  return $RemainingCopyWith<$Res>(_self.remaining, (value) {
    return _then(_self.copyWith(remaining: value));
  });
}
}


/// Adds pattern-matching-related methods to [Usage].
extension UsagePatterns on Usage {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _Usage value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _Usage() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _Usage value)  $default,){
final _that = this;
switch (_that) {
case _Usage():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _Usage value)?  $default,){
final _that = this;
switch (_that) {
case _Usage() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( int todayUtc,  int thisMonth,  int total,  Remaining remaining)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _Usage() when $default != null:
return $default(_that.todayUtc,_that.thisMonth,_that.total,_that.remaining);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( int todayUtc,  int thisMonth,  int total,  Remaining remaining)  $default,) {final _that = this;
switch (_that) {
case _Usage():
return $default(_that.todayUtc,_that.thisMonth,_that.total,_that.remaining);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( int todayUtc,  int thisMonth,  int total,  Remaining remaining)?  $default,) {final _that = this;
switch (_that) {
case _Usage() when $default != null:
return $default(_that.todayUtc,_that.thisMonth,_that.total,_that.remaining);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _Usage implements Usage {
  const _Usage({required this.todayUtc, required this.thisMonth, required this.total, required this.remaining});
  factory _Usage.fromJson(Map<String, dynamic> json) => _$UsageFromJson(json);

@override final  int todayUtc;
@override final  int thisMonth;
@override final  int total;
@override final  Remaining remaining;

/// Create a copy of Usage
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$UsageCopyWith<_Usage> get copyWith => __$UsageCopyWithImpl<_Usage>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$UsageToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _Usage&&(identical(other.todayUtc, todayUtc) || other.todayUtc == todayUtc)&&(identical(other.thisMonth, thisMonth) || other.thisMonth == thisMonth)&&(identical(other.total, total) || other.total == total)&&(identical(other.remaining, remaining) || other.remaining == remaining));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,todayUtc,thisMonth,total,remaining);
}

@override
String toString() {
    return 'Usage(todayUtc: $todayUtc, thisMonth: $thisMonth, total: $total, remaining: $remaining)';
}


}

/// @nodoc
abstract mixin class _$UsageCopyWith<$Res> implements $UsageCopyWith<$Res> {
  factory _$UsageCopyWith(_Usage value, $Res Function(_Usage) _then) = __$UsageCopyWithImpl;
@override @useResult
$Res call({
 int todayUtc, int thisMonth, int total, Remaining remaining
});


@override $RemainingCopyWith<$Res> get remaining;

}
/// @nodoc
class __$UsageCopyWithImpl<$Res>
    implements _$UsageCopyWith<$Res> {
  __$UsageCopyWithImpl(this._self, this._then);

  final _Usage _self;
  final $Res Function(_Usage) _then;

/// Create a copy of Usage
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? todayUtc = null,Object? thisMonth = null,Object? total = null,Object? remaining = null,}) {
  return _then(_Usage(
todayUtc: null == todayUtc ? _self.todayUtc : todayUtc // ignore: cast_nullable_to_non_nullable
as int,thisMonth: null == thisMonth ? _self.thisMonth : thisMonth // ignore: cast_nullable_to_non_nullable
as int,total: null == total ? _self.total : total // ignore: cast_nullable_to_non_nullable
as int,remaining: null == remaining ? _self.remaining : remaining // ignore: cast_nullable_to_non_nullable
as Remaining,
  ));
}

/// Create a copy of Usage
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
mixin _$Payment {

 String get id; String? get subscriptionId; String? get provider; String? get providerReference; String get status; String get amount; String get currency; String get refundedAmount; String? get checkoutUrl; String? get failureReason; DateTime? get paidAt; DateTime? get createdAt;
/// Create a copy of Payment
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$PaymentCopyWith<Payment> get copyWith => _$PaymentCopyWithImpl<Payment>(this as Payment, _$identity);

  /// Serializes this Payment to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as Payment;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is Payment&&(identical(other.id, _this.id) || other.id == _this.id)&&(identical(other.subscriptionId, _this.subscriptionId) || other.subscriptionId == _this.subscriptionId)&&(identical(other.provider, _this.provider) || other.provider == _this.provider)&&(identical(other.providerReference, _this.providerReference) || other.providerReference == _this.providerReference)&&(identical(other.status, _this.status) || other.status == _this.status)&&(identical(other.amount, _this.amount) || other.amount == _this.amount)&&(identical(other.currency, _this.currency) || other.currency == _this.currency)&&(identical(other.refundedAmount, _this.refundedAmount) || other.refundedAmount == _this.refundedAmount)&&(identical(other.checkoutUrl, _this.checkoutUrl) || other.checkoutUrl == _this.checkoutUrl)&&(identical(other.failureReason, _this.failureReason) || other.failureReason == _this.failureReason)&&(identical(other.paidAt, _this.paidAt) || other.paidAt == _this.paidAt)&&(identical(other.createdAt, _this.createdAt) || other.createdAt == _this.createdAt));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as Payment;
  return Object.hash(runtimeType,_this.id,_this.subscriptionId,_this.provider,_this.providerReference,_this.status,_this.amount,_this.currency,_this.refundedAmount,_this.checkoutUrl,_this.failureReason,_this.paidAt,_this.createdAt);
}

@override
String toString() {
  final _this = this as Payment;
  return 'Payment(id: ${_this.id}, subscriptionId: ${_this.subscriptionId}, provider: ${_this.provider}, providerReference: ${_this.providerReference}, status: ${_this.status}, amount: ${_this.amount}, currency: ${_this.currency}, refundedAmount: ${_this.refundedAmount}, checkoutUrl: ${_this.checkoutUrl}, failureReason: ${_this.failureReason}, paidAt: ${_this.paidAt}, createdAt: ${_this.createdAt})';
}


}

/// @nodoc
abstract mixin class $PaymentCopyWith<$Res>  {
  factory $PaymentCopyWith(Payment value, $Res Function(Payment) _then) = _$PaymentCopyWithImpl;
@useResult
$Res call({
 String id, String? subscriptionId, String? provider, String? providerReference, String status, String amount, String currency, String refundedAmount, String? checkoutUrl, String? failureReason, DateTime? paidAt, DateTime? createdAt
});




}
/// @nodoc
class _$PaymentCopyWithImpl<$Res>
    implements $PaymentCopyWith<$Res> {
  _$PaymentCopyWithImpl(this._self, this._then);

  final Payment _self;
  final $Res Function(Payment) _then;

/// Create a copy of Payment
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? subscriptionId = freezed,Object? provider = freezed,Object? providerReference = freezed,Object? status = null,Object? amount = null,Object? currency = null,Object? refundedAmount = null,Object? checkoutUrl = freezed,Object? failureReason = freezed,Object? paidAt = freezed,Object? createdAt = freezed,}) {
  return _then(Payment(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,subscriptionId: freezed == subscriptionId ? _self.subscriptionId : subscriptionId // ignore: cast_nullable_to_non_nullable
as String?,provider: freezed == provider ? _self.provider : provider // ignore: cast_nullable_to_non_nullable
as String?,providerReference: freezed == providerReference ? _self.providerReference : providerReference // ignore: cast_nullable_to_non_nullable
as String?,status: null == status ? _self.status : status // ignore: cast_nullable_to_non_nullable
as String,amount: null == amount ? _self.amount : amount // ignore: cast_nullable_to_non_nullable
as String,currency: null == currency ? _self.currency : currency // ignore: cast_nullable_to_non_nullable
as String,refundedAmount: null == refundedAmount ? _self.refundedAmount : refundedAmount // ignore: cast_nullable_to_non_nullable
as String,checkoutUrl: freezed == checkoutUrl ? _self.checkoutUrl : checkoutUrl // ignore: cast_nullable_to_non_nullable
as String?,failureReason: freezed == failureReason ? _self.failureReason : failureReason // ignore: cast_nullable_to_non_nullable
as String?,paidAt: freezed == paidAt ? _self.paidAt : paidAt // ignore: cast_nullable_to_non_nullable
as DateTime?,createdAt: freezed == createdAt ? _self.createdAt : createdAt // ignore: cast_nullable_to_non_nullable
as DateTime?,
  ));
}

}


/// Adds pattern-matching-related methods to [Payment].
extension PaymentPatterns on Payment {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _Payment value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _Payment() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _Payment value)  $default,){
final _that = this;
switch (_that) {
case _Payment():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _Payment value)?  $default,){
final _that = this;
switch (_that) {
case _Payment() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String id,  String? subscriptionId,  String? provider,  String? providerReference,  String status,  String amount,  String currency,  String refundedAmount,  String? checkoutUrl,  String? failureReason,  DateTime? paidAt,  DateTime? createdAt)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _Payment() when $default != null:
return $default(_that.id,_that.subscriptionId,_that.provider,_that.providerReference,_that.status,_that.amount,_that.currency,_that.refundedAmount,_that.checkoutUrl,_that.failureReason,_that.paidAt,_that.createdAt);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String id,  String? subscriptionId,  String? provider,  String? providerReference,  String status,  String amount,  String currency,  String refundedAmount,  String? checkoutUrl,  String? failureReason,  DateTime? paidAt,  DateTime? createdAt)  $default,) {final _that = this;
switch (_that) {
case _Payment():
return $default(_that.id,_that.subscriptionId,_that.provider,_that.providerReference,_that.status,_that.amount,_that.currency,_that.refundedAmount,_that.checkoutUrl,_that.failureReason,_that.paidAt,_that.createdAt);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String id,  String? subscriptionId,  String? provider,  String? providerReference,  String status,  String amount,  String currency,  String refundedAmount,  String? checkoutUrl,  String? failureReason,  DateTime? paidAt,  DateTime? createdAt)?  $default,) {final _that = this;
switch (_that) {
case _Payment() when $default != null:
return $default(_that.id,_that.subscriptionId,_that.provider,_that.providerReference,_that.status,_that.amount,_that.currency,_that.refundedAmount,_that.checkoutUrl,_that.failureReason,_that.paidAt,_that.createdAt);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _Payment extends Payment {
  const _Payment({required this.id, this.subscriptionId, this.provider, this.providerReference, required this.status, required this.amount, required this.currency, this.refundedAmount = '0', this.checkoutUrl, this.failureReason, this.paidAt, this.createdAt}): super._();
  factory _Payment.fromJson(Map<String, dynamic> json) => _$PaymentFromJson(json);

@override final  String id;
@override final  String? subscriptionId;
@override final  String? provider;
@override final  String? providerReference;
@override final  String status;
@override final  String amount;
@override final  String currency;
@override@JsonKey() final  String refundedAmount;
@override final  String? checkoutUrl;
@override final  String? failureReason;
@override final  DateTime? paidAt;
@override final  DateTime? createdAt;

/// Create a copy of Payment
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$PaymentCopyWith<_Payment> get copyWith => __$PaymentCopyWithImpl<_Payment>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$PaymentToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _Payment&&(identical(other.id, id) || other.id == id)&&(identical(other.subscriptionId, subscriptionId) || other.subscriptionId == subscriptionId)&&(identical(other.provider, provider) || other.provider == provider)&&(identical(other.providerReference, providerReference) || other.providerReference == providerReference)&&(identical(other.status, status) || other.status == status)&&(identical(other.amount, amount) || other.amount == amount)&&(identical(other.currency, currency) || other.currency == currency)&&(identical(other.refundedAmount, refundedAmount) || other.refundedAmount == refundedAmount)&&(identical(other.checkoutUrl, checkoutUrl) || other.checkoutUrl == checkoutUrl)&&(identical(other.failureReason, failureReason) || other.failureReason == failureReason)&&(identical(other.paidAt, paidAt) || other.paidAt == paidAt)&&(identical(other.createdAt, createdAt) || other.createdAt == createdAt));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,id,subscriptionId,provider,providerReference,status,amount,currency,refundedAmount,checkoutUrl,failureReason,paidAt,createdAt);
}

@override
String toString() {
    return 'Payment(id: $id, subscriptionId: $subscriptionId, provider: $provider, providerReference: $providerReference, status: $status, amount: $amount, currency: $currency, refundedAmount: $refundedAmount, checkoutUrl: $checkoutUrl, failureReason: $failureReason, paidAt: $paidAt, createdAt: $createdAt)';
}


}

/// @nodoc
abstract mixin class _$PaymentCopyWith<$Res> implements $PaymentCopyWith<$Res> {
  factory _$PaymentCopyWith(_Payment value, $Res Function(_Payment) _then) = __$PaymentCopyWithImpl;
@override @useResult
$Res call({
 String id, String? subscriptionId, String? provider, String? providerReference, String status, String amount, String currency, String refundedAmount, String? checkoutUrl, String? failureReason, DateTime? paidAt, DateTime? createdAt
});




}
/// @nodoc
class __$PaymentCopyWithImpl<$Res>
    implements _$PaymentCopyWith<$Res> {
  __$PaymentCopyWithImpl(this._self, this._then);

  final _Payment _self;
  final $Res Function(_Payment) _then;

/// Create a copy of Payment
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? subscriptionId = freezed,Object? provider = freezed,Object? providerReference = freezed,Object? status = null,Object? amount = null,Object? currency = null,Object? refundedAmount = null,Object? checkoutUrl = freezed,Object? failureReason = freezed,Object? paidAt = freezed,Object? createdAt = freezed,}) {
  return _then(_Payment(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,subscriptionId: freezed == subscriptionId ? _self.subscriptionId : subscriptionId // ignore: cast_nullable_to_non_nullable
as String?,provider: freezed == provider ? _self.provider : provider // ignore: cast_nullable_to_non_nullable
as String?,providerReference: freezed == providerReference ? _self.providerReference : providerReference // ignore: cast_nullable_to_non_nullable
as String?,status: null == status ? _self.status : status // ignore: cast_nullable_to_non_nullable
as String,amount: null == amount ? _self.amount : amount // ignore: cast_nullable_to_non_nullable
as String,currency: null == currency ? _self.currency : currency // ignore: cast_nullable_to_non_nullable
as String,refundedAmount: null == refundedAmount ? _self.refundedAmount : refundedAmount // ignore: cast_nullable_to_non_nullable
as String,checkoutUrl: freezed == checkoutUrl ? _self.checkoutUrl : checkoutUrl // ignore: cast_nullable_to_non_nullable
as String?,failureReason: freezed == failureReason ? _self.failureReason : failureReason // ignore: cast_nullable_to_non_nullable
as String?,paidAt: freezed == paidAt ? _self.paidAt : paidAt // ignore: cast_nullable_to_non_nullable
as DateTime?,createdAt: freezed == createdAt ? _self.createdAt : createdAt // ignore: cast_nullable_to_non_nullable
as DateTime?,
  ));
}


}


/// @nodoc
mixin _$CompanyName {

 String get id; String get displayName;
/// Create a copy of CompanyName
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$CompanyNameCopyWith<CompanyName> get copyWith => _$CompanyNameCopyWithImpl<CompanyName>(this as CompanyName, _$identity);

  /// Serializes this CompanyName to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as CompanyName;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is CompanyName&&(identical(other.id, _this.id) || other.id == _this.id)&&(identical(other.displayName, _this.displayName) || other.displayName == _this.displayName));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as CompanyName;
  return Object.hash(runtimeType,_this.id,_this.displayName);
}

@override
String toString() {
  final _this = this as CompanyName;
  return 'CompanyName(id: ${_this.id}, displayName: ${_this.displayName})';
}


}

/// @nodoc
abstract mixin class $CompanyNameCopyWith<$Res>  {
  factory $CompanyNameCopyWith(CompanyName value, $Res Function(CompanyName) _then) = _$CompanyNameCopyWithImpl;
@useResult
$Res call({
 String id, String displayName
});




}
/// @nodoc
class _$CompanyNameCopyWithImpl<$Res>
    implements $CompanyNameCopyWith<$Res> {
  _$CompanyNameCopyWithImpl(this._self, this._then);

  final CompanyName _self;
  final $Res Function(CompanyName) _then;

/// Create a copy of CompanyName
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? displayName = null,}) {
  return _then(CompanyName(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,displayName: null == displayName ? _self.displayName : displayName // ignore: cast_nullable_to_non_nullable
as String,
  ));
}

}


/// Adds pattern-matching-related methods to [CompanyName].
extension CompanyNamePatterns on CompanyName {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _CompanyName value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _CompanyName() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _CompanyName value)  $default,){
final _that = this;
switch (_that) {
case _CompanyName():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _CompanyName value)?  $default,){
final _that = this;
switch (_that) {
case _CompanyName() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String id,  String displayName)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _CompanyName() when $default != null:
return $default(_that.id,_that.displayName);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String id,  String displayName)  $default,) {final _that = this;
switch (_that) {
case _CompanyName():
return $default(_that.id,_that.displayName);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String id,  String displayName)?  $default,) {final _that = this;
switch (_that) {
case _CompanyName() when $default != null:
return $default(_that.id,_that.displayName);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _CompanyName implements CompanyName {
  const _CompanyName({required this.id, required this.displayName});
  factory _CompanyName.fromJson(Map<String, dynamic> json) => _$CompanyNameFromJson(json);

@override final  String id;
@override final  String displayName;

/// Create a copy of CompanyName
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$CompanyNameCopyWith<_CompanyName> get copyWith => __$CompanyNameCopyWithImpl<_CompanyName>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$CompanyNameToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _CompanyName&&(identical(other.id, id) || other.id == id)&&(identical(other.displayName, displayName) || other.displayName == displayName));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,id,displayName);
}

@override
String toString() {
    return 'CompanyName(id: $id, displayName: $displayName)';
}


}

/// @nodoc
abstract mixin class _$CompanyNameCopyWith<$Res> implements $CompanyNameCopyWith<$Res> {
  factory _$CompanyNameCopyWith(_CompanyName value, $Res Function(_CompanyName) _then) = __$CompanyNameCopyWithImpl;
@override @useResult
$Res call({
 String id, String displayName
});




}
/// @nodoc
class __$CompanyNameCopyWithImpl<$Res>
    implements _$CompanyNameCopyWith<$Res> {
  __$CompanyNameCopyWithImpl(this._self, this._then);

  final _CompanyName _self;
  final $Res Function(_CompanyName) _then;

/// Create a copy of CompanyName
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? displayName = null,}) {
  return _then(_CompanyName(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,displayName: null == displayName ? _self.displayName : displayName // ignore: cast_nullable_to_non_nullable
as String,
  ));
}


}


/// @nodoc
mixin _$Subscription {

 String get id; String get planId; String get planName; String get status; String get allocationType; int get durationMonths; int? get dailyLunchLimit; int? get monthlyLunchLimit; int? get totalLunchLimit; String get listPrice; String get discountAmount; String get totalPrice; String get userContribution; String get companyContribution; String get currency; String get paymentStatus; String? get billingReference; DateTime? get startsAt; DateTime? get endsAt; DateTime get createdAt; String? get cancellationReason; CompanyName? get company; Usage? get usage; List<Payment> get payments;
/// Create a copy of Subscription
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$SubscriptionCopyWith<Subscription> get copyWith => _$SubscriptionCopyWithImpl<Subscription>(this as Subscription, _$identity);

  /// Serializes this Subscription to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as Subscription;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is Subscription&&(identical(other.id, _this.id) || other.id == _this.id)&&(identical(other.planId, _this.planId) || other.planId == _this.planId)&&(identical(other.planName, _this.planName) || other.planName == _this.planName)&&(identical(other.status, _this.status) || other.status == _this.status)&&(identical(other.allocationType, _this.allocationType) || other.allocationType == _this.allocationType)&&(identical(other.durationMonths, _this.durationMonths) || other.durationMonths == _this.durationMonths)&&(identical(other.dailyLunchLimit, _this.dailyLunchLimit) || other.dailyLunchLimit == _this.dailyLunchLimit)&&(identical(other.monthlyLunchLimit, _this.monthlyLunchLimit) || other.monthlyLunchLimit == _this.monthlyLunchLimit)&&(identical(other.totalLunchLimit, _this.totalLunchLimit) || other.totalLunchLimit == _this.totalLunchLimit)&&(identical(other.listPrice, _this.listPrice) || other.listPrice == _this.listPrice)&&(identical(other.discountAmount, _this.discountAmount) || other.discountAmount == _this.discountAmount)&&(identical(other.totalPrice, _this.totalPrice) || other.totalPrice == _this.totalPrice)&&(identical(other.userContribution, _this.userContribution) || other.userContribution == _this.userContribution)&&(identical(other.companyContribution, _this.companyContribution) || other.companyContribution == _this.companyContribution)&&(identical(other.currency, _this.currency) || other.currency == _this.currency)&&(identical(other.paymentStatus, _this.paymentStatus) || other.paymentStatus == _this.paymentStatus)&&(identical(other.billingReference, _this.billingReference) || other.billingReference == _this.billingReference)&&(identical(other.startsAt, _this.startsAt) || other.startsAt == _this.startsAt)&&(identical(other.endsAt, _this.endsAt) || other.endsAt == _this.endsAt)&&(identical(other.createdAt, _this.createdAt) || other.createdAt == _this.createdAt)&&(identical(other.cancellationReason, _this.cancellationReason) || other.cancellationReason == _this.cancellationReason)&&(identical(other.company, _this.company) || other.company == _this.company)&&(identical(other.usage, _this.usage) || other.usage == _this.usage)&&const DeepCollectionEquality().equals(other.payments, _this.payments));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as Subscription;
  return Object.hashAll([runtimeType,_this.id,_this.planId,_this.planName,_this.status,_this.allocationType,_this.durationMonths,_this.dailyLunchLimit,_this.monthlyLunchLimit,_this.totalLunchLimit,_this.listPrice,_this.discountAmount,_this.totalPrice,_this.userContribution,_this.companyContribution,_this.currency,_this.paymentStatus,_this.billingReference,_this.startsAt,_this.endsAt,_this.createdAt,_this.cancellationReason,_this.company,_this.usage,const DeepCollectionEquality().hash(_this.payments)]);
}

@override
String toString() {
  final _this = this as Subscription;
  return 'Subscription(id: ${_this.id}, planId: ${_this.planId}, planName: ${_this.planName}, status: ${_this.status}, allocationType: ${_this.allocationType}, durationMonths: ${_this.durationMonths}, dailyLunchLimit: ${_this.dailyLunchLimit}, monthlyLunchLimit: ${_this.monthlyLunchLimit}, totalLunchLimit: ${_this.totalLunchLimit}, listPrice: ${_this.listPrice}, discountAmount: ${_this.discountAmount}, totalPrice: ${_this.totalPrice}, userContribution: ${_this.userContribution}, companyContribution: ${_this.companyContribution}, currency: ${_this.currency}, paymentStatus: ${_this.paymentStatus}, billingReference: ${_this.billingReference}, startsAt: ${_this.startsAt}, endsAt: ${_this.endsAt}, createdAt: ${_this.createdAt}, cancellationReason: ${_this.cancellationReason}, company: ${_this.company}, usage: ${_this.usage}, payments: ${_this.payments})';
}


}

/// @nodoc
abstract mixin class $SubscriptionCopyWith<$Res>  {
  factory $SubscriptionCopyWith(Subscription value, $Res Function(Subscription) _then) = _$SubscriptionCopyWithImpl;
@useResult
$Res call({
 String id, String planId, String planName, String status, String allocationType, int durationMonths, int? dailyLunchLimit, int? monthlyLunchLimit, int? totalLunchLimit, String listPrice, String discountAmount, String totalPrice, String userContribution, String companyContribution, String currency, String paymentStatus, String? billingReference, DateTime? startsAt, DateTime? endsAt, DateTime createdAt, String? cancellationReason, CompanyName? company, Usage? usage, List<Payment> payments
});


$CompanyNameCopyWith<$Res>? get company;$UsageCopyWith<$Res>? get usage;

}
/// @nodoc
class _$SubscriptionCopyWithImpl<$Res>
    implements $SubscriptionCopyWith<$Res> {
  _$SubscriptionCopyWithImpl(this._self, this._then);

  final Subscription _self;
  final $Res Function(Subscription) _then;

/// Create a copy of Subscription
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? planId = null,Object? planName = null,Object? status = null,Object? allocationType = null,Object? durationMonths = null,Object? dailyLunchLimit = freezed,Object? monthlyLunchLimit = freezed,Object? totalLunchLimit = freezed,Object? listPrice = null,Object? discountAmount = null,Object? totalPrice = null,Object? userContribution = null,Object? companyContribution = null,Object? currency = null,Object? paymentStatus = null,Object? billingReference = freezed,Object? startsAt = freezed,Object? endsAt = freezed,Object? createdAt = null,Object? cancellationReason = freezed,Object? company = freezed,Object? usage = freezed,Object? payments = null,}) {
  return _then(Subscription(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,planId: null == planId ? _self.planId : planId // ignore: cast_nullable_to_non_nullable
as String,planName: null == planName ? _self.planName : planName // ignore: cast_nullable_to_non_nullable
as String,status: null == status ? _self.status : status // ignore: cast_nullable_to_non_nullable
as String,allocationType: null == allocationType ? _self.allocationType : allocationType // ignore: cast_nullable_to_non_nullable
as String,durationMonths: null == durationMonths ? _self.durationMonths : durationMonths // ignore: cast_nullable_to_non_nullable
as int,dailyLunchLimit: freezed == dailyLunchLimit ? _self.dailyLunchLimit : dailyLunchLimit // ignore: cast_nullable_to_non_nullable
as int?,monthlyLunchLimit: freezed == monthlyLunchLimit ? _self.monthlyLunchLimit : monthlyLunchLimit // ignore: cast_nullable_to_non_nullable
as int?,totalLunchLimit: freezed == totalLunchLimit ? _self.totalLunchLimit : totalLunchLimit // ignore: cast_nullable_to_non_nullable
as int?,listPrice: null == listPrice ? _self.listPrice : listPrice // ignore: cast_nullable_to_non_nullable
as String,discountAmount: null == discountAmount ? _self.discountAmount : discountAmount // ignore: cast_nullable_to_non_nullable
as String,totalPrice: null == totalPrice ? _self.totalPrice : totalPrice // ignore: cast_nullable_to_non_nullable
as String,userContribution: null == userContribution ? _self.userContribution : userContribution // ignore: cast_nullable_to_non_nullable
as String,companyContribution: null == companyContribution ? _self.companyContribution : companyContribution // ignore: cast_nullable_to_non_nullable
as String,currency: null == currency ? _self.currency : currency // ignore: cast_nullable_to_non_nullable
as String,paymentStatus: null == paymentStatus ? _self.paymentStatus : paymentStatus // ignore: cast_nullable_to_non_nullable
as String,billingReference: freezed == billingReference ? _self.billingReference : billingReference // ignore: cast_nullable_to_non_nullable
as String?,startsAt: freezed == startsAt ? _self.startsAt : startsAt // ignore: cast_nullable_to_non_nullable
as DateTime?,endsAt: freezed == endsAt ? _self.endsAt : endsAt // ignore: cast_nullable_to_non_nullable
as DateTime?,createdAt: null == createdAt ? _self.createdAt : createdAt // ignore: cast_nullable_to_non_nullable
as DateTime,cancellationReason: freezed == cancellationReason ? _self.cancellationReason : cancellationReason // ignore: cast_nullable_to_non_nullable
as String?,company: freezed == company ? _self.company : company // ignore: cast_nullable_to_non_nullable
as CompanyName?,usage: freezed == usage ? _self.usage : usage // ignore: cast_nullable_to_non_nullable
as Usage?,payments: null == payments ? _self.payments : payments // ignore: cast_nullable_to_non_nullable
as List<Payment>,
  ));
}
/// Create a copy of Subscription
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$CompanyNameCopyWith<$Res>? get company {
    if (_self.company == null) {
    return null;
  }

  return $CompanyNameCopyWith<$Res>(_self.company!, (value) {
    return _then(_self.copyWith(company: value));
  });
}/// Create a copy of Subscription
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$UsageCopyWith<$Res>? get usage {
    if (_self.usage == null) {
    return null;
  }

  return $UsageCopyWith<$Res>(_self.usage!, (value) {
    return _then(_self.copyWith(usage: value));
  });
}
}


/// Adds pattern-matching-related methods to [Subscription].
extension SubscriptionPatterns on Subscription {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _Subscription value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _Subscription() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _Subscription value)  $default,){
final _that = this;
switch (_that) {
case _Subscription():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _Subscription value)?  $default,){
final _that = this;
switch (_that) {
case _Subscription() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String id,  String planId,  String planName,  String status,  String allocationType,  int durationMonths,  int? dailyLunchLimit,  int? monthlyLunchLimit,  int? totalLunchLimit,  String listPrice,  String discountAmount,  String totalPrice,  String userContribution,  String companyContribution,  String currency,  String paymentStatus,  String? billingReference,  DateTime? startsAt,  DateTime? endsAt,  DateTime createdAt,  String? cancellationReason,  CompanyName? company,  Usage? usage,  List<Payment> payments)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _Subscription() when $default != null:
return $default(_that.id,_that.planId,_that.planName,_that.status,_that.allocationType,_that.durationMonths,_that.dailyLunchLimit,_that.monthlyLunchLimit,_that.totalLunchLimit,_that.listPrice,_that.discountAmount,_that.totalPrice,_that.userContribution,_that.companyContribution,_that.currency,_that.paymentStatus,_that.billingReference,_that.startsAt,_that.endsAt,_that.createdAt,_that.cancellationReason,_that.company,_that.usage,_that.payments);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String id,  String planId,  String planName,  String status,  String allocationType,  int durationMonths,  int? dailyLunchLimit,  int? monthlyLunchLimit,  int? totalLunchLimit,  String listPrice,  String discountAmount,  String totalPrice,  String userContribution,  String companyContribution,  String currency,  String paymentStatus,  String? billingReference,  DateTime? startsAt,  DateTime? endsAt,  DateTime createdAt,  String? cancellationReason,  CompanyName? company,  Usage? usage,  List<Payment> payments)  $default,) {final _that = this;
switch (_that) {
case _Subscription():
return $default(_that.id,_that.planId,_that.planName,_that.status,_that.allocationType,_that.durationMonths,_that.dailyLunchLimit,_that.monthlyLunchLimit,_that.totalLunchLimit,_that.listPrice,_that.discountAmount,_that.totalPrice,_that.userContribution,_that.companyContribution,_that.currency,_that.paymentStatus,_that.billingReference,_that.startsAt,_that.endsAt,_that.createdAt,_that.cancellationReason,_that.company,_that.usage,_that.payments);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String id,  String planId,  String planName,  String status,  String allocationType,  int durationMonths,  int? dailyLunchLimit,  int? monthlyLunchLimit,  int? totalLunchLimit,  String listPrice,  String discountAmount,  String totalPrice,  String userContribution,  String companyContribution,  String currency,  String paymentStatus,  String? billingReference,  DateTime? startsAt,  DateTime? endsAt,  DateTime createdAt,  String? cancellationReason,  CompanyName? company,  Usage? usage,  List<Payment> payments)?  $default,) {final _that = this;
switch (_that) {
case _Subscription() when $default != null:
return $default(_that.id,_that.planId,_that.planName,_that.status,_that.allocationType,_that.durationMonths,_that.dailyLunchLimit,_that.monthlyLunchLimit,_that.totalLunchLimit,_that.listPrice,_that.discountAmount,_that.totalPrice,_that.userContribution,_that.companyContribution,_that.currency,_that.paymentStatus,_that.billingReference,_that.startsAt,_that.endsAt,_that.createdAt,_that.cancellationReason,_that.company,_that.usage,_that.payments);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _Subscription implements Subscription {
  const _Subscription({required this.id, required this.planId, required this.planName, required this.status, required this.allocationType, required this.durationMonths, this.dailyLunchLimit, this.monthlyLunchLimit, this.totalLunchLimit, required this.listPrice, required this.discountAmount, required this.totalPrice, required this.userContribution, required this.companyContribution, required this.currency, required this.paymentStatus, this.billingReference, this.startsAt, this.endsAt, required this.createdAt, this.cancellationReason, this.company, this.usage,  List<Payment> payments = const <Payment>[]}): _payments = payments;
  factory _Subscription.fromJson(Map<String, dynamic> json) => _$SubscriptionFromJson(json);

@override final  String id;
@override final  String planId;
@override final  String planName;
@override final  String status;
@override final  String allocationType;
@override final  int durationMonths;
@override final  int? dailyLunchLimit;
@override final  int? monthlyLunchLimit;
@override final  int? totalLunchLimit;
@override final  String listPrice;
@override final  String discountAmount;
@override final  String totalPrice;
@override final  String userContribution;
@override final  String companyContribution;
@override final  String currency;
@override final  String paymentStatus;
@override final  String? billingReference;
@override final  DateTime? startsAt;
@override final  DateTime? endsAt;
@override final  DateTime createdAt;
@override final  String? cancellationReason;
@override final  CompanyName? company;
@override final  Usage? usage;
 final  List<Payment> _payments;
@override@JsonKey() List<Payment> get payments {
  if (_payments is EqualUnmodifiableListView) return _payments;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_payments);
}


/// Create a copy of Subscription
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$SubscriptionCopyWith<_Subscription> get copyWith => __$SubscriptionCopyWithImpl<_Subscription>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$SubscriptionToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _Subscription&&(identical(other.id, id) || other.id == id)&&(identical(other.planId, planId) || other.planId == planId)&&(identical(other.planName, planName) || other.planName == planName)&&(identical(other.status, status) || other.status == status)&&(identical(other.allocationType, allocationType) || other.allocationType == allocationType)&&(identical(other.durationMonths, durationMonths) || other.durationMonths == durationMonths)&&(identical(other.dailyLunchLimit, dailyLunchLimit) || other.dailyLunchLimit == dailyLunchLimit)&&(identical(other.monthlyLunchLimit, monthlyLunchLimit) || other.monthlyLunchLimit == monthlyLunchLimit)&&(identical(other.totalLunchLimit, totalLunchLimit) || other.totalLunchLimit == totalLunchLimit)&&(identical(other.listPrice, listPrice) || other.listPrice == listPrice)&&(identical(other.discountAmount, discountAmount) || other.discountAmount == discountAmount)&&(identical(other.totalPrice, totalPrice) || other.totalPrice == totalPrice)&&(identical(other.userContribution, userContribution) || other.userContribution == userContribution)&&(identical(other.companyContribution, companyContribution) || other.companyContribution == companyContribution)&&(identical(other.currency, currency) || other.currency == currency)&&(identical(other.paymentStatus, paymentStatus) || other.paymentStatus == paymentStatus)&&(identical(other.billingReference, billingReference) || other.billingReference == billingReference)&&(identical(other.startsAt, startsAt) || other.startsAt == startsAt)&&(identical(other.endsAt, endsAt) || other.endsAt == endsAt)&&(identical(other.createdAt, createdAt) || other.createdAt == createdAt)&&(identical(other.cancellationReason, cancellationReason) || other.cancellationReason == cancellationReason)&&(identical(other.company, company) || other.company == company)&&(identical(other.usage, usage) || other.usage == usage)&&const DeepCollectionEquality().equals(other.payments, _payments));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hashAll([runtimeType,id,planId,planName,status,allocationType,durationMonths,dailyLunchLimit,monthlyLunchLimit,totalLunchLimit,listPrice,discountAmount,totalPrice,userContribution,companyContribution,currency,paymentStatus,billingReference,startsAt,endsAt,createdAt,cancellationReason,company,usage,const DeepCollectionEquality().hash(_payments)]);
}

@override
String toString() {
    return 'Subscription(id: $id, planId: $planId, planName: $planName, status: $status, allocationType: $allocationType, durationMonths: $durationMonths, dailyLunchLimit: $dailyLunchLimit, monthlyLunchLimit: $monthlyLunchLimit, totalLunchLimit: $totalLunchLimit, listPrice: $listPrice, discountAmount: $discountAmount, totalPrice: $totalPrice, userContribution: $userContribution, companyContribution: $companyContribution, currency: $currency, paymentStatus: $paymentStatus, billingReference: $billingReference, startsAt: $startsAt, endsAt: $endsAt, createdAt: $createdAt, cancellationReason: $cancellationReason, company: $company, usage: $usage, payments: $payments)';
}


}

/// @nodoc
abstract mixin class _$SubscriptionCopyWith<$Res> implements $SubscriptionCopyWith<$Res> {
  factory _$SubscriptionCopyWith(_Subscription value, $Res Function(_Subscription) _then) = __$SubscriptionCopyWithImpl;
@override @useResult
$Res call({
 String id, String planId, String planName, String status, String allocationType, int durationMonths, int? dailyLunchLimit, int? monthlyLunchLimit, int? totalLunchLimit, String listPrice, String discountAmount, String totalPrice, String userContribution, String companyContribution, String currency, String paymentStatus, String? billingReference, DateTime? startsAt, DateTime? endsAt, DateTime createdAt, String? cancellationReason, CompanyName? company, Usage? usage, List<Payment> payments
});


@override $CompanyNameCopyWith<$Res>? get company;@override $UsageCopyWith<$Res>? get usage;

}
/// @nodoc
class __$SubscriptionCopyWithImpl<$Res>
    implements _$SubscriptionCopyWith<$Res> {
  __$SubscriptionCopyWithImpl(this._self, this._then);

  final _Subscription _self;
  final $Res Function(_Subscription) _then;

/// Create a copy of Subscription
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? planId = null,Object? planName = null,Object? status = null,Object? allocationType = null,Object? durationMonths = null,Object? dailyLunchLimit = freezed,Object? monthlyLunchLimit = freezed,Object? totalLunchLimit = freezed,Object? listPrice = null,Object? discountAmount = null,Object? totalPrice = null,Object? userContribution = null,Object? companyContribution = null,Object? currency = null,Object? paymentStatus = null,Object? billingReference = freezed,Object? startsAt = freezed,Object? endsAt = freezed,Object? createdAt = null,Object? cancellationReason = freezed,Object? company = freezed,Object? usage = freezed,Object? payments = null,}) {
  return _then(_Subscription(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,planId: null == planId ? _self.planId : planId // ignore: cast_nullable_to_non_nullable
as String,planName: null == planName ? _self.planName : planName // ignore: cast_nullable_to_non_nullable
as String,status: null == status ? _self.status : status // ignore: cast_nullable_to_non_nullable
as String,allocationType: null == allocationType ? _self.allocationType : allocationType // ignore: cast_nullable_to_non_nullable
as String,durationMonths: null == durationMonths ? _self.durationMonths : durationMonths // ignore: cast_nullable_to_non_nullable
as int,dailyLunchLimit: freezed == dailyLunchLimit ? _self.dailyLunchLimit : dailyLunchLimit // ignore: cast_nullable_to_non_nullable
as int?,monthlyLunchLimit: freezed == monthlyLunchLimit ? _self.monthlyLunchLimit : monthlyLunchLimit // ignore: cast_nullable_to_non_nullable
as int?,totalLunchLimit: freezed == totalLunchLimit ? _self.totalLunchLimit : totalLunchLimit // ignore: cast_nullable_to_non_nullable
as int?,listPrice: null == listPrice ? _self.listPrice : listPrice // ignore: cast_nullable_to_non_nullable
as String,discountAmount: null == discountAmount ? _self.discountAmount : discountAmount // ignore: cast_nullable_to_non_nullable
as String,totalPrice: null == totalPrice ? _self.totalPrice : totalPrice // ignore: cast_nullable_to_non_nullable
as String,userContribution: null == userContribution ? _self.userContribution : userContribution // ignore: cast_nullable_to_non_nullable
as String,companyContribution: null == companyContribution ? _self.companyContribution : companyContribution // ignore: cast_nullable_to_non_nullable
as String,currency: null == currency ? _self.currency : currency // ignore: cast_nullable_to_non_nullable
as String,paymentStatus: null == paymentStatus ? _self.paymentStatus : paymentStatus // ignore: cast_nullable_to_non_nullable
as String,billingReference: freezed == billingReference ? _self.billingReference : billingReference // ignore: cast_nullable_to_non_nullable
as String?,startsAt: freezed == startsAt ? _self.startsAt : startsAt // ignore: cast_nullable_to_non_nullable
as DateTime?,endsAt: freezed == endsAt ? _self.endsAt : endsAt // ignore: cast_nullable_to_non_nullable
as DateTime?,createdAt: null == createdAt ? _self.createdAt : createdAt // ignore: cast_nullable_to_non_nullable
as DateTime,cancellationReason: freezed == cancellationReason ? _self.cancellationReason : cancellationReason // ignore: cast_nullable_to_non_nullable
as String?,company: freezed == company ? _self.company : company // ignore: cast_nullable_to_non_nullable
as CompanyName?,usage: freezed == usage ? _self.usage : usage // ignore: cast_nullable_to_non_nullable
as Usage?,payments: null == payments ? _self._payments : payments // ignore: cast_nullable_to_non_nullable
as List<Payment>,
  ));
}

/// Create a copy of Subscription
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$CompanyNameCopyWith<$Res>? get company {
    if (_self.company == null) {
    return null;
  }

  return $CompanyNameCopyWith<$Res>(_self.company!, (value) {
    return _then(_self.copyWith(company: value));
  });
}/// Create a copy of Subscription
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$UsageCopyWith<$Res>? get usage {
    if (_self.usage == null) {
    return null;
  }

  return $UsageCopyWith<$Res>(_self.usage!, (value) {
    return _then(_self.copyWith(usage: value));
  });
}
}


/// @nodoc
mixin _$MySubscriptions {

 Subscription? get active; Subscription? get pending;
/// Create a copy of MySubscriptions
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$MySubscriptionsCopyWith<MySubscriptions> get copyWith => _$MySubscriptionsCopyWithImpl<MySubscriptions>(this as MySubscriptions, _$identity);

  /// Serializes this MySubscriptions to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as MySubscriptions;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is MySubscriptions&&(identical(other.active, _this.active) || other.active == _this.active)&&(identical(other.pending, _this.pending) || other.pending == _this.pending));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as MySubscriptions;
  return Object.hash(runtimeType,_this.active,_this.pending);
}

@override
String toString() {
  final _this = this as MySubscriptions;
  return 'MySubscriptions(active: ${_this.active}, pending: ${_this.pending})';
}


}

/// @nodoc
abstract mixin class $MySubscriptionsCopyWith<$Res>  {
  factory $MySubscriptionsCopyWith(MySubscriptions value, $Res Function(MySubscriptions) _then) = _$MySubscriptionsCopyWithImpl;
@useResult
$Res call({
 Subscription? active, Subscription? pending
});


$SubscriptionCopyWith<$Res>? get active;$SubscriptionCopyWith<$Res>? get pending;

}
/// @nodoc
class _$MySubscriptionsCopyWithImpl<$Res>
    implements $MySubscriptionsCopyWith<$Res> {
  _$MySubscriptionsCopyWithImpl(this._self, this._then);

  final MySubscriptions _self;
  final $Res Function(MySubscriptions) _then;

/// Create a copy of MySubscriptions
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? active = freezed,Object? pending = freezed,}) {
  return _then(MySubscriptions(
active: freezed == active ? _self.active : active // ignore: cast_nullable_to_non_nullable
as Subscription?,pending: freezed == pending ? _self.pending : pending // ignore: cast_nullable_to_non_nullable
as Subscription?,
  ));
}
/// Create a copy of MySubscriptions
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$SubscriptionCopyWith<$Res>? get active {
    if (_self.active == null) {
    return null;
  }

  return $SubscriptionCopyWith<$Res>(_self.active!, (value) {
    return _then(_self.copyWith(active: value));
  });
}/// Create a copy of MySubscriptions
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$SubscriptionCopyWith<$Res>? get pending {
    if (_self.pending == null) {
    return null;
  }

  return $SubscriptionCopyWith<$Res>(_self.pending!, (value) {
    return _then(_self.copyWith(pending: value));
  });
}
}


/// Adds pattern-matching-related methods to [MySubscriptions].
extension MySubscriptionsPatterns on MySubscriptions {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _MySubscriptions value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _MySubscriptions() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _MySubscriptions value)  $default,){
final _that = this;
switch (_that) {
case _MySubscriptions():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _MySubscriptions value)?  $default,){
final _that = this;
switch (_that) {
case _MySubscriptions() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( Subscription? active,  Subscription? pending)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _MySubscriptions() when $default != null:
return $default(_that.active,_that.pending);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( Subscription? active,  Subscription? pending)  $default,) {final _that = this;
switch (_that) {
case _MySubscriptions():
return $default(_that.active,_that.pending);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( Subscription? active,  Subscription? pending)?  $default,) {final _that = this;
switch (_that) {
case _MySubscriptions() when $default != null:
return $default(_that.active,_that.pending);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _MySubscriptions implements MySubscriptions {
  const _MySubscriptions({this.active, this.pending});
  factory _MySubscriptions.fromJson(Map<String, dynamic> json) => _$MySubscriptionsFromJson(json);

@override final  Subscription? active;
@override final  Subscription? pending;

/// Create a copy of MySubscriptions
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$MySubscriptionsCopyWith<_MySubscriptions> get copyWith => __$MySubscriptionsCopyWithImpl<_MySubscriptions>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$MySubscriptionsToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _MySubscriptions&&(identical(other.active, active) || other.active == active)&&(identical(other.pending, pending) || other.pending == pending));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,active,pending);
}

@override
String toString() {
    return 'MySubscriptions(active: $active, pending: $pending)';
}


}

/// @nodoc
abstract mixin class _$MySubscriptionsCopyWith<$Res> implements $MySubscriptionsCopyWith<$Res> {
  factory _$MySubscriptionsCopyWith(_MySubscriptions value, $Res Function(_MySubscriptions) _then) = __$MySubscriptionsCopyWithImpl;
@override @useResult
$Res call({
 Subscription? active, Subscription? pending
});


@override $SubscriptionCopyWith<$Res>? get active;@override $SubscriptionCopyWith<$Res>? get pending;

}
/// @nodoc
class __$MySubscriptionsCopyWithImpl<$Res>
    implements _$MySubscriptionsCopyWith<$Res> {
  __$MySubscriptionsCopyWithImpl(this._self, this._then);

  final _MySubscriptions _self;
  final $Res Function(_MySubscriptions) _then;

/// Create a copy of MySubscriptions
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? active = freezed,Object? pending = freezed,}) {
  return _then(_MySubscriptions(
active: freezed == active ? _self.active : active // ignore: cast_nullable_to_non_nullable
as Subscription?,pending: freezed == pending ? _self.pending : pending // ignore: cast_nullable_to_non_nullable
as Subscription?,
  ));
}

/// Create a copy of MySubscriptions
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$SubscriptionCopyWith<$Res>? get active {
    if (_self.active == null) {
    return null;
  }

  return $SubscriptionCopyWith<$Res>(_self.active!, (value) {
    return _then(_self.copyWith(active: value));
  });
}/// Create a copy of MySubscriptions
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$SubscriptionCopyWith<$Res>? get pending {
    if (_self.pending == null) {
    return null;
  }

  return $SubscriptionCopyWith<$Res>(_self.pending!, (value) {
    return _then(_self.copyWith(pending: value));
  });
}
}


/// @nodoc
mixin _$PromoValidation {

 bool get valid; String get code; String? get reason; String? get message; String? get listPrice; String? get discountAmount; String? get totalPrice; String? get userContribution; String? get companyContribution; String? get currency;
/// Create a copy of PromoValidation
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$PromoValidationCopyWith<PromoValidation> get copyWith => _$PromoValidationCopyWithImpl<PromoValidation>(this as PromoValidation, _$identity);

  /// Serializes this PromoValidation to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as PromoValidation;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is PromoValidation&&(identical(other.valid, _this.valid) || other.valid == _this.valid)&&(identical(other.code, _this.code) || other.code == _this.code)&&(identical(other.reason, _this.reason) || other.reason == _this.reason)&&(identical(other.message, _this.message) || other.message == _this.message)&&(identical(other.listPrice, _this.listPrice) || other.listPrice == _this.listPrice)&&(identical(other.discountAmount, _this.discountAmount) || other.discountAmount == _this.discountAmount)&&(identical(other.totalPrice, _this.totalPrice) || other.totalPrice == _this.totalPrice)&&(identical(other.userContribution, _this.userContribution) || other.userContribution == _this.userContribution)&&(identical(other.companyContribution, _this.companyContribution) || other.companyContribution == _this.companyContribution)&&(identical(other.currency, _this.currency) || other.currency == _this.currency));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as PromoValidation;
  return Object.hash(runtimeType,_this.valid,_this.code,_this.reason,_this.message,_this.listPrice,_this.discountAmount,_this.totalPrice,_this.userContribution,_this.companyContribution,_this.currency);
}

@override
String toString() {
  final _this = this as PromoValidation;
  return 'PromoValidation(valid: ${_this.valid}, code: ${_this.code}, reason: ${_this.reason}, message: ${_this.message}, listPrice: ${_this.listPrice}, discountAmount: ${_this.discountAmount}, totalPrice: ${_this.totalPrice}, userContribution: ${_this.userContribution}, companyContribution: ${_this.companyContribution}, currency: ${_this.currency})';
}


}

/// @nodoc
abstract mixin class $PromoValidationCopyWith<$Res>  {
  factory $PromoValidationCopyWith(PromoValidation value, $Res Function(PromoValidation) _then) = _$PromoValidationCopyWithImpl;
@useResult
$Res call({
 bool valid, String code, String? reason, String? message, String? listPrice, String? discountAmount, String? totalPrice, String? userContribution, String? companyContribution, String? currency
});




}
/// @nodoc
class _$PromoValidationCopyWithImpl<$Res>
    implements $PromoValidationCopyWith<$Res> {
  _$PromoValidationCopyWithImpl(this._self, this._then);

  final PromoValidation _self;
  final $Res Function(PromoValidation) _then;

/// Create a copy of PromoValidation
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? valid = null,Object? code = null,Object? reason = freezed,Object? message = freezed,Object? listPrice = freezed,Object? discountAmount = freezed,Object? totalPrice = freezed,Object? userContribution = freezed,Object? companyContribution = freezed,Object? currency = freezed,}) {
  return _then(PromoValidation(
valid: null == valid ? _self.valid : valid // ignore: cast_nullable_to_non_nullable
as bool,code: null == code ? _self.code : code // ignore: cast_nullable_to_non_nullable
as String,reason: freezed == reason ? _self.reason : reason // ignore: cast_nullable_to_non_nullable
as String?,message: freezed == message ? _self.message : message // ignore: cast_nullable_to_non_nullable
as String?,listPrice: freezed == listPrice ? _self.listPrice : listPrice // ignore: cast_nullable_to_non_nullable
as String?,discountAmount: freezed == discountAmount ? _self.discountAmount : discountAmount // ignore: cast_nullable_to_non_nullable
as String?,totalPrice: freezed == totalPrice ? _self.totalPrice : totalPrice // ignore: cast_nullable_to_non_nullable
as String?,userContribution: freezed == userContribution ? _self.userContribution : userContribution // ignore: cast_nullable_to_non_nullable
as String?,companyContribution: freezed == companyContribution ? _self.companyContribution : companyContribution // ignore: cast_nullable_to_non_nullable
as String?,currency: freezed == currency ? _self.currency : currency // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}

}


/// Adds pattern-matching-related methods to [PromoValidation].
extension PromoValidationPatterns on PromoValidation {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _PromoValidation value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _PromoValidation() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _PromoValidation value)  $default,){
final _that = this;
switch (_that) {
case _PromoValidation():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _PromoValidation value)?  $default,){
final _that = this;
switch (_that) {
case _PromoValidation() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( bool valid,  String code,  String? reason,  String? message,  String? listPrice,  String? discountAmount,  String? totalPrice,  String? userContribution,  String? companyContribution,  String? currency)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _PromoValidation() when $default != null:
return $default(_that.valid,_that.code,_that.reason,_that.message,_that.listPrice,_that.discountAmount,_that.totalPrice,_that.userContribution,_that.companyContribution,_that.currency);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( bool valid,  String code,  String? reason,  String? message,  String? listPrice,  String? discountAmount,  String? totalPrice,  String? userContribution,  String? companyContribution,  String? currency)  $default,) {final _that = this;
switch (_that) {
case _PromoValidation():
return $default(_that.valid,_that.code,_that.reason,_that.message,_that.listPrice,_that.discountAmount,_that.totalPrice,_that.userContribution,_that.companyContribution,_that.currency);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( bool valid,  String code,  String? reason,  String? message,  String? listPrice,  String? discountAmount,  String? totalPrice,  String? userContribution,  String? companyContribution,  String? currency)?  $default,) {final _that = this;
switch (_that) {
case _PromoValidation() when $default != null:
return $default(_that.valid,_that.code,_that.reason,_that.message,_that.listPrice,_that.discountAmount,_that.totalPrice,_that.userContribution,_that.companyContribution,_that.currency);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _PromoValidation implements PromoValidation {
  const _PromoValidation({required this.valid, required this.code, this.reason, this.message, this.listPrice, this.discountAmount, this.totalPrice, this.userContribution, this.companyContribution, this.currency});
  factory _PromoValidation.fromJson(Map<String, dynamic> json) => _$PromoValidationFromJson(json);

@override final  bool valid;
@override final  String code;
@override final  String? reason;
@override final  String? message;
@override final  String? listPrice;
@override final  String? discountAmount;
@override final  String? totalPrice;
@override final  String? userContribution;
@override final  String? companyContribution;
@override final  String? currency;

/// Create a copy of PromoValidation
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$PromoValidationCopyWith<_PromoValidation> get copyWith => __$PromoValidationCopyWithImpl<_PromoValidation>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$PromoValidationToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _PromoValidation&&(identical(other.valid, valid) || other.valid == valid)&&(identical(other.code, code) || other.code == code)&&(identical(other.reason, reason) || other.reason == reason)&&(identical(other.message, message) || other.message == message)&&(identical(other.listPrice, listPrice) || other.listPrice == listPrice)&&(identical(other.discountAmount, discountAmount) || other.discountAmount == discountAmount)&&(identical(other.totalPrice, totalPrice) || other.totalPrice == totalPrice)&&(identical(other.userContribution, userContribution) || other.userContribution == userContribution)&&(identical(other.companyContribution, companyContribution) || other.companyContribution == companyContribution)&&(identical(other.currency, currency) || other.currency == currency));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,valid,code,reason,message,listPrice,discountAmount,totalPrice,userContribution,companyContribution,currency);
}

@override
String toString() {
    return 'PromoValidation(valid: $valid, code: $code, reason: $reason, message: $message, listPrice: $listPrice, discountAmount: $discountAmount, totalPrice: $totalPrice, userContribution: $userContribution, companyContribution: $companyContribution, currency: $currency)';
}


}

/// @nodoc
abstract mixin class _$PromoValidationCopyWith<$Res> implements $PromoValidationCopyWith<$Res> {
  factory _$PromoValidationCopyWith(_PromoValidation value, $Res Function(_PromoValidation) _then) = __$PromoValidationCopyWithImpl;
@override @useResult
$Res call({
 bool valid, String code, String? reason, String? message, String? listPrice, String? discountAmount, String? totalPrice, String? userContribution, String? companyContribution, String? currency
});




}
/// @nodoc
class __$PromoValidationCopyWithImpl<$Res>
    implements _$PromoValidationCopyWith<$Res> {
  __$PromoValidationCopyWithImpl(this._self, this._then);

  final _PromoValidation _self;
  final $Res Function(_PromoValidation) _then;

/// Create a copy of PromoValidation
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? valid = null,Object? code = null,Object? reason = freezed,Object? message = freezed,Object? listPrice = freezed,Object? discountAmount = freezed,Object? totalPrice = freezed,Object? userContribution = freezed,Object? companyContribution = freezed,Object? currency = freezed,}) {
  return _then(_PromoValidation(
valid: null == valid ? _self.valid : valid // ignore: cast_nullable_to_non_nullable
as bool,code: null == code ? _self.code : code // ignore: cast_nullable_to_non_nullable
as String,reason: freezed == reason ? _self.reason : reason // ignore: cast_nullable_to_non_nullable
as String?,message: freezed == message ? _self.message : message // ignore: cast_nullable_to_non_nullable
as String?,listPrice: freezed == listPrice ? _self.listPrice : listPrice // ignore: cast_nullable_to_non_nullable
as String?,discountAmount: freezed == discountAmount ? _self.discountAmount : discountAmount // ignore: cast_nullable_to_non_nullable
as String?,totalPrice: freezed == totalPrice ? _self.totalPrice : totalPrice // ignore: cast_nullable_to_non_nullable
as String?,userContribution: freezed == userContribution ? _self.userContribution : userContribution // ignore: cast_nullable_to_non_nullable
as String?,companyContribution: freezed == companyContribution ? _self.companyContribution : companyContribution // ignore: cast_nullable_to_non_nullable
as String?,currency: freezed == currency ? _self.currency : currency // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}


}


/// @nodoc
mixin _$PurchaseResult {

 Subscription get subscription; Payment? get payment; bool get requiresPayment;
/// Create a copy of PurchaseResult
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$PurchaseResultCopyWith<PurchaseResult> get copyWith => _$PurchaseResultCopyWithImpl<PurchaseResult>(this as PurchaseResult, _$identity);

  /// Serializes this PurchaseResult to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as PurchaseResult;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is PurchaseResult&&(identical(other.subscription, _this.subscription) || other.subscription == _this.subscription)&&(identical(other.payment, _this.payment) || other.payment == _this.payment)&&(identical(other.requiresPayment, _this.requiresPayment) || other.requiresPayment == _this.requiresPayment));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as PurchaseResult;
  return Object.hash(runtimeType,_this.subscription,_this.payment,_this.requiresPayment);
}

@override
String toString() {
  final _this = this as PurchaseResult;
  return 'PurchaseResult(subscription: ${_this.subscription}, payment: ${_this.payment}, requiresPayment: ${_this.requiresPayment})';
}


}

/// @nodoc
abstract mixin class $PurchaseResultCopyWith<$Res>  {
  factory $PurchaseResultCopyWith(PurchaseResult value, $Res Function(PurchaseResult) _then) = _$PurchaseResultCopyWithImpl;
@useResult
$Res call({
 Subscription subscription, Payment? payment, bool requiresPayment
});


$SubscriptionCopyWith<$Res> get subscription;$PaymentCopyWith<$Res>? get payment;

}
/// @nodoc
class _$PurchaseResultCopyWithImpl<$Res>
    implements $PurchaseResultCopyWith<$Res> {
  _$PurchaseResultCopyWithImpl(this._self, this._then);

  final PurchaseResult _self;
  final $Res Function(PurchaseResult) _then;

/// Create a copy of PurchaseResult
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? subscription = null,Object? payment = freezed,Object? requiresPayment = null,}) {
  return _then(PurchaseResult(
subscription: null == subscription ? _self.subscription : subscription // ignore: cast_nullable_to_non_nullable
as Subscription,payment: freezed == payment ? _self.payment : payment // ignore: cast_nullable_to_non_nullable
as Payment?,requiresPayment: null == requiresPayment ? _self.requiresPayment : requiresPayment // ignore: cast_nullable_to_non_nullable
as bool,
  ));
}
/// Create a copy of PurchaseResult
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$SubscriptionCopyWith<$Res> get subscription {
  
  return $SubscriptionCopyWith<$Res>(_self.subscription, (value) {
    return _then(_self.copyWith(subscription: value));
  });
}/// Create a copy of PurchaseResult
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$PaymentCopyWith<$Res>? get payment {
    if (_self.payment == null) {
    return null;
  }

  return $PaymentCopyWith<$Res>(_self.payment!, (value) {
    return _then(_self.copyWith(payment: value));
  });
}
}


/// Adds pattern-matching-related methods to [PurchaseResult].
extension PurchaseResultPatterns on PurchaseResult {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _PurchaseResult value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _PurchaseResult() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _PurchaseResult value)  $default,){
final _that = this;
switch (_that) {
case _PurchaseResult():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _PurchaseResult value)?  $default,){
final _that = this;
switch (_that) {
case _PurchaseResult() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( Subscription subscription,  Payment? payment,  bool requiresPayment)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _PurchaseResult() when $default != null:
return $default(_that.subscription,_that.payment,_that.requiresPayment);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( Subscription subscription,  Payment? payment,  bool requiresPayment)  $default,) {final _that = this;
switch (_that) {
case _PurchaseResult():
return $default(_that.subscription,_that.payment,_that.requiresPayment);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( Subscription subscription,  Payment? payment,  bool requiresPayment)?  $default,) {final _that = this;
switch (_that) {
case _PurchaseResult() when $default != null:
return $default(_that.subscription,_that.payment,_that.requiresPayment);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _PurchaseResult implements PurchaseResult {
  const _PurchaseResult({required this.subscription, this.payment, required this.requiresPayment});
  factory _PurchaseResult.fromJson(Map<String, dynamic> json) => _$PurchaseResultFromJson(json);

@override final  Subscription subscription;
@override final  Payment? payment;
@override final  bool requiresPayment;

/// Create a copy of PurchaseResult
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$PurchaseResultCopyWith<_PurchaseResult> get copyWith => __$PurchaseResultCopyWithImpl<_PurchaseResult>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$PurchaseResultToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _PurchaseResult&&(identical(other.subscription, subscription) || other.subscription == subscription)&&(identical(other.payment, payment) || other.payment == payment)&&(identical(other.requiresPayment, requiresPayment) || other.requiresPayment == requiresPayment));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,subscription,payment,requiresPayment);
}

@override
String toString() {
    return 'PurchaseResult(subscription: $subscription, payment: $payment, requiresPayment: $requiresPayment)';
}


}

/// @nodoc
abstract mixin class _$PurchaseResultCopyWith<$Res> implements $PurchaseResultCopyWith<$Res> {
  factory _$PurchaseResultCopyWith(_PurchaseResult value, $Res Function(_PurchaseResult) _then) = __$PurchaseResultCopyWithImpl;
@override @useResult
$Res call({
 Subscription subscription, Payment? payment, bool requiresPayment
});


@override $SubscriptionCopyWith<$Res> get subscription;@override $PaymentCopyWith<$Res>? get payment;

}
/// @nodoc
class __$PurchaseResultCopyWithImpl<$Res>
    implements _$PurchaseResultCopyWith<$Res> {
  __$PurchaseResultCopyWithImpl(this._self, this._then);

  final _PurchaseResult _self;
  final $Res Function(_PurchaseResult) _then;

/// Create a copy of PurchaseResult
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? subscription = null,Object? payment = freezed,Object? requiresPayment = null,}) {
  return _then(_PurchaseResult(
subscription: null == subscription ? _self.subscription : subscription // ignore: cast_nullable_to_non_nullable
as Subscription,payment: freezed == payment ? _self.payment : payment // ignore: cast_nullable_to_non_nullable
as Payment?,requiresPayment: null == requiresPayment ? _self.requiresPayment : requiresPayment // ignore: cast_nullable_to_non_nullable
as bool,
  ));
}

/// Create a copy of PurchaseResult
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$SubscriptionCopyWith<$Res> get subscription {
  
  return $SubscriptionCopyWith<$Res>(_self.subscription, (value) {
    return _then(_self.copyWith(subscription: value));
  });
}/// Create a copy of PurchaseResult
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$PaymentCopyWith<$Res>? get payment {
    if (_self.payment == null) {
    return null;
  }

  return $PaymentCopyWith<$Res>(_self.payment!, (value) {
    return _then(_self.copyWith(payment: value));
  });
}
}

// dart format on
