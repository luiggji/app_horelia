// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'booking_rules_dto.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$BookingRuleValuesDto {

 int? get minAdvanceMinutes; int? get horizonDays; int? get slotStepMinutes; int? get freeCancelHours; int? get lateToleranceMinutes; int? get maxFutureBookingsPerClient; bool? get noPreferenceEnabled;
/// Create a copy of BookingRuleValuesDto
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$BookingRuleValuesDtoCopyWith<BookingRuleValuesDto> get copyWith => _$BookingRuleValuesDtoCopyWithImpl<BookingRuleValuesDto>(this as BookingRuleValuesDto, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as BookingRuleValuesDto;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is BookingRuleValuesDto&&(identical(other.minAdvanceMinutes, _this.minAdvanceMinutes) || other.minAdvanceMinutes == _this.minAdvanceMinutes)&&(identical(other.horizonDays, _this.horizonDays) || other.horizonDays == _this.horizonDays)&&(identical(other.slotStepMinutes, _this.slotStepMinutes) || other.slotStepMinutes == _this.slotStepMinutes)&&(identical(other.freeCancelHours, _this.freeCancelHours) || other.freeCancelHours == _this.freeCancelHours)&&(identical(other.lateToleranceMinutes, _this.lateToleranceMinutes) || other.lateToleranceMinutes == _this.lateToleranceMinutes)&&(identical(other.maxFutureBookingsPerClient, _this.maxFutureBookingsPerClient) || other.maxFutureBookingsPerClient == _this.maxFutureBookingsPerClient)&&(identical(other.noPreferenceEnabled, _this.noPreferenceEnabled) || other.noPreferenceEnabled == _this.noPreferenceEnabled));
}


@override
int get hashCode {
  final _this = this as BookingRuleValuesDto;
  return Object.hash(runtimeType,_this.minAdvanceMinutes,_this.horizonDays,_this.slotStepMinutes,_this.freeCancelHours,_this.lateToleranceMinutes,_this.maxFutureBookingsPerClient,_this.noPreferenceEnabled);
}

@override
String toString() {
  final _this = this as BookingRuleValuesDto;
  return 'BookingRuleValuesDto(minAdvanceMinutes: ${_this.minAdvanceMinutes}, horizonDays: ${_this.horizonDays}, slotStepMinutes: ${_this.slotStepMinutes}, freeCancelHours: ${_this.freeCancelHours}, lateToleranceMinutes: ${_this.lateToleranceMinutes}, maxFutureBookingsPerClient: ${_this.maxFutureBookingsPerClient}, noPreferenceEnabled: ${_this.noPreferenceEnabled})';
}


}

/// @nodoc
abstract mixin class $BookingRuleValuesDtoCopyWith<$Res>  {
  factory $BookingRuleValuesDtoCopyWith(BookingRuleValuesDto value, $Res Function(BookingRuleValuesDto) _then) = _$BookingRuleValuesDtoCopyWithImpl;
@useResult
$Res call({
 int? minAdvanceMinutes, int? horizonDays, int? slotStepMinutes, int? freeCancelHours, int? lateToleranceMinutes, int? maxFutureBookingsPerClient, bool? noPreferenceEnabled
});




}
/// @nodoc
class _$BookingRuleValuesDtoCopyWithImpl<$Res>
    implements $BookingRuleValuesDtoCopyWith<$Res> {
  _$BookingRuleValuesDtoCopyWithImpl(this._self, this._then);

  final BookingRuleValuesDto _self;
  final $Res Function(BookingRuleValuesDto) _then;

/// Create a copy of BookingRuleValuesDto
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? minAdvanceMinutes = freezed,Object? horizonDays = freezed,Object? slotStepMinutes = freezed,Object? freeCancelHours = freezed,Object? lateToleranceMinutes = freezed,Object? maxFutureBookingsPerClient = freezed,Object? noPreferenceEnabled = freezed,}) {
  return _then(BookingRuleValuesDto(
minAdvanceMinutes: freezed == minAdvanceMinutes ? _self.minAdvanceMinutes : minAdvanceMinutes // ignore: cast_nullable_to_non_nullable
as int?,horizonDays: freezed == horizonDays ? _self.horizonDays : horizonDays // ignore: cast_nullable_to_non_nullable
as int?,slotStepMinutes: freezed == slotStepMinutes ? _self.slotStepMinutes : slotStepMinutes // ignore: cast_nullable_to_non_nullable
as int?,freeCancelHours: freezed == freeCancelHours ? _self.freeCancelHours : freeCancelHours // ignore: cast_nullable_to_non_nullable
as int?,lateToleranceMinutes: freezed == lateToleranceMinutes ? _self.lateToleranceMinutes : lateToleranceMinutes // ignore: cast_nullable_to_non_nullable
as int?,maxFutureBookingsPerClient: freezed == maxFutureBookingsPerClient ? _self.maxFutureBookingsPerClient : maxFutureBookingsPerClient // ignore: cast_nullable_to_non_nullable
as int?,noPreferenceEnabled: freezed == noPreferenceEnabled ? _self.noPreferenceEnabled : noPreferenceEnabled // ignore: cast_nullable_to_non_nullable
as bool?,
  ));
}

}


