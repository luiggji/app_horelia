// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'merge_request_state.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$MergeRequestState {





@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is MergeRequestState);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
    return 'MergeRequestState()';
}


}

/// @nodoc
class $MergeRequestStateCopyWith<$Res>  {
$MergeRequestStateCopyWith(MergeRequestState _, $Res Function(MergeRequestState) __);
}


/// Adds pattern-matching-related methods to [MergeRequestState].
extension MergeRequestStatePatterns on MergeRequestState {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>({TResult Function( MergeRequestInitial value)?  initial,TResult Function( MergeRequestLoading value)?  loading,TResult Function( MergeRequestGuest value)?  guest,TResult Function( MergeRequestPending value)?  pending,TResult Function( MergeRequestAccepted value)?  accepted,TResult Function( MergeRequestDeclined value)?  declined,TResult Function( MergeRequestClosed value)?  closed,TResult Function( MergeRequestFailure value)?  failure,required TResult orElse(),}){
final _that = this;
switch (_that) {
case MergeRequestInitial() when initial != null:
return initial(_that);case MergeRequestLoading() when loading != null:
return loading(_that);case MergeRequestGuest() when guest != null:
return guest(_that);case MergeRequestPending() when pending != null:
return pending(_that);case MergeRequestAccepted() when accepted != null:
return accepted(_that);case MergeRequestDeclined() when declined != null:
return declined(_that);case MergeRequestClosed() when closed != null:
return closed(_that);case MergeRequestFailure() when failure != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>({required TResult Function( MergeRequestInitial value)  initial,required TResult Function( MergeRequestLoading value)  loading,required TResult Function( MergeRequestGuest value)  guest,required TResult Function( MergeRequestPending value)  pending,required TResult Function( MergeRequestAccepted value)  accepted,required TResult Function( MergeRequestDeclined value)  declined,required TResult Function( MergeRequestClosed value)  closed,required TResult Function( MergeRequestFailure value)  failure,}){
final _that = this;
switch (_that) {
case MergeRequestInitial():
return initial(_that);case MergeRequestLoading():
return loading(_that);case MergeRequestGuest():
return guest(_that);case MergeRequestPending():
return pending(_that);case MergeRequestAccepted():
return accepted(_that);case MergeRequestDeclined():
return declined(_that);case MergeRequestClosed():
return closed(_that);case MergeRequestFailure():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>({TResult? Function( MergeRequestInitial value)?  initial,TResult? Function( MergeRequestLoading value)?  loading,TResult? Function( MergeRequestGuest value)?  guest,TResult? Function( MergeRequestPending value)?  pending,TResult? Function( MergeRequestAccepted value)?  accepted,TResult? Function( MergeRequestDeclined value)?  declined,TResult? Function( MergeRequestClosed value)?  closed,TResult? Function( MergeRequestFailure value)?  failure,}){
final _that = this;
switch (_that) {
case MergeRequestInitial() when initial != null:
return initial(_that);case MergeRequestLoading() when loading != null:
return loading(_that);case MergeRequestGuest() when guest != null:
return guest(_that);case MergeRequestPending() when pending != null:
return pending(_that);case MergeRequestAccepted() when accepted != null:
return accepted(_that);case MergeRequestDeclined() when declined != null:
return declined(_that);case MergeRequestClosed() when closed != null:
return closed(_that);case MergeRequestFailure() when failure != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>({TResult Function()?  initial,TResult Function()?  loading,TResult Function()?  guest,TResult Function( MergeRequest request,  bool? sending,  AppFailure? failure,  bool? lastChoice)?  pending,TResult Function( MergeRequest request,  bool justNow)?  accepted,TResult Function( MergeRequest request,  bool justNow)?  declined,TResult Function( MergeRequestClosedReason reason)?  closed,TResult Function( AppFailure failure)?  failure,required TResult orElse(),}) {final _that = this;
switch (_that) {
case MergeRequestInitial() when initial != null:
return initial();case MergeRequestLoading() when loading != null:
return loading();case MergeRequestGuest() when guest != null:
return guest();case MergeRequestPending() when pending != null:
return pending(_that.request,_that.sending,_that.failure,_that.lastChoice);case MergeRequestAccepted() when accepted != null:
return accepted(_that.request,_that.justNow);case MergeRequestDeclined() when declined != null:
return declined(_that.request,_that.justNow);case MergeRequestClosed() when closed != null:
return closed(_that.reason);case MergeRequestFailure() when failure != null:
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

@optionalTypeArgs TResult when<TResult extends Object?>({required TResult Function()  initial,required TResult Function()  loading,required TResult Function()  guest,required TResult Function( MergeRequest request,  bool? sending,  AppFailure? failure,  bool? lastChoice)  pending,required TResult Function( MergeRequest request,  bool justNow)  accepted,required TResult Function( MergeRequest request,  bool justNow)  declined,required TResult Function( MergeRequestClosedReason reason)  closed,required TResult Function( AppFailure failure)  failure,}) {final _that = this;
switch (_that) {
case MergeRequestInitial():
return initial();case MergeRequestLoading():
return loading();case MergeRequestGuest():
return guest();case MergeRequestPending():
return pending(_that.request,_that.sending,_that.failure,_that.lastChoice);case MergeRequestAccepted():
return accepted(_that.request,_that.justNow);case MergeRequestDeclined():
return declined(_that.request,_that.justNow);case MergeRequestClosed():
return closed(_that.reason);case MergeRequestFailure():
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>({TResult? Function()?  initial,TResult? Function()?  loading,TResult? Function()?  guest,TResult? Function( MergeRequest request,  bool? sending,  AppFailure? failure,  bool? lastChoice)?  pending,TResult? Function( MergeRequest request,  bool justNow)?  accepted,TResult? Function( MergeRequest request,  bool justNow)?  declined,TResult? Function( MergeRequestClosedReason reason)?  closed,TResult? Function( AppFailure failure)?  failure,}) {final _that = this;
switch (_that) {
case MergeRequestInitial() when initial != null:
return initial();case MergeRequestLoading() when loading != null:
return loading();case MergeRequestGuest() when guest != null:
return guest();case MergeRequestPending() when pending != null:
return pending(_that.request,_that.sending,_that.failure,_that.lastChoice);case MergeRequestAccepted() when accepted != null:
return accepted(_that.request,_that.justNow);case MergeRequestDeclined() when declined != null:
return declined(_that.request,_that.justNow);case MergeRequestClosed() when closed != null:
return closed(_that.reason);case MergeRequestFailure() when failure != null:
return failure(_that.failure);case _:
  return null;

}
}

}

/// @nodoc


class MergeRequestInitial implements MergeRequestState {
  const MergeRequestInitial();
  






@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is MergeRequestInitial);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
    return 'MergeRequestState.initial()';
}


}




/// @nodoc


class MergeRequestLoading implements MergeRequestState {
  const MergeRequestLoading();
  






@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is MergeRequestLoading);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
    return 'MergeRequestState.loading()';
}


}




/// @nodoc


class MergeRequestGuest implements MergeRequestState {
  const MergeRequestGuest();
  






@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is MergeRequestGuest);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
    return 'MergeRequestState.guest()';
}


}




/// @nodoc


class MergeRequestPending implements MergeRequestState {
  const MergeRequestPending({required this.request, this.sending, this.failure, this.lastChoice});
  

 final  MergeRequest request;
/// What she chose while it is being sent: true for "Aceitar", false for
/// "Agora não"; null when nothing is being sent. While it is set,
/// everything is locked (rule 13).
 final  bool? sending;
/// Why the last answer did not go; the request stays to answer again.
 final  AppFailure? failure;
/// What she chose last, kept after a failure so the same button is the
/// one to try again (rule 13).
 final  bool? lastChoice;

/// Create a copy of MergeRequestState
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$MergeRequestPendingCopyWith<MergeRequestPending> get copyWith => _$MergeRequestPendingCopyWithImpl<MergeRequestPending>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is MergeRequestPending&&(identical(other.request, request) || other.request == request)&&(identical(other.sending, sending) || other.sending == sending)&&(identical(other.failure, failure) || other.failure == failure)&&(identical(other.lastChoice, lastChoice) || other.lastChoice == lastChoice));
}


@override
int get hashCode {
    return Object.hash(runtimeType,request,sending,failure,lastChoice);
}

@override
String toString() {
    return 'MergeRequestState.pending(request: $request, sending: $sending, failure: $failure, lastChoice: $lastChoice)';
}


}

/// @nodoc
abstract mixin class $MergeRequestPendingCopyWith<$Res> implements $MergeRequestStateCopyWith<$Res> {
  factory $MergeRequestPendingCopyWith(MergeRequestPending value, $Res Function(MergeRequestPending) _then) = _$MergeRequestPendingCopyWithImpl;
@useResult
$Res call({
 MergeRequest request, bool? sending, AppFailure? failure, bool? lastChoice
});


$MergeRequestCopyWith<$Res> get request;

}
/// @nodoc
class _$MergeRequestPendingCopyWithImpl<$Res>
    implements $MergeRequestPendingCopyWith<$Res> {
  _$MergeRequestPendingCopyWithImpl(this._self, this._then);

  final MergeRequestPending _self;
  final $Res Function(MergeRequestPending) _then;

/// Create a copy of MergeRequestState
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? request = null,Object? sending = freezed,Object? failure = freezed,Object? lastChoice = freezed,}) {
  return _then(MergeRequestPending(
request: null == request ? _self.request : request // ignore: cast_nullable_to_non_nullable
as MergeRequest,sending: freezed == sending ? _self.sending : sending // ignore: cast_nullable_to_non_nullable
as bool?,failure: freezed == failure ? _self.failure : failure // ignore: cast_nullable_to_non_nullable
as AppFailure?,lastChoice: freezed == lastChoice ? _self.lastChoice : lastChoice // ignore: cast_nullable_to_non_nullable
as bool?,
  ));
}

/// Create a copy of MergeRequestState
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$MergeRequestCopyWith<$Res> get request {
  
  return $MergeRequestCopyWith<$Res>(_self.request, (value) {
    return _then(_self.copyWith(request: value));
  });
}
}

