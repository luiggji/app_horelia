// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'second_step_state.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$EnrollState {





@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is EnrollState);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
    return 'EnrollState()';
}


}

/// @nodoc
class $EnrollStateCopyWith<$Res>  {
$EnrollStateCopyWith(EnrollState _, $Res Function(EnrollState) __);
}


/// Adds pattern-matching-related methods to [EnrollState].
extension EnrollStatePatterns on EnrollState {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>({TResult Function( EnrollLoading value)?  loading,TResult Function( EnrollScanning value)?  scanning,TResult Function( EnrollConfirming value)?  confirming,TResult Function( EnrollCodes value)?  codes,TResult Function( EnrollCodesFailed value)?  codesFailed,TResult Function( EnrollFailure value)?  failure,required TResult orElse(),}){
final _that = this;
switch (_that) {
case EnrollLoading() when loading != null:
return loading(_that);case EnrollScanning() when scanning != null:
return scanning(_that);case EnrollConfirming() when confirming != null:
return confirming(_that);case EnrollCodes() when codes != null:
return codes(_that);case EnrollCodesFailed() when codesFailed != null:
return codesFailed(_that);case EnrollFailure() when failure != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>({required TResult Function( EnrollLoading value)  loading,required TResult Function( EnrollScanning value)  scanning,required TResult Function( EnrollConfirming value)  confirming,required TResult Function( EnrollCodes value)  codes,required TResult Function( EnrollCodesFailed value)  codesFailed,required TResult Function( EnrollFailure value)  failure,}){
final _that = this;
switch (_that) {
case EnrollLoading():
return loading(_that);case EnrollScanning():
return scanning(_that);case EnrollConfirming():
return confirming(_that);case EnrollCodes():
return codes(_that);case EnrollCodesFailed():
return codesFailed(_that);case EnrollFailure():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>({TResult? Function( EnrollLoading value)?  loading,TResult? Function( EnrollScanning value)?  scanning,TResult? Function( EnrollConfirming value)?  confirming,TResult? Function( EnrollCodes value)?  codes,TResult? Function( EnrollCodesFailed value)?  codesFailed,TResult? Function( EnrollFailure value)?  failure,}){
final _that = this;
switch (_that) {
case EnrollLoading() when loading != null:
return loading(_that);case EnrollScanning() when scanning != null:
return scanning(_that);case EnrollConfirming() when confirming != null:
return confirming(_that);case EnrollCodes() when codes != null:
return codes(_that);case EnrollCodesFailed() when codesFailed != null:
return codesFailed(_that);case EnrollFailure() when failure != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>({TResult Function()?  loading,TResult Function( MfaEnrollment enrollment,  bool wrongCode,  DateTime? lockedUntil,  AppFailure? failure)?  scanning,TResult Function( MfaEnrollment enrollment)?  confirming,TResult Function( RecoveryCodes codes)?  codes,TResult Function( AppFailure failure)?  codesFailed,TResult Function( AppFailure failure)?  failure,required TResult orElse(),}) {final _that = this;
switch (_that) {
case EnrollLoading() when loading != null:
return loading();case EnrollScanning() when scanning != null:
return scanning(_that.enrollment,_that.wrongCode,_that.lockedUntil,_that.failure);case EnrollConfirming() when confirming != null:
return confirming(_that.enrollment);case EnrollCodes() when codes != null:
return codes(_that.codes);case EnrollCodesFailed() when codesFailed != null:
return codesFailed(_that.failure);case EnrollFailure() when failure != null:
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

@optionalTypeArgs TResult when<TResult extends Object?>({required TResult Function()  loading,required TResult Function( MfaEnrollment enrollment,  bool wrongCode,  DateTime? lockedUntil,  AppFailure? failure)  scanning,required TResult Function( MfaEnrollment enrollment)  confirming,required TResult Function( RecoveryCodes codes)  codes,required TResult Function( AppFailure failure)  codesFailed,required TResult Function( AppFailure failure)  failure,}) {final _that = this;
switch (_that) {
case EnrollLoading():
return loading();case EnrollScanning():
return scanning(_that.enrollment,_that.wrongCode,_that.lockedUntil,_that.failure);case EnrollConfirming():
return confirming(_that.enrollment);case EnrollCodes():
return codes(_that.codes);case EnrollCodesFailed():
return codesFailed(_that.failure);case EnrollFailure():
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>({TResult? Function()?  loading,TResult? Function( MfaEnrollment enrollment,  bool wrongCode,  DateTime? lockedUntil,  AppFailure? failure)?  scanning,TResult? Function( MfaEnrollment enrollment)?  confirming,TResult? Function( RecoveryCodes codes)?  codes,TResult? Function( AppFailure failure)?  codesFailed,TResult? Function( AppFailure failure)?  failure,}) {final _that = this;
switch (_that) {
case EnrollLoading() when loading != null:
return loading();case EnrollScanning() when scanning != null:
return scanning(_that.enrollment,_that.wrongCode,_that.lockedUntil,_that.failure);case EnrollConfirming() when confirming != null:
return confirming(_that.enrollment);case EnrollCodes() when codes != null:
return codes(_that.codes);case EnrollCodesFailed() when codesFailed != null:
return codesFailed(_that.failure);case EnrollFailure() when failure != null:
return failure(_that.failure);case _:
  return null;

}
}

}

/// @nodoc


class EnrollLoading implements EnrollState {
  const EnrollLoading();
  






@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is EnrollLoading);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
    return 'EnrollState.loading()';
}


}




/// @nodoc


class EnrollScanning implements EnrollState {
  const EnrollScanning(this.enrollment, {this.wrongCode = false, this.lockedUntil, this.failure});
  

 final  MfaEnrollment enrollment;
@JsonKey() final  bool wrongCode;
 final  DateTime? lockedUntil;
 final  AppFailure? failure;

/// Create a copy of EnrollState
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$EnrollScanningCopyWith<EnrollScanning> get copyWith => _$EnrollScanningCopyWithImpl<EnrollScanning>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is EnrollScanning&&(identical(other.enrollment, enrollment) || other.enrollment == enrollment)&&(identical(other.wrongCode, wrongCode) || other.wrongCode == wrongCode)&&(identical(other.lockedUntil, lockedUntil) || other.lockedUntil == lockedUntil)&&(identical(other.failure, failure) || other.failure == failure));
}


@override
int get hashCode {
    return Object.hash(runtimeType,enrollment,wrongCode,lockedUntil,failure);
}

@override
String toString() {
    return 'EnrollState.scanning(enrollment: $enrollment, wrongCode: $wrongCode, lockedUntil: $lockedUntil, failure: $failure)';
}


}

/// @nodoc
abstract mixin class $EnrollScanningCopyWith<$Res> implements $EnrollStateCopyWith<$Res> {
  factory $EnrollScanningCopyWith(EnrollScanning value, $Res Function(EnrollScanning) _then) = _$EnrollScanningCopyWithImpl;
@useResult
$Res call({
 MfaEnrollment enrollment, bool wrongCode, DateTime? lockedUntil, AppFailure? failure
});




}
/// @nodoc
class _$EnrollScanningCopyWithImpl<$Res>
    implements $EnrollScanningCopyWith<$Res> {
  _$EnrollScanningCopyWithImpl(this._self, this._then);

  final EnrollScanning _self;
  final $Res Function(EnrollScanning) _then;

/// Create a copy of EnrollState
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? enrollment = null,Object? wrongCode = null,Object? lockedUntil = freezed,Object? failure = freezed,}) {
  return _then(EnrollScanning(
null == enrollment ? _self.enrollment : enrollment // ignore: cast_nullable_to_non_nullable
as MfaEnrollment,wrongCode: null == wrongCode ? _self.wrongCode : wrongCode // ignore: cast_nullable_to_non_nullable
as bool,lockedUntil: freezed == lockedUntil ? _self.lockedUntil : lockedUntil // ignore: cast_nullable_to_non_nullable
as DateTime?,failure: freezed == failure ? _self.failure : failure // ignore: cast_nullable_to_non_nullable
as AppFailure?,
  ));
}


}

/// @nodoc


class EnrollConfirming implements EnrollState {
  const EnrollConfirming(this.enrollment);
  

 final  MfaEnrollment enrollment;

/// Create a copy of EnrollState
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$EnrollConfirmingCopyWith<EnrollConfirming> get copyWith => _$EnrollConfirmingCopyWithImpl<EnrollConfirming>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is EnrollConfirming&&(identical(other.enrollment, enrollment) || other.enrollment == enrollment));
}


@override
int get hashCode {
    return Object.hash(runtimeType,enrollment);
}

@override
String toString() {
    return 'EnrollState.confirming(enrollment: $enrollment)';
}


}

/// @nodoc
abstract mixin class $EnrollConfirmingCopyWith<$Res> implements $EnrollStateCopyWith<$Res> {
  factory $EnrollConfirmingCopyWith(EnrollConfirming value, $Res Function(EnrollConfirming) _then) = _$EnrollConfirmingCopyWithImpl;
@useResult
$Res call({
 MfaEnrollment enrollment
});




}
/// @nodoc
class _$EnrollConfirmingCopyWithImpl<$Res>
    implements $EnrollConfirmingCopyWith<$Res> {
  _$EnrollConfirmingCopyWithImpl(this._self, this._then);

  final EnrollConfirming _self;
  final $Res Function(EnrollConfirming) _then;

/// Create a copy of EnrollState
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? enrollment = null,}) {
  return _then(EnrollConfirming(
null == enrollment ? _self.enrollment : enrollment // ignore: cast_nullable_to_non_nullable
as MfaEnrollment,
  ));
}


}

