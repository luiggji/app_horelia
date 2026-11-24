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

 SignInMethod? get lastMethod;
/// Create a copy of SignInState
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$SignInStateCopyWith<SignInState> get copyWith => _$SignInStateCopyWithImpl<SignInState>(this as SignInState, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as SignInState;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is SignInState&&(identical(other.lastMethod, _this.lastMethod) || other.lastMethod == _this.lastMethod));
}


@override
int get hashCode {
  final _this = this as SignInState;
  return Object.hash(runtimeType,_this.lastMethod);
}

@override
String toString() {
  final _this = this as SignInState;
  return 'SignInState(lastMethod: ${_this.lastMethod})';
}


}

/// @nodoc
abstract mixin class $SignInStateCopyWith<$Res>  {
  factory $SignInStateCopyWith(SignInState value, $Res Function(SignInState) _then) = _$SignInStateCopyWithImpl;
@useResult
$Res call({
 SignInMethod? lastMethod
});




}
/// @nodoc
class _$SignInStateCopyWithImpl<$Res>
    implements $SignInStateCopyWith<$Res> {
  _$SignInStateCopyWithImpl(this._self, this._then);

  final SignInState _self;
  final $Res Function(SignInState) _then;

/// Create a copy of SignInState
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? lastMethod = freezed,}) {
  return _then(_self.copyWith(
lastMethod: freezed == lastMethod ? _self.lastMethod : lastMethod // ignore: cast_nullable_to_non_nullable
as SignInMethod?,
  ));
}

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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>({TResult Function( SignInInitial value)?  initial,TResult Function( SignInLoading value)?  loading,TResult Function( SignInInvalidEmail value)?  invalidEmail,TResult Function( SignInCodeNotSent value)?  codeNotSent,TResult Function( SignInFailure value)?  failure,TResult Function( SignInCodeSent value)?  codeSent,TResult Function( SignInSuccess value)?  success,TResult Function( SignInAlreadySignedIn value)?  alreadySignedIn,TResult Function( SignInGuest value)?  guest,required TResult orElse(),}){
final _that = this;
switch (_that) {
case SignInInitial() when initial != null:
return initial(_that);case SignInLoading() when loading != null:
return loading(_that);case SignInInvalidEmail() when invalidEmail != null:
return invalidEmail(_that);case SignInCodeNotSent() when codeNotSent != null:
return codeNotSent(_that);case SignInFailure() when failure != null:
return failure(_that);case SignInCodeSent() when codeSent != null:
return codeSent(_that);case SignInSuccess() when success != null:
return success(_that);case SignInAlreadySignedIn() when alreadySignedIn != null:
return alreadySignedIn(_that);case SignInGuest() when guest != null:
return guest(_that);case _:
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

@optionalTypeArgs TResult map<TResult extends Object?>({required TResult Function( SignInInitial value)  initial,required TResult Function( SignInLoading value)  loading,required TResult Function( SignInInvalidEmail value)  invalidEmail,required TResult Function( SignInCodeNotSent value)  codeNotSent,required TResult Function( SignInFailure value)  failure,required TResult Function( SignInCodeSent value)  codeSent,required TResult Function( SignInSuccess value)  success,required TResult Function( SignInAlreadySignedIn value)  alreadySignedIn,required TResult Function( SignInGuest value)  guest,}){
final _that = this;
switch (_that) {
case SignInInitial():
return initial(_that);case SignInLoading():
return loading(_that);case SignInInvalidEmail():
return invalidEmail(_that);case SignInCodeNotSent():
return codeNotSent(_that);case SignInFailure():
return failure(_that);case SignInCodeSent():
return codeSent(_that);case SignInSuccess():
return success(_that);case SignInAlreadySignedIn():
return alreadySignedIn(_that);case SignInGuest():
return guest(_that);}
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>({TResult? Function( SignInInitial value)?  initial,TResult? Function( SignInLoading value)?  loading,TResult? Function( SignInInvalidEmail value)?  invalidEmail,TResult? Function( SignInCodeNotSent value)?  codeNotSent,TResult? Function( SignInFailure value)?  failure,TResult? Function( SignInCodeSent value)?  codeSent,TResult? Function( SignInSuccess value)?  success,TResult? Function( SignInAlreadySignedIn value)?  alreadySignedIn,TResult? Function( SignInGuest value)?  guest,}){
final _that = this;
switch (_that) {
case SignInInitial() when initial != null:
return initial(_that);case SignInLoading() when loading != null:
return loading(_that);case SignInInvalidEmail() when invalidEmail != null:
return invalidEmail(_that);case SignInCodeNotSent() when codeNotSent != null:
return codeNotSent(_that);case SignInFailure() when failure != null:
return failure(_that);case SignInCodeSent() when codeSent != null:
return codeSent(_that);case SignInSuccess() when success != null:
return success(_that);case SignInAlreadySignedIn() when alreadySignedIn != null:
return alreadySignedIn(_that);case SignInGuest() when guest != null:
return guest(_that);case _:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>({TResult Function( SignInMethod? lastMethod)?  initial,TResult Function( SignInBusy busy,  SignInMethod? lastMethod)?  loading,TResult Function( ValidationReason reason,  SignInMethod? lastMethod)?  invalidEmail,TResult Function( SignInMethod? lastMethod)?  codeNotSent,TResult Function( AppFailure failure,  SignInMethod? lastMethod)?  failure,TResult Function( String email,  SignInMethod? lastMethod)?  codeSent,TResult Function( bool needsProfile,  SignInMethod? lastMethod)?  success,TResult Function( SignInMethod? lastMethod)?  alreadySignedIn,TResult Function( SignInMethod? lastMethod)?  guest,required TResult orElse(),}) {final _that = this;
switch (_that) {
case SignInInitial() when initial != null:
return initial(_that.lastMethod);case SignInLoading() when loading != null:
return loading(_that.busy,_that.lastMethod);case SignInInvalidEmail() when invalidEmail != null:
return invalidEmail(_that.reason,_that.lastMethod);case SignInCodeNotSent() when codeNotSent != null:
return codeNotSent(_that.lastMethod);case SignInFailure() when failure != null:
return failure(_that.failure,_that.lastMethod);case SignInCodeSent() when codeSent != null:
return codeSent(_that.email,_that.lastMethod);case SignInSuccess() when success != null:
return success(_that.needsProfile,_that.lastMethod);case SignInAlreadySignedIn() when alreadySignedIn != null:
return alreadySignedIn(_that.lastMethod);case SignInGuest() when guest != null:
return guest(_that.lastMethod);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>({required TResult Function( SignInMethod? lastMethod)  initial,required TResult Function( SignInBusy busy,  SignInMethod? lastMethod)  loading,required TResult Function( ValidationReason reason,  SignInMethod? lastMethod)  invalidEmail,required TResult Function( SignInMethod? lastMethod)  codeNotSent,required TResult Function( AppFailure failure,  SignInMethod? lastMethod)  failure,required TResult Function( String email,  SignInMethod? lastMethod)  codeSent,required TResult Function( bool needsProfile,  SignInMethod? lastMethod)  success,required TResult Function( SignInMethod? lastMethod)  alreadySignedIn,required TResult Function( SignInMethod? lastMethod)  guest,}) {final _that = this;
switch (_that) {
case SignInInitial():
return initial(_that.lastMethod);case SignInLoading():
return loading(_that.busy,_that.lastMethod);case SignInInvalidEmail():
return invalidEmail(_that.reason,_that.lastMethod);case SignInCodeNotSent():
return codeNotSent(_that.lastMethod);case SignInFailure():
return failure(_that.failure,_that.lastMethod);case SignInCodeSent():
return codeSent(_that.email,_that.lastMethod);case SignInSuccess():
return success(_that.needsProfile,_that.lastMethod);case SignInAlreadySignedIn():
return alreadySignedIn(_that.lastMethod);case SignInGuest():
return guest(_that.lastMethod);}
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>({TResult? Function( SignInMethod? lastMethod)?  initial,TResult? Function( SignInBusy busy,  SignInMethod? lastMethod)?  loading,TResult? Function( ValidationReason reason,  SignInMethod? lastMethod)?  invalidEmail,TResult? Function( SignInMethod? lastMethod)?  codeNotSent,TResult? Function( AppFailure failure,  SignInMethod? lastMethod)?  failure,TResult? Function( String email,  SignInMethod? lastMethod)?  codeSent,TResult? Function( bool needsProfile,  SignInMethod? lastMethod)?  success,TResult? Function( SignInMethod? lastMethod)?  alreadySignedIn,TResult? Function( SignInMethod? lastMethod)?  guest,}) {final _that = this;
switch (_that) {
case SignInInitial() when initial != null:
return initial(_that.lastMethod);case SignInLoading() when loading != null:
return loading(_that.busy,_that.lastMethod);case SignInInvalidEmail() when invalidEmail != null:
return invalidEmail(_that.reason,_that.lastMethod);case SignInCodeNotSent() when codeNotSent != null:
return codeNotSent(_that.lastMethod);case SignInFailure() when failure != null:
return failure(_that.failure,_that.lastMethod);case SignInCodeSent() when codeSent != null:
return codeSent(_that.email,_that.lastMethod);case SignInSuccess() when success != null:
return success(_that.needsProfile,_that.lastMethod);case SignInAlreadySignedIn() when alreadySignedIn != null:
return alreadySignedIn(_that.lastMethod);case SignInGuest() when guest != null:
return guest(_that.lastMethod);case _:
  return null;

}
}

}

/// @nodoc


class SignInInitial implements SignInState {
  const SignInInitial({this.lastMethod});
  

@override final  SignInMethod? lastMethod;

/// Create a copy of SignInState
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$SignInInitialCopyWith<SignInInitial> get copyWith => _$SignInInitialCopyWithImpl<SignInInitial>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is SignInInitial&&(identical(other.lastMethod, lastMethod) || other.lastMethod == lastMethod));
}


@override
int get hashCode {
    return Object.hash(runtimeType,lastMethod);
}

@override
String toString() {
    return 'SignInState.initial(lastMethod: $lastMethod)';
}


}

/// @nodoc
abstract mixin class $SignInInitialCopyWith<$Res> implements $SignInStateCopyWith<$Res> {
  factory $SignInInitialCopyWith(SignInInitial value, $Res Function(SignInInitial) _then) = _$SignInInitialCopyWithImpl;
@override @useResult
$Res call({
 SignInMethod? lastMethod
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
@override @pragma('vm:prefer-inline') $Res call({Object? lastMethod = freezed,}) {
  return _then(SignInInitial(
lastMethod: freezed == lastMethod ? _self.lastMethod : lastMethod // ignore: cast_nullable_to_non_nullable
as SignInMethod?,
  ));
}


}

/// @nodoc


class SignInLoading implements SignInState {
  const SignInLoading({required this.busy, this.lastMethod});
  

 final  SignInBusy busy;
@override final  SignInMethod? lastMethod;

/// Create a copy of SignInState
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$SignInLoadingCopyWith<SignInLoading> get copyWith => _$SignInLoadingCopyWithImpl<SignInLoading>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is SignInLoading&&(identical(other.busy, busy) || other.busy == busy)&&(identical(other.lastMethod, lastMethod) || other.lastMethod == lastMethod));
}


@override
int get hashCode {
    return Object.hash(runtimeType,busy,lastMethod);
}

@override
String toString() {
    return 'SignInState.loading(busy: $busy, lastMethod: $lastMethod)';
}


}

/// @nodoc
abstract mixin class $SignInLoadingCopyWith<$Res> implements $SignInStateCopyWith<$Res> {
  factory $SignInLoadingCopyWith(SignInLoading value, $Res Function(SignInLoading) _then) = _$SignInLoadingCopyWithImpl;
@override @useResult
$Res call({
 SignInBusy busy, SignInMethod? lastMethod
});




}
/// @nodoc
class _$SignInLoadingCopyWithImpl<$Res>
    implements $SignInLoadingCopyWith<$Res> {
  _$SignInLoadingCopyWithImpl(this._self, this._then);

  final SignInLoading _self;
  final $Res Function(SignInLoading) _then;

/// Create a copy of SignInState
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? busy = null,Object? lastMethod = freezed,}) {
  return _then(SignInLoading(
busy: null == busy ? _self.busy : busy // ignore: cast_nullable_to_non_nullable
as SignInBusy,lastMethod: freezed == lastMethod ? _self.lastMethod : lastMethod // ignore: cast_nullable_to_non_nullable
as SignInMethod?,
  ));
}


}

/// @nodoc


class SignInInvalidEmail implements SignInState {
  const SignInInvalidEmail({required this.reason, this.lastMethod});
  

 final  ValidationReason reason;
@override final  SignInMethod? lastMethod;

/// Create a copy of SignInState
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$SignInInvalidEmailCopyWith<SignInInvalidEmail> get copyWith => _$SignInInvalidEmailCopyWithImpl<SignInInvalidEmail>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is SignInInvalidEmail&&(identical(other.reason, reason) || other.reason == reason)&&(identical(other.lastMethod, lastMethod) || other.lastMethod == lastMethod));
}


@override
int get hashCode {
    return Object.hash(runtimeType,reason,lastMethod);
}

@override
String toString() {
    return 'SignInState.invalidEmail(reason: $reason, lastMethod: $lastMethod)';
}


}

/// @nodoc
abstract mixin class $SignInInvalidEmailCopyWith<$Res> implements $SignInStateCopyWith<$Res> {
  factory $SignInInvalidEmailCopyWith(SignInInvalidEmail value, $Res Function(SignInInvalidEmail) _then) = _$SignInInvalidEmailCopyWithImpl;
@override @useResult
$Res call({
 ValidationReason reason, SignInMethod? lastMethod
});




}
/// @nodoc
class _$SignInInvalidEmailCopyWithImpl<$Res>
    implements $SignInInvalidEmailCopyWith<$Res> {
  _$SignInInvalidEmailCopyWithImpl(this._self, this._then);

  final SignInInvalidEmail _self;
  final $Res Function(SignInInvalidEmail) _then;

/// Create a copy of SignInState
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? reason = null,Object? lastMethod = freezed,}) {
  return _then(SignInInvalidEmail(
reason: null == reason ? _self.reason : reason // ignore: cast_nullable_to_non_nullable
as ValidationReason,lastMethod: freezed == lastMethod ? _self.lastMethod : lastMethod // ignore: cast_nullable_to_non_nullable
as SignInMethod?,
  ));
}


}

