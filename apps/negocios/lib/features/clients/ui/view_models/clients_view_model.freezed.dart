// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'clients_view_model.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$ClientsState {

 String get query;
/// Create a copy of ClientsState
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$ClientsStateCopyWith<ClientsState> get copyWith => _$ClientsStateCopyWithImpl<ClientsState>(this as ClientsState, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as ClientsState;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is ClientsState&&(identical(other.query, _this.query) || other.query == _this.query));
}


@override
int get hashCode {
  final _this = this as ClientsState;
  return Object.hash(runtimeType,_this.query);
}

@override
String toString() {
  final _this = this as ClientsState;
  return 'ClientsState(query: ${_this.query})';
}


}

/// @nodoc
abstract mixin class $ClientsStateCopyWith<$Res>  {
  factory $ClientsStateCopyWith(ClientsState value, $Res Function(ClientsState) _then) = _$ClientsStateCopyWithImpl;
@useResult
$Res call({
 String query
});




}
/// @nodoc
class _$ClientsStateCopyWithImpl<$Res>
    implements $ClientsStateCopyWith<$Res> {
  _$ClientsStateCopyWithImpl(this._self, this._then);

  final ClientsState _self;
  final $Res Function(ClientsState) _then;

/// Create a copy of ClientsState
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? query = null,}) {
  return _then(_self.copyWith(
query: null == query ? _self.query : query // ignore: cast_nullable_to_non_nullable
as String,
  ));
}

}


