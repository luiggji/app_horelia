// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'change_preview_state.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$ChangePreviewState {





@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is ChangePreviewState);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
    return 'ChangePreviewState()';
}


}

/// @nodoc
class $ChangePreviewStateCopyWith<$Res>  {
$ChangePreviewStateCopyWith(ChangePreviewState _, $Res Function(ChangePreviewState) __);
}


/// Adds pattern-matching-related methods to [ChangePreviewState].
extension ChangePreviewStatePatterns on ChangePreviewState {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>({TResult Function( ChangePreviewLoading value)?  loading,TResult Function( ChangePreviewFailure value)?  failure,TResult Function( ChangePreviewReady value)?  ready,TResult Function( ChangePreviewConfirming value)?  confirming,TResult Function( ChangePreviewDone value)?  done,required TResult orElse(),}){
final _that = this;
switch (_that) {
case ChangePreviewLoading() when loading != null:
return loading(_that);case ChangePreviewFailure() when failure != null:
return failure(_that);case ChangePreviewReady() when ready != null:
return ready(_that);case ChangePreviewConfirming() when confirming != null:
return confirming(_that);case ChangePreviewDone() when done != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>({required TResult Function( ChangePreviewLoading value)  loading,required TResult Function( ChangePreviewFailure value)  failure,required TResult Function( ChangePreviewReady value)  ready,required TResult Function( ChangePreviewConfirming value)  confirming,required TResult Function( ChangePreviewDone value)  done,}){
final _that = this;
switch (_that) {
case ChangePreviewLoading():
return loading(_that);case ChangePreviewFailure():
return failure(_that);case ChangePreviewReady():
return ready(_that);case ChangePreviewConfirming():
return confirming(_that);case ChangePreviewDone():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>({TResult? Function( ChangePreviewLoading value)?  loading,TResult? Function( ChangePreviewFailure value)?  failure,TResult? Function( ChangePreviewReady value)?  ready,TResult? Function( ChangePreviewConfirming value)?  confirming,TResult? Function( ChangePreviewDone value)?  done,}){
final _that = this;
switch (_that) {
case ChangePreviewLoading() when loading != null:
return loading(_that);case ChangePreviewFailure() when failure != null:
return failure(_that);case ChangePreviewReady() when ready != null:
return ready(_that);case ChangePreviewConfirming() when confirming != null:
return confirming(_that);case ChangePreviewDone() when done != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>({TResult Function()?  loading,TResult Function( AppFailure failure)?  failure,TResult Function( ChangePreview preview,  bool changedMeanwhile,  AppFailure? failure)?  ready,TResult Function( ChangePreview preview)?  confirming,TResult Function( ChangePreview preview,  bool direct)?  done,required TResult orElse(),}) {final _that = this;
switch (_that) {
case ChangePreviewLoading() when loading != null:
return loading();case ChangePreviewFailure() when failure != null:
return failure(_that.failure);case ChangePreviewReady() when ready != null:
return ready(_that.preview,_that.changedMeanwhile,_that.failure);case ChangePreviewConfirming() when confirming != null:
return confirming(_that.preview);case ChangePreviewDone() when done != null:
return done(_that.preview,_that.direct);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>({required TResult Function()  loading,required TResult Function( AppFailure failure)  failure,required TResult Function( ChangePreview preview,  bool changedMeanwhile,  AppFailure? failure)  ready,required TResult Function( ChangePreview preview)  confirming,required TResult Function( ChangePreview preview,  bool direct)  done,}) {final _that = this;
switch (_that) {
case ChangePreviewLoading():
return loading();case ChangePreviewFailure():
return failure(_that.failure);case ChangePreviewReady():
return ready(_that.preview,_that.changedMeanwhile,_that.failure);case ChangePreviewConfirming():
return confirming(_that.preview);case ChangePreviewDone():
return done(_that.preview,_that.direct);}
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>({TResult? Function()?  loading,TResult? Function( AppFailure failure)?  failure,TResult? Function( ChangePreview preview,  bool changedMeanwhile,  AppFailure? failure)?  ready,TResult? Function( ChangePreview preview)?  confirming,TResult? Function( ChangePreview preview,  bool direct)?  done,}) {final _that = this;
switch (_that) {
case ChangePreviewLoading() when loading != null:
return loading();case ChangePreviewFailure() when failure != null:
return failure(_that.failure);case ChangePreviewReady() when ready != null:
return ready(_that.preview,_that.changedMeanwhile,_that.failure);case ChangePreviewConfirming() when confirming != null:
return confirming(_that.preview);case ChangePreviewDone() when done != null:
return done(_that.preview,_that.direct);case _:
  return null;

}
}

}

/// @nodoc


class ChangePreviewLoading implements ChangePreviewState {
  const ChangePreviewLoading();
  






@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is ChangePreviewLoading);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
    return 'ChangePreviewState.loading()';
}


}




/// @nodoc


class ChangePreviewFailure implements ChangePreviewState {
  const ChangePreviewFailure(this.failure);
  

 final  AppFailure failure;

/// Create a copy of ChangePreviewState
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$ChangePreviewFailureCopyWith<ChangePreviewFailure> get copyWith => _$ChangePreviewFailureCopyWithImpl<ChangePreviewFailure>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is ChangePreviewFailure&&(identical(other.failure, failure) || other.failure == failure));
}


@override
int get hashCode {
    return Object.hash(runtimeType,failure);
}

@override
String toString() {
    return 'ChangePreviewState.failure(failure: $failure)';
}


}

/// @nodoc
abstract mixin class $ChangePreviewFailureCopyWith<$Res> implements $ChangePreviewStateCopyWith<$Res> {
  factory $ChangePreviewFailureCopyWith(ChangePreviewFailure value, $Res Function(ChangePreviewFailure) _then) = _$ChangePreviewFailureCopyWithImpl;
@useResult
$Res call({
 AppFailure failure
});




}
/// @nodoc
class _$ChangePreviewFailureCopyWithImpl<$Res>
    implements $ChangePreviewFailureCopyWith<$Res> {
  _$ChangePreviewFailureCopyWithImpl(this._self, this._then);

  final ChangePreviewFailure _self;
  final $Res Function(ChangePreviewFailure) _then;

/// Create a copy of ChangePreviewState
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? failure = null,}) {
  return _then(ChangePreviewFailure(
null == failure ? _self.failure : failure // ignore: cast_nullable_to_non_nullable
as AppFailure,
  ));
}


}

/// @nodoc


class ChangePreviewReady implements ChangePreviewState {
  const ChangePreviewReady(this.preview, {this.changedMeanwhile = false, this.failure});
  

 final  ChangePreview preview;
@JsonKey() final  bool changedMeanwhile;
 final  AppFailure? failure;

/// Create a copy of ChangePreviewState
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$ChangePreviewReadyCopyWith<ChangePreviewReady> get copyWith => _$ChangePreviewReadyCopyWithImpl<ChangePreviewReady>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is ChangePreviewReady&&(identical(other.preview, preview) || other.preview == preview)&&(identical(other.changedMeanwhile, changedMeanwhile) || other.changedMeanwhile == changedMeanwhile)&&(identical(other.failure, failure) || other.failure == failure));
}


@override
int get hashCode {
    return Object.hash(runtimeType,preview,changedMeanwhile,failure);
}

@override
String toString() {
    return 'ChangePreviewState.ready(preview: $preview, changedMeanwhile: $changedMeanwhile, failure: $failure)';
}


}

/// @nodoc
abstract mixin class $ChangePreviewReadyCopyWith<$Res> implements $ChangePreviewStateCopyWith<$Res> {
  factory $ChangePreviewReadyCopyWith(ChangePreviewReady value, $Res Function(ChangePreviewReady) _then) = _$ChangePreviewReadyCopyWithImpl;
@useResult
$Res call({
 ChangePreview preview, bool changedMeanwhile, AppFailure? failure
});




}
/// @nodoc
class _$ChangePreviewReadyCopyWithImpl<$Res>
    implements $ChangePreviewReadyCopyWith<$Res> {
  _$ChangePreviewReadyCopyWithImpl(this._self, this._then);

  final ChangePreviewReady _self;
  final $Res Function(ChangePreviewReady) _then;

/// Create a copy of ChangePreviewState
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? preview = null,Object? changedMeanwhile = null,Object? failure = freezed,}) {
  return _then(ChangePreviewReady(
null == preview ? _self.preview : preview // ignore: cast_nullable_to_non_nullable
as ChangePreview,changedMeanwhile: null == changedMeanwhile ? _self.changedMeanwhile : changedMeanwhile // ignore: cast_nullable_to_non_nullable
as bool,failure: freezed == failure ? _self.failure : failure // ignore: cast_nullable_to_non_nullable
as AppFailure?,
  ));
}


}