/// @nodoc


class EnrollCodes implements EnrollState {
  const EnrollCodes(this.codes);
  

 final  RecoveryCodes codes;

/// Create a copy of EnrollState
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$EnrollCodesCopyWith<EnrollCodes> get copyWith => _$EnrollCodesCopyWithImpl<EnrollCodes>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is EnrollCodes&&(identical(other.codes, codes) || other.codes == codes));
}


@override
int get hashCode {
    return Object.hash(runtimeType,codes);
}

@override
String toString() {
    return 'EnrollState.codes(codes: $codes)';
}


}

/// @nodoc
abstract mixin class $EnrollCodesCopyWith<$Res> implements $EnrollStateCopyWith<$Res> {
  factory $EnrollCodesCopyWith(EnrollCodes value, $Res Function(EnrollCodes) _then) = _$EnrollCodesCopyWithImpl;
@useResult
$Res call({
 RecoveryCodes codes
});




}
/// @nodoc
class _$EnrollCodesCopyWithImpl<$Res>
    implements $EnrollCodesCopyWith<$Res> {
  _$EnrollCodesCopyWithImpl(this._self, this._then);

  final EnrollCodes _self;
  final $Res Function(EnrollCodes) _then;

/// Create a copy of EnrollState
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? codes = null,}) {
  return _then(EnrollCodes(
null == codes ? _self.codes : codes // ignore: cast_nullable_to_non_nullable
as RecoveryCodes,
  ));
}


}

