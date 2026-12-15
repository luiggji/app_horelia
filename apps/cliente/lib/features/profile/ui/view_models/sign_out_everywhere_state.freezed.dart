// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'sign_out_everywhere_state.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$SignOutEverywhereState {





@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is SignOutEverywhereState);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
    return 'SignOutEverywhereState()';
}


}

/// @nodoc
class $SignOutEverywhereStateCopyWith<$Res>  {
$SignOutEverywhereStateCopyWith(SignOutEverywhereState _, $Res Function(SignOutEverywhereState) __);
}


/// Adds pattern-matching-related methods to [SignOutEverywhereState].
extension SignOutEverywhereStatePatterns on SignOutEverywhereState {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>({TResult Function( SignOutEverywhereInitial value)?  initial,TResult Function( SignOutEverywhereLeaving value)?  leaving,TResult Function( SignOutEverywhereFailure value)?  failure,TResult Function( SignOutEverywhereDone value)?  done,required TResult orElse(),}){
final _that = this;
switch (_that) {
case SignOutEverywhereInitial() when initial != null:
return initial(_that);case SignOutEverywhereLeaving() when leaving != null:
return leaving(_that);case SignOutEverywhereFailure() when failure != null:
return failure(_that);case SignOutEverywhereDone() when done != null:
return done(_that);case _:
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

@optionalTypeArgs TResult map<TResult extends Object?>({required TResult Function( SignOutEverywhereInitial value)  initial,required TResult Function( SignOutEverywhereLeaving value)  leaving,required TResult Function( SignOutEverywhereFailure value)  failure,required TResult Function( SignOutEverywhereDone value)  done,}){
final _that = this;
switch (_that) {
case SignOutEverywhereInitial():
return initial(_that);case SignOutEverywhereLeaving():
return leaving(_that);case SignOutEverywhereFailure():
return failure(_that);case SignOutEverywhereDone():
return done(_that);}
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>({TResult? Function( SignOutEverywhereInitial value)?  initial,TResult? Function( SignOutEverywhereLeaving value)?  leaving,TResult? Function( SignOutEverywhereFailure value)?  failure,TResult? Function( SignOutEverywhereDone value)?  done,}){
final _that = this;
switch (_that) {
case SignOutEverywhereInitial() when initial != null:
return initial(_that);case SignOutEverywhereLeaving() when leaving != null:
return leaving(_that);case SignOutEverywhereFailure() when failure != null:
return failure(_that);case SignOutEverywhereDone() when done != null:
return done(_that);case _:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>({TResult Function()?  initial,TResult Function()?  leaving,TResult Function( AppFailure failure)?  failure,TResult Function( bool othersEnded)?  done,required TResult orElse(),}) {final _that = this;
switch (_that) {
case SignOutEverywhereInitial() when initial != null:
return initial();case SignOutEverywhereLeaving() when leaving != null:
return leaving();case SignOutEverywhereFailure() when failure != null:
return failure(_that.failure);case SignOutEverywhereDone() when done != null:
return done(_that.othersEnded);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>({required TResult Function()  initial,required TResult Function()  leaving,required TResult Function( AppFailure failure)  failure,required TResult Function( bool othersEnded)  done,}) {final _that = this;
switch (_that) {
case SignOutEverywhereInitial():
return initial();case SignOutEverywhereLeaving():
return leaving();case SignOutEverywhereFailure():
return failure(_that.failure);case SignOutEverywhereDone():
return done(_that.othersEnded);}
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>({TResult? Function()?  initial,TResult? Function()?  leaving,TResult? Function( AppFailure failure)?  failure,TResult? Function( bool othersEnded)?  done,}) {final _that = this;
switch (_that) {
case SignOutEverywhereInitial() when initial != null:
return initial();case SignOutEverywhereLeaving() when leaving != null:
return leaving();case SignOutEverywhereFailure() when failure != null:
return failure(_that.failure);case SignOutEverywhereDone() when done != null:
return done(_that.othersEnded);case _:
  return null;

}
}

}

/// @nodoc


class SignOutEverywhereInitial implements SignOutEverywhereState {
  const SignOutEverywhereInitial();
  






@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is SignOutEverywhereInitial);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
    return 'SignOutEverywhereState.initial()';
}


}




/// @nodoc


class SignOutEverywhereLeaving implements SignOutEverywhereState {
  const SignOutEverywhereLeaving();
  






@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is SignOutEverywhereLeaving);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
    return 'SignOutEverywhereState.leaving()';
}


}




/// @nodoc


class SignOutEverywhereFailure implements SignOutEverywhereState {
  const SignOutEverywhereFailure(this.failure);
  

 final  AppFailure failure;

/// Create a copy of SignOutEverywhereState
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$SignOutEverywhereFailureCopyWith<SignOutEverywhereFailure> get copyWith => _$SignOutEverywhereFailureCopyWithImpl<SignOutEverywhereFailure>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is SignOutEverywhereFailure&&(identical(other.failure, failure) || other.failure == failure));
}


@override
int get hashCode {
    return Object.hash(runtimeType,failure);
}

@override
String toString() {
    return 'SignOutEverywhereState.failure(failure: $failure)';
}


}

/// @nodoc
abstract mixin class $SignOutEverywhereFailureCopyWith<$Res> implements $SignOutEverywhereStateCopyWith<$Res> {
  factory $SignOutEverywhereFailureCopyWith(SignOutEverywhereFailure value, $Res Function(SignOutEverywhereFailure) _then) = _$SignOutEverywhereFailureCopyWithImpl;
@useResult
$Res call({
 AppFailure failure
});




}
/// @nodoc
class _$SignOutEverywhereFailureCopyWithImpl<$Res>
    implements $SignOutEverywhereFailureCopyWith<$Res> {
  _$SignOutEverywhereFailureCopyWithImpl(this._self, this._then);

  final SignOutEverywhereFailure _self;
  final $Res Function(SignOutEverywhereFailure) _then;

/// Create a copy of SignOutEverywhereState
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? failure = null,}) {
  return _then(SignOutEverywhereFailure(
null == failure ? _self.failure : failure // ignore: cast_nullable_to_non_nullable
as AppFailure,
  ));
}


}

