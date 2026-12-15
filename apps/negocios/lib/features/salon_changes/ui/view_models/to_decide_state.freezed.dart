// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'to_decide_state.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$ToDecideState {





@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is ToDecideState);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
    return 'ToDecideState()';
}


}

/// @nodoc
class $ToDecideStateCopyWith<$Res>  {
$ToDecideStateCopyWith(ToDecideState _, $Res Function(ToDecideState) __);
}


/// Adds pattern-matching-related methods to [ToDecideState].
extension ToDecideStatePatterns on ToDecideState {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>({TResult Function( ToDecideLoading value)?  loading,TResult Function( ToDecideFailure value)?  failure,TResult Function( ToDecideEmpty value)?  empty,TResult Function( ToDecideSuccess value)?  success,required TResult orElse(),}){
final _that = this;
switch (_that) {
case ToDecideLoading() when loading != null:
return loading(_that);case ToDecideFailure() when failure != null:
return failure(_that);case ToDecideEmpty() when empty != null:
return empty(_that);case ToDecideSuccess() when success != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>({required TResult Function( ToDecideLoading value)  loading,required TResult Function( ToDecideFailure value)  failure,required TResult Function( ToDecideEmpty value)  empty,required TResult Function( ToDecideSuccess value)  success,}){
final _that = this;
switch (_that) {
case ToDecideLoading():
return loading(_that);case ToDecideFailure():
return failure(_that);case ToDecideEmpty():
return empty(_that);case ToDecideSuccess():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>({TResult? Function( ToDecideLoading value)?  loading,TResult? Function( ToDecideFailure value)?  failure,TResult? Function( ToDecideEmpty value)?  empty,TResult? Function( ToDecideSuccess value)?  success,}){
final _that = this;
switch (_that) {
case ToDecideLoading() when loading != null:
return loading(_that);case ToDecideFailure() when failure != null:
return failure(_that);case ToDecideEmpty() when empty != null:
return empty(_that);case ToDecideSuccess() when success != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>({TResult Function()?  loading,TResult Function( AppFailure failure)?  failure,TResult Function( FlaggedAppointments list,  ToDecideOutcome? outcome)?  empty,TResult Function( FlaggedAppointments list,  AppointmentFlag? filter,  String? busyId,  ToDecideAction? action,  ToDecideOutcome? outcome,  AppFailure? failure)?  success,required TResult orElse(),}) {final _that = this;
switch (_that) {
case ToDecideLoading() when loading != null:
return loading();case ToDecideFailure() when failure != null:
return failure(_that.failure);case ToDecideEmpty() when empty != null:
return empty(_that.list,_that.outcome);case ToDecideSuccess() when success != null:
return success(_that.list,_that.filter,_that.busyId,_that.action,_that.outcome,_that.failure);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>({required TResult Function()  loading,required TResult Function( AppFailure failure)  failure,required TResult Function( FlaggedAppointments list,  ToDecideOutcome? outcome)  empty,required TResult Function( FlaggedAppointments list,  AppointmentFlag? filter,  String? busyId,  ToDecideAction? action,  ToDecideOutcome? outcome,  AppFailure? failure)  success,}) {final _that = this;
switch (_that) {
case ToDecideLoading():
return loading();case ToDecideFailure():
return failure(_that.failure);case ToDecideEmpty():
return empty(_that.list,_that.outcome);case ToDecideSuccess():
return success(_that.list,_that.filter,_that.busyId,_that.action,_that.outcome,_that.failure);}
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>({TResult? Function()?  loading,TResult? Function( AppFailure failure)?  failure,TResult? Function( FlaggedAppointments list,  ToDecideOutcome? outcome)?  empty,TResult? Function( FlaggedAppointments list,  AppointmentFlag? filter,  String? busyId,  ToDecideAction? action,  ToDecideOutcome? outcome,  AppFailure? failure)?  success,}) {final _that = this;
switch (_that) {
case ToDecideLoading() when loading != null:
return loading();case ToDecideFailure() when failure != null:
return failure(_that.failure);case ToDecideEmpty() when empty != null:
return empty(_that.list,_that.outcome);case ToDecideSuccess() when success != null:
return success(_that.list,_that.filter,_that.busyId,_that.action,_that.outcome,_that.failure);case _:
  return null;

}
}

}

/// @nodoc


class ToDecideLoading implements ToDecideState {
  const ToDecideLoading();
  






@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is ToDecideLoading);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
    return 'ToDecideState.loading()';
}


}




/// @nodoc


class ToDecideFailure implements ToDecideState {
  const ToDecideFailure(this.failure);
  

 final  AppFailure failure;

/// Create a copy of ToDecideState
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$ToDecideFailureCopyWith<ToDecideFailure> get copyWith => _$ToDecideFailureCopyWithImpl<ToDecideFailure>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is ToDecideFailure&&(identical(other.failure, failure) || other.failure == failure));
}


@override
int get hashCode {
    return Object.hash(runtimeType,failure);
}

@override
String toString() {
    return 'ToDecideState.failure(failure: $failure)';
}


}

/// @nodoc
abstract mixin class $ToDecideFailureCopyWith<$Res> implements $ToDecideStateCopyWith<$Res> {
  factory $ToDecideFailureCopyWith(ToDecideFailure value, $Res Function(ToDecideFailure) _then) = _$ToDecideFailureCopyWithImpl;
@useResult
$Res call({
 AppFailure failure
});




}
/// @nodoc
class _$ToDecideFailureCopyWithImpl<$Res>
    implements $ToDecideFailureCopyWith<$Res> {
  _$ToDecideFailureCopyWithImpl(this._self, this._then);

  final ToDecideFailure _self;
  final $Res Function(ToDecideFailure) _then;

/// Create a copy of ToDecideState
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? failure = null,}) {
  return _then(ToDecideFailure(
null == failure ? _self.failure : failure // ignore: cast_nullable_to_non_nullable
as AppFailure,
  ));
}


}

/// @nodoc


class ToDecideEmpty implements ToDecideState {
  const ToDecideEmpty(this.list, {this.outcome});
  

 final  FlaggedAppointments list;
 final  ToDecideOutcome? outcome;

/// Create a copy of ToDecideState
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$ToDecideEmptyCopyWith<ToDecideEmpty> get copyWith => _$ToDecideEmptyCopyWithImpl<ToDecideEmpty>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is ToDecideEmpty&&(identical(other.list, list) || other.list == list)&&(identical(other.outcome, outcome) || other.outcome == outcome));
}


@override
int get hashCode {
    return Object.hash(runtimeType,list,outcome);
}

@override
String toString() {
    return 'ToDecideState.empty(list: $list, outcome: $outcome)';
}


}

/// @nodoc
abstract mixin class $ToDecideEmptyCopyWith<$Res> implements $ToDecideStateCopyWith<$Res> {
  factory $ToDecideEmptyCopyWith(ToDecideEmpty value, $Res Function(ToDecideEmpty) _then) = _$ToDecideEmptyCopyWithImpl;
@useResult
$Res call({
 FlaggedAppointments list, ToDecideOutcome? outcome
});




}
/// @nodoc
class _$ToDecideEmptyCopyWithImpl<$Res>
    implements $ToDecideEmptyCopyWith<$Res> {
  _$ToDecideEmptyCopyWithImpl(this._self, this._then);

  final ToDecideEmpty _self;
  final $Res Function(ToDecideEmpty) _then;

/// Create a copy of ToDecideState
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? list = null,Object? outcome = freezed,}) {
  return _then(ToDecideEmpty(
null == list ? _self.list : list // ignore: cast_nullable_to_non_nullable
as FlaggedAppointments,outcome: freezed == outcome ? _self.outcome : outcome // ignore: cast_nullable_to_non_nullable
as ToDecideOutcome?,
  ));
}


}

