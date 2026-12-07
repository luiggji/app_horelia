// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'account_security_state.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$AccountSecurityState {





@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is AccountSecurityState);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
    return 'AccountSecurityState()';
}


}

/// @nodoc
class $AccountSecurityStateCopyWith<$Res>  {
$AccountSecurityStateCopyWith(AccountSecurityState _, $Res Function(AccountSecurityState) __);
}


/// Adds pattern-matching-related methods to [AccountSecurityState].
extension AccountSecurityStatePatterns on AccountSecurityState {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>({TResult Function( AccountSecurityLoading value)?  loading,TResult Function( AccountSecurityReady value)?  ready,TResult Function( AccountSecurityFailure value)?  failure,required TResult orElse(),}){
final _that = this;
switch (_that) {
case AccountSecurityLoading() when loading != null:
return loading(_that);case AccountSecurityReady() when ready != null:
return ready(_that);case AccountSecurityFailure() when failure != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>({required TResult Function( AccountSecurityLoading value)  loading,required TResult Function( AccountSecurityReady value)  ready,required TResult Function( AccountSecurityFailure value)  failure,}){
final _that = this;
switch (_that) {
case AccountSecurityLoading():
return loading(_that);case AccountSecurityReady():
return ready(_that);case AccountSecurityFailure():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>({TResult? Function( AccountSecurityLoading value)?  loading,TResult? Function( AccountSecurityReady value)?  ready,TResult? Function( AccountSecurityFailure value)?  failure,}){
final _that = this;
switch (_that) {
case AccountSecurityLoading() when loading != null:
return loading(_that);case AccountSecurityReady() when ready != null:
return ready(_that);case AccountSecurityFailure() when failure != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>({TResult Function()?  loading,TResult Function( SecondStepStatus status,  bool sharedDevice,  AccountSecurityAction action,  RecoveryCodes? codes,  AppFailure? failure,  bool signedOutHereOnly)?  ready,TResult Function( AppFailure failure)?  failure,required TResult orElse(),}) {final _that = this;
switch (_that) {
case AccountSecurityLoading() when loading != null:
return loading();case AccountSecurityReady() when ready != null:
return ready(_that.status,_that.sharedDevice,_that.action,_that.codes,_that.failure,_that.signedOutHereOnly);case AccountSecurityFailure() when failure != null:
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

@optionalTypeArgs TResult when<TResult extends Object?>({required TResult Function()  loading,required TResult Function( SecondStepStatus status,  bool sharedDevice,  AccountSecurityAction action,  RecoveryCodes? codes,  AppFailure? failure,  bool signedOutHereOnly)  ready,required TResult Function( AppFailure failure)  failure,}) {final _that = this;
switch (_that) {
case AccountSecurityLoading():
return loading();case AccountSecurityReady():
return ready(_that.status,_that.sharedDevice,_that.action,_that.codes,_that.failure,_that.signedOutHereOnly);case AccountSecurityFailure():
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>({TResult? Function()?  loading,TResult? Function( SecondStepStatus status,  bool sharedDevice,  AccountSecurityAction action,  RecoveryCodes? codes,  AppFailure? failure,  bool signedOutHereOnly)?  ready,TResult? Function( AppFailure failure)?  failure,}) {final _that = this;
switch (_that) {
case AccountSecurityLoading() when loading != null:
return loading();case AccountSecurityReady() when ready != null:
return ready(_that.status,_that.sharedDevice,_that.action,_that.codes,_that.failure,_that.signedOutHereOnly);case AccountSecurityFailure() when failure != null:
return failure(_that.failure);case _:
  return null;

}
}

}

/// @nodoc


class AccountSecurityLoading implements AccountSecurityState {
  const AccountSecurityLoading();
  






@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is AccountSecurityLoading);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
    return 'AccountSecurityState.loading()';
}


}




/// @nodoc


class AccountSecurityReady implements AccountSecurityState {
  const AccountSecurityReady({required this.status, required this.sharedDevice, this.action = AccountSecurityAction.none, this.codes, this.failure, this.signedOutHereOnly = false});
  

 final  SecondStepStatus status;
 final  bool sharedDevice;
@JsonKey() final  AccountSecurityAction action;
 final  RecoveryCodes? codes;
 final  AppFailure? failure;
@JsonKey() final  bool signedOutHereOnly;

/// Create a copy of AccountSecurityState
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$AccountSecurityReadyCopyWith<AccountSecurityReady> get copyWith => _$AccountSecurityReadyCopyWithImpl<AccountSecurityReady>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is AccountSecurityReady&&(identical(other.status, status) || other.status == status)&&(identical(other.sharedDevice, sharedDevice) || other.sharedDevice == sharedDevice)&&(identical(other.action, action) || other.action == action)&&(identical(other.codes, codes) || other.codes == codes)&&(identical(other.failure, failure) || other.failure == failure)&&(identical(other.signedOutHereOnly, signedOutHereOnly) || other.signedOutHereOnly == signedOutHereOnly));
}


@override
int get hashCode {
    return Object.hash(runtimeType,status,sharedDevice,action,codes,failure,signedOutHereOnly);
}

@override
String toString() {
    return 'AccountSecurityState.ready(status: $status, sharedDevice: $sharedDevice, action: $action, codes: $codes, failure: $failure, signedOutHereOnly: $signedOutHereOnly)';
}


}

/// @nodoc
abstract mixin class $AccountSecurityReadyCopyWith<$Res> implements $AccountSecurityStateCopyWith<$Res> {
  factory $AccountSecurityReadyCopyWith(AccountSecurityReady value, $Res Function(AccountSecurityReady) _then) = _$AccountSecurityReadyCopyWithImpl;
@useResult
$Res call({
 SecondStepStatus status, bool sharedDevice, AccountSecurityAction action, RecoveryCodes? codes, AppFailure? failure, bool signedOutHereOnly
});




}
/// @nodoc
class _$AccountSecurityReadyCopyWithImpl<$Res>
    implements $AccountSecurityReadyCopyWith<$Res> {
  _$AccountSecurityReadyCopyWithImpl(this._self, this._then);

  final AccountSecurityReady _self;
  final $Res Function(AccountSecurityReady) _then;

/// Create a copy of AccountSecurityState
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? status = null,Object? sharedDevice = null,Object? action = null,Object? codes = freezed,Object? failure = freezed,Object? signedOutHereOnly = null,}) {
  return _then(AccountSecurityReady(
status: null == status ? _self.status : status // ignore: cast_nullable_to_non_nullable
as SecondStepStatus,sharedDevice: null == sharedDevice ? _self.sharedDevice : sharedDevice // ignore: cast_nullable_to_non_nullable
as bool,action: null == action ? _self.action : action // ignore: cast_nullable_to_non_nullable
as AccountSecurityAction,codes: freezed == codes ? _self.codes : codes // ignore: cast_nullable_to_non_nullable
as RecoveryCodes?,failure: freezed == failure ? _self.failure : failure // ignore: cast_nullable_to_non_nullable
as AppFailure?,signedOutHereOnly: null == signedOutHereOnly ? _self.signedOutHereOnly : signedOutHereOnly // ignore: cast_nullable_to_non_nullable
as bool,
  ));
}


}

/// @nodoc


class AccountSecurityFailure implements AccountSecurityState {
  const AccountSecurityFailure(this.failure);
  

 final  AppFailure failure;

/// Create a copy of AccountSecurityState
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$AccountSecurityFailureCopyWith<AccountSecurityFailure> get copyWith => _$AccountSecurityFailureCopyWithImpl<AccountSecurityFailure>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is AccountSecurityFailure&&(identical(other.failure, failure) || other.failure == failure));
}


@override
int get hashCode {
    return Object.hash(runtimeType,failure);
}

@override
String toString() {
    return 'AccountSecurityState.failure(failure: $failure)';
}


}

/// @nodoc
abstract mixin class $AccountSecurityFailureCopyWith<$Res> implements $AccountSecurityStateCopyWith<$Res> {
  factory $AccountSecurityFailureCopyWith(AccountSecurityFailure value, $Res Function(AccountSecurityFailure) _then) = _$AccountSecurityFailureCopyWithImpl;
@useResult
$Res call({
 AppFailure failure
});




}
/// @nodoc
class _$AccountSecurityFailureCopyWithImpl<$Res>
    implements $AccountSecurityFailureCopyWith<$Res> {
  _$AccountSecurityFailureCopyWithImpl(this._self, this._then);

  final AccountSecurityFailure _self;
  final $Res Function(AccountSecurityFailure) _then;

/// Create a copy of AccountSecurityState
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? failure = null,}) {
  return _then(AccountSecurityFailure(
null == failure ? _self.failure : failure // ignore: cast_nullable_to_non_nullable
as AppFailure,
  ));
}


}

// dart format on
