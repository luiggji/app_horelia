// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'registration_state.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$RegistrationState {





@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is RegistrationState);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
    return 'RegistrationState()';
}


}

/// @nodoc
class $RegistrationStateCopyWith<$Res>  {
$RegistrationStateCopyWith(RegistrationState _, $Res Function(RegistrationState) __);
}


/// Adds pattern-matching-related methods to [RegistrationState].
extension RegistrationStatePatterns on RegistrationState {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>({TResult Function( RegistrationLoading value)?  loading,TResult Function( RegistrationReady value)?  ready,TResult Function( RegistrationOwnerOnly value)?  ownerOnly,TResult Function( RegistrationFailure value)?  failure,required TResult orElse(),}){
final _that = this;
switch (_that) {
case RegistrationLoading() when loading != null:
return loading(_that);case RegistrationReady() when ready != null:
return ready(_that);case RegistrationOwnerOnly() when ownerOnly != null:
return ownerOnly(_that);case RegistrationFailure() when failure != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>({required TResult Function( RegistrationLoading value)  loading,required TResult Function( RegistrationReady value)  ready,required TResult Function( RegistrationOwnerOnly value)  ownerOnly,required TResult Function( RegistrationFailure value)  failure,}){
final _that = this;
switch (_that) {
case RegistrationLoading():
return loading(_that);case RegistrationReady():
return ready(_that);case RegistrationOwnerOnly():
return ownerOnly(_that);case RegistrationFailure():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>({TResult? Function( RegistrationLoading value)?  loading,TResult? Function( RegistrationReady value)?  ready,TResult? Function( RegistrationOwnerOnly value)?  ownerOnly,TResult? Function( RegistrationFailure value)?  failure,}){
final _that = this;
switch (_that) {
case RegistrationLoading() when loading != null:
return loading(_that);case RegistrationReady() when ready != null:
return ready(_that);case RegistrationOwnerOnly() when ownerOnly != null:
return ownerOnly(_that);case RegistrationFailure() when failure != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>({TResult Function()?  loading,TResult Function( SalonRegistration registration,  RegistrationAction action,  AppFailure? refusal,  RegistrationField? field,  bool saved)?  ready,TResult Function()?  ownerOnly,TResult Function( AppFailure failure)?  failure,required TResult orElse(),}) {final _that = this;
switch (_that) {
case RegistrationLoading() when loading != null:
return loading();case RegistrationReady() when ready != null:
return ready(_that.registration,_that.action,_that.refusal,_that.field,_that.saved);case RegistrationOwnerOnly() when ownerOnly != null:
return ownerOnly();case RegistrationFailure() when failure != null:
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

@optionalTypeArgs TResult when<TResult extends Object?>({required TResult Function()  loading,required TResult Function( SalonRegistration registration,  RegistrationAction action,  AppFailure? refusal,  RegistrationField? field,  bool saved)  ready,required TResult Function()  ownerOnly,required TResult Function( AppFailure failure)  failure,}) {final _that = this;
switch (_that) {
case RegistrationLoading():
return loading();case RegistrationReady():
return ready(_that.registration,_that.action,_that.refusal,_that.field,_that.saved);case RegistrationOwnerOnly():
return ownerOnly();case RegistrationFailure():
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>({TResult? Function()?  loading,TResult? Function( SalonRegistration registration,  RegistrationAction action,  AppFailure? refusal,  RegistrationField? field,  bool saved)?  ready,TResult? Function()?  ownerOnly,TResult? Function( AppFailure failure)?  failure,}) {final _that = this;
switch (_that) {
case RegistrationLoading() when loading != null:
return loading();case RegistrationReady() when ready != null:
return ready(_that.registration,_that.action,_that.refusal,_that.field,_that.saved);case RegistrationOwnerOnly() when ownerOnly != null:
return ownerOnly();case RegistrationFailure() when failure != null:
return failure(_that.failure);case _:
  return null;

}
}

}

/// @nodoc


class RegistrationLoading implements RegistrationState {
  const RegistrationLoading();
  






@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is RegistrationLoading);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
    return 'RegistrationState.loading()';
}


}




/// @nodoc


class RegistrationReady implements RegistrationState {
  const RegistrationReady(this.registration, {this.action = RegistrationAction.none, this.refusal, this.field, this.saved = false});
  

 final  SalonRegistration registration;
@JsonKey() final  RegistrationAction action;
 final  AppFailure? refusal;
 final  RegistrationField? field;
@JsonKey() final  bool saved;

/// Create a copy of RegistrationState
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$RegistrationReadyCopyWith<RegistrationReady> get copyWith => _$RegistrationReadyCopyWithImpl<RegistrationReady>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is RegistrationReady&&(identical(other.registration, registration) || other.registration == registration)&&(identical(other.action, action) || other.action == action)&&(identical(other.refusal, refusal) || other.refusal == refusal)&&(identical(other.field, field) || other.field == field)&&(identical(other.saved, saved) || other.saved == saved));
}


@override
int get hashCode {
    return Object.hash(runtimeType,registration,action,refusal,field,saved);
}

@override
String toString() {
    return 'RegistrationState.ready(registration: $registration, action: $action, refusal: $refusal, field: $field, saved: $saved)';
}


}

/// @nodoc
abstract mixin class $RegistrationReadyCopyWith<$Res> implements $RegistrationStateCopyWith<$Res> {
  factory $RegistrationReadyCopyWith(RegistrationReady value, $Res Function(RegistrationReady) _then) = _$RegistrationReadyCopyWithImpl;
@useResult
$Res call({
 SalonRegistration registration, RegistrationAction action, AppFailure? refusal, RegistrationField? field, bool saved
});




}
/// @nodoc
class _$RegistrationReadyCopyWithImpl<$Res>
    implements $RegistrationReadyCopyWith<$Res> {
  _$RegistrationReadyCopyWithImpl(this._self, this._then);

  final RegistrationReady _self;
  final $Res Function(RegistrationReady) _then;

/// Create a copy of RegistrationState
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? registration = null,Object? action = null,Object? refusal = freezed,Object? field = freezed,Object? saved = null,}) {
  return _then(RegistrationReady(
null == registration ? _self.registration : registration // ignore: cast_nullable_to_non_nullable
as SalonRegistration,action: null == action ? _self.action : action // ignore: cast_nullable_to_non_nullable
as RegistrationAction,refusal: freezed == refusal ? _self.refusal : refusal // ignore: cast_nullable_to_non_nullable
as AppFailure?,field: freezed == field ? _self.field : field // ignore: cast_nullable_to_non_nullable
as RegistrationField?,saved: null == saved ? _self.saved : saved // ignore: cast_nullable_to_non_nullable
as bool,
  ));
}


}

/// @nodoc


class RegistrationOwnerOnly implements RegistrationState {
  const RegistrationOwnerOnly();
  






@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is RegistrationOwnerOnly);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
    return 'RegistrationState.ownerOnly()';
}


}




/// @nodoc


class RegistrationFailure implements RegistrationState {
  const RegistrationFailure(this.failure);
  

