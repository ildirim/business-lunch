// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'statistics_models.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$Payable {

 String get currency; int get count; String get payoutAmount;
/// Create a copy of Payable
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$PayableCopyWith<Payable> get copyWith => _$PayableCopyWithImpl<Payable>(this as Payable, _$identity);

  /// Serializes this Payable to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as Payable;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is Payable&&(identical(other.currency, _this.currency) || other.currency == _this.currency)&&(identical(other.count, _this.count) || other.count == _this.count)&&(identical(other.payoutAmount, _this.payoutAmount) || other.payoutAmount == _this.payoutAmount));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as Payable;
  return Object.hash(runtimeType,_this.currency,_this.count,_this.payoutAmount);
}

@override
String toString() {
  final _this = this as Payable;
  return 'Payable(currency: ${_this.currency}, count: ${_this.count}, payoutAmount: ${_this.payoutAmount})';
}


}

/// @nodoc
abstract mixin class $PayableCopyWith<$Res>  {
  factory $PayableCopyWith(Payable value, $Res Function(Payable) _then) = _$PayableCopyWithImpl;
@useResult
$Res call({
 String currency, int count, String payoutAmount
});




}
/// @nodoc
class _$PayableCopyWithImpl<$Res>
    implements $PayableCopyWith<$Res> {
  _$PayableCopyWithImpl(this._self, this._then);

  final Payable _self;
  final $Res Function(Payable) _then;

/// Create a copy of Payable
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? currency = null,Object? count = null,Object? payoutAmount = null,}) {
  return _then(Payable(
currency: null == currency ? _self.currency : currency // ignore: cast_nullable_to_non_nullable
as String,count: null == count ? _self.count : count // ignore: cast_nullable_to_non_nullable
as int,payoutAmount: null == payoutAmount ? _self.payoutAmount : payoutAmount // ignore: cast_nullable_to_non_nullable
as String,
  ));
}

}


/// Adds pattern-matching-related methods to [Payable].
extension PayablePatterns on Payable {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _Payable value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _Payable() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _Payable value)  $default,){
final _that = this;
switch (_that) {
case _Payable():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _Payable value)?  $default,){
final _that = this;
switch (_that) {
case _Payable() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String currency,  int count,  String payoutAmount)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _Payable() when $default != null:
return $default(_that.currency,_that.count,_that.payoutAmount);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String currency,  int count,  String payoutAmount)  $default,) {final _that = this;
switch (_that) {
case _Payable():
return $default(_that.currency,_that.count,_that.payoutAmount);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String currency,  int count,  String payoutAmount)?  $default,) {final _that = this;
switch (_that) {
case _Payable() when $default != null:
return $default(_that.currency,_that.count,_that.payoutAmount);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _Payable implements Payable {
  const _Payable({required this.currency, required this.count, required this.payoutAmount});
  factory _Payable.fromJson(Map<String, dynamic> json) => _$PayableFromJson(json);

@override final  String currency;
@override final  int count;
@override final  String payoutAmount;

/// Create a copy of Payable
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$PayableCopyWith<_Payable> get copyWith => __$PayableCopyWithImpl<_Payable>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$PayableToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _Payable&&(identical(other.currency, currency) || other.currency == currency)&&(identical(other.count, count) || other.count == count)&&(identical(other.payoutAmount, payoutAmount) || other.payoutAmount == payoutAmount));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,currency,count,payoutAmount);
}

@override
String toString() {
    return 'Payable(currency: $currency, count: $count, payoutAmount: $payoutAmount)';
}


}

/// @nodoc
abstract mixin class _$PayableCopyWith<$Res> implements $PayableCopyWith<$Res> {
  factory _$PayableCopyWith(_Payable value, $Res Function(_Payable) _then) = __$PayableCopyWithImpl;
@override @useResult
$Res call({
 String currency, int count, String payoutAmount
});




}
/// @nodoc
class __$PayableCopyWithImpl<$Res>
    implements _$PayableCopyWith<$Res> {
  __$PayableCopyWithImpl(this._self, this._then);

  final _Payable _self;
  final $Res Function(_Payable) _then;

/// Create a copy of Payable
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? currency = null,Object? count = null,Object? payoutAmount = null,}) {
  return _then(_Payable(
currency: null == currency ? _self.currency : currency // ignore: cast_nullable_to_non_nullable
as String,count: null == count ? _self.count : count // ignore: cast_nullable_to_non_nullable
as int,payoutAmount: null == payoutAmount ? _self.payoutAmount : payoutAmount // ignore: cast_nullable_to_non_nullable
as String,
  ));
}


}


/// @nodoc
mixin _$Totals {

 int get completed; int get cancelled; List<Payable> get payableByCurrency;
/// Create a copy of Totals
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$TotalsCopyWith<Totals> get copyWith => _$TotalsCopyWithImpl<Totals>(this as Totals, _$identity);

  /// Serializes this Totals to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as Totals;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is Totals&&(identical(other.completed, _this.completed) || other.completed == _this.completed)&&(identical(other.cancelled, _this.cancelled) || other.cancelled == _this.cancelled)&&const DeepCollectionEquality().equals(other.payableByCurrency, _this.payableByCurrency));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as Totals;
  return Object.hash(runtimeType,_this.completed,_this.cancelled,const DeepCollectionEquality().hash(_this.payableByCurrency));
}

