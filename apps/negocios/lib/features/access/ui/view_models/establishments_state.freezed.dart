// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'establishments_state.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$EstablishmentsState {





@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is EstablishmentsState);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
    return 'EstablishmentsState()';
}


}

/// @nodoc
class $EstablishmentsStateCopyWith<$Res>  {
$EstablishmentsStateCopyWith(EstablishmentsState _, $Res Function(EstablishmentsState) __);
}


/// Adds pattern-matching-related methods to [EstablishmentsState].
extension EstablishmentsStatePatterns on EstablishmentsState {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>({TResult Function( EstablishmentsInitial value)?  initial,TResult Function( EstablishmentsLoading value)?  loading,TResult Function( EstablishmentsEmpty value)?  empty,TResult Function( EstablishmentsFailure value)?  failure,TResult Function( EstablishmentsSingle value)?  single,TResult Function( EstablishmentsSuccess value)?  success,required TResult orElse(),}){
final _that = this;
switch (_that) {
case EstablishmentsInitial() when initial != null:
return initial(_that);case EstablishmentsLoading() when loading != null:
return loading(_that);case EstablishmentsEmpty() when empty != null:
return empty(_that);case EstablishmentsFailure() when failure != null:
return failure(_that);case EstablishmentsSingle() when single != null:
return single(_that);case EstablishmentsSuccess() when success != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>({required TResult Function( EstablishmentsInitial value)  initial,required TResult Function( EstablishmentsLoading value)  loading,required TResult Function( EstablishmentsEmpty value)  empty,required TResult Function( EstablishmentsFailure value)  failure,required TResult Function( EstablishmentsSingle value)  single,required TResult Function( EstablishmentsSuccess value)  success,}){
final _that = this;
switch (_that) {
case EstablishmentsInitial():
return initial(_that);case EstablishmentsLoading():
return loading(_that);case EstablishmentsEmpty():
return empty(_that);case EstablishmentsFailure():
return failure(_that);case EstablishmentsSingle():
return single(_that);case EstablishmentsSuccess():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>({TResult? Function( EstablishmentsInitial value)?  initial,TResult? Function( EstablishmentsLoading value)?  loading,TResult? Function( EstablishmentsEmpty value)?  empty,TResult? Function( EstablishmentsFailure value)?  failure,TResult? Function( EstablishmentsSingle value)?  single,TResult? Function( EstablishmentsSuccess value)?  success,}){
final _that = this;
switch (_that) {
case EstablishmentsInitial() when initial != null:
return initial(_that);case EstablishmentsLoading() when loading != null:
return loading(_that);case EstablishmentsEmpty() when empty != null:
return empty(_that);case EstablishmentsFailure() when failure != null:
return failure(_that);case EstablishmentsSingle() when single != null:
return single(_that);case EstablishmentsSuccess() when success != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>({TResult Function()?  initial,TResult Function()?  loading,TResult Function()?  empty,TResult Function( AppFailure failure)?  failure,TResult Function( String establishmentId)?  single,TResult Function( MyEstablishments data,  String? accepting,  AppFailure? acceptFailure,  String? joined)?  success,required TResult orElse(),}) {final _that = this;
switch (_that) {
case EstablishmentsInitial() when initial != null:
return initial();case EstablishmentsLoading() when loading != null:
return loading();case EstablishmentsEmpty() when empty != null:
return empty();case EstablishmentsFailure() when failure != null:
return failure(_that.failure);case EstablishmentsSingle() when single != null:
return single(_that.establishmentId);case EstablishmentsSuccess() when success != null:
return success(_that.data,_that.accepting,_that.acceptFailure,_that.joined);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>({required TResult Function()  initial,required TResult Function()  loading,required TResult Function()  empty,required TResult Function( AppFailure failure)  failure,required TResult Function( String establishmentId)  single,required TResult Function( MyEstablishments data,  String? accepting,  AppFailure? acceptFailure,  String? joined)  success,}) {final _that = this;
switch (_that) {
case EstablishmentsInitial():
return initial();case EstablishmentsLoading():
return loading();case EstablishmentsEmpty():
return empty();case EstablishmentsFailure():
return failure(_that.failure);case EstablishmentsSingle():
return single(_that.establishmentId);case EstablishmentsSuccess():
return success(_that.data,_that.accepting,_that.acceptFailure,_that.joined);}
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>({TResult? Function()?  initial,TResult? Function()?  loading,TResult? Function()?  empty,TResult? Function( AppFailure failure)?  failure,TResult? Function( String establishmentId)?  single,TResult? Function( MyEstablishments data,  String? accepting,  AppFailure? acceptFailure,  String? joined)?  success,}) {final _that = this;
switch (_that) {
case EstablishmentsInitial() when initial != null:
return initial();case EstablishmentsLoading() when loading != null:
return loading();case EstablishmentsEmpty() when empty != null:
return empty();case EstablishmentsFailure() when failure != null:
return failure(_that.failure);case EstablishmentsSingle() when single != null:
return single(_that.establishmentId);case EstablishmentsSuccess() when success != null:
return success(_that.data,_that.accepting,_that.acceptFailure,_that.joined);case _:
  return null;

}
}

}

/// @nodoc


class EstablishmentsInitial implements EstablishmentsState {
  const EstablishmentsInitial();
  






@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is EstablishmentsInitial);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
    return 'EstablishmentsState.initial()';
}


}




/// @nodoc


class EstablishmentsLoading implements EstablishmentsState {
  const EstablishmentsLoading();
  






@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is EstablishmentsLoading);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
    return 'EstablishmentsState.loading()';
}


}




/// @nodoc


class EstablishmentsEmpty implements EstablishmentsState {
  const EstablishmentsEmpty();
  






@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is EstablishmentsEmpty);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
    return 'EstablishmentsState.empty()';
}


}




/// @nodoc


class EstablishmentsFailure implements EstablishmentsState {
  const EstablishmentsFailure(this.failure);
  

 final  AppFailure failure;

/// Create a copy of EstablishmentsState
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$EstablishmentsFailureCopyWith<EstablishmentsFailure> get copyWith => _$EstablishmentsFailureCopyWithImpl<EstablishmentsFailure>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is EstablishmentsFailure&&(identical(other.failure, failure) || other.failure == failure));
}


@override
int get hashCode {
    return Object.hash(runtimeType,failure);
}

@override
String toString() {
    return 'EstablishmentsState.failure(failure: $failure)';
}


}

/// @nodoc
abstract mixin class $EstablishmentsFailureCopyWith<$Res> implements $EstablishmentsStateCopyWith<$Res> {
  factory $EstablishmentsFailureCopyWith(EstablishmentsFailure value, $Res Function(EstablishmentsFailure) _then) = _$EstablishmentsFailureCopyWithImpl;
@useResult
$Res call({
 AppFailure failure
});




}
/// @nodoc
class _$EstablishmentsFailureCopyWithImpl<$Res>
    implements $EstablishmentsFailureCopyWith<$Res> {
  _$EstablishmentsFailureCopyWithImpl(this._self, this._then);

  final EstablishmentsFailure _self;
  final $Res Function(EstablishmentsFailure) _then;

/// Create a copy of EstablishmentsState
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? failure = null,}) {
  return _then(EstablishmentsFailure(
null == failure ? _self.failure : failure // ignore: cast_nullable_to_non_nullable
as AppFailure,
  ));
}


}

