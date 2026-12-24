// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'scan_models.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$Ref {

 String get id; String get name;
/// Create a copy of Ref
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$RefCopyWith<Ref> get copyWith => _$RefCopyWithImpl<Ref>(this as Ref, _$identity);

  /// Serializes this Ref to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as Ref;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is Ref&&(identical(other.id, _this.id) || other.id == _this.id)&&(identical(other.name, _this.name) || other.name == _this.name));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as Ref;
  return Object.hash(runtimeType,_this.id,_this.name);
}

@override
String toString() {
  final _this = this as Ref;
  return 'Ref(id: ${_this.id}, name: ${_this.name})';
}


}

/// @nodoc
abstract mixin class $RefCopyWith<$Res>  {
  factory $RefCopyWith(Ref value, $Res Function(Ref) _then) = _$RefCopyWithImpl;
@useResult
$Res call({
 String id, String name
});




}
/// @nodoc
class _$RefCopyWithImpl<$Res>
    implements $RefCopyWith<$Res> {
  _$RefCopyWithImpl(this._self, this._then);

  final Ref _self;
  final $Res Function(Ref) _then;

/// Create a copy of Ref
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? name = null,}) {
  return _then(Ref(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,name: null == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String,
  ));
}

}


/// Adds pattern-matching-related methods to [Ref].
extension RefPatterns on Ref {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _Ref value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _Ref() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _Ref value)  $default,){
final _that = this;
switch (_that) {
case _Ref():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _Ref value)?  $default,){
final _that = this;
switch (_that) {
case _Ref() when $default != null:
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
case _Ref() when $default != null:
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
case _Ref():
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
case _Ref() when $default != null:
return $default(_that.id,_that.name);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _Ref implements Ref {
  const _Ref({required this.id, required this.name});
  factory _Ref.fromJson(Map<String, dynamic> json) => _$RefFromJson(json);

@override final  String id;
@override final  String name;

/// Create a copy of Ref
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$RefCopyWith<_Ref> get copyWith => __$RefCopyWithImpl<_Ref>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$RefToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _Ref&&(identical(other.id, id) || other.id == id)&&(identical(other.name, name) || other.name == name));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,id,name);
}

@override
String toString() {
    return 'Ref(id: $id, name: $name)';
}


}

/// @nodoc
abstract mixin class _$RefCopyWith<$Res> implements $RefCopyWith<$Res> {
  factory _$RefCopyWith(_Ref value, $Res Function(_Ref) _then) = __$RefCopyWithImpl;
@override @useResult
$Res call({
 String id, String name
});




}
/// @nodoc
class __$RefCopyWithImpl<$Res>
    implements _$RefCopyWith<$Res> {
  __$RefCopyWithImpl(this._self, this._then);

  final _Ref _self;
  final $Res Function(_Ref) _then;

/// Create a copy of Ref
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? name = null,}) {
  return _then(_Ref(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,name: null == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String,
  ));
}


}


/// @nodoc
mixin _$ScannedMenuItem {

 String get id; String get name; String? get description;
/// Create a copy of ScannedMenuItem
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$ScannedMenuItemCopyWith<ScannedMenuItem> get copyWith => _$ScannedMenuItemCopyWithImpl<ScannedMenuItem>(this as ScannedMenuItem, _$identity);

  /// Serializes this ScannedMenuItem to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as ScannedMenuItem;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is ScannedMenuItem&&(identical(other.id, _this.id) || other.id == _this.id)&&(identical(other.name, _this.name) || other.name == _this.name)&&(identical(other.description, _this.description) || other.description == _this.description));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as ScannedMenuItem;
  return Object.hash(runtimeType,_this.id,_this.name,_this.description);
}

@override
String toString() {
  final _this = this as ScannedMenuItem;
  return 'ScannedMenuItem(id: ${_this.id}, name: ${_this.name}, description: ${_this.description})';
}


}

/// @nodoc
abstract mixin class $ScannedMenuItemCopyWith<$Res>  {
  factory $ScannedMenuItemCopyWith(ScannedMenuItem value, $Res Function(ScannedMenuItem) _then) = _$ScannedMenuItemCopyWithImpl;
@useResult
$Res call({
 String id, String name, String? description
});




}
/// @nodoc
class _$ScannedMenuItemCopyWithImpl<$Res>
    implements $ScannedMenuItemCopyWith<$Res> {
  _$ScannedMenuItemCopyWithImpl(this._self, this._then);

  final ScannedMenuItem _self;
  final $Res Function(ScannedMenuItem) _then;

/// Create a copy of ScannedMenuItem
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? name = null,Object? description = freezed,}) {
  return _then(ScannedMenuItem(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,name: null == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String,description: freezed == description ? _self.description : description // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}

}


/// Adds pattern-matching-related methods to [ScannedMenuItem].
extension ScannedMenuItemPatterns on ScannedMenuItem {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _ScannedMenuItem value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _ScannedMenuItem() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _ScannedMenuItem value)  $default,){
final _that = this;
switch (_that) {
case _ScannedMenuItem():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _ScannedMenuItem value)?  $default,){
final _that = this;
switch (_that) {
case _ScannedMenuItem() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String id,  String name,  String? description)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _ScannedMenuItem() when $default != null:
return $default(_that.id,_that.name,_that.description);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String id,  String name,  String? description)  $default,) {final _that = this;
switch (_that) {
case _ScannedMenuItem():
return $default(_that.id,_that.name,_that.description);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String id,  String name,  String? description)?  $default,) {final _that = this;
switch (_that) {
case _ScannedMenuItem() when $default != null:
return $default(_that.id,_that.name,_that.description);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _ScannedMenuItem implements ScannedMenuItem {
  const _ScannedMenuItem({required this.id, required this.name, this.description});
  factory _ScannedMenuItem.fromJson(Map<String, dynamic> json) => _$ScannedMenuItemFromJson(json);

@override final  String id;
@override final  String name;
@override final  String? description;

/// Create a copy of ScannedMenuItem
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$ScannedMenuItemCopyWith<_ScannedMenuItem> get copyWith => __$ScannedMenuItemCopyWithImpl<_ScannedMenuItem>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$ScannedMenuItemToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _ScannedMenuItem&&(identical(other.id, id) || other.id == id)&&(identical(other.name, name) || other.name == name)&&(identical(other.description, description) || other.description == description));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,id,name,description);
}

@override
String toString() {
    return 'ScannedMenuItem(id: $id, name: $name, description: $description)';
}


}