/// @nodoc


class MergeRequestAccepted implements MergeRequestState {
  const MergeRequestAccepted({required this.request, this.justNow = false});
  

 final  MergeRequest request;
@JsonKey() final  bool justNow;

/// Create a copy of MergeRequestState
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$MergeRequestAcceptedCopyWith<MergeRequestAccepted> get copyWith => _$MergeRequestAcceptedCopyWithImpl<MergeRequestAccepted>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is MergeRequestAccepted&&(identical(other.request, request) || other.request == request)&&(identical(other.justNow, justNow) || other.justNow == justNow));
}


@override
int get hashCode {
    return Object.hash(runtimeType,request,justNow);
}

@override
String toString() {
    return 'MergeRequestState.accepted(request: $request, justNow: $justNow)';
}


}

/// @nodoc
abstract mixin class $MergeRequestAcceptedCopyWith<$Res> implements $MergeRequestStateCopyWith<$Res> {
  factory $MergeRequestAcceptedCopyWith(MergeRequestAccepted value, $Res Function(MergeRequestAccepted) _then) = _$MergeRequestAcceptedCopyWithImpl;
@useResult
$Res call({
 MergeRequest request, bool justNow
});


$MergeRequestCopyWith<$Res> get request;

}
/// @nodoc
class _$MergeRequestAcceptedCopyWithImpl<$Res>
    implements $MergeRequestAcceptedCopyWith<$Res> {
  _$MergeRequestAcceptedCopyWithImpl(this._self, this._then);

  final MergeRequestAccepted _self;
  final $Res Function(MergeRequestAccepted) _then;

/// Create a copy of MergeRequestState
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? request = null,Object? justNow = null,}) {
  return _then(MergeRequestAccepted(
request: null == request ? _self.request : request // ignore: cast_nullable_to_non_nullable
as MergeRequest,justNow: null == justNow ? _self.justNow : justNow // ignore: cast_nullable_to_non_nullable
as bool,
  ));
}