@override
String toString() {
  final _this = this as Totals;
  return 'Totals(completed: ${_this.completed}, cancelled: ${_this.cancelled}, payableByCurrency: ${_this.payableByCurrency})';
}


}

/// @nodoc
abstract mixin class $TotalsCopyWith<$Res>  {
  factory $TotalsCopyWith(Totals value, $Res Function(Totals) _then) = _$TotalsCopyWithImpl;
@useResult
$Res call({
 int completed, int cancelled, List<Payable> payableByCurrency
});




}
/// @nodoc
class _$TotalsCopyWithImpl<$Res>
    implements $TotalsCopyWith<$Res> {
  _$TotalsCopyWithImpl(this._self, this._then);

  final Totals _self;
  final $Res Function(Totals) _then;

/// Create a copy of Totals
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? completed = null,Object? cancelled = null,Object? payableByCurrency = null,}) {
  return _then(Totals(
completed: null == completed ? _self.completed : completed // ignore: cast_nullable_to_non_nullable
as int,cancelled: null == cancelled ? _self.cancelled : cancelled // ignore: cast_nullable_to_non_nullable
as int,payableByCurrency: null == payableByCurrency ? _self.payableByCurrency : payableByCurrency // ignore: cast_nullable_to_non_nullable
as List<Payable>,
  ));
}

}


/// Adds pattern-matching-related methods to [Totals].
extension TotalsPatterns on Totals {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _Totals value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _Totals() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _Totals value)  $default,){
final _that = this;
switch (_that) {
case _Totals():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _Totals value)?  $default,){
final _that = this;
switch (_that) {
case _Totals() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( int completed,  int cancelled,  List<Payable> payableByCurrency)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _Totals() when $default != null:
return $default(_that.completed,_that.cancelled,_that.payableByCurrency);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( int completed,  int cancelled,  List<Payable> payableByCurrency)  $default,) {final _that = this;
switch (_that) {
case _Totals():
return $default(_that.completed,_that.cancelled,_that.payableByCurrency);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( int completed,  int cancelled,  List<Payable> payableByCurrency)?  $default,) {final _that = this;
switch (_that) {
case _Totals() when $default != null:
return $default(_that.completed,_that.cancelled,_that.payableByCurrency);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _Totals implements Totals {
  const _Totals({required this.completed, required this.cancelled,  List<Payable> payableByCurrency = const <Payable>[]}): _payableByCurrency = payableByCurrency;
  factory _Totals.fromJson(Map<String, dynamic> json) => _$TotalsFromJson(json);

@override final  int completed;
@override final  int cancelled;
 final  List<Payable> _payableByCurrency;
@override@JsonKey() List<Payable> get payableByCurrency {
  if (_payableByCurrency is EqualUnmodifiableListView) return _payableByCurrency;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_payableByCurrency);
}


/// Create a copy of Totals
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$TotalsCopyWith<_Totals> get copyWith => __$TotalsCopyWithImpl<_Totals>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$TotalsToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _Totals&&(identical(other.completed, completed) || other.completed == completed)&&(identical(other.cancelled, cancelled) || other.cancelled == cancelled)&&const DeepCollectionEquality().equals(other.payableByCurrency, _payableByCurrency));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,completed,cancelled,const DeepCollectionEquality().hash(_payableByCurrency));
}

@override
String toString() {
    return 'Totals(completed: $completed, cancelled: $cancelled, payableByCurrency: $payableByCurrency)';
}


}

/// @nodoc
abstract mixin class _$TotalsCopyWith<$Res> implements $TotalsCopyWith<$Res> {
  factory _$TotalsCopyWith(_Totals value, $Res Function(_Totals) _then) = __$TotalsCopyWithImpl;
@override @useResult
$Res call({
 int completed, int cancelled, List<Payable> payableByCurrency
});




}
/// @nodoc
class __$TotalsCopyWithImpl<$Res>
    implements _$TotalsCopyWith<$Res> {
  __$TotalsCopyWithImpl(this._self, this._then);

  final _Totals _self;
  final $Res Function(_Totals) _then;

/// Create a copy of Totals
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? completed = null,Object? cancelled = null,Object? payableByCurrency = null,}) {
  return _then(_Totals(
completed: null == completed ? _self.completed : completed // ignore: cast_nullable_to_non_nullable
as int,cancelled: null == cancelled ? _self.cancelled : cancelled // ignore: cast_nullable_to_non_nullable
as int,payableByCurrency: null == payableByCurrency ? _self._payableByCurrency : payableByCurrency // ignore: cast_nullable_to_non_nullable
as List<Payable>,
  ));
}


}


/// @nodoc
mixin _$DayCount {

 String get date; int get count;
/// Create a copy of DayCount
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$DayCountCopyWith<DayCount> get copyWith => _$DayCountCopyWithImpl<DayCount>(this as DayCount, _$identity);

  /// Serializes this DayCount to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as DayCount;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is DayCount&&(identical(other.date, _this.date) || other.date == _this.date)&&(identical(other.count, _this.count) || other.count == _this.count));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as DayCount;
  return Object.hash(runtimeType,_this.date,_this.count);
}

