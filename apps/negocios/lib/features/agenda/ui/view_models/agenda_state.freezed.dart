// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'agenda_state.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$AgendaQuery {

 SalonDate get date; AgendaView get view; String? get staffMemberId;
/// Create a copy of AgendaQuery
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$AgendaQueryCopyWith<AgendaQuery> get copyWith => _$AgendaQueryCopyWithImpl<AgendaQuery>(this as AgendaQuery, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as AgendaQuery;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is AgendaQuery&&(identical(other.date, _this.date) || other.date == _this.date)&&(identical(other.view, _this.view) || other.view == _this.view)&&(identical(other.staffMemberId, _this.staffMemberId) || other.staffMemberId == _this.staffMemberId));
}


@override
int get hashCode {
  final _this = this as AgendaQuery;
  return Object.hash(runtimeType,_this.date,_this.view,_this.staffMemberId);
}

@override
String toString() {
  final _this = this as AgendaQuery;
  return 'AgendaQuery(date: ${_this.date}, view: ${_this.view}, staffMemberId: ${_this.staffMemberId})';
}


}

/// @nodoc
abstract mixin class $AgendaQueryCopyWith<$Res>  {
  factory $AgendaQueryCopyWith(AgendaQuery value, $Res Function(AgendaQuery) _then) = _$AgendaQueryCopyWithImpl;
@useResult
$Res call({
 SalonDate date, AgendaView view, String? staffMemberId
});




}
/// @nodoc
class _$AgendaQueryCopyWithImpl<$Res>
    implements $AgendaQueryCopyWith<$Res> {
  _$AgendaQueryCopyWithImpl(this._self, this._then);

  final AgendaQuery _self;
  final $Res Function(AgendaQuery) _then;

/// Create a copy of AgendaQuery
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? date = null,Object? view = null,Object? staffMemberId = freezed,}) {
  return _then(AgendaQuery(
date: null == date ? _self.date : date // ignore: cast_nullable_to_non_nullable
as SalonDate,view: null == view ? _self.view : view // ignore: cast_nullable_to_non_nullable
as AgendaView,staffMemberId: freezed == staffMemberId ? _self.staffMemberId : staffMemberId // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}

}


/// Adds pattern-matching-related methods to [AgendaQuery].
extension AgendaQueryPatterns on AgendaQuery {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _AgendaQuery value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _AgendaQuery() when $default != null:
return $default(_that);case _:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _AgendaQuery value)  $default,){
final _that = this;
switch (_that) {
case _AgendaQuery():
return $default(_that);case _:
  throw StateError('Unexpected subclass');

}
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _AgendaQuery value)?  $default,){
final _that = this;
switch (_that) {
case _AgendaQuery() when $default != null:
return $default(_that);case _:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( SalonDate date,  AgendaView view,  String? staffMemberId)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _AgendaQuery() when $default != null:
return $default(_that.date,_that.view,_that.staffMemberId);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( SalonDate date,  AgendaView view,  String? staffMemberId)  $default,) {final _that = this;
switch (_that) {
case _AgendaQuery():
return $default(_that.date,_that.view,_that.staffMemberId);case _:
  throw StateError('Unexpected subclass');

}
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( SalonDate date,  AgendaView view,  String? staffMemberId)?  $default,) {final _that = this;
switch (_that) {
case _AgendaQuery() when $default != null:
return $default(_that.date,_that.view,_that.staffMemberId);case _:
  return null;

}
}

}

/// @nodoc


class _AgendaQuery extends AgendaQuery {
  const _AgendaQuery({required this.date, this.view = AgendaView.day, this.staffMemberId}): super._();
  

@override final  SalonDate date;
@override@JsonKey() final  AgendaView view;
@override final  String? staffMemberId;

/// Create a copy of AgendaQuery
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$AgendaQueryCopyWith<_AgendaQuery> get copyWith => __$AgendaQueryCopyWithImpl<_AgendaQuery>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _AgendaQuery&&(identical(other.date, date) || other.date == date)&&(identical(other.view, view) || other.view == view)&&(identical(other.staffMemberId, staffMemberId) || other.staffMemberId == staffMemberId));
}


@override
int get hashCode {
    return Object.hash(runtimeType,date,view,staffMemberId);
}

@override
String toString() {
    return 'AgendaQuery(date: $date, view: $view, staffMemberId: $staffMemberId)';
}


}

