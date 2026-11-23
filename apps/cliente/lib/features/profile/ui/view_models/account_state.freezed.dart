// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'account_state.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$AccountState {





@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is AccountState);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
    return 'AccountState()';
}


}

/// @nodoc
class $AccountStateCopyWith<$Res>  {
$AccountStateCopyWith(AccountState _, $Res Function(AccountState) __);
}


/// Adds pattern-matching-related methods to [AccountState].
extension AccountStatePatterns on AccountState {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>({TResult Function( AccountInitial value)?  initial,TResult Function( AccountLoading value)?  loading,TResult Function( AccountForm value)?  form,TResult Function( AccountFailure value)?  failure,TResult Function( AccountSaved value)?  saved,required TResult orElse(),}){
final _that = this;
switch (_that) {
case AccountInitial() when initial != null:
return initial(_that);case AccountLoading() when loading != null:
return loading(_that);case AccountForm() when form != null:
return form(_that);case AccountFailure() when failure != null:
return failure(_that);case AccountSaved() when saved != null:
return saved(_that);case _:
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

@optionalTypeArgs TResult map<TResult extends Object?>({required TResult Function( AccountInitial value)  initial,required TResult Function( AccountLoading value)  loading,required TResult Function( AccountForm value)  form,required TResult Function( AccountFailure value)  failure,required TResult Function( AccountSaved value)  saved,}){
final _that = this;
switch (_that) {
case AccountInitial():
return initial(_that);case AccountLoading():
return loading(_that);case AccountForm():
return form(_that);case AccountFailure():
return failure(_that);case AccountSaved():
return saved(_that);}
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>({TResult? Function( AccountInitial value)?  initial,TResult? Function( AccountLoading value)?  loading,TResult? Function( AccountForm value)?  form,TResult? Function( AccountFailure value)?  failure,TResult? Function( AccountSaved value)?  saved,}){
final _that = this;
switch (_that) {
case AccountInitial() when initial != null:
return initial(_that);case AccountLoading() when loading != null:
return loading(_that);case AccountForm() when form != null:
return form(_that);case AccountFailure() when failure != null:
return failure(_that);case AccountSaved() when saved != null:
return saved(_that);case _:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>({TResult Function()?  initial,TResult Function()?  loading,TResult Function( Account account,  ValidationReason? nameError,  ValidationReason? phoneError,  bool saving,  AppFailure? saveFailure)?  form,TResult Function( AppFailure failure)?  failure,TResult Function( Account account)?  saved,required TResult orElse(),}) {final _that = this;
switch (_that) {
case AccountInitial() when initial != null:
return initial();case AccountLoading() when loading != null:
return loading();case AccountForm() when form != null:
return form(_that.account,_that.nameError,_that.phoneError,_that.saving,_that.saveFailure);case AccountFailure() when failure != null:
return failure(_that.failure);case AccountSaved() when saved != null:
return saved(_that.account);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>({required TResult Function()  initial,required TResult Function()  loading,required TResult Function( Account account,  ValidationReason? nameError,  ValidationReason? phoneError,  bool saving,  AppFailure? saveFailure)  form,required TResult Function( AppFailure failure)  failure,required TResult Function( Account account)  saved,}) {final _that = this;
switch (_that) {
case AccountInitial():
return initial();case AccountLoading():
return loading();case AccountForm():
return form(_that.account,_that.nameError,_that.phoneError,_that.saving,_that.saveFailure);case AccountFailure():
return failure(_that.failure);case AccountSaved():
return saved(_that.account);}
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>({TResult? Function()?  initial,TResult? Function()?  loading,TResult? Function( Account account,  ValidationReason? nameError,  ValidationReason? phoneError,  bool saving,  AppFailure? saveFailure)?  form,TResult? Function( AppFailure failure)?  failure,TResult? Function( Account account)?  saved,}) {final _that = this;
switch (_that) {
case AccountInitial() when initial != null:
return initial();case AccountLoading() when loading != null:
return loading();case AccountForm() when form != null:
return form(_that.account,_that.nameError,_that.phoneError,_that.saving,_that.saveFailure);case AccountFailure() when failure != null:
return failure(_that.failure);case AccountSaved() when saved != null:
return saved(_that.account);case _:
  return null;

}
}

}

/// @nodoc


class AccountInitial implements AccountState {
  const AccountInitial();
  






@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is AccountInitial);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
    return 'AccountState.initial()';
}


}




/// @nodoc


class AccountLoading implements AccountState {
  const AccountLoading();
  






@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is AccountLoading);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
    return 'AccountState.loading()';
}


}




/// @nodoc


class AccountForm implements AccountState {
  const AccountForm(this.account, {this.nameError, this.phoneError, this.saving = false, this.saveFailure});
  

 final  Account account;
 final  ValidationReason? nameError;
 final  ValidationReason? phoneError;
@JsonKey() final  bool saving;
 final  AppFailure? saveFailure;

/// Create a copy of AccountState
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$AccountFormCopyWith<AccountForm> get copyWith => _$AccountFormCopyWithImpl<AccountForm>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is AccountForm&&(identical(other.account, account) || other.account == account)&&(identical(other.nameError, nameError) || other.nameError == nameError)&&(identical(other.phoneError, phoneError) || other.phoneError == phoneError)&&(identical(other.saving, saving) || other.saving == saving)&&(identical(other.saveFailure, saveFailure) || other.saveFailure == saveFailure));
}


@override
int get hashCode {
    return Object.hash(runtimeType,account,nameError,phoneError,saving,saveFailure);
}

@override
String toString() {
    return 'AccountState.form(account: $account, nameError: $nameError, phoneError: $phoneError, saving: $saving, saveFailure: $saveFailure)';
}


}

/// @nodoc
abstract mixin class $AccountFormCopyWith<$Res> implements $AccountStateCopyWith<$Res> {
  factory $AccountFormCopyWith(AccountForm value, $Res Function(AccountForm) _then) = _$AccountFormCopyWithImpl;
@useResult
$Res call({
 Account account, ValidationReason? nameError, ValidationReason? phoneError, bool saving, AppFailure? saveFailure
});


$AccountCopyWith<$Res> get account;

}
/// @nodoc
class _$AccountFormCopyWithImpl<$Res>
    implements $AccountFormCopyWith<$Res> {
  _$AccountFormCopyWithImpl(this._self, this._then);

  final AccountForm _self;
  final $Res Function(AccountForm) _then;

/// Create a copy of AccountState
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? account = null,Object? nameError = freezed,Object? phoneError = freezed,Object? saving = null,Object? saveFailure = freezed,}) {
  return _then(AccountForm(
null == account ? _self.account : account // ignore: cast_nullable_to_non_nullable
as Account,nameError: freezed == nameError ? _self.nameError : nameError // ignore: cast_nullable_to_non_nullable
as ValidationReason?,phoneError: freezed == phoneError ? _self.phoneError : phoneError // ignore: cast_nullable_to_non_nullable
as ValidationReason?,saving: null == saving ? _self.saving : saving // ignore: cast_nullable_to_non_nullable
as bool,saveFailure: freezed == saveFailure ? _self.saveFailure : saveFailure // ignore: cast_nullable_to_non_nullable
as AppFailure?,
  ));
}

/// Create a copy of AccountState
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$AccountCopyWith<$Res> get account {
  
  return $AccountCopyWith<$Res>(_self.account, (value) {
    return _then(_self.copyWith(account: value));
  });
}
}