/// @nodoc
abstract mixin class _$ScannedMenuItemCopyWith<$Res> implements $ScannedMenuItemCopyWith<$Res> {
  factory _$ScannedMenuItemCopyWith(_ScannedMenuItem value, $Res Function(_ScannedMenuItem) _then) = __$ScannedMenuItemCopyWithImpl;
@override @useResult
$Res call({
 String id, String name, String? description
});




}
/// @nodoc
class __$ScannedMenuItemCopyWithImpl<$Res>
    implements _$ScannedMenuItemCopyWith<$Res> {
  __$ScannedMenuItemCopyWithImpl(this._self, this._then);

  final _ScannedMenuItem _self;
  final $Res Function(_ScannedMenuItem) _then;

/// Create a copy of ScannedMenuItem
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? name = null,Object? description = freezed,}) {
  return _then(_ScannedMenuItem(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,name: null == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String,description: freezed == description ? _self.description : description // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}


}


/// @nodoc
mixin _$ScannedMenu {

 String get id; String get name; String? get description; String get regularPrice; String get currency; List<ScannedMenuItem> get items;
/// Create a copy of ScannedMenu
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$ScannedMenuCopyWith<ScannedMenu> get copyWith => _$ScannedMenuCopyWithImpl<ScannedMenu>(this as ScannedMenu, _$identity);

  /// Serializes this ScannedMenu to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as ScannedMenu;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is ScannedMenu&&(identical(other.id, _this.id) || other.id == _this.id)&&(identical(other.name, _this.name) || other.name == _this.name)&&(identical(other.description, _this.description) || other.description == _this.description)&&(identical(other.regularPrice, _this.regularPrice) || other.regularPrice == _this.regularPrice)&&(identical(other.currency, _this.currency) || other.currency == _this.currency)&&const DeepCollectionEquality().equals(other.items, _this.items));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as ScannedMenu;
  return Object.hash(runtimeType,_this.id,_this.name,_this.description,_this.regularPrice,_this.currency,const DeepCollectionEquality().hash(_this.items));
}

@override
String toString() {
  final _this = this as ScannedMenu;
  return 'ScannedMenu(id: ${_this.id}, name: ${_this.name}, description: ${_this.description}, regularPrice: ${_this.regularPrice}, currency: ${_this.currency}, items: ${_this.items})';
}


}

/// @nodoc
abstract mixin class $ScannedMenuCopyWith<$Res>  {
  factory $ScannedMenuCopyWith(ScannedMenu value, $Res Function(ScannedMenu) _then) = _$ScannedMenuCopyWithImpl;
@useResult
$Res call({
 String id, String name, String? description, String regularPrice, String currency, List<ScannedMenuItem> items
});




}
/// @nodoc
class _$ScannedMenuCopyWithImpl<$Res>
    implements $ScannedMenuCopyWith<$Res> {
  _$ScannedMenuCopyWithImpl(this._self, this._then);

  final ScannedMenu _self;
  final $Res Function(ScannedMenu) _then;

/// Create a copy of ScannedMenu
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? name = null,Object? description = freezed,Object? regularPrice = null,Object? currency = null,Object? items = null,}) {
  return _then(ScannedMenu(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,name: null == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String,description: freezed == description ? _self.description : description // ignore: cast_nullable_to_non_nullable
as String?,regularPrice: null == regularPrice ? _self.regularPrice : regularPrice // ignore: cast_nullable_to_non_nullable
as String,currency: null == currency ? _self.currency : currency // ignore: cast_nullable_to_non_nullable
as String,items: null == items ? _self.items : items // ignore: cast_nullable_to_non_nullable
as List<ScannedMenuItem>,
  ));
}

}


/// Adds pattern-matching-related methods to [ScannedMenu].
extension ScannedMenuPatterns on ScannedMenu {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _ScannedMenu value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _ScannedMenu() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _ScannedMenu value)  $default,){
final _that = this;
switch (_that) {
case _ScannedMenu():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _ScannedMenu value)?  $default,){
final _that = this;
switch (_that) {
case _ScannedMenu() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String id,  String name,  String? description,  String regularPrice,  String currency,  List<ScannedMenuItem> items)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _ScannedMenu() when $default != null:
return $default(_that.id,_that.name,_that.description,_that.regularPrice,_that.currency,_that.items);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String id,  String name,  String? description,  String regularPrice,  String currency,  List<ScannedMenuItem> items)  $default,) {final _that = this;
switch (_that) {
case _ScannedMenu():
return $default(_that.id,_that.name,_that.description,_that.regularPrice,_that.currency,_that.items);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String id,  String name,  String? description,  String regularPrice,  String currency,  List<ScannedMenuItem> items)?  $default,) {final _that = this;
switch (_that) {
case _ScannedMenu() when $default != null:
return $default(_that.id,_that.name,_that.description,_that.regularPrice,_that.currency,_that.items);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _ScannedMenu implements ScannedMenu {
  const _ScannedMenu({required this.id, required this.name, this.description, required this.regularPrice, required this.currency,  List<ScannedMenuItem> items = const <ScannedMenuItem>[]}): _items = items;
  factory _ScannedMenu.fromJson(Map<String, dynamic> json) => _$ScannedMenuFromJson(json);

@override final  String id;
@override final  String name;
@override final  String? description;
@override final  String regularPrice;
@override final  String currency;
 final  List<ScannedMenuItem> _items;
@override@JsonKey() List<ScannedMenuItem> get items {
  if (_items is EqualUnmodifiableListView) return _items;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_items);
}


/// Create a copy of ScannedMenu
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$ScannedMenuCopyWith<_ScannedMenu> get copyWith => __$ScannedMenuCopyWithImpl<_ScannedMenu>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$ScannedMenuToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _ScannedMenu&&(identical(other.id, id) || other.id == id)&&(identical(other.name, name) || other.name == name)&&(identical(other.description, description) || other.description == description)&&(identical(other.regularPrice, regularPrice) || other.regularPrice == regularPrice)&&(identical(other.currency, currency) || other.currency == currency)&&const DeepCollectionEquality().equals(other.items, _items));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,id,name,description,regularPrice,currency,const DeepCollectionEquality().hash(_items));
}

@override
String toString() {
    return 'ScannedMenu(id: $id, name: $name, description: $description, regularPrice: $regularPrice, currency: $currency, items: $items)';
}


}

