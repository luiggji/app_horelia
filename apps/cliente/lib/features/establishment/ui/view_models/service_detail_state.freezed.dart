// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'service_detail_state.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$ServiceDetailState {





@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is ServiceDetailState);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
    return 'ServiceDetailState()';
}


}

/// @nodoc
class $ServiceDetailStateCopyWith<$Res>  {
$ServiceDetailStateCopyWith(ServiceDetailState _, $Res Function(ServiceDetailState) __);
}


/// Adds pattern-matching-related methods to [ServiceDetailState].
extension ServiceDetailStatePatterns on ServiceDetailState {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>({TResult Function( ServiceDetailInitial value)?  initial,TResult Function( ServiceDetailLoading value)?  loading,TResult Function( ServiceDetailSuccess value)?  success,TResult Function( ServiceDetailFailure value)?  failure,required TResult orElse(),}){
final _that = this;
switch (_that) {
case ServiceDetailInitial() when initial != null:
return initial(_that);case ServiceDetailLoading() when loading != null:
return loading(_that);case ServiceDetailSuccess() when success != null:
return success(_that);case ServiceDetailFailure() when failure != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>({required TResult Function( ServiceDetailInitial value)  initial,required TResult Function( ServiceDetailLoading value)  loading,required TResult Function( ServiceDetailSuccess value)  success,required TResult Function( ServiceDetailFailure value)  failure,}){
final _that = this;
switch (_that) {
case ServiceDetailInitial():
return initial(_that);case ServiceDetailLoading():
return loading(_that);case ServiceDetailSuccess():
return success(_that);case ServiceDetailFailure():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>({TResult? Function( ServiceDetailInitial value)?  initial,TResult? Function( ServiceDetailLoading value)?  loading,TResult? Function( ServiceDetailSuccess value)?  success,TResult? Function( ServiceDetailFailure value)?  failure,}){
final _that = this;
switch (_that) {
case ServiceDetailInitial() when initial != null:
return initial(_that);case ServiceDetailLoading() when loading != null:
return loading(_that);case ServiceDetailSuccess() when success != null:
return success(_that);case ServiceDetailFailure() when failure != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>({TResult Function()?  initial,TResult Function()?  loading,TResult Function( ServiceChoice choice,  bool alreadyChosen)?  success,TResult Function( AppFailure failure)?  failure,required TResult orElse(),}) {final _that = this;
switch (_that) {
case ServiceDetailInitial() when initial != null:
return initial();case ServiceDetailLoading() when loading != null:
return loading();case ServiceDetailSuccess() when success != null:
return success(_that.choice,_that.alreadyChosen);case ServiceDetailFailure() when failure != null:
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

@optionalTypeArgs TResult when<TResult extends Object?>({required TResult Function()  initial,required TResult Function()  loading,required TResult Function( ServiceChoice choice,  bool alreadyChosen)  success,required TResult Function( AppFailure failure)  failure,}) {final _that = this;
switch (_that) {
case ServiceDetailInitial():
return initial();case ServiceDetailLoading():
return loading();case ServiceDetailSuccess():
return success(_that.choice,_that.alreadyChosen);case ServiceDetailFailure():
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>({TResult? Function()?  initial,TResult? Function()?  loading,TResult? Function( ServiceChoice choice,  bool alreadyChosen)?  success,TResult? Function( AppFailure failure)?  failure,}) {final _that = this;
switch (_that) {
case ServiceDetailInitial() when initial != null:
return initial();case ServiceDetailLoading() when loading != null:
return loading();case ServiceDetailSuccess() when success != null:
return success(_that.choice,_that.alreadyChosen);case ServiceDetailFailure() when failure != null:
return failure(_that.failure);case _:
  return null;

}
}

}

/// @nodoc


class ServiceDetailInitial implements ServiceDetailState {
  const ServiceDetailInitial();
  






@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is ServiceDetailInitial);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
    return 'ServiceDetailState.initial()';
}


}




/// @nodoc


class ServiceDetailLoading implements ServiceDetailState {
  const ServiceDetailLoading();
  






@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is ServiceDetailLoading);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
    return 'ServiceDetailState.loading()';
}


}




/// @nodoc


class ServiceDetailSuccess implements ServiceDetailState {
  const ServiceDetailSuccess({required this.choice, this.alreadyChosen = false});
  

 final  ServiceChoice choice;
@JsonKey() final  bool alreadyChosen;

/// Create a copy of ServiceDetailState
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$ServiceDetailSuccessCopyWith<ServiceDetailSuccess> get copyWith => _$ServiceDetailSuccessCopyWithImpl<ServiceDetailSuccess>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is ServiceDetailSuccess&&(identical(other.choice, choice) || other.choice == choice)&&(identical(other.alreadyChosen, alreadyChosen) || other.alreadyChosen == alreadyChosen));
}


@override
int get hashCode {
    return Object.hash(runtimeType,choice,alreadyChosen);
}

@override
String toString() {
    return 'ServiceDetailState.success(choice: $choice, alreadyChosen: $alreadyChosen)';
}


}

/// @nodoc
abstract mixin class $ServiceDetailSuccessCopyWith<$Res> implements $ServiceDetailStateCopyWith<$Res> {
  factory $ServiceDetailSuccessCopyWith(ServiceDetailSuccess value, $Res Function(ServiceDetailSuccess) _then) = _$ServiceDetailSuccessCopyWithImpl;
@useResult
$Res call({
 ServiceChoice choice, bool alreadyChosen
});


$ServiceChoiceCopyWith<$Res> get choice;

}
/// @nodoc
class _$ServiceDetailSuccessCopyWithImpl<$Res>
    implements $ServiceDetailSuccessCopyWith<$Res> {
  _$ServiceDetailSuccessCopyWithImpl(this._self, this._then);

  final ServiceDetailSuccess _self;
  final $Res Function(ServiceDetailSuccess) _then;

/// Create a copy of ServiceDetailState
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? choice = null,Object? alreadyChosen = null,}) {
  return _then(ServiceDetailSuccess(
choice: null == choice ? _self.choice : choice // ignore: cast_nullable_to_non_nullable
as ServiceChoice,alreadyChosen: null == alreadyChosen ? _self.alreadyChosen : alreadyChosen // ignore: cast_nullable_to_non_nullable
as bool,
  ));
}

/// Create a copy of ServiceDetailState
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$ServiceChoiceCopyWith<$Res> get choice {
  
  return $ServiceChoiceCopyWith<$Res>(_self.choice, (value) {
    return _then(_self.copyWith(choice: value));
  });
}
}

/// @nodoc


class ServiceDetailFailure implements ServiceDetailState {
  const ServiceDetailFailure(this.failure);
  