/// @nodoc


class SignInCodeNotSent implements SignInState {
  const SignInCodeNotSent({this.lastMethod});
  

@override final  SignInMethod? lastMethod;

/// Create a copy of SignInState
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$SignInCodeNotSentCopyWith<SignInCodeNotSent> get copyWith => _$SignInCodeNotSentCopyWithImpl<SignInCodeNotSent>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is SignInCodeNotSent&&(identical(other.lastMethod, lastMethod) || other.lastMethod == lastMethod));
}


@override
int get hashCode {
    return Object.hash(runtimeType,lastMethod);
}

@override
String toString() {
    return 'SignInState.codeNotSent(lastMethod: $lastMethod)';
}


}

/// @nodoc
abstract mixin class $SignInCodeNotSentCopyWith<$Res> implements $SignInStateCopyWith<$Res> {
  factory $SignInCodeNotSentCopyWith(SignInCodeNotSent value, $Res Function(SignInCodeNotSent) _then) = _$SignInCodeNotSentCopyWithImpl;
@override @useResult
$Res call({
 SignInMethod? lastMethod
});




}
/// @nodoc
class _$SignInCodeNotSentCopyWithImpl<$Res>
    implements $SignInCodeNotSentCopyWith<$Res> {
  _$SignInCodeNotSentCopyWithImpl(this._self, this._then);

  final SignInCodeNotSent _self;
  final $Res Function(SignInCodeNotSent) _then;

/// Create a copy of SignInState
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? lastMethod = freezed,}) {
  return _then(SignInCodeNotSent(
lastMethod: freezed == lastMethod ? _self.lastMethod : lastMethod // ignore: cast_nullable_to_non_nullable
as SignInMethod?,
  ));
}


}