/// @nodoc


class EnrollCodesFailed implements EnrollState {
  const EnrollCodesFailed(this.failure);
  

 final  AppFailure failure;

/// Create a copy of EnrollState
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$EnrollCodesFailedCopyWith<EnrollCodesFailed> get copyWith => _$EnrollCodesFailedCopyWithImpl<EnrollCodesFailed>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is EnrollCodesFailed&&(identical(other.failure, failure) || other.failure == failure));
}


@override
int get hashCode {
    return Object.hash(runtimeType,failure);
}

@override
String toString() {
    return 'EnrollState.codesFailed(failure: $failure)';
}


}

/// @nodoc
abstract mixin class $EnrollCodesFailedCopyWith<$Res> implements $EnrollStateCopyWith<$Res> {
  factory $EnrollCodesFailedCopyWith(EnrollCodesFailed value, $Res Function(EnrollCodesFailed) _then) = _$EnrollCodesFailedCopyWithImpl;
@useResult
$Res call({
 AppFailure failure
});




}
/// @nodoc
class _$EnrollCodesFailedCopyWithImpl<$Res>
    implements $EnrollCodesFailedCopyWith<$Res> {
  _$EnrollCodesFailedCopyWithImpl(this._self, this._then);

  final EnrollCodesFailed _self;
  final $Res Function(EnrollCodesFailed) _then;

/// Create a copy of EnrollState
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? failure = null,}) {
  return _then(EnrollCodesFailed(
null == failure ? _self.failure : failure // ignore: cast_nullable_to_non_nullable
as AppFailure,
  ));
}


}

