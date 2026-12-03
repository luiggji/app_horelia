// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'services_state.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$ServicesState {





@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is ServicesState);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
    return 'ServicesState()';
}


}

/// @nodoc
class $ServicesStateCopyWith<$Res>  {
$ServicesStateCopyWith(ServicesState _, $Res Function(ServicesState) __);
}


/// Adds pattern-matching-related methods to [ServicesState].
extension ServicesStatePatterns on ServicesState {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>({TResult Function( ServicesLoading value)?  loading,TResult Function( ServicesFailure value)?  failure,TResult Function( ServicesEmpty value)?  empty,TResult Function( ServicesSuccess value)?  success,required TResult orElse(),}){
final _that = this;
switch (_that) {
case ServicesLoading() when loading != null:
return loading(_that);case ServicesFailure() when failure != null:
return failure(_that);case ServicesEmpty() when empty != null:
return empty(_that);case ServicesSuccess() when success != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>({required TResult Function( ServicesLoading value)  loading,required TResult Function( ServicesFailure value)  failure,required TResult Function( ServicesEmpty value)  empty,required TResult Function( ServicesSuccess value)  success,}){
final _that = this;
switch (_that) {
case ServicesLoading():
return loading(_that);case ServicesFailure():
return failure(_that);case ServicesEmpty():
return empty(_that);case ServicesSuccess():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>({TResult? Function( ServicesLoading value)?  loading,TResult? Function( ServicesFailure value)?  failure,TResult? Function( ServicesEmpty value)?  empty,TResult? Function( ServicesSuccess value)?  success,}){
final _that = this;
switch (_that) {
case ServicesLoading() when loading != null:
return loading(_that);case ServicesFailure() when failure != null:
return failure(_that);case ServicesEmpty() when empty != null:
return empty(_that);case ServicesSuccess() when success != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>({TResult Function()?  loading,TResult Function( AppFailure failure)?  failure,TResult Function( SalonServices services)?  empty,TResult Function( SalonServices services,  String? busyId,  AppFailure? failure,  MoveAnnouncement? moved)?  success,required TResult orElse(),}) {final _that = this;
switch (_that) {
case ServicesLoading() when loading != null:
return loading();case ServicesFailure() when failure != null:
return failure(_that.failure);case ServicesEmpty() when empty != null:
return empty(_that.services);case ServicesSuccess() when success != null:
return success(_that.services,_that.busyId,_that.failure,_that.moved);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>({required TResult Function()  loading,required TResult Function( AppFailure failure)  failure,required TResult Function( SalonServices services)  empty,required TResult Function( SalonServices services,  String? busyId,  AppFailure? failure,  MoveAnnouncement? moved)  success,}) {final _that = this;
switch (_that) {
case ServicesLoading():
return loading();case ServicesFailure():
return failure(_that.failure);case ServicesEmpty():
return empty(_that.services);case ServicesSuccess():
return success(_that.services,_that.busyId,_that.failure,_that.moved);}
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>({TResult? Function()?  loading,TResult? Function( AppFailure failure)?  failure,TResult? Function( SalonServices services)?  empty,TResult? Function( SalonServices services,  String? busyId,  AppFailure? failure,  MoveAnnouncement? moved)?  success,}) {final _that = this;
switch (_that) {
case ServicesLoading() when loading != null:
return loading();case ServicesFailure() when failure != null:
return failure(_that.failure);case ServicesEmpty() when empty != null:
return empty(_that.services);case ServicesSuccess() when success != null:
return success(_that.services,_that.busyId,_that.failure,_that.moved);case _:
  return null;

}
}

}

/// @nodoc


class ServicesLoading implements ServicesState {
  const ServicesLoading();
  






@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is ServicesLoading);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
    return 'ServicesState.loading()';
}


}




/// @nodoc


class ServicesFailure implements ServicesState {
  const ServicesFailure(this.failure);
  

 final  AppFailure failure;

/// Create a copy of ServicesState
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$ServicesFailureCopyWith<ServicesFailure> get copyWith => _$ServicesFailureCopyWithImpl<ServicesFailure>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is ServicesFailure&&(identical(other.failure, failure) || other.failure == failure));
}


@override
int get hashCode {
    return Object.hash(runtimeType,failure);
}

@override
String toString() {
    return 'ServicesState.failure(failure: $failure)';
}


}

/// @nodoc
abstract mixin class $ServicesFailureCopyWith<$Res> implements $ServicesStateCopyWith<$Res> {
  factory $ServicesFailureCopyWith(ServicesFailure value, $Res Function(ServicesFailure) _then) = _$ServicesFailureCopyWithImpl;
@useResult
$Res call({
 AppFailure failure
});




}
/// @nodoc
class _$ServicesFailureCopyWithImpl<$Res>
    implements $ServicesFailureCopyWith<$Res> {
  _$ServicesFailureCopyWithImpl(this._self, this._then);

  final ServicesFailure _self;
  final $Res Function(ServicesFailure) _then;

/// Create a copy of ServicesState
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? failure = null,}) {
  return _then(ServicesFailure(
null == failure ? _self.failure : failure // ignore: cast_nullable_to_non_nullable
as AppFailure,
  ));
}


}

/// @nodoc


class ServicesEmpty implements ServicesState {
  const ServicesEmpty(this.services);
  

 final  SalonServices services;

/// Create a copy of ServicesState
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$ServicesEmptyCopyWith<ServicesEmpty> get copyWith => _$ServicesEmptyCopyWithImpl<ServicesEmpty>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is ServicesEmpty&&(identical(other.services, services) || other.services == services));
}


@override
int get hashCode {
    return Object.hash(runtimeType,services);
}

@override
String toString() {
    return 'ServicesState.empty(services: $services)';
}


}

/// @nodoc
abstract mixin class $ServicesEmptyCopyWith<$Res> implements $ServicesStateCopyWith<$Res> {
  factory $ServicesEmptyCopyWith(ServicesEmpty value, $Res Function(ServicesEmpty) _then) = _$ServicesEmptyCopyWithImpl;
@useResult
$Res call({
 SalonServices services
});




}
/// @nodoc
class _$ServicesEmptyCopyWithImpl<$Res>
    implements $ServicesEmptyCopyWith<$Res> {
  _$ServicesEmptyCopyWithImpl(this._self, this._then);

  final ServicesEmpty _self;
  final $Res Function(ServicesEmpty) _then;

/// Create a copy of ServicesState
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? services = null,}) {
  return _then(ServicesEmpty(
null == services ? _self.services : services // ignore: cast_nullable_to_non_nullable
as SalonServices,
  ));
}


}

