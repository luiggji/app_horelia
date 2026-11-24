// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'delete_confirmation_state.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$DeleteConfirmationState {





@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is DeleteConfirmationState);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
    return 'DeleteConfirmationState()';
}


}

/// @nodoc
class $DeleteConfirmationStateCopyWith<$Res>  {
$DeleteConfirmationStateCopyWith(DeleteConfirmationState _, $Res Function(DeleteConfirmationState) __);
}


/// Adds pattern-matching-related methods to [DeleteConfirmationState].
extension DeleteConfirmationStatePatterns on DeleteConfirmationState {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>({TResult Function( DeleteConfirmationSending value)?  sending,TResult Function( DeleteConfirmationTyping value)?  typing,TResult Function( DeleteConfirmationFailure value)?  failure,TResult Function( DeleteConfirmationDeleting value)?  deleting,TResult Function( DeleteConfirmationWrongCode value)?  wrongCode,TResult Function( DeleteConfirmationCodeExpired value)?  codeExpired,TResult Function( DeleteConfirmationRefused value)?  refused,TResult Function( DeleteConfirmationDeleteFailed value)?  deleteFailed,TResult Function( DeleteConfirmationDone value)?  done,required TResult orElse(),}){
final _that = this;
switch (_that) {
case DeleteConfirmationSending() when sending != null:
return sending(_that);case DeleteConfirmationTyping() when typing != null:
return typing(_that);case DeleteConfirmationFailure() when failure != null:
return failure(_that);case DeleteConfirmationDeleting() when deleting != null:
return deleting(_that);case DeleteConfirmationWrongCode() when wrongCode != null:
return wrongCode(_that);case DeleteConfirmationCodeExpired() when codeExpired != null:
return codeExpired(_that);case DeleteConfirmationRefused() when refused != null:
return refused(_that);case DeleteConfirmationDeleteFailed() when deleteFailed != null:
return deleteFailed(_that);case DeleteConfirmationDone() when done != null:
return done(_that);case _:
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

@optionalTypeArgs TResult map<TResult extends Object?>({required TResult Function( DeleteConfirmationSending value)  sending,required TResult Function( DeleteConfirmationTyping value)  typing,required TResult Function( DeleteConfirmationFailure value)  failure,required TResult Function( DeleteConfirmationDeleting value)  deleting,required TResult Function( DeleteConfirmationWrongCode value)  wrongCode,required TResult Function( DeleteConfirmationCodeExpired value)  codeExpired,required TResult Function( DeleteConfirmationRefused value)  refused,required TResult Function( DeleteConfirmationDeleteFailed value)  deleteFailed,required TResult Function( DeleteConfirmationDone value)  done,}){
final _that = this;
switch (_that) {
case DeleteConfirmationSending():
return sending(_that);case DeleteConfirmationTyping():
return typing(_that);case DeleteConfirmationFailure():
return failure(_that);case DeleteConfirmationDeleting():
return deleting(_that);case DeleteConfirmationWrongCode():
return wrongCode(_that);case DeleteConfirmationCodeExpired():
return codeExpired(_that);case DeleteConfirmationRefused():
return refused(_that);case DeleteConfirmationDeleteFailed():
return deleteFailed(_that);case DeleteConfirmationDone():
return done(_that);}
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>({TResult? Function( DeleteConfirmationSending value)?  sending,TResult? Function( DeleteConfirmationTyping value)?  typing,TResult? Function( DeleteConfirmationFailure value)?  failure,TResult? Function( DeleteConfirmationDeleting value)?  deleting,TResult? Function( DeleteConfirmationWrongCode value)?  wrongCode,TResult? Function( DeleteConfirmationCodeExpired value)?  codeExpired,TResult? Function( DeleteConfirmationRefused value)?  refused,TResult? Function( DeleteConfirmationDeleteFailed value)?  deleteFailed,TResult? Function( DeleteConfirmationDone value)?  done,}){
final _that = this;
switch (_that) {
case DeleteConfirmationSending() when sending != null:
return sending(_that);case DeleteConfirmationTyping() when typing != null:
return typing(_that);case DeleteConfirmationFailure() when failure != null:
return failure(_that);case DeleteConfirmationDeleting() when deleting != null:
return deleting(_that);case DeleteConfirmationWrongCode() when wrongCode != null:
return wrongCode(_that);case DeleteConfirmationCodeExpired() when codeExpired != null:
return codeExpired(_that);case DeleteConfirmationRefused() when refused != null:
return refused(_that);case DeleteConfirmationDeleteFailed() when deleteFailed != null:
return deleteFailed(_that);case DeleteConfirmationDone() when done != null:
return done(_that);case _:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>({TResult Function()?  sending,TResult Function( int secondsToResend)?  typing,TResult Function( AppFailure failure,  int secondsToResend)?  failure,TResult Function( int secondsToResend)?  deleting,TResult Function( int secondsToResend)?  wrongCode,TResult Function( int secondsToResend)?  codeExpired,TResult Function()?  refused,TResult Function( AppFailure failure,  int secondsToResend)?  deleteFailed,TResult Function( AccountDeletion deletion)?  done,required TResult orElse(),}) {final _that = this;
switch (_that) {
case DeleteConfirmationSending() when sending != null:
return sending();case DeleteConfirmationTyping() when typing != null:
return typing(_that.secondsToResend);case DeleteConfirmationFailure() when failure != null:
return failure(_that.failure,_that.secondsToResend);case DeleteConfirmationDeleting() when deleting != null:
return deleting(_that.secondsToResend);case DeleteConfirmationWrongCode() when wrongCode != null:
return wrongCode(_that.secondsToResend);case DeleteConfirmationCodeExpired() when codeExpired != null:
return codeExpired(_that.secondsToResend);case DeleteConfirmationRefused() when refused != null:
return refused();case DeleteConfirmationDeleteFailed() when deleteFailed != null:
return deleteFailed(_that.failure,_that.secondsToResend);case DeleteConfirmationDone() when done != null:
return done(_that.deletion);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>({required TResult Function()  sending,required TResult Function( int secondsToResend)  typing,required TResult Function( AppFailure failure,  int secondsToResend)  failure,required TResult Function( int secondsToResend)  deleting,required TResult Function( int secondsToResend)  wrongCode,required TResult Function( int secondsToResend)  codeExpired,required TResult Function()  refused,required TResult Function( AppFailure failure,  int secondsToResend)  deleteFailed,required TResult Function( AccountDeletion deletion)  done,}) {final _that = this;
switch (_that) {
case DeleteConfirmationSending():
return sending();case DeleteConfirmationTyping():
return typing(_that.secondsToResend);case DeleteConfirmationFailure():
return failure(_that.failure,_that.secondsToResend);case DeleteConfirmationDeleting():
return deleting(_that.secondsToResend);case DeleteConfirmationWrongCode():
return wrongCode(_that.secondsToResend);case DeleteConfirmationCodeExpired():
return codeExpired(_that.secondsToResend);case DeleteConfirmationRefused():
return refused();case DeleteConfirmationDeleteFailed():
return deleteFailed(_that.failure,_that.secondsToResend);case DeleteConfirmationDone():
return done(_that.deletion);}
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>({TResult? Function()?  sending,TResult? Function( int secondsToResend)?  typing,TResult? Function( AppFailure failure,  int secondsToResend)?  failure,TResult? Function( int secondsToResend)?  deleting,TResult? Function( int secondsToResend)?  wrongCode,TResult? Function( int secondsToResend)?  codeExpired,TResult? Function()?  refused,TResult? Function( AppFailure failure,  int secondsToResend)?  deleteFailed,TResult? Function( AccountDeletion deletion)?  done,}) {final _that = this;
switch (_that) {
case DeleteConfirmationSending() when sending != null:
return sending();case DeleteConfirmationTyping() when typing != null:
return typing(_that.secondsToResend);case DeleteConfirmationFailure() when failure != null:
return failure(_that.failure,_that.secondsToResend);case DeleteConfirmationDeleting() when deleting != null:
return deleting(_that.secondsToResend);case DeleteConfirmationWrongCode() when wrongCode != null:
return wrongCode(_that.secondsToResend);case DeleteConfirmationCodeExpired() when codeExpired != null:
return codeExpired(_that.secondsToResend);case DeleteConfirmationRefused() when refused != null:
return refused();case DeleteConfirmationDeleteFailed() when deleteFailed != null:
return deleteFailed(_that.failure,_that.secondsToResend);case DeleteConfirmationDone() when done != null:
return done(_that.deletion);case _:
  return null;

}
}

}

/// @nodoc


class DeleteConfirmationSending implements DeleteConfirmationState {
  const DeleteConfirmationSending();
  






@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is DeleteConfirmationSending);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
    return 'DeleteConfirmationState.sending()';
}


}




/// @nodoc


class DeleteConfirmationTyping implements DeleteConfirmationState {
  const DeleteConfirmationTyping({required this.secondsToResend});
  

 final  int secondsToResend;

/// Create a copy of DeleteConfirmationState
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$DeleteConfirmationTypingCopyWith<DeleteConfirmationTyping> get copyWith => _$DeleteConfirmationTypingCopyWithImpl<DeleteConfirmationTyping>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is DeleteConfirmationTyping&&(identical(other.secondsToResend, secondsToResend) || other.secondsToResend == secondsToResend));
}


@override
int get hashCode {
    return Object.hash(runtimeType,secondsToResend);
}

@override
String toString() {
    return 'DeleteConfirmationState.typing(secondsToResend: $secondsToResend)';
}


}

/// @nodoc
abstract mixin class $DeleteConfirmationTypingCopyWith<$Res> implements $DeleteConfirmationStateCopyWith<$Res> {
  factory $DeleteConfirmationTypingCopyWith(DeleteConfirmationTyping value, $Res Function(DeleteConfirmationTyping) _then) = _$DeleteConfirmationTypingCopyWithImpl;
@useResult
$Res call({
 int secondsToResend
});




}
/// @nodoc
class _$DeleteConfirmationTypingCopyWithImpl<$Res>
    implements $DeleteConfirmationTypingCopyWith<$Res> {
  _$DeleteConfirmationTypingCopyWithImpl(this._self, this._then);

  final DeleteConfirmationTyping _self;
  final $Res Function(DeleteConfirmationTyping) _then;

/// Create a copy of DeleteConfirmationState
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? secondsToResend = null,}) {
  return _then(DeleteConfirmationTyping(
secondsToResend: null == secondsToResend ? _self.secondsToResend : secondsToResend // ignore: cast_nullable_to_non_nullable
as int,
  ));
}


}

/// @nodoc


class DeleteConfirmationFailure implements DeleteConfirmationState {
  const DeleteConfirmationFailure({required this.failure, required this.secondsToResend});
  