/// Adds pattern-matching-related methods to [ClientsState].
extension ClientsStatePatterns on ClientsState {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>({TResult Function( ClientsLoading value)?  loading,TResult Function( ClientsFailure value)?  failure,TResult Function( ClientsEmpty value)?  empty,TResult Function( ClientsSuccess value)?  success,required TResult orElse(),}){
final _that = this;
switch (_that) {
case ClientsLoading() when loading != null:
return loading(_that);case ClientsFailure() when failure != null:
return failure(_that);case ClientsEmpty() when empty != null:
return empty(_that);case ClientsSuccess() when success != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>({required TResult Function( ClientsLoading value)  loading,required TResult Function( ClientsFailure value)  failure,required TResult Function( ClientsEmpty value)  empty,required TResult Function( ClientsSuccess value)  success,}){
final _that = this;
switch (_that) {
case ClientsLoading():
return loading(_that);case ClientsFailure():
return failure(_that);case ClientsEmpty():
return empty(_that);case ClientsSuccess():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>({TResult? Function( ClientsLoading value)?  loading,TResult? Function( ClientsFailure value)?  failure,TResult? Function( ClientsEmpty value)?  empty,TResult? Function( ClientsSuccess value)?  success,}){
final _that = this;
switch (_that) {
case ClientsLoading() when loading != null:
return loading(_that);case ClientsFailure() when failure != null:
return failure(_that);case ClientsEmpty() when empty != null:
return empty(_that);case ClientsSuccess() when success != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>({TResult Function( String query)?  loading,TResult Function( AppFailure failure,  String query)?  failure,TResult Function( String query)?  empty,TResult Function( List<SalonClient> items,  String query,  ClientsCursor? next,  EstablishmentTimeZone? zone,  bool loadingMore,  AppFailure? moreFailure)?  success,required TResult orElse(),}) {final _that = this;
switch (_that) {
case ClientsLoading() when loading != null:
return loading(_that.query);case ClientsFailure() when failure != null:
return failure(_that.failure,_that.query);case ClientsEmpty() when empty != null:
return empty(_that.query);case ClientsSuccess() when success != null:
return success(_that.items,_that.query,_that.next,_that.zone,_that.loadingMore,_that.moreFailure);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>({required TResult Function( String query)  loading,required TResult Function( AppFailure failure,  String query)  failure,required TResult Function( String query)  empty,required TResult Function( List<SalonClient> items,  String query,  ClientsCursor? next,  EstablishmentTimeZone? zone,  bool loadingMore,  AppFailure? moreFailure)  success,}) {final _that = this;
switch (_that) {
case ClientsLoading():
return loading(_that.query);case ClientsFailure():
return failure(_that.failure,_that.query);case ClientsEmpty():
return empty(_that.query);case ClientsSuccess():
return success(_that.items,_that.query,_that.next,_that.zone,_that.loadingMore,_that.moreFailure);}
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>({TResult? Function( String query)?  loading,TResult? Function( AppFailure failure,  String query)?  failure,TResult? Function( String query)?  empty,TResult? Function( List<SalonClient> items,  String query,  ClientsCursor? next,  EstablishmentTimeZone? zone,  bool loadingMore,  AppFailure? moreFailure)?  success,}) {final _that = this;
switch (_that) {
case ClientsLoading() when loading != null:
return loading(_that.query);case ClientsFailure() when failure != null:
return failure(_that.failure,_that.query);case ClientsEmpty() when empty != null:
return empty(_that.query);case ClientsSuccess() when success != null:
return success(_that.items,_that.query,_that.next,_that.zone,_that.loadingMore,_that.moreFailure);case _:
  return null;

}
}

}

/// @nodoc


class ClientsLoading implements ClientsState {
  const ClientsLoading({this.query = ''});
  

@override@JsonKey() final  String query;

/// Create a copy of ClientsState
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$ClientsLoadingCopyWith<ClientsLoading> get copyWith => _$ClientsLoadingCopyWithImpl<ClientsLoading>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is ClientsLoading&&(identical(other.query, query) || other.query == query));
}


@override
int get hashCode {
    return Object.hash(runtimeType,query);
}

@override
String toString() {
    return 'ClientsState.loading(query: $query)';
}


}

/// @nodoc
abstract mixin class $ClientsLoadingCopyWith<$Res> implements $ClientsStateCopyWith<$Res> {
  factory $ClientsLoadingCopyWith(ClientsLoading value, $Res Function(ClientsLoading) _then) = _$ClientsLoadingCopyWithImpl;
@override @useResult
$Res call({
 String query
});




}
/// @nodoc
class _$ClientsLoadingCopyWithImpl<$Res>
    implements $ClientsLoadingCopyWith<$Res> {
  _$ClientsLoadingCopyWithImpl(this._self, this._then);

  final ClientsLoading _self;
  final $Res Function(ClientsLoading) _then;

/// Create a copy of ClientsState
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? query = null,}) {
  return _then(ClientsLoading(
query: null == query ? _self.query : query // ignore: cast_nullable_to_non_nullable
as String,
  ));
}


}

/// @nodoc


class ClientsFailure implements ClientsState {
  const ClientsFailure(this.failure, {this.query = ''});
  

 final  AppFailure failure;
@override@JsonKey() final  String query;

/// Create a copy of ClientsState
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$ClientsFailureCopyWith<ClientsFailure> get copyWith => _$ClientsFailureCopyWithImpl<ClientsFailure>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is ClientsFailure&&(identical(other.failure, failure) || other.failure == failure)&&(identical(other.query, query) || other.query == query));
}


@override
int get hashCode {
    return Object.hash(runtimeType,failure,query);
}

@override
String toString() {
    return 'ClientsState.failure(failure: $failure, query: $query)';
}


}

/// @nodoc
abstract mixin class $ClientsFailureCopyWith<$Res> implements $ClientsStateCopyWith<$Res> {
  factory $ClientsFailureCopyWith(ClientsFailure value, $Res Function(ClientsFailure) _then) = _$ClientsFailureCopyWithImpl;
@override @useResult
$Res call({
 AppFailure failure, String query
});




}
/// @nodoc
class _$ClientsFailureCopyWithImpl<$Res>
    implements $ClientsFailureCopyWith<$Res> {
  _$ClientsFailureCopyWithImpl(this._self, this._then);

  final ClientsFailure _self;
  final $Res Function(ClientsFailure) _then;

/// Create a copy of ClientsState
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? failure = null,Object? query = null,}) {
  return _then(ClientsFailure(
null == failure ? _self.failure : failure // ignore: cast_nullable_to_non_nullable
as AppFailure,query: null == query ? _self.query : query // ignore: cast_nullable_to_non_nullable
as String,
  ));
}


}

/// @nodoc


class ClientsEmpty implements ClientsState {
  const ClientsEmpty({this.query = ''});
  

@override@JsonKey() final  String query;

/// Create a copy of ClientsState
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$ClientsEmptyCopyWith<ClientsEmpty> get copyWith => _$ClientsEmptyCopyWithImpl<ClientsEmpty>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is ClientsEmpty&&(identical(other.query, query) || other.query == query));
}


