// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'client_record_view_model.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$ClientRecordState {





@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is ClientRecordState);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
    return 'ClientRecordState()';
}


}

/// @nodoc
class $ClientRecordStateCopyWith<$Res>  {
$ClientRecordStateCopyWith(ClientRecordState _, $Res Function(ClientRecordState) __);
}


/// Adds pattern-matching-related methods to [ClientRecordState].
extension ClientRecordStatePatterns on ClientRecordState {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>({TResult Function( ClientRecordLoading value)?  loading,TResult Function( ClientRecordFailure value)?  failure,TResult Function( ClientRecordNotFound value)?  notFound,TResult Function( ClientRecordMergedState value)?  merged,TResult Function( ClientRecordSuccess value)?  success,required TResult orElse(),}){
final _that = this;
switch (_that) {
case ClientRecordLoading() when loading != null:
return loading(_that);case ClientRecordFailure() when failure != null:
return failure(_that);case ClientRecordNotFound() when notFound != null:
return notFound(_that);case ClientRecordMergedState() when merged != null:
return merged(_that);case ClientRecordSuccess() when success != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>({required TResult Function( ClientRecordLoading value)  loading,required TResult Function( ClientRecordFailure value)  failure,required TResult Function( ClientRecordNotFound value)  notFound,required TResult Function( ClientRecordMergedState value)  merged,required TResult Function( ClientRecordSuccess value)  success,}){
final _that = this;
switch (_that) {
case ClientRecordLoading():
return loading(_that);case ClientRecordFailure():
return failure(_that);case ClientRecordNotFound():
return notFound(_that);case ClientRecordMergedState():
return merged(_that);case ClientRecordSuccess():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>({TResult? Function( ClientRecordLoading value)?  loading,TResult? Function( ClientRecordFailure value)?  failure,TResult? Function( ClientRecordNotFound value)?  notFound,TResult? Function( ClientRecordMergedState value)?  merged,TResult? Function( ClientRecordSuccess value)?  success,}){
final _that = this;
switch (_that) {
case ClientRecordLoading() when loading != null:
return loading(_that);case ClientRecordFailure() when failure != null:
return failure(_that);case ClientRecordNotFound() when notFound != null:
return notFound(_that);case ClientRecordMergedState() when merged != null:
return merged(_that);case ClientRecordSuccess() when success != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>({TResult Function()?  loading,TResult Function( AppFailure failure)?  failure,TResult Function()?  notFound,TResult Function( String clientId)?  merged,TResult Function( SalonClientRecord record,  List<ClientAppointment> appointments,  DateTime? nextBefore,  bool loadingMore,  AppFailure? moreFailure)?  success,required TResult orElse(),}) {final _that = this;
switch (_that) {
case ClientRecordLoading() when loading != null:
return loading();case ClientRecordFailure() when failure != null:
return failure(_that.failure);case ClientRecordNotFound() when notFound != null:
return notFound();case ClientRecordMergedState() when merged != null:
return merged(_that.clientId);case ClientRecordSuccess() when success != null:
return success(_that.record,_that.appointments,_that.nextBefore,_that.loadingMore,_that.moreFailure);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>({required TResult Function()  loading,required TResult Function( AppFailure failure)  failure,required TResult Function()  notFound,required TResult Function( String clientId)  merged,required TResult Function( SalonClientRecord record,  List<ClientAppointment> appointments,  DateTime? nextBefore,  bool loadingMore,  AppFailure? moreFailure)  success,}) {final _that = this;
switch (_that) {
case ClientRecordLoading():
return loading();case ClientRecordFailure():
return failure(_that.failure);case ClientRecordNotFound():
return notFound();case ClientRecordMergedState():
return merged(_that.clientId);case ClientRecordSuccess():
return success(_that.record,_that.appointments,_that.nextBefore,_that.loadingMore,_that.moreFailure);}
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>({TResult? Function()?  loading,TResult? Function( AppFailure failure)?  failure,TResult? Function()?  notFound,TResult? Function( String clientId)?  merged,TResult? Function( SalonClientRecord record,  List<ClientAppointment> appointments,  DateTime? nextBefore,  bool loadingMore,  AppFailure? moreFailure)?  success,}) {final _that = this;
switch (_that) {
case ClientRecordLoading() when loading != null:
return loading();case ClientRecordFailure() when failure != null:
return failure(_that.failure);case ClientRecordNotFound() when notFound != null:
return notFound();case ClientRecordMergedState() when merged != null:
return merged(_that.clientId);case ClientRecordSuccess() when success != null:
return success(_that.record,_that.appointments,_that.nextBefore,_that.loadingMore,_that.moreFailure);case _:
  return null;

}
}

}

/// @nodoc


class ClientRecordLoading implements ClientRecordState {
  const ClientRecordLoading();
  






@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is ClientRecordLoading);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
    return 'ClientRecordState.loading()';
}


}




/// @nodoc


class ClientRecordFailure implements ClientRecordState {
  const ClientRecordFailure(this.failure);
  

 final  AppFailure failure;

/// Create a copy of ClientRecordState
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$ClientRecordFailureCopyWith<ClientRecordFailure> get copyWith => _$ClientRecordFailureCopyWithImpl<ClientRecordFailure>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is ClientRecordFailure&&(identical(other.failure, failure) || other.failure == failure));
}


@override
int get hashCode {
    return Object.hash(runtimeType,failure);
}

@override
String toString() {
    return 'ClientRecordState.failure(failure: $failure)';
}


}

/// @nodoc
abstract mixin class $ClientRecordFailureCopyWith<$Res> implements $ClientRecordStateCopyWith<$Res> {
  factory $ClientRecordFailureCopyWith(ClientRecordFailure value, $Res Function(ClientRecordFailure) _then) = _$ClientRecordFailureCopyWithImpl;
@useResult
$Res call({
 AppFailure failure
});




}
/// @nodoc
class _$ClientRecordFailureCopyWithImpl<$Res>
    implements $ClientRecordFailureCopyWith<$Res> {
  _$ClientRecordFailureCopyWithImpl(this._self, this._then);

  final ClientRecordFailure _self;
  final $Res Function(ClientRecordFailure) _then;

/// Create a copy of ClientRecordState
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? failure = null,}) {
  return _then(ClientRecordFailure(
null == failure ? _self.failure : failure // ignore: cast_nullable_to_non_nullable
as AppFailure,
  ));
}


}

/// @nodoc


class ClientRecordNotFound implements ClientRecordState {
  const ClientRecordNotFound();
  






@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is ClientRecordNotFound);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
    return 'ClientRecordState.notFound()';
}


}




/// @nodoc


class ClientRecordMergedState implements ClientRecordState {
  const ClientRecordMergedState(this.clientId);
  

