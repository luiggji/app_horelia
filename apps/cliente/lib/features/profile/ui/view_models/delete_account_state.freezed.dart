// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'delete_account_state.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$DeleteAccountState {





@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is DeleteAccountState);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
    return 'DeleteAccountState()';
}


}

/// @nodoc
class $DeleteAccountStateCopyWith<$Res>  {
$DeleteAccountStateCopyWith(DeleteAccountState _, $Res Function(DeleteAccountState) __);
}


/// Adds pattern-matching-related methods to [DeleteAccountState].
extension DeleteAccountStatePatterns on DeleteAccountState {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>({TResult Function( DeleteAccountInitial value)?  initial,TResult Function( DeleteAccountLoading value)?  loading,TResult Function( DeleteAccountReady value)?  ready,TResult Function( DeleteAccountBlocked value)?  blocked,TResult Function( DeleteAccountFailure value)?  failure,TResult Function( DeleteAccountDeleted value)?  deleted,required TResult orElse(),}){
final _that = this;
switch (_that) {
case DeleteAccountInitial() when initial != null:
return initial(_that);case DeleteAccountLoading() when loading != null:
return loading(_that);case DeleteAccountReady() when ready != null:
return ready(_that);case DeleteAccountBlocked() when blocked != null:
return blocked(_that);case DeleteAccountFailure() when failure != null:
return failure(_that);case DeleteAccountDeleted() when deleted != null:
return deleted(_that);case _:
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

@optionalTypeArgs TResult map<TResult extends Object?>({required TResult Function( DeleteAccountInitial value)  initial,required TResult Function( DeleteAccountLoading value)  loading,required TResult Function( DeleteAccountReady value)  ready,required TResult Function( DeleteAccountBlocked value)  blocked,required TResult Function( DeleteAccountFailure value)  failure,required TResult Function( DeleteAccountDeleted value)  deleted,}){
final _that = this;
switch (_that) {
case DeleteAccountInitial():
return initial(_that);case DeleteAccountLoading():
return loading(_that);case DeleteAccountReady():
return ready(_that);case DeleteAccountBlocked():
return blocked(_that);case DeleteAccountFailure():
return failure(_that);case DeleteAccountDeleted():
return deleted(_that);}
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>({TResult? Function( DeleteAccountInitial value)?  initial,TResult? Function( DeleteAccountLoading value)?  loading,TResult? Function( DeleteAccountReady value)?  ready,TResult? Function( DeleteAccountBlocked value)?  blocked,TResult? Function( DeleteAccountFailure value)?  failure,TResult? Function( DeleteAccountDeleted value)?  deleted,}){
final _that = this;
switch (_that) {
case DeleteAccountInitial() when initial != null:
return initial(_that);case DeleteAccountLoading() when loading != null:
return loading(_that);case DeleteAccountReady() when ready != null:
return ready(_that);case DeleteAccountBlocked() when blocked != null:
return blocked(_that);case DeleteAccountFailure() when failure != null:
return failure(_that);case DeleteAccountDeleted() when deleted != null:
return deleted(_that);case _:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>({TResult Function()?  initial,TResult Function()?  loading,TResult Function( AccountDeletionSummary summary)?  ready,TResult Function( AccountDeletionSummary summary)?  blocked,TResult Function( AppFailure failure)?  failure,TResult Function()?  deleted,required TResult orElse(),}) {final _that = this;
switch (_that) {
case DeleteAccountInitial() when initial != null:
return initial();case DeleteAccountLoading() when loading != null:
return loading();case DeleteAccountReady() when ready != null:
return ready(_that.summary);case DeleteAccountBlocked() when blocked != null:
return blocked(_that.summary);case DeleteAccountFailure() when failure != null:
return failure(_that.failure);case DeleteAccountDeleted() when deleted != null:
return deleted();case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>({required TResult Function()  initial,required TResult Function()  loading,required TResult Function( AccountDeletionSummary summary)  ready,required TResult Function( AccountDeletionSummary summary)  blocked,required TResult Function( AppFailure failure)  failure,required TResult Function()  deleted,}) {final _that = this;
switch (_that) {
case DeleteAccountInitial():
return initial();case DeleteAccountLoading():
return loading();case DeleteAccountReady():
return ready(_that.summary);case DeleteAccountBlocked():
return blocked(_that.summary);case DeleteAccountFailure():
return failure(_that.failure);case DeleteAccountDeleted():
return deleted();}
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>({TResult? Function()?  initial,TResult? Function()?  loading,TResult? Function( AccountDeletionSummary summary)?  ready,TResult? Function( AccountDeletionSummary summary)?  blocked,TResult? Function( AppFailure failure)?  failure,TResult? Function()?  deleted,}) {final _that = this;
switch (_that) {
case DeleteAccountInitial() when initial != null:
return initial();case DeleteAccountLoading() when loading != null:
return loading();case DeleteAccountReady() when ready != null:
return ready(_that.summary);case DeleteAccountBlocked() when blocked != null:
return blocked(_that.summary);case DeleteAccountFailure() when failure != null:
return failure(_that.failure);case DeleteAccountDeleted() when deleted != null:
return deleted();case _:
  return null;

}
}

}

/// @nodoc


class DeleteAccountInitial implements DeleteAccountState {
  const DeleteAccountInitial();
  






@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is DeleteAccountInitial);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
    return 'DeleteAccountState.initial()';
}


}




/// @nodoc


class DeleteAccountLoading implements DeleteAccountState {
  const DeleteAccountLoading();
  






@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is DeleteAccountLoading);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
    return 'DeleteAccountState.loading()';
}


}




/// @nodoc


class DeleteAccountReady implements DeleteAccountState {
  const DeleteAccountReady(this.summary);
  

 final  AccountDeletionSummary summary;

/// Create a copy of DeleteAccountState
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$DeleteAccountReadyCopyWith<DeleteAccountReady> get copyWith => _$DeleteAccountReadyCopyWithImpl<DeleteAccountReady>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is DeleteAccountReady&&(identical(other.summary, summary) || other.summary == summary));
}


@override
int get hashCode {
    return Object.hash(runtimeType,summary);
}

@override
String toString() {
    return 'DeleteAccountState.ready(summary: $summary)';
}


}

/// @nodoc
abstract mixin class $DeleteAccountReadyCopyWith<$Res> implements $DeleteAccountStateCopyWith<$Res> {
  factory $DeleteAccountReadyCopyWith(DeleteAccountReady value, $Res Function(DeleteAccountReady) _then) = _$DeleteAccountReadyCopyWithImpl;
@useResult
$Res call({
 AccountDeletionSummary summary
});


$AccountDeletionSummaryCopyWith<$Res> get summary;

}
/// @nodoc
class _$DeleteAccountReadyCopyWithImpl<$Res>
    implements $DeleteAccountReadyCopyWith<$Res> {
  _$DeleteAccountReadyCopyWithImpl(this._self, this._then);

  final DeleteAccountReady _self;
  final $Res Function(DeleteAccountReady) _then;

/// Create a copy of DeleteAccountState
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? summary = null,}) {
  return _then(DeleteAccountReady(
null == summary ? _self.summary : summary // ignore: cast_nullable_to_non_nullable
as AccountDeletionSummary,
  ));
}

/// Create a copy of DeleteAccountState
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$AccountDeletionSummaryCopyWith<$Res> get summary {
  
  return $AccountDeletionSummaryCopyWith<$Res>(_self.summary, (value) {
    return _then(_self.copyWith(summary: value));
  });
}
}

