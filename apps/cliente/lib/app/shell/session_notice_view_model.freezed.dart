// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'session_notice_view_model.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$SessionNoticeState {





@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is SessionNoticeState);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
    return 'SessionNoticeState()';
}


}

/// @nodoc
class $SessionNoticeStateCopyWith<$Res>  {
$SessionNoticeStateCopyWith(SessionNoticeState _, $Res Function(SessionNoticeState) __);
}


/// Adds pattern-matching-related methods to [SessionNoticeState].
extension SessionNoticeStatePatterns on SessionNoticeState {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>({TResult Function( SessionNoticeIdle value)?  idle,TResult Function( SessionNoticeEnded value)?  ended,required TResult orElse(),}){
final _that = this;
switch (_that) {
case SessionNoticeIdle() when idle != null:
return idle(_that);case SessionNoticeEnded() when ended != null:
return ended(_that);case _:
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

@optionalTypeArgs TResult map<TResult extends Object?>({required TResult Function( SessionNoticeIdle value)  idle,required TResult Function( SessionNoticeEnded value)  ended,}){
final _that = this;
switch (_that) {
case SessionNoticeIdle():
return idle(_that);case SessionNoticeEnded():
return ended(_that);}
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>({TResult? Function( SessionNoticeIdle value)?  idle,TResult? Function( SessionNoticeEnded value)?  ended,}){
final _that = this;
switch (_that) {
case SessionNoticeIdle() when idle != null:
return idle(_that);case SessionNoticeEnded() when ended != null:
return ended(_that);case _:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>({TResult Function()?  idle,TResult Function()?  ended,required TResult orElse(),}) {final _that = this;
switch (_that) {
case SessionNoticeIdle() when idle != null:
return idle();case SessionNoticeEnded() when ended != null:
return ended();case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>({required TResult Function()  idle,required TResult Function()  ended,}) {final _that = this;
switch (_that) {
case SessionNoticeIdle():
return idle();case SessionNoticeEnded():
return ended();}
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>({TResult? Function()?  idle,TResult? Function()?  ended,}) {final _that = this;
switch (_that) {
case SessionNoticeIdle() when idle != null:
return idle();case SessionNoticeEnded() when ended != null:
return ended();case _:
  return null;

}
}

}

/// @nodoc


class SessionNoticeIdle implements SessionNoticeState {
  const SessionNoticeIdle();
  






@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is SessionNoticeIdle);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
    return 'SessionNoticeState.idle()';
}


}




/// @nodoc


class SessionNoticeEnded implements SessionNoticeState {
  const SessionNoticeEnded();
  






@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is SessionNoticeEnded);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
    return 'SessionNoticeState.ended()';
}


}




// dart format on
