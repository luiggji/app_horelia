// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'welcome_state.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$WelcomeState {





@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is WelcomeState);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
    return 'WelcomeState()';
}


}

/// @nodoc
class $WelcomeStateCopyWith<$Res>  {
$WelcomeStateCopyWith(WelcomeState _, $Res Function(WelcomeState) __);
}


/// Adds pattern-matching-related methods to [WelcomeState].
extension WelcomeStatePatterns on WelcomeState {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>({TResult Function( WelcomeInitial value)?  initial,TResult Function( WelcomeLoading value)?  loading,TResult Function( WelcomeSuccess value)?  success,TResult Function( WelcomeFailure value)?  failure,required TResult orElse(),}){
final _that = this;
switch (_that) {
case WelcomeInitial() when initial != null:
return initial(_that);case WelcomeLoading() when loading != null:
return loading(_that);case WelcomeSuccess() when success != null:
return success(_that);case WelcomeFailure() when failure != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>({required TResult Function( WelcomeInitial value)  initial,required TResult Function( WelcomeLoading value)  loading,required TResult Function( WelcomeSuccess value)  success,required TResult Function( WelcomeFailure value)  failure,}){
final _that = this;
switch (_that) {
case WelcomeInitial():
return initial(_that);case WelcomeLoading():
return loading(_that);case WelcomeSuccess():
return success(_that);case WelcomeFailure():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>({TResult? Function( WelcomeInitial value)?  initial,TResult? Function( WelcomeLoading value)?  loading,TResult? Function( WelcomeSuccess value)?  success,TResult? Function( WelcomeFailure value)?  failure,}){
final _that = this;
switch (_that) {
case WelcomeInitial() when initial != null:
return initial(_that);case WelcomeLoading() when loading != null:
return loading(_that);case WelcomeSuccess() when success != null:
return success(_that);case WelcomeFailure() when failure != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>({TResult Function()?  initial,TResult Function()?  loading,TResult Function()?  success,TResult Function( AppFailure failure)?  failure,required TResult orElse(),}) {final _that = this;
switch (_that) {
case WelcomeInitial() when initial != null:
return initial();case WelcomeLoading() when loading != null:
return loading();case WelcomeSuccess() when success != null:
return success();case WelcomeFailure() when failure != null:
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

@optionalTypeArgs TResult when<TResult extends Object?>({required TResult Function()  initial,required TResult Function()  loading,required TResult Function()  success,required TResult Function( AppFailure failure)  failure,}) {final _that = this;
switch (_that) {
case WelcomeInitial():
return initial();case WelcomeLoading():
return loading();case WelcomeSuccess():
return success();case WelcomeFailure():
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>({TResult? Function()?  initial,TResult? Function()?  loading,TResult? Function()?  success,TResult? Function( AppFailure failure)?  failure,}) {final _that = this;
switch (_that) {
case WelcomeInitial() when initial != null:
return initial();case WelcomeLoading() when loading != null:
return loading();case WelcomeSuccess() when success != null:
return success();case WelcomeFailure() when failure != null:
return failure(_that.failure);case _:
  return null;

}
}

}

/// @nodoc


class WelcomeInitial implements WelcomeState {
  const WelcomeInitial();
  






@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is WelcomeInitial);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
    return 'WelcomeState.initial()';
}


}




/// @nodoc


class WelcomeLoading implements WelcomeState {
  const WelcomeLoading();
  






@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is WelcomeLoading);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
    return 'WelcomeState.loading()';
}


}




/// @nodoc


class WelcomeSuccess implements WelcomeState {
  const WelcomeSuccess();
  






@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is WelcomeSuccess);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
    return 'WelcomeState.success()';
}


}




/// @nodoc


class WelcomeFailure implements WelcomeState {
  const WelcomeFailure(this.failure);
  

 final  AppFailure failure;

/// Create a copy of WelcomeState
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$WelcomeFailureCopyWith<WelcomeFailure> get copyWith => _$WelcomeFailureCopyWithImpl<WelcomeFailure>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is WelcomeFailure&&(identical(other.failure, failure) || other.failure == failure));
}


@override
int get hashCode {
    return Object.hash(runtimeType,failure);
}

@override
String toString() {
    return 'WelcomeState.failure(failure: $failure)';
}


}

/// @nodoc
abstract mixin class $WelcomeFailureCopyWith<$Res> implements $WelcomeStateCopyWith<$Res> {
  factory $WelcomeFailureCopyWith(WelcomeFailure value, $Res Function(WelcomeFailure) _then) = _$WelcomeFailureCopyWithImpl;
@useResult
$Res call({
 AppFailure failure
});




}
/// @nodoc
class _$WelcomeFailureCopyWithImpl<$Res>
    implements $WelcomeFailureCopyWith<$Res> {
  _$WelcomeFailureCopyWithImpl(this._self, this._then);

  final WelcomeFailure _self;
  final $Res Function(WelcomeFailure) _then;

/// Create a copy of WelcomeState
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? failure = null,}) {
  return _then(WelcomeFailure(
null == failure ? _self.failure : failure // ignore: cast_nullable_to_non_nullable
as AppFailure,
  ));
}


}

// dart format on