/// Create a copy of MergeRequestState
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$MergeRequestCopyWith<$Res> get request {
  
  return $MergeRequestCopyWith<$Res>(_self.request, (value) {
    return _then(_self.copyWith(request: value));
  });
}
}

/// @nodoc


class MergeRequestDeclined implements MergeRequestState {
  const MergeRequestDeclined({required this.request, this.justNow = false});
  

 final  MergeRequest request;
@JsonKey() final  bool justNow;

/// Create a copy of MergeRequestState
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$MergeRequestDeclinedCopyWith<MergeRequestDeclined> get copyWith => _$MergeRequestDeclinedCopyWithImpl<MergeRequestDeclined>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is MergeRequestDeclined&&(identical(other.request, request) || other.request == request)&&(identical(other.justNow, justNow) || other.justNow == justNow));
}


@override
int get hashCode {
    return Object.hash(runtimeType,request,justNow);
}

@override
String toString() {
    return 'MergeRequestState.declined(request: $request, justNow: $justNow)';
}


}

/// @nodoc
abstract mixin class $MergeRequestDeclinedCopyWith<$Res> implements $MergeRequestStateCopyWith<$Res> {
  factory $MergeRequestDeclinedCopyWith(MergeRequestDeclined value, $Res Function(MergeRequestDeclined) _then) = _$MergeRequestDeclinedCopyWithImpl;
@useResult
$Res call({
 MergeRequest request, bool justNow
});


$MergeRequestCopyWith<$Res> get request;

}
/// @nodoc
class _$MergeRequestDeclinedCopyWithImpl<$Res>
    implements $MergeRequestDeclinedCopyWith<$Res> {
  _$MergeRequestDeclinedCopyWithImpl(this._self, this._then);

  final MergeRequestDeclined _self;
  final $Res Function(MergeRequestDeclined) _then;

/// Create a copy of MergeRequestState
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? request = null,Object? justNow = null,}) {
  return _then(MergeRequestDeclined(
request: null == request ? _self.request : request // ignore: cast_nullable_to_non_nullable
as MergeRequest,justNow: null == justNow ? _self.justNow : justNow // ignore: cast_nullable_to_non_nullable
as bool,
  ));
}