@override
String toString() {
  final _this = this as DayCount;
  return 'DayCount(date: ${_this.date}, count: ${_this.count})';
}


}

/// @nodoc
abstract mixin class $DayCountCopyWith<$Res>  {
  factory $DayCountCopyWith(DayCount value, $Res Function(DayCount) _then) = _$DayCountCopyWithImpl;
@useResult
$Res call({
 String date, int count
});




}
/// @nodoc
class _$DayCountCopyWithImpl<$Res>
    implements $DayCountCopyWith<$Res> {
  _$DayCountCopyWithImpl(this._self, this._then);

  final DayCount _self;
  final $Res Function(DayCount) _then;

/// Create a copy of DayCount
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? date = null,Object? count = null,}) {
  return _then(DayCount(
date: null == date ? _self.date : date // ignore: cast_nullable_to_non_nullable
as String,count: null == count ? _self.count : count // ignore: cast_nullable_to_non_nullable
as int,
  ));
}

}


/// Adds pattern-matching-related methods to [DayCount].
extension DayCountPatterns on DayCount {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _DayCount value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _DayCount() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _DayCount value)  $default,){
final _that = this;
switch (_that) {
case _DayCount():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _DayCount value)?  $default,){
final _that = this;
switch (_that) {
case _DayCount() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String date,  int count)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _DayCount() when $default != null:
return $default(_that.date,_that.count);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String date,  int count)  $default,) {final _that = this;
switch (_that) {
case _DayCount():
return $default(_that.date,_that.count);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String date,  int count)?  $default,) {final _that = this;
switch (_that) {
case _DayCount() when $default != null:
return $default(_that.date,_that.count);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _DayCount implements DayCount {
  const _DayCount({required this.date, required this.count});
  factory _DayCount.fromJson(Map<String, dynamic> json) => _$DayCountFromJson(json);

@override final  String date;
@override final  int count;

/// Create a copy of DayCount
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$DayCountCopyWith<_DayCount> get copyWith => __$DayCountCopyWithImpl<_DayCount>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$DayCountToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _DayCount&&(identical(other.date, date) || other.date == date)&&(identical(other.count, count) || other.count == count));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,date,count);
}

@override
String toString() {
    return 'DayCount(date: $date, count: $count)';
}


}

/// @nodoc
abstract mixin class _$DayCountCopyWith<$Res> implements $DayCountCopyWith<$Res> {
  factory _$DayCountCopyWith(_DayCount value, $Res Function(_DayCount) _then) = __$DayCountCopyWithImpl;
@override @useResult
$Res call({
 String date, int count
});




}
/// @nodoc
class __$DayCountCopyWithImpl<$Res>
    implements _$DayCountCopyWith<$Res> {
  __$DayCountCopyWithImpl(this._self, this._then);

  final _DayCount _self;
  final $Res Function(_DayCount) _then;

/// Create a copy of DayCount
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? date = null,Object? count = null,}) {
  return _then(_DayCount(
date: null == date ? _self.date : date // ignore: cast_nullable_to_non_nullable
as String,count: null == count ? _self.count : count // ignore: cast_nullable_to_non_nullable
as int,
  ));
}


}


/// @nodoc
mixin _$MenuCount {

 String get lunchMenuId; String get name; int get count;
/// Create a copy of MenuCount
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$MenuCountCopyWith<MenuCount> get copyWith => _$MenuCountCopyWithImpl<MenuCount>(this as MenuCount, _$identity);

  /// Serializes this MenuCount to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as MenuCount;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is MenuCount&&(identical(other.lunchMenuId, _this.lunchMenuId) || other.lunchMenuId == _this.lunchMenuId)&&(identical(other.name, _this.name) || other.name == _this.name)&&(identical(other.count, _this.count) || other.count == _this.count));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as MenuCount;
  return Object.hash(runtimeType,_this.lunchMenuId,_this.name,_this.count);
}

@override
String toString() {
  final _this = this as MenuCount;
  return 'MenuCount(lunchMenuId: ${_this.lunchMenuId}, name: ${_this.name}, count: ${_this.count})';
}


}

/// @nodoc
abstract mixin class $MenuCountCopyWith<$Res>  {
  factory $MenuCountCopyWith(MenuCount value, $Res Function(MenuCount) _then) = _$MenuCountCopyWithImpl;
@useResult
$Res call({
 String lunchMenuId, String name, int count
});




}
/// @nodoc
class _$MenuCountCopyWithImpl<$Res>
    implements $MenuCountCopyWith<$Res> {
  _$MenuCountCopyWithImpl(this._self, this._then);

  final MenuCount _self;
  final $Res Function(MenuCount) _then;

/// Create a copy of MenuCount
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? lunchMenuId = null,Object? name = null,Object? count = null,}) {
  return _then(MenuCount(
lunchMenuId: null == lunchMenuId ? _self.lunchMenuId : lunchMenuId // ignore: cast_nullable_to_non_nullable
as String,name: null == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String,count: null == count ? _self.count : count // ignore: cast_nullable_to_non_nullable
as int,
  ));
}

}