/// Adds pattern-matching-related methods to [BookingRuleValuesDto].
extension BookingRuleValuesDtoPatterns on BookingRuleValuesDto {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _BookingRuleValuesDto value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _BookingRuleValuesDto() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _BookingRuleValuesDto value)  $default,){
final _that = this;
switch (_that) {
case _BookingRuleValuesDto():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _BookingRuleValuesDto value)?  $default,){
final _that = this;
switch (_that) {
case _BookingRuleValuesDto() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( int? minAdvanceMinutes,  int? horizonDays,  int? slotStepMinutes,  int? freeCancelHours,  int? lateToleranceMinutes,  int? maxFutureBookingsPerClient,  bool? noPreferenceEnabled)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _BookingRuleValuesDto() when $default != null:
return $default(_that.minAdvanceMinutes,_that.horizonDays,_that.slotStepMinutes,_that.freeCancelHours,_that.lateToleranceMinutes,_that.maxFutureBookingsPerClient,_that.noPreferenceEnabled);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( int? minAdvanceMinutes,  int? horizonDays,  int? slotStepMinutes,  int? freeCancelHours,  int? lateToleranceMinutes,  int? maxFutureBookingsPerClient,  bool? noPreferenceEnabled)  $default,) {final _that = this;
switch (_that) {
case _BookingRuleValuesDto():
return $default(_that.minAdvanceMinutes,_that.horizonDays,_that.slotStepMinutes,_that.freeCancelHours,_that.lateToleranceMinutes,_that.maxFutureBookingsPerClient,_that.noPreferenceEnabled);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( int? minAdvanceMinutes,  int? horizonDays,  int? slotStepMinutes,  int? freeCancelHours,  int? lateToleranceMinutes,  int? maxFutureBookingsPerClient,  bool? noPreferenceEnabled)?  $default,) {final _that = this;
switch (_that) {
case _BookingRuleValuesDto() when $default != null:
return $default(_that.minAdvanceMinutes,_that.horizonDays,_that.slotStepMinutes,_that.freeCancelHours,_that.lateToleranceMinutes,_that.maxFutureBookingsPerClient,_that.noPreferenceEnabled);case _:
  return null;

}
}

}

/// @nodoc


class _BookingRuleValuesDto implements BookingRuleValuesDto {
  const _BookingRuleValuesDto({this.minAdvanceMinutes, this.horizonDays, this.slotStepMinutes, this.freeCancelHours, this.lateToleranceMinutes, this.maxFutureBookingsPerClient, this.noPreferenceEnabled});
  

@override final  int? minAdvanceMinutes;
@override final  int? horizonDays;
@override final  int? slotStepMinutes;
@override final  int? freeCancelHours;
@override final  int? lateToleranceMinutes;
@override final  int? maxFutureBookingsPerClient;
@override final  bool? noPreferenceEnabled;

/// Create a copy of BookingRuleValuesDto
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$BookingRuleValuesDtoCopyWith<_BookingRuleValuesDto> get copyWith => __$BookingRuleValuesDtoCopyWithImpl<_BookingRuleValuesDto>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _BookingRuleValuesDto&&(identical(other.minAdvanceMinutes, minAdvanceMinutes) || other.minAdvanceMinutes == minAdvanceMinutes)&&(identical(other.horizonDays, horizonDays) || other.horizonDays == horizonDays)&&(identical(other.slotStepMinutes, slotStepMinutes) || other.slotStepMinutes == slotStepMinutes)&&(identical(other.freeCancelHours, freeCancelHours) || other.freeCancelHours == freeCancelHours)&&(identical(other.lateToleranceMinutes, lateToleranceMinutes) || other.lateToleranceMinutes == lateToleranceMinutes)&&(identical(other.maxFutureBookingsPerClient, maxFutureBookingsPerClient) || other.maxFutureBookingsPerClient == maxFutureBookingsPerClient)&&(identical(other.noPreferenceEnabled, noPreferenceEnabled) || other.noPreferenceEnabled == noPreferenceEnabled));
}


