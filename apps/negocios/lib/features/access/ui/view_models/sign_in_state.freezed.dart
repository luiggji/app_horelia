// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'sign_in_state.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$SignInState {





@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is SignInState);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
    return 'SignInState()';
}


}

/// @nodoc
class $SignInStateCopyWith<$Res>  {
$SignInStateCopyWith(SignInState _, $Res Function(SignInState) __);
}


/// Adds pattern-matching-related methods to [SignInState].
extension SignInStatePatterns on SignInState {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>({TResult Function( SignInInitial value)?  initial,TResult Function( SignInInvalidEmail value)?  invalidEmail,TResult Function( SignInSending value)?  sending,TResult Function( SignInFailure value)?  failure,TResult Function( SignInSent value)?  sent,required TResult orElse(),}){
final _that = this;
switch (_that) {
case SignInInitial() when initial != null:
return initial(_that);case SignInInvalidEmail() when invalidEmail != null:
return invalidEmail(_that);case SignInSending() when sending != null:
return sending(_that);case SignInFailure() when failure != null:
return failure(_that);case SignInSent() when sent != null:
return sent(_that);case _:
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

@optionalTypeArgs TResult map<TResult extends Object?>({required TResult Function( SignInInitial value)  initial,required TResult Function( SignInInvalidEmail value)  invalidEmail,required TResult Function( SignInSending value)  sending,required TResult Function( SignInFailure value)  failure,required TResult Function( SignInSent value)  sent,}){
final _that = this;
switch (_that) {
case SignInInitial():
return initial(_that);case SignInInvalidEmail():
return invalidEmail(_that);case SignInSending():
return sending(_that);case SignInFailure():
return failure(_that);case SignInSent():
return sent(_that);}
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>({TResult? Function( SignInInitial value)?  initial,TResult? Function( SignInInvalidEmail value)?  invalidEmail,TResult? Function( SignInSending value)?  sending,TResult? Function( SignInFailure value)?  failure,TResult? Function( SignInSent value)?  sent,}){
final _that = this;
switch (_that) {
case SignInInitial() when initial != null:
return initial(_that);case SignInInvalidEmail() when invalidEmail != null:
return invalidEmail(_that);case SignInSending() when sending != null:
return sending(_that);case SignInFailure() when failure != null:
return failure(_that);case SignInSent() when sent != null:
return sent(_that);case _:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>({TResult Function( bool sessionEnded,  bool deviceNotReady)?  initial,TResult Function()?  invalidEmail,TResult Function()?  sending,TResult Function( AppFailure failure)?  failure,TResult Function( EmailAddress email)?  sent,required TResult orElse(),}) {final _that = this;
switch (_that) {
case SignInInitial() when initial != null:
return initial(_that.sessionEnded,_that.deviceNotReady);case SignInInvalidEmail() when invalidEmail != null:
return invalidEmail();case SignInSending() when sending != null:
return sending();case SignInFailure() when failure != null:
return failure(_that.failure);case SignInSent() when sent != null:
return sent(_that.email);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>({required TResult Function( bool sessionEnded,  bool deviceNotReady)  initial,required TResult Function()  invalidEmail,required TResult Function()  sending,required TResult Function( AppFailure failure)  failure,required TResult Function( EmailAddress email)  sent,}) {final _that = this;
switch (_that) {
case SignInInitial():
return initial(_that.sessionEnded,_that.deviceNotReady);case SignInInvalidEmail():
return invalidEmail();case SignInSending():
return sending();case SignInFailure():
return failure(_that.failure);case SignInSent():
return sent(_that.email);}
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>({TResult? Function( bool sessionEnded,  bool deviceNotReady)?  initial,TResult? Function()?  invalidEmail,TResult? Function()?  sending,TResult? Function( AppFailure failure)?  failure,TResult? Function( EmailAddress email)?  sent,}) {final _that = this;
switch (_that) {
case SignInInitial() when initial != null:
return initial(_that.sessionEnded,_that.deviceNotReady);case SignInInvalidEmail() when invalidEmail != null:
return invalidEmail();case SignInSending() when sending != null:
return sending();case SignInFailure() when failure != null:
return failure(_that.failure);case SignInSent() when sent != null:
return sent(_that.email);case _:
  return null;

}
}

}

/// @nodoc


class SignInInitial implements SignInState {
  const SignInInitial({this.sessionEnded = false, this.deviceNotReady = false});
  

@JsonKey() final  bool sessionEnded;
@JsonKey() final  bool deviceNotReady;

/// Create a copy of SignInState
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$SignInInitialCopyWith<SignInInitial> get copyWith => _$SignInInitialCopyWithImpl<SignInInitial>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is SignInInitial&&(identical(other.sessionEnded, sessionEnded) || other.sessionEnded == sessionEnded)&&(identical(other.deviceNotReady, deviceNotReady) || other.deviceNotReady == deviceNotReady));
}


@override
int get hashCode {
    return Object.hash(runtimeType,sessionEnded,deviceNotReady);
}

@override
String toString() {
    return 'SignInState.initial(sessionEnded: $sessionEnded, deviceNotReady: $deviceNotReady)';
}


}

/// @nodoc
abstract mixin class $SignInInitialCopyWith<$Res> implements $SignInStateCopyWith<$Res> {
  factory $SignInInitialCopyWith(SignInInitial value, $Res Function(SignInInitial) _then) = _$SignInInitialCopyWithImpl;
@useResult
$Res call({
 bool sessionEnded, bool deviceNotReady
});




}
/// @nodoc
class _$SignInInitialCopyWithImpl<$Res>
    implements $SignInInitialCopyWith<$Res> {
  _$SignInInitialCopyWithImpl(this._self, this._then);

  final SignInInitial _self;
  final $Res Function(SignInInitial) _then;

/// Create a copy of SignInState
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? sessionEnded = null,Object? deviceNotReady = null,}) {
  return _then(SignInInitial(
sessionEnded: null == sessionEnded ? _self.sessionEnded : sessionEnded // ignore: cast_nullable_to_non_nullable
as bool,deviceNotReady: null == deviceNotReady ? _self.deviceNotReady : deviceNotReady // ignore: cast_nullable_to_non_nullable
as bool,
  ));
}


}

/// @nodoc


class SignInInvalidEmail implements SignInState {
  const SignInInvalidEmail();
  






@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is SignInInvalidEmail);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
    return 'SignInState.invalidEmail()';
}


}




/// @nodoc


class SignInSending implements SignInState {
  const SignInSending();
  






@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is SignInSending);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
    return 'SignInState.sending()';
}


}