/// Adds pattern-matching-related methods to [MenuCount].
extension MenuCountPatterns on MenuCount {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _MenuCount value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _MenuCount() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _MenuCount value)  $default,){
final _that = this;
switch (_that) {
case _MenuCount():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _MenuCount value)?  $default,){
final _that = this;
switch (_that) {
case _MenuCount() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String lunchMenuId,  String name,  int count)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _MenuCount() when $default != null:
return $default(_that.lunchMenuId,_that.name,_that.count);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String lunchMenuId,  String name,  int count)  $default,) {final _that = this;
switch (_that) {
case _MenuCount():
return $default(_that.lunchMenuId,_that.name,_that.count);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String lunchMenuId,  String name,  int count)?  $default,) {final _that = this;
switch (_that) {
case _MenuCount() when $default != null:
return $default(_that.lunchMenuId,_that.name,_that.count);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _MenuCount implements MenuCount {
  const _MenuCount({required this.lunchMenuId, required this.name, required this.count});
  factory _MenuCount.fromJson(Map<String, dynamic> json) => _$MenuCountFromJson(json);

@override final  String lunchMenuId;
@override final  String name;
@override final  int count;

/// Create a copy of MenuCount
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$MenuCountCopyWith<_MenuCount> get copyWith => __$MenuCountCopyWithImpl<_MenuCount>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$MenuCountToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _MenuCount&&(identical(other.lunchMenuId, lunchMenuId) || other.lunchMenuId == lunchMenuId)&&(identical(other.name, name) || other.name == name)&&(identical(other.count, count) || other.count == count));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,lunchMenuId,name,count);
}

@override
String toString() {
    return 'MenuCount(lunchMenuId: $lunchMenuId, name: $name, count: $count)';
}


}

/// @nodoc
abstract mixin class _$MenuCountCopyWith<$Res> implements $MenuCountCopyWith<$Res> {
  factory _$MenuCountCopyWith(_MenuCount value, $Res Function(_MenuCount) _then) = __$MenuCountCopyWithImpl;
@override @useResult
$Res call({
 String lunchMenuId, String name, int count
});




}
/// @nodoc
class __$MenuCountCopyWithImpl<$Res>
    implements _$MenuCountCopyWith<$Res> {
  __$MenuCountCopyWithImpl(this._self, this._then);

  final _MenuCount _self;
  final $Res Function(_MenuCount) _then;

/// Create a copy of MenuCount
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? lunchMenuId = null,Object? name = null,Object? count = null,}) {
  return _then(_MenuCount(
lunchMenuId: null == lunchMenuId ? _self.lunchMenuId : lunchMenuId // ignore: cast_nullable_to_non_nullable
as String,name: null == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String,count: null == count ? _self.count : count // ignore: cast_nullable_to_non_nullable
as int,
  ));
}


}


/// @nodoc
mixin _$RedemptionStatistics {

 Totals get totals; List<DayCount> get byDay; List<MenuCount> get topMenus;
/// Create a copy of RedemptionStatistics
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$RedemptionStatisticsCopyWith<RedemptionStatistics> get copyWith => _$RedemptionStatisticsCopyWithImpl<RedemptionStatistics>(this as RedemptionStatistics, _$identity);

  /// Serializes this RedemptionStatistics to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as RedemptionStatistics;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is RedemptionStatistics&&(identical(other.totals, _this.totals) || other.totals == _this.totals)&&const DeepCollectionEquality().equals(other.byDay, _this.byDay)&&const DeepCollectionEquality().equals(other.topMenus, _this.topMenus));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as RedemptionStatistics;
  return Object.hash(runtimeType,_this.totals,const DeepCollectionEquality().hash(_this.byDay),const DeepCollectionEquality().hash(_this.topMenus));
}

@override
String toString() {
  final _this = this as RedemptionStatistics;
  return 'RedemptionStatistics(totals: ${_this.totals}, byDay: ${_this.byDay}, topMenus: ${_this.topMenus})';
}


}

/// @nodoc
abstract mixin class $RedemptionStatisticsCopyWith<$Res>  {
  factory $RedemptionStatisticsCopyWith(RedemptionStatistics value, $Res Function(RedemptionStatistics) _then) = _$RedemptionStatisticsCopyWithImpl;
@useResult
$Res call({
 Totals totals, List<DayCount> byDay, List<MenuCount> topMenus
});


$TotalsCopyWith<$Res> get totals;

}
/// @nodoc
class _$RedemptionStatisticsCopyWithImpl<$Res>
    implements $RedemptionStatisticsCopyWith<$Res> {
  _$RedemptionStatisticsCopyWithImpl(this._self, this._then);

  final RedemptionStatistics _self;
  final $Res Function(RedemptionStatistics) _then;

/// Create a copy of RedemptionStatistics
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? totals = null,Object? byDay = null,Object? topMenus = null,}) {
  return _then(RedemptionStatistics(
totals: null == totals ? _self.totals : totals // ignore: cast_nullable_to_non_nullable
as Totals,byDay: null == byDay ? _self.byDay : byDay // ignore: cast_nullable_to_non_nullable
as List<DayCount>,topMenus: null == topMenus ? _self.topMenus : topMenus // ignore: cast_nullable_to_non_nullable
as List<MenuCount>,
  ));
}
/// Create a copy of RedemptionStatistics
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$TotalsCopyWith<$Res> get totals {
  
  return $TotalsCopyWith<$Res>(_self.totals, (value) {
    return _then(_self.copyWith(totals: value));
  });
}
}


