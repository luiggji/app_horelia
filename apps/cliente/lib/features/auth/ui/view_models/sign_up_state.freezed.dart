// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'sign_up_state.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$SignUpState {





@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is SignUpState);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
    return 'SignUpState()';
}


}

/// @nodoc
class $SignUpStateCopyWith<$Res>  {
$SignUpStateCopyWith(SignUpState _, $Res Function(SignUpState) __);
}


/// Adds pattern-matching-related methods to [SignUpState].
extension SignUpStatePatterns on SignUpState {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>({TResult Function( SignUpInitial value)?  initial,TResult Function( SignUpLoading value)?  loading,TResult Function( SignUpFailure value)?  failure,TResult Function( SignUpSuccess value)?  success,required TResult orElse(),}){
final _that = this;
switch (_that) {
case SignUpInitial() when initial != null:
return initial(_that);case SignUpLoading() when loading != null:
return loading(_that);case SignUpFailure() when failure != null:
return failure(_that);case SignUpSuccess() when success != null:
return success(_that);case _:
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

@optionalTypeArgs TResult map<TResult extends Object?>({required TResult Function( SignUpInitial value)  initial,required TResult Function( SignUpLoading value)  loading,required TResult Function( SignUpFailure value)  failure,required TResult Function( SignUpSuccess value)  success,}){
final _that = this;
switch (_that) {
case SignUpInitial():
return initial(_that);case SignUpLoading():
return loading(_that);case SignUpFailure():
return failure(_that);case SignUpSuccess():
return success(_that);}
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>({TResult? Function( SignUpInitial value)?  initial,TResult? Function( SignUpLoading value)?  loading,TResult? Function( SignUpFailure value)?  failure,TResult? Function( SignUpSuccess value)?  success,}){
final _that = this;
switch (_that) {
case SignUpInitial() when initial != null:
return initial(_that);case SignUpLoading() when loading != null:
return loading(_that);case SignUpFailure() when failure != null:
return failure(_that);case SignUpSuccess() when success != null:
return success(_that);case _:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>({TResult Function( bool nameValid,  ValidationReason? nameError,  ValidationReason? phoneError,  bool adultMissing)?  initial,TResult Function()?  loading,TResult Function( AppFailure failure)?  failure,TResult Function()?  success,required TResult orElse(),}) {final _that = this;
switch (_that) {
case SignUpInitial() when initial != null:
return initial(_that.nameValid,_that.nameError,_that.phoneError,_that.adultMissing);case SignUpLoading() when loading != null:
return loading();case SignUpFailure() when failure != null:
return failure(_that.failure);case SignUpSuccess() when success != null:
return success();case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>({required TResult Function( bool nameValid,  ValidationReason? nameError,  ValidationReason? phoneError,  bool adultMissing)  initial,required TResult Function()  loading,required TResult Function( AppFailure failure)  failure,required TResult Function()  success,}) {final _that = this;
switch (_that) {
case SignUpInitial():
return initial(_that.nameValid,_that.nameError,_that.phoneError,_that.adultMissing);case SignUpLoading():
return loading();case SignUpFailure():
return failure(_that.failure);case SignUpSuccess():
return success();}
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>({TResult? Function( bool nameValid,  ValidationReason? nameError,  ValidationReason? phoneError,  bool adultMissing)?  initial,TResult? Function()?  loading,TResult? Function( AppFailure failure)?  failure,TResult? Function()?  success,}) {final _that = this;
switch (_that) {
case SignUpInitial() when initial != null:
return initial(_that.nameValid,_that.nameError,_that.phoneError,_that.adultMissing);case SignUpLoading() when loading != null:
return loading();case SignUpFailure() when failure != null:
return failure(_that.failure);case SignUpSuccess() when success != null:
return success();case _:
  return null;

}
}

}

/// @nodoc


class SignUpInitial implements SignUpState {
  const SignUpInitial({this.nameValid = false, this.nameError, this.phoneError, this.adultMissing = false});
  

@JsonKey() final  bool nameValid;
 final  ValidationReason? nameError;
 final  ValidationReason? phoneError;
@JsonKey() final  bool adultMissing;

/// Create a copy of SignUpState
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$SignUpInitialCopyWith<SignUpInitial> get copyWith => _$SignUpInitialCopyWithImpl<SignUpInitial>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is SignUpInitial&&(identical(other.nameValid, nameValid) || other.nameValid == nameValid)&&(identical(other.nameError, nameError) || other.nameError == nameError)&&(identical(other.phoneError, phoneError) || other.phoneError == phoneError)&&(identical(other.adultMissing, adultMissing) || other.adultMissing == adultMissing));
}


@override
int get hashCode {
    return Object.hash(runtimeType,nameValid,nameError,phoneError,adultMissing);
}

@override
String toString() {
    return 'SignUpState.initial(nameValid: $nameValid, nameError: $nameError, phoneError: $phoneError, adultMissing: $adultMissing)';
}


}

/// @nodoc
abstract mixin class $SignUpInitialCopyWith<$Res> implements $SignUpStateCopyWith<$Res> {
  factory $SignUpInitialCopyWith(SignUpInitial value, $Res Function(SignUpInitial) _then) = _$SignUpInitialCopyWithImpl;
@useResult
$Res call({
 bool nameValid, ValidationReason? nameError, ValidationReason? phoneError, bool adultMissing
});




}
/// @nodoc
class _$SignUpInitialCopyWithImpl<$Res>
    implements $SignUpInitialCopyWith<$Res> {
  _$SignUpInitialCopyWithImpl(this._self, this._then);

  final SignUpInitial _self;
  final $Res Function(SignUpInitial) _then;

/// Create a copy of SignUpState
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? nameValid = null,Object? nameError = freezed,Object? phoneError = freezed,Object? adultMissing = null,}) {
  return _then(SignUpInitial(
nameValid: null == nameValid ? _self.nameValid : nameValid // ignore: cast_nullable_to_non_nullable
as bool,nameError: freezed == nameError ? _self.nameError : nameError // ignore: cast_nullable_to_non_nullable
as ValidationReason?,phoneError: freezed == phoneError ? _self.phoneError : phoneError // ignore: cast_nullable_to_non_nullable
as ValidationReason?,adultMissing: null == adultMissing ? _self.adultMissing : adultMissing // ignore: cast_nullable_to_non_nullable
as bool,
  ));
}


}

/// @nodoc


class SignUpLoading implements SignUpState {
  const SignUpLoading();
  






@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is SignUpLoading);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
    return 'SignUpState.loading()';
}


}




/// @nodoc


class SignUpFailure implements SignUpState {
  const SignUpFailure(this.failure);
  