/// @nodoc
abstract mixin class _$ScannedMenuCopyWith<$Res> implements $ScannedMenuCopyWith<$Res> {
  factory _$ScannedMenuCopyWith(_ScannedMenu value, $Res Function(_ScannedMenu) _then) = __$ScannedMenuCopyWithImpl;
@override @useResult
$Res call({
 String id, String name, String? description, String regularPrice, String currency, List<ScannedMenuItem> items
});




}
/// @nodoc
class __$ScannedMenuCopyWithImpl<$Res>
    implements _$ScannedMenuCopyWith<$Res> {
  __$ScannedMenuCopyWithImpl(this._self, this._then);

  final _ScannedMenu _self;
  final $Res Function(_ScannedMenu) _then;

/// Create a copy of ScannedMenu
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? name = null,Object? description = freezed,Object? regularPrice = null,Object? currency = null,Object? items = null,}) {
  return _then(_ScannedMenu(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,name: null == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String,description: freezed == description ? _self.description : description // ignore: cast_nullable_to_non_nullable
as String?,regularPrice: null == regularPrice ? _self.regularPrice : regularPrice // ignore: cast_nullable_to_non_nullable
as String,currency: null == currency ? _self.currency : currency // ignore: cast_nullable_to_non_nullable
as String,items: null == items ? _self._items : items // ignore: cast_nullable_to_non_nullable
as List<ScannedMenuItem>,
  ));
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
mixin _$Customer {

 String get displayName;
/// Create a copy of Customer
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$CustomerCopyWith<Customer> get copyWith => _$CustomerCopyWithImpl<Customer>(this as Customer, _$identity);

  /// Serializes this Customer to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as Customer;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is Customer&&(identical(other.displayName, _this.displayName) || other.displayName == _this.displayName));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as Customer;
  return Object.hash(runtimeType,_this.displayName);
}

@override
String toString() {
  final _this = this as Customer;
  return 'Customer(displayName: ${_this.displayName})';
}


}

/// @nodoc
abstract mixin class $CustomerCopyWith<$Res>  {
  factory $CustomerCopyWith(Customer value, $Res Function(Customer) _then) = _$CustomerCopyWithImpl;
@useResult
$Res call({
 String displayName
});




}
/// @nodoc
class _$CustomerCopyWithImpl<$Res>
    implements $CustomerCopyWith<$Res> {
  _$CustomerCopyWithImpl(this._self, this._then);

  final Customer _self;
  final $Res Function(Customer) _then;

/// Create a copy of Customer
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? displayName = null,}) {
  return _then(Customer(
displayName: null == displayName ? _self.displayName : displayName // ignore: cast_nullable_to_non_nullable
as String,
  ));
}

}


/// Adds pattern-matching-related methods to [Customer].
extension CustomerPatterns on Customer {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _Customer value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _Customer() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _Customer value)  $default,){
final _that = this;
switch (_that) {
case _Customer():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _Customer value)?  $default,){
final _that = this;
switch (_that) {
case _Customer() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String displayName)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _Customer() when $default != null:
return $default(_that.displayName);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String displayName)  $default,) {final _that = this;
switch (_that) {
case _Customer():
return $default(_that.displayName);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String displayName)?  $default,) {final _that = this;
switch (_that) {
case _Customer() when $default != null:
return $default(_that.displayName);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _Customer implements Customer {
  const _Customer({required this.displayName});
  factory _Customer.fromJson(Map<String, dynamic> json) => _$CustomerFromJson(json);

@override final  String displayName;

/// Create a copy of Customer
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$CustomerCopyWith<_Customer> get copyWith => __$CustomerCopyWithImpl<_Customer>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$CustomerToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _Customer&&(identical(other.displayName, displayName) || other.displayName == displayName));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,displayName);
}

@override
String toString() {
    return 'Customer(displayName: $displayName)';
}


}

/// @nodoc
abstract mixin class _$CustomerCopyWith<$Res> implements $CustomerCopyWith<$Res> {
  factory _$CustomerCopyWith(_Customer value, $Res Function(_Customer) _then) = __$CustomerCopyWithImpl;
@override @useResult
$Res call({
 String displayName
});




}
/// @nodoc
class __$CustomerCopyWithImpl<$Res>
    implements _$CustomerCopyWith<$Res> {
  __$CustomerCopyWithImpl(this._self, this._then);

  final _Customer _self;
  final $Res Function(_Customer) _then;

/// Create a copy of Customer
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? displayName = null,}) {
  return _then(_Customer(
displayName: null == displayName ? _self.displayName : displayName // ignore: cast_nullable_to_non_nullable
as String,
  ));
}


}


/// @nodoc
mixin _$CustomerPlan {

 String get planName; DateTime? get endsAt;
/// Create a copy of CustomerPlan
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$CustomerPlanCopyWith<CustomerPlan> get copyWith => _$CustomerPlanCopyWithImpl<CustomerPlan>(this as CustomerPlan, _$identity);

  /// Serializes this CustomerPlan to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as CustomerPlan;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is CustomerPlan&&(identical(other.planName, _this.planName) || other.planName == _this.planName)&&(identical(other.endsAt, _this.endsAt) || other.endsAt == _this.endsAt));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as CustomerPlan;
  return Object.hash(runtimeType,_this.planName,_this.endsAt);
}

@override
String toString() {
  final _this = this as CustomerPlan;
  return 'CustomerPlan(planName: ${_this.planName}, endsAt: ${_this.endsAt})';
}


}

/// @nodoc
abstract mixin class $CustomerPlanCopyWith<$Res>  {
  factory $CustomerPlanCopyWith(CustomerPlan value, $Res Function(CustomerPlan) _then) = _$CustomerPlanCopyWithImpl;
@useResult
$Res call({
 String planName, DateTime? endsAt
});




}
/// @nodoc
class _$CustomerPlanCopyWithImpl<$Res>
    implements $CustomerPlanCopyWith<$Res> {
  _$CustomerPlanCopyWithImpl(this._self, this._then);

  final CustomerPlan _self;
  final $Res Function(CustomerPlan) _then;

/// Create a copy of CustomerPlan
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? planName = null,Object? endsAt = freezed,}) {
  return _then(CustomerPlan(
planName: null == planName ? _self.planName : planName // ignore: cast_nullable_to_non_nullable
as String,endsAt: freezed == endsAt ? _self.endsAt : endsAt // ignore: cast_nullable_to_non_nullable
as DateTime?,
  ));
}

}