/// Adds pattern-matching-related methods to [RedemptionStatistics].
extension RedemptionStatisticsPatterns on RedemptionStatistics {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _RedemptionStatistics value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _RedemptionStatistics() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _RedemptionStatistics value)  $default,){
final _that = this;
switch (_that) {
case _RedemptionStatistics():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _RedemptionStatistics value)?  $default,){
final _that = this;
switch (_that) {
case _RedemptionStatistics() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( Totals totals,  List<DayCount> byDay,  List<MenuCount> topMenus)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _RedemptionStatistics() when $default != null:
return $default(_that.totals,_that.byDay,_that.topMenus);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( Totals totals,  List<DayCount> byDay,  List<MenuCount> topMenus)  $default,) {final _that = this;
switch (_that) {
case _RedemptionStatistics():
return $default(_that.totals,_that.byDay,_that.topMenus);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( Totals totals,  List<DayCount> byDay,  List<MenuCount> topMenus)?  $default,) {final _that = this;
switch (_that) {
case _RedemptionStatistics() when $default != null:
return $default(_that.totals,_that.byDay,_that.topMenus);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _RedemptionStatistics implements RedemptionStatistics {
  const _RedemptionStatistics({required this.totals,  List<DayCount> byDay = const <DayCount>[],  List<MenuCount> topMenus = const <MenuCount>[]}): _byDay = byDay,_topMenus = topMenus;
  factory _RedemptionStatistics.fromJson(Map<String, dynamic> json) => _$RedemptionStatisticsFromJson(json);

@override final  Totals totals;
 final  List<DayCount> _byDay;
@override@JsonKey() List<DayCount> get byDay {
  if (_byDay is EqualUnmodifiableListView) return _byDay;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_byDay);
}

 final  List<MenuCount> _topMenus;
@override@JsonKey() List<MenuCount> get topMenus {
  if (_topMenus is EqualUnmodifiableListView) return _topMenus;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_topMenus);
}


/// Create a copy of RedemptionStatistics
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$RedemptionStatisticsCopyWith<_RedemptionStatistics> get copyWith => __$RedemptionStatisticsCopyWithImpl<_RedemptionStatistics>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$RedemptionStatisticsToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _RedemptionStatistics&&(identical(other.totals, totals) || other.totals == totals)&&const DeepCollectionEquality().equals(other.byDay, _byDay)&&const DeepCollectionEquality().equals(other.topMenus, _topMenus));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,totals,const DeepCollectionEquality().hash(_byDay),const DeepCollectionEquality().hash(_topMenus));
}

@override
String toString() {
    return 'RedemptionStatistics(totals: $totals, byDay: $byDay, topMenus: $topMenus)';
}


}

/// @nodoc
abstract mixin class _$RedemptionStatisticsCopyWith<$Res> implements $RedemptionStatisticsCopyWith<$Res> {
  factory _$RedemptionStatisticsCopyWith(_RedemptionStatistics value, $Res Function(_RedemptionStatistics) _then) = __$RedemptionStatisticsCopyWithImpl;
@override @useResult
$Res call({
 Totals totals, List<DayCount> byDay, List<MenuCount> topMenus
});


@override $TotalsCopyWith<$Res> get totals;

}
/// @nodoc
class __$RedemptionStatisticsCopyWithImpl<$Res>
    implements _$RedemptionStatisticsCopyWith<$Res> {
  __$RedemptionStatisticsCopyWithImpl(this._self, this._then);

  final _RedemptionStatistics _self;
  final $Res Function(_RedemptionStatistics) _then;

/// Create a copy of RedemptionStatistics
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? totals = null,Object? byDay = null,Object? topMenus = null,}) {
  return _then(_RedemptionStatistics(
totals: null == totals ? _self.totals : totals // ignore: cast_nullable_to_non_nullable
as Totals,byDay: null == byDay ? _self._byDay : byDay // ignore: cast_nullable_to_non_nullable
as List<DayCount>,topMenus: null == topMenus ? _self._topMenus : topMenus // ignore: cast_nullable_to_non_nullable
as List<MenuCount>,
  ));
}

/// Create a copy of RedemptionStatistics
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$TotalsCopyWith<$Res> get totals {
  
  return $TotalsCopyWith<$Res>(_self.totals, (value) {
    return _then(_self.copyWith(totals: value));
  });
}
}


/// @nodoc
mixin _$ScanCounts {

 int get verified; int get rejected; int get confirmed; int get confirmRejected;
/// Create a copy of ScanCounts
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$ScanCountsCopyWith<ScanCounts> get copyWith => _$ScanCountsCopyWithImpl<ScanCounts>(this as ScanCounts, _$identity);

  /// Serializes this ScanCounts to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as ScanCounts;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is ScanCounts&&(identical(other.verified, _this.verified) || other.verified == _this.verified)&&(identical(other.rejected, _this.rejected) || other.rejected == _this.rejected)&&(identical(other.confirmed, _this.confirmed) || other.confirmed == _this.confirmed)&&(identical(other.confirmRejected, _this.confirmRejected) || other.confirmRejected == _this.confirmRejected));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as ScanCounts;
  return Object.hash(runtimeType,_this.verified,_this.rejected,_this.confirmed,_this.confirmRejected);
}