 final  AppFailure failure;
 final  int secondsToResend;

/// Create a copy of DeleteConfirmationState
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$DeleteConfirmationFailureCopyWith<DeleteConfirmationFailure> get copyWith => _$DeleteConfirmationFailureCopyWithImpl<DeleteConfirmationFailure>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is DeleteConfirmationFailure&&(identical(other.failure, failure) || other.failure == failure)&&(identical(other.secondsToResend, secondsToResend) || other.secondsToResend == secondsToResend));
}


@override
int get hashCode {
    return Object.hash(runtimeType,failure,secondsToResend);
}

@override
String toString() {
    return 'DeleteConfirmationState.failure(failure: $failure, secondsToResend: $secondsToResend)';
}


}

/// @nodoc
abstract mixin class $DeleteConfirmationFailureCopyWith<$Res> implements $DeleteConfirmationStateCopyWith<$Res> {
  factory $DeleteConfirmationFailureCopyWith(DeleteConfirmationFailure value, $Res Function(DeleteConfirmationFailure) _then) = _$DeleteConfirmationFailureCopyWithImpl;
@useResult
$Res call({
 AppFailure failure, int secondsToResend
});




}
/// @nodoc
class _$DeleteConfirmationFailureCopyWithImpl<$Res>
    implements $DeleteConfirmationFailureCopyWith<$Res> {
  _$DeleteConfirmationFailureCopyWithImpl(this._self, this._then);

  final DeleteConfirmationFailure _self;
  final $Res Function(DeleteConfirmationFailure) _then;

/// Create a copy of DeleteConfirmationState
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? failure = null,Object? secondsToResend = null,}) {
  return _then(DeleteConfirmationFailure(
failure: null == failure ? _self.failure : failure // ignore: cast_nullable_to_non_nullable
as AppFailure,secondsToResend: null == secondsToResend ? _self.secondsToResend : secondsToResend // ignore: cast_nullable_to_non_nullable
as int,
  ));
}


}

