// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'fit_in_view_model.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$FitInFieldState {

 String get text; FitInTime? get time;/// Typed, but not an hour ("25:00", "8h").
 bool get invalid;
/// Create a copy of FitInFieldState
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$FitInFieldStateCopyWith<FitInFieldState> get copyWith => _$FitInFieldStateCopyWithImpl<FitInFieldState>(this as FitInFieldState, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as FitInFieldState;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is FitInFieldState&&(identical(other.text, _this.text) || other.text == _this.text)&&(identical(other.time, _this.time) || other.time == _this.time)&&(identical(other.invalid, _this.invalid) || other.invalid == _this.invalid));
}


@override
int get hashCode {
  final _this = this as FitInFieldState;
  return Object.hash(runtimeType,_this.text,_this.time,_this.invalid);
}

@override
String toString() {
  final _this = this as FitInFieldState;
  return 'FitInFieldState(text: ${_this.text}, time: ${_this.time}, invalid: ${_this.invalid})';
}


}

/// @nodoc
abstract mixin class $FitInFieldStateCopyWith<$Res>  {
  factory $FitInFieldStateCopyWith(FitInFieldState value, $Res Function(FitInFieldState) _then) = _$FitInFieldStateCopyWithImpl;
@useResult
$Res call({
 String text, FitInTime? time, bool invalid
});




}
/// @nodoc
class _$FitInFieldStateCopyWithImpl<$Res>
    implements $FitInFieldStateCopyWith<$Res> {
  _$FitInFieldStateCopyWithImpl(this._self, this._then);

  final FitInFieldState _self;
  final $Res Function(FitInFieldState) _then;

/// Create a copy of FitInFieldState
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? text = null,Object? time = freezed,Object? invalid = null,}) {
  return _then(FitInFieldState(
text: null == text ? _self.text : text // ignore: cast_nullable_to_non_nullable
as String,time: freezed == time ? _self.time : time // ignore: cast_nullable_to_non_nullable
as FitInTime?,invalid: null == invalid ? _self.invalid : invalid // ignore: cast_nullable_to_non_nullable
as bool,
  ));
}

}


/// Adds pattern-matching-related methods to [FitInFieldState].
extension FitInFieldStatePatterns on FitInFieldState {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _FitInFieldState value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _FitInFieldState() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _FitInFieldState value)  $default,){
final _that = this;
switch (_that) {
case _FitInFieldState():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _FitInFieldState value)?  $default,){
final _that = this;
switch (_that) {
case _FitInFieldState() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String text,  FitInTime? time,  bool invalid)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _FitInFieldState() when $default != null:
return $default(_that.text,_that.time,_that.invalid);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String text,  FitInTime? time,  bool invalid)  $default,) {final _that = this;
switch (_that) {
case _FitInFieldState():
return $default(_that.text,_that.time,_that.invalid);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String text,  FitInTime? time,  bool invalid)?  $default,) {final _that = this;
switch (_that) {
case _FitInFieldState() when $default != null:
return $default(_that.text,_that.time,_that.invalid);case _:
  return null;

}
}

}

/// @nodoc


class _FitInFieldState implements FitInFieldState {
  const _FitInFieldState({this.text = '', this.time, this.invalid = false});
  

@override@JsonKey() final  String text;
@override final  FitInTime? time;
/// Typed, but not an hour ("25:00", "8h").
@override@JsonKey() final  bool invalid;

/// Create a copy of FitInFieldState
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$FitInFieldStateCopyWith<_FitInFieldState> get copyWith => __$FitInFieldStateCopyWithImpl<_FitInFieldState>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _FitInFieldState&&(identical(other.text, text) || other.text == text)&&(identical(other.time, time) || other.time == time)&&(identical(other.invalid, invalid) || other.invalid == invalid));
}


@override
int get hashCode {
    return Object.hash(runtimeType,text,time,invalid);
}

@override
String toString() {
    return 'FitInFieldState(text: $text, time: $time, invalid: $invalid)';
}


}

/// @nodoc
abstract mixin class _$FitInFieldStateCopyWith<$Res> implements $FitInFieldStateCopyWith<$Res> {
  factory _$FitInFieldStateCopyWith(_FitInFieldState value, $Res Function(_FitInFieldState) _then) = __$FitInFieldStateCopyWithImpl;
@override @useResult
$Res call({
 String text, FitInTime? time, bool invalid
});




}
/// @nodoc
class __$FitInFieldStateCopyWithImpl<$Res>
    implements _$FitInFieldStateCopyWith<$Res> {
  __$FitInFieldStateCopyWithImpl(this._self, this._then);

  final _FitInFieldState _self;
  final $Res Function(_FitInFieldState) _then;

/// Create a copy of FitInFieldState
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? text = null,Object? time = freezed,Object? invalid = null,}) {
  return _then(_FitInFieldState(
text: null == text ? _self.text : text // ignore: cast_nullable_to_non_nullable
as String,time: freezed == time ? _self.time : time // ignore: cast_nullable_to_non_nullable
as FitInTime?,invalid: null == invalid ? _self.invalid : invalid // ignore: cast_nullable_to_non_nullable
as bool,
  ));
}


}

// dart format on