/// @nodoc
abstract mixin class _$AgendaQueryCopyWith<$Res> implements $AgendaQueryCopyWith<$Res> {
  factory _$AgendaQueryCopyWith(_AgendaQuery value, $Res Function(_AgendaQuery) _then) = __$AgendaQueryCopyWithImpl;
@override @useResult
$Res call({
 SalonDate date, AgendaView view, String? staffMemberId
});




}
/// @nodoc
class __$AgendaQueryCopyWithImpl<$Res>
    implements _$AgendaQueryCopyWith<$Res> {
  __$AgendaQueryCopyWithImpl(this._self, this._then);

  final _AgendaQuery _self;
  final $Res Function(_AgendaQuery) _then;

/// Create a copy of AgendaQuery
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? date = null,Object? view = null,Object? staffMemberId = freezed,}) {
  return _then(_AgendaQuery(
date: null == date ? _self.date : date // ignore: cast_nullable_to_non_nullable
as SalonDate,view: null == view ? _self.view : view // ignore: cast_nullable_to_non_nullable
as AgendaView,staffMemberId: freezed == staffMemberId ? _self.staffMemberId : staffMemberId // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}


}

/// @nodoc
mixin _$AgendaState {





@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is AgendaState);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
    return 'AgendaState()';
}


}

/// @nodoc
class $AgendaStateCopyWith<$Res>  {
$AgendaStateCopyWith(AgendaState _, $Res Function(AgendaState) __);
}


