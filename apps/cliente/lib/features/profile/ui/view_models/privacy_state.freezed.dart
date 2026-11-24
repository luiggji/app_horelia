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

 DataCopyStatus get copy;
/// Create a copy of PrivacyState
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$PrivacyStateCopyWith<PrivacyState> get copyWith => _$PrivacyStateCopyWithImpl<PrivacyState>(this as PrivacyState, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as PrivacyState;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is PrivacyState&&(identical(other.copy, _this.copy) || other.copy == _this.copy));
}


@override
int get hashCode {
  final _this = this as PrivacyState;
  return Object.hash(runtimeType,_this.copy);
}

@override
String toString() {
  final _this = this as PrivacyState;
  return 'PrivacyState(copy: ${_this.copy})';
}


}

/// @nodoc
abstract mixin class $PrivacyStateCopyWith<$Res>  {
  factory $PrivacyStateCopyWith(PrivacyState value, $Res Function(PrivacyState) _then) = _$PrivacyStateCopyWithImpl;
@useResult
$Res call({
 DataCopyStatus copy
});




}
/// @nodoc
class _$PrivacyStateCopyWithImpl<$Res>
    implements $PrivacyStateCopyWith<$Res> {
  _$PrivacyStateCopyWithImpl(this._self, this._then);

  final PrivacyState _self;
  final $Res Function(PrivacyState) _then;

/// Create a copy of PrivacyState
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? copy = null,}) {
  return _then(_self.copyWith(
copy: null == copy ? _self.copy : copy // ignore: cast_nullable_to_non_nullable
as DataCopyStatus,
  ));
}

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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>({TResult Function( DataCopyStatus copy)?  initial,TResult Function( DataCopyStatus copy)?  loading,TResult Function( bool marketingEnabled,  DataCopyStatus copy)?  success,TResult Function( AppFailure failure,  DataCopyStatus copy)?  failure,required TResult orElse(),}) {final _that = this;
switch (_that) {
case PrivacyInitial() when initial != null:
return initial(_that.copy);case PrivacyLoading() when loading != null:
return loading(_that.copy);case PrivacySuccess() when success != null:
return success(_that.marketingEnabled,_that.copy);case PrivacyFailure() when failure != null:
return failure(_that.failure,_that.copy);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>({required TResult Function( DataCopyStatus copy)  initial,required TResult Function( DataCopyStatus copy)  loading,required TResult Function( bool marketingEnabled,  DataCopyStatus copy)  success,required TResult Function( AppFailure failure,  DataCopyStatus copy)  failure,}) {final _that = this;
switch (_that) {
case PrivacyInitial():
return initial(_that.copy);case PrivacyLoading():
return loading(_that.copy);case PrivacySuccess():
return success(_that.marketingEnabled,_that.copy);case PrivacyFailure():
return failure(_that.failure,_that.copy);}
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>({TResult? Function( DataCopyStatus copy)?  initial,TResult? Function( DataCopyStatus copy)?  loading,TResult? Function( bool marketingEnabled,  DataCopyStatus copy)?  success,TResult? Function( AppFailure failure,  DataCopyStatus copy)?  failure,}) {final _that = this;
switch (_that) {
case PrivacyInitial() when initial != null:
return initial(_that.copy);case PrivacyLoading() when loading != null:
return loading(_that.copy);case PrivacySuccess() when success != null:
return success(_that.marketingEnabled,_that.copy);case PrivacyFailure() when failure != null:
return failure(_that.failure,_that.copy);case _:
  return null;

}
}

}

/// @nodoc


class PrivacyInitial implements PrivacyState {
  const PrivacyInitial({this.copy = DataCopyStatus.idle});
  

@override@JsonKey() final  DataCopyStatus copy;

/// Create a copy of PrivacyState
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$PrivacyInitialCopyWith<PrivacyInitial> get copyWith => _$PrivacyInitialCopyWithImpl<PrivacyInitial>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is PrivacyInitial&&(identical(other.copy, copy) || other.copy == copy));
}


@override
int get hashCode {
    return Object.hash(runtimeType,copy);
}

@override
String toString() {
    return 'PrivacyState.initial(copy: $copy)';
}


}

/// @nodoc
abstract mixin class $PrivacyInitialCopyWith<$Res> implements $PrivacyStateCopyWith<$Res> {
  factory $PrivacyInitialCopyWith(PrivacyInitial value, $Res Function(PrivacyInitial) _then) = _$PrivacyInitialCopyWithImpl;
@override @useResult
$Res call({
 DataCopyStatus copy
});




}
/// @nodoc
class _$PrivacyInitialCopyWithImpl<$Res>
    implements $PrivacyInitialCopyWith<$Res> {
  _$PrivacyInitialCopyWithImpl(this._self, this._then);

  final PrivacyInitial _self;
  final $Res Function(PrivacyInitial) _then;

/// Create a copy of PrivacyState
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? copy = null,}) {
  return _then(PrivacyInitial(
copy: null == copy ? _self.copy : copy // ignore: cast_nullable_to_non_nullable
as DataCopyStatus,
  ));
}


}