/// @nodoc


class SignInFailure implements SignInState {
  const SignInFailure({required this.failure, this.lastMethod});
  

 final  AppFailure failure;
@override final  SignInMethod? lastMethod;

/// Create a copy of SignInState
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$SignInFailureCopyWith<SignInFailure> get copyWith => _$SignInFailureCopyWithImpl<SignInFailure>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is SignInFailure&&(identical(other.failure, failure) || other.failure == failure)&&(identical(other.lastMethod, lastMethod) || other.lastMethod == lastMethod));
}


@override
int get hashCode {
    return Object.hash(runtimeType,failure,lastMethod);
}

@override
String toString() {
    return 'SignInState.failure(failure: $failure, lastMethod: $lastMethod)';
}


}

/// @nodoc
abstract mixin class $SignInFailureCopyWith<$Res> implements $SignInStateCopyWith<$Res> {
  factory $SignInFailureCopyWith(SignInFailure value, $Res Function(SignInFailure) _then) = _$SignInFailureCopyWithImpl;
@override @useResult
$Res call({
 AppFailure failure, SignInMethod? lastMethod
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
@override @pragma('vm:prefer-inline') $Res call({Object? failure = null,Object? lastMethod = freezed,}) {
  return _then(SignInFailure(
failure: null == failure ? _self.failure : failure // ignore: cast_nullable_to_non_nullable
as AppFailure,lastMethod: freezed == lastMethod ? _self.lastMethod : lastMethod // ignore: cast_nullable_to_non_nullable
as SignInMethod?,
  ));
}


}

/// @nodoc


class SignInCodeSent implements SignInState {
  const SignInCodeSent({required this.email, this.lastMethod});
  

 final  String email;
@override final  SignInMethod? lastMethod;

/// Create a copy of SignInState
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$SignInCodeSentCopyWith<SignInCodeSent> get copyWith => _$SignInCodeSentCopyWithImpl<SignInCodeSent>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is SignInCodeSent&&(identical(other.email, email) || other.email == email)&&(identical(other.lastMethod, lastMethod) || other.lastMethod == lastMethod));
}


@override
int get hashCode {
    return Object.hash(runtimeType,email,lastMethod);
}

@override
String toString() {
    return 'SignInState.codeSent(email: $email, lastMethod: $lastMethod)';
}


}