/// @nodoc


class EnrollFailure implements EnrollState {
  const EnrollFailure(this.failure);
  

 final  AppFailure failure;

/// Create a copy of EnrollState
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$EnrollFailureCopyWith<EnrollFailure> get copyWith => _$EnrollFailureCopyWithImpl<EnrollFailure>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is EnrollFailure&&(identical(other.failure, failure) || other.failure == failure));
}


@override
int get hashCode {
    return Object.hash(runtimeType,failure);
}

@override
String toString() {
    return 'EnrollState.failure(failure: $failure)';
}


}

/// @nodoc
abstract mixin class $EnrollFailureCopyWith<$Res> implements $EnrollStateCopyWith<$Res> {
  factory $EnrollFailureCopyWith(EnrollFailure value, $Res Function(EnrollFailure) _then) = _$EnrollFailureCopyWithImpl;
@useResult
$Res call({
 AppFailure failure
});




}
/// @nodoc
class _$EnrollFailureCopyWithImpl<$Res>
    implements $EnrollFailureCopyWith<$Res> {
  _$EnrollFailureCopyWithImpl(this._self, this._then);

  final EnrollFailure _self;
  final $Res Function(EnrollFailure) _then;

/// Create a copy of EnrollState
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? failure = null,}) {
  return _then(EnrollFailure(
null == failure ? _self.failure : failure // ignore: cast_nullable_to_non_nullable
as AppFailure,
  ));
}


}

/// @nodoc
mixin _$VerifyState {





@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is VerifyState);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
    return 'VerifyState()';
}


}

/// @nodoc
class $VerifyStateCopyWith<$Res>  {
$VerifyStateCopyWith(VerifyState _, $Res Function(VerifyState) __);
}