@override
int get hashCode {
    return Object.hash(runtimeType,minAdvanceMinutes,horizonDays,slotStepMinutes,freeCancelHours,lateToleranceMinutes,maxFutureBookingsPerClient,noPreferenceEnabled);
}

@override
String toString() {
    return 'BookingRuleValuesDto(minAdvanceMinutes: $minAdvanceMinutes, horizonDays: $horizonDays, slotStepMinutes: $slotStepMinutes, freeCancelHours: $freeCancelHours, lateToleranceMinutes: $lateToleranceMinutes, maxFutureBookingsPerClient: $maxFutureBookingsPerClient, noPreferenceEnabled: $noPreferenceEnabled)';
}


}

/// @nodoc
abstract mixin class _$BookingRuleValuesDtoCopyWith<$Res> implements $BookingRuleValuesDtoCopyWith<$Res> {
  factory _$BookingRuleValuesDtoCopyWith(_BookingRuleValuesDto value, $Res Function(_BookingRuleValuesDto) _then) = __$BookingRuleValuesDtoCopyWithImpl;
@override @useResult
$Res call({
 int? minAdvanceMinutes, int? horizonDays, int? slotStepMinutes, int? freeCancelHours, int? lateToleranceMinutes, int? maxFutureBookingsPerClient, bool? noPreferenceEnabled
});




}
/// @nodoc
class __$BookingRuleValuesDtoCopyWithImpl<$Res>
    implements _$BookingRuleValuesDtoCopyWith<$Res> {
  __$BookingRuleValuesDtoCopyWithImpl(this._self, this._then);

  final _BookingRuleValuesDto _self;
  final $Res Function(_BookingRuleValuesDto) _then;

/// Create a copy of BookingRuleValuesDto
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? minAdvanceMinutes = freezed,Object? horizonDays = freezed,Object? slotStepMinutes = freezed,Object? freeCancelHours = freezed,Object? lateToleranceMinutes = freezed,Object? maxFutureBookingsPerClient = freezed,Object? noPreferenceEnabled = freezed,}) {
  return _then(_BookingRuleValuesDto(
minAdvanceMinutes: freezed == minAdvanceMinutes ? _self.minAdvanceMinutes : minAdvanceMinutes // ignore: cast_nullable_to_non_nullable
as int?,horizonDays: freezed == horizonDays ? _self.horizonDays : horizonDays // ignore: cast_nullable_to_non_nullable
as int?,slotStepMinutes: freezed == slotStepMinutes ? _self.slotStepMinutes : slotStepMinutes // ignore: cast_nullable_to_non_nullable
as int?,freeCancelHours: freezed == freeCancelHours ? _self.freeCancelHours : freeCancelHours // ignore: cast_nullable_to_non_nullable
as int?,lateToleranceMinutes: freezed == lateToleranceMinutes ? _self.lateToleranceMinutes : lateToleranceMinutes // ignore: cast_nullable_to_non_nullable
as int?,maxFutureBookingsPerClient: freezed == maxFutureBookingsPerClient ? _self.maxFutureBookingsPerClient : maxFutureBookingsPerClient // ignore: cast_nullable_to_non_nullable
as int?,noPreferenceEnabled: freezed == noPreferenceEnabled ? _self.noPreferenceEnabled : noPreferenceEnabled // ignore: cast_nullable_to_non_nullable
as bool?,
  ));
}


}