@override
String toString() {
  final _this = this as ScanCounts;
  return 'ScanCounts(verified: ${_this.verified}, rejected: ${_this.rejected}, confirmed: ${_this.confirmed}, confirmRejected: ${_this.confirmRejected})';
}


}

/// @nodoc
abstract mixin class $ScanCountsCopyWith<$Res>  {
  factory $ScanCountsCopyWith(ScanCounts value, $Res Function(ScanCounts) _then) = _$ScanCountsCopyWithImpl;
@useResult
$Res call({
 int verified, int rejected, int confirmed, int confirmRejected
});




}
/// @nodoc
class _$ScanCountsCopyWithImpl<$Res>
    implements $ScanCountsCopyWith<$Res> {
  _$ScanCountsCopyWithImpl(this._self, this._then);

  final ScanCounts _self;
  final $Res Function(ScanCounts) _then;

/// Create a copy of ScanCounts
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? verified = null,Object? rejected = null,Object? confirmed = null,Object? confirmRejected = null,}) {
  return _then(ScanCounts(
verified: null == verified ? _self.verified : verified // ignore: cast_nullable_to_non_nullable
as int,rejected: null == rejected ? _self.rejected : rejected // ignore: cast_nullable_to_non_nullable
as int,confirmed: null == confirmed ? _self.confirmed : confirmed // ignore: cast_nullable_to_non_nullable
as int,confirmRejected: null == confirmRejected ? _self.confirmRejected : confirmRejected // ignore: cast_nullable_to_non_nullable
as int,
  ));
}

}


/// Adds pattern-matching-related methods to [ScanCounts].
extension ScanCountsPatterns on ScanCounts {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _ScanCounts value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _ScanCounts() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _ScanCounts value)  $default,){
final _that = this;
switch (_that) {
case _ScanCounts():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _ScanCounts value)?  $default,){
final _that = this;
switch (_that) {
case _ScanCounts() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( int verified,  int rejected,  int confirmed,  int confirmRejected)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _ScanCounts() when $default != null:
return $default(_that.verified,_that.rejected,_that.confirmed,_that.confirmRejected);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( int verified,  int rejected,  int confirmed,  int confirmRejected)  $default,) {final _that = this;
switch (_that) {
case _ScanCounts():
return $default(_that.verified,_that.rejected,_that.confirmed,_that.confirmRejected);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( int verified,  int rejected,  int confirmed,  int confirmRejected)?  $default,) {final _that = this;
switch (_that) {
case _ScanCounts() when $default != null:
return $default(_that.verified,_that.rejected,_that.confirmed,_that.confirmRejected);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _ScanCounts implements ScanCounts {
  const _ScanCounts({required this.verified, required this.rejected, required this.confirmed, required this.confirmRejected});
  factory _ScanCounts.fromJson(Map<String, dynamic> json) => _$ScanCountsFromJson(json);

@override final  int verified;
@override final  int rejected;
@override final  int confirmed;
@override final  int confirmRejected;

/// Create a copy of ScanCounts
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$ScanCountsCopyWith<_ScanCounts> get copyWith => __$ScanCountsCopyWithImpl<_ScanCounts>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$ScanCountsToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _ScanCounts&&(identical(other.verified, verified) || other.verified == verified)&&(identical(other.rejected, rejected) || other.rejected == rejected)&&(identical(other.confirmed, confirmed) || other.confirmed == confirmed)&&(identical(other.confirmRejected, confirmRejected) || other.confirmRejected == confirmRejected));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,verified,rejected,confirmed,confirmRejected);
}

@override
String toString() {
    return 'ScanCounts(verified: $verified, rejected: $rejected, confirmed: $confirmed, confirmRejected: $confirmRejected)';
}


}

/// @nodoc
abstract mixin class _$ScanCountsCopyWith<$Res> implements $ScanCountsCopyWith<$Res> {
  factory _$ScanCountsCopyWith(_ScanCounts value, $Res Function(_ScanCounts) _then) = __$ScanCountsCopyWithImpl;
@override @useResult
$Res call({
 int verified, int rejected, int confirmed, int confirmRejected
});




}
/// @nodoc
class __$ScanCountsCopyWithImpl<$Res>
    implements _$ScanCountsCopyWith<$Res> {
  __$ScanCountsCopyWithImpl(this._self, this._then);

  final _ScanCounts _self;
  final $Res Function(_ScanCounts) _then;

/// Create a copy of ScanCounts
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? verified = null,Object? rejected = null,Object? confirmed = null,Object? confirmRejected = null,}) {
  return _then(_ScanCounts(
verified: null == verified ? _self.verified : verified // ignore: cast_nullable_to_non_nullable
as int,rejected: null == rejected ? _self.rejected : rejected // ignore: cast_nullable_to_non_nullable
as int,confirmed: null == confirmed ? _self.confirmed : confirmed // ignore: cast_nullable_to_non_nullable
as int,confirmRejected: null == confirmRejected ? _self.confirmRejected : confirmRejected // ignore: cast_nullable_to_non_nullable
as int,
  ));
}


}