/// Adds pattern-matching-related methods to [CustomerPlan].
extension CustomerPlanPatterns on CustomerPlan {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _CustomerPlan value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _CustomerPlan() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _CustomerPlan value)  $default,){
final _that = this;
switch (_that) {
case _CustomerPlan():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _CustomerPlan value)?  $default,){
final _that = this;
switch (_that) {
case _CustomerPlan() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String planName,  DateTime? endsAt)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _CustomerPlan() when $default != null:
return $default(_that.planName,_that.endsAt);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String planName,  DateTime? endsAt)  $default,) {final _that = this;
switch (_that) {
case _CustomerPlan():
return $default(_that.planName,_that.endsAt);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String planName,  DateTime? endsAt)?  $default,) {final _that = this;
switch (_that) {
case _CustomerPlan() when $default != null:
return $default(_that.planName,_that.endsAt);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _CustomerPlan implements CustomerPlan {
  const _CustomerPlan({required this.planName, this.endsAt});
  factory _CustomerPlan.fromJson(Map<String, dynamic> json) => _$CustomerPlanFromJson(json);

@override final  String planName;
@override final  DateTime? endsAt;

/// Create a copy of CustomerPlan
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$CustomerPlanCopyWith<_CustomerPlan> get copyWith => __$CustomerPlanCopyWithImpl<_CustomerPlan>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$CustomerPlanToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _CustomerPlan&&(identical(other.planName, planName) || other.planName == planName)&&(identical(other.endsAt, endsAt) || other.endsAt == endsAt));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,planName,endsAt);
}

@override
String toString() {
    return 'CustomerPlan(planName: $planName, endsAt: $endsAt)';
}


}

/// @nodoc
abstract mixin class _$CustomerPlanCopyWith<$Res> implements $CustomerPlanCopyWith<$Res> {
  factory _$CustomerPlanCopyWith(_CustomerPlan value, $Res Function(_CustomerPlan) _then) = __$CustomerPlanCopyWithImpl;
@override @useResult
$Res call({
 String planName, DateTime? endsAt
});




}
/// @nodoc
class __$CustomerPlanCopyWithImpl<$Res>
    implements _$CustomerPlanCopyWith<$Res> {
  __$CustomerPlanCopyWithImpl(this._self, this._then);

  final _CustomerPlan _self;
  final $Res Function(_CustomerPlan) _then;

/// Create a copy of CustomerPlan
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? planName = null,Object? endsAt = freezed,}) {
  return _then(_CustomerPlan(
planName: null == planName ? _self.planName : planName // ignore: cast_nullable_to_non_nullable
as String,endsAt: freezed == endsAt ? _self.endsAt : endsAt // ignore: cast_nullable_to_non_nullable
as DateTime?,
  ));
}


}


/// @nodoc
mixin _$ScanVerification {

 String get status; String get verificationId; DateTime get verificationExpiresAt; String get tokenId; Customer get customer; Ref get restaurant; Ref get branch; ScannedMenu get menu; CustomerPlan get subscription; Remaining get remaining;
/// Create a copy of ScanVerification
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$ScanVerificationCopyWith<ScanVerification> get copyWith => _$ScanVerificationCopyWithImpl<ScanVerification>(this as ScanVerification, _$identity);

  /// Serializes this ScanVerification to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as ScanVerification;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is ScanVerification&&(identical(other.status, _this.status) || other.status == _this.status)&&(identical(other.verificationId, _this.verificationId) || other.verificationId == _this.verificationId)&&(identical(other.verificationExpiresAt, _this.verificationExpiresAt) || other.verificationExpiresAt == _this.verificationExpiresAt)&&(identical(other.tokenId, _this.tokenId) || other.tokenId == _this.tokenId)&&(identical(other.customer, _this.customer) || other.customer == _this.customer)&&(identical(other.restaurant, _this.restaurant) || other.restaurant == _this.restaurant)&&(identical(other.branch, _this.branch) || other.branch == _this.branch)&&(identical(other.menu, _this.menu) || other.menu == _this.menu)&&(identical(other.subscription, _this.subscription) || other.subscription == _this.subscription)&&(identical(other.remaining, _this.remaining) || other.remaining == _this.remaining));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as ScanVerification;
  return Object.hash(runtimeType,_this.status,_this.verificationId,_this.verificationExpiresAt,_this.tokenId,_this.customer,_this.restaurant,_this.branch,_this.menu,_this.subscription,_this.remaining);
}

@override
String toString() {
  final _this = this as ScanVerification;
  return 'ScanVerification(status: ${_this.status}, verificationId: ${_this.verificationId}, verificationExpiresAt: ${_this.verificationExpiresAt}, tokenId: ${_this.tokenId}, customer: ${_this.customer}, restaurant: ${_this.restaurant}, branch: ${_this.branch}, menu: ${_this.menu}, subscription: ${_this.subscription}, remaining: ${_this.remaining})';
}


}

