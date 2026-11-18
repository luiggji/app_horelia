// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'code_state.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$CodeState {

 int get secondsToResend;
/// Create a copy of CodeState
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$CodeStateCopyWith<CodeState> get copyWith => _$CodeStateCopyWithImpl<CodeState>(this as CodeState, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as CodeState;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is CodeState&&(identical(other.secondsToResend, _this.secondsToResend) || other.secondsToResend == _this.secondsToResend));
}


@override
int get hashCode {
  final _this = this as CodeState;
  return Object.hash(runtimeType,_this.secondsToResend);
}

@override
String toString() {
  final _this = this as CodeState;
  return 'CodeState(secondsToResend: ${_this.secondsToResend})';
}


}

/// @nodoc
abstract mixin class $CodeStateCopyWith<$Res>  {
  factory $CodeStateCopyWith(CodeState value, $Res Function(CodeState) _then) = _$CodeStateCopyWithImpl;
@useResult
$Res call({
 int secondsToResend
});




}
/// @nodoc
class _$CodeStateCopyWithImpl<$Res>
    implements $CodeStateCopyWith<$Res> {
  _$CodeStateCopyWithImpl(this._self, this._then);

  final CodeState _self;
  final $Res Function(CodeState) _then;

/// Create a copy of CodeState
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? secondsToResend = null,}) {
  return _then(_self.copyWith(
secondsToResend: null == secondsToResend ? _self.secondsToResend : secondsToResend // ignore: cast_nullable_to_non_nullable
as int,
  ));
}

}


