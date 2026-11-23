// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'permission_state.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$PermissionState {





@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is PermissionState);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
    return 'PermissionState()';
}


}

/// @nodoc
class $PermissionStateCopyWith<$Res>  {
$PermissionStateCopyWith(PermissionState _, $Res Function(PermissionState) __);
}


/// Adds pattern-matching-related methods to [PermissionState].
extension PermissionStatePatterns on PermissionState {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>({TResult Function( PermissionInitial value)?  initial,TResult Function( PermissionChecking value)?  checking,TResult Function( PermissionLoading value)?  loading,TResult Function( PermissionSuccess value)?  success,required TResult orElse(),}){
final _that = this;
switch (_that) {
case PermissionInitial() when initial != null:
return initial(_that);case PermissionChecking() when checking != null:
return checking(_that);case PermissionLoading() when loading != null:
return loading(_that);case PermissionSuccess() when success != null:
return success(_that);case _:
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

@optionalTypeArgs TResult map<TResult extends Object?>({required TResult Function( PermissionInitial value)  initial,required TResult Function( PermissionChecking value)  checking,required TResult Function( PermissionLoading value)  loading,required TResult Function( PermissionSuccess value)  success,}){
final _that = this;
switch (_that) {
case PermissionInitial():
return initial(_that);case PermissionChecking():
return checking(_that);case PermissionLoading():
return loading(_that);case PermissionSuccess():
return success(_that);}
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>({TResult? Function( PermissionInitial value)?  initial,TResult? Function( PermissionChecking value)?  checking,TResult? Function( PermissionLoading value)?  loading,TResult? Function( PermissionSuccess value)?  success,}){
final _that = this;
switch (_that) {
case PermissionInitial() when initial != null:
return initial(_that);case PermissionChecking() when checking != null:
return checking(_that);case PermissionLoading() when loading != null:
return loading(_that);case PermissionSuccess() when success != null:
return success(_that);case _:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>({TResult Function()?  initial,TResult Function()?  checking,TResult Function()?  loading,TResult Function()?  success,required TResult orElse(),}) {final _that = this;
switch (_that) {
case PermissionInitial() when initial != null:
return initial();case PermissionChecking() when checking != null:
return checking();case PermissionLoading() when loading != null:
return loading();case PermissionSuccess() when success != null:
return success();case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>({required TResult Function()  initial,required TResult Function()  checking,required TResult Function()  loading,required TResult Function()  success,}) {final _that = this;
switch (_that) {
case PermissionInitial():
return initial();case PermissionChecking():
return checking();case PermissionLoading():
return loading();case PermissionSuccess():
return success();}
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>({TResult? Function()?  initial,TResult? Function()?  checking,TResult? Function()?  loading,TResult? Function()?  success,}) {final _that = this;
switch (_that) {
case PermissionInitial() when initial != null:
return initial();case PermissionChecking() when checking != null:
return checking();case PermissionLoading() when loading != null:
return loading();case PermissionSuccess() when success != null:
return success();case _:
  return null;

}
}

}

/// @nodoc


class PermissionInitial implements PermissionState {
  const PermissionInitial();
  






@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is PermissionInitial);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
    return 'PermissionState.initial()';
}


}




/// @nodoc


class PermissionChecking implements PermissionState {
  const PermissionChecking();
  






@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is PermissionChecking);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
    return 'PermissionState.checking()';
}


}




/// @nodoc


class PermissionLoading implements PermissionState {
  const PermissionLoading();
  






@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is PermissionLoading);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
    return 'PermissionState.loading()';
}


}




/// @nodoc


class PermissionSuccess implements PermissionState {
  const PermissionSuccess();
  






@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is PermissionSuccess);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
    return 'PermissionState.success()';
}


}




// dart format on