/// @nodoc
mixin _$BookingRulesDto {

 bool get canEdit; BookingRuleValuesDto get rules; BookingRuleValuesDto get defaults;/// The database name of each rule and its `[min, max]`.
 Map<String, (int, int,)> get limits;
/// Create a copy of BookingRulesDto
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$BookingRulesDtoCopyWith<BookingRulesDto> get copyWith => _$BookingRulesDtoCopyWithImpl<BookingRulesDto>(this as BookingRulesDto, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as BookingRulesDto;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is BookingRulesDto&&(identical(other.canEdit, _this.canEdit) || other.canEdit == _this.canEdit)&&(identical(other.rules, _this.rules) || other.rules == _this.rules)&&(identical(other.defaults, _this.defaults) || other.defaults == _this.defaults)&&const DeepCollectionEquality().equals(other.limits, _this.limits));
}


@override
int get hashCode {
  final _this = this as BookingRulesDto;
  return Object.hash(runtimeType,_this.canEdit,_this.rules,_this.defaults,const DeepCollectionEquality().hash(_this.limits));
}

@override
String toString() {
  final _this = this as BookingRulesDto;
  return 'BookingRulesDto(canEdit: ${_this.canEdit}, rules: ${_this.rules}, defaults: ${_this.defaults}, limits: ${_this.limits})';
}


}

/// @nodoc
abstract mixin class $BookingRulesDtoCopyWith<$Res>  {
  factory $BookingRulesDtoCopyWith(BookingRulesDto value, $Res Function(BookingRulesDto) _then) = _$BookingRulesDtoCopyWithImpl;
@useResult
$Res call({
 bool canEdit, BookingRuleValuesDto rules, BookingRuleValuesDto defaults, Map<String, (int, int,)> limits
});


$BookingRuleValuesDtoCopyWith<$Res> get rules;$BookingRuleValuesDtoCopyWith<$Res> get defaults;

}
/// @nodoc
class _$BookingRulesDtoCopyWithImpl<$Res>
    implements $BookingRulesDtoCopyWith<$Res> {
  _$BookingRulesDtoCopyWithImpl(this._self, this._then);

  final BookingRulesDto _self;
  final $Res Function(BookingRulesDto) _then;

/// Create a copy of BookingRulesDto
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? canEdit = null,Object? rules = null,Object? defaults = null,Object? limits = null,}) {
  return _then(BookingRulesDto(
canEdit: null == canEdit ? _self.canEdit : canEdit // ignore: cast_nullable_to_non_nullable
as bool,rules: null == rules ? _self.rules : rules // ignore: cast_nullable_to_non_nullable
as BookingRuleValuesDto,defaults: null == defaults ? _self.defaults : defaults // ignore: cast_nullable_to_non_nullable
as BookingRuleValuesDto,limits: null == limits ? _self.limits : limits // ignore: cast_nullable_to_non_nullable
as Map<String, (int, int,)>,
  ));
}
/// Create a copy of BookingRulesDto
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$BookingRuleValuesDtoCopyWith<$Res> get rules {
  
  return $BookingRuleValuesDtoCopyWith<$Res>(_self.rules, (value) {
    return _then(_self.copyWith(rules: value));
  });
}/// Create a copy of BookingRulesDto
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$BookingRuleValuesDtoCopyWith<$Res> get defaults {
  
  return $BookingRuleValuesDtoCopyWith<$Res>(_self.defaults, (value) {
    return _then(_self.copyWith(defaults: value));
  });
}
}


