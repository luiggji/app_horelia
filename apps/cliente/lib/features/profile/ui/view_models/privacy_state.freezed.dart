// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'privacy_state.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$PrivacyState {





@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is PrivacyState);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
    return 'PrivacyState()';
}


}

/// @nodoc
class $PrivacyStateCopyWith<$Res>  {
$PrivacyStateCopyWith(PrivacyState _, $Res Function(PrivacyState) __);
}


/// Adds pattern-matching-related methods to [PrivacyState].
extension PrivacyStatePatterns on PrivacyState {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>({TResult Function( PrivacyInitial value)?  initial,TResult Function( PrivacyLoading value)?  loading,TResult Function( PrivacySuccess value)?  success,TResult Function( PrivacyFailure value)?  failure,required TResult orElse(),}){
final _that = this;
switch (_that) {
case PrivacyInitial() when initial != null:
return initial(_that);case PrivacyLoading() when loading != null:
return loading(_that);case PrivacySuccess() when success != null:
return success(_that);case PrivacyFailure() when failure != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>({required TResult Function( PrivacyInitial value)  initial,required TResult Function( PrivacyLoading value)  loading,required TResult Function( PrivacySuccess value)  success,required TResult Function( PrivacyFailure value)  failure,}){
final _that = this;
switch (_that) {
case PrivacyInitial():
return initial(_that);case PrivacyLoading():
return loading(_that);case PrivacySuccess():
return success(_that);case PrivacyFailure():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>({TResult? Function( PrivacyInitial value)?  initial,TResult? Function( PrivacyLoading value)?  loading,TResult? Function( PrivacySuccess value)?  success,TResult? Function( PrivacyFailure value)?  failure,}){
final _that = this;
switch (_that) {
case PrivacyInitial() when initial != null:
return initial(_that);case PrivacyLoading() when loading != null:
return loading(_that);case PrivacySuccess() when success != null:
return success(_that);case PrivacyFailure() when failure != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>({TResult Function()?  initial,TResult Function()?  loading,TResult Function( bool marketingEnabled)?  success,TResult Function( AppFailure failure)?  failure,required TResult orElse(),}) {final _that = this;
switch (_that) {
case PrivacyInitial() when initial != null:
return initial();case PrivacyLoading() when loading != null:
return loading();case PrivacySuccess() when success != null:
return success(_that.marketingEnabled);case PrivacyFailure() when failure != null:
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

@optionalTypeArgs TResult when<TResult extends Object?>({required TResult Function()  initial,required TResult Function()  loading,required TResult Function( bool marketingEnabled)  success,required TResult Function( AppFailure failure)  failure,}) {final _that = this;
switch (_that) {
case PrivacyInitial():
return initial();case PrivacyLoading():
return loading();case PrivacySuccess():
return success(_that.marketingEnabled);case PrivacyFailure():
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>({TResult? Function()?  initial,TResult? Function()?  loading,TResult? Function( bool marketingEnabled)?  success,TResult? Function( AppFailure failure)?  failure,}) {final _that = this;
switch (_that) {
case PrivacyInitial() when initial != null:
return initial();case PrivacyLoading() when loading != null:
return loading();case PrivacySuccess() when success != null:
return success(_that.marketingEnabled);case PrivacyFailure() when failure != null:
return failure(_that.failure);case _:
  return null;

}
}

}

/// @nodoc


class PrivacyInitial implements PrivacyState {
  const PrivacyInitial();
  






@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is PrivacyInitial);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
    return 'PrivacyState.initial()';
}


}




/// @nodoc


class PrivacyLoading implements PrivacyState {
  const PrivacyLoading();
  






@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is PrivacyLoading);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
    return 'PrivacyState.loading()';
}


}




/// @nodoc


class PrivacySuccess implements PrivacyState {
  const PrivacySuccess({required this.marketingEnabled});
  

 final  bool marketingEnabled;

/// Create a copy of PrivacyState
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$PrivacySuccessCopyWith<PrivacySuccess> get copyWith => _$PrivacySuccessCopyWithImpl<PrivacySuccess>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is PrivacySuccess&&(identical(other.marketingEnabled, marketingEnabled) || other.marketingEnabled == marketingEnabled));
}


@override
int get hashCode {
    return Object.hash(runtimeType,marketingEnabled);
}

@override
String toString() {
    return 'PrivacyState.success(marketingEnabled: $marketingEnabled)';
}


}

/// @nodoc
abstract mixin class $PrivacySuccessCopyWith<$Res> implements $PrivacyStateCopyWith<$Res> {
  factory $PrivacySuccessCopyWith(PrivacySuccess value, $Res Function(PrivacySuccess) _then) = _$PrivacySuccessCopyWithImpl;
@useResult
$Res call({
 bool marketingEnabled
});




}
/// @nodoc
class _$PrivacySuccessCopyWithImpl<$Res>
    implements $PrivacySuccessCopyWith<$Res> {
  _$PrivacySuccessCopyWithImpl(this._self, this._then);

  final PrivacySuccess _self;
  final $Res Function(PrivacySuccess) _then;

/// Create a copy of PrivacyState
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? marketingEnabled = null,}) {
  return _then(PrivacySuccess(
marketingEnabled: null == marketingEnabled ? _self.marketingEnabled : marketingEnabled // ignore: cast_nullable_to_non_nullable
as bool,
  ));
}


}

/// @nodoc


class PrivacyFailure implements PrivacyState {
  const PrivacyFailure(this.failure);
  

 final  AppFailure failure;

/// Create a copy of PrivacyState
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$PrivacyFailureCopyWith<PrivacyFailure> get copyWith => _$PrivacyFailureCopyWithImpl<PrivacyFailure>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is PrivacyFailure&&(identical(other.failure, failure) || other.failure == failure));
}


@override
int get hashCode {
    return Object.hash(runtimeType,failure);
}

@override
String toString() {
    return 'PrivacyState.failure(failure: $failure)';
}


}

/// @nodoc
abstract mixin class $PrivacyFailureCopyWith<$Res> implements $PrivacyStateCopyWith<$Res> {
  factory $PrivacyFailureCopyWith(PrivacyFailure value, $Res Function(PrivacyFailure) _then) = _$PrivacyFailureCopyWithImpl;
@useResult
$Res call({
 AppFailure failure
});




}
/// @nodoc
class _$PrivacyFailureCopyWithImpl<$Res>
    implements $PrivacyFailureCopyWith<$Res> {
  _$PrivacyFailureCopyWithImpl(this._self, this._then);

  final PrivacyFailure _self;
  final $Res Function(PrivacyFailure) _then;

/// Create a copy of PrivacyState
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? failure = null,}) {
  return _then(PrivacyFailure(
null == failure ? _self.failure : failure // ignore: cast_nullable_to_non_nullable
as AppFailure,
  ));
}


}

// dart format on