/// @nodoc


class ToDecideSuccess implements ToDecideState {
  const ToDecideSuccess(this.list, {this.filter, this.busyId, this.action, this.outcome, this.failure});
  

 final  FlaggedAppointments list;
 final  AppointmentFlag? filter;
 final  String? busyId;
 final  ToDecideAction? action;
 final  ToDecideOutcome? outcome;
 final  AppFailure? failure;

/// Create a copy of ToDecideState
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$ToDecideSuccessCopyWith<ToDecideSuccess> get copyWith => _$ToDecideSuccessCopyWithImpl<ToDecideSuccess>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is ToDecideSuccess&&(identical(other.list, list) || other.list == list)&&(identical(other.filter, filter) || other.filter == filter)&&(identical(other.busyId, busyId) || other.busyId == busyId)&&(identical(other.action, action) || other.action == action)&&(identical(other.outcome, outcome) || other.outcome == outcome)&&(identical(other.failure, failure) || other.failure == failure));
}


@override
int get hashCode {
    return Object.hash(runtimeType,list,filter,busyId,action,outcome,failure);
}

@override
String toString() {
    return 'ToDecideState.success(list: $list, filter: $filter, busyId: $busyId, action: $action, outcome: $outcome, failure: $failure)';
}


}

/// @nodoc
abstract mixin class $ToDecideSuccessCopyWith<$Res> implements $ToDecideStateCopyWith<$Res> {
  factory $ToDecideSuccessCopyWith(ToDecideSuccess value, $Res Function(ToDecideSuccess) _then) = _$ToDecideSuccessCopyWithImpl;
@useResult
$Res call({
 FlaggedAppointments list, AppointmentFlag? filter, String? busyId, ToDecideAction? action, ToDecideOutcome? outcome, AppFailure? failure
});




}
/// @nodoc
class _$ToDecideSuccessCopyWithImpl<$Res>
    implements $ToDecideSuccessCopyWith<$Res> {
  _$ToDecideSuccessCopyWithImpl(this._self, this._then);

  final ToDecideSuccess _self;
  final $Res Function(ToDecideSuccess) _then;

/// Create a copy of ToDecideState
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? list = null,Object? filter = freezed,Object? busyId = freezed,Object? action = freezed,Object? outcome = freezed,Object? failure = freezed,}) {
  return _then(ToDecideSuccess(
null == list ? _self.list : list // ignore: cast_nullable_to_non_nullable
as FlaggedAppointments,filter: freezed == filter ? _self.filter : filter // ignore: cast_nullable_to_non_nullable
as AppointmentFlag?,busyId: freezed == busyId ? _self.busyId : busyId // ignore: cast_nullable_to_non_nullable
as String?,action: freezed == action ? _self.action : action // ignore: cast_nullable_to_non_nullable
as ToDecideAction?,outcome: freezed == outcome ? _self.outcome : outcome // ignore: cast_nullable_to_non_nullable
as ToDecideOutcome?,failure: freezed == failure ? _self.failure : failure // ignore: cast_nullable_to_non_nullable
as AppFailure?,
  ));
}


}

// dart format on