 final  AppFailure failure;

/// Create a copy of ServiceDetailState
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$ServiceDetailFailureCopyWith<ServiceDetailFailure> get copyWith => _$ServiceDetailFailureCopyWithImpl<ServiceDetailFailure>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is ServiceDetailFailure&&(identical(other.failure, failure) || other.failure == failure));
}


@override
int get hashCode {
    return Object.hash(runtimeType,failure);
}

@override
String toString() {
    return 'ServiceDetailState.failure(failure: $failure)';
}


}

/// @nodoc
abstract mixin class $ServiceDetailFailureCopyWith<$Res> implements $ServiceDetailStateCopyWith<$Res> {
  factory $ServiceDetailFailureCopyWith(ServiceDetailFailure value, $Res Function(ServiceDetailFailure) _then) = _$ServiceDetailFailureCopyWithImpl;
@useResult
$Res call({
 AppFailure failure
});




}
/// @nodoc
class _$ServiceDetailFailureCopyWithImpl<$Res>
    implements $ServiceDetailFailureCopyWith<$Res> {
  _$ServiceDetailFailureCopyWithImpl(this._self, this._then);

  final ServiceDetailFailure _self;
  final $Res Function(ServiceDetailFailure) _then;

/// Create a copy of ServiceDetailState
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? failure = null,}) {
  return _then(ServiceDetailFailure(
null == failure ? _self.failure : failure // ignore: cast_nullable_to_non_nullable
as AppFailure,
  ));
}


}

// dart format on