 final  AppFailure failure;

/// Create a copy of SignUpState
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$SignUpFailureCopyWith<SignUpFailure> get copyWith => _$SignUpFailureCopyWithImpl<SignUpFailure>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is SignUpFailure&&(identical(other.failure, failure) || other.failure == failure));
}


@override
int get hashCode {
    return Object.hash(runtimeType,failure);
}

@override
String toString() {
    return 'SignUpState.failure(failure: $failure)';
}


}

/// @nodoc
abstract mixin class $SignUpFailureCopyWith<$Res> implements $SignUpStateCopyWith<$Res> {
  factory $SignUpFailureCopyWith(SignUpFailure value, $Res Function(SignUpFailure) _then) = _$SignUpFailureCopyWithImpl;
@useResult
$Res call({
 AppFailure failure
});




}
/// @nodoc
class _$SignUpFailureCopyWithImpl<$Res>
    implements $SignUpFailureCopyWith<$Res> {
  _$SignUpFailureCopyWithImpl(this._self, this._then);

  final SignUpFailure _self;
  final $Res Function(SignUpFailure) _then;

/// Create a copy of SignUpState
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? failure = null,}) {
  return _then(SignUpFailure(
null == failure ? _self.failure : failure // ignore: cast_nullable_to_non_nullable
as AppFailure,
  ));
}


}

/// @nodoc


class SignUpSuccess implements SignUpState {
  const SignUpSuccess();
  






@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is SignUpSuccess);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
    return 'SignUpState.success()';
}


}




// dart format on
