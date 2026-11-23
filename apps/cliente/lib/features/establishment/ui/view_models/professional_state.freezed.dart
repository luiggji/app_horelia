// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'professional_state.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$ProfessionalState {





@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is ProfessionalState);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
    return 'ProfessionalState()';
}


}

/// @nodoc
class $ProfessionalStateCopyWith<$Res>  {
$ProfessionalStateCopyWith(ProfessionalState _, $Res Function(ProfessionalState) __);
}


/// Adds pattern-matching-related methods to [ProfessionalState].
extension ProfessionalStatePatterns on ProfessionalState {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>({TResult Function( ProfessionalInitial value)?  initial,TResult Function( ProfessionalLoading value)?  loading,TResult Function( ProfessionalSuccess value)?  success,TResult Function( ProfessionalFailure value)?  failure,required TResult orElse(),}){
final _that = this;
switch (_that) {
case ProfessionalInitial() when initial != null:
return initial(_that);case ProfessionalLoading() when loading != null:
return loading(_that);case ProfessionalSuccess() when success != null:
return success(_that);case ProfessionalFailure() when failure != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>({required TResult Function( ProfessionalInitial value)  initial,required TResult Function( ProfessionalLoading value)  loading,required TResult Function( ProfessionalSuccess value)  success,required TResult Function( ProfessionalFailure value)  failure,}){
final _that = this;
switch (_that) {
case ProfessionalInitial():
return initial(_that);case ProfessionalLoading():
return loading(_that);case ProfessionalSuccess():
return success(_that);case ProfessionalFailure():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>({TResult? Function( ProfessionalInitial value)?  initial,TResult? Function( ProfessionalLoading value)?  loading,TResult? Function( ProfessionalSuccess value)?  success,TResult? Function( ProfessionalFailure value)?  failure,}){
final _that = this;
switch (_that) {
case ProfessionalInitial() when initial != null:
return initial(_that);case ProfessionalLoading() when loading != null:
return loading(_that);case ProfessionalSuccess() when success != null:
return success(_that);case ProfessionalFailure() when failure != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>({TResult Function()?  initial,TResult Function()?  loading,TResult Function( Place place,  Professional professional,  List<Service> services)?  success,TResult Function( AppFailure failure)?  failure,required TResult orElse(),}) {final _that = this;
switch (_that) {
case ProfessionalInitial() when initial != null:
return initial();case ProfessionalLoading() when loading != null:
return loading();case ProfessionalSuccess() when success != null:
return success(_that.place,_that.professional,_that.services);case ProfessionalFailure() when failure != null:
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

@optionalTypeArgs TResult when<TResult extends Object?>({required TResult Function()  initial,required TResult Function()  loading,required TResult Function( Place place,  Professional professional,  List<Service> services)  success,required TResult Function( AppFailure failure)  failure,}) {final _that = this;
switch (_that) {
case ProfessionalInitial():
return initial();case ProfessionalLoading():
return loading();case ProfessionalSuccess():
return success(_that.place,_that.professional,_that.services);case ProfessionalFailure():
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>({TResult? Function()?  initial,TResult? Function()?  loading,TResult? Function( Place place,  Professional professional,  List<Service> services)?  success,TResult? Function( AppFailure failure)?  failure,}) {final _that = this;
switch (_that) {
case ProfessionalInitial() when initial != null:
return initial();case ProfessionalLoading() when loading != null:
return loading();case ProfessionalSuccess() when success != null:
return success(_that.place,_that.professional,_that.services);case ProfessionalFailure() when failure != null:
return failure(_that.failure);case _:
  return null;

}
}

}

/// @nodoc


class ProfessionalInitial implements ProfessionalState {
  const ProfessionalInitial();
  






@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is ProfessionalInitial);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
    return 'ProfessionalState.initial()';
}


}




/// @nodoc


class ProfessionalLoading implements ProfessionalState {
  const ProfessionalLoading();
  






@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is ProfessionalLoading);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
    return 'ProfessionalState.loading()';
}


}




/// @nodoc


class ProfessionalSuccess implements ProfessionalState {
  const ProfessionalSuccess({required this.place, required this.professional,  List<Service> services = const <Service>[]}): _services = services;
  

 final  Place place;
 final  Professional professional;
 final  List<Service> _services;
@JsonKey() List<Service> get services {
  if (_services is EqualUnmodifiableListView) return _services;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_services);
}


/// Create a copy of ProfessionalState
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$ProfessionalSuccessCopyWith<ProfessionalSuccess> get copyWith => _$ProfessionalSuccessCopyWithImpl<ProfessionalSuccess>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is ProfessionalSuccess&&(identical(other.place, place) || other.place == place)&&(identical(other.professional, professional) || other.professional == professional)&&const DeepCollectionEquality().equals(other.services, _services));
}


@override
int get hashCode {
    return Object.hash(runtimeType,place,professional,const DeepCollectionEquality().hash(_services));
}

@override
String toString() {
    return 'ProfessionalState.success(place: $place, professional: $professional, services: $services)';
}


}

/// @nodoc
abstract mixin class $ProfessionalSuccessCopyWith<$Res> implements $ProfessionalStateCopyWith<$Res> {
  factory $ProfessionalSuccessCopyWith(ProfessionalSuccess value, $Res Function(ProfessionalSuccess) _then) = _$ProfessionalSuccessCopyWithImpl;
@useResult
$Res call({
 Place place, Professional professional, List<Service> services
});


$PlaceCopyWith<$Res> get place;$ProfessionalCopyWith<$Res> get professional;

}
/// @nodoc
class _$ProfessionalSuccessCopyWithImpl<$Res>
    implements $ProfessionalSuccessCopyWith<$Res> {
  _$ProfessionalSuccessCopyWithImpl(this._self, this._then);

  final ProfessionalSuccess _self;
  final $Res Function(ProfessionalSuccess) _then;

/// Create a copy of ProfessionalState
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? place = null,Object? professional = null,Object? services = null,}) {
  return _then(ProfessionalSuccess(
place: null == place ? _self.place : place // ignore: cast_nullable_to_non_nullable
as Place,professional: null == professional ? _self.professional : professional // ignore: cast_nullable_to_non_nullable
as Professional,services: null == services ? _self._services : services // ignore: cast_nullable_to_non_nullable
as List<Service>,
  ));
}

/// Create a copy of ProfessionalState
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$PlaceCopyWith<$Res> get place {
  
  return $PlaceCopyWith<$Res>(_self.place, (value) {
    return _then(_self.copyWith(place: value));
  });
}/// Create a copy of ProfessionalState
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$ProfessionalCopyWith<$Res> get professional {
  
  return $ProfessionalCopyWith<$Res>(_self.professional, (value) {
    return _then(_self.copyWith(professional: value));
  });
}
}

/// @nodoc


class ProfessionalFailure implements ProfessionalState {
  const ProfessionalFailure(this.failure);
  

