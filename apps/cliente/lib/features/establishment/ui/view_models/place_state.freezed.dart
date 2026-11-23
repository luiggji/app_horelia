// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'place_state.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$PlaceState {





@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is PlaceState);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
    return 'PlaceState()';
}


}

/// @nodoc
class $PlaceStateCopyWith<$Res>  {
$PlaceStateCopyWith(PlaceState _, $Res Function(PlaceState) __);
}


/// Adds pattern-matching-related methods to [PlaceState].
extension PlaceStatePatterns on PlaceState {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>({TResult Function( PlaceInitial value)?  initial,TResult Function( PlaceLoading value)?  loading,TResult Function( PlaceSuccess value)?  success,TResult Function( PlaceFailure value)?  failure,required TResult orElse(),}){
final _that = this;
switch (_that) {
case PlaceInitial() when initial != null:
return initial(_that);case PlaceLoading() when loading != null:
return loading(_that);case PlaceSuccess() when success != null:
return success(_that);case PlaceFailure() when failure != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>({required TResult Function( PlaceInitial value)  initial,required TResult Function( PlaceLoading value)  loading,required TResult Function( PlaceSuccess value)  success,required TResult Function( PlaceFailure value)  failure,}){
final _that = this;
switch (_that) {
case PlaceInitial():
return initial(_that);case PlaceLoading():
return loading(_that);case PlaceSuccess():
return success(_that);case PlaceFailure():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>({TResult? Function( PlaceInitial value)?  initial,TResult? Function( PlaceLoading value)?  loading,TResult? Function( PlaceSuccess value)?  success,TResult? Function( PlaceFailure value)?  failure,}){
final _that = this;
switch (_that) {
case PlaceInitial() when initial != null:
return initial(_that);case PlaceLoading() when loading != null:
return loading(_that);case PlaceSuccess() when success != null:
return success(_that);case PlaceFailure() when failure != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>({TResult Function()?  initial,TResult Function()?  loading,TResult Function( Place place,  List<ServiceChoice> selection)?  success,TResult Function( AppFailure failure)?  failure,required TResult orElse(),}) {final _that = this;
switch (_that) {
case PlaceInitial() when initial != null:
return initial();case PlaceLoading() when loading != null:
return loading();case PlaceSuccess() when success != null:
return success(_that.place,_that.selection);case PlaceFailure() when failure != null:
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

@optionalTypeArgs TResult when<TResult extends Object?>({required TResult Function()  initial,required TResult Function()  loading,required TResult Function( Place place,  List<ServiceChoice> selection)  success,required TResult Function( AppFailure failure)  failure,}) {final _that = this;
switch (_that) {
case PlaceInitial():
return initial();case PlaceLoading():
return loading();case PlaceSuccess():
return success(_that.place,_that.selection);case PlaceFailure():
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>({TResult? Function()?  initial,TResult? Function()?  loading,TResult? Function( Place place,  List<ServiceChoice> selection)?  success,TResult? Function( AppFailure failure)?  failure,}) {final _that = this;
switch (_that) {
case PlaceInitial() when initial != null:
return initial();case PlaceLoading() when loading != null:
return loading();case PlaceSuccess() when success != null:
return success(_that.place,_that.selection);case PlaceFailure() when failure != null:
return failure(_that.failure);case _:
  return null;

}
}

}

/// @nodoc


class PlaceInitial implements PlaceState {
  const PlaceInitial();
  






@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is PlaceInitial);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
    return 'PlaceState.initial()';
}


}




/// @nodoc


class PlaceLoading implements PlaceState {
  const PlaceLoading();
  






@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is PlaceLoading);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
    return 'PlaceState.loading()';
}


}




/// @nodoc


class PlaceSuccess implements PlaceState {
  const PlaceSuccess({required this.place,  List<ServiceChoice> selection = const <ServiceChoice>[]}): _selection = selection;
  

 final  Place place;
 final  List<ServiceChoice> _selection;
@JsonKey() List<ServiceChoice> get selection {
  if (_selection is EqualUnmodifiableListView) return _selection;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_selection);
}


/// Create a copy of PlaceState
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$PlaceSuccessCopyWith<PlaceSuccess> get copyWith => _$PlaceSuccessCopyWithImpl<PlaceSuccess>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is PlaceSuccess&&(identical(other.place, place) || other.place == place)&&const DeepCollectionEquality().equals(other.selection, _selection));
}


@override
int get hashCode {
    return Object.hash(runtimeType,place,const DeepCollectionEquality().hash(_selection));
}

@override
String toString() {
    return 'PlaceState.success(place: $place, selection: $selection)';
}


}

/// @nodoc
abstract mixin class $PlaceSuccessCopyWith<$Res> implements $PlaceStateCopyWith<$Res> {
  factory $PlaceSuccessCopyWith(PlaceSuccess value, $Res Function(PlaceSuccess) _then) = _$PlaceSuccessCopyWithImpl;
@useResult
$Res call({
 Place place, List<ServiceChoice> selection
});


$PlaceCopyWith<$Res> get place;

}
/// @nodoc
class _$PlaceSuccessCopyWithImpl<$Res>
    implements $PlaceSuccessCopyWith<$Res> {
  _$PlaceSuccessCopyWithImpl(this._self, this._then);

  final PlaceSuccess _self;
  final $Res Function(PlaceSuccess) _then;

/// Create a copy of PlaceState
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? place = null,Object? selection = null,}) {
  return _then(PlaceSuccess(
place: null == place ? _self.place : place // ignore: cast_nullable_to_non_nullable
as Place,selection: null == selection ? _self._selection : selection // ignore: cast_nullable_to_non_nullable
as List<ServiceChoice>,
  ));
}

/// Create a copy of PlaceState
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$PlaceCopyWith<$Res> get place {
  
  return $PlaceCopyWith<$Res>(_self.place, (value) {
    return _then(_self.copyWith(place: value));
  });
}
}

/// @nodoc


class PlaceFailure implements PlaceState {
  const PlaceFailure(this.failure);
  

 final  AppFailure failure;

/// Create a copy of PlaceState
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$PlaceFailureCopyWith<PlaceFailure> get copyWith => _$PlaceFailureCopyWithImpl<PlaceFailure>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is PlaceFailure&&(identical(other.failure, failure) || other.failure == failure));
}


@override
int get hashCode {
    return Object.hash(runtimeType,failure);
}

@override
String toString() {
    return 'PlaceState.failure(failure: $failure)';
}


}

/// @nodoc
abstract mixin class $PlaceFailureCopyWith<$Res> implements $PlaceStateCopyWith<$Res> {
  factory $PlaceFailureCopyWith(PlaceFailure value, $Res Function(PlaceFailure) _then) = _$PlaceFailureCopyWithImpl;
@useResult
$Res call({
 AppFailure failure
});




}
/// @nodoc
class _$PlaceFailureCopyWithImpl<$Res>
    implements $PlaceFailureCopyWith<$Res> {
  _$PlaceFailureCopyWithImpl(this._self, this._then);

  final PlaceFailure _self;
  final $Res Function(PlaceFailure) _then;

/// Create a copy of PlaceState
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? failure = null,}) {
  return _then(PlaceFailure(
null == failure ? _self.failure : failure // ignore: cast_nullable_to_non_nullable
as AppFailure,
  ));
}


}

// dart format on