/// @nodoc


class DeleteConfirmationDeleting implements DeleteConfirmationState {
  const DeleteConfirmationDeleting({required this.secondsToResend});
  

 final  int secondsToResend;

/// Create a copy of DeleteConfirmationState
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$DeleteConfirmationDeletingCopyWith<DeleteConfirmationDeleting> get copyWith => _$DeleteConfirmationDeletingCopyWithImpl<DeleteConfirmationDeleting>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is DeleteConfirmationDeleting&&(identical(other.secondsToResend, secondsToResend) || other.secondsToResend == secondsToResend));
}


@override
int get hashCode {
    return Object.hash(runtimeType,secondsToResend);
}

@override
String toString() {
    return 'DeleteConfirmationState.deleting(secondsToResend: $secondsToResend)';
}


}

/// @nodoc
abstract mixin class $DeleteConfirmationDeletingCopyWith<$Res> implements $DeleteConfirmationStateCopyWith<$Res> {
  factory $DeleteConfirmationDeletingCopyWith(DeleteConfirmationDeleting value, $Res Function(DeleteConfirmationDeleting) _then) = _$DeleteConfirmationDeletingCopyWithImpl;
@useResult
$Res call({
 int secondsToResend
});




}
/// @nodoc
class _$DeleteConfirmationDeletingCopyWithImpl<$Res>
    implements $DeleteConfirmationDeletingCopyWith<$Res> {
  _$DeleteConfirmationDeletingCopyWithImpl(this._self, this._then);

  final DeleteConfirmationDeleting _self;
  final $Res Function(DeleteConfirmationDeleting) _then;

/// Create a copy of DeleteConfirmationState
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? secondsToResend = null,}) {
  return _then(DeleteConfirmationDeleting(
secondsToResend: null == secondsToResend ? _self.secondsToResend : secondsToResend // ignore: cast_nullable_to_non_nullable
as int,
  ));
}


}