/// Adds pattern-matching-related methods to [BookingRulesDto].
extension BookingRulesDtoPatterns on BookingRulesDto {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _BookingRulesDto value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _BookingRulesDto() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _BookingRulesDto value)  $default,){
final _that = this;
switch (_that) {
case _BookingRulesDto():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _BookingRulesDto value)?  $default,){
final _that = this;
switch (_that) {
case _BookingRulesDto() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( bool canEdit,  BookingRuleValuesDto rules,  BookingRuleValuesDto defaults,  Map<String, (int, int,)> limits)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _BookingRulesDto() when $default != null:
return $default(_that.canEdit,_that.rules,_that.defaults,_that.limits);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( bool canEdit,  BookingRuleValuesDto rules,  BookingRuleValuesDto defaults,  Map<String, (int, int,)> limits)  $default,) {final _that = this;
switch (_that) {
case _BookingRulesDto():
return $default(_that.canEdit,_that.rules,_that.defaults,_that.limits);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( bool canEdit,  BookingRuleValuesDto rules,  BookingRuleValuesDto defaults,  Map<String, (int, int,)> limits)?  $default,) {final _that = this;
switch (_that) {
case _BookingRulesDto() when $default != null:
return $default(_that.canEdit,_that.rules,_that.defaults,_that.limits);case _:
  return null;

}
}

}

/// @nodoc


class _BookingRulesDto implements BookingRulesDto {
  const _BookingRulesDto({required this.canEdit, required this.rules, required this.defaults,  Map<String, (int, int,)> limits = const {}}): _limits = limits;
  

@override final  bool canEdit;
@override final  BookingRuleValuesDto rules;
@override final  BookingRuleValuesDto defaults;
/// The database name of each rule and its `[min, max]`.
 final  Map<String, (int, int,)> _limits;
/// The database name of each rule and its `[min, max]`.
@override@JsonKey() Map<String, (int, int,)> get limits {
  if (_limits is EqualUnmodifiableMapView) return _limits;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableMapView(_limits);
}


/// Create a copy of BookingRulesDto
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$BookingRulesDtoCopyWith<_BookingRulesDto> get copyWith => __$BookingRulesDtoCopyWithImpl<_BookingRulesDto>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _BookingRulesDto&&(identical(other.canEdit, canEdit) || other.canEdit == canEdit)&&(identical(other.rules, rules) || other.rules == rules)&&(identical(other.defaults, defaults) || other.defaults == defaults)&&const DeepCollectionEquality().equals(other.limits, _limits));
}


@override
int get hashCode {
    return Object.hash(runtimeType,canEdit,rules,defaults,const DeepCollectionEquality().hash(_limits));
}

@override
String toString() {
    return 'BookingRulesDto(canEdit: $canEdit, rules: $rules, defaults: $defaults, limits: $limits)';
}


}

/// @nodoc
abstract mixin class _$BookingRulesDtoCopyWith<$Res> implements $BookingRulesDtoCopyWith<$Res> {
  factory _$BookingRulesDtoCopyWith(_BookingRulesDto value, $Res Function(_BookingRulesDto) _then) = __$BookingRulesDtoCopyWithImpl;
@override @useResult
$Res call({
 bool canEdit, BookingRuleValuesDto rules, BookingRuleValuesDto defaults, Map<String, (int, int,)> limits
});


@override $BookingRuleValuesDtoCopyWith<$Res> get rules;@override $BookingRuleValuesDtoCopyWith<$Res> get defaults;

}
/// @nodoc
class __$BookingRulesDtoCopyWithImpl<$Res>
    implements _$BookingRulesDtoCopyWith<$Res> {
  __$BookingRulesDtoCopyWithImpl(this._self, this._then);

  final _BookingRulesDto _self;
  final $Res Function(_BookingRulesDto) _then;

/// Create a copy of BookingRulesDto
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? canEdit = null,Object? rules = null,Object? defaults = null,Object? limits = null,}) {
  return _then(_BookingRulesDto(
canEdit: null == canEdit ? _self.canEdit : canEdit // ignore: cast_nullable_to_non_nullable
as bool,rules: null == rules ? _self.rules : rules // ignore: cast_nullable_to_non_nullable
as BookingRuleValuesDto,defaults: null == defaults ? _self.defaults : defaults // ignore: cast_nullable_to_non_nullable
as BookingRuleValuesDto,limits: null == limits ? _self._limits : limits // ignore: cast_nullable_to_non_nullable
as Map<String, (int, int,)>,
  ));
}

/// Create a copy of BookingRulesDto
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$BookingRuleValuesDtoCopyWith<$Res> get rules {
  
  return $BookingRuleValuesDtoCopyWith<$Res>(_self.rules, (value) {
    return _then(_self.copyWith(rules: value));
  });
}/// Create a copy of BookingRulesDto
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$BookingRuleValuesDtoCopyWith<$Res> get defaults {
  
  return $BookingRuleValuesDtoCopyWith<$Res>(_self.defaults, (value) {
    return _then(_self.copyWith(defaults: value));
  });
}
}

// dart format on