/// @nodoc


class EstablishmentsSingle implements EstablishmentsState {
  const EstablishmentsSingle(this.establishmentId);
  

 final  String establishmentId;

/// Create a copy of EstablishmentsState
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$EstablishmentsSingleCopyWith<EstablishmentsSingle> get copyWith => _$EstablishmentsSingleCopyWithImpl<EstablishmentsSingle>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is EstablishmentsSingle&&(identical(other.establishmentId, establishmentId) || other.establishmentId == establishmentId));
}


@override
int get hashCode {
    return Object.hash(runtimeType,establishmentId);
}

@override
String toString() {
    return 'EstablishmentsState.single(establishmentId: $establishmentId)';
}


}

/// @nodoc
abstract mixin class $EstablishmentsSingleCopyWith<$Res> implements $EstablishmentsStateCopyWith<$Res> {
  factory $EstablishmentsSingleCopyWith(EstablishmentsSingle value, $Res Function(EstablishmentsSingle) _then) = _$EstablishmentsSingleCopyWithImpl;
@useResult
$Res call({
 String establishmentId
});




}
/// @nodoc
class _$EstablishmentsSingleCopyWithImpl<$Res>
    implements $EstablishmentsSingleCopyWith<$Res> {
  _$EstablishmentsSingleCopyWithImpl(this._self, this._then);

  final EstablishmentsSingle _self;
  final $Res Function(EstablishmentsSingle) _then;

/// Create a copy of EstablishmentsState
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? establishmentId = null,}) {
  return _then(EstablishmentsSingle(
null == establishmentId ? _self.establishmentId : establishmentId // ignore: cast_nullable_to_non_nullable
as String,
  ));
}


}