/// Adds pattern-matching-related methods to [VerifyState].
extension VerifyStatePatterns on VerifyState {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>({TResult Function( VerifyReady value)?  ready,TResult Function( VerifyChecking value)?  checking,TResult Function( VerifyLocked value)?  locked,TResult Function( VerifyRecovered value)?  recovered,TResult Function( VerifyDone value)?  done,required TResult orElse(),}){
final _that = this;
switch (_that) {
case VerifyReady() when ready != null:
return ready(_that);case VerifyChecking() when checking != null:
return checking(_that);case VerifyLocked() when locked != null:
return locked(_that);case VerifyRecovered() when recovered != null:
return recovered(_that);case VerifyDone() when done != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>({required TResult Function( VerifyReady value)  ready,required TResult Function( VerifyChecking value)  checking,required TResult Function( VerifyLocked value)  locked,required TResult Function( VerifyRecovered value)  recovered,required TResult Function( VerifyDone value)  done,}){
final _that = this;
switch (_that) {
case VerifyReady():
return ready(_that);case VerifyChecking():
return checking(_that);case VerifyLocked():
return locked(_that);case VerifyRecovered():
return recovered(_that);case VerifyDone():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>({TResult? Function( VerifyReady value)?  ready,TResult? Function( VerifyChecking value)?  checking,TResult? Function( VerifyLocked value)?  locked,TResult? Function( VerifyRecovered value)?  recovered,TResult? Function( VerifyDone value)?  done,}){
final _that = this;
switch (_that) {
case VerifyReady() when ready != null:
return ready(_that);case VerifyChecking() when checking != null:
return checking(_that);case VerifyLocked() when locked != null:
return locked(_that);case VerifyRecovered() when recovered != null:
return recovered(_that);case VerifyDone() when done != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>({TResult Function( VerifyMode mode,  bool wrongCode,  AppFailure? failure)?  ready,TResult Function( VerifyMode mode)?  checking,TResult Function( DateTime until)?  locked,TResult Function()?  recovered,TResult Function()?  done,required TResult orElse(),}) {final _that = this;
switch (_that) {
case VerifyReady() when ready != null:
return ready(_that.mode,_that.wrongCode,_that.failure);case VerifyChecking() when checking != null:
return checking(_that.mode);case VerifyLocked() when locked != null:
return locked(_that.until);case VerifyRecovered() when recovered != null:
return recovered();case VerifyDone() when done != null:
return done();case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>({required TResult Function( VerifyMode mode,  bool wrongCode,  AppFailure? failure)  ready,required TResult Function( VerifyMode mode)  checking,required TResult Function( DateTime until)  locked,required TResult Function()  recovered,required TResult Function()  done,}) {final _that = this;
switch (_that) {
case VerifyReady():
return ready(_that.mode,_that.wrongCode,_that.failure);case VerifyChecking():
return checking(_that.mode);case VerifyLocked():
return locked(_that.until);case VerifyRecovered():
return recovered();case VerifyDone():
return done();}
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>({TResult? Function( VerifyMode mode,  bool wrongCode,  AppFailure? failure)?  ready,TResult? Function( VerifyMode mode)?  checking,TResult? Function( DateTime until)?  locked,TResult? Function()?  recovered,TResult? Function()?  done,}) {final _that = this;
switch (_that) {
case VerifyReady() when ready != null:
return ready(_that.mode,_that.wrongCode,_that.failure);case VerifyChecking() when checking != null:
return checking(_that.mode);case VerifyLocked() when locked != null:
return locked(_that.until);case VerifyRecovered() when recovered != null:
return recovered();case VerifyDone() when done != null:
return done();case _:
  return null;

}
}

}

/// @nodoc


class VerifyReady implements VerifyState {
  const VerifyReady({this.mode = VerifyMode.app, this.wrongCode = false, this.failure});
  

@JsonKey() final  VerifyMode mode;
@JsonKey() final  bool wrongCode;
 final  AppFailure? failure;

/// Create a copy of VerifyState
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$VerifyReadyCopyWith<VerifyReady> get copyWith => _$VerifyReadyCopyWithImpl<VerifyReady>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is VerifyReady&&(identical(other.mode, mode) || other.mode == mode)&&(identical(other.wrongCode, wrongCode) || other.wrongCode == wrongCode)&&(identical(other.failure, failure) || other.failure == failure));
}


@override
int get hashCode {
    return Object.hash(runtimeType,mode,wrongCode,failure);
}

@override
String toString() {
    return 'VerifyState.ready(mode: $mode, wrongCode: $wrongCode, failure: $failure)';
}


}

/// @nodoc
abstract mixin class $VerifyReadyCopyWith<$Res> implements $VerifyStateCopyWith<$Res> {
  factory $VerifyReadyCopyWith(VerifyReady value, $Res Function(VerifyReady) _then) = _$VerifyReadyCopyWithImpl;
@useResult
$Res call({
 VerifyMode mode, bool wrongCode, AppFailure? failure
});




}
/// @nodoc
class _$VerifyReadyCopyWithImpl<$Res>
    implements $VerifyReadyCopyWith<$Res> {
  _$VerifyReadyCopyWithImpl(this._self, this._then);

  final VerifyReady _self;
  final $Res Function(VerifyReady) _then;

/// Create a copy of VerifyState
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? mode = null,Object? wrongCode = null,Object? failure = freezed,}) {
  return _then(VerifyReady(
mode: null == mode ? _self.mode : mode // ignore: cast_nullable_to_non_nullable
as VerifyMode,wrongCode: null == wrongCode ? _self.wrongCode : wrongCode // ignore: cast_nullable_to_non_nullable
as bool,failure: freezed == failure ? _self.failure : failure // ignore: cast_nullable_to_non_nullable
as AppFailure?,
  ));
}


}

/// @nodoc


class VerifyChecking implements VerifyState {
  const VerifyChecking(this.mode);
  

 final  VerifyMode mode;

/// Create a copy of VerifyState
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$VerifyCheckingCopyWith<VerifyChecking> get copyWith => _$VerifyCheckingCopyWithImpl<VerifyChecking>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is VerifyChecking&&(identical(other.mode, mode) || other.mode == mode));
}


@override
int get hashCode {
    return Object.hash(runtimeType,mode);
}

@override
String toString() {
    return 'VerifyState.checking(mode: $mode)';
}


}

/// @nodoc
abstract mixin class $VerifyCheckingCopyWith<$Res> implements $VerifyStateCopyWith<$Res> {
  factory $VerifyCheckingCopyWith(VerifyChecking value, $Res Function(VerifyChecking) _then) = _$VerifyCheckingCopyWithImpl;
@useResult
$Res call({
 VerifyMode mode
});




}
/// @nodoc
class _$VerifyCheckingCopyWithImpl<$Res>
    implements $VerifyCheckingCopyWith<$Res> {
  _$VerifyCheckingCopyWithImpl(this._self, this._then);

  final VerifyChecking _self;
  final $Res Function(VerifyChecking) _then;

/// Create a copy of VerifyState
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? mode = null,}) {
  return _then(VerifyChecking(
null == mode ? _self.mode : mode // ignore: cast_nullable_to_non_nullable
as VerifyMode,
  ));
}


}

/// @nodoc


class VerifyLocked implements VerifyState {
  const VerifyLocked(this.until);
  