/// @nodoc


class PrivacyLoading implements PrivacyState {
  const PrivacyLoading({this.copy = DataCopyStatus.idle});
  

@override@JsonKey() final  DataCopyStatus copy;

/// Create a copy of PrivacyState
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$PrivacyLoadingCopyWith<PrivacyLoading> get copyWith => _$PrivacyLoadingCopyWithImpl<PrivacyLoading>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is PrivacyLoading&&(identical(other.copy, copy) || other.copy == copy));
}


@override
int get hashCode {
    return Object.hash(runtimeType,copy);
}

@override
String toString() {
    return 'PrivacyState.loading(copy: $copy)';
}


}

/// @nodoc
abstract mixin class $PrivacyLoadingCopyWith<$Res> implements $PrivacyStateCopyWith<$Res> {
  factory $PrivacyLoadingCopyWith(PrivacyLoading value, $Res Function(PrivacyLoading) _then) = _$PrivacyLoadingCopyWithImpl;
@override @useResult
$Res call({
 DataCopyStatus copy
});




}
/// @nodoc
class _$PrivacyLoadingCopyWithImpl<$Res>
    implements $PrivacyLoadingCopyWith<$Res> {
  _$PrivacyLoadingCopyWithImpl(this._self, this._then);

  final PrivacyLoading _self;
  final $Res Function(PrivacyLoading) _then;

/// Create a copy of PrivacyState
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? copy = null,}) {
  return _then(PrivacyLoading(
copy: null == copy ? _self.copy : copy // ignore: cast_nullable_to_non_nullable
as DataCopyStatus,
  ));
}


}

/// @nodoc


class PrivacySuccess implements PrivacyState {
  const PrivacySuccess({required this.marketingEnabled, this.copy = DataCopyStatus.idle});
  

 final  bool marketingEnabled;
@override@JsonKey() final  DataCopyStatus copy;

/// Create a copy of PrivacyState
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$PrivacySuccessCopyWith<PrivacySuccess> get copyWith => _$PrivacySuccessCopyWithImpl<PrivacySuccess>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is PrivacySuccess&&(identical(other.marketingEnabled, marketingEnabled) || other.marketingEnabled == marketingEnabled)&&(identical(other.copy, copy) || other.copy == copy));
}


@override
int get hashCode {
    return Object.hash(runtimeType,marketingEnabled,copy);
}

@override
String toString() {
    return 'PrivacyState.success(marketingEnabled: $marketingEnabled, copy: $copy)';
}


}

/// @nodoc
abstract mixin class $PrivacySuccessCopyWith<$Res> implements $PrivacyStateCopyWith<$Res> {
  factory $PrivacySuccessCopyWith(PrivacySuccess value, $Res Function(PrivacySuccess) _then) = _$PrivacySuccessCopyWithImpl;
@override @useResult
$Res call({
 bool marketingEnabled, DataCopyStatus copy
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
@override @pragma('vm:prefer-inline') $Res call({Object? marketingEnabled = null,Object? copy = null,}) {
  return _then(PrivacySuccess(
marketingEnabled: null == marketingEnabled ? _self.marketingEnabled : marketingEnabled // ignore: cast_nullable_to_non_nullable
as bool,copy: null == copy ? _self.copy : copy // ignore: cast_nullable_to_non_nullable
as DataCopyStatus,
  ));
}


}

/// @nodoc


class PrivacyFailure implements PrivacyState {
  const PrivacyFailure(this.failure, {this.copy = DataCopyStatus.idle});
  

 final  AppFailure failure;
@override@JsonKey() final  DataCopyStatus copy;

/// Create a copy of PrivacyState
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$PrivacyFailureCopyWith<PrivacyFailure> get copyWith => _$PrivacyFailureCopyWithImpl<PrivacyFailure>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is PrivacyFailure&&(identical(other.failure, failure) || other.failure == failure)&&(identical(other.copy, copy) || other.copy == copy));
}


@override
int get hashCode {
    return Object.hash(runtimeType,failure,copy);
}

@override
String toString() {
    return 'PrivacyState.failure(failure: $failure, copy: $copy)';
}


}

/// @nodoc
abstract mixin class $PrivacyFailureCopyWith<$Res> implements $PrivacyStateCopyWith<$Res> {
  factory $PrivacyFailureCopyWith(PrivacyFailure value, $Res Function(PrivacyFailure) _then) = _$PrivacyFailureCopyWithImpl;
@override @useResult
$Res call({
 AppFailure failure, DataCopyStatus copy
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
@override @pragma('vm:prefer-inline') $Res call({Object? failure = null,Object? copy = null,}) {
  return _then(PrivacyFailure(
null == failure ? _self.failure : failure // ignore: cast_nullable_to_non_nullable
as AppFailure,copy: null == copy ? _self.copy : copy // ignore: cast_nullable_to_non_nullable
as DataCopyStatus,
  ));
}


}

// dart format on
