// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'client_picker_view_model.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$ClientPickerState {

 String get query; ClientSearchStatus get status; List<SalonClient> get results; AppFailure? get failure;/// "Cliente nova" is open.
 bool get creating; String get name; String get phone;/// "Outro país": the phone with its country code.
 bool get foreign; ValidationReason? get nameError; ValidationReason? get phoneError; bool get submitting;/// The phone is already in a record of the salon ("Já existe uma ficha
/// com este celular").
 ClientChoice? get existing; AppFailure? get createFailure;/// The record chosen or made, for the booking to take (once).
 ClientChoice? get chosen;
/// Create a copy of ClientPickerState
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$ClientPickerStateCopyWith<ClientPickerState> get copyWith => _$ClientPickerStateCopyWithImpl<ClientPickerState>(this as ClientPickerState, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as ClientPickerState;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is ClientPickerState&&(identical(other.query, _this.query) || other.query == _this.query)&&(identical(other.status, _this.status) || other.status == _this.status)&&const DeepCollectionEquality().equals(other.results, _this.results)&&(identical(other.failure, _this.failure) || other.failure == _this.failure)&&(identical(other.creating, _this.creating) || other.creating == _this.creating)&&(identical(other.name, _this.name) || other.name == _this.name)&&(identical(other.phone, _this.phone) || other.phone == _this.phone)&&(identical(other.foreign, _this.foreign) || other.foreign == _this.foreign)&&(identical(other.nameError, _this.nameError) || other.nameError == _this.nameError)&&(identical(other.phoneError, _this.phoneError) || other.phoneError == _this.phoneError)&&(identical(other.submitting, _this.submitting) || other.submitting == _this.submitting)&&(identical(other.existing, _this.existing) || other.existing == _this.existing)&&(identical(other.createFailure, _this.createFailure) || other.createFailure == _this.createFailure)&&(identical(other.chosen, _this.chosen) || other.chosen == _this.chosen));
}


@override
int get hashCode {
  final _this = this as ClientPickerState;
  return Object.hash(runtimeType,_this.query,_this.status,const DeepCollectionEquality().hash(_this.results),_this.failure,_this.creating,_this.name,_this.phone,_this.foreign,_this.nameError,_this.phoneError,_this.submitting,_this.existing,_this.createFailure,_this.chosen);
}

@override
String toString() {
  final _this = this as ClientPickerState;
  return 'ClientPickerState(query: ${_this.query}, status: ${_this.status}, results: ${_this.results}, failure: ${_this.failure}, creating: ${_this.creating}, name: ${_this.name}, phone: ${_this.phone}, foreign: ${_this.foreign}, nameError: ${_this.nameError}, phoneError: ${_this.phoneError}, submitting: ${_this.submitting}, existing: ${_this.existing}, createFailure: ${_this.createFailure}, chosen: ${_this.chosen})';
}


}

/// @nodoc
abstract mixin class $ClientPickerStateCopyWith<$Res>  {
  factory $ClientPickerStateCopyWith(ClientPickerState value, $Res Function(ClientPickerState) _then) = _$ClientPickerStateCopyWithImpl;
@useResult
$Res call({
 String query, ClientSearchStatus status, List<SalonClient> results, AppFailure? failure, bool creating, String name, String phone, bool foreign, ValidationReason? nameError, ValidationReason? phoneError, bool submitting, ClientChoice? existing, AppFailure? createFailure, ClientChoice? chosen
});




}
/// @nodoc
class _$ClientPickerStateCopyWithImpl<$Res>
    implements $ClientPickerStateCopyWith<$Res> {
  _$ClientPickerStateCopyWithImpl(this._self, this._then);

  final ClientPickerState _self;
  final $Res Function(ClientPickerState) _then;

/// Create a copy of ClientPickerState
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? query = null,Object? status = null,Object? results = null,Object? failure = freezed,Object? creating = null,Object? name = null,Object? phone = null,Object? foreign = null,Object? nameError = freezed,Object? phoneError = freezed,Object? submitting = null,Object? existing = freezed,Object? createFailure = freezed,Object? chosen = freezed,}) {
  return _then(ClientPickerState(
query: null == query ? _self.query : query // ignore: cast_nullable_to_non_nullable
as String,status: null == status ? _self.status : status // ignore: cast_nullable_to_non_nullable
as ClientSearchStatus,results: null == results ? _self.results : results // ignore: cast_nullable_to_non_nullable
as List<SalonClient>,failure: freezed == failure ? _self.failure : failure // ignore: cast_nullable_to_non_nullable
as AppFailure?,creating: null == creating ? _self.creating : creating // ignore: cast_nullable_to_non_nullable
as bool,name: null == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String,phone: null == phone ? _self.phone : phone // ignore: cast_nullable_to_non_nullable
as String,foreign: null == foreign ? _self.foreign : foreign // ignore: cast_nullable_to_non_nullable
as bool,nameError: freezed == nameError ? _self.nameError : nameError // ignore: cast_nullable_to_non_nullable
as ValidationReason?,phoneError: freezed == phoneError ? _self.phoneError : phoneError // ignore: cast_nullable_to_non_nullable
as ValidationReason?,submitting: null == submitting ? _self.submitting : submitting // ignore: cast_nullable_to_non_nullable
as bool,existing: freezed == existing ? _self.existing : existing // ignore: cast_nullable_to_non_nullable
as ClientChoice?,createFailure: freezed == createFailure ? _self.createFailure : createFailure // ignore: cast_nullable_to_non_nullable
as AppFailure?,chosen: freezed == chosen ? _self.chosen : chosen // ignore: cast_nullable_to_non_nullable
as ClientChoice?,
  ));
}

}