/// Adds pattern-matching-related methods to [AgendaState].
extension AgendaStatePatterns on AgendaState {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>({TResult Function( AgendaInitial value)?  initial,TResult Function( AgendaLoading value)?  loading,TResult Function( AgendaEmpty value)?  empty,TResult Function( AgendaSuccess value)?  success,TResult Function( AgendaNoPermission value)?  noPermission,TResult Function( AgendaNotFound value)?  notFound,TResult Function( AgendaFailure value)?  failure,required TResult orElse(),}){
final _that = this;
switch (_that) {
case AgendaInitial() when initial != null:
return initial(_that);case AgendaLoading() when loading != null:
return loading(_that);case AgendaEmpty() when empty != null:
return empty(_that);case AgendaSuccess() when success != null:
return success(_that);case AgendaNoPermission() when noPermission != null:
return noPermission(_that);case AgendaNotFound() when notFound != null:
return notFound(_that);case AgendaFailure() when failure != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>({required TResult Function( AgendaInitial value)  initial,required TResult Function( AgendaLoading value)  loading,required TResult Function( AgendaEmpty value)  empty,required TResult Function( AgendaSuccess value)  success,required TResult Function( AgendaNoPermission value)  noPermission,required TResult Function( AgendaNotFound value)  notFound,required TResult Function( AgendaFailure value)  failure,}){
final _that = this;
switch (_that) {
case AgendaInitial():
return initial(_that);case AgendaLoading():
return loading(_that);case AgendaEmpty():
return empty(_that);case AgendaSuccess():
return success(_that);case AgendaNoPermission():
return noPermission(_that);case AgendaNotFound():
return notFound(_that);case AgendaFailure():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>({TResult? Function( AgendaInitial value)?  initial,TResult? Function( AgendaLoading value)?  loading,TResult? Function( AgendaEmpty value)?  empty,TResult? Function( AgendaSuccess value)?  success,TResult? Function( AgendaNoPermission value)?  noPermission,TResult? Function( AgendaNotFound value)?  notFound,TResult? Function( AgendaFailure value)?  failure,}){
final _that = this;
switch (_that) {
case AgendaInitial() when initial != null:
return initial(_that);case AgendaLoading() when loading != null:
return loading(_that);case AgendaEmpty() when empty != null:
return empty(_that);case AgendaSuccess() when success != null:
return success(_that);case AgendaNoPermission() when noPermission != null:
return noPermission(_that);case AgendaNotFound() when notFound != null:
return notFound(_that);case AgendaFailure() when failure != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>({TResult Function()?  initial,TResult Function( AgendaQuery query)?  loading,TResult Function( AgendaQuery query,  SalonAgenda agenda,  DateTime now,  DateTime? offlineSince)?  empty,TResult Function( AgendaQuery query,  SalonAgenda agenda,  DateTime now,  DateTime? offlineSince)?  success,TResult Function( bool lostWhileOpen)?  noPermission,TResult Function()?  notFound,TResult Function( AgendaQuery query,  AppFailure failure)?  failure,required TResult orElse(),}) {final _that = this;
switch (_that) {
case AgendaInitial() when initial != null:
return initial();case AgendaLoading() when loading != null:
return loading(_that.query);case AgendaEmpty() when empty != null:
return empty(_that.query,_that.agenda,_that.now,_that.offlineSince);case AgendaSuccess() when success != null:
return success(_that.query,_that.agenda,_that.now,_that.offlineSince);case AgendaNoPermission() when noPermission != null:
return noPermission(_that.lostWhileOpen);case AgendaNotFound() when notFound != null:
return notFound();case AgendaFailure() when failure != null:
return failure(_that.query,_that.failure);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>({required TResult Function()  initial,required TResult Function( AgendaQuery query)  loading,required TResult Function( AgendaQuery query,  SalonAgenda agenda,  DateTime now,  DateTime? offlineSince)  empty,required TResult Function( AgendaQuery query,  SalonAgenda agenda,  DateTime now,  DateTime? offlineSince)  success,required TResult Function( bool lostWhileOpen)  noPermission,required TResult Function()  notFound,required TResult Function( AgendaQuery query,  AppFailure failure)  failure,}) {final _that = this;
switch (_that) {
case AgendaInitial():
return initial();case AgendaLoading():
return loading(_that.query);case AgendaEmpty():
return empty(_that.query,_that.agenda,_that.now,_that.offlineSince);case AgendaSuccess():
return success(_that.query,_that.agenda,_that.now,_that.offlineSince);case AgendaNoPermission():
return noPermission(_that.lostWhileOpen);case AgendaNotFound():
return notFound();case AgendaFailure():
return failure(_that.query,_that.failure);}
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>({TResult? Function()?  initial,TResult? Function( AgendaQuery query)?  loading,TResult? Function( AgendaQuery query,  SalonAgenda agenda,  DateTime now,  DateTime? offlineSince)?  empty,TResult? Function( AgendaQuery query,  SalonAgenda agenda,  DateTime now,  DateTime? offlineSince)?  success,TResult? Function( bool lostWhileOpen)?  noPermission,TResult? Function()?  notFound,TResult? Function( AgendaQuery query,  AppFailure failure)?  failure,}) {final _that = this;
switch (_that) {
case AgendaInitial() when initial != null:
return initial();case AgendaLoading() when loading != null:
return loading(_that.query);case AgendaEmpty() when empty != null:
return empty(_that.query,_that.agenda,_that.now,_that.offlineSince);case AgendaSuccess() when success != null:
return success(_that.query,_that.agenda,_that.now,_that.offlineSince);case AgendaNoPermission() when noPermission != null:
return noPermission(_that.lostWhileOpen);case AgendaNotFound() when notFound != null:
return notFound();case AgendaFailure() when failure != null:
return failure(_that.query,_that.failure);case _:
  return null;

}
}

}

/// @nodoc


class AgendaInitial implements AgendaState {
  const AgendaInitial();
  






@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is AgendaInitial);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
    return 'AgendaState.initial()';
}


}




/// @nodoc


class AgendaLoading implements AgendaState {
  const AgendaLoading(this.query);
  

 final  AgendaQuery query;

/// Create a copy of AgendaState
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$AgendaLoadingCopyWith<AgendaLoading> get copyWith => _$AgendaLoadingCopyWithImpl<AgendaLoading>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is AgendaLoading&&(identical(other.query, query) || other.query == query));
}


@override
int get hashCode {
    return Object.hash(runtimeType,query);
}

@override
String toString() {
    return 'AgendaState.loading(query: $query)';
}


}

/// @nodoc
abstract mixin class $AgendaLoadingCopyWith<$Res> implements $AgendaStateCopyWith<$Res> {
  factory $AgendaLoadingCopyWith(AgendaLoading value, $Res Function(AgendaLoading) _then) = _$AgendaLoadingCopyWithImpl;
@useResult
$Res call({
 AgendaQuery query
});


$AgendaQueryCopyWith<$Res> get query;

}
/// @nodoc
class _$AgendaLoadingCopyWithImpl<$Res>
    implements $AgendaLoadingCopyWith<$Res> {
  _$AgendaLoadingCopyWithImpl(this._self, this._then);

  final AgendaLoading _self;
  final $Res Function(AgendaLoading) _then;

/// Create a copy of AgendaState
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? query = null,}) {
  return _then(AgendaLoading(
null == query ? _self.query : query // ignore: cast_nullable_to_non_nullable
as AgendaQuery,
  ));
}

/// Create a copy of AgendaState
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$AgendaQueryCopyWith<$Res> get query {
  
  return $AgendaQueryCopyWith<$Res>(_self.query, (value) {
    return _then(_self.copyWith(query: value));
  });
}
}

/// @nodoc


class AgendaEmpty implements AgendaState {
  const AgendaEmpty({required this.query, required this.agenda, required this.now, this.offlineSince});
  

 final  AgendaQuery query;
 final  SalonAgenda agenda;
 final  DateTime now;
 final  DateTime? offlineSince;

/// Create a copy of AgendaState
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$AgendaEmptyCopyWith<AgendaEmpty> get copyWith => _$AgendaEmptyCopyWithImpl<AgendaEmpty>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is AgendaEmpty&&(identical(other.query, query) || other.query == query)&&(identical(other.agenda, agenda) || other.agenda == agenda)&&(identical(other.now, now) || other.now == now)&&(identical(other.offlineSince, offlineSince) || other.offlineSince == offlineSince));
}


@override
int get hashCode {
    return Object.hash(runtimeType,query,agenda,now,offlineSince);
}

@override
String toString() {
    return 'AgendaState.empty(query: $query, agenda: $agenda, now: $now, offlineSince: $offlineSince)';
}


}

/// @nodoc
abstract mixin class $AgendaEmptyCopyWith<$Res> implements $AgendaStateCopyWith<$Res> {
  factory $AgendaEmptyCopyWith(AgendaEmpty value, $Res Function(AgendaEmpty) _then) = _$AgendaEmptyCopyWithImpl;
@useResult
$Res call({
 AgendaQuery query, SalonAgenda agenda, DateTime now, DateTime? offlineSince
});


$AgendaQueryCopyWith<$Res> get query;

}
/// @nodoc
class _$AgendaEmptyCopyWithImpl<$Res>
    implements $AgendaEmptyCopyWith<$Res> {
  _$AgendaEmptyCopyWithImpl(this._self, this._then);

  final AgendaEmpty _self;
  final $Res Function(AgendaEmpty) _then;

/// Create a copy of AgendaState
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? query = null,Object? agenda = null,Object? now = null,Object? offlineSince = freezed,}) {
  return _then(AgendaEmpty(
query: null == query ? _self.query : query // ignore: cast_nullable_to_non_nullable
as AgendaQuery,agenda: null == agenda ? _self.agenda : agenda // ignore: cast_nullable_to_non_nullable
as SalonAgenda,now: null == now ? _self.now : now // ignore: cast_nullable_to_non_nullable
as DateTime,offlineSince: freezed == offlineSince ? _self.offlineSince : offlineSince // ignore: cast_nullable_to_non_nullable
as DateTime?,
  ));
}

