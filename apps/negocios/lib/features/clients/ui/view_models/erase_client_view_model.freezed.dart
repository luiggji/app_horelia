// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'erase_client_view_model.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$EraseClientState {





@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is EraseClientState);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
    return 'EraseClientState()';
}


}

/// @nodoc
class $EraseClientStateCopyWith<$Res>  {
$EraseClientStateCopyWith(EraseClientState _, $Res Function(EraseClientState) __);
}


/// Adds pattern-matching-related methods to [EraseClientState].
extension EraseClientStatePatterns on EraseClientState {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>({TResult Function( EraseIdle value)?  idle,TResult Function( EraseSending value)?  sending,TResult Function( EraseDone value)?  done,TResult Function( EraseFailure value)?  failure,required TResult orElse(),}){
final _that = this;
switch (_that) {
case EraseIdle() when idle != null:
return idle(_that);case EraseSending() when sending != null:
return sending(_that);case EraseDone() when done != null:
return done(_that);case EraseFailure() when failure != null:
return failure(_that);case _:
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

@optionalTypeArgs TResult map<TResult extends Object?>({required TResult Function( EraseIdle value)  idle,required TResult Function( EraseSending value)  sending,required TResult Function( EraseDone value)  done,required TResult Function( EraseFailure value)  failure,}){
final _that = this;
switch (_that) {
case EraseIdle():
return idle(_that);case EraseSending():
return sending(_that);case EraseDone():
return done(_that);case EraseFailure():
return failure(_that);}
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>({TResult? Function( EraseIdle value)?  idle,TResult? Function( EraseSending value)?  sending,TResult? Function( EraseDone value)?  done,TResult? Function( EraseFailure value)?  failure,}){
final _that = this;
switch (_that) {
case EraseIdle() when idle != null:
return idle(_that);case EraseSending() when sending != null:
return sending(_that);case EraseDone() when done != null:
return done(_that);case EraseFailure() when failure != null:
return failure(_that);case _:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>({TResult Function()?  idle,TResult Function()?  sending,TResult Function( int cancelled)?  done,TResult Function( AppFailure failure)?  failure,required TResult orElse(),}) {final _that = this;
switch (_that) {
case EraseIdle() when idle != null:
return idle();case EraseSending() when sending != null:
return sending();case EraseDone() when done != null:
return done(_that.cancelled);case EraseFailure() when failure != null:
return failure(_that.failure);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>({required TResult Function()  idle,required TResult Function()  sending,required TResult Function( int cancelled)  done,required TResult Function( AppFailure failure)  failure,}) {final _that = this;
switch (_that) {
case EraseIdle():
return idle();case EraseSending():
return sending();case EraseDone():
return done(_that.cancelled);case EraseFailure():
return failure(_that.failure);}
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>({TResult? Function()?  idle,TResult? Function()?  sending,TResult? Function( int cancelled)?  done,TResult? Function( AppFailure failure)?  failure,}) {final _that = this;
switch (_that) {
case EraseIdle() when idle != null:
return idle();case EraseSending() when sending != null:
return sending();case EraseDone() when done != null:
return done(_that.cancelled);case EraseFailure() when failure != null:
return failure(_that.failure);case _:
  return null;

}
}

}

/// @nodoc


class EraseIdle implements EraseClientState {
  const EraseIdle();
  






@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is EraseIdle);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
    return 'EraseClientState.idle()';
}


}




/// @nodoc


class EraseSending implements EraseClientState {
  const EraseSending();
  






@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is EraseSending);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
    return 'EraseClientState.sending()';
}


}




/// @nodoc


class EraseDone implements EraseClientState {
  const EraseDone(this.cancelled);
  

 final  int cancelled;

/// Create a copy of EraseClientState
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$EraseDoneCopyWith<EraseDone> get copyWith => _$EraseDoneCopyWithImpl<EraseDone>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is EraseDone&&(identical(other.cancelled, cancelled) || other.cancelled == cancelled));
}


@override
int get hashCode {
    return Object.hash(runtimeType,cancelled);
}

@override
String toString() {
    return 'EraseClientState.done(cancelled: $cancelled)';
}


}

/// @nodoc
abstract mixin class $EraseDoneCopyWith<$Res> implements $EraseClientStateCopyWith<$Res> {
  factory $EraseDoneCopyWith(EraseDone value, $Res Function(EraseDone) _then) = _$EraseDoneCopyWithImpl;
@useResult
$Res call({
 int cancelled
});




}
/// @nodoc
class _$EraseDoneCopyWithImpl<$Res>
    implements $EraseDoneCopyWith<$Res> {
  _$EraseDoneCopyWithImpl(this._self, this._then);

  final EraseDone _self;
  final $Res Function(EraseDone) _then;

/// Create a copy of EraseClientState
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? cancelled = null,}) {
  return _then(EraseDone(
null == cancelled ? _self.cancelled : cancelled // ignore: cast_nullable_to_non_nullable
as int,
  ));
}


}

/// @nodoc


class EraseFailure implements EraseClientState {
  const EraseFailure(this.failure);
  

 final  AppFailure failure;

/// Create a copy of EraseClientState
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$EraseFailureCopyWith<EraseFailure> get copyWith => _$EraseFailureCopyWithImpl<EraseFailure>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is EraseFailure&&(identical(other.failure, failure) || other.failure == failure));
}


@override
int get hashCode {
    return Object.hash(runtimeType,failure);
}

@override
String toString() {
    return 'EraseClientState.failure(failure: $failure)';
}


}

/// @nodoc
abstract mixin class $EraseFailureCopyWith<$Res> implements $EraseClientStateCopyWith<$Res> {
  factory $EraseFailureCopyWith(EraseFailure value, $Res Function(EraseFailure) _then) = _$EraseFailureCopyWithImpl;
@useResult
$Res call({
 AppFailure failure
});




}
/// @nodoc
class _$EraseFailureCopyWithImpl<$Res>
    implements $EraseFailureCopyWith<$Res> {
  _$EraseFailureCopyWithImpl(this._self, this._then);

  final EraseFailure _self;
  final $Res Function(EraseFailure) _then;

/// Create a copy of EraseClientState
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? failure = null,}) {
  return _then(EraseFailure(
null == failure ? _self.failure : failure // ignore: cast_nullable_to_non_nullable
as AppFailure,
  ));
}


}

// dart format on