/// Adds pattern-matching-related methods to [ClientPickerState].
extension ClientPickerStatePatterns on ClientPickerState {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _ClientPickerState value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _ClientPickerState() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _ClientPickerState value)  $default,){
final _that = this;
switch (_that) {
case _ClientPickerState():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _ClientPickerState value)?  $default,){
final _that = this;
switch (_that) {
case _ClientPickerState() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String query,  ClientSearchStatus status,  List<SalonClient> results,  AppFailure? failure,  bool creating,  String name,  String phone,  bool foreign,  ValidationReason? nameError,  ValidationReason? phoneError,  bool submitting,  ClientChoice? existing,  AppFailure? createFailure,  ClientChoice? chosen)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _ClientPickerState() when $default != null:
return $default(_that.query,_that.status,_that.results,_that.failure,_that.creating,_that.name,_that.phone,_that.foreign,_that.nameError,_that.phoneError,_that.submitting,_that.existing,_that.createFailure,_that.chosen);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String query,  ClientSearchStatus status,  List<SalonClient> results,  AppFailure? failure,  bool creating,  String name,  String phone,  bool foreign,  ValidationReason? nameError,  ValidationReason? phoneError,  bool submitting,  ClientChoice? existing,  AppFailure? createFailure,  ClientChoice? chosen)  $default,) {final _that = this;
switch (_that) {
case _ClientPickerState():
return $default(_that.query,_that.status,_that.results,_that.failure,_that.creating,_that.name,_that.phone,_that.foreign,_that.nameError,_that.phoneError,_that.submitting,_that.existing,_that.createFailure,_that.chosen);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String query,  ClientSearchStatus status,  List<SalonClient> results,  AppFailure? failure,  bool creating,  String name,  String phone,  bool foreign,  ValidationReason? nameError,  ValidationReason? phoneError,  bool submitting,  ClientChoice? existing,  AppFailure? createFailure,  ClientChoice? chosen)?  $default,) {final _that = this;
switch (_that) {
case _ClientPickerState() when $default != null:
return $default(_that.query,_that.status,_that.results,_that.failure,_that.creating,_that.name,_that.phone,_that.foreign,_that.nameError,_that.phoneError,_that.submitting,_that.existing,_that.createFailure,_that.chosen);case _:
  return null;

}
}

}

/// @nodoc


class _ClientPickerState implements ClientPickerState {
  const _ClientPickerState({this.query = '', this.status = ClientSearchStatus.loading,  List<SalonClient> results = const <SalonClient>[], this.failure, this.creating = false, this.name = '', this.phone = '', this.foreign = false, this.nameError, this.phoneError, this.submitting = false, this.existing, this.createFailure, this.chosen}): _results = results;
  

@override@JsonKey() final  String query;
@override@JsonKey() final  ClientSearchStatus status;
 final  List<SalonClient> _results;
@override@JsonKey() List<SalonClient> get results {
  if (_results is EqualUnmodifiableListView) return _results;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_results);
}

@override final  AppFailure? failure;
/// "Cliente nova" is open.
@override@JsonKey() final  bool creating;
@override@JsonKey() final  String name;
@override@JsonKey() final  String phone;
/// "Outro país": the phone with its country code.
@override@JsonKey() final  bool foreign;
@override final  ValidationReason? nameError;
@override final  ValidationReason? phoneError;
@override@JsonKey() final  bool submitting;
/// The phone is already in a record of the salon ("Já existe uma ficha
/// com este celular").
@override final  ClientChoice? existing;
@override final  AppFailure? createFailure;
/// The record chosen or made, for the booking to take (once).
@override final  ClientChoice? chosen;