 final  AppFailure failure;

/// Create a copy of RegistrationState
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$RegistrationFailureCopyWith<RegistrationFailure> get copyWith => _$RegistrationFailureCopyWithImpl<RegistrationFailure>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is RegistrationFailure&&(identical(other.failure, failure) || other.failure == failure));
}


@override
int get hashCode {
    return Object.hash(runtimeType,failure);
}

@override
String toString() {
    return 'RegistrationState.failure(failure: $failure)';
}


}

/// @nodoc
abstract mixin class $RegistrationFailureCopyWith<$Res> implements $RegistrationStateCopyWith<$Res> {
  factory $RegistrationFailureCopyWith(RegistrationFailure value, $Res Function(RegistrationFailure) _then) = _$RegistrationFailureCopyWithImpl;
@useResult
$Res call({
 AppFailure failure
});




}
/// @nodoc
class _$RegistrationFailureCopyWithImpl<$Res>
    implements $RegistrationFailureCopyWith<$Res> {
  _$RegistrationFailureCopyWithImpl(this._self, this._then);

  final RegistrationFailure _self;
  final $Res Function(RegistrationFailure) _then;

/// Create a copy of RegistrationState
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? failure = null,}) {
  return _then(RegistrationFailure(
null == failure ? _self.failure : failure // ignore: cast_nullable_to_non_nullable
as AppFailure,
  ));
}


}

// dart format on