/// @nodoc


class ChangePreviewConfirming implements ChangePreviewState {
  const ChangePreviewConfirming(this.preview);
  

 final  ChangePreview preview;

/// Create a copy of ChangePreviewState
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$ChangePreviewConfirmingCopyWith<ChangePreviewConfirming> get copyWith => _$ChangePreviewConfirmingCopyWithImpl<ChangePreviewConfirming>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is ChangePreviewConfirming&&(identical(other.preview, preview) || other.preview == preview));
}


@override
int get hashCode {
    return Object.hash(runtimeType,preview);
}

@override
String toString() {
    return 'ChangePreviewState.confirming(preview: $preview)';
}


}

/// @nodoc
abstract mixin class $ChangePreviewConfirmingCopyWith<$Res> implements $ChangePreviewStateCopyWith<$Res> {
  factory $ChangePreviewConfirmingCopyWith(ChangePreviewConfirming value, $Res Function(ChangePreviewConfirming) _then) = _$ChangePreviewConfirmingCopyWithImpl;
@useResult
$Res call({
 ChangePreview preview
});




}
/// @nodoc
class _$ChangePreviewConfirmingCopyWithImpl<$Res>
    implements $ChangePreviewConfirmingCopyWith<$Res> {
  _$ChangePreviewConfirmingCopyWithImpl(this._self, this._then);

  final ChangePreviewConfirming _self;
  final $Res Function(ChangePreviewConfirming) _then;

/// Create a copy of ChangePreviewState
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? preview = null,}) {
  return _then(ChangePreviewConfirming(
null == preview ? _self.preview : preview // ignore: cast_nullable_to_non_nullable
as ChangePreview,
  ));
}


}