 final  DateTime until;

/// Create a copy of VerifyState
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$VerifyLockedCopyWith<VerifyLocked> get copyWith => _$VerifyLockedCopyWithImpl<VerifyLocked>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is VerifyLocked&&(identical(other.until, until) || other.until == until));
}


@override
int get hashCode {
    return Object.hash(runtimeType,until);
}

@override
String toString() {
    return 'VerifyState.locked(until: $until)';
}


}

/// @nodoc
abstract mixin class $VerifyLockedCopyWith<$Res> implements $VerifyStateCopyWith<$Res> {
  factory $VerifyLockedCopyWith(VerifyLocked value, $Res Function(VerifyLocked) _then) = _$VerifyLockedCopyWithImpl;
@useResult
$Res call({
 DateTime until
});




}
/// @nodoc
class _$VerifyLockedCopyWithImpl<$Res>
    implements $VerifyLockedCopyWith<$Res> {
  _$VerifyLockedCopyWithImpl(this._self, this._then);

  final VerifyLocked _self;
  final $Res Function(VerifyLocked) _then;

/// Create a copy of VerifyState
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? until = null,}) {
  return _then(VerifyLocked(
null == until ? _self.until : until // ignore: cast_nullable_to_non_nullable
as DateTime,
  ));
}


}

/// @nodoc


class VerifyRecovered implements VerifyState {
  const VerifyRecovered();
  






@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is VerifyRecovered);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
    return 'VerifyState.recovered()';
}


}




/// @nodoc


class VerifyDone implements VerifyState {
  const VerifyDone();
  






@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is VerifyDone);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
    return 'VerifyState.done()';
}


}




// dart format on