/// @nodoc
abstract mixin class $SignInCodeSentCopyWith<$Res> implements $SignInStateCopyWith<$Res> {
  factory $SignInCodeSentCopyWith(SignInCodeSent value, $Res Function(SignInCodeSent) _then) = _$SignInCodeSentCopyWithImpl;
@override @useResult
$Res call({
 String email, SignInMethod? lastMethod
});




}
/// @nodoc
class _$SignInCodeSentCopyWithImpl<$Res>
    implements $SignInCodeSentCopyWith<$Res> {
  _$SignInCodeSentCopyWithImpl(this._self, this._then);

  final SignInCodeSent _self;
  final $Res Function(SignInCodeSent) _then;

/// Create a copy of SignInState
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? email = null,Object? lastMethod = freezed,}) {
  return _then(SignInCodeSent(
email: null == email ? _self.email : email // ignore: cast_nullable_to_non_nullable
as String,lastMethod: freezed == lastMethod ? _self.lastMethod : lastMethod // ignore: cast_nullable_to_non_nullable
as SignInMethod?,
  ));
}


}

/// @nodoc


class SignInSuccess implements SignInState {
  const SignInSuccess({required this.needsProfile, this.lastMethod});
  

 final  bool needsProfile;
@override final  SignInMethod? lastMethod;

/// Create a copy of SignInState
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$SignInSuccessCopyWith<SignInSuccess> get copyWith => _$SignInSuccessCopyWithImpl<SignInSuccess>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is SignInSuccess&&(identical(other.needsProfile, needsProfile) || other.needsProfile == needsProfile)&&(identical(other.lastMethod, lastMethod) || other.lastMethod == lastMethod));
}


