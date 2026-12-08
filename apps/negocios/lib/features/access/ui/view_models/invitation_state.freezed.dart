// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'invitation_state.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$InvitationState {





@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is InvitationState);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
    return 'InvitationState()';
}


}

/// @nodoc
class $InvitationStateCopyWith<$Res>  {
$InvitationStateCopyWith(InvitationState _, $Res Function(InvitationState) __);
}


/// Adds pattern-matching-related methods to [InvitationState].
extension InvitationStatePatterns on InvitationState {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>({TResult Function( InvitationLoading value)?  loading,TResult Function( InvitationShown value)?  shown,TResult Function( InvitationAccepting value)?  accepting,TResult Function( InvitationAwaiting value)?  awaiting,TResult Function( InvitationJoined value)?  joined,TResult Function( InvitationNotFound value)?  notFound,TResult Function( InvitationFailure value)?  failure,required TResult orElse(),}){
final _that = this;
switch (_that) {
case InvitationLoading() when loading != null:
return loading(_that);case InvitationShown() when shown != null:
return shown(_that);case InvitationAccepting() when accepting != null:
return accepting(_that);case InvitationAwaiting() when awaiting != null:
return awaiting(_that);case InvitationJoined() when joined != null:
return joined(_that);case InvitationNotFound() when notFound != null:
return notFound(_that);case InvitationFailure() when failure != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>({required TResult Function( InvitationLoading value)  loading,required TResult Function( InvitationShown value)  shown,required TResult Function( InvitationAccepting value)  accepting,required TResult Function( InvitationAwaiting value)  awaiting,required TResult Function( InvitationJoined value)  joined,required TResult Function( InvitationNotFound value)  notFound,required TResult Function( InvitationFailure value)  failure,}){
final _that = this;
switch (_that) {
case InvitationLoading():
return loading(_that);case InvitationShown():
return shown(_that);case InvitationAccepting():
return accepting(_that);case InvitationAwaiting():
return awaiting(_that);case InvitationJoined():
return joined(_that);case InvitationNotFound():
return notFound(_that);case InvitationFailure():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>({TResult? Function( InvitationLoading value)?  loading,TResult? Function( InvitationShown value)?  shown,TResult? Function( InvitationAccepting value)?  accepting,TResult? Function( InvitationAwaiting value)?  awaiting,TResult? Function( InvitationJoined value)?  joined,TResult? Function( InvitationNotFound value)?  notFound,TResult? Function( InvitationFailure value)?  failure,}){
final _that = this;
switch (_that) {
case InvitationLoading() when loading != null:
return loading(_that);case InvitationShown() when shown != null:
return shown(_that);case InvitationAccepting() when accepting != null:
return accepting(_that);case InvitationAwaiting() when awaiting != null:
return awaiting(_that);case InvitationJoined() when joined != null:
return joined(_that);case InvitationNotFound() when notFound != null:
return notFound(_that);case InvitationFailure() when failure != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>({TResult Function()?  loading,TResult Function( InvitationView view,  AppFailure? acceptFailure)?  shown,TResult Function( InvitationView view)?  accepting,TResult Function( InvitationView view)?  awaiting,TResult Function( String? establishmentId)?  joined,TResult Function()?  notFound,TResult Function( AppFailure failure)?  failure,required TResult orElse(),}) {final _that = this;
switch (_that) {
case InvitationLoading() when loading != null:
return loading();case InvitationShown() when shown != null:
return shown(_that.view,_that.acceptFailure);case InvitationAccepting() when accepting != null:
return accepting(_that.view);case InvitationAwaiting() when awaiting != null:
return awaiting(_that.view);case InvitationJoined() when joined != null:
return joined(_that.establishmentId);case InvitationNotFound() when notFound != null:
return notFound();case InvitationFailure() when failure != null:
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

@optionalTypeArgs TResult when<TResult extends Object?>({required TResult Function()  loading,required TResult Function( InvitationView view,  AppFailure? acceptFailure)  shown,required TResult Function( InvitationView view)  accepting,required TResult Function( InvitationView view)  awaiting,required TResult Function( String? establishmentId)  joined,required TResult Function()  notFound,required TResult Function( AppFailure failure)  failure,}) {final _that = this;
switch (_that) {
case InvitationLoading():
return loading();case InvitationShown():
return shown(_that.view,_that.acceptFailure);case InvitationAccepting():
return accepting(_that.view);case InvitationAwaiting():
return awaiting(_that.view);case InvitationJoined():
return joined(_that.establishmentId);case InvitationNotFound():
return notFound();case InvitationFailure():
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>({TResult? Function()?  loading,TResult? Function( InvitationView view,  AppFailure? acceptFailure)?  shown,TResult? Function( InvitationView view)?  accepting,TResult? Function( InvitationView view)?  awaiting,TResult? Function( String? establishmentId)?  joined,TResult? Function()?  notFound,TResult? Function( AppFailure failure)?  failure,}) {final _that = this;
switch (_that) {
case InvitationLoading() when loading != null:
return loading();case InvitationShown() when shown != null:
return shown(_that.view,_that.acceptFailure);case InvitationAccepting() when accepting != null:
return accepting(_that.view);case InvitationAwaiting() when awaiting != null:
return awaiting(_that.view);case InvitationJoined() when joined != null:
return joined(_that.establishmentId);case InvitationNotFound() when notFound != null:
return notFound();case InvitationFailure() when failure != null:
return failure(_that.failure);case _:
  return null;

}
}

}

/// @nodoc


class InvitationLoading implements InvitationState {
  const InvitationLoading();
  






@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is InvitationLoading);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
    return 'InvitationState.loading()';
}


}




/// @nodoc


class InvitationShown implements InvitationState {
  const InvitationShown(this.view, {this.acceptFailure});
  

 final  InvitationView view;
 final  AppFailure? acceptFailure;

/// Create a copy of InvitationState
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$InvitationShownCopyWith<InvitationShown> get copyWith => _$InvitationShownCopyWithImpl<InvitationShown>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is InvitationShown&&(identical(other.view, view) || other.view == view)&&(identical(other.acceptFailure, acceptFailure) || other.acceptFailure == acceptFailure));
}


@override
int get hashCode {
    return Object.hash(runtimeType,view,acceptFailure);
}

@override
String toString() {
    return 'InvitationState.shown(view: $view, acceptFailure: $acceptFailure)';
}


}

/// @nodoc
abstract mixin class $InvitationShownCopyWith<$Res> implements $InvitationStateCopyWith<$Res> {
  factory $InvitationShownCopyWith(InvitationShown value, $Res Function(InvitationShown) _then) = _$InvitationShownCopyWithImpl;
@useResult
$Res call({
 InvitationView view, AppFailure? acceptFailure
});




}
/// @nodoc
class _$InvitationShownCopyWithImpl<$Res>
    implements $InvitationShownCopyWith<$Res> {
  _$InvitationShownCopyWithImpl(this._self, this._then);

  final InvitationShown _self;
  final $Res Function(InvitationShown) _then;

/// Create a copy of InvitationState
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? view = null,Object? acceptFailure = freezed,}) {
  return _then(InvitationShown(
null == view ? _self.view : view // ignore: cast_nullable_to_non_nullable
as InvitationView,acceptFailure: freezed == acceptFailure ? _self.acceptFailure : acceptFailure // ignore: cast_nullable_to_non_nullable
as AppFailure?,
  ));
}


}

/// @nodoc


class InvitationAccepting implements InvitationState {
  const InvitationAccepting(this.view);
  

 final  InvitationView view;

/// Create a copy of InvitationState
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$InvitationAcceptingCopyWith<InvitationAccepting> get copyWith => _$InvitationAcceptingCopyWithImpl<InvitationAccepting>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is InvitationAccepting&&(identical(other.view, view) || other.view == view));
}


@override
int get hashCode {
    return Object.hash(runtimeType,view);
}

@override
String toString() {
    return 'InvitationState.accepting(view: $view)';
}


}

/// @nodoc
abstract mixin class $InvitationAcceptingCopyWith<$Res> implements $InvitationStateCopyWith<$Res> {
  factory $InvitationAcceptingCopyWith(InvitationAccepting value, $Res Function(InvitationAccepting) _then) = _$InvitationAcceptingCopyWithImpl;
@useResult
$Res call({
 InvitationView view
});




}
/// @nodoc
class _$InvitationAcceptingCopyWithImpl<$Res>
    implements $InvitationAcceptingCopyWith<$Res> {
  _$InvitationAcceptingCopyWithImpl(this._self, this._then);

  final InvitationAccepting _self;
  final $Res Function(InvitationAccepting) _then;

/// Create a copy of InvitationState
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? view = null,}) {
  return _then(InvitationAccepting(
null == view ? _self.view : view // ignore: cast_nullable_to_non_nullable
as InvitationView,
  ));
}


}