/// @nodoc


class DeleteAccountBlocked implements DeleteAccountState {
  const DeleteAccountBlocked(this.summary);
  

 final  AccountDeletionSummary summary;

/// Create a copy of DeleteAccountState
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$DeleteAccountBlockedCopyWith<DeleteAccountBlocked> get copyWith => _$DeleteAccountBlockedCopyWithImpl<DeleteAccountBlocked>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is DeleteAccountBlocked&&(identical(other.summary, summary) || other.summary == summary));
}


@override
int get hashCode {
    return Object.hash(runtimeType,summary);
}

@override
String toString() {
    return 'DeleteAccountState.blocked(summary: $summary)';
}


}

/// @nodoc
abstract mixin class $DeleteAccountBlockedCopyWith<$Res> implements $DeleteAccountStateCopyWith<$Res> {
  factory $DeleteAccountBlockedCopyWith(DeleteAccountBlocked value, $Res Function(DeleteAccountBlocked) _then) = _$DeleteAccountBlockedCopyWithImpl;
@useResult
$Res call({
 AccountDeletionSummary summary
});


$AccountDeletionSummaryCopyWith<$Res> get summary;

}
/// @nodoc
class _$DeleteAccountBlockedCopyWithImpl<$Res>
    implements $DeleteAccountBlockedCopyWith<$Res> {
  _$DeleteAccountBlockedCopyWithImpl(this._self, this._then);

  final DeleteAccountBlocked _self;
  final $Res Function(DeleteAccountBlocked) _then;

/// Create a copy of DeleteAccountState
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? summary = null,}) {
  return _then(DeleteAccountBlocked(
null == summary ? _self.summary : summary // ignore: cast_nullable_to_non_nullable
as AccountDeletionSummary,
  ));
}

/// Create a copy of DeleteAccountState
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$AccountDeletionSummaryCopyWith<$Res> get summary {
  
  return $AccountDeletionSummaryCopyWith<$Res>(_self.summary, (value) {
    return _then(_self.copyWith(summary: value));
  });
}
}

/// @nodoc


class DeleteAccountFailure implements DeleteAccountState {
  const DeleteAccountFailure(this.failure);
  

 final  AppFailure failure;

/// Create a copy of DeleteAccountState
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$DeleteAccountFailureCopyWith<DeleteAccountFailure> get copyWith => _$DeleteAccountFailureCopyWithImpl<DeleteAccountFailure>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is DeleteAccountFailure&&(identical(other.failure, failure) || other.failure == failure));
}


@override
int get hashCode {
    return Object.hash(runtimeType,failure);
}

@override
String toString() {
    return 'DeleteAccountState.failure(failure: $failure)';
}


}

/// @nodoc
abstract mixin class $DeleteAccountFailureCopyWith<$Res> implements $DeleteAccountStateCopyWith<$Res> {
  factory $DeleteAccountFailureCopyWith(DeleteAccountFailure value, $Res Function(DeleteAccountFailure) _then) = _$DeleteAccountFailureCopyWithImpl;
@useResult
$Res call({
 AppFailure failure
});




}
/// @nodoc
class _$DeleteAccountFailureCopyWithImpl<$Res>
    implements $DeleteAccountFailureCopyWith<$Res> {
  _$DeleteAccountFailureCopyWithImpl(this._self, this._then);

  final DeleteAccountFailure _self;
  final $Res Function(DeleteAccountFailure) _then;

/// Create a copy of DeleteAccountState
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? failure = null,}) {
  return _then(DeleteAccountFailure(
null == failure ? _self.failure : failure // ignore: cast_nullable_to_non_nullable
as AppFailure,
  ));
}


}

/// @nodoc


class DeleteAccountDeleted implements DeleteAccountState {
  const DeleteAccountDeleted();
  






@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is DeleteAccountDeleted);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
    return 'DeleteAccountState.deleted()';
}


}




// dart format on