@override
int get hashCode {
    return Object.hash(runtimeType,needsProfile,lastMethod);
}

@override
String toString() {
    return 'SignInState.success(needsProfile: $needsProfile, lastMethod: $lastMethod)';
}


}

/// @nodoc
abstract mixin class $SignInSuccessCopyWith<$Res> implements $SignInStateCopyWith<$Res> {
  factory $SignInSuccessCopyWith(SignInSuccess value, $Res Function(SignInSuccess) _then) = _$SignInSuccessCopyWithImpl;
@override @useResult
$Res call({
 bool needsProfile, SignInMethod? lastMethod
});




}
/// @nodoc
class _$SignInSuccessCopyWithImpl<$Res>
    implements $SignInSuccessCopyWith<$Res> {
  _$SignInSuccessCopyWithImpl(this._self, this._then);

  final SignInSuccess _self;
  final $Res Function(SignInSuccess) _then;

/// Create a copy of SignInState
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? needsProfile = null,Object? lastMethod = freezed,}) {
  return _then(SignInSuccess(
needsProfile: null == needsProfile ? _self.needsProfile : needsProfile // ignore: cast_nullable_to_non_nullable
as bool,lastMethod: freezed == lastMethod ? _self.lastMethod : lastMethod // ignore: cast_nullable_to_non_nullable
as SignInMethod?,
  ));
}


}