/// @nodoc


class SignInFailure implements SignInState {
  const SignInFailure(this.failure);
  

 final  AppFailure failure;

/// Create a copy of SignInState
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$SignInFailureCopyWith<SignInFailure> get copyWith => _$SignInFailureCopyWithImpl<SignInFailure>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is SignInFailure&&(identical(other.failure, failure) || other.failure == failure));
}


@override
int get hashCode {
    return Object.hash(runtimeType,failure);
}

@override
String toString() {
    return 'SignInState.failure(failure: $failure)';
}


}

/// @nodoc
abstract mixin class $SignInFailureCopyWith<$Res> implements $SignInStateCopyWith<$Res> {
  factory $SignInFailureCopyWith(SignInFailure value, $Res Function(SignInFailure) _then) = _$SignInFailureCopyWithImpl;
@useResult
$Res call({
 AppFailure failure
});




}
/// @nodoc
class _$SignInFailureCopyWithImpl<$Res>
    implements $SignInFailureCopyWith<$Res> {
  _$SignInFailureCopyWithImpl(this._self, this._then);

  final SignInFailure _self;
  final $Res Function(SignInFailure) _then;

/// Create a copy of SignInState
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? failure = null,}) {
  return _then(SignInFailure(
null == failure ? _self.failure : failure // ignore: cast_nullable_to_non_nullable
as AppFailure,
  ));
}


}

/// @nodoc


class SignInSent implements SignInState {
  const SignInSent(this.email);
  

 final  EmailAddress email;

/// Create a copy of SignInState
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$SignInSentCopyWith<SignInSent> get copyWith => _$SignInSentCopyWithImpl<SignInSent>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is SignInSent&&(identical(other.email, email) || other.email == email));
}


@override
int get hashCode {
    return Object.hash(runtimeType,email);
}

@override
String toString() {
    return 'SignInState.sent(email: $email)';
}


}

/// @nodoc
abstract mixin class $SignInSentCopyWith<$Res> implements $SignInStateCopyWith<$Res> {
  factory $SignInSentCopyWith(SignInSent value, $Res Function(SignInSent) _then) = _$SignInSentCopyWithImpl;
@useResult
$Res call({
 EmailAddress email
});




}
/// @nodoc
class _$SignInSentCopyWithImpl<$Res>
    implements $SignInSentCopyWith<$Res> {
  _$SignInSentCopyWithImpl(this._self, this._then);

  final SignInSent _self;
  final $Res Function(SignInSent) _then;

/// Create a copy of SignInState
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? email = null,}) {
  return _then(SignInSent(
null == email ? _self.email : email // ignore: cast_nullable_to_non_nullable
as EmailAddress,
  ));
}


}

// dart format on