/// @nodoc


class EstablishmentsSuccess implements EstablishmentsState {
  const EstablishmentsSuccess({required this.data, this.accepting, this.acceptFailure, this.joined});
  

 final  MyEstablishments data;
 final  String? accepting;
 final  AppFailure? acceptFailure;
 final  String? joined;

/// Create a copy of EstablishmentsState
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$EstablishmentsSuccessCopyWith<EstablishmentsSuccess> get copyWith => _$EstablishmentsSuccessCopyWithImpl<EstablishmentsSuccess>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is EstablishmentsSuccess&&(identical(other.data, data) || other.data == data)&&(identical(other.accepting, accepting) || other.accepting == accepting)&&(identical(other.acceptFailure, acceptFailure) || other.acceptFailure == acceptFailure)&&(identical(other.joined, joined) || other.joined == joined));
}


@override
int get hashCode {
    return Object.hash(runtimeType,data,accepting,acceptFailure,joined);
}

@override
String toString() {
    return 'EstablishmentsState.success(data: $data, accepting: $accepting, acceptFailure: $acceptFailure, joined: $joined)';
}


}

/// @nodoc
abstract mixin class $EstablishmentsSuccessCopyWith<$Res> implements $EstablishmentsStateCopyWith<$Res> {
  factory $EstablishmentsSuccessCopyWith(EstablishmentsSuccess value, $Res Function(EstablishmentsSuccess) _then) = _$EstablishmentsSuccessCopyWithImpl;
@useResult
$Res call({
 MyEstablishments data, String? accepting, AppFailure? acceptFailure, String? joined
});




}
/// @nodoc
class _$EstablishmentsSuccessCopyWithImpl<$Res>
    implements $EstablishmentsSuccessCopyWith<$Res> {
  _$EstablishmentsSuccessCopyWithImpl(this._self, this._then);

  final EstablishmentsSuccess _self;
  final $Res Function(EstablishmentsSuccess) _then;

/// Create a copy of EstablishmentsState
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? data = null,Object? accepting = freezed,Object? acceptFailure = freezed,Object? joined = freezed,}) {
  return _then(EstablishmentsSuccess(
data: null == data ? _self.data : data // ignore: cast_nullable_to_non_nullable
as MyEstablishments,accepting: freezed == accepting ? _self.accepting : accepting // ignore: cast_nullable_to_non_nullable
as String?,acceptFailure: freezed == acceptFailure ? _self.acceptFailure : acceptFailure // ignore: cast_nullable_to_non_nullable
as AppFailure?,joined: freezed == joined ? _self.joined : joined // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}


}

// dart format on