/// @nodoc


class AccountFailure implements AccountState {
  const AccountFailure(this.failure);
  

 final  AppFailure failure;

/// Create a copy of AccountState
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$AccountFailureCopyWith<AccountFailure> get copyWith => _$AccountFailureCopyWithImpl<AccountFailure>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is AccountFailure&&(identical(other.failure, failure) || other.failure == failure));
}


@override
int get hashCode {
    return Object.hash(runtimeType,failure);
}

@override
String toString() {
    return 'AccountState.failure(failure: $failure)';
}


}

/// @nodoc
abstract mixin class $AccountFailureCopyWith<$Res> implements $AccountStateCopyWith<$Res> {
  factory $AccountFailureCopyWith(AccountFailure value, $Res Function(AccountFailure) _then) = _$AccountFailureCopyWithImpl;
@useResult
$Res call({
 AppFailure failure
});




}
/// @nodoc
class _$AccountFailureCopyWithImpl<$Res>
    implements $AccountFailureCopyWith<$Res> {
  _$AccountFailureCopyWithImpl(this._self, this._then);

  final AccountFailure _self;
  final $Res Function(AccountFailure) _then;

/// Create a copy of AccountState
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? failure = null,}) {
  return _then(AccountFailure(
null == failure ? _self.failure : failure // ignore: cast_nullable_to_non_nullable
as AppFailure,
  ));
}


}

/// @nodoc


class AccountSaved implements AccountState {
  const AccountSaved(this.account);
  

 final  Account account;

/// Create a copy of AccountState
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$AccountSavedCopyWith<AccountSaved> get copyWith => _$AccountSavedCopyWithImpl<AccountSaved>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is AccountSaved&&(identical(other.account, account) || other.account == account));
}


@override
int get hashCode {
    return Object.hash(runtimeType,account);
}

@override
String toString() {
    return 'AccountState.saved(account: $account)';
}


}

/// @nodoc
abstract mixin class $AccountSavedCopyWith<$Res> implements $AccountStateCopyWith<$Res> {
  factory $AccountSavedCopyWith(AccountSaved value, $Res Function(AccountSaved) _then) = _$AccountSavedCopyWithImpl;
@useResult
$Res call({
 Account account
});


$AccountCopyWith<$Res> get account;

}
/// @nodoc
class _$AccountSavedCopyWithImpl<$Res>
    implements $AccountSavedCopyWith<$Res> {
  _$AccountSavedCopyWithImpl(this._self, this._then);

  final AccountSaved _self;
  final $Res Function(AccountSaved) _then;

/// Create a copy of AccountState
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? account = null,}) {
  return _then(AccountSaved(
null == account ? _self.account : account // ignore: cast_nullable_to_non_nullable
as Account,
  ));
}

/// Create a copy of AccountState
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$AccountCopyWith<$Res> get account {
  
  return $AccountCopyWith<$Res>(_self.account, (value) {
    return _then(_self.copyWith(account: value));
  });
}
}

// dart format on