/// @nodoc
abstract mixin class $ScanVerificationCopyWith<$Res>  {
  factory $ScanVerificationCopyWith(ScanVerification value, $Res Function(ScanVerification) _then) = _$ScanVerificationCopyWithImpl;
@useResult
$Res call({
 String status, String verificationId, DateTime verificationExpiresAt, String tokenId, Customer customer, Ref restaurant, Ref branch, ScannedMenu menu, CustomerPlan subscription, Remaining remaining
});


$CustomerCopyWith<$Res> get customer;$RefCopyWith<$Res> get restaurant;$RefCopyWith<$Res> get branch;$ScannedMenuCopyWith<$Res> get menu;$CustomerPlanCopyWith<$Res> get subscription;$RemainingCopyWith<$Res> get remaining;

}
/// @nodoc
class _$ScanVerificationCopyWithImpl<$Res>
    implements $ScanVerificationCopyWith<$Res> {
  _$ScanVerificationCopyWithImpl(this._self, this._then);

  final ScanVerification _self;
  final $Res Function(ScanVerification) _then;

/// Create a copy of ScanVerification
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? status = null,Object? verificationId = null,Object? verificationExpiresAt = null,Object? tokenId = null,Object? customer = null,Object? restaurant = null,Object? branch = null,Object? menu = null,Object? subscription = null,Object? remaining = null,}) {
  return _then(ScanVerification(
status: null == status ? _self.status : status // ignore: cast_nullable_to_non_nullable
as String,verificationId: null == verificationId ? _self.verificationId : verificationId // ignore: cast_nullable_to_non_nullable
as String,verificationExpiresAt: null == verificationExpiresAt ? _self.verificationExpiresAt : verificationExpiresAt // ignore: cast_nullable_to_non_nullable
as DateTime,tokenId: null == tokenId ? _self.tokenId : tokenId // ignore: cast_nullable_to_non_nullable
as String,customer: null == customer ? _self.customer : customer // ignore: cast_nullable_to_non_nullable
as Customer,restaurant: null == restaurant ? _self.restaurant : restaurant // ignore: cast_nullable_to_non_nullable
as Ref,branch: null == branch ? _self.branch : branch // ignore: cast_nullable_to_non_nullable
as Ref,menu: null == menu ? _self.menu : menu // ignore: cast_nullable_to_non_nullable
as ScannedMenu,subscription: null == subscription ? _self.subscription : subscription // ignore: cast_nullable_to_non_nullable
as CustomerPlan,remaining: null == remaining ? _self.remaining : remaining // ignore: cast_nullable_to_non_nullable
as Remaining,
  ));
}
/// Create a copy of ScanVerification
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$CustomerCopyWith<$Res> get customer {
  
  return $CustomerCopyWith<$Res>(_self.customer, (value) {
    return _then(_self.copyWith(customer: value));
  });
}/// Create a copy of ScanVerification
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$RefCopyWith<$Res> get restaurant {
  
  return $RefCopyWith<$Res>(_self.restaurant, (value) {
    return _then(_self.copyWith(restaurant: value));
  });
}/// Create a copy of ScanVerification
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$RefCopyWith<$Res> get branch {
  
  return $RefCopyWith<$Res>(_self.branch, (value) {
    return _then(_self.copyWith(branch: value));
  });
}/// Create a copy of ScanVerification
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$ScannedMenuCopyWith<$Res> get menu {
  
  return $ScannedMenuCopyWith<$Res>(_self.menu, (value) {
    return _then(_self.copyWith(menu: value));
  });
}/// Create a copy of ScanVerification
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$CustomerPlanCopyWith<$Res> get subscription {
  
  return $CustomerPlanCopyWith<$Res>(_self.subscription, (value) {
    return _then(_self.copyWith(subscription: value));
  });
}/// Create a copy of ScanVerification
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$RemainingCopyWith<$Res> get remaining {
  
  return $RemainingCopyWith<$Res>(_self.remaining, (value) {
    return _then(_self.copyWith(remaining: value));
  });
}
}


/// Adds pattern-matching-related methods to [ScanVerification].
extension ScanVerificationPatterns on ScanVerification {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _ScanVerification value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _ScanVerification() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _ScanVerification value)  $default,){
final _that = this;
switch (_that) {
case _ScanVerification():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _ScanVerification value)?  $default,){
final _that = this;
switch (_that) {
case _ScanVerification() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String status,  String verificationId,  DateTime verificationExpiresAt,  String tokenId,  Customer customer,  Ref restaurant,  Ref branch,  ScannedMenu menu,  CustomerPlan subscription,  Remaining remaining)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _ScanVerification() when $default != null:
return $default(_that.status,_that.verificationId,_that.verificationExpiresAt,_that.tokenId,_that.customer,_that.restaurant,_that.branch,_that.menu,_that.subscription,_that.remaining);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String status,  String verificationId,  DateTime verificationExpiresAt,  String tokenId,  Customer customer,  Ref restaurant,  Ref branch,  ScannedMenu menu,  CustomerPlan subscription,  Remaining remaining)  $default,) {final _that = this;
switch (_that) {
case _ScanVerification():
return $default(_that.status,_that.verificationId,_that.verificationExpiresAt,_that.tokenId,_that.customer,_that.restaurant,_that.branch,_that.menu,_that.subscription,_that.remaining);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String status,  String verificationId,  DateTime verificationExpiresAt,  String tokenId,  Customer customer,  Ref restaurant,  Ref branch,  ScannedMenu menu,  CustomerPlan subscription,  Remaining remaining)?  $default,) {final _that = this;
switch (_that) {
case _ScanVerification() when $default != null:
return $default(_that.status,_that.verificationId,_that.verificationExpiresAt,_that.tokenId,_that.customer,_that.restaurant,_that.branch,_that.menu,_that.subscription,_that.remaining);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _ScanVerification implements ScanVerification {
  const _ScanVerification({required this.status, required this.verificationId, required this.verificationExpiresAt, required this.tokenId, required this.customer, required this.restaurant, required this.branch, required this.menu, required this.subscription, required this.remaining});
  factory _ScanVerification.fromJson(Map<String, dynamic> json) => _$ScanVerificationFromJson(json);

@override final  String status;
@override final  String verificationId;
@override final  DateTime verificationExpiresAt;
@override final  String tokenId;
@override final  Customer customer;
@override final  Ref restaurant;
@override final  Ref branch;
@override final  ScannedMenu menu;
@override final  CustomerPlan subscription;
@override final  Remaining remaining;

/// Create a copy of ScanVerification
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$ScanVerificationCopyWith<_ScanVerification> get copyWith => __$ScanVerificationCopyWithImpl<_ScanVerification>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$ScanVerificationToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _ScanVerification&&(identical(other.status, status) || other.status == status)&&(identical(other.verificationId, verificationId) || other.verificationId == verificationId)&&(identical(other.verificationExpiresAt, verificationExpiresAt) || other.verificationExpiresAt == verificationExpiresAt)&&(identical(other.tokenId, tokenId) || other.tokenId == tokenId)&&(identical(other.customer, customer) || other.customer == customer)&&(identical(other.restaurant, restaurant) || other.restaurant == restaurant)&&(identical(other.branch, branch) || other.branch == branch)&&(identical(other.menu, menu) || other.menu == menu)&&(identical(other.subscription, subscription) || other.subscription == subscription)&&(identical(other.remaining, remaining) || other.remaining == remaining));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,status,verificationId,verificationExpiresAt,tokenId,customer,restaurant,branch,menu,subscription,remaining);
}

@override
String toString() {
    return 'ScanVerification(status: $status, verificationId: $verificationId, verificationExpiresAt: $verificationExpiresAt, tokenId: $tokenId, customer: $customer, restaurant: $restaurant, branch: $branch, menu: $menu, subscription: $subscription, remaining: $remaining)';
}


}

