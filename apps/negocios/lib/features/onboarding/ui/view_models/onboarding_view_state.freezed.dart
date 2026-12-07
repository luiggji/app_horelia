// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'onboarding_view_state.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$OnboardingViewState {





@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is OnboardingViewState);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
    return 'OnboardingViewState()';
}


}

/// @nodoc
class $OnboardingViewStateCopyWith<$Res>  {
$OnboardingViewStateCopyWith(OnboardingViewState _, $Res Function(OnboardingViewState) __);
}


/// Adds pattern-matching-related methods to [OnboardingViewState].
extension OnboardingViewStatePatterns on OnboardingViewState {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>({TResult Function( OnboardingLoading value)?  loading,TResult Function( OnboardingReady value)?  ready,TResult Function( OnboardingFailure value)?  failure,required TResult orElse(),}){
final _that = this;
switch (_that) {
case OnboardingLoading() when loading != null:
return loading(_that);case OnboardingReady() when ready != null:
return ready(_that);case OnboardingFailure() when failure != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>({required TResult Function( OnboardingLoading value)  loading,required TResult Function( OnboardingReady value)  ready,required TResult Function( OnboardingFailure value)  failure,}){
final _that = this;
switch (_that) {
case OnboardingLoading():
return loading(_that);case OnboardingReady():
return ready(_that);case OnboardingFailure():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>({TResult? Function( OnboardingLoading value)?  loading,TResult? Function( OnboardingReady value)?  ready,TResult? Function( OnboardingFailure value)?  failure,}){
final _that = this;
switch (_that) {
case OnboardingLoading() when loading != null:
return loading(_that);case OnboardingReady() when ready != null:
return ready(_that);case OnboardingFailure() when failure != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>({TResult Function()?  loading,TResult Function( OnboardingState state,  bool submitting,  AppFailure? refusal,  List<String> stillMissing)?  ready,TResult Function( AppFailure failure)?  failure,required TResult orElse(),}) {final _that = this;
switch (_that) {
case OnboardingLoading() when loading != null:
return loading();case OnboardingReady() when ready != null:
return ready(_that.state,_that.submitting,_that.refusal,_that.stillMissing);case OnboardingFailure() when failure != null:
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

@optionalTypeArgs TResult when<TResult extends Object?>({required TResult Function()  loading,required TResult Function( OnboardingState state,  bool submitting,  AppFailure? refusal,  List<String> stillMissing)  ready,required TResult Function( AppFailure failure)  failure,}) {final _that = this;
switch (_that) {
case OnboardingLoading():
return loading();case OnboardingReady():
return ready(_that.state,_that.submitting,_that.refusal,_that.stillMissing);case OnboardingFailure():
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>({TResult? Function()?  loading,TResult? Function( OnboardingState state,  bool submitting,  AppFailure? refusal,  List<String> stillMissing)?  ready,TResult? Function( AppFailure failure)?  failure,}) {final _that = this;
switch (_that) {
case OnboardingLoading() when loading != null:
return loading();case OnboardingReady() when ready != null:
return ready(_that.state,_that.submitting,_that.refusal,_that.stillMissing);case OnboardingFailure() when failure != null:
return failure(_that.failure);case _:
  return null;

}
}

}

/// @nodoc


class OnboardingLoading implements OnboardingViewState {
  const OnboardingLoading();
  






@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is OnboardingLoading);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
    return 'OnboardingViewState.loading()';
}


}




/// @nodoc


class OnboardingReady implements OnboardingViewState {
  const OnboardingReady(this.state, {this.submitting = false, this.refusal,  List<String> stillMissing = const <String>[]}): _stillMissing = stillMissing;
  

 final  OnboardingState state;
@JsonKey() final  bool submitting;
 final  AppFailure? refusal;
 final  List<String> _stillMissing;
@JsonKey() List<String> get stillMissing {
  if (_stillMissing is EqualUnmodifiableListView) return _stillMissing;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_stillMissing);
}


/// Create a copy of OnboardingViewState
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$OnboardingReadyCopyWith<OnboardingReady> get copyWith => _$OnboardingReadyCopyWithImpl<OnboardingReady>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is OnboardingReady&&(identical(other.state, state) || other.state == state)&&(identical(other.submitting, submitting) || other.submitting == submitting)&&(identical(other.refusal, refusal) || other.refusal == refusal)&&const DeepCollectionEquality().equals(other.stillMissing, _stillMissing));
}


@override
int get hashCode {
    return Object.hash(runtimeType,state,submitting,refusal,const DeepCollectionEquality().hash(_stillMissing));
}

@override
String toString() {
    return 'OnboardingViewState.ready(state: $state, submitting: $submitting, refusal: $refusal, stillMissing: $stillMissing)';
}


}

/// @nodoc
abstract mixin class $OnboardingReadyCopyWith<$Res> implements $OnboardingViewStateCopyWith<$Res> {
  factory $OnboardingReadyCopyWith(OnboardingReady value, $Res Function(OnboardingReady) _then) = _$OnboardingReadyCopyWithImpl;
@useResult
$Res call({
 OnboardingState state, bool submitting, AppFailure? refusal, List<String> stillMissing
});




}
/// @nodoc
class _$OnboardingReadyCopyWithImpl<$Res>
    implements $OnboardingReadyCopyWith<$Res> {
  _$OnboardingReadyCopyWithImpl(this._self, this._then);

  final OnboardingReady _self;
  final $Res Function(OnboardingReady) _then;

/// Create a copy of OnboardingViewState
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? state = null,Object? submitting = null,Object? refusal = freezed,Object? stillMissing = null,}) {
  return _then(OnboardingReady(
null == state ? _self.state : state // ignore: cast_nullable_to_non_nullable
as OnboardingState,submitting: null == submitting ? _self.submitting : submitting // ignore: cast_nullable_to_non_nullable
as bool,refusal: freezed == refusal ? _self.refusal : refusal // ignore: cast_nullable_to_non_nullable
as AppFailure?,stillMissing: null == stillMissing ? _self._stillMissing : stillMissing // ignore: cast_nullable_to_non_nullable
as List<String>,
  ));
}


}

/// @nodoc


class OnboardingFailure implements OnboardingViewState {
  const OnboardingFailure(this.failure);
  

 final  AppFailure failure;

/// Create a copy of OnboardingViewState
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$OnboardingFailureCopyWith<OnboardingFailure> get copyWith => _$OnboardingFailureCopyWithImpl<OnboardingFailure>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is OnboardingFailure&&(identical(other.failure, failure) || other.failure == failure));
}


@override
int get hashCode {
    return Object.hash(runtimeType,failure);
}

@override
String toString() {
    return 'OnboardingViewState.failure(failure: $failure)';
}


}

/// @nodoc
abstract mixin class $OnboardingFailureCopyWith<$Res> implements $OnboardingViewStateCopyWith<$Res> {
  factory $OnboardingFailureCopyWith(OnboardingFailure value, $Res Function(OnboardingFailure) _then) = _$OnboardingFailureCopyWithImpl;
@useResult
$Res call({
 AppFailure failure
});




}
/// @nodoc
class _$OnboardingFailureCopyWithImpl<$Res>
    implements $OnboardingFailureCopyWith<$Res> {
  _$OnboardingFailureCopyWithImpl(this._self, this._then);

  final OnboardingFailure _self;
  final $Res Function(OnboardingFailure) _then;

/// Create a copy of OnboardingViewState
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? failure = null,}) {
  return _then(OnboardingFailure(
null == failure ? _self.failure : failure // ignore: cast_nullable_to_non_nullable
as AppFailure,
  ));
}


}

// dart format on
