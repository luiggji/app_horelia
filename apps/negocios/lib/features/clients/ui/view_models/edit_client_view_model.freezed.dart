// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'edit_client_view_model.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$EditClientState {

 String get name; String get phone; bool get foreign; ValidationReason? get nameError; ValidationReason? get phoneError;/// The phone is in another record of the salon: whose.
 String? get phoneInUseBy; bool get saving; AppFailure? get failure;/// Corrected.
 ClientContact? get done;
/// Create a copy of EditClientState
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$EditClientStateCopyWith<EditClientState> get copyWith => _$EditClientStateCopyWithImpl<EditClientState>(this as EditClientState, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as EditClientState;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is EditClientState&&(identical(other.name, _this.name) || other.name == _this.name)&&(identical(other.phone, _this.phone) || other.phone == _this.phone)&&(identical(other.foreign, _this.foreign) || other.foreign == _this.foreign)&&(identical(other.nameError, _this.nameError) || other.nameError == _this.nameError)&&(identical(other.phoneError, _this.phoneError) || other.phoneError == _this.phoneError)&&(identical(other.phoneInUseBy, _this.phoneInUseBy) || other.phoneInUseBy == _this.phoneInUseBy)&&(identical(other.saving, _this.saving) || other.saving == _this.saving)&&(identical(other.failure, _this.failure) || other.failure == _this.failure)&&(identical(other.done, _this.done) || other.done == _this.done));
}


@override
int get hashCode {
  final _this = this as EditClientState;
  return Object.hash(runtimeType,_this.name,_this.phone,_this.foreign,_this.nameError,_this.phoneError,_this.phoneInUseBy,_this.saving,_this.failure,_this.done);
}

@override
String toString() {
  final _this = this as EditClientState;
  return 'EditClientState(name: ${_this.name}, phone: ${_this.phone}, foreign: ${_this.foreign}, nameError: ${_this.nameError}, phoneError: ${_this.phoneError}, phoneInUseBy: ${_this.phoneInUseBy}, saving: ${_this.saving}, failure: ${_this.failure}, done: ${_this.done})';
}


}

/// @nodoc
abstract mixin class $EditClientStateCopyWith<$Res>  {
  factory $EditClientStateCopyWith(EditClientState value, $Res Function(EditClientState) _then) = _$EditClientStateCopyWithImpl;
@useResult
$Res call({
 String name, String phone, bool foreign, ValidationReason? nameError, ValidationReason? phoneError, String? phoneInUseBy, bool saving, AppFailure? failure, ClientContact? done
});




}
/// @nodoc
class _$EditClientStateCopyWithImpl<$Res>
    implements $EditClientStateCopyWith<$Res> {
  _$EditClientStateCopyWithImpl(this._self, this._then);

  final EditClientState _self;
  final $Res Function(EditClientState) _then;

/// Create a copy of EditClientState
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? name = null,Object? phone = null,Object? foreign = null,Object? nameError = freezed,Object? phoneError = freezed,Object? phoneInUseBy = freezed,Object? saving = null,Object? failure = freezed,Object? done = freezed,}) {
  return _then(EditClientState(
name: null == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String,phone: null == phone ? _self.phone : phone // ignore: cast_nullable_to_non_nullable
as String,foreign: null == foreign ? _self.foreign : foreign // ignore: cast_nullable_to_non_nullable
as bool,nameError: freezed == nameError ? _self.nameError : nameError // ignore: cast_nullable_to_non_nullable
as ValidationReason?,phoneError: freezed == phoneError ? _self.phoneError : phoneError // ignore: cast_nullable_to_non_nullable
as ValidationReason?,phoneInUseBy: freezed == phoneInUseBy ? _self.phoneInUseBy : phoneInUseBy // ignore: cast_nullable_to_non_nullable
as String?,saving: null == saving ? _self.saving : saving // ignore: cast_nullable_to_non_nullable
as bool,failure: freezed == failure ? _self.failure : failure // ignore: cast_nullable_to_non_nullable
as AppFailure?,done: freezed == done ? _self.done : done // ignore: cast_nullable_to_non_nullable
as ClientContact?,
  ));
}

}