/// @nodoc
abstract mixin class _$ScanVerificationCopyWith<$Res> implements $ScanVerificationCopyWith<$Res> {
  factory _$ScanVerificationCopyWith(_ScanVerification value, $Res Function(_ScanVerification) _then) = __$ScanVerificationCopyWithImpl;
@override @useResult
$Res call({
 String status, String verificationId, DateTime verificationExpiresAt, String tokenId, Customer customer, Ref restaurant, Ref branch, ScannedMenu menu, CustomerPlan subscription, Remaining remaining
});


@override $CustomerCopyWith<$Res> get customer;@override $RefCopyWith<$Res> get restaurant;@override $RefCopyWith<$Res> get branch;@override $ScannedMenuCopyWith<$Res> get menu;@override $CustomerPlanCopyWith<$Res> get subscription;@override $RemainingCopyWith<$Res> get remaining;

}
/// @nodoc
class __$ScanVerificationCopyWithImpl<$Res>
    implements _$ScanVerificationCopyWith<$Res> {
  __$ScanVerificationCopyWithImpl(this._self, this._then);

  final _ScanVerification _self;
  final $Res Function(_ScanVerification) _then;

/// Create a copy of ScanVerification
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? status = null,Object? verificationId = null,Object? verificationExpiresAt = null,Object? tokenId = null,Object? customer = null,Object? restaurant = null,Object? branch = null,Object? menu = null,Object? subscription = null,Object? remaining = null,}) {
  return _then(_ScanVerification(
status: null == status ? _self.status : status // ignore: cast_nullable_to_non_nullable
as String,verificationId: null == verificationId ? _self.verificationId : verificationId // ignore: cast_nullable_to_non_nullable
as String,verificationExpiresAt: null == verificationExpiresAt ? _self.verificationExpiresAt : verificationExpiresAt // ignore: cast_nullable_to_non_nullable
as DateTime,tokenId: null == tokenId ? _self.tokenId : tokenId // ignore: cast_nullable_to_non_nullable
as String,customer: null == customer ? _self.customer : customer // ignore: cast_nullable_to_non_nullable
as Customer,restaurant: null == restaurant ? _self.restaurant : restaurant // ignore: cast_nullable_to_non_nullable
as Ref,branch: null == branch ? _self.branch : branch // ignore: cast_nullable_to_non_nullable
as Ref,menu: null == menu ? _self.menu : menu // ignore: cast_nullable_to_non_nullable
as ScannedMenu,subscription: null == subscription ? _self.subscription : subscription // ignore: cast_nullable_to_non_nullable
as CustomerPlan,remaining: null == remaining ? _self.remaining : remaining // ignore: cast_nullable_to_non_nullable
as Remaining,
  ));
}

/// Create a copy of ScanVerification
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$CustomerCopyWith<$Res> get customer {
  
  return $CustomerCopyWith<$Res>(_self.customer, (value) {
    return _then(_self.copyWith(customer: value));
  });
}/// Create a copy of ScanVerification
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$RefCopyWith<$Res> get restaurant {
  
  return $RefCopyWith<$Res>(_self.restaurant, (value) {
    return _then(_self.copyWith(restaurant: value));
  });
}/// Create a copy of ScanVerification
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$RefCopyWith<$Res> get branch {
  
  return $RefCopyWith<$Res>(_self.branch, (value) {
    return _then(_self.copyWith(branch: value));
  });
}/// Create a copy of ScanVerification
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$ScannedMenuCopyWith<$Res> get menu {
  
  return $ScannedMenuCopyWith<$Res>(_self.menu, (value) {
    return _then(_self.copyWith(menu: value));
  });
}/// Create a copy of ScanVerification
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$CustomerPlanCopyWith<$Res> get subscription {
  
  return $CustomerPlanCopyWith<$Res>(_self.subscription, (value) {
    return _then(_self.copyWith(subscription: value));
  });
}/// Create a copy of ScanVerification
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
mixin _$RedemptionReceipt {

 String get id; String get transactionReference; DateTime get redeemedAt; String get menuNameSnapshot; String get restaurantPayoutAmountSnapshot; String get currency; Ref get branch;
/// Create a copy of RedemptionReceipt
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$RedemptionReceiptCopyWith<RedemptionReceipt> get copyWith => _$RedemptionReceiptCopyWithImpl<RedemptionReceipt>(this as RedemptionReceipt, _$identity);

  /// Serializes this RedemptionReceipt to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as RedemptionReceipt;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is RedemptionReceipt&&(identical(other.id, _this.id) || other.id == _this.id)&&(identical(other.transactionReference, _this.transactionReference) || other.transactionReference == _this.transactionReference)&&(identical(other.redeemedAt, _this.redeemedAt) || other.redeemedAt == _this.redeemedAt)&&(identical(other.menuNameSnapshot, _this.menuNameSnapshot) || other.menuNameSnapshot == _this.menuNameSnapshot)&&(identical(other.restaurantPayoutAmountSnapshot, _this.restaurantPayoutAmountSnapshot) || other.restaurantPayoutAmountSnapshot == _this.restaurantPayoutAmountSnapshot)&&(identical(other.currency, _this.currency) || other.currency == _this.currency)&&(identical(other.branch, _this.branch) || other.branch == _this.branch));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as RedemptionReceipt;
  return Object.hash(runtimeType,_this.id,_this.transactionReference,_this.redeemedAt,_this.menuNameSnapshot,_this.restaurantPayoutAmountSnapshot,_this.currency,_this.branch);
}

@override
String toString() {
  final _this = this as RedemptionReceipt;
  return 'RedemptionReceipt(id: ${_this.id}, transactionReference: ${_this.transactionReference}, redeemedAt: ${_this.redeemedAt}, menuNameSnapshot: ${_this.menuNameSnapshot}, restaurantPayoutAmountSnapshot: ${_this.restaurantPayoutAmountSnapshot}, currency: ${_this.currency}, branch: ${_this.branch})';
}


}