/// Create a copy of MergeRequestState
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$MergeRequestCopyWith<$Res> get request {
  
  return $MergeRequestCopyWith<$Res>(_self.request, (value) {
    return _then(_self.copyWith(request: value));
  });
}
}

/// @nodoc


class MergeRequestClosed implements MergeRequestState {
  const MergeRequestClosed({required this.reason});
  

 final  MergeRequestClosedReason reason;

/// Create a copy of MergeRequestState
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$MergeRequestClosedCopyWith<MergeRequestClosed> get copyWith => _$MergeRequestClosedCopyWithImpl<MergeRequestClosed>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is MergeRequestClosed&&(identical(other.reason, reason) || other.reason == reason));
}


@override
int get hashCode {
    return Object.hash(runtimeType,reason);
}

@override
String toString() {
    return 'MergeRequestState.closed(reason: $reason)';
}


}

/// @nodoc
abstract mixin class $MergeRequestClosedCopyWith<$Res> implements $MergeRequestStateCopyWith<$Res> {
  factory $MergeRequestClosedCopyWith(MergeRequestClosed value, $Res Function(MergeRequestClosed) _then) = _$MergeRequestClosedCopyWithImpl;
@useResult
$Res call({
 MergeRequestClosedReason reason
});




}
/// @nodoc
class _$MergeRequestClosedCopyWithImpl<$Res>
    implements $MergeRequestClosedCopyWith<$Res> {
  _$MergeRequestClosedCopyWithImpl(this._self, this._then);

  final MergeRequestClosed _self;
  final $Res Function(MergeRequestClosed) _then;

/// Create a copy of MergeRequestState
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? reason = null,}) {
  return _then(MergeRequestClosed(
reason: null == reason ? _self.reason : reason // ignore: cast_nullable_to_non_nullable
as MergeRequestClosedReason,
  ));
}


}

/// @nodoc


class MergeRequestFailure implements MergeRequestState {
  const MergeRequestFailure(this.failure);
  

 final  AppFailure failure;

/// Create a copy of MergeRequestState
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$MergeRequestFailureCopyWith<MergeRequestFailure> get copyWith => _$MergeRequestFailureCopyWithImpl<MergeRequestFailure>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is MergeRequestFailure&&(identical(other.failure, failure) || other.failure == failure));
}


@override
int get hashCode {
    return Object.hash(runtimeType,failure);
}

@override
String toString() {
    return 'MergeRequestState.failure(failure: $failure)';
}


}

/// @nodoc
abstract mixin class $MergeRequestFailureCopyWith<$Res> implements $MergeRequestStateCopyWith<$Res> {
  factory $MergeRequestFailureCopyWith(MergeRequestFailure value, $Res Function(MergeRequestFailure) _then) = _$MergeRequestFailureCopyWithImpl;
@useResult
$Res call({
 AppFailure failure
});




}
/// @nodoc
class _$MergeRequestFailureCopyWithImpl<$Res>
    implements $MergeRequestFailureCopyWith<$Res> {
  _$MergeRequestFailureCopyWithImpl(this._self, this._then);

  final MergeRequestFailure _self;
  final $Res Function(MergeRequestFailure) _then;

/// Create a copy of MergeRequestState
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? failure = null,}) {
  return _then(MergeRequestFailure(
null == failure ? _self.failure : failure // ignore: cast_nullable_to_non_nullable
as AppFailure,
  ));
}


}

// dart format on