/// @nodoc


class DeleteConfirmationWrongCode implements DeleteConfirmationState {
  const DeleteConfirmationWrongCode({required this.secondsToResend});
  

 final  int secondsToResend;

/// Create a copy of DeleteConfirmationState
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$DeleteConfirmationWrongCodeCopyWith<DeleteConfirmationWrongCode> get copyWith => _$DeleteConfirmationWrongCodeCopyWithImpl<DeleteConfirmationWrongCode>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is DeleteConfirmationWrongCode&&(identical(other.secondsToResend, secondsToResend) || other.secondsToResend == secondsToResend));
}


@override
int get hashCode {
    return Object.hash(runtimeType,secondsToResend);
}

@override
String toString() {
    return 'DeleteConfirmationState.wrongCode(secondsToResend: $secondsToResend)';
}


}

/// @nodoc
abstract mixin class $DeleteConfirmationWrongCodeCopyWith<$Res> implements $DeleteConfirmationStateCopyWith<$Res> {
  factory $DeleteConfirmationWrongCodeCopyWith(DeleteConfirmationWrongCode value, $Res Function(DeleteConfirmationWrongCode) _then) = _$DeleteConfirmationWrongCodeCopyWithImpl;
@useResult
$Res call({
 int secondsToResend
});




}
/// @nodoc
class _$DeleteConfirmationWrongCodeCopyWithImpl<$Res>
    implements $DeleteConfirmationWrongCodeCopyWith<$Res> {
  _$DeleteConfirmationWrongCodeCopyWithImpl(this._self, this._then);

  final DeleteConfirmationWrongCode _self;
  final $Res Function(DeleteConfirmationWrongCode) _then;

/// Create a copy of DeleteConfirmationState
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? secondsToResend = null,}) {
  return _then(DeleteConfirmationWrongCode(
secondsToResend: null == secondsToResend ? _self.secondsToResend : secondsToResend // ignore: cast_nullable_to_non_nullable
as int,
  ));
}


}

/// @nodoc


class DeleteConfirmationCodeExpired implements DeleteConfirmationState {
  const DeleteConfirmationCodeExpired({required this.secondsToResend});
  

 final  int secondsToResend;

/// Create a copy of DeleteConfirmationState
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$DeleteConfirmationCodeExpiredCopyWith<DeleteConfirmationCodeExpired> get copyWith => _$DeleteConfirmationCodeExpiredCopyWithImpl<DeleteConfirmationCodeExpired>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is DeleteConfirmationCodeExpired&&(identical(other.secondsToResend, secondsToResend) || other.secondsToResend == secondsToResend));
}


@override
int get hashCode {
    return Object.hash(runtimeType,secondsToResend);
}

@override
String toString() {
    return 'DeleteConfirmationState.codeExpired(secondsToResend: $secondsToResend)';
}


}

/// @nodoc
abstract mixin class $DeleteConfirmationCodeExpiredCopyWith<$Res> implements $DeleteConfirmationStateCopyWith<$Res> {
  factory $DeleteConfirmationCodeExpiredCopyWith(DeleteConfirmationCodeExpired value, $Res Function(DeleteConfirmationCodeExpired) _then) = _$DeleteConfirmationCodeExpiredCopyWithImpl;
@useResult
$Res call({
 int secondsToResend
});




}
/// @nodoc
class _$DeleteConfirmationCodeExpiredCopyWithImpl<$Res>
    implements $DeleteConfirmationCodeExpiredCopyWith<$Res> {
  _$DeleteConfirmationCodeExpiredCopyWithImpl(this._self, this._then);

  final DeleteConfirmationCodeExpired _self;
  final $Res Function(DeleteConfirmationCodeExpired) _then;

/// Create a copy of DeleteConfirmationState
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? secondsToResend = null,}) {
  return _then(DeleteConfirmationCodeExpired(
secondsToResend: null == secondsToResend ? _self.secondsToResend : secondsToResend // ignore: cast_nullable_to_non_nullable
as int,
  ));
}


}