/// Create a copy of AgendaState
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$AgendaQueryCopyWith<$Res> get query {
  
  return $AgendaQueryCopyWith<$Res>(_self.query, (value) {
    return _then(_self.copyWith(query: value));
  });
}
}

/// @nodoc


class AgendaSuccess implements AgendaState {
  const AgendaSuccess({required this.query, required this.agenda, required this.now, this.offlineSince});
  

 final  AgendaQuery query;
 final  SalonAgenda agenda;
 final  DateTime now;
 final  DateTime? offlineSince;

/// Create a copy of AgendaState
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$AgendaSuccessCopyWith<AgendaSuccess> get copyWith => _$AgendaSuccessCopyWithImpl<AgendaSuccess>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is AgendaSuccess&&(identical(other.query, query) || other.query == query)&&(identical(other.agenda, agenda) || other.agenda == agenda)&&(identical(other.now, now) || other.now == now)&&(identical(other.offlineSince, offlineSince) || other.offlineSince == offlineSince));
}


@override
int get hashCode {
    return Object.hash(runtimeType,query,agenda,now,offlineSince);
}

@override
String toString() {
    return 'AgendaState.success(query: $query, agenda: $agenda, now: $now, offlineSince: $offlineSince)';
}


}

/// @nodoc
abstract mixin class $AgendaSuccessCopyWith<$Res> implements $AgendaStateCopyWith<$Res> {
  factory $AgendaSuccessCopyWith(AgendaSuccess value, $Res Function(AgendaSuccess) _then) = _$AgendaSuccessCopyWithImpl;
@useResult
$Res call({
 AgendaQuery query, SalonAgenda agenda, DateTime now, DateTime? offlineSince
});


$AgendaQueryCopyWith<$Res> get query;

}
/// @nodoc
class _$AgendaSuccessCopyWithImpl<$Res>
    implements $AgendaSuccessCopyWith<$Res> {
  _$AgendaSuccessCopyWithImpl(this._self, this._then);

  final AgendaSuccess _self;
  final $Res Function(AgendaSuccess) _then;

/// Create a copy of AgendaState
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? query = null,Object? agenda = null,Object? now = null,Object? offlineSince = freezed,}) {
  return _then(AgendaSuccess(
query: null == query ? _self.query : query // ignore: cast_nullable_to_non_nullable
as AgendaQuery,agenda: null == agenda ? _self.agenda : agenda // ignore: cast_nullable_to_non_nullable
as SalonAgenda,now: null == now ? _self.now : now // ignore: cast_nullable_to_non_nullable
as DateTime,offlineSince: freezed == offlineSince ? _self.offlineSince : offlineSince // ignore: cast_nullable_to_non_nullable
as DateTime?,
  ));
}