/// @nodoc


class SignInAlreadySignedIn implements SignInState {
  const SignInAlreadySignedIn({this.lastMethod});
  

@override final  SignInMethod? lastMethod;

/// Create a copy of SignInState
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$SignInAlreadySignedInCopyWith<SignInAlreadySignedIn> get copyWith => _$SignInAlreadySignedInCopyWithImpl<SignInAlreadySignedIn>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is SignInAlreadySignedIn&&(identical(other.lastMethod, lastMethod) || other.lastMethod == lastMethod));
}


@override
int get hashCode {
    return Object.hash(runtimeType,lastMethod);
}

@override
String toString() {
    return 'SignInState.alreadySignedIn(lastMethod: $lastMethod)';
}


}

/// @nodoc
abstract mixin class $SignInAlreadySignedInCopyWith<$Res> implements $SignInStateCopyWith<$Res> {
  factory $SignInAlreadySignedInCopyWith(SignInAlreadySignedIn value, $Res Function(SignInAlreadySignedIn) _then) = _$SignInAlreadySignedInCopyWithImpl;
@override @useResult
$Res call({
 SignInMethod? lastMethod
});




}
/// @nodoc
class _$SignInAlreadySignedInCopyWithImpl<$Res>
    implements $SignInAlreadySignedInCopyWith<$Res> {
  _$SignInAlreadySignedInCopyWithImpl(this._self, this._then);

  final SignInAlreadySignedIn _self;
  final $Res Function(SignInAlreadySignedIn) _then;

/// Create a copy of SignInState
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? lastMethod = freezed,}) {
  return _then(SignInAlreadySignedIn(
lastMethod: freezed == lastMethod ? _self.lastMethod : lastMethod // ignore: cast_nullable_to_non_nullable
as SignInMethod?,
  ));
}


}

/// @nodoc


class SignInGuest implements SignInState {
  const SignInGuest({this.lastMethod});
  

@override final  SignInMethod? lastMethod;

/// Create a copy of SignInState
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$SignInGuestCopyWith<SignInGuest> get copyWith => _$SignInGuestCopyWithImpl<SignInGuest>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is SignInGuest&&(identical(other.lastMethod, lastMethod) || other.lastMethod == lastMethod));
}


@override
int get hashCode {
    return Object.hash(runtimeType,lastMethod);
}

@override
String toString() {
    return 'SignInState.guest(lastMethod: $lastMethod)';
}


}

/// @nodoc
abstract mixin class $SignInGuestCopyWith<$Res> implements $SignInStateCopyWith<$Res> {
  factory $SignInGuestCopyWith(SignInGuest value, $Res Function(SignInGuest) _then) = _$SignInGuestCopyWithImpl;
@override @useResult
$Res call({
 SignInMethod? lastMethod
});




}
/// @nodoc
class _$SignInGuestCopyWithImpl<$Res>
    implements $SignInGuestCopyWith<$Res> {
  _$SignInGuestCopyWithImpl(this._self, this._then);

  final SignInGuest _self;
  final $Res Function(SignInGuest) _then;

/// Create a copy of SignInState
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? lastMethod = freezed,}) {
  return _then(SignInGuest(
lastMethod: freezed == lastMethod ? _self.lastMethod : lastMethod // ignore: cast_nullable_to_non_nullable
as SignInMethod?,
  ));
}


}

// dart format on