/// Adds pattern-matching-related methods to [CodeState].
extension CodeStatePatterns on CodeState {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>({TResult Function( CodeInitial value)?  initial,TResult Function( CodeLoading value)?  loading,TResult Function( CodeWrong value)?  wrongCode,TResult Function( CodeFailure value)?  failure,TResult Function( CodeSuccess value)?  success,required TResult orElse(),}){
final _that = this;
switch (_that) {
case CodeInitial() when initial != null:
return initial(_that);case CodeLoading() when loading != null:
return loading(_that);case CodeWrong() when wrongCode != null:
return wrongCode(_that);case CodeFailure() when failure != null:
return failure(_that);case CodeSuccess() when success != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>({required TResult Function( CodeInitial value)  initial,required TResult Function( CodeLoading value)  loading,required TResult Function( CodeWrong value)  wrongCode,required TResult Function( CodeFailure value)  failure,required TResult Function( CodeSuccess value)  success,}){
final _that = this;
switch (_that) {
case CodeInitial():
return initial(_that);case CodeLoading():
return loading(_that);case CodeWrong():
return wrongCode(_that);case CodeFailure():
return failure(_that);case CodeSuccess():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>({TResult? Function( CodeInitial value)?  initial,TResult? Function( CodeLoading value)?  loading,TResult? Function( CodeWrong value)?  wrongCode,TResult? Function( CodeFailure value)?  failure,TResult? Function( CodeSuccess value)?  success,}){
final _that = this;
switch (_that) {
case CodeInitial() when initial != null:
return initial(_that);case CodeLoading() when loading != null:
return loading(_that);case CodeWrong() when wrongCode != null:
return wrongCode(_that);case CodeFailure() when failure != null:
return failure(_that);case CodeSuccess() when success != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>({TResult Function( int secondsToResend)?  initial,TResult Function( int secondsToResend)?  loading,TResult Function( int secondsToResend)?  wrongCode,TResult Function( AppFailure failure,  int secondsToResend)?  failure,TResult Function( bool needsProfile,  int secondsToResend)?  success,required TResult orElse(),}) {final _that = this;
switch (_that) {
case CodeInitial() when initial != null:
return initial(_that.secondsToResend);case CodeLoading() when loading != null:
return loading(_that.secondsToResend);case CodeWrong() when wrongCode != null:
return wrongCode(_that.secondsToResend);case CodeFailure() when failure != null:
return failure(_that.failure,_that.secondsToResend);case CodeSuccess() when success != null:
return success(_that.needsProfile,_that.secondsToResend);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>({required TResult Function( int secondsToResend)  initial,required TResult Function( int secondsToResend)  loading,required TResult Function( int secondsToResend)  wrongCode,required TResult Function( AppFailure failure,  int secondsToResend)  failure,required TResult Function( bool needsProfile,  int secondsToResend)  success,}) {final _that = this;
switch (_that) {
case CodeInitial():
return initial(_that.secondsToResend);case CodeLoading():
return loading(_that.secondsToResend);case CodeWrong():
return wrongCode(_that.secondsToResend);case CodeFailure():
return failure(_that.failure,_that.secondsToResend);case CodeSuccess():
return success(_that.needsProfile,_that.secondsToResend);}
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>({TResult? Function( int secondsToResend)?  initial,TResult? Function( int secondsToResend)?  loading,TResult? Function( int secondsToResend)?  wrongCode,TResult? Function( AppFailure failure,  int secondsToResend)?  failure,TResult? Function( bool needsProfile,  int secondsToResend)?  success,}) {final _that = this;
switch (_that) {
case CodeInitial() when initial != null:
return initial(_that.secondsToResend);case CodeLoading() when loading != null:
return loading(_that.secondsToResend);case CodeWrong() when wrongCode != null:
return wrongCode(_that.secondsToResend);case CodeFailure() when failure != null:
return failure(_that.failure,_that.secondsToResend);case CodeSuccess() when success != null:
return success(_that.needsProfile,_that.secondsToResend);case _:
  return null;

}
}

}

/// @nodoc


class CodeInitial implements CodeState {
  const CodeInitial({required this.secondsToResend});
  

@override final  int secondsToResend;

/// Create a copy of CodeState
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$CodeInitialCopyWith<CodeInitial> get copyWith => _$CodeInitialCopyWithImpl<CodeInitial>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is CodeInitial&&(identical(other.secondsToResend, secondsToResend) || other.secondsToResend == secondsToResend));
}


@override
int get hashCode {
    return Object.hash(runtimeType,secondsToResend);
}

@override
String toString() {
    return 'CodeState.initial(secondsToResend: $secondsToResend)';
}


}

/// @nodoc
abstract mixin class $CodeInitialCopyWith<$Res> implements $CodeStateCopyWith<$Res> {
  factory $CodeInitialCopyWith(CodeInitial value, $Res Function(CodeInitial) _then) = _$CodeInitialCopyWithImpl;
@override @useResult
$Res call({
 int secondsToResend
});




}
/// @nodoc
class _$CodeInitialCopyWithImpl<$Res>
    implements $CodeInitialCopyWith<$Res> {
  _$CodeInitialCopyWithImpl(this._self, this._then);

  final CodeInitial _self;
  final $Res Function(CodeInitial) _then;

/// Create a copy of CodeState
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? secondsToResend = null,}) {
  return _then(CodeInitial(
secondsToResend: null == secondsToResend ? _self.secondsToResend : secondsToResend // ignore: cast_nullable_to_non_nullable
as int,
  ));
}


}

/// @nodoc


class CodeLoading implements CodeState {
  const CodeLoading({required this.secondsToResend});
  

@override final  int secondsToResend;

/// Create a copy of CodeState
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$CodeLoadingCopyWith<CodeLoading> get copyWith => _$CodeLoadingCopyWithImpl<CodeLoading>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is CodeLoading&&(identical(other.secondsToResend, secondsToResend) || other.secondsToResend == secondsToResend));
}


@override
int get hashCode {
    return Object.hash(runtimeType,secondsToResend);
}

@override
String toString() {
    return 'CodeState.loading(secondsToResend: $secondsToResend)';
}


}

/// @nodoc
abstract mixin class $CodeLoadingCopyWith<$Res> implements $CodeStateCopyWith<$Res> {
  factory $CodeLoadingCopyWith(CodeLoading value, $Res Function(CodeLoading) _then) = _$CodeLoadingCopyWithImpl;
@override @useResult
$Res call({
 int secondsToResend
});




}
/// @nodoc
class _$CodeLoadingCopyWithImpl<$Res>
    implements $CodeLoadingCopyWith<$Res> {
  _$CodeLoadingCopyWithImpl(this._self, this._then);

  final CodeLoading _self;
  final $Res Function(CodeLoading) _then;

/// Create a copy of CodeState
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? secondsToResend = null,}) {
  return _then(CodeLoading(
secondsToResend: null == secondsToResend ? _self.secondsToResend : secondsToResend // ignore: cast_nullable_to_non_nullable
as int,
  ));
}


}

/// @nodoc


class CodeWrong implements CodeState {
  const CodeWrong({required this.secondsToResend});
  

@override final  int secondsToResend;

/// Create a copy of CodeState
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$CodeWrongCopyWith<CodeWrong> get copyWith => _$CodeWrongCopyWithImpl<CodeWrong>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is CodeWrong&&(identical(other.secondsToResend, secondsToResend) || other.secondsToResend == secondsToResend));
}


@override
int get hashCode {
    return Object.hash(runtimeType,secondsToResend);
}

@override
String toString() {
    return 'CodeState.wrongCode(secondsToResend: $secondsToResend)';
}


}

