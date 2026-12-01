// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'cancel_by_salon_state.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$CancelBySalonState {





@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is CancelBySalonState);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
    return 'CancelBySalonState()';
}


}

/// @nodoc
class $CancelBySalonStateCopyWith<$Res>  {
$CancelBySalonStateCopyWith(CancelBySalonState _, $Res Function(CancelBySalonState) __);
}


/// Adds pattern-matching-related methods to [CancelBySalonState].
extension CancelBySalonStatePatterns on CancelBySalonState {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>({TResult Function( CancelEditing value)?  editing,TResult Function( CancelSending value)?  sending,TResult Function( CancelDone value)?  done,required TResult orElse(),}){
final _that = this;
switch (_that) {
case CancelEditing() when editing != null:
return editing(_that);case CancelSending() when sending != null:
return sending(_that);case CancelDone() when done != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>({required TResult Function( CancelEditing value)  editing,required TResult Function( CancelSending value)  sending,required TResult Function( CancelDone value)  done,}){
final _that = this;
switch (_that) {
case CancelEditing():
return editing(_that);case CancelSending():
return sending(_that);case CancelDone():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>({TResult? Function( CancelEditing value)?  editing,TResult? Function( CancelSending value)?  sending,TResult? Function( CancelDone value)?  done,}){
final _that = this;
switch (_that) {
case CancelEditing() when editing != null:
return editing(_that);case CancelSending() when sending != null:
return sending(_that);case CancelDone() when done != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>({TResult Function( String reason,  AppFailure? failure,  CancelRefusal? refusal,  SalonAppointment? current)?  editing,TResult Function( String reason)?  sending,TResult Function()?  done,required TResult orElse(),}) {final _that = this;
switch (_that) {
case CancelEditing() when editing != null:
return editing(_that.reason,_that.failure,_that.refusal,_that.current);case CancelSending() when sending != null:
return sending(_that.reason);case CancelDone() when done != null:
return done();case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>({required TResult Function( String reason,  AppFailure? failure,  CancelRefusal? refusal,  SalonAppointment? current)  editing,required TResult Function( String reason)  sending,required TResult Function()  done,}) {final _that = this;
switch (_that) {
case CancelEditing():
return editing(_that.reason,_that.failure,_that.refusal,_that.current);case CancelSending():
return sending(_that.reason);case CancelDone():
return done();}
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>({TResult? Function( String reason,  AppFailure? failure,  CancelRefusal? refusal,  SalonAppointment? current)?  editing,TResult? Function( String reason)?  sending,TResult? Function()?  done,}) {final _that = this;
switch (_that) {
case CancelEditing() when editing != null:
return editing(_that.reason,_that.failure,_that.refusal,_that.current);case CancelSending() when sending != null:
return sending(_that.reason);case CancelDone() when done != null:
return done();case _:
  return null;

}
}

}

/// @nodoc


class CancelEditing implements CancelBySalonState {
  const CancelEditing({this.reason = '', this.failure, this.refusal, this.current});
  

@JsonKey() final  String reason;
 final  AppFailure? failure;
 final  CancelRefusal? refusal;
 final  SalonAppointment? current;

/// Create a copy of CancelBySalonState
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$CancelEditingCopyWith<CancelEditing> get copyWith => _$CancelEditingCopyWithImpl<CancelEditing>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is CancelEditing&&(identical(other.reason, reason) || other.reason == reason)&&(identical(other.failure, failure) || other.failure == failure)&&(identical(other.refusal, refusal) || other.refusal == refusal)&&(identical(other.current, current) || other.current == current));
}


@override
int get hashCode {
    return Object.hash(runtimeType,reason,failure,refusal,current);
}

@override
String toString() {
    return 'CancelBySalonState.editing(reason: $reason, failure: $failure, refusal: $refusal, current: $current)';
}


}

/// @nodoc
abstract mixin class $CancelEditingCopyWith<$Res> implements $CancelBySalonStateCopyWith<$Res> {
  factory $CancelEditingCopyWith(CancelEditing value, $Res Function(CancelEditing) _then) = _$CancelEditingCopyWithImpl;
@useResult
$Res call({
 String reason, AppFailure? failure, CancelRefusal? refusal, SalonAppointment? current
});




}
/// @nodoc
class _$CancelEditingCopyWithImpl<$Res>
    implements $CancelEditingCopyWith<$Res> {
  _$CancelEditingCopyWithImpl(this._self, this._then);

  final CancelEditing _self;
  final $Res Function(CancelEditing) _then;

/// Create a copy of CancelBySalonState
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? reason = null,Object? failure = freezed,Object? refusal = freezed,Object? current = freezed,}) {
  return _then(CancelEditing(
reason: null == reason ? _self.reason : reason // ignore: cast_nullable_to_non_nullable
as String,failure: freezed == failure ? _self.failure : failure // ignore: cast_nullable_to_non_nullable
as AppFailure?,refusal: freezed == refusal ? _self.refusal : refusal // ignore: cast_nullable_to_non_nullable
as CancelRefusal?,current: freezed == current ? _self.current : current // ignore: cast_nullable_to_non_nullable
as SalonAppointment?,
  ));
}


}

/// @nodoc


class CancelSending implements CancelBySalonState {
  const CancelSending({required this.reason});
  

 final  String reason;

/// Create a copy of CancelBySalonState
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$CancelSendingCopyWith<CancelSending> get copyWith => _$CancelSendingCopyWithImpl<CancelSending>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is CancelSending&&(identical(other.reason, reason) || other.reason == reason));
}


@override
int get hashCode {
    return Object.hash(runtimeType,reason);
}

@override
String toString() {
    return 'CancelBySalonState.sending(reason: $reason)';
}


}

/// @nodoc
abstract mixin class $CancelSendingCopyWith<$Res> implements $CancelBySalonStateCopyWith<$Res> {
  factory $CancelSendingCopyWith(CancelSending value, $Res Function(CancelSending) _then) = _$CancelSendingCopyWithImpl;
@useResult
$Res call({
 String reason
});




}
/// @nodoc
class _$CancelSendingCopyWithImpl<$Res>
    implements $CancelSendingCopyWith<$Res> {
  _$CancelSendingCopyWithImpl(this._self, this._then);

  final CancelSending _self;
  final $Res Function(CancelSending) _then;

/// Create a copy of CancelBySalonState
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? reason = null,}) {
  return _then(CancelSending(
reason: null == reason ? _self.reason : reason // ignore: cast_nullable_to_non_nullable
as String,
  ));
}


}

/// @nodoc


class CancelDone implements CancelBySalonState {
  const CancelDone();
  






@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is CancelDone);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
    return 'CancelBySalonState.done()';
}


}




// dart format on