/// @nodoc
abstract mixin class $RedemptionReceiptCopyWith<$Res>  {
  factory $RedemptionReceiptCopyWith(RedemptionReceipt value, $Res Function(RedemptionReceipt) _then) = _$RedemptionReceiptCopyWithImpl;
@useResult
$Res call({
 String id, String transactionReference, DateTime redeemedAt, String menuNameSnapshot, String restaurantPayoutAmountSnapshot, String currency, Ref branch
});


$RefCopyWith<$Res> get branch;

}
/// @nodoc
class _$RedemptionReceiptCopyWithImpl<$Res>
    implements $RedemptionReceiptCopyWith<$Res> {
  _$RedemptionReceiptCopyWithImpl(this._self, this._then);

  final RedemptionReceipt _self;
  final $Res Function(RedemptionReceipt) _then;

/// Create a copy of RedemptionReceipt
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? transactionReference = null,Object? redeemedAt = null,Object? menuNameSnapshot = null,Object? restaurantPayoutAmountSnapshot = null,Object? currency = null,Object? branch = null,}) {
  return _then(RedemptionReceipt(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,transactionReference: null == transactionReference ? _self.transactionReference : transactionReference // ignore: cast_nullable_to_non_nullable
as String,redeemedAt: null == redeemedAt ? _self.redeemedAt : redeemedAt // ignore: cast_nullable_to_non_nullable
as DateTime,menuNameSnapshot: null == menuNameSnapshot ? _self.menuNameSnapshot : menuNameSnapshot // ignore: cast_nullable_to_non_nullable
as String,restaurantPayoutAmountSnapshot: null == restaurantPayoutAmountSnapshot ? _self.restaurantPayoutAmountSnapshot : restaurantPayoutAmountSnapshot // ignore: cast_nullable_to_non_nullable
as String,currency: null == currency ? _self.currency : currency // ignore: cast_nullable_to_non_nullable
as String,branch: null == branch ? _self.branch : branch // ignore: cast_nullable_to_non_nullable
as Ref,
  ));
}
/// Create a copy of RedemptionReceipt
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$RefCopyWith<$Res> get branch {
  
  return $RefCopyWith<$Res>(_self.branch, (value) {
    return _then(_self.copyWith(branch: value));
  });
}
}


/// Adds pattern-matching-related methods to [RedemptionReceipt].
extension RedemptionReceiptPatterns on RedemptionReceipt {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _RedemptionReceipt value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _RedemptionReceipt() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _RedemptionReceipt value)  $default,){
final _that = this;
switch (_that) {
case _RedemptionReceipt():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _RedemptionReceipt value)?  $default,){
final _that = this;
switch (_that) {
case _RedemptionReceipt() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String id,  String transactionReference,  DateTime redeemedAt,  String menuNameSnapshot,  String restaurantPayoutAmountSnapshot,  String currency,  Ref branch)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _RedemptionReceipt() when $default != null:
return $default(_that.id,_that.transactionReference,_that.redeemedAt,_that.menuNameSnapshot,_that.restaurantPayoutAmountSnapshot,_that.currency,_that.branch);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String id,  String transactionReference,  DateTime redeemedAt,  String menuNameSnapshot,  String restaurantPayoutAmountSnapshot,  String currency,  Ref branch)  $default,) {final _that = this;
switch (_that) {
case _RedemptionReceipt():
return $default(_that.id,_that.transactionReference,_that.redeemedAt,_that.menuNameSnapshot,_that.restaurantPayoutAmountSnapshot,_that.currency,_that.branch);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String id,  String transactionReference,  DateTime redeemedAt,  String menuNameSnapshot,  String restaurantPayoutAmountSnapshot,  String currency,  Ref branch)?  $default,) {final _that = this;
switch (_that) {
case _RedemptionReceipt() when $default != null:
return $default(_that.id,_that.transactionReference,_that.redeemedAt,_that.menuNameSnapshot,_that.restaurantPayoutAmountSnapshot,_that.currency,_that.branch);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _RedemptionReceipt implements RedemptionReceipt {
  const _RedemptionReceipt({required this.id, required this.transactionReference, required this.redeemedAt, required this.menuNameSnapshot, required this.restaurantPayoutAmountSnapshot, required this.currency, required this.branch});
  factory _RedemptionReceipt.fromJson(Map<String, dynamic> json) => _$RedemptionReceiptFromJson(json);

@override final  String id;
@override final  String transactionReference;
@override final  DateTime redeemedAt;
@override final  String menuNameSnapshot;
@override final  String restaurantPayoutAmountSnapshot;
@override final  String currency;
@override final  Ref branch;

/// Create a copy of RedemptionReceipt
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$RedemptionReceiptCopyWith<_RedemptionReceipt> get copyWith => __$RedemptionReceiptCopyWithImpl<_RedemptionReceipt>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$RedemptionReceiptToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _RedemptionReceipt&&(identical(other.id, id) || other.id == id)&&(identical(other.transactionReference, transactionReference) || other.transactionReference == transactionReference)&&(identical(other.redeemedAt, redeemedAt) || other.redeemedAt == redeemedAt)&&(identical(other.menuNameSnapshot, menuNameSnapshot) || other.menuNameSnapshot == menuNameSnapshot)&&(identical(other.restaurantPayoutAmountSnapshot, restaurantPayoutAmountSnapshot) || other.restaurantPayoutAmountSnapshot == restaurantPayoutAmountSnapshot)&&(identical(other.currency, currency) || other.currency == currency)&&(identical(other.branch, branch) || other.branch == branch));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,id,transactionReference,redeemedAt,menuNameSnapshot,restaurantPayoutAmountSnapshot,currency,branch);
}

@override
String toString() {
    return 'RedemptionReceipt(id: $id, transactionReference: $transactionReference, redeemedAt: $redeemedAt, menuNameSnapshot: $menuNameSnapshot, restaurantPayoutAmountSnapshot: $restaurantPayoutAmountSnapshot, currency: $currency, branch: $branch)';
}


}

/// @nodoc
abstract mixin class _$RedemptionReceiptCopyWith<$Res> implements $RedemptionReceiptCopyWith<$Res> {
  factory _$RedemptionReceiptCopyWith(_RedemptionReceipt value, $Res Function(_RedemptionReceipt) _then) = __$RedemptionReceiptCopyWithImpl;
@override @useResult
$Res call({
 String id, String transactionReference, DateTime redeemedAt, String menuNameSnapshot, String restaurantPayoutAmountSnapshot, String currency, Ref branch
});


@override $RefCopyWith<$Res> get branch;

}
/// @nodoc
class __$RedemptionReceiptCopyWithImpl<$Res>
    implements _$RedemptionReceiptCopyWith<$Res> {
  __$RedemptionReceiptCopyWithImpl(this._self, this._then);

  final _RedemptionReceipt _self;
  final $Res Function(_RedemptionReceipt) _then;

/// Create a copy of RedemptionReceipt
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? transactionReference = null,Object? redeemedAt = null,Object? menuNameSnapshot = null,Object? restaurantPayoutAmountSnapshot = null,Object? currency = null,Object? branch = null,}) {
  return _then(_RedemptionReceipt(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,transactionReference: null == transactionReference ? _self.transactionReference : transactionReference // ignore: cast_nullable_to_non_nullable
as String,redeemedAt: null == redeemedAt ? _self.redeemedAt : redeemedAt // ignore: cast_nullable_to_non_nullable
as DateTime,menuNameSnapshot: null == menuNameSnapshot ? _self.menuNameSnapshot : menuNameSnapshot // ignore: cast_nullable_to_non_nullable
as String,restaurantPayoutAmountSnapshot: null == restaurantPayoutAmountSnapshot ? _self.restaurantPayoutAmountSnapshot : restaurantPayoutAmountSnapshot // ignore: cast_nullable_to_non_nullable
as String,currency: null == currency ? _self.currency : currency // ignore: cast_nullable_to_non_nullable
as String,branch: null == branch ? _self.branch : branch // ignore: cast_nullable_to_non_nullable
as Ref,
  ));
}

