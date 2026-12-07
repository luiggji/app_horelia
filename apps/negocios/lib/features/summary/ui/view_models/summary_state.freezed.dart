// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'summary_state.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$SummaryState {





@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is SummaryState);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
    return 'SummaryState()';
}


}

/// @nodoc
class $SummaryStateCopyWith<$Res>  {
$SummaryStateCopyWith(SummaryState _, $Res Function(SummaryState) __);
}


/// Adds pattern-matching-related methods to [SummaryState].
extension SummaryStatePatterns on SummaryState {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>({TResult Function( SummaryLoading value)?  loading,TResult Function( SummaryReady value)?  ready,TResult Function( SummaryOwnerOnly value)?  ownerOnly,TResult Function( SummaryFailure value)?  failure,required TResult orElse(),}){
final _that = this;
switch (_that) {
case SummaryLoading() when loading != null:
return loading(_that);case SummaryReady() when ready != null:
return ready(_that);case SummaryOwnerOnly() when ownerOnly != null:
return ownerOnly(_that);case SummaryFailure() when failure != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>({required TResult Function( SummaryLoading value)  loading,required TResult Function( SummaryReady value)  ready,required TResult Function( SummaryOwnerOnly value)  ownerOnly,required TResult Function( SummaryFailure value)  failure,}){
final _that = this;
switch (_that) {
case SummaryLoading():
return loading(_that);case SummaryReady():
return ready(_that);case SummaryOwnerOnly():
return ownerOnly(_that);case SummaryFailure():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>({TResult? Function( SummaryLoading value)?  loading,TResult? Function( SummaryReady value)?  ready,TResult? Function( SummaryOwnerOnly value)?  ownerOnly,TResult? Function( SummaryFailure value)?  failure,}){
final _that = this;
switch (_that) {
case SummaryLoading() when loading != null:
return loading(_that);case SummaryReady() when ready != null:
return ready(_that);case SummaryOwnerOnly() when ownerOnly != null:
return ownerOnly(_that);case SummaryFailure() when failure != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>({TResult Function( SummaryMonth month,  SalonSummary? kept)?  loading,TResult Function( SummaryMonth month,  SalonSummary summary)?  ready,TResult Function()?  ownerOnly,TResult Function( SummaryMonth month,  AppFailure failure)?  failure,required TResult orElse(),}) {final _that = this;
switch (_that) {
case SummaryLoading() when loading != null:
return loading(_that.month,_that.kept);case SummaryReady() when ready != null:
return ready(_that.month,_that.summary);case SummaryOwnerOnly() when ownerOnly != null:
return ownerOnly();case SummaryFailure() when failure != null:
return failure(_that.month,_that.failure);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>({required TResult Function( SummaryMonth month,  SalonSummary? kept)  loading,required TResult Function( SummaryMonth month,  SalonSummary summary)  ready,required TResult Function()  ownerOnly,required TResult Function( SummaryMonth month,  AppFailure failure)  failure,}) {final _that = this;
switch (_that) {
case SummaryLoading():
return loading(_that.month,_that.kept);case SummaryReady():
return ready(_that.month,_that.summary);case SummaryOwnerOnly():
return ownerOnly();case SummaryFailure():
return failure(_that.month,_that.failure);}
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>({TResult? Function( SummaryMonth month,  SalonSummary? kept)?  loading,TResult? Function( SummaryMonth month,  SalonSummary summary)?  ready,TResult? Function()?  ownerOnly,TResult? Function( SummaryMonth month,  AppFailure failure)?  failure,}) {final _that = this;
switch (_that) {
case SummaryLoading() when loading != null:
return loading(_that.month,_that.kept);case SummaryReady() when ready != null:
return ready(_that.month,_that.summary);case SummaryOwnerOnly() when ownerOnly != null:
return ownerOnly();case SummaryFailure() when failure != null:
return failure(_that.month,_that.failure);case _:
  return null;

}
}

}

/// @nodoc


class SummaryLoading implements SummaryState {
  const SummaryLoading(this.month, {this.kept});
  

 final  SummaryMonth month;
 final  SalonSummary? kept;

/// Create a copy of SummaryState
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$SummaryLoadingCopyWith<SummaryLoading> get copyWith => _$SummaryLoadingCopyWithImpl<SummaryLoading>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is SummaryLoading&&(identical(other.month, month) || other.month == month)&&(identical(other.kept, kept) || other.kept == kept));
}


@override
int get hashCode {
    return Object.hash(runtimeType,month,kept);
}

@override
String toString() {
    return 'SummaryState.loading(month: $month, kept: $kept)';
}


}

/// @nodoc
abstract mixin class $SummaryLoadingCopyWith<$Res> implements $SummaryStateCopyWith<$Res> {
  factory $SummaryLoadingCopyWith(SummaryLoading value, $Res Function(SummaryLoading) _then) = _$SummaryLoadingCopyWithImpl;
@useResult
$Res call({
 SummaryMonth month, SalonSummary? kept
});




}
/// @nodoc
class _$SummaryLoadingCopyWithImpl<$Res>
    implements $SummaryLoadingCopyWith<$Res> {
  _$SummaryLoadingCopyWithImpl(this._self, this._then);

  final SummaryLoading _self;
  final $Res Function(SummaryLoading) _then;

/// Create a copy of SummaryState
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? month = null,Object? kept = freezed,}) {
  return _then(SummaryLoading(
null == month ? _self.month : month // ignore: cast_nullable_to_non_nullable
as SummaryMonth,kept: freezed == kept ? _self.kept : kept // ignore: cast_nullable_to_non_nullable
as SalonSummary?,
  ));
}


}

/// @nodoc


class SummaryReady implements SummaryState {
  const SummaryReady(this.month, this.summary);
  

 final  SummaryMonth month;
 final  SalonSummary summary;

/// Create a copy of SummaryState
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$SummaryReadyCopyWith<SummaryReady> get copyWith => _$SummaryReadyCopyWithImpl<SummaryReady>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is SummaryReady&&(identical(other.month, month) || other.month == month)&&(identical(other.summary, summary) || other.summary == summary));
}


@override
int get hashCode {
    return Object.hash(runtimeType,month,summary);
}

@override
String toString() {
    return 'SummaryState.ready(month: $month, summary: $summary)';
}


}

/// @nodoc
abstract mixin class $SummaryReadyCopyWith<$Res> implements $SummaryStateCopyWith<$Res> {
  factory $SummaryReadyCopyWith(SummaryReady value, $Res Function(SummaryReady) _then) = _$SummaryReadyCopyWithImpl;
@useResult
$Res call({
 SummaryMonth month, SalonSummary summary
});




}
/// @nodoc
class _$SummaryReadyCopyWithImpl<$Res>
    implements $SummaryReadyCopyWith<$Res> {
  _$SummaryReadyCopyWithImpl(this._self, this._then);

  final SummaryReady _self;
  final $Res Function(SummaryReady) _then;

/// Create a copy of SummaryState
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? month = null,Object? summary = null,}) {
  return _then(SummaryReady(
null == month ? _self.month : month // ignore: cast_nullable_to_non_nullable
as SummaryMonth,null == summary ? _self.summary : summary // ignore: cast_nullable_to_non_nullable
as SalonSummary,
  ));
}


}

/// @nodoc


class SummaryOwnerOnly implements SummaryState {
  const SummaryOwnerOnly();
  






@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is SummaryOwnerOnly);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
    return 'SummaryState.ownerOnly()';
}


}