@override
int get hashCode {
    return Object.hash(runtimeType,query);
}

@override
String toString() {
    return 'ClientsState.empty(query: $query)';
}


}

/// @nodoc
abstract mixin class $ClientsEmptyCopyWith<$Res> implements $ClientsStateCopyWith<$Res> {
  factory $ClientsEmptyCopyWith(ClientsEmpty value, $Res Function(ClientsEmpty) _then) = _$ClientsEmptyCopyWithImpl;
@override @useResult
$Res call({
 String query
});




}
/// @nodoc
class _$ClientsEmptyCopyWithImpl<$Res>
    implements $ClientsEmptyCopyWith<$Res> {
  _$ClientsEmptyCopyWithImpl(this._self, this._then);

  final ClientsEmpty _self;
  final $Res Function(ClientsEmpty) _then;

/// Create a copy of ClientsState
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? query = null,}) {
  return _then(ClientsEmpty(
query: null == query ? _self.query : query // ignore: cast_nullable_to_non_nullable
as String,
  ));
}


}

/// @nodoc


class ClientsSuccess implements ClientsState {
  const ClientsSuccess({required  List<SalonClient> items, this.query = '', this.next, this.zone, this.loadingMore = false, this.moreFailure}): _items = items;
  

 final  List<SalonClient> _items;
 List<SalonClient> get items {
  if (_items is EqualUnmodifiableListView) return _items;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_items);
}

@override@JsonKey() final  String query;
 final  ClientsCursor? next;
 final  EstablishmentTimeZone? zone;
@JsonKey() final  bool loadingMore;
 final  AppFailure? moreFailure;

/// Create a copy of ClientsState
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$ClientsSuccessCopyWith<ClientsSuccess> get copyWith => _$ClientsSuccessCopyWithImpl<ClientsSuccess>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is ClientsSuccess&&const DeepCollectionEquality().equals(other.items, _items)&&(identical(other.query, query) || other.query == query)&&(identical(other.next, next) || other.next == next)&&(identical(other.zone, zone) || other.zone == zone)&&(identical(other.loadingMore, loadingMore) || other.loadingMore == loadingMore)&&(identical(other.moreFailure, moreFailure) || other.moreFailure == moreFailure));
}


@override
int get hashCode {
    return Object.hash(runtimeType,const DeepCollectionEquality().hash(_items),query,next,zone,loadingMore,moreFailure);
}

@override
String toString() {
    return 'ClientsState.success(items: $items, query: $query, next: $next, zone: $zone, loadingMore: $loadingMore, moreFailure: $moreFailure)';
}


}

/// @nodoc
abstract mixin class $ClientsSuccessCopyWith<$Res> implements $ClientsStateCopyWith<$Res> {
  factory $ClientsSuccessCopyWith(ClientsSuccess value, $Res Function(ClientsSuccess) _then) = _$ClientsSuccessCopyWithImpl;
@override @useResult
$Res call({
 List<SalonClient> items, String query, ClientsCursor? next, EstablishmentTimeZone? zone, bool loadingMore, AppFailure? moreFailure
});




}
/// @nodoc
class _$ClientsSuccessCopyWithImpl<$Res>
    implements $ClientsSuccessCopyWith<$Res> {
  _$ClientsSuccessCopyWithImpl(this._self, this._then);

  final ClientsSuccess _self;
  final $Res Function(ClientsSuccess) _then;

/// Create a copy of ClientsState
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? items = null,Object? query = null,Object? next = freezed,Object? zone = freezed,Object? loadingMore = null,Object? moreFailure = freezed,}) {
  return _then(ClientsSuccess(
items: null == items ? _self._items : items // ignore: cast_nullable_to_non_nullable
as List<SalonClient>,query: null == query ? _self.query : query // ignore: cast_nullable_to_non_nullable
as String,next: freezed == next ? _self.next : next // ignore: cast_nullable_to_non_nullable
as ClientsCursor?,zone: freezed == zone ? _self.zone : zone // ignore: cast_nullable_to_non_nullable
as EstablishmentTimeZone?,loadingMore: null == loadingMore ? _self.loadingMore : loadingMore // ignore: cast_nullable_to_non_nullable
as bool,moreFailure: freezed == moreFailure ? _self.moreFailure : moreFailure // ignore: cast_nullable_to_non_nullable
as AppFailure?,
  ));
}


}

// dart format on