/// Create a copy of RedemptionReceipt
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$RefCopyWith<$Res> get branch {
  
  return $RefCopyWith<$Res>(_self.branch, (value) {
    return _then(_self.copyWith(branch: value));
  });
}
}


/// @nodoc
mixin _$Confirmation {

 String get status; RedemptionReceipt get redemption; bool get replayed;
/// Create a copy of Confirmation
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$ConfirmationCopyWith<Confirmation> get copyWith => _$ConfirmationCopyWithImpl<Confirmation>(this as Confirmation, _$identity);

  /// Serializes this Confirmation to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as Confirmation;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is Confirmation&&(identical(other.status, _this.status) || other.status == _this.status)&&(identical(other.redemption, _this.redemption) || other.redemption == _this.redemption)&&(identical(other.replayed, _this.replayed) || other.replayed == _this.replayed));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as Confirmation;
  return Object.hash(runtimeType,_this.status,_this.redemption,_this.replayed);
}

@override
String toString() {
  final _this = this as Confirmation;
  return 'Confirmation(status: ${_this.status}, redemption: ${_this.redemption}, replayed: ${_this.replayed})';
}


}

/// @nodoc
abstract mixin class $ConfirmationCopyWith<$Res>  {
  factory $ConfirmationCopyWith(Confirmation value, $Res Function(Confirmation) _then) = _$ConfirmationCopyWithImpl;
@useResult
$Res call({
 String status, RedemptionReceipt redemption, bool replayed
});


$RedemptionReceiptCopyWith<$Res> get redemption;

}
/// @nodoc
class _$ConfirmationCopyWithImpl<$Res>
    implements $ConfirmationCopyWith<$Res> {
  _$ConfirmationCopyWithImpl(this._self, this._then);

  final Confirmation _self;
  final $Res Function(Confirmation) _then;

/// Create a copy of Confirmation
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? status = null,Object? redemption = null,Object? replayed = null,}) {
  return _then(Confirmation(
status: null == status ? _self.status : status // ignore: cast_nullable_to_non_nullable
as String,redemption: null == redemption ? _self.redemption : redemption // ignore: cast_nullable_to_non_nullable
as RedemptionReceipt,replayed: null == replayed ? _self.replayed : replayed // ignore: cast_nullable_to_non_nullable
as bool,
  ));
}
/// Create a copy of Confirmation
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$RedemptionReceiptCopyWith<$Res> get redemption {
  
  return $RedemptionReceiptCopyWith<$Res>(_self.redemption, (value) {
    return _then(_self.copyWith(redemption: value));
  });
}
}


/// Adds pattern-matching-related methods to [Confirmation].
extension ConfirmationPatterns on Confirmation {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _Confirmation value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _Confirmation() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _Confirmation value)  $default,){
final _that = this;
switch (_that) {
case _Confirmation():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _Confirmation value)?  $default,){
final _that = this;
switch (_that) {
case _Confirmation() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String status,  RedemptionReceipt redemption,  bool replayed)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _Confirmation() when $default != null:
return $default(_that.status,_that.redemption,_that.replayed);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String status,  RedemptionReceipt redemption,  bool replayed)  $default,) {final _that = this;
switch (_that) {
case _Confirmation():
return $default(_that.status,_that.redemption,_that.replayed);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String status,  RedemptionReceipt redemption,  bool replayed)?  $default,) {final _that = this;
switch (_that) {
case _Confirmation() when $default != null:
return $default(_that.status,_that.redemption,_that.replayed);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _Confirmation implements Confirmation {
  const _Confirmation({required this.status, required this.redemption, this.replayed = false});
  factory _Confirmation.fromJson(Map<String, dynamic> json) => _$ConfirmationFromJson(json);

@override final  String status;
@override final  RedemptionReceipt redemption;
@override@JsonKey() final  bool replayed;

/// Create a copy of Confirmation
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$ConfirmationCopyWith<_Confirmation> get copyWith => __$ConfirmationCopyWithImpl<_Confirmation>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$ConfirmationToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _Confirmation&&(identical(other.status, status) || other.status == status)&&(identical(other.redemption, redemption) || other.redemption == redemption)&&(identical(other.replayed, replayed) || other.replayed == replayed));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,status,redemption,replayed);
}

@override
String toString() {
    return 'Confirmation(status: $status, redemption: $redemption, replayed: $replayed)';
}


}

/// @nodoc
abstract mixin class _$ConfirmationCopyWith<$Res> implements $ConfirmationCopyWith<$Res> {
  factory _$ConfirmationCopyWith(_Confirmation value, $Res Function(_Confirmation) _then) = __$ConfirmationCopyWithImpl;
@override @useResult
$Res call({
 String status, RedemptionReceipt redemption, bool replayed
});


@override $RedemptionReceiptCopyWith<$Res> get redemption;

}
/// @nodoc
class __$ConfirmationCopyWithImpl<$Res>
    implements _$ConfirmationCopyWith<$Res> {
  __$ConfirmationCopyWithImpl(this._self, this._then);

  final _Confirmation _self;
  final $Res Function(_Confirmation) _then;

/// Create a copy of Confirmation
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? status = null,Object? redemption = null,Object? replayed = null,}) {
  return _then(_Confirmation(
status: null == status ? _self.status : status // ignore: cast_nullable_to_non_nullable
as String,redemption: null == redemption ? _self.redemption : redemption // ignore: cast_nullable_to_non_nullable
as RedemptionReceipt,replayed: null == replayed ? _self.replayed : replayed // ignore: cast_nullable_to_non_nullable
as bool,
  ));
}

/// Create a copy of Confirmation
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$RedemptionReceiptCopyWith<$Res> get redemption {
  
  return $RedemptionReceiptCopyWith<$Res>(_self.redemption, (value) {
    return _then(_self.copyWith(redemption: value));
  });
}
}

// dart format on