/// @nodoc
mixin _$CodeCount {

 String get code; int get count;
/// Create a copy of CodeCount
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$CodeCountCopyWith<CodeCount> get copyWith => _$CodeCountCopyWithImpl<CodeCount>(this as CodeCount, _$identity);

  /// Serializes this CodeCount to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as CodeCount;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is CodeCount&&(identical(other.code, _this.code) || other.code == _this.code)&&(identical(other.count, _this.count) || other.count == _this.count));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as CodeCount;
  return Object.hash(runtimeType,_this.code,_this.count);
}

@override
String toString() {
  final _this = this as CodeCount;
  return 'CodeCount(code: ${_this.code}, count: ${_this.count})';
}


}

/// @nodoc
abstract mixin class $CodeCountCopyWith<$Res>  {
  factory $CodeCountCopyWith(CodeCount value, $Res Function(CodeCount) _then) = _$CodeCountCopyWithImpl;
@useResult
$Res call({
 String code, int count
});




}
/// @nodoc
class _$CodeCountCopyWithImpl<$Res>
    implements $CodeCountCopyWith<$Res> {
  _$CodeCountCopyWithImpl(this._self, this._then);

  final CodeCount _self;
  final $Res Function(CodeCount) _then;

/// Create a copy of CodeCount
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? code = null,Object? count = null,}) {
  return _then(CodeCount(
code: null == code ? _self.code : code // ignore: cast_nullable_to_non_nullable
as String,count: null == count ? _self.count : count // ignore: cast_nullable_to_non_nullable
as int,
  ));
}

}


/// Adds pattern-matching-related methods to [CodeCount].
extension CodeCountPatterns on CodeCount {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _CodeCount value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _CodeCount() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _CodeCount value)  $default,){
final _that = this;
switch (_that) {
case _CodeCount():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _CodeCount value)?  $default,){
final _that = this;
switch (_that) {
case _CodeCount() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String code,  int count)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _CodeCount() when $default != null:
return $default(_that.code,_that.count);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String code,  int count)  $default,) {final _that = this;
switch (_that) {
case _CodeCount():
return $default(_that.code,_that.count);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String code,  int count)?  $default,) {final _that = this;
switch (_that) {
case _CodeCount() when $default != null:
return $default(_that.code,_that.count);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _CodeCount implements CodeCount {
  const _CodeCount({required this.code, required this.count});
  factory _CodeCount.fromJson(Map<String, dynamic> json) => _$CodeCountFromJson(json);

@override final  String code;
@override final  int count;

/// Create a copy of CodeCount
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$CodeCountCopyWith<_CodeCount> get copyWith => __$CodeCountCopyWithImpl<_CodeCount>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$CodeCountToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _CodeCount&&(identical(other.code, code) || other.code == code)&&(identical(other.count, count) || other.count == count));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,code,count);
}

@override
String toString() {
    return 'CodeCount(code: $code, count: $count)';
}


}

/// @nodoc
abstract mixin class _$CodeCountCopyWith<$Res> implements $CodeCountCopyWith<$Res> {
  factory _$CodeCountCopyWith(_CodeCount value, $Res Function(_CodeCount) _then) = __$CodeCountCopyWithImpl;
@override @useResult
$Res call({
 String code, int count
});




}
/// @nodoc
class __$CodeCountCopyWithImpl<$Res>
    implements _$CodeCountCopyWith<$Res> {
  __$CodeCountCopyWithImpl(this._self, this._then);

  final _CodeCount _self;
  final $Res Function(_CodeCount) _then;

/// Create a copy of CodeCount
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? code = null,Object? count = null,}) {
  return _then(_CodeCount(
code: null == code ? _self.code : code // ignore: cast_nullable_to_non_nullable
as String,count: null == count ? _self.count : count // ignore: cast_nullable_to_non_nullable
as int,
  ));
}


}


/// @nodoc
mixin _$ScanActivity {

 ScanCounts get scans; List<CodeCount> get failedByCode; int get pendingConfirmations;
/// Create a copy of ScanActivity
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$ScanActivityCopyWith<ScanActivity> get copyWith => _$ScanActivityCopyWithImpl<ScanActivity>(this as ScanActivity, _$identity);

  /// Serializes this ScanActivity to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as ScanActivity;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is ScanActivity&&(identical(other.scans, _this.scans) || other.scans == _this.scans)&&const DeepCollectionEquality().equals(other.failedByCode, _this.failedByCode)&&(identical(other.pendingConfirmations, _this.pendingConfirmations) || other.pendingConfirmations == _this.pendingConfirmations));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as ScanActivity;
  return Object.hash(runtimeType,_this.scans,const DeepCollectionEquality().hash(_this.failedByCode),_this.pendingConfirmations);
}

@override
String toString() {
  final _this = this as ScanActivity;
  return 'ScanActivity(scans: ${_this.scans}, failedByCode: ${_this.failedByCode}, pendingConfirmations: ${_this.pendingConfirmations})';
}


}

