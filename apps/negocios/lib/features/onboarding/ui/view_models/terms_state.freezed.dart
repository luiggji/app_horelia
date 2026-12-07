// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'terms_state.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$TermsState {





@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is TermsState);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
    return 'TermsState()';
}


}

/// @nodoc
class $TermsStateCopyWith<$Res>  {
$TermsStateCopyWith(TermsState _, $Res Function(TermsState) __);
}


/// Adds pattern-matching-related methods to [TermsState].
extension TermsStatePatterns on TermsState {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>({TResult Function( TermsLoading value)?  loading,TResult Function( TermsReady value)?  ready,TResult Function( TermsAccepting value)?  accepting,TResult Function( TermsDone value)?  done,TResult Function( TermsFailure value)?  failure,required TResult orElse(),}){
final _that = this;
switch (_that) {
case TermsLoading() when loading != null:
return loading(_that);case TermsReady() when ready != null:
return ready(_that);case TermsAccepting() when accepting != null:
return accepting(_that);case TermsDone() when done != null:
return done(_that);case TermsFailure() when failure != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>({required TResult Function( TermsLoading value)  loading,required TResult Function( TermsReady value)  ready,required TResult Function( TermsAccepting value)  accepting,required TResult Function( TermsDone value)  done,required TResult Function( TermsFailure value)  failure,}){
final _that = this;
switch (_that) {
case TermsLoading():
return loading(_that);case TermsReady():
return ready(_that);case TermsAccepting():
return accepting(_that);case TermsDone():
return done(_that);case TermsFailure():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>({TResult? Function( TermsLoading value)?  loading,TResult? Function( TermsReady value)?  ready,TResult? Function( TermsAccepting value)?  accepting,TResult? Function( TermsDone value)?  done,TResult? Function( TermsFailure value)?  failure,}){
final _that = this;
switch (_that) {
case TermsLoading() when loading != null:
return loading(_that);case TermsReady() when ready != null:
return ready(_that);case TermsAccepting() when accepting != null:
return accepting(_that);case TermsDone() when done != null:
return done(_that);case TermsFailure() when failure != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>({TResult Function()?  loading,TResult Function( SalonAccess access,  String? salonName,  bool outdated,  AppFailure? failure)?  ready,TResult Function( SalonAccess access,  String? salonName)?  accepting,TResult Function()?  done,TResult Function( AppFailure failure)?  failure,required TResult orElse(),}) {final _that = this;
switch (_that) {
case TermsLoading() when loading != null:
return loading();case TermsReady() when ready != null:
return ready(_that.access,_that.salonName,_that.outdated,_that.failure);case TermsAccepting() when accepting != null:
return accepting(_that.access,_that.salonName);case TermsDone() when done != null:
return done();case TermsFailure() when failure != null:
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

@optionalTypeArgs TResult when<TResult extends Object?>({required TResult Function()  loading,required TResult Function( SalonAccess access,  String? salonName,  bool outdated,  AppFailure? failure)  ready,required TResult Function( SalonAccess access,  String? salonName)  accepting,required TResult Function()  done,required TResult Function( AppFailure failure)  failure,}) {final _that = this;
switch (_that) {
case TermsLoading():
return loading();case TermsReady():
return ready(_that.access,_that.salonName,_that.outdated,_that.failure);case TermsAccepting():
return accepting(_that.access,_that.salonName);case TermsDone():
return done();case TermsFailure():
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>({TResult? Function()?  loading,TResult? Function( SalonAccess access,  String? salonName,  bool outdated,  AppFailure? failure)?  ready,TResult? Function( SalonAccess access,  String? salonName)?  accepting,TResult? Function()?  done,TResult? Function( AppFailure failure)?  failure,}) {final _that = this;
switch (_that) {
case TermsLoading() when loading != null:
return loading();case TermsReady() when ready != null:
return ready(_that.access,_that.salonName,_that.outdated,_that.failure);case TermsAccepting() when accepting != null:
return accepting(_that.access,_that.salonName);case TermsDone() when done != null:
return done();case TermsFailure() when failure != null:
return failure(_that.failure);case _:
  return null;

}
}

}

/// @nodoc


class TermsLoading implements TermsState {
  const TermsLoading();
  






@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is TermsLoading);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
    return 'TermsState.loading()';
}


}




/// @nodoc


class TermsReady implements TermsState {
  const TermsReady({required this.access, this.salonName, this.outdated = false, this.failure});
  

 final  SalonAccess access;
 final  String? salonName;
@JsonKey() final  bool outdated;
 final  AppFailure? failure;

/// Create a copy of TermsState
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$TermsReadyCopyWith<TermsReady> get copyWith => _$TermsReadyCopyWithImpl<TermsReady>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is TermsReady&&(identical(other.access, access) || other.access == access)&&(identical(other.salonName, salonName) || other.salonName == salonName)&&(identical(other.outdated, outdated) || other.outdated == outdated)&&(identical(other.failure, failure) || other.failure == failure));
}


@override
int get hashCode {
    return Object.hash(runtimeType,access,salonName,outdated,failure);
}

@override
String toString() {
    return 'TermsState.ready(access: $access, salonName: $salonName, outdated: $outdated, failure: $failure)';
}


}

/// @nodoc
abstract mixin class $TermsReadyCopyWith<$Res> implements $TermsStateCopyWith<$Res> {
  factory $TermsReadyCopyWith(TermsReady value, $Res Function(TermsReady) _then) = _$TermsReadyCopyWithImpl;
@useResult
$Res call({
 SalonAccess access, String? salonName, bool outdated, AppFailure? failure
});




}
/// @nodoc
class _$TermsReadyCopyWithImpl<$Res>
    implements $TermsReadyCopyWith<$Res> {
  _$TermsReadyCopyWithImpl(this._self, this._then);

  final TermsReady _self;
  final $Res Function(TermsReady) _then;

/// Create a copy of TermsState
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? access = null,Object? salonName = freezed,Object? outdated = null,Object? failure = freezed,}) {
  return _then(TermsReady(
access: null == access ? _self.access : access // ignore: cast_nullable_to_non_nullable
as SalonAccess,salonName: freezed == salonName ? _self.salonName : salonName // ignore: cast_nullable_to_non_nullable
as String?,outdated: null == outdated ? _self.outdated : outdated // ignore: cast_nullable_to_non_nullable
as bool,failure: freezed == failure ? _self.failure : failure // ignore: cast_nullable_to_non_nullable
as AppFailure?,
  ));
}


}

/// @nodoc


class TermsAccepting implements TermsState {
  const TermsAccepting({required this.access, this.salonName});
  

 final  SalonAccess access;
 final  String? salonName;

/// Create a copy of TermsState
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$TermsAcceptingCopyWith<TermsAccepting> get copyWith => _$TermsAcceptingCopyWithImpl<TermsAccepting>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is TermsAccepting&&(identical(other.access, access) || other.access == access)&&(identical(other.salonName, salonName) || other.salonName == salonName));
}


@override
int get hashCode {
    return Object.hash(runtimeType,access,salonName);
}

@override
String toString() {
    return 'TermsState.accepting(access: $access, salonName: $salonName)';
}


}

/// @nodoc
abstract mixin class $TermsAcceptingCopyWith<$Res> implements $TermsStateCopyWith<$Res> {
  factory $TermsAcceptingCopyWith(TermsAccepting value, $Res Function(TermsAccepting) _then) = _$TermsAcceptingCopyWithImpl;
@useResult
$Res call({
 SalonAccess access, String? salonName
});




}
/// @nodoc
class _$TermsAcceptingCopyWithImpl<$Res>
    implements $TermsAcceptingCopyWith<$Res> {
  _$TermsAcceptingCopyWithImpl(this._self, this._then);

  final TermsAccepting _self;
  final $Res Function(TermsAccepting) _then;

/// Create a copy of TermsState
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? access = null,Object? salonName = freezed,}) {
  return _then(TermsAccepting(
access: null == access ? _self.access : access // ignore: cast_nullable_to_non_nullable
as SalonAccess,salonName: freezed == salonName ? _self.salonName : salonName // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}


}

/// @nodoc


class TermsDone implements TermsState {
  const TermsDone();
  






@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is TermsDone);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
    return 'TermsState.done()';
}


}




/// @nodoc


class TermsFailure implements TermsState {
  const TermsFailure(this.failure);
  