/// @nodoc


class DeleteConfirmationRefused implements DeleteConfirmationState {
  const DeleteConfirmationRefused();
  






@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is DeleteConfirmationRefused);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
    return 'DeleteConfirmationState.refused()';
}


}




/// @nodoc


class DeleteConfirmationDeleteFailed implements DeleteConfirmationState {
  const DeleteConfirmationDeleteFailed({required this.failure, required this.secondsToResend});
  

 final  AppFailure failure;
 final  int secondsToResend;

/// Create a copy of DeleteConfirmationState
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$DeleteConfirmationDeleteFailedCopyWith<DeleteConfirmationDeleteFailed> get copyWith => _$DeleteConfirmationDeleteFailedCopyWithImpl<DeleteConfirmationDeleteFailed>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is DeleteConfirmationDeleteFailed&&(identical(other.failure, failure) || other.failure == failure)&&(identical(other.secondsToResend, secondsToResend) || other.secondsToResend == secondsToResend));
}


@override
int get hashCode {
    return Object.hash(runtimeType,failure,secondsToResend);
}

@override
String toString() {
    return 'DeleteConfirmationState.deleteFailed(failure: $failure, secondsToResend: $secondsToResend)';
}


}

/// @nodoc
abstract mixin class $DeleteConfirmationDeleteFailedCopyWith<$Res> implements $DeleteConfirmationStateCopyWith<$Res> {
  factory $DeleteConfirmationDeleteFailedCopyWith(DeleteConfirmationDeleteFailed value, $Res Function(DeleteConfirmationDeleteFailed) _then) = _$DeleteConfirmationDeleteFailedCopyWithImpl;
@useResult
$Res call({
 AppFailure failure, int secondsToResend
});




}
/// @nodoc
class _$DeleteConfirmationDeleteFailedCopyWithImpl<$Res>
    implements $DeleteConfirmationDeleteFailedCopyWith<$Res> {
  _$DeleteConfirmationDeleteFailedCopyWithImpl(this._self, this._then);

  final DeleteConfirmationDeleteFailed _self;
  final $Res Function(DeleteConfirmationDeleteFailed) _then;

/// Create a copy of DeleteConfirmationState
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? failure = null,Object? secondsToResend = null,}) {
  return _then(DeleteConfirmationDeleteFailed(
failure: null == failure ? _self.failure : failure // ignore: cast_nullable_to_non_nullable
as AppFailure,secondsToResend: null == secondsToResend ? _self.secondsToResend : secondsToResend // ignore: cast_nullable_to_non_nullable
as int,
  ));
}


}

/// @nodoc


class DeleteConfirmationDone implements DeleteConfirmationState {
  const DeleteConfirmationDone(this.deletion);
  

 final  AccountDeletion deletion;

/// Create a copy of DeleteConfirmationState
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$DeleteConfirmationDoneCopyWith<DeleteConfirmationDone> get copyWith => _$DeleteConfirmationDoneCopyWithImpl<DeleteConfirmationDone>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is DeleteConfirmationDone&&(identical(other.deletion, deletion) || other.deletion == deletion));
}


@override
int get hashCode {
    return Object.hash(runtimeType,deletion);
}

@override
String toString() {
    return 'DeleteConfirmationState.done(deletion: $deletion)';
}


}

/// @nodoc
abstract mixin class $DeleteConfirmationDoneCopyWith<$Res> implements $DeleteConfirmationStateCopyWith<$Res> {
  factory $DeleteConfirmationDoneCopyWith(DeleteConfirmationDone value, $Res Function(DeleteConfirmationDone) _then) = _$DeleteConfirmationDoneCopyWithImpl;
@useResult
$Res call({
 AccountDeletion deletion
});




}
/// @nodoc
class _$DeleteConfirmationDoneCopyWithImpl<$Res>
    implements $DeleteConfirmationDoneCopyWith<$Res> {
  _$DeleteConfirmationDoneCopyWithImpl(this._self, this._then);

  final DeleteConfirmationDone _self;
  final $Res Function(DeleteConfirmationDone) _then;

/// Create a copy of DeleteConfirmationState
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? deletion = null,}) {
  return _then(DeleteConfirmationDone(
null == deletion ? _self.deletion : deletion // ignore: cast_nullable_to_non_nullable
as AccountDeletion,
  ));
}


}

// dart format on