/// Adds pattern-matching-related methods to [EditClientState].
extension EditClientStatePatterns on EditClientState {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _EditClientState value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _EditClientState() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _EditClientState value)  $default,){
final _that = this;
switch (_that) {
case _EditClientState():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _EditClientState value)?  $default,){
final _that = this;
switch (_that) {
case _EditClientState() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String name,  String phone,  bool foreign,  ValidationReason? nameError,  ValidationReason? phoneError,  String? phoneInUseBy,  bool saving,  AppFailure? failure,  ClientContact? done)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _EditClientState() when $default != null:
return $default(_that.name,_that.phone,_that.foreign,_that.nameError,_that.phoneError,_that.phoneInUseBy,_that.saving,_that.failure,_that.done);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String name,  String phone,  bool foreign,  ValidationReason? nameError,  ValidationReason? phoneError,  String? phoneInUseBy,  bool saving,  AppFailure? failure,  ClientContact? done)  $default,) {final _that = this;
switch (_that) {
case _EditClientState():
return $default(_that.name,_that.phone,_that.foreign,_that.nameError,_that.phoneError,_that.phoneInUseBy,_that.saving,_that.failure,_that.done);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String name,  String phone,  bool foreign,  ValidationReason? nameError,  ValidationReason? phoneError,  String? phoneInUseBy,  bool saving,  AppFailure? failure,  ClientContact? done)?  $default,) {final _that = this;
switch (_that) {
case _EditClientState() when $default != null:
return $default(_that.name,_that.phone,_that.foreign,_that.nameError,_that.phoneError,_that.phoneInUseBy,_that.saving,_that.failure,_that.done);case _:
  return null;

}
}

}

/// @nodoc


class _EditClientState implements EditClientState {
  const _EditClientState({this.name = '', this.phone = '', this.foreign = false, this.nameError, this.phoneError, this.phoneInUseBy, this.saving = false, this.failure, this.done});
  

@override@JsonKey() final  String name;
@override@JsonKey() final  String phone;
@override@JsonKey() final  bool foreign;
@override final  ValidationReason? nameError;
@override final  ValidationReason? phoneError;
/// The phone is in another record of the salon: whose.
@override final  String? phoneInUseBy;
@override@JsonKey() final  bool saving;
@override final  AppFailure? failure;
/// Corrected.
@override final  ClientContact? done;

/// Create a copy of EditClientState
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$EditClientStateCopyWith<_EditClientState> get copyWith => __$EditClientStateCopyWithImpl<_EditClientState>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _EditClientState&&(identical(other.name, name) || other.name == name)&&(identical(other.phone, phone) || other.phone == phone)&&(identical(other.foreign, foreign) || other.foreign == foreign)&&(identical(other.nameError, nameError) || other.nameError == nameError)&&(identical(other.phoneError, phoneError) || other.phoneError == phoneError)&&(identical(other.phoneInUseBy, phoneInUseBy) || other.phoneInUseBy == phoneInUseBy)&&(identical(other.saving, saving) || other.saving == saving)&&(identical(other.failure, failure) || other.failure == failure)&&(identical(other.done, done) || other.done == done));
}


@override
int get hashCode {
    return Object.hash(runtimeType,name,phone,foreign,nameError,phoneError,phoneInUseBy,saving,failure,done);
}

@override
String toString() {
    return 'EditClientState(name: $name, phone: $phone, foreign: $foreign, nameError: $nameError, phoneError: $phoneError, phoneInUseBy: $phoneInUseBy, saving: $saving, failure: $failure, done: $done)';
}


}

/// @nodoc
abstract mixin class _$EditClientStateCopyWith<$Res> implements $EditClientStateCopyWith<$Res> {
  factory _$EditClientStateCopyWith(_EditClientState value, $Res Function(_EditClientState) _then) = __$EditClientStateCopyWithImpl;
@override @useResult
$Res call({
 String name, String phone, bool foreign, ValidationReason? nameError, ValidationReason? phoneError, String? phoneInUseBy, bool saving, AppFailure? failure, ClientContact? done
});




}
/// @nodoc
class __$EditClientStateCopyWithImpl<$Res>
    implements _$EditClientStateCopyWith<$Res> {
  __$EditClientStateCopyWithImpl(this._self, this._then);

  final _EditClientState _self;
  final $Res Function(_EditClientState) _then;

/// Create a copy of EditClientState
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? name = null,Object? phone = null,Object? foreign = null,Object? nameError = freezed,Object? phoneError = freezed,Object? phoneInUseBy = freezed,Object? saving = null,Object? failure = freezed,Object? done = freezed,}) {
  return _then(_EditClientState(
name: null == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String,phone: null == phone ? _self.phone : phone // ignore: cast_nullable_to_non_nullable
as String,foreign: null == foreign ? _self.foreign : foreign // ignore: cast_nullable_to_non_nullable
as bool,nameError: freezed == nameError ? _self.nameError : nameError // ignore: cast_nullable_to_non_nullable
as ValidationReason?,phoneError: freezed == phoneError ? _self.phoneError : phoneError // ignore: cast_nullable_to_non_nullable
as ValidationReason?,phoneInUseBy: freezed == phoneInUseBy ? _self.phoneInUseBy : phoneInUseBy // ignore: cast_nullable_to_non_nullable
as String?,saving: null == saving ? _self.saving : saving // ignore: cast_nullable_to_non_nullable
as bool,failure: freezed == failure ? _self.failure : failure // ignore: cast_nullable_to_non_nullable
as AppFailure?,done: freezed == done ? _self.done : done // ignore: cast_nullable_to_non_nullable
as ClientContact?,
  ));
}


}

// dart format on