 final  String clientId;

/// Create a copy of ClientRecordState
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$ClientRecordMergedStateCopyWith<ClientRecordMergedState> get copyWith => _$ClientRecordMergedStateCopyWithImpl<ClientRecordMergedState>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is ClientRecordMergedState&&(identical(other.clientId, clientId) || other.clientId == clientId));
}


@override
int get hashCode {
    return Object.hash(runtimeType,clientId);
}

@override
String toString() {
    return 'ClientRecordState.merged(clientId: $clientId)';
}


}

/// @nodoc
abstract mixin class $ClientRecordMergedStateCopyWith<$Res> implements $ClientRecordStateCopyWith<$Res> {
  factory $ClientRecordMergedStateCopyWith(ClientRecordMergedState value, $Res Function(ClientRecordMergedState) _then) = _$ClientRecordMergedStateCopyWithImpl;
@useResult
$Res call({
 String clientId
});




}
/// @nodoc
class _$ClientRecordMergedStateCopyWithImpl<$Res>
    implements $ClientRecordMergedStateCopyWith<$Res> {
  _$ClientRecordMergedStateCopyWithImpl(this._self, this._then);

  final ClientRecordMergedState _self;
  final $Res Function(ClientRecordMergedState) _then;

/// Create a copy of ClientRecordState
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? clientId = null,}) {
  return _then(ClientRecordMergedState(
null == clientId ? _self.clientId : clientId // ignore: cast_nullable_to_non_nullable
as String,
  ));
}


}

