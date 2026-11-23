// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'services_state.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$ServicesState {





@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is ServicesState);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
    return 'ServicesState()';
}


}

/// @nodoc
class $ServicesStateCopyWith<$Res>  {
$ServicesStateCopyWith(ServicesState _, $Res Function(ServicesState) __);
}


/// Adds pattern-matching-related methods to [ServicesState].
extension ServicesStatePatterns on ServicesState {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>({TResult Function( ServicesInitial value)?  initial,TResult Function( ServicesLoading value)?  loading,TResult Function( ServicesSuccess value)?  success,TResult Function( ServicesEmpty value)?  empty,TResult Function( ServicesFailure value)?  failure,required TResult orElse(),}){
final _that = this;
switch (_that) {
case ServicesInitial() when initial != null:
return initial(_that);case ServicesLoading() when loading != null:
return loading(_that);case ServicesSuccess() when success != null:
return success(_that);case ServicesEmpty() when empty != null:
return empty(_that);case ServicesFailure() when failure != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>({required TResult Function( ServicesInitial value)  initial,required TResult Function( ServicesLoading value)  loading,required TResult Function( ServicesSuccess value)  success,required TResult Function( ServicesEmpty value)  empty,required TResult Function( ServicesFailure value)  failure,}){
final _that = this;
switch (_that) {
case ServicesInitial():
return initial(_that);case ServicesLoading():
return loading(_that);case ServicesSuccess():
return success(_that);case ServicesEmpty():
return empty(_that);case ServicesFailure():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>({TResult? Function( ServicesInitial value)?  initial,TResult? Function( ServicesLoading value)?  loading,TResult? Function( ServicesSuccess value)?  success,TResult? Function( ServicesEmpty value)?  empty,TResult? Function( ServicesFailure value)?  failure,}){
final _that = this;
switch (_that) {
case ServicesInitial() when initial != null:
return initial(_that);case ServicesLoading() when loading != null:
return loading(_that);case ServicesSuccess() when success != null:
return success(_that);case ServicesEmpty() when empty != null:
return empty(_that);case ServicesFailure() when failure != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>({TResult Function()?  initial,TResult Function()?  loading,TResult Function( List<Service> services,  String? category)?  success,TResult Function()?  empty,TResult Function( AppFailure failure)?  failure,required TResult orElse(),}) {final _that = this;
switch (_that) {
case ServicesInitial() when initial != null:
return initial();case ServicesLoading() when loading != null:
return loading();case ServicesSuccess() when success != null:
return success(_that.services,_that.category);case ServicesEmpty() when empty != null:
return empty();case ServicesFailure() when failure != null:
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

@optionalTypeArgs TResult when<TResult extends Object?>({required TResult Function()  initial,required TResult Function()  loading,required TResult Function( List<Service> services,  String? category)  success,required TResult Function()  empty,required TResult Function( AppFailure failure)  failure,}) {final _that = this;
switch (_that) {
case ServicesInitial():
return initial();case ServicesLoading():
return loading();case ServicesSuccess():
return success(_that.services,_that.category);case ServicesEmpty():
return empty();case ServicesFailure():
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>({TResult? Function()?  initial,TResult? Function()?  loading,TResult? Function( List<Service> services,  String? category)?  success,TResult? Function()?  empty,TResult? Function( AppFailure failure)?  failure,}) {final _that = this;
switch (_that) {
case ServicesInitial() when initial != null:
return initial();case ServicesLoading() when loading != null:
return loading();case ServicesSuccess() when success != null:
return success(_that.services,_that.category);case ServicesEmpty() when empty != null:
return empty();case ServicesFailure() when failure != null:
return failure(_that.failure);case _:
  return null;

}
}

}

/// @nodoc


class ServicesInitial implements ServicesState {
  const ServicesInitial();
  






@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is ServicesInitial);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
    return 'ServicesState.initial()';
}


}




/// @nodoc


class ServicesLoading implements ServicesState {
  const ServicesLoading();
  






@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is ServicesLoading);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
    return 'ServicesState.loading()';
}


}




/// @nodoc


class ServicesSuccess implements ServicesState {
  const ServicesSuccess({required  List<Service> services, this.category}): _services = services;
  

 final  List<Service> _services;
 List<Service> get services {
  if (_services is EqualUnmodifiableListView) return _services;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_services);
}

 final  String? category;

/// Create a copy of ServicesState
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$ServicesSuccessCopyWith<ServicesSuccess> get copyWith => _$ServicesSuccessCopyWithImpl<ServicesSuccess>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is ServicesSuccess&&const DeepCollectionEquality().equals(other.services, _services)&&(identical(other.category, category) || other.category == category));
}


@override
int get hashCode {
    return Object.hash(runtimeType,const DeepCollectionEquality().hash(_services),category);
}

@override
String toString() {
    return 'ServicesState.success(services: $services, category: $category)';
}


}

/// @nodoc
abstract mixin class $ServicesSuccessCopyWith<$Res> implements $ServicesStateCopyWith<$Res> {
  factory $ServicesSuccessCopyWith(ServicesSuccess value, $Res Function(ServicesSuccess) _then) = _$ServicesSuccessCopyWithImpl;
@useResult
$Res call({
 List<Service> services, String? category
});




}
/// @nodoc
class _$ServicesSuccessCopyWithImpl<$Res>
    implements $ServicesSuccessCopyWith<$Res> {
  _$ServicesSuccessCopyWithImpl(this._self, this._then);

  final ServicesSuccess _self;
  final $Res Function(ServicesSuccess) _then;

/// Create a copy of ServicesState
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? services = null,Object? category = freezed,}) {
  return _then(ServicesSuccess(
services: null == services ? _self._services : services // ignore: cast_nullable_to_non_nullable
as List<Service>,category: freezed == category ? _self.category : category // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}


}

/// @nodoc


class ServicesEmpty implements ServicesState {
  const ServicesEmpty();
  






@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is ServicesEmpty);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
    return 'ServicesState.empty()';
}


}




/// @nodoc


class ServicesFailure implements ServicesState {
  const ServicesFailure(this.failure);
  

 final  AppFailure failure;

/// Create a copy of ServicesState
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$ServicesFailureCopyWith<ServicesFailure> get copyWith => _$ServicesFailureCopyWithImpl<ServicesFailure>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is ServicesFailure&&(identical(other.failure, failure) || other.failure == failure));
}


@override
int get hashCode {
    return Object.hash(runtimeType,failure);
}

@override
String toString() {
    return 'ServicesState.failure(failure: $failure)';
}


}

/// @nodoc
abstract mixin class $ServicesFailureCopyWith<$Res> implements $ServicesStateCopyWith<$Res> {
  factory $ServicesFailureCopyWith(ServicesFailure value, $Res Function(ServicesFailure) _then) = _$ServicesFailureCopyWithImpl;
@useResult
$Res call({
 AppFailure failure
});




}
/// @nodoc
class _$ServicesFailureCopyWithImpl<$Res>
    implements $ServicesFailureCopyWith<$Res> {
  _$ServicesFailureCopyWithImpl(this._self, this._then);

  final ServicesFailure _self;
  final $Res Function(ServicesFailure) _then;

/// Create a copy of ServicesState
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? failure = null,}) {
  return _then(ServicesFailure(
null == failure ? _self.failure : failure // ignore: cast_nullable_to_non_nullable
as AppFailure,
  ));
}


}

// dart format on