 final  AppFailure failure;

/// Create a copy of ProfessionalState
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$ProfessionalFailureCopyWith<ProfessionalFailure> get copyWith => _$ProfessionalFailureCopyWithImpl<ProfessionalFailure>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is ProfessionalFailure&&(identical(other.failure, failure) || other.failure == failure));
}


@override
int get hashCode {
    return Object.hash(runtimeType,failure);
}

@override
String toString() {
    return 'ProfessionalState.failure(failure: $failure)';
}


}

/// @nodoc
abstract mixin class $ProfessionalFailureCopyWith<$Res> implements $ProfessionalStateCopyWith<$Res> {
  factory $ProfessionalFailureCopyWith(ProfessionalFailure value, $Res Function(ProfessionalFailure) _then) = _$ProfessionalFailureCopyWithImpl;
@useResult
$Res call({
 AppFailure failure
});




}
/// @nodoc
class _$ProfessionalFailureCopyWithImpl<$Res>
    implements $ProfessionalFailureCopyWith<$Res> {
  _$ProfessionalFailureCopyWithImpl(this._self, this._then);

  final ProfessionalFailure _self;
  final $Res Function(ProfessionalFailure) _then;

/// Create a copy of ProfessionalState
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? failure = null,}) {
  return _then(ProfessionalFailure(
null == failure ? _self.failure : failure // ignore: cast_nullable_to_non_nullable
as AppFailure,
  ));
}


}

// dart format on