/// @nodoc


class InvitationAwaiting implements InvitationState {
  const InvitationAwaiting(this.view);
  

 final  InvitationView view;

/// Create a copy of InvitationState
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$InvitationAwaitingCopyWith<InvitationAwaiting> get copyWith => _$InvitationAwaitingCopyWithImpl<InvitationAwaiting>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is InvitationAwaiting&&(identical(other.view, view) || other.view == view));
}


@override
int get hashCode {
    return Object.hash(runtimeType,view);
}

@override
String toString() {
    return 'InvitationState.awaiting(view: $view)';
}


}

/// @nodoc
abstract mixin class $InvitationAwaitingCopyWith<$Res> implements $InvitationStateCopyWith<$Res> {
  factory $InvitationAwaitingCopyWith(InvitationAwaiting value, $Res Function(InvitationAwaiting) _then) = _$InvitationAwaitingCopyWithImpl;
@useResult
$Res call({
 InvitationView view
});




}
/// @nodoc
class _$InvitationAwaitingCopyWithImpl<$Res>
    implements $InvitationAwaitingCopyWith<$Res> {
  _$InvitationAwaitingCopyWithImpl(this._self, this._then);

  final InvitationAwaiting _self;
  final $Res Function(InvitationAwaiting) _then;

/// Create a copy of InvitationState
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? view = null,}) {
  return _then(InvitationAwaiting(
null == view ? _self.view : view // ignore: cast_nullable_to_non_nullable
as InvitationView,
  ));
}


}

