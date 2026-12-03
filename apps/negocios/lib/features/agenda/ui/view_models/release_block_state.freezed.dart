// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'release_block_state.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$ReleaseBlockState {





@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is ReleaseBlockState);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
    return 'ReleaseBlockState()';
}


}

/// @nodoc
class $ReleaseBlockStateCopyWith<$Res>  {
$ReleaseBlockStateCopyWith(ReleaseBlockState _, $Res Function(ReleaseBlockState) __);
}


/// Adds pattern-matching-related methods to [ReleaseBlockState].
extension ReleaseBlockStatePatterns on ReleaseBlockState {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>({TResult Function( ReleaseIdle value)?  idle,TResult Function( ReleaseSending value)?  sending,TResult Function( ReleaseDone value)?  done,TResult Function( ReleaseGone value)?  gone,required TResult orElse(),}){
final _that = this;
switch (_that) {
case ReleaseIdle() when idle != null:
return idle(_that);case ReleaseSending() when sending != null:
return sending(_that);case ReleaseDone() when done != null:
return done(_that);case ReleaseGone() when gone != null:
return gone(_that);case _:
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

@optionalTypeArgs TResult map<TResult extends Object?>({required TResult Function( ReleaseIdle value)  idle,required TResult Function( ReleaseSending value)  sending,required TResult Function( ReleaseDone value)  done,required TResult Function( ReleaseGone value)  gone,}){
final _that = this;
switch (_that) {
case ReleaseIdle():
return idle(_that);case ReleaseSending():
return sending(_that);case ReleaseDone():
return done(_that);case ReleaseGone():
return gone(_that);}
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>({TResult? Function( ReleaseIdle value)?  idle,TResult? Function( ReleaseSending value)?  sending,TResult? Function( ReleaseDone value)?  done,TResult? Function( ReleaseGone value)?  gone,}){
final _that = this;
switch (_that) {
case ReleaseIdle() when idle != null:
return idle(_that);case ReleaseSending() when sending != null:
return sending(_that);case ReleaseDone() when done != null:
return done(_that);case ReleaseGone() when gone != null:
return gone(_that);case _:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>({TResult Function( AppFailure? failure)?  idle,TResult Function()?  sending,TResult Function()?  done,TResult Function()?  gone,required TResult orElse(),}) {final _that = this;
switch (_that) {
case ReleaseIdle() when idle != null:
return idle(_that.failure);case ReleaseSending() when sending != null:
return sending();case ReleaseDone() when done != null:
return done();case ReleaseGone() when gone != null:
return gone();case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>({required TResult Function( AppFailure? failure)  idle,required TResult Function()  sending,required TResult Function()  done,required TResult Function()  gone,}) {final _that = this;
switch (_that) {
case ReleaseIdle():
return idle(_that.failure);case ReleaseSending():
return sending();case ReleaseDone():
return done();case ReleaseGone():
return gone();}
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>({TResult? Function( AppFailure? failure)?  idle,TResult? Function()?  sending,TResult? Function()?  done,TResult? Function()?  gone,}) {final _that = this;
switch (_that) {
case ReleaseIdle() when idle != null:
return idle(_that.failure);case ReleaseSending() when sending != null:
return sending();case ReleaseDone() when done != null:
return done();case ReleaseGone() when gone != null:
return gone();case _:
  return null;

}
}

}

/// @nodoc


class ReleaseIdle implements ReleaseBlockState {
  const ReleaseIdle({this.failure});
  

 final  AppFailure? failure;

/// Create a copy of ReleaseBlockState
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$ReleaseIdleCopyWith<ReleaseIdle> get copyWith => _$ReleaseIdleCopyWithImpl<ReleaseIdle>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is ReleaseIdle&&(identical(other.failure, failure) || other.failure == failure));
}


@override
int get hashCode {
    return Object.hash(runtimeType,failure);
}

@override
String toString() {
    return 'ReleaseBlockState.idle(failure: $failure)';
}


}

/// @nodoc
abstract mixin class $ReleaseIdleCopyWith<$Res> implements $ReleaseBlockStateCopyWith<$Res> {
  factory $ReleaseIdleCopyWith(ReleaseIdle value, $Res Function(ReleaseIdle) _then) = _$ReleaseIdleCopyWithImpl;
@useResult
$Res call({
 AppFailure? failure
});




}
/// @nodoc
class _$ReleaseIdleCopyWithImpl<$Res>
    implements $ReleaseIdleCopyWith<$Res> {
  _$ReleaseIdleCopyWithImpl(this._self, this._then);

  final ReleaseIdle _self;
  final $Res Function(ReleaseIdle) _then;

/// Create a copy of ReleaseBlockState
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? failure = freezed,}) {
  return _then(ReleaseIdle(
failure: freezed == failure ? _self.failure : failure // ignore: cast_nullable_to_non_nullable
as AppFailure?,
  ));
}


}

/// @nodoc


class ReleaseSending implements ReleaseBlockState {
  const ReleaseSending();
  






@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is ReleaseSending);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
    return 'ReleaseBlockState.sending()';
}


}




/// @nodoc


class ReleaseDone implements ReleaseBlockState {
  const ReleaseDone();
  






@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is ReleaseDone);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
    return 'ReleaseBlockState.done()';
}


}




/// @nodoc


class ReleaseGone implements ReleaseBlockState {
  const ReleaseGone();
  






@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is ReleaseGone);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
    return 'ReleaseBlockState.gone()';
}


}




// dart format on