/// @nodoc
abstract mixin class $ScanActivityCopyWith<$Res>  {
  factory $ScanActivityCopyWith(ScanActivity value, $Res Function(ScanActivity) _then) = _$ScanActivityCopyWithImpl;
@useResult
$Res call({
 ScanCounts scans, List<CodeCount> failedByCode, int pendingConfirmations
});


$ScanCountsCopyWith<$Res> get scans;

}
/// @nodoc
class _$ScanActivityCopyWithImpl<$Res>
    implements $ScanActivityCopyWith<$Res> {
  _$ScanActivityCopyWithImpl(this._self, this._then);

  final ScanActivity _self;
  final $Res Function(ScanActivity) _then;

/// Create a copy of ScanActivity
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? scans = null,Object? failedByCode = null,Object? pendingConfirmations = null,}) {
  return _then(ScanActivity(
scans: null == scans ? _self.scans : scans // ignore: cast_nullable_to_non_nullable
as ScanCounts,failedByCode: null == failedByCode ? _self.failedByCode : failedByCode // ignore: cast_nullable_to_non_nullable
as List<CodeCount>,pendingConfirmations: null == pendingConfirmations ? _self.pendingConfirmations : pendingConfirmations // ignore: cast_nullable_to_non_nullable
as int,
  ));
}
/// Create a copy of ScanActivity
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$ScanCountsCopyWith<$Res> get scans {
  
  return $ScanCountsCopyWith<$Res>(_self.scans, (value) {
    return _then(_self.copyWith(scans: value));
  });
}
}


/// Adds pattern-matching-related methods to [ScanActivity].
extension ScanActivityPatterns on ScanActivity {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _ScanActivity value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _ScanActivity() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _ScanActivity value)  $default,){
final _that = this;
switch (_that) {
case _ScanActivity():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _ScanActivity value)?  $default,){
final _that = this;
switch (_that) {
case _ScanActivity() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( ScanCounts scans,  List<CodeCount> failedByCode,  int pendingConfirmations)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _ScanActivity() when $default != null:
return $default(_that.scans,_that.failedByCode,_that.pendingConfirmations);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( ScanCounts scans,  List<CodeCount> failedByCode,  int pendingConfirmations)  $default,) {final _that = this;
switch (_that) {
case _ScanActivity():
return $default(_that.scans,_that.failedByCode,_that.pendingConfirmations);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( ScanCounts scans,  List<CodeCount> failedByCode,  int pendingConfirmations)?  $default,) {final _that = this;
switch (_that) {
case _ScanActivity() when $default != null:
return $default(_that.scans,_that.failedByCode,_that.pendingConfirmations);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _ScanActivity extends ScanActivity {
  const _ScanActivity({required this.scans,  List<CodeCount> failedByCode = const <CodeCount>[], required this.pendingConfirmations}): _failedByCode = failedByCode,super._();
  factory _ScanActivity.fromJson(Map<String, dynamic> json) => _$ScanActivityFromJson(json);

@override final  ScanCounts scans;
 final  List<CodeCount> _failedByCode;
@override@JsonKey() List<CodeCount> get failedByCode {
  if (_failedByCode is EqualUnmodifiableListView) return _failedByCode;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_failedByCode);
}

@override final  int pendingConfirmations;

/// Create a copy of ScanActivity
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$ScanActivityCopyWith<_ScanActivity> get copyWith => __$ScanActivityCopyWithImpl<_ScanActivity>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$ScanActivityToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _ScanActivity&&(identical(other.scans, scans) || other.scans == scans)&&const DeepCollectionEquality().equals(other.failedByCode, _failedByCode)&&(identical(other.pendingConfirmations, pendingConfirmations) || other.pendingConfirmations == pendingConfirmations));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,scans,const DeepCollectionEquality().hash(_failedByCode),pendingConfirmations);
}

@override
String toString() {
    return 'ScanActivity(scans: $scans, failedByCode: $failedByCode, pendingConfirmations: $pendingConfirmations)';
}


}

/// @nodoc
abstract mixin class _$ScanActivityCopyWith<$Res> implements $ScanActivityCopyWith<$Res> {
  factory _$ScanActivityCopyWith(_ScanActivity value, $Res Function(_ScanActivity) _then) = __$ScanActivityCopyWithImpl;
@override @useResult
$Res call({
 ScanCounts scans, List<CodeCount> failedByCode, int pendingConfirmations
});


@override $ScanCountsCopyWith<$Res> get scans;

}
/// @nodoc
class __$ScanActivityCopyWithImpl<$Res>
    implements _$ScanActivityCopyWith<$Res> {
  __$ScanActivityCopyWithImpl(this._self, this._then);

  final _ScanActivity _self;
  final $Res Function(_ScanActivity) _then;

/// Create a copy of ScanActivity
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? scans = null,Object? failedByCode = null,Object? pendingConfirmations = null,}) {
  return _then(_ScanActivity(
scans: null == scans ? _self.scans : scans // ignore: cast_nullable_to_non_nullable
as ScanCounts,failedByCode: null == failedByCode ? _self._failedByCode : failedByCode // ignore: cast_nullable_to_non_nullable
as List<CodeCount>,pendingConfirmations: null == pendingConfirmations ? _self.pendingConfirmations : pendingConfirmations // ignore: cast_nullable_to_non_nullable
as int,
  ));
}

/// Create a copy of ScanActivity
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$ScanCountsCopyWith<$Res> get scans {
  
  return $ScanCountsCopyWith<$Res>(_self.scans, (value) {
    return _then(_self.copyWith(scans: value));
  });
}
}

// dart format on