/// @nodoc


class SummaryFailure implements SummaryState {
  const SummaryFailure(this.month, this.failure);
  

 final  SummaryMonth month;
 final  AppFailure failure;

/// Create a copy of SummaryState
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$SummaryFailureCopyWith<SummaryFailure> get copyWith => _$SummaryFailureCopyWithImpl<SummaryFailure>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is SummaryFailure&&(identical(other.month, month) || other.month == month)&&(identical(other.failure, failure) || other.failure == failure));
}


@override
int get hashCode {
    return Object.hash(runtimeType,month,failure);
}

@override
String toString() {
    return 'SummaryState.failure(month: $month, failure: $failure)';
}


}

/// @nodoc
abstract mixin class $SummaryFailureCopyWith<$Res> implements $SummaryStateCopyWith<$Res> {
  factory $SummaryFailureCopyWith(SummaryFailure value, $Res Function(SummaryFailure) _then) = _$SummaryFailureCopyWithImpl;
@useResult
$Res call({
 SummaryMonth month, AppFailure failure
});




}
/// @nodoc
class _$SummaryFailureCopyWithImpl<$Res>
    implements $SummaryFailureCopyWith<$Res> {
  _$SummaryFailureCopyWithImpl(this._self, this._then);

  final SummaryFailure _self;
  final $Res Function(SummaryFailure) _then;

/// Create a copy of SummaryState
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? month = null,Object? failure = null,}) {
  return _then(SummaryFailure(
null == month ? _self.month : month // ignore: cast_nullable_to_non_nullable
as SummaryMonth,null == failure ? _self.failure : failure // ignore: cast_nullable_to_non_nullable
as AppFailure,
  ));
}


}

// dart format on
