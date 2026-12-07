// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'merge_view_model.dart';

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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>({TResult Function( MergeIdle value)?  idle,TResult Function( MergeSending value)?  sending,TResult Function( MergeDone value)?  done,TResult Function( MergeFailure value)?  failure,required TResult orElse(),}){
final _that = this;
switch (_that) {
case MergeIdle() when idle != null:
return idle(_that);case MergeSending() when sending != null:
return sending(_that);case MergeDone() when done != null:
return done(_that);case MergeFailure() when failure != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>({required TResult Function( MergeIdle value)  idle,required TResult Function( MergeSending value)  sending,required TResult Function( MergeDone value)  done,required TResult Function( MergeFailure value)  failure,}){
final _that = this;
switch (_that) {
case MergeIdle():
return idle(_that);case MergeSending():
return sending(_that);case MergeDone():
return done(_that);case MergeFailure():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>({TResult? Function( MergeIdle value)?  idle,TResult? Function( MergeSending value)?  sending,TResult? Function( MergeDone value)?  done,TResult? Function( MergeFailure value)?  failure,}){
final _that = this;
switch (_that) {
case MergeIdle() when idle != null:
return idle(_that);case MergeSending() when sending != null:
return sending(_that);case MergeDone() when done != null:
return done(_that);case MergeFailure() when failure != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>({TResult Function()?  idle,TResult Function()?  sending,TResult Function( MergeState merge)?  done,TResult Function( AppFailure failure,  DateTime? date)?  failure,required TResult orElse(),}) {final _that = this;
switch (_that) {
case MergeIdle() when idle != null:
return idle();case MergeSending() when sending != null:
return sending();case MergeDone() when done != null:
return done(_that.merge);case MergeFailure() when failure != null:
return failure(_that.failure,_that.date);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>({required TResult Function()  idle,required TResult Function()  sending,required TResult Function( MergeState merge)  done,required TResult Function( AppFailure failure,  DateTime? date)  failure,}) {final _that = this;
switch (_that) {
case MergeIdle():
return idle();case MergeSending():
return sending();case MergeDone():
return done(_that.merge);case MergeFailure():
return failure(_that.failure,_that.date);}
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>({TResult? Function()?  idle,TResult? Function()?  sending,TResult? Function( MergeState merge)?  done,TResult? Function( AppFailure failure,  DateTime? date)?  failure,}) {final _that = this;
switch (_that) {
case MergeIdle() when idle != null:
return idle();case MergeSending() when sending != null:
return sending();case MergeDone() when done != null:
return done(_that.merge);case MergeFailure() when failure != null:
return failure(_that.failure,_that.date);case _:
  return null;

}
}

}

/// @nodoc


class MergeIdle implements MergeRequestState {
  const MergeIdle();
  






@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is MergeIdle);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
    return 'MergeRequestState.idle()';
}


}




/// @nodoc


class MergeSending implements MergeRequestState {
  const MergeSending();
  






@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is MergeSending);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
    return 'MergeRequestState.sending()';
}


}




/// @nodoc


class MergeDone implements MergeRequestState {
  const MergeDone(this.merge);
  

 final  MergeState merge;

/// Create a copy of MergeRequestState
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$MergeDoneCopyWith<MergeDone> get copyWith => _$MergeDoneCopyWithImpl<MergeDone>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is MergeDone&&(identical(other.merge, merge) || other.merge == merge));
}


@override
int get hashCode {
    return Object.hash(runtimeType,merge);
}

@override
String toString() {
    return 'MergeRequestState.done(merge: $merge)';
}


}

/// @nodoc
abstract mixin class $MergeDoneCopyWith<$Res> implements $MergeRequestStateCopyWith<$Res> {
  factory $MergeDoneCopyWith(MergeDone value, $Res Function(MergeDone) _then) = _$MergeDoneCopyWithImpl;
@useResult
$Res call({
 MergeState merge
});




}
/// @nodoc
class _$MergeDoneCopyWithImpl<$Res>
    implements $MergeDoneCopyWith<$Res> {
  _$MergeDoneCopyWithImpl(this._self, this._then);

  final MergeDone _self;
  final $Res Function(MergeDone) _then;

/// Create a copy of MergeRequestState
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? merge = null,}) {
  return _then(MergeDone(
null == merge ? _self.merge : merge // ignore: cast_nullable_to_non_nullable
as MergeState,
  ));
}


}

/// @nodoc


class MergeFailure implements MergeRequestState {
  const MergeFailure(this.failure, {this.date});
  

 final  AppFailure failure;
 final  DateTime? date;

/// Create a copy of MergeRequestState
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$MergeFailureCopyWith<MergeFailure> get copyWith => _$MergeFailureCopyWithImpl<MergeFailure>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is MergeFailure&&(identical(other.failure, failure) || other.failure == failure)&&(identical(other.date, date) || other.date == date));
}


@override
int get hashCode {
    return Object.hash(runtimeType,failure,date);
}

@override
String toString() {
    return 'MergeRequestState.failure(failure: $failure, date: $date)';
}


}

/// @nodoc
abstract mixin class $MergeFailureCopyWith<$Res> implements $MergeRequestStateCopyWith<$Res> {
  factory $MergeFailureCopyWith(MergeFailure value, $Res Function(MergeFailure) _then) = _$MergeFailureCopyWithImpl;
@useResult
$Res call({
 AppFailure failure, DateTime? date
});




}
/// @nodoc
class _$MergeFailureCopyWithImpl<$Res>
    implements $MergeFailureCopyWith<$Res> {
  _$MergeFailureCopyWithImpl(this._self, this._then);

  final MergeFailure _self;
  final $Res Function(MergeFailure) _then;

/// Create a copy of MergeRequestState
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? failure = null,Object? date = freezed,}) {
  return _then(MergeFailure(
null == failure ? _self.failure : failure // ignore: cast_nullable_to_non_nullable
as AppFailure,date: freezed == date ? _self.date : date // ignore: cast_nullable_to_non_nullable
as DateTime?,
  ));
}


}

// dart format on