/// @nodoc


class ChangePreviewDone implements ChangePreviewState {
  const ChangePreviewDone(this.preview, {this.direct = false});
  

 final  ChangePreview preview;
@JsonKey() final  bool direct;

/// Create a copy of ChangePreviewState
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$ChangePreviewDoneCopyWith<ChangePreviewDone> get copyWith => _$ChangePreviewDoneCopyWithImpl<ChangePreviewDone>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is ChangePreviewDone&&(identical(other.preview, preview) || other.preview == preview)&&(identical(other.direct, direct) || other.direct == direct));
}


@override
int get hashCode {
    return Object.hash(runtimeType,preview,direct);
}

@override
String toString() {
    return 'ChangePreviewState.done(preview: $preview, direct: $direct)';
}


}

/// @nodoc
abstract mixin class $ChangePreviewDoneCopyWith<$Res> implements $ChangePreviewStateCopyWith<$Res> {
  factory $ChangePreviewDoneCopyWith(ChangePreviewDone value, $Res Function(ChangePreviewDone) _then) = _$ChangePreviewDoneCopyWithImpl;
@useResult
$Res call({
 ChangePreview preview, bool direct
});




}
/// @nodoc
class _$ChangePreviewDoneCopyWithImpl<$Res>
    implements $ChangePreviewDoneCopyWith<$Res> {
  _$ChangePreviewDoneCopyWithImpl(this._self, this._then);

  final ChangePreviewDone _self;
  final $Res Function(ChangePreviewDone) _then;

/// Create a copy of ChangePreviewState
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? preview = null,Object? direct = null,}) {
  return _then(ChangePreviewDone(
null == preview ? _self.preview : preview // ignore: cast_nullable_to_non_nullable
as ChangePreview,direct: null == direct ? _self.direct : direct // ignore: cast_nullable_to_non_nullable
as bool,
  ));
}


}

// dart format on