/// @nodoc


class ServicesSuccess implements ServicesState {
  const ServicesSuccess(this.services, {this.busyId, this.failure, this.moved});
  

 final  SalonServices services;
 final  String? busyId;
 final  AppFailure? failure;
 final  MoveAnnouncement? moved;

/// Create a copy of ServicesState
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$ServicesSuccessCopyWith<ServicesSuccess> get copyWith => _$ServicesSuccessCopyWithImpl<ServicesSuccess>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is ServicesSuccess&&(identical(other.services, services) || other.services == services)&&(identical(other.busyId, busyId) || other.busyId == busyId)&&(identical(other.failure, failure) || other.failure == failure)&&(identical(other.moved, moved) || other.moved == moved));
}


@override
int get hashCode {
    return Object.hash(runtimeType,services,busyId,failure,moved);
}

@override
String toString() {
    return 'ServicesState.success(services: $services, busyId: $busyId, failure: $failure, moved: $moved)';
}


}

/// @nodoc
abstract mixin class $ServicesSuccessCopyWith<$Res> implements $ServicesStateCopyWith<$Res> {
  factory $ServicesSuccessCopyWith(ServicesSuccess value, $Res Function(ServicesSuccess) _then) = _$ServicesSuccessCopyWithImpl;
@useResult
$Res call({
 SalonServices services, String? busyId, AppFailure? failure, MoveAnnouncement? moved
});




}
/// @nodoc
class _$ServicesSuccessCopyWithImpl<$Res>
    implements $ServicesSuccessCopyWith<$Res> {
  _$ServicesSuccessCopyWithImpl(this._self, this._then);

  final ServicesSuccess _self;
  final $Res Function(ServicesSuccess) _then;

/// Create a copy of ServicesState
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? services = null,Object? busyId = freezed,Object? failure = freezed,Object? moved = freezed,}) {
  return _then(ServicesSuccess(
null == services ? _self.services : services // ignore: cast_nullable_to_non_nullable
as SalonServices,busyId: freezed == busyId ? _self.busyId : busyId // ignore: cast_nullable_to_non_nullable
as String?,failure: freezed == failure ? _self.failure : failure // ignore: cast_nullable_to_non_nullable
as AppFailure?,moved: freezed == moved ? _self.moved : moved // ignore: cast_nullable_to_non_nullable
as MoveAnnouncement?,
  ));
}


}

// dart format on