/// @nodoc


class SignOutEverywhereDone implements SignOutEverywhereState {
  const SignOutEverywhereDone({required this.othersEnded});
  

 final  bool othersEnded;

/// Create a copy of SignOutEverywhereState
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$SignOutEverywhereDoneCopyWith<SignOutEverywhereDone> get copyWith => _$SignOutEverywhereDoneCopyWithImpl<SignOutEverywhereDone>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is SignOutEverywhereDone&&(identical(other.othersEnded, othersEnded) || other.othersEnded == othersEnded));
}


@override
int get hashCode {
    return Object.hash(runtimeType,othersEnded);
}

@override
String toString() {
    return 'SignOutEverywhereState.done(othersEnded: $othersEnded)';
}


}

/// @nodoc
abstract mixin class $SignOutEverywhereDoneCopyWith<$Res> implements $SignOutEverywhereStateCopyWith<$Res> {
  factory $SignOutEverywhereDoneCopyWith(SignOutEverywhereDone value, $Res Function(SignOutEverywhereDone) _then) = _$SignOutEverywhereDoneCopyWithImpl;
@useResult
$Res call({
 bool othersEnded
});




}
/// @nodoc
class _$SignOutEverywhereDoneCopyWithImpl<$Res>
    implements $SignOutEverywhereDoneCopyWith<$Res> {
  _$SignOutEverywhereDoneCopyWithImpl(this._self, this._then);

  final SignOutEverywhereDone _self;
  final $Res Function(SignOutEverywhereDone) _then;

/// Create a copy of SignOutEverywhereState
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? othersEnded = null,}) {
  return _then(SignOutEverywhereDone(
othersEnded: null == othersEnded ? _self.othersEnded : othersEnded // ignore: cast_nullable_to_non_nullable
as bool,
  ));
}


}

// dart format on