 final  AppFailure failure;

/// Create a copy of TermsState
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$TermsFailureCopyWith<TermsFailure> get copyWith => _$TermsFailureCopyWithImpl<TermsFailure>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is TermsFailure&&(identical(other.failure, failure) || other.failure == failure));
}


@override
int get hashCode {
    return Object.hash(runtimeType,failure);
}

@override
String toString() {
    return 'TermsState.failure(failure: $failure)';
}


}

/// @nodoc
abstract mixin class $TermsFailureCopyWith<$Res> implements $TermsStateCopyWith<$Res> {
  factory $TermsFailureCopyWith(TermsFailure value, $Res Function(TermsFailure) _then) = _$TermsFailureCopyWithImpl;
@useResult
$Res call({
 AppFailure failure
});




}
/// @nodoc
class _$TermsFailureCopyWithImpl<$Res>
    implements $TermsFailureCopyWith<$Res> {
  _$TermsFailureCopyWithImpl(this._self, this._then);

  final TermsFailure _self;
  final $Res Function(TermsFailure) _then;

/// Create a copy of TermsState
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? failure = null,}) {
  return _then(TermsFailure(
null == failure ? _self.failure : failure // ignore: cast_nullable_to_non_nullable
as AppFailure,
  ));
}


}

// dart format on