/// @nodoc


class InvitationJoined implements InvitationState {
  const InvitationJoined(this.establishmentId);
  

 final  String? establishmentId;

/// Create a copy of InvitationState
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$InvitationJoinedCopyWith<InvitationJoined> get copyWith => _$InvitationJoinedCopyWithImpl<InvitationJoined>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is InvitationJoined&&(identical(other.establishmentId, establishmentId) || other.establishmentId == establishmentId));
}


@override
int get hashCode {
    return Object.hash(runtimeType,establishmentId);
}

@override
String toString() {
    return 'InvitationState.joined(establishmentId: $establishmentId)';
}


}

/// @nodoc
abstract mixin class $InvitationJoinedCopyWith<$Res> implements $InvitationStateCopyWith<$Res> {
  factory $InvitationJoinedCopyWith(InvitationJoined value, $Res Function(InvitationJoined) _then) = _$InvitationJoinedCopyWithImpl;
@useResult
$Res call({
 String? establishmentId
});




}
/// @nodoc
class _$InvitationJoinedCopyWithImpl<$Res>
    implements $InvitationJoinedCopyWith<$Res> {
  _$InvitationJoinedCopyWithImpl(this._self, this._then);

  final InvitationJoined _self;
  final $Res Function(InvitationJoined) _then;

/// Create a copy of InvitationState
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? establishmentId = freezed,}) {
  return _then(InvitationJoined(
freezed == establishmentId ? _self.establishmentId : establishmentId // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}


}

/// @nodoc


class InvitationNotFound implements InvitationState {
  const InvitationNotFound();
  






@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is InvitationNotFound);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
    return 'InvitationState.notFound()';
}


}




/// @nodoc


class InvitationFailure implements InvitationState {
  const InvitationFailure(this.failure);
  

 final  AppFailure failure;

/// Create a copy of InvitationState
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$InvitationFailureCopyWith<InvitationFailure> get copyWith => _$InvitationFailureCopyWithImpl<InvitationFailure>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is InvitationFailure&&(identical(other.failure, failure) || other.failure == failure));
}


@override
int get hashCode {
    return Object.hash(runtimeType,failure);
}

@override
String toString() {
    return 'InvitationState.failure(failure: $failure)';
}


}

/// @nodoc
abstract mixin class $InvitationFailureCopyWith<$Res> implements $InvitationStateCopyWith<$Res> {
  factory $InvitationFailureCopyWith(InvitationFailure value, $Res Function(InvitationFailure) _then) = _$InvitationFailureCopyWithImpl;
@useResult
$Res call({
 AppFailure failure
});




}
/// @nodoc
class _$InvitationFailureCopyWithImpl<$Res>
    implements $InvitationFailureCopyWith<$Res> {
  _$InvitationFailureCopyWithImpl(this._self, this._then);

  final InvitationFailure _self;
  final $Res Function(InvitationFailure) _then;

/// Create a copy of InvitationState
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? failure = null,}) {
  return _then(InvitationFailure(
null == failure ? _self.failure : failure // ignore: cast_nullable_to_non_nullable
as AppFailure,
  ));
}


}

// dart format on