/// @nodoc


class ClientRecordSuccess implements ClientRecordState {
  const ClientRecordSuccess({required this.record, required  List<ClientAppointment> appointments, this.nextBefore, this.loadingMore = false, this.moreFailure}): _appointments = appointments;
  

 final  SalonClientRecord record;
/// The history read so far, newest first.
 final  List<ClientAppointment> _appointments;
/// The history read so far, newest first.
 List<ClientAppointment> get appointments {
  if (_appointments is EqualUnmodifiableListView) return _appointments;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_appointments);
}

 final  DateTime? nextBefore;
@JsonKey() final  bool loadingMore;
 final  AppFailure? moreFailure;

/// Create a copy of ClientRecordState
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$ClientRecordSuccessCopyWith<ClientRecordSuccess> get copyWith => _$ClientRecordSuccessCopyWithImpl<ClientRecordSuccess>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is ClientRecordSuccess&&(identical(other.record, record) || other.record == record)&&const DeepCollectionEquality().equals(other.appointments, _appointments)&&(identical(other.nextBefore, nextBefore) || other.nextBefore == nextBefore)&&(identical(other.loadingMore, loadingMore) || other.loadingMore == loadingMore)&&(identical(other.moreFailure, moreFailure) || other.moreFailure == moreFailure));
}


@override
int get hashCode {
    return Object.hash(runtimeType,record,const DeepCollectionEquality().hash(_appointments),nextBefore,loadingMore,moreFailure);
}

@override
String toString() {
    return 'ClientRecordState.success(record: $record, appointments: $appointments, nextBefore: $nextBefore, loadingMore: $loadingMore, moreFailure: $moreFailure)';
}


}

/// @nodoc
abstract mixin class $ClientRecordSuccessCopyWith<$Res> implements $ClientRecordStateCopyWith<$Res> {
  factory $ClientRecordSuccessCopyWith(ClientRecordSuccess value, $Res Function(ClientRecordSuccess) _then) = _$ClientRecordSuccessCopyWithImpl;
@useResult
$Res call({
 SalonClientRecord record, List<ClientAppointment> appointments, DateTime? nextBefore, bool loadingMore, AppFailure? moreFailure
});




}
/// @nodoc
class _$ClientRecordSuccessCopyWithImpl<$Res>
    implements $ClientRecordSuccessCopyWith<$Res> {
  _$ClientRecordSuccessCopyWithImpl(this._self, this._then);

  final ClientRecordSuccess _self;
  final $Res Function(ClientRecordSuccess) _then;

/// Create a copy of ClientRecordState
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? record = null,Object? appointments = null,Object? nextBefore = freezed,Object? loadingMore = null,Object? moreFailure = freezed,}) {
  return _then(ClientRecordSuccess(
record: null == record ? _self.record : record // ignore: cast_nullable_to_non_nullable
as SalonClientRecord,appointments: null == appointments ? _self._appointments : appointments // ignore: cast_nullable_to_non_nullable
as List<ClientAppointment>,nextBefore: freezed == nextBefore ? _self.nextBefore : nextBefore // ignore: cast_nullable_to_non_nullable
as DateTime?,loadingMore: null == loadingMore ? _self.loadingMore : loadingMore // ignore: cast_nullable_to_non_nullable
as bool,moreFailure: freezed == moreFailure ? _self.moreFailure : moreFailure // ignore: cast_nullable_to_non_nullable
as AppFailure?,
  ));
}


}

// dart format on