/// Create a copy of ClientPickerState
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$ClientPickerStateCopyWith<_ClientPickerState> get copyWith => __$ClientPickerStateCopyWithImpl<_ClientPickerState>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _ClientPickerState&&(identical(other.query, query) || other.query == query)&&(identical(other.status, status) || other.status == status)&&const DeepCollectionEquality().equals(other.results, _results)&&(identical(other.failure, failure) || other.failure == failure)&&(identical(other.creating, creating) || other.creating == creating)&&(identical(other.name, name) || other.name == name)&&(identical(other.phone, phone) || other.phone == phone)&&(identical(other.foreign, foreign) || other.foreign == foreign)&&(identical(other.nameError, nameError) || other.nameError == nameError)&&(identical(other.phoneError, phoneError) || other.phoneError == phoneError)&&(identical(other.submitting, submitting) || other.submitting == submitting)&&(identical(other.existing, existing) || other.existing == existing)&&(identical(other.createFailure, createFailure) || other.createFailure == createFailure)&&(identical(other.chosen, chosen) || other.chosen == chosen));
}


@override
int get hashCode {
    return Object.hash(runtimeType,query,status,const DeepCollectionEquality().hash(_results),failure,creating,name,phone,foreign,nameError,phoneError,submitting,existing,createFailure,chosen);
}

@override
String toString() {
    return 'ClientPickerState(query: $query, status: $status, results: $results, failure: $failure, creating: $creating, name: $name, phone: $phone, foreign: $foreign, nameError: $nameError, phoneError: $phoneError, submitting: $submitting, existing: $existing, createFailure: $createFailure, chosen: $chosen)';
}


}

/// @nodoc
abstract mixin class _$ClientPickerStateCopyWith<$Res> implements $ClientPickerStateCopyWith<$Res> {
  factory _$ClientPickerStateCopyWith(_ClientPickerState value, $Res Function(_ClientPickerState) _then) = __$ClientPickerStateCopyWithImpl;
@override @useResult
$Res call({
 String query, ClientSearchStatus status, List<SalonClient> results, AppFailure? failure, bool creating, String name, String phone, bool foreign, ValidationReason? nameError, ValidationReason? phoneError, bool submitting, ClientChoice? existing, AppFailure? createFailure, ClientChoice? chosen
});




}
/// @nodoc
class __$ClientPickerStateCopyWithImpl<$Res>
    implements _$ClientPickerStateCopyWith<$Res> {
  __$ClientPickerStateCopyWithImpl(this._self, this._then);

  final _ClientPickerState _self;
  final $Res Function(_ClientPickerState) _then;

/// Create a copy of ClientPickerState
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? query = null,Object? status = null,Object? results = null,Object? failure = freezed,Object? creating = null,Object? name = null,Object? phone = null,Object? foreign = null,Object? nameError = freezed,Object? phoneError = freezed,Object? submitting = null,Object? existing = freezed,Object? createFailure = freezed,Object? chosen = freezed,}) {
  return _then(_ClientPickerState(
query: null == query ? _self.query : query // ignore: cast_nullable_to_non_nullable
as String,status: null == status ? _self.status : status // ignore: cast_nullable_to_non_nullable
as ClientSearchStatus,results: null == results ? _self._results : results // ignore: cast_nullable_to_non_nullable
as List<SalonClient>,failure: freezed == failure ? _self.failure : failure // ignore: cast_nullable_to_non_nullable
as AppFailure?,creating: null == creating ? _self.creating : creating // ignore: cast_nullable_to_non_nullable
as bool,name: null == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String,phone: null == phone ? _self.phone : phone // ignore: cast_nullable_to_non_nullable
as String,foreign: null == foreign ? _self.foreign : foreign // ignore: cast_nullable_to_non_nullable
as bool,nameError: freezed == nameError ? _self.nameError : nameError // ignore: cast_nullable_to_non_nullable
as ValidationReason?,phoneError: freezed == phoneError ? _self.phoneError : phoneError // ignore: cast_nullable_to_non_nullable
as ValidationReason?,submitting: null == submitting ? _self.submitting : submitting // ignore: cast_nullable_to_non_nullable
as bool,existing: freezed == existing ? _self.existing : existing // ignore: cast_nullable_to_non_nullable
as ClientChoice?,createFailure: freezed == createFailure ? _self.createFailure : createFailure // ignore: cast_nullable_to_non_nullable
as AppFailure?,chosen: freezed == chosen ? _self.chosen : chosen // ignore: cast_nullable_to_non_nullable
as ClientChoice?,
  ));
}


}

// dart format on