/// Create a copy of AgendaState
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$AgendaQueryCopyWith<$Res> get query {
  
  return $AgendaQueryCopyWith<$Res>(_self.query, (value) {
    return _then(_self.copyWith(query: value));
  });
}
}

/// @nodoc


class AgendaNoPermission implements AgendaState {
  const AgendaNoPermission({this.lostWhileOpen = false});
  

@JsonKey() final  bool lostWhileOpen;

/// Create a copy of AgendaState
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$AgendaNoPermissionCopyWith<AgendaNoPermission> get copyWith => _$AgendaNoPermissionCopyWithImpl<AgendaNoPermission>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is AgendaNoPermission&&(identical(other.lostWhileOpen, lostWhileOpen) || other.lostWhileOpen == lostWhileOpen));
}


@override
int get hashCode {
    return Object.hash(runtimeType,lostWhileOpen);
}

@override
String toString() {
    return 'AgendaState.noPermission(lostWhileOpen: $lostWhileOpen)';
}


}

/// @nodoc
abstract mixin class $AgendaNoPermissionCopyWith<$Res> implements $AgendaStateCopyWith<$Res> {
  factory $AgendaNoPermissionCopyWith(AgendaNoPermission value, $Res Function(AgendaNoPermission) _then) = _$AgendaNoPermissionCopyWithImpl;
@useResult
$Res call({
 bool lostWhileOpen
});




}
/// @nodoc
class _$AgendaNoPermissionCopyWithImpl<$Res>
    implements $AgendaNoPermissionCopyWith<$Res> {
  _$AgendaNoPermissionCopyWithImpl(this._self, this._then);

  final AgendaNoPermission _self;
  final $Res Function(AgendaNoPermission) _then;

/// Create a copy of AgendaState
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? lostWhileOpen = null,}) {
  return _then(AgendaNoPermission(
lostWhileOpen: null == lostWhileOpen ? _self.lostWhileOpen : lostWhileOpen // ignore: cast_nullable_to_non_nullable
as bool,
  ));
}


}

/// @nodoc


class AgendaNotFound implements AgendaState {
  const AgendaNotFound();
  






@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is AgendaNotFound);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
    return 'AgendaState.notFound()';
}


}




/// @nodoc


class AgendaFailure implements AgendaState {
  const AgendaFailure({required this.query, required this.failure});
  

 final  AgendaQuery query;
 final  AppFailure failure;

/// Create a copy of AgendaState
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$AgendaFailureCopyWith<AgendaFailure> get copyWith => _$AgendaFailureCopyWithImpl<AgendaFailure>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is AgendaFailure&&(identical(other.query, query) || other.query == query)&&(identical(other.failure, failure) || other.failure == failure));
}


@override
int get hashCode {
    return Object.hash(runtimeType,query,failure);
}

@override
String toString() {
    return 'AgendaState.failure(query: $query, failure: $failure)';
}


}

/// @nodoc
abstract mixin class $AgendaFailureCopyWith<$Res> implements $AgendaStateCopyWith<$Res> {
  factory $AgendaFailureCopyWith(AgendaFailure value, $Res Function(AgendaFailure) _then) = _$AgendaFailureCopyWithImpl;
@useResult
$Res call({
 AgendaQuery query, AppFailure failure
});


$AgendaQueryCopyWith<$Res> get query;

}
/// @nodoc
class _$AgendaFailureCopyWithImpl<$Res>
    implements $AgendaFailureCopyWith<$Res> {
  _$AgendaFailureCopyWithImpl(this._self, this._then);

  final AgendaFailure _self;
  final $Res Function(AgendaFailure) _then;

/// Create a copy of AgendaState
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? query = null,Object? failure = null,}) {
  return _then(AgendaFailure(
query: null == query ? _self.query : query // ignore: cast_nullable_to_non_nullable
as AgendaQuery,failure: null == failure ? _self.failure : failure // ignore: cast_nullable_to_non_nullable
as AppFailure,
  ));
}

/// Create a copy of AgendaState
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$AgendaQueryCopyWith<$Res> get query {
  
  return $AgendaQueryCopyWith<$Res>(_self.query, (value) {
    return _then(_self.copyWith(query: value));
  });
}
}

// dart format on