/// @nodoc
abstract mixin class $CodeWrongCopyWith<$Res> implements $CodeStateCopyWith<$Res> {
  factory $CodeWrongCopyWith(CodeWrong value, $Res Function(CodeWrong) _then) = _$CodeWrongCopyWithImpl;
@override @useResult
$Res call({
 int secondsToResend
});




}
/// @nodoc
class _$CodeWrongCopyWithImpl<$Res>
    implements $CodeWrongCopyWith<$Res> {
  _$CodeWrongCopyWithImpl(this._self, this._then);

  final CodeWrong _self;
  final $Res Function(CodeWrong) _then;

/// Create a copy of CodeState
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? secondsToResend = null,}) {
  return _then(CodeWrong(
secondsToResend: null == secondsToResend ? _self.secondsToResend : secondsToResend // ignore: cast_nullable_to_non_nullable
as int,
  ));
}


}

/// @nodoc


class CodeFailure implements CodeState {
  const CodeFailure({required this.failure, required this.secondsToResend});
  

 final  AppFailure failure;
@override final  int secondsToResend;

/// Create a copy of CodeState
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$CodeFailureCopyWith<CodeFailure> get copyWith => _$CodeFailureCopyWithImpl<CodeFailure>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is CodeFailure&&(identical(other.failure, failure) || other.failure == failure)&&(identical(other.secondsToResend, secondsToResend) || other.secondsToResend == secondsToResend));
}


@override
int get hashCode {
    return Object.hash(runtimeType,failure,secondsToResend);
}

@override
String toString() {
    return 'CodeState.failure(failure: $failure, secondsToResend: $secondsToResend)';
}


}

/// @nodoc
abstract mixin class $CodeFailureCopyWith<$Res> implements $CodeStateCopyWith<$Res> {
  factory $CodeFailureCopyWith(CodeFailure value, $Res Function(CodeFailure) _then) = _$CodeFailureCopyWithImpl;
@override @useResult
$Res call({
 AppFailure failure, int secondsToResend
});




}
/// @nodoc
class _$CodeFailureCopyWithImpl<$Res>
    implements $CodeFailureCopyWith<$Res> {
  _$CodeFailureCopyWithImpl(this._self, this._then);

  final CodeFailure _self;
  final $Res Function(CodeFailure) _then;

/// Create a copy of CodeState
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? failure = null,Object? secondsToResend = null,}) {
  return _then(CodeFailure(
failure: null == failure ? _self.failure : failure // ignore: cast_nullable_to_non_nullable
as AppFailure,secondsToResend: null == secondsToResend ? _self.secondsToResend : secondsToResend // ignore: cast_nullable_to_non_nullable
as int,
  ));
}


}

/// @nodoc


class CodeSuccess implements CodeState {
  const CodeSuccess({required this.needsProfile, required this.secondsToResend});
  

 final  bool needsProfile;
@override final  int secondsToResend;

/// Create a copy of CodeState
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$CodeSuccessCopyWith<CodeSuccess> get copyWith => _$CodeSuccessCopyWithImpl<CodeSuccess>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is CodeSuccess&&(identical(other.needsProfile, needsProfile) || other.needsProfile == needsProfile)&&(identical(other.secondsToResend, secondsToResend) || other.secondsToResend == secondsToResend));
}


@override
int get hashCode {
    return Object.hash(runtimeType,needsProfile,secondsToResend);
}

@override
String toString() {
    return 'CodeState.success(needsProfile: $needsProfile, secondsToResend: $secondsToResend)';
}


}

/// @nodoc
abstract mixin class $CodeSuccessCopyWith<$Res> implements $CodeStateCopyWith<$Res> {
  factory $CodeSuccessCopyWith(CodeSuccess value, $Res Function(CodeSuccess) _then) = _$CodeSuccessCopyWithImpl;
@override @useResult
$Res call({
 bool needsProfile, int secondsToResend
});




}
/// @nodoc
class _$CodeSuccessCopyWithImpl<$Res>
    implements $CodeSuccessCopyWith<$Res> {
  _$CodeSuccessCopyWithImpl(this._self, this._then);

  final CodeSuccess _self;
  final $Res Function(CodeSuccess) _then;

/// Create a copy of CodeState
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? needsProfile = null,Object? secondsToResend = null,}) {
  return _then(CodeSuccess(
needsProfile: null == needsProfile ? _self.needsProfile : needsProfile // ignore: cast_nullable_to_non_nullable
as bool,secondsToResend: null == secondsToResend ? _self.secondsToResend : secondsToResend // ignore: cast_nullable_to_non_nullable
as int,
  ));
}


}

// dart format on
