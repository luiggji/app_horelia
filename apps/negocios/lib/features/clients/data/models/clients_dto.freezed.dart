// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'clients_dto.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$SalonClientDto {

 String? get clientId; String? get name; String? get whatsappE164; bool get hasApp; String? get lastVisitAt; bool get possibleDuplicate;
/// Create a copy of SalonClientDto
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$SalonClientDtoCopyWith<SalonClientDto> get copyWith => _$SalonClientDtoCopyWithImpl<SalonClientDto>(this as SalonClientDto, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as SalonClientDto;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is SalonClientDto&&(identical(other.clientId, _this.clientId) || other.clientId == _this.clientId)&&(identical(other.name, _this.name) || other.name == _this.name)&&(identical(other.whatsappE164, _this.whatsappE164) || other.whatsappE164 == _this.whatsappE164)&&(identical(other.hasApp, _this.hasApp) || other.hasApp == _this.hasApp)&&(identical(other.lastVisitAt, _this.lastVisitAt) || other.lastVisitAt == _this.lastVisitAt)&&(identical(other.possibleDuplicate, _this.possibleDuplicate) || other.possibleDuplicate == _this.possibleDuplicate));
}


@override
int get hashCode {
  final _this = this as SalonClientDto;
  return Object.hash(runtimeType,_this.clientId,_this.name,_this.whatsappE164,_this.hasApp,_this.lastVisitAt,_this.possibleDuplicate);
}

@override
String toString() {
  final _this = this as SalonClientDto;
  return 'SalonClientDto(clientId: ${_this.clientId}, name: ${_this.name}, whatsappE164: ${_this.whatsappE164}, hasApp: ${_this.hasApp}, lastVisitAt: ${_this.lastVisitAt}, possibleDuplicate: ${_this.possibleDuplicate})';
}


}

/// @nodoc
abstract mixin class $SalonClientDtoCopyWith<$Res>  {
  factory $SalonClientDtoCopyWith(SalonClientDto value, $Res Function(SalonClientDto) _then) = _$SalonClientDtoCopyWithImpl;
@useResult
$Res call({
 String? clientId, String? name, String? whatsappE164, bool hasApp, String? lastVisitAt, bool possibleDuplicate
});




}
/// @nodoc
class _$SalonClientDtoCopyWithImpl<$Res>
    implements $SalonClientDtoCopyWith<$Res> {
  _$SalonClientDtoCopyWithImpl(this._self, this._then);

  final SalonClientDto _self;
  final $Res Function(SalonClientDto) _then;

/// Create a copy of SalonClientDto
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? clientId = freezed,Object? name = freezed,Object? whatsappE164 = freezed,Object? hasApp = null,Object? lastVisitAt = freezed,Object? possibleDuplicate = null,}) {
  return _then(SalonClientDto(
clientId: freezed == clientId ? _self.clientId : clientId // ignore: cast_nullable_to_non_nullable
as String?,name: freezed == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String?,whatsappE164: freezed == whatsappE164 ? _self.whatsappE164 : whatsappE164 // ignore: cast_nullable_to_non_nullable
as String?,hasApp: null == hasApp ? _self.hasApp : hasApp // ignore: cast_nullable_to_non_nullable
as bool,lastVisitAt: freezed == lastVisitAt ? _self.lastVisitAt : lastVisitAt // ignore: cast_nullable_to_non_nullable
as String?,possibleDuplicate: null == possibleDuplicate ? _self.possibleDuplicate : possibleDuplicate // ignore: cast_nullable_to_non_nullable
as bool,
  ));
}

}


/// Adds pattern-matching-related methods to [SalonClientDto].
extension SalonClientDtoPatterns on SalonClientDto {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _SalonClientDto value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _SalonClientDto() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _SalonClientDto value)  $default,){
final _that = this;
switch (_that) {
case _SalonClientDto():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _SalonClientDto value)?  $default,){
final _that = this;
switch (_that) {
case _SalonClientDto() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String? clientId,  String? name,  String? whatsappE164,  bool hasApp,  String? lastVisitAt,  bool possibleDuplicate)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _SalonClientDto() when $default != null:
return $default(_that.clientId,_that.name,_that.whatsappE164,_that.hasApp,_that.lastVisitAt,_that.possibleDuplicate);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String? clientId,  String? name,  String? whatsappE164,  bool hasApp,  String? lastVisitAt,  bool possibleDuplicate)  $default,) {final _that = this;
switch (_that) {
case _SalonClientDto():
return $default(_that.clientId,_that.name,_that.whatsappE164,_that.hasApp,_that.lastVisitAt,_that.possibleDuplicate);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String? clientId,  String? name,  String? whatsappE164,  bool hasApp,  String? lastVisitAt,  bool possibleDuplicate)?  $default,) {final _that = this;
switch (_that) {
case _SalonClientDto() when $default != null:
return $default(_that.clientId,_that.name,_that.whatsappE164,_that.hasApp,_that.lastVisitAt,_that.possibleDuplicate);case _:
  return null;

}
}

}

/// @nodoc


class _SalonClientDto implements SalonClientDto {
  const _SalonClientDto({this.clientId, this.name, this.whatsappE164, this.hasApp = false, this.lastVisitAt, this.possibleDuplicate = false});
  

@override final  String? clientId;
@override final  String? name;
@override final  String? whatsappE164;
@override@JsonKey() final  bool hasApp;
@override final  String? lastVisitAt;
@override@JsonKey() final  bool possibleDuplicate;

/// Create a copy of SalonClientDto
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$SalonClientDtoCopyWith<_SalonClientDto> get copyWith => __$SalonClientDtoCopyWithImpl<_SalonClientDto>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _SalonClientDto&&(identical(other.clientId, clientId) || other.clientId == clientId)&&(identical(other.name, name) || other.name == name)&&(identical(other.whatsappE164, whatsappE164) || other.whatsappE164 == whatsappE164)&&(identical(other.hasApp, hasApp) || other.hasApp == hasApp)&&(identical(other.lastVisitAt, lastVisitAt) || other.lastVisitAt == lastVisitAt)&&(identical(other.possibleDuplicate, possibleDuplicate) || other.possibleDuplicate == possibleDuplicate));
}


@override
int get hashCode {
    return Object.hash(runtimeType,clientId,name,whatsappE164,hasApp,lastVisitAt,possibleDuplicate);
}

@override
String toString() {
    return 'SalonClientDto(clientId: $clientId, name: $name, whatsappE164: $whatsappE164, hasApp: $hasApp, lastVisitAt: $lastVisitAt, possibleDuplicate: $possibleDuplicate)';
}


}

/// @nodoc
abstract mixin class _$SalonClientDtoCopyWith<$Res> implements $SalonClientDtoCopyWith<$Res> {
  factory _$SalonClientDtoCopyWith(_SalonClientDto value, $Res Function(_SalonClientDto) _then) = __$SalonClientDtoCopyWithImpl;
@override @useResult
$Res call({
 String? clientId, String? name, String? whatsappE164, bool hasApp, String? lastVisitAt, bool possibleDuplicate
});




}
/// @nodoc
class __$SalonClientDtoCopyWithImpl<$Res>
    implements _$SalonClientDtoCopyWith<$Res> {
  __$SalonClientDtoCopyWithImpl(this._self, this._then);

  final _SalonClientDto _self;
  final $Res Function(_SalonClientDto) _then;

/// Create a copy of SalonClientDto
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? clientId = freezed,Object? name = freezed,Object? whatsappE164 = freezed,Object? hasApp = null,Object? lastVisitAt = freezed,Object? possibleDuplicate = null,}) {
  return _then(_SalonClientDto(
clientId: freezed == clientId ? _self.clientId : clientId // ignore: cast_nullable_to_non_nullable
as String?,name: freezed == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String?,whatsappE164: freezed == whatsappE164 ? _self.whatsappE164 : whatsappE164 // ignore: cast_nullable_to_non_nullable
as String?,hasApp: null == hasApp ? _self.hasApp : hasApp // ignore: cast_nullable_to_non_nullable
as bool,lastVisitAt: freezed == lastVisitAt ? _self.lastVisitAt : lastVisitAt // ignore: cast_nullable_to_non_nullable
as String?,possibleDuplicate: null == possibleDuplicate ? _self.possibleDuplicate : possibleDuplicate // ignore: cast_nullable_to_non_nullable
as bool,
  ));
}


}

/// @nodoc
mixin _$ClientsPageDto {

 List<SalonClientDto> get items; String? get nextClientId; String? get nextLastVisitAt; String? get nextName; String? get timezone;
/// Create a copy of ClientsPageDto
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$ClientsPageDtoCopyWith<ClientsPageDto> get copyWith => _$ClientsPageDtoCopyWithImpl<ClientsPageDto>(this as ClientsPageDto, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as ClientsPageDto;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is ClientsPageDto&&const DeepCollectionEquality().equals(other.items, _this.items)&&(identical(other.nextClientId, _this.nextClientId) || other.nextClientId == _this.nextClientId)&&(identical(other.nextLastVisitAt, _this.nextLastVisitAt) || other.nextLastVisitAt == _this.nextLastVisitAt)&&(identical(other.nextName, _this.nextName) || other.nextName == _this.nextName)&&(identical(other.timezone, _this.timezone) || other.timezone == _this.timezone));
}


@override
int get hashCode {
  final _this = this as ClientsPageDto;
  return Object.hash(runtimeType,const DeepCollectionEquality().hash(_this.items),_this.nextClientId,_this.nextLastVisitAt,_this.nextName,_this.timezone);
}

@override
String toString() {
  final _this = this as ClientsPageDto;
  return 'ClientsPageDto(items: ${_this.items}, nextClientId: ${_this.nextClientId}, nextLastVisitAt: ${_this.nextLastVisitAt}, nextName: ${_this.nextName}, timezone: ${_this.timezone})';
}


}

/// @nodoc
abstract mixin class $ClientsPageDtoCopyWith<$Res>  {
  factory $ClientsPageDtoCopyWith(ClientsPageDto value, $Res Function(ClientsPageDto) _then) = _$ClientsPageDtoCopyWithImpl;
@useResult
$Res call({
 List<SalonClientDto> items, String? nextClientId, String? nextLastVisitAt, String? nextName, String? timezone
});




}
/// @nodoc
class _$ClientsPageDtoCopyWithImpl<$Res>
    implements $ClientsPageDtoCopyWith<$Res> {
  _$ClientsPageDtoCopyWithImpl(this._self, this._then);

  final ClientsPageDto _self;
  final $Res Function(ClientsPageDto) _then;

/// Create a copy of ClientsPageDto
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? items = null,Object? nextClientId = freezed,Object? nextLastVisitAt = freezed,Object? nextName = freezed,Object? timezone = freezed,}) {
  return _then(ClientsPageDto(
items: null == items ? _self.items : items // ignore: cast_nullable_to_non_nullable
as List<SalonClientDto>,nextClientId: freezed == nextClientId ? _self.nextClientId : nextClientId // ignore: cast_nullable_to_non_nullable
as String?,nextLastVisitAt: freezed == nextLastVisitAt ? _self.nextLastVisitAt : nextLastVisitAt // ignore: cast_nullable_to_non_nullable
as String?,nextName: freezed == nextName ? _self.nextName : nextName // ignore: cast_nullable_to_non_nullable
as String?,timezone: freezed == timezone ? _self.timezone : timezone // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}

}


/// Adds pattern-matching-related methods to [ClientsPageDto].
extension ClientsPageDtoPatterns on ClientsPageDto {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _ClientsPageDto value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _ClientsPageDto() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _ClientsPageDto value)  $default,){
final _that = this;
switch (_that) {
case _ClientsPageDto():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _ClientsPageDto value)?  $default,){
final _that = this;
switch (_that) {
case _ClientsPageDto() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( List<SalonClientDto> items,  String? nextClientId,  String? nextLastVisitAt,  String? nextName,  String? timezone)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _ClientsPageDto() when $default != null:
return $default(_that.items,_that.nextClientId,_that.nextLastVisitAt,_that.nextName,_that.timezone);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( List<SalonClientDto> items,  String? nextClientId,  String? nextLastVisitAt,  String? nextName,  String? timezone)  $default,) {final _that = this;
switch (_that) {
case _ClientsPageDto():
return $default(_that.items,_that.nextClientId,_that.nextLastVisitAt,_that.nextName,_that.timezone);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( List<SalonClientDto> items,  String? nextClientId,  String? nextLastVisitAt,  String? nextName,  String? timezone)?  $default,) {final _that = this;
switch (_that) {
case _ClientsPageDto() when $default != null:
return $default(_that.items,_that.nextClientId,_that.nextLastVisitAt,_that.nextName,_that.timezone);case _:
  return null;

}
}

}

/// @nodoc


class _ClientsPageDto implements ClientsPageDto {
  const _ClientsPageDto({ List<SalonClientDto> items = const [], this.nextClientId, this.nextLastVisitAt, this.nextName, this.timezone}): _items = items;
  

 final  List<SalonClientDto> _items;
@override@JsonKey() List<SalonClientDto> get items {
  if (_items is EqualUnmodifiableListView) return _items;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_items);
}

@override final  String? nextClientId;
@override final  String? nextLastVisitAt;
@override final  String? nextName;
@override final  String? timezone;

/// Create a copy of ClientsPageDto
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$ClientsPageDtoCopyWith<_ClientsPageDto> get copyWith => __$ClientsPageDtoCopyWithImpl<_ClientsPageDto>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _ClientsPageDto&&const DeepCollectionEquality().equals(other.items, _items)&&(identical(other.nextClientId, nextClientId) || other.nextClientId == nextClientId)&&(identical(other.nextLastVisitAt, nextLastVisitAt) || other.nextLastVisitAt == nextLastVisitAt)&&(identical(other.nextName, nextName) || other.nextName == nextName)&&(identical(other.timezone, timezone) || other.timezone == timezone));
}


@override
int get hashCode {
    return Object.hash(runtimeType,const DeepCollectionEquality().hash(_items),nextClientId,nextLastVisitAt,nextName,timezone);
}

@override
String toString() {
    return 'ClientsPageDto(items: $items, nextClientId: $nextClientId, nextLastVisitAt: $nextLastVisitAt, nextName: $nextName, timezone: $timezone)';
}


}

/// @nodoc
abstract mixin class _$ClientsPageDtoCopyWith<$Res> implements $ClientsPageDtoCopyWith<$Res> {
  factory _$ClientsPageDtoCopyWith(_ClientsPageDto value, $Res Function(_ClientsPageDto) _then) = __$ClientsPageDtoCopyWithImpl;
@override @useResult
$Res call({
 List<SalonClientDto> items, String? nextClientId, String? nextLastVisitAt, String? nextName, String? timezone
});




}
/// @nodoc
class __$ClientsPageDtoCopyWithImpl<$Res>
    implements _$ClientsPageDtoCopyWith<$Res> {
  __$ClientsPageDtoCopyWithImpl(this._self, this._then);

  final _ClientsPageDto _self;
  final $Res Function(_ClientsPageDto) _then;

/// Create a copy of ClientsPageDto
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? items = null,Object? nextClientId = freezed,Object? nextLastVisitAt = freezed,Object? nextName = freezed,Object? timezone = freezed,}) {
  return _then(_ClientsPageDto(
items: null == items ? _self._items : items // ignore: cast_nullable_to_non_nullable
as List<SalonClientDto>,nextClientId: freezed == nextClientId ? _self.nextClientId : nextClientId // ignore: cast_nullable_to_non_nullable
as String?,nextLastVisitAt: freezed == nextLastVisitAt ? _self.nextLastVisitAt : nextLastVisitAt // ignore: cast_nullable_to_non_nullable
as String?,nextName: freezed == nextName ? _self.nextName : nextName // ignore: cast_nullable_to_non_nullable
as String?,timezone: freezed == timezone ? _self.timezone : timezone // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}


}

/// @nodoc
mixin _$ClientDto {

 String? get id; String? get establishmentId; String? get timezone; String? get name; String? get whatsappE164; bool get hasApp; bool get accountDeleted; String? get since;
/// Create a copy of ClientDto
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$ClientDtoCopyWith<ClientDto> get copyWith => _$ClientDtoCopyWithImpl<ClientDto>(this as ClientDto, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as ClientDto;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is ClientDto&&(identical(other.id, _this.id) || other.id == _this.id)&&(identical(other.establishmentId, _this.establishmentId) || other.establishmentId == _this.establishmentId)&&(identical(other.timezone, _this.timezone) || other.timezone == _this.timezone)&&(identical(other.name, _this.name) || other.name == _this.name)&&(identical(other.whatsappE164, _this.whatsappE164) || other.whatsappE164 == _this.whatsappE164)&&(identical(other.hasApp, _this.hasApp) || other.hasApp == _this.hasApp)&&(identical(other.accountDeleted, _this.accountDeleted) || other.accountDeleted == _this.accountDeleted)&&(identical(other.since, _this.since) || other.since == _this.since));
}


@override
int get hashCode {
  final _this = this as ClientDto;
  return Object.hash(runtimeType,_this.id,_this.establishmentId,_this.timezone,_this.name,_this.whatsappE164,_this.hasApp,_this.accountDeleted,_this.since);
}

@override
String toString() {
  final _this = this as ClientDto;
  return 'ClientDto(id: ${_this.id}, establishmentId: ${_this.establishmentId}, timezone: ${_this.timezone}, name: ${_this.name}, whatsappE164: ${_this.whatsappE164}, hasApp: ${_this.hasApp}, accountDeleted: ${_this.accountDeleted}, since: ${_this.since})';
}


}

/// @nodoc
abstract mixin class $ClientDtoCopyWith<$Res>  {
  factory $ClientDtoCopyWith(ClientDto value, $Res Function(ClientDto) _then) = _$ClientDtoCopyWithImpl;
@useResult
$Res call({
 String? id, String? establishmentId, String? timezone, String? name, String? whatsappE164, bool hasApp, bool accountDeleted, String? since
});




}
/// @nodoc
class _$ClientDtoCopyWithImpl<$Res>
    implements $ClientDtoCopyWith<$Res> {
  _$ClientDtoCopyWithImpl(this._self, this._then);

  final ClientDto _self;
  final $Res Function(ClientDto) _then;

/// Create a copy of ClientDto
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = freezed,Object? establishmentId = freezed,Object? timezone = freezed,Object? name = freezed,Object? whatsappE164 = freezed,Object? hasApp = null,Object? accountDeleted = null,Object? since = freezed,}) {
  return _then(ClientDto(
id: freezed == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String?,establishmentId: freezed == establishmentId ? _self.establishmentId : establishmentId // ignore: cast_nullable_to_non_nullable
as String?,timezone: freezed == timezone ? _self.timezone : timezone // ignore: cast_nullable_to_non_nullable
as String?,name: freezed == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String?,whatsappE164: freezed == whatsappE164 ? _self.whatsappE164 : whatsappE164 // ignore: cast_nullable_to_non_nullable
as String?,hasApp: null == hasApp ? _self.hasApp : hasApp // ignore: cast_nullable_to_non_nullable
as bool,accountDeleted: null == accountDeleted ? _self.accountDeleted : accountDeleted // ignore: cast_nullable_to_non_nullable
as bool,since: freezed == since ? _self.since : since // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}

}


/// Adds pattern-matching-related methods to [ClientDto].
extension ClientDtoPatterns on ClientDto {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _ClientDto value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _ClientDto() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _ClientDto value)  $default,){
final _that = this;
switch (_that) {
case _ClientDto():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _ClientDto value)?  $default,){
final _that = this;
switch (_that) {
case _ClientDto() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String? id,  String? establishmentId,  String? timezone,  String? name,  String? whatsappE164,  bool hasApp,  bool accountDeleted,  String? since)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _ClientDto() when $default != null:
return $default(_that.id,_that.establishmentId,_that.timezone,_that.name,_that.whatsappE164,_that.hasApp,_that.accountDeleted,_that.since);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String? id,  String? establishmentId,  String? timezone,  String? name,  String? whatsappE164,  bool hasApp,  bool accountDeleted,  String? since)  $default,) {final _that = this;
switch (_that) {
case _ClientDto():
return $default(_that.id,_that.establishmentId,_that.timezone,_that.name,_that.whatsappE164,_that.hasApp,_that.accountDeleted,_that.since);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String? id,  String? establishmentId,  String? timezone,  String? name,  String? whatsappE164,  bool hasApp,  bool accountDeleted,  String? since)?  $default,) {final _that = this;
switch (_that) {
case _ClientDto() when $default != null:
return $default(_that.id,_that.establishmentId,_that.timezone,_that.name,_that.whatsappE164,_that.hasApp,_that.accountDeleted,_that.since);case _:
  return null;

}
}

}

/// @nodoc


class _ClientDto implements ClientDto {
  const _ClientDto({this.id, this.establishmentId, this.timezone, this.name, this.whatsappE164, this.hasApp = false, this.accountDeleted = false, this.since});
  

@override final  String? id;
@override final  String? establishmentId;
@override final  String? timezone;
@override final  String? name;
@override final  String? whatsappE164;
@override@JsonKey() final  bool hasApp;
@override@JsonKey() final  bool accountDeleted;
@override final  String? since;

/// Create a copy of ClientDto
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$ClientDtoCopyWith<_ClientDto> get copyWith => __$ClientDtoCopyWithImpl<_ClientDto>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _ClientDto&&(identical(other.id, id) || other.id == id)&&(identical(other.establishmentId, establishmentId) || other.establishmentId == establishmentId)&&(identical(other.timezone, timezone) || other.timezone == timezone)&&(identical(other.name, name) || other.name == name)&&(identical(other.whatsappE164, whatsappE164) || other.whatsappE164 == whatsappE164)&&(identical(other.hasApp, hasApp) || other.hasApp == hasApp)&&(identical(other.accountDeleted, accountDeleted) || other.accountDeleted == accountDeleted)&&(identical(other.since, since) || other.since == since));
}


@override
int get hashCode {
    return Object.hash(runtimeType,id,establishmentId,timezone,name,whatsappE164,hasApp,accountDeleted,since);
}

@override
String toString() {
    return 'ClientDto(id: $id, establishmentId: $establishmentId, timezone: $timezone, name: $name, whatsappE164: $whatsappE164, hasApp: $hasApp, accountDeleted: $accountDeleted, since: $since)';
}


}

/// @nodoc
abstract mixin class _$ClientDtoCopyWith<$Res> implements $ClientDtoCopyWith<$Res> {
  factory _$ClientDtoCopyWith(_ClientDto value, $Res Function(_ClientDto) _then) = __$ClientDtoCopyWithImpl;
@override @useResult
$Res call({
 String? id, String? establishmentId, String? timezone, String? name, String? whatsappE164, bool hasApp, bool accountDeleted, String? since
});




}
/// @nodoc
class __$ClientDtoCopyWithImpl<$Res>
    implements _$ClientDtoCopyWith<$Res> {
  __$ClientDtoCopyWithImpl(this._self, this._then);

  final _ClientDto _self;
  final $Res Function(_ClientDto) _then;

/// Create a copy of ClientDto
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = freezed,Object? establishmentId = freezed,Object? timezone = freezed,Object? name = freezed,Object? whatsappE164 = freezed,Object? hasApp = null,Object? accountDeleted = null,Object? since = freezed,}) {
  return _then(_ClientDto(
id: freezed == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String?,establishmentId: freezed == establishmentId ? _self.establishmentId : establishmentId // ignore: cast_nullable_to_non_nullable
as String?,timezone: freezed == timezone ? _self.timezone : timezone // ignore: cast_nullable_to_non_nullable
as String?,name: freezed == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String?,whatsappE164: freezed == whatsappE164 ? _self.whatsappE164 : whatsappE164 // ignore: cast_nullable_to_non_nullable
as String?,hasApp: null == hasApp ? _self.hasApp : hasApp // ignore: cast_nullable_to_non_nullable
as bool,accountDeleted: null == accountDeleted ? _self.accountDeleted : accountDeleted // ignore: cast_nullable_to_non_nullable
as bool,since: freezed == since ? _self.since : since // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}


}

/// @nodoc
mixin _$ClientChoiceDto {

 ClientDto get client; bool get existing;
/// Create a copy of ClientChoiceDto
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$ClientChoiceDtoCopyWith<ClientChoiceDto> get copyWith => _$ClientChoiceDtoCopyWithImpl<ClientChoiceDto>(this as ClientChoiceDto, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as ClientChoiceDto;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is ClientChoiceDto&&(identical(other.client, _this.client) || other.client == _this.client)&&(identical(other.existing, _this.existing) || other.existing == _this.existing));
}


@override
int get hashCode {
  final _this = this as ClientChoiceDto;
  return Object.hash(runtimeType,_this.client,_this.existing);
}

@override
String toString() {
  final _this = this as ClientChoiceDto;
  return 'ClientChoiceDto(client: ${_this.client}, existing: ${_this.existing})';
}


}

/// @nodoc
abstract mixin class $ClientChoiceDtoCopyWith<$Res>  {
  factory $ClientChoiceDtoCopyWith(ClientChoiceDto value, $Res Function(ClientChoiceDto) _then) = _$ClientChoiceDtoCopyWithImpl;
@useResult
$Res call({
 ClientDto client, bool existing
});


$ClientDtoCopyWith<$Res> get client;

}
/// @nodoc
class _$ClientChoiceDtoCopyWithImpl<$Res>
    implements $ClientChoiceDtoCopyWith<$Res> {
  _$ClientChoiceDtoCopyWithImpl(this._self, this._then);

  final ClientChoiceDto _self;
  final $Res Function(ClientChoiceDto) _then;

/// Create a copy of ClientChoiceDto
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? client = null,Object? existing = null,}) {
  return _then(ClientChoiceDto(
client: null == client ? _self.client : client // ignore: cast_nullable_to_non_nullable
as ClientDto,existing: null == existing ? _self.existing : existing // ignore: cast_nullable_to_non_nullable
as bool,
  ));
}
/// Create a copy of ClientChoiceDto
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$ClientDtoCopyWith<$Res> get client {
  
  return $ClientDtoCopyWith<$Res>(_self.client, (value) {
    return _then(_self.copyWith(client: value));
  });
}
}


/// Adds pattern-matching-related methods to [ClientChoiceDto].
extension ClientChoiceDtoPatterns on ClientChoiceDto {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _ClientChoiceDto value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _ClientChoiceDto() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _ClientChoiceDto value)  $default,){
final _that = this;
switch (_that) {
case _ClientChoiceDto():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _ClientChoiceDto value)?  $default,){
final _that = this;
switch (_that) {
case _ClientChoiceDto() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( ClientDto client,  bool existing)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _ClientChoiceDto() when $default != null:
return $default(_that.client,_that.existing);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( ClientDto client,  bool existing)  $default,) {final _that = this;
switch (_that) {
case _ClientChoiceDto():
return $default(_that.client,_that.existing);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( ClientDto client,  bool existing)?  $default,) {final _that = this;
switch (_that) {
case _ClientChoiceDto() when $default != null:
return $default(_that.client,_that.existing);case _:
  return null;

}
}

}

/// @nodoc


class _ClientChoiceDto implements ClientChoiceDto {
  const _ClientChoiceDto({required this.client, this.existing = false});
  

@override final  ClientDto client;
@override@JsonKey() final  bool existing;

/// Create a copy of ClientChoiceDto
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$ClientChoiceDtoCopyWith<_ClientChoiceDto> get copyWith => __$ClientChoiceDtoCopyWithImpl<_ClientChoiceDto>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _ClientChoiceDto&&(identical(other.client, client) || other.client == client)&&(identical(other.existing, existing) || other.existing == existing));
}


@override
int get hashCode {
    return Object.hash(runtimeType,client,existing);
}

@override
String toString() {
    return 'ClientChoiceDto(client: $client, existing: $existing)';
}


}

/// @nodoc
abstract mixin class _$ClientChoiceDtoCopyWith<$Res> implements $ClientChoiceDtoCopyWith<$Res> {
  factory _$ClientChoiceDtoCopyWith(_ClientChoiceDto value, $Res Function(_ClientChoiceDto) _then) = __$ClientChoiceDtoCopyWithImpl;
@override @useResult
$Res call({
 ClientDto client, bool existing
});


@override $ClientDtoCopyWith<$Res> get client;

}
/// @nodoc
class __$ClientChoiceDtoCopyWithImpl<$Res>
    implements _$ClientChoiceDtoCopyWith<$Res> {
  __$ClientChoiceDtoCopyWithImpl(this._self, this._then);

  final _ClientChoiceDto _self;
  final $Res Function(_ClientChoiceDto) _then;

/// Create a copy of ClientChoiceDto
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? client = null,Object? existing = null,}) {
  return _then(_ClientChoiceDto(
client: null == client ? _self.client : client // ignore: cast_nullable_to_non_nullable
as ClientDto,existing: null == existing ? _self.existing : existing // ignore: cast_nullable_to_non_nullable
as bool,
  ));
}

/// Create a copy of ClientChoiceDto
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$ClientDtoCopyWith<$Res> get client {
  
  return $ClientDtoCopyWith<$Res>(_self.client, (value) {
    return _then(_self.copyWith(client: value));
  });
}
}

/// @nodoc
mixin _$ClientNoteDto {

 String? get body; String? get updatedAt; String? get updatedByName;
/// Create a copy of ClientNoteDto
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$ClientNoteDtoCopyWith<ClientNoteDto> get copyWith => _$ClientNoteDtoCopyWithImpl<ClientNoteDto>(this as ClientNoteDto, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as ClientNoteDto;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is ClientNoteDto&&(identical(other.body, _this.body) || other.body == _this.body)&&(identical(other.updatedAt, _this.updatedAt) || other.updatedAt == _this.updatedAt)&&(identical(other.updatedByName, _this.updatedByName) || other.updatedByName == _this.updatedByName));
}


@override
int get hashCode {
  final _this = this as ClientNoteDto;
  return Object.hash(runtimeType,_this.body,_this.updatedAt,_this.updatedByName);
}

@override
String toString() {
  final _this = this as ClientNoteDto;
  return 'ClientNoteDto(body: ${_this.body}, updatedAt: ${_this.updatedAt}, updatedByName: ${_this.updatedByName})';
}


}

/// @nodoc
abstract mixin class $ClientNoteDtoCopyWith<$Res>  {
  factory $ClientNoteDtoCopyWith(ClientNoteDto value, $Res Function(ClientNoteDto) _then) = _$ClientNoteDtoCopyWithImpl;
@useResult
$Res call({
 String? body, String? updatedAt, String? updatedByName
});




}
/// @nodoc
class _$ClientNoteDtoCopyWithImpl<$Res>
    implements $ClientNoteDtoCopyWith<$Res> {
  _$ClientNoteDtoCopyWithImpl(this._self, this._then);

  final ClientNoteDto _self;
  final $Res Function(ClientNoteDto) _then;

/// Create a copy of ClientNoteDto
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? body = freezed,Object? updatedAt = freezed,Object? updatedByName = freezed,}) {
  return _then(ClientNoteDto(
body: freezed == body ? _self.body : body // ignore: cast_nullable_to_non_nullable
as String?,updatedAt: freezed == updatedAt ? _self.updatedAt : updatedAt // ignore: cast_nullable_to_non_nullable
as String?,updatedByName: freezed == updatedByName ? _self.updatedByName : updatedByName // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}

}


/// Adds pattern-matching-related methods to [ClientNoteDto].
extension ClientNoteDtoPatterns on ClientNoteDto {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _ClientNoteDto value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _ClientNoteDto() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _ClientNoteDto value)  $default,){
final _that = this;
switch (_that) {
case _ClientNoteDto():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _ClientNoteDto value)?  $default,){
final _that = this;
switch (_that) {
case _ClientNoteDto() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String? body,  String? updatedAt,  String? updatedByName)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _ClientNoteDto() when $default != null:
return $default(_that.body,_that.updatedAt,_that.updatedByName);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String? body,  String? updatedAt,  String? updatedByName)  $default,) {final _that = this;
switch (_that) {
case _ClientNoteDto():
return $default(_that.body,_that.updatedAt,_that.updatedByName);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String? body,  String? updatedAt,  String? updatedByName)?  $default,) {final _that = this;
switch (_that) {
case _ClientNoteDto() when $default != null:
return $default(_that.body,_that.updatedAt,_that.updatedByName);case _:
  return null;

}
}

}

/// @nodoc


class _ClientNoteDto implements ClientNoteDto {
  const _ClientNoteDto({this.body, this.updatedAt, this.updatedByName});
  

@override final  String? body;
@override final  String? updatedAt;
@override final  String? updatedByName;

/// Create a copy of ClientNoteDto
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$ClientNoteDtoCopyWith<_ClientNoteDto> get copyWith => __$ClientNoteDtoCopyWithImpl<_ClientNoteDto>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _ClientNoteDto&&(identical(other.body, body) || other.body == body)&&(identical(other.updatedAt, updatedAt) || other.updatedAt == updatedAt)&&(identical(other.updatedByName, updatedByName) || other.updatedByName == updatedByName));
}


@override
int get hashCode {
    return Object.hash(runtimeType,body,updatedAt,updatedByName);
}

@override
String toString() {
    return 'ClientNoteDto(body: $body, updatedAt: $updatedAt, updatedByName: $updatedByName)';
}


}

/// @nodoc
abstract mixin class _$ClientNoteDtoCopyWith<$Res> implements $ClientNoteDtoCopyWith<$Res> {
  factory _$ClientNoteDtoCopyWith(_ClientNoteDto value, $Res Function(_ClientNoteDto) _then) = __$ClientNoteDtoCopyWithImpl;
@override @useResult
$Res call({
 String? body, String? updatedAt, String? updatedByName
});




}
/// @nodoc
class __$ClientNoteDtoCopyWithImpl<$Res>
    implements _$ClientNoteDtoCopyWith<$Res> {
  __$ClientNoteDtoCopyWithImpl(this._self, this._then);

  final _ClientNoteDto _self;
  final $Res Function(_ClientNoteDto) _then;

/// Create a copy of ClientNoteDto
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? body = freezed,Object? updatedAt = freezed,Object? updatedByName = freezed,}) {
  return _then(_ClientNoteDto(
body: freezed == body ? _self.body : body // ignore: cast_nullable_to_non_nullable
as String?,updatedAt: freezed == updatedAt ? _self.updatedAt : updatedAt // ignore: cast_nullable_to_non_nullable
as String?,updatedByName: freezed == updatedByName ? _self.updatedByName : updatedByName // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}


}

/// @nodoc
mixin _$ClientStatsDto {

 int get completed; int get noShow; int get cancelledByClient; int get cancelledByEstablishment; String? get lastVisitAt;
/// Create a copy of ClientStatsDto
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$ClientStatsDtoCopyWith<ClientStatsDto> get copyWith => _$ClientStatsDtoCopyWithImpl<ClientStatsDto>(this as ClientStatsDto, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as ClientStatsDto;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is ClientStatsDto&&(identical(other.completed, _this.completed) || other.completed == _this.completed)&&(identical(other.noShow, _this.noShow) || other.noShow == _this.noShow)&&(identical(other.cancelledByClient, _this.cancelledByClient) || other.cancelledByClient == _this.cancelledByClient)&&(identical(other.cancelledByEstablishment, _this.cancelledByEstablishment) || other.cancelledByEstablishment == _this.cancelledByEstablishment)&&(identical(other.lastVisitAt, _this.lastVisitAt) || other.lastVisitAt == _this.lastVisitAt));
}


@override
int get hashCode {
  final _this = this as ClientStatsDto;
  return Object.hash(runtimeType,_this.completed,_this.noShow,_this.cancelledByClient,_this.cancelledByEstablishment,_this.lastVisitAt);
}

@override
String toString() {
  final _this = this as ClientStatsDto;
  return 'ClientStatsDto(completed: ${_this.completed}, noShow: ${_this.noShow}, cancelledByClient: ${_this.cancelledByClient}, cancelledByEstablishment: ${_this.cancelledByEstablishment}, lastVisitAt: ${_this.lastVisitAt})';
}


}

/// @nodoc
abstract mixin class $ClientStatsDtoCopyWith<$Res>  {
  factory $ClientStatsDtoCopyWith(ClientStatsDto value, $Res Function(ClientStatsDto) _then) = _$ClientStatsDtoCopyWithImpl;
@useResult
$Res call({
 int completed, int noShow, int cancelledByClient, int cancelledByEstablishment, String? lastVisitAt
});




}
/// @nodoc
class _$ClientStatsDtoCopyWithImpl<$Res>
    implements $ClientStatsDtoCopyWith<$Res> {
  _$ClientStatsDtoCopyWithImpl(this._self, this._then);

  final ClientStatsDto _self;
  final $Res Function(ClientStatsDto) _then;

/// Create a copy of ClientStatsDto
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? completed = null,Object? noShow = null,Object? cancelledByClient = null,Object? cancelledByEstablishment = null,Object? lastVisitAt = freezed,}) {
  return _then(ClientStatsDto(
completed: null == completed ? _self.completed : completed // ignore: cast_nullable_to_non_nullable
as int,noShow: null == noShow ? _self.noShow : noShow // ignore: cast_nullable_to_non_nullable
as int,cancelledByClient: null == cancelledByClient ? _self.cancelledByClient : cancelledByClient // ignore: cast_nullable_to_non_nullable
as int,cancelledByEstablishment: null == cancelledByEstablishment ? _self.cancelledByEstablishment : cancelledByEstablishment // ignore: cast_nullable_to_non_nullable
as int,lastVisitAt: freezed == lastVisitAt ? _self.lastVisitAt : lastVisitAt // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}

}


/// Adds pattern-matching-related methods to [ClientStatsDto].
extension ClientStatsDtoPatterns on ClientStatsDto {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _ClientStatsDto value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _ClientStatsDto() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _ClientStatsDto value)  $default,){
final _that = this;
switch (_that) {
case _ClientStatsDto():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _ClientStatsDto value)?  $default,){
final _that = this;
switch (_that) {
case _ClientStatsDto() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( int completed,  int noShow,  int cancelledByClient,  int cancelledByEstablishment,  String? lastVisitAt)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _ClientStatsDto() when $default != null:
return $default(_that.completed,_that.noShow,_that.cancelledByClient,_that.cancelledByEstablishment,_that.lastVisitAt);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( int completed,  int noShow,  int cancelledByClient,  int cancelledByEstablishment,  String? lastVisitAt)  $default,) {final _that = this;
switch (_that) {
case _ClientStatsDto():
return $default(_that.completed,_that.noShow,_that.cancelledByClient,_that.cancelledByEstablishment,_that.lastVisitAt);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( int completed,  int noShow,  int cancelledByClient,  int cancelledByEstablishment,  String? lastVisitAt)?  $default,) {final _that = this;
switch (_that) {
case _ClientStatsDto() when $default != null:
return $default(_that.completed,_that.noShow,_that.cancelledByClient,_that.cancelledByEstablishment,_that.lastVisitAt);case _:
  return null;

}
}

}

/// @nodoc


class _ClientStatsDto implements ClientStatsDto {
  const _ClientStatsDto({this.completed = 0, this.noShow = 0, this.cancelledByClient = 0, this.cancelledByEstablishment = 0, this.lastVisitAt});
  

@override@JsonKey() final  int completed;
@override@JsonKey() final  int noShow;
@override@JsonKey() final  int cancelledByClient;
@override@JsonKey() final  int cancelledByEstablishment;
@override final  String? lastVisitAt;

/// Create a copy of ClientStatsDto
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$ClientStatsDtoCopyWith<_ClientStatsDto> get copyWith => __$ClientStatsDtoCopyWithImpl<_ClientStatsDto>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _ClientStatsDto&&(identical(other.completed, completed) || other.completed == completed)&&(identical(other.noShow, noShow) || other.noShow == noShow)&&(identical(other.cancelledByClient, cancelledByClient) || other.cancelledByClient == cancelledByClient)&&(identical(other.cancelledByEstablishment, cancelledByEstablishment) || other.cancelledByEstablishment == cancelledByEstablishment)&&(identical(other.lastVisitAt, lastVisitAt) || other.lastVisitAt == lastVisitAt));
}


@override
int get hashCode {
    return Object.hash(runtimeType,completed,noShow,cancelledByClient,cancelledByEstablishment,lastVisitAt);
}

@override
String toString() {
    return 'ClientStatsDto(completed: $completed, noShow: $noShow, cancelledByClient: $cancelledByClient, cancelledByEstablishment: $cancelledByEstablishment, lastVisitAt: $lastVisitAt)';
}


}

/// @nodoc
abstract mixin class _$ClientStatsDtoCopyWith<$Res> implements $ClientStatsDtoCopyWith<$Res> {
  factory _$ClientStatsDtoCopyWith(_ClientStatsDto value, $Res Function(_ClientStatsDto) _then) = __$ClientStatsDtoCopyWithImpl;
@override @useResult
$Res call({
 int completed, int noShow, int cancelledByClient, int cancelledByEstablishment, String? lastVisitAt
});




}
/// @nodoc
class __$ClientStatsDtoCopyWithImpl<$Res>
    implements _$ClientStatsDtoCopyWith<$Res> {
  __$ClientStatsDtoCopyWithImpl(this._self, this._then);

  final _ClientStatsDto _self;
  final $Res Function(_ClientStatsDto) _then;

/// Create a copy of ClientStatsDto
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? completed = null,Object? noShow = null,Object? cancelledByClient = null,Object? cancelledByEstablishment = null,Object? lastVisitAt = freezed,}) {
  return _then(_ClientStatsDto(
completed: null == completed ? _self.completed : completed // ignore: cast_nullable_to_non_nullable
as int,noShow: null == noShow ? _self.noShow : noShow // ignore: cast_nullable_to_non_nullable
as int,cancelledByClient: null == cancelledByClient ? _self.cancelledByClient : cancelledByClient // ignore: cast_nullable_to_non_nullable
as int,cancelledByEstablishment: null == cancelledByEstablishment ? _self.cancelledByEstablishment : cancelledByEstablishment // ignore: cast_nullable_to_non_nullable
as int,lastVisitAt: freezed == lastVisitAt ? _self.lastVisitAt : lastVisitAt // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}


}

/// @nodoc
mixin _$MergeDto {

 String? get state; String? get otherClientId; String? get otherName; String? get expiresAt; String? get nextRequestAt;
/// Create a copy of MergeDto
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$MergeDtoCopyWith<MergeDto> get copyWith => _$MergeDtoCopyWithImpl<MergeDto>(this as MergeDto, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as MergeDto;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is MergeDto&&(identical(other.state, _this.state) || other.state == _this.state)&&(identical(other.otherClientId, _this.otherClientId) || other.otherClientId == _this.otherClientId)&&(identical(other.otherName, _this.otherName) || other.otherName == _this.otherName)&&(identical(other.expiresAt, _this.expiresAt) || other.expiresAt == _this.expiresAt)&&(identical(other.nextRequestAt, _this.nextRequestAt) || other.nextRequestAt == _this.nextRequestAt));
}


@override
int get hashCode {
  final _this = this as MergeDto;
  return Object.hash(runtimeType,_this.state,_this.otherClientId,_this.otherName,_this.expiresAt,_this.nextRequestAt);
}

@override
String toString() {
  final _this = this as MergeDto;
  return 'MergeDto(state: ${_this.state}, otherClientId: ${_this.otherClientId}, otherName: ${_this.otherName}, expiresAt: ${_this.expiresAt}, nextRequestAt: ${_this.nextRequestAt})';
}


}

/// @nodoc
abstract mixin class $MergeDtoCopyWith<$Res>  {
  factory $MergeDtoCopyWith(MergeDto value, $Res Function(MergeDto) _then) = _$MergeDtoCopyWithImpl;
@useResult
$Res call({
 String? state, String? otherClientId, String? otherName, String? expiresAt, String? nextRequestAt
});




}
/// @nodoc
class _$MergeDtoCopyWithImpl<$Res>
    implements $MergeDtoCopyWith<$Res> {
  _$MergeDtoCopyWithImpl(this._self, this._then);

  final MergeDto _self;
  final $Res Function(MergeDto) _then;

/// Create a copy of MergeDto
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? state = freezed,Object? otherClientId = freezed,Object? otherName = freezed,Object? expiresAt = freezed,Object? nextRequestAt = freezed,}) {
  return _then(MergeDto(
state: freezed == state ? _self.state : state // ignore: cast_nullable_to_non_nullable
as String?,otherClientId: freezed == otherClientId ? _self.otherClientId : otherClientId // ignore: cast_nullable_to_non_nullable
as String?,otherName: freezed == otherName ? _self.otherName : otherName // ignore: cast_nullable_to_non_nullable
as String?,expiresAt: freezed == expiresAt ? _self.expiresAt : expiresAt // ignore: cast_nullable_to_non_nullable
as String?,nextRequestAt: freezed == nextRequestAt ? _self.nextRequestAt : nextRequestAt // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}

}


/// Adds pattern-matching-related methods to [MergeDto].
extension MergeDtoPatterns on MergeDto {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _MergeDto value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _MergeDto() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _MergeDto value)  $default,){
final _that = this;
switch (_that) {
case _MergeDto():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _MergeDto value)?  $default,){
final _that = this;
switch (_that) {
case _MergeDto() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String? state,  String? otherClientId,  String? otherName,  String? expiresAt,  String? nextRequestAt)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _MergeDto() when $default != null:
return $default(_that.state,_that.otherClientId,_that.otherName,_that.expiresAt,_that.nextRequestAt);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String? state,  String? otherClientId,  String? otherName,  String? expiresAt,  String? nextRequestAt)  $default,) {final _that = this;
switch (_that) {
case _MergeDto():
return $default(_that.state,_that.otherClientId,_that.otherName,_that.expiresAt,_that.nextRequestAt);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String? state,  String? otherClientId,  String? otherName,  String? expiresAt,  String? nextRequestAt)?  $default,) {final _that = this;
switch (_that) {
case _MergeDto() when $default != null:
return $default(_that.state,_that.otherClientId,_that.otherName,_that.expiresAt,_that.nextRequestAt);case _:
  return null;

}
}

}

/// @nodoc


class _MergeDto implements MergeDto {
  const _MergeDto({this.state, this.otherClientId, this.otherName, this.expiresAt, this.nextRequestAt});
  

@override final  String? state;
@override final  String? otherClientId;
@override final  String? otherName;
@override final  String? expiresAt;
@override final  String? nextRequestAt;

/// Create a copy of MergeDto
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$MergeDtoCopyWith<_MergeDto> get copyWith => __$MergeDtoCopyWithImpl<_MergeDto>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _MergeDto&&(identical(other.state, state) || other.state == state)&&(identical(other.otherClientId, otherClientId) || other.otherClientId == otherClientId)&&(identical(other.otherName, otherName) || other.otherName == otherName)&&(identical(other.expiresAt, expiresAt) || other.expiresAt == expiresAt)&&(identical(other.nextRequestAt, nextRequestAt) || other.nextRequestAt == nextRequestAt));
}


@override
int get hashCode {
    return Object.hash(runtimeType,state,otherClientId,otherName,expiresAt,nextRequestAt);
}

@override
String toString() {
    return 'MergeDto(state: $state, otherClientId: $otherClientId, otherName: $otherName, expiresAt: $expiresAt, nextRequestAt: $nextRequestAt)';
}


}

/// @nodoc
abstract mixin class _$MergeDtoCopyWith<$Res> implements $MergeDtoCopyWith<$Res> {
  factory _$MergeDtoCopyWith(_MergeDto value, $Res Function(_MergeDto) _then) = __$MergeDtoCopyWithImpl;
@override @useResult
$Res call({
 String? state, String? otherClientId, String? otherName, String? expiresAt, String? nextRequestAt
});




}
/// @nodoc
class __$MergeDtoCopyWithImpl<$Res>
    implements _$MergeDtoCopyWith<$Res> {
  __$MergeDtoCopyWithImpl(this._self, this._then);

  final _MergeDto _self;
  final $Res Function(_MergeDto) _then;

/// Create a copy of MergeDto
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? state = freezed,Object? otherClientId = freezed,Object? otherName = freezed,Object? expiresAt = freezed,Object? nextRequestAt = freezed,}) {
  return _then(_MergeDto(
state: freezed == state ? _self.state : state // ignore: cast_nullable_to_non_nullable
as String?,otherClientId: freezed == otherClientId ? _self.otherClientId : otherClientId // ignore: cast_nullable_to_non_nullable
as String?,otherName: freezed == otherName ? _self.otherName : otherName // ignore: cast_nullable_to_non_nullable
as String?,expiresAt: freezed == expiresAt ? _self.expiresAt : expiresAt // ignore: cast_nullable_to_non_nullable
as String?,nextRequestAt: freezed == nextRequestAt ? _self.nextRequestAt : nextRequestAt // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}


}

/// @nodoc
mixin _$ClientActionsDto {

 bool get canBook; bool get canEditContact; bool get canEditNote; bool get canRequestMerge; bool get canErase; int get upcomingCount;
/// Create a copy of ClientActionsDto
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$ClientActionsDtoCopyWith<ClientActionsDto> get copyWith => _$ClientActionsDtoCopyWithImpl<ClientActionsDto>(this as ClientActionsDto, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as ClientActionsDto;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is ClientActionsDto&&(identical(other.canBook, _this.canBook) || other.canBook == _this.canBook)&&(identical(other.canEditContact, _this.canEditContact) || other.canEditContact == _this.canEditContact)&&(identical(other.canEditNote, _this.canEditNote) || other.canEditNote == _this.canEditNote)&&(identical(other.canRequestMerge, _this.canRequestMerge) || other.canRequestMerge == _this.canRequestMerge)&&(identical(other.canErase, _this.canErase) || other.canErase == _this.canErase)&&(identical(other.upcomingCount, _this.upcomingCount) || other.upcomingCount == _this.upcomingCount));
}


@override
int get hashCode {
  final _this = this as ClientActionsDto;
  return Object.hash(runtimeType,_this.canBook,_this.canEditContact,_this.canEditNote,_this.canRequestMerge,_this.canErase,_this.upcomingCount);
}

@override
String toString() {
  final _this = this as ClientActionsDto;
  return 'ClientActionsDto(canBook: ${_this.canBook}, canEditContact: ${_this.canEditContact}, canEditNote: ${_this.canEditNote}, canRequestMerge: ${_this.canRequestMerge}, canErase: ${_this.canErase}, upcomingCount: ${_this.upcomingCount})';
}


}

/// @nodoc
abstract mixin class $ClientActionsDtoCopyWith<$Res>  {
  factory $ClientActionsDtoCopyWith(ClientActionsDto value, $Res Function(ClientActionsDto) _then) = _$ClientActionsDtoCopyWithImpl;
@useResult
$Res call({
 bool canBook, bool canEditContact, bool canEditNote, bool canRequestMerge, bool canErase, int upcomingCount
});




}
/// @nodoc
class _$ClientActionsDtoCopyWithImpl<$Res>
    implements $ClientActionsDtoCopyWith<$Res> {
  _$ClientActionsDtoCopyWithImpl(this._self, this._then);

  final ClientActionsDto _self;
  final $Res Function(ClientActionsDto) _then;

/// Create a copy of ClientActionsDto
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? canBook = null,Object? canEditContact = null,Object? canEditNote = null,Object? canRequestMerge = null,Object? canErase = null,Object? upcomingCount = null,}) {
  return _then(ClientActionsDto(
canBook: null == canBook ? _self.canBook : canBook // ignore: cast_nullable_to_non_nullable
as bool,canEditContact: null == canEditContact ? _self.canEditContact : canEditContact // ignore: cast_nullable_to_non_nullable
as bool,canEditNote: null == canEditNote ? _self.canEditNote : canEditNote // ignore: cast_nullable_to_non_nullable
as bool,canRequestMerge: null == canRequestMerge ? _self.canRequestMerge : canRequestMerge // ignore: cast_nullable_to_non_nullable
as bool,canErase: null == canErase ? _self.canErase : canErase // ignore: cast_nullable_to_non_nullable
as bool,upcomingCount: null == upcomingCount ? _self.upcomingCount : upcomingCount // ignore: cast_nullable_to_non_nullable
as int,
  ));
}

}


/// Adds pattern-matching-related methods to [ClientActionsDto].
extension ClientActionsDtoPatterns on ClientActionsDto {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _ClientActionsDto value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _ClientActionsDto() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _ClientActionsDto value)  $default,){
final _that = this;
switch (_that) {
case _ClientActionsDto():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _ClientActionsDto value)?  $default,){
final _that = this;
switch (_that) {
case _ClientActionsDto() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( bool canBook,  bool canEditContact,  bool canEditNote,  bool canRequestMerge,  bool canErase,  int upcomingCount)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _ClientActionsDto() when $default != null:
return $default(_that.canBook,_that.canEditContact,_that.canEditNote,_that.canRequestMerge,_that.canErase,_that.upcomingCount);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( bool canBook,  bool canEditContact,  bool canEditNote,  bool canRequestMerge,  bool canErase,  int upcomingCount)  $default,) {final _that = this;
switch (_that) {
case _ClientActionsDto():
return $default(_that.canBook,_that.canEditContact,_that.canEditNote,_that.canRequestMerge,_that.canErase,_that.upcomingCount);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( bool canBook,  bool canEditContact,  bool canEditNote,  bool canRequestMerge,  bool canErase,  int upcomingCount)?  $default,) {final _that = this;
switch (_that) {
case _ClientActionsDto() when $default != null:
return $default(_that.canBook,_that.canEditContact,_that.canEditNote,_that.canRequestMerge,_that.canErase,_that.upcomingCount);case _:
  return null;

}
}

}

/// @nodoc


class _ClientActionsDto implements ClientActionsDto {
  const _ClientActionsDto({this.canBook = false, this.canEditContact = false, this.canEditNote = false, this.canRequestMerge = false, this.canErase = false, this.upcomingCount = 0});
  

@override@JsonKey() final  bool canBook;
@override@JsonKey() final  bool canEditContact;
@override@JsonKey() final  bool canEditNote;
@override@JsonKey() final  bool canRequestMerge;
@override@JsonKey() final  bool canErase;
@override@JsonKey() final  int upcomingCount;

/// Create a copy of ClientActionsDto
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$ClientActionsDtoCopyWith<_ClientActionsDto> get copyWith => __$ClientActionsDtoCopyWithImpl<_ClientActionsDto>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _ClientActionsDto&&(identical(other.canBook, canBook) || other.canBook == canBook)&&(identical(other.canEditContact, canEditContact) || other.canEditContact == canEditContact)&&(identical(other.canEditNote, canEditNote) || other.canEditNote == canEditNote)&&(identical(other.canRequestMerge, canRequestMerge) || other.canRequestMerge == canRequestMerge)&&(identical(other.canErase, canErase) || other.canErase == canErase)&&(identical(other.upcomingCount, upcomingCount) || other.upcomingCount == upcomingCount));
}


@override
int get hashCode {
    return Object.hash(runtimeType,canBook,canEditContact,canEditNote,canRequestMerge,canErase,upcomingCount);
}

@override
String toString() {
    return 'ClientActionsDto(canBook: $canBook, canEditContact: $canEditContact, canEditNote: $canEditNote, canRequestMerge: $canRequestMerge, canErase: $canErase, upcomingCount: $upcomingCount)';
}


}

/// @nodoc
abstract mixin class _$ClientActionsDtoCopyWith<$Res> implements $ClientActionsDtoCopyWith<$Res> {
  factory _$ClientActionsDtoCopyWith(_ClientActionsDto value, $Res Function(_ClientActionsDto) _then) = __$ClientActionsDtoCopyWithImpl;
@override @useResult
$Res call({
 bool canBook, bool canEditContact, bool canEditNote, bool canRequestMerge, bool canErase, int upcomingCount
});




}
/// @nodoc
class __$ClientActionsDtoCopyWithImpl<$Res>
    implements _$ClientActionsDtoCopyWith<$Res> {
  __$ClientActionsDtoCopyWithImpl(this._self, this._then);

  final _ClientActionsDto _self;
  final $Res Function(_ClientActionsDto) _then;

/// Create a copy of ClientActionsDto
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? canBook = null,Object? canEditContact = null,Object? canEditNote = null,Object? canRequestMerge = null,Object? canErase = null,Object? upcomingCount = null,}) {
  return _then(_ClientActionsDto(
canBook: null == canBook ? _self.canBook : canBook // ignore: cast_nullable_to_non_nullable
as bool,canEditContact: null == canEditContact ? _self.canEditContact : canEditContact // ignore: cast_nullable_to_non_nullable
as bool,canEditNote: null == canEditNote ? _self.canEditNote : canEditNote // ignore: cast_nullable_to_non_nullable
as bool,canRequestMerge: null == canRequestMerge ? _self.canRequestMerge : canRequestMerge // ignore: cast_nullable_to_non_nullable
as bool,canErase: null == canErase ? _self.canErase : canErase // ignore: cast_nullable_to_non_nullable
as bool,upcomingCount: null == upcomingCount ? _self.upcomingCount : upcomingCount // ignore: cast_nullable_to_non_nullable
as int,
  ));
}


}

/// @nodoc
mixin _$ClientAppointmentDto {

 String? get appointmentId; String? get startsAt; String? get status; List<String> get services; List<String> get staffDisplayNames; String? get source; bool get fitIn;
/// Create a copy of ClientAppointmentDto
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$ClientAppointmentDtoCopyWith<ClientAppointmentDto> get copyWith => _$ClientAppointmentDtoCopyWithImpl<ClientAppointmentDto>(this as ClientAppointmentDto, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as ClientAppointmentDto;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is ClientAppointmentDto&&(identical(other.appointmentId, _this.appointmentId) || other.appointmentId == _this.appointmentId)&&(identical(other.startsAt, _this.startsAt) || other.startsAt == _this.startsAt)&&(identical(other.status, _this.status) || other.status == _this.status)&&const DeepCollectionEquality().equals(other.services, _this.services)&&const DeepCollectionEquality().equals(other.staffDisplayNames, _this.staffDisplayNames)&&(identical(other.source, _this.source) || other.source == _this.source)&&(identical(other.fitIn, _this.fitIn) || other.fitIn == _this.fitIn));
}


@override
int get hashCode {
  final _this = this as ClientAppointmentDto;
  return Object.hash(runtimeType,_this.appointmentId,_this.startsAt,_this.status,const DeepCollectionEquality().hash(_this.services),const DeepCollectionEquality().hash(_this.staffDisplayNames),_this.source,_this.fitIn);
}

@override
String toString() {
  final _this = this as ClientAppointmentDto;
  return 'ClientAppointmentDto(appointmentId: ${_this.appointmentId}, startsAt: ${_this.startsAt}, status: ${_this.status}, services: ${_this.services}, staffDisplayNames: ${_this.staffDisplayNames}, source: ${_this.source}, fitIn: ${_this.fitIn})';
}


}

/// @nodoc
abstract mixin class $ClientAppointmentDtoCopyWith<$Res>  {
  factory $ClientAppointmentDtoCopyWith(ClientAppointmentDto value, $Res Function(ClientAppointmentDto) _then) = _$ClientAppointmentDtoCopyWithImpl;
@useResult
$Res call({
 String? appointmentId, String? startsAt, String? status, List<String> services, List<String> staffDisplayNames, String? source, bool fitIn
});




}
/// @nodoc
class _$ClientAppointmentDtoCopyWithImpl<$Res>
    implements $ClientAppointmentDtoCopyWith<$Res> {
  _$ClientAppointmentDtoCopyWithImpl(this._self, this._then);

  final ClientAppointmentDto _self;
  final $Res Function(ClientAppointmentDto) _then;

/// Create a copy of ClientAppointmentDto
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? appointmentId = freezed,Object? startsAt = freezed,Object? status = freezed,Object? services = null,Object? staffDisplayNames = null,Object? source = freezed,Object? fitIn = null,}) {
  return _then(ClientAppointmentDto(
appointmentId: freezed == appointmentId ? _self.appointmentId : appointmentId // ignore: cast_nullable_to_non_nullable
as String?,startsAt: freezed == startsAt ? _self.startsAt : startsAt // ignore: cast_nullable_to_non_nullable
as String?,status: freezed == status ? _self.status : status // ignore: cast_nullable_to_non_nullable
as String?,services: null == services ? _self.services : services // ignore: cast_nullable_to_non_nullable
as List<String>,staffDisplayNames: null == staffDisplayNames ? _self.staffDisplayNames : staffDisplayNames // ignore: cast_nullable_to_non_nullable
as List<String>,source: freezed == source ? _self.source : source // ignore: cast_nullable_to_non_nullable
as String?,fitIn: null == fitIn ? _self.fitIn : fitIn // ignore: cast_nullable_to_non_nullable
as bool,
  ));
}

}


/// Adds pattern-matching-related methods to [ClientAppointmentDto].
extension ClientAppointmentDtoPatterns on ClientAppointmentDto {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _ClientAppointmentDto value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _ClientAppointmentDto() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _ClientAppointmentDto value)  $default,){
final _that = this;
switch (_that) {
case _ClientAppointmentDto():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _ClientAppointmentDto value)?  $default,){
final _that = this;
switch (_that) {
case _ClientAppointmentDto() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String? appointmentId,  String? startsAt,  String? status,  List<String> services,  List<String> staffDisplayNames,  String? source,  bool fitIn)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _ClientAppointmentDto() when $default != null:
return $default(_that.appointmentId,_that.startsAt,_that.status,_that.services,_that.staffDisplayNames,_that.source,_that.fitIn);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String? appointmentId,  String? startsAt,  String? status,  List<String> services,  List<String> staffDisplayNames,  String? source,  bool fitIn)  $default,) {final _that = this;
switch (_that) {
case _ClientAppointmentDto():
return $default(_that.appointmentId,_that.startsAt,_that.status,_that.services,_that.staffDisplayNames,_that.source,_that.fitIn);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String? appointmentId,  String? startsAt,  String? status,  List<String> services,  List<String> staffDisplayNames,  String? source,  bool fitIn)?  $default,) {final _that = this;
switch (_that) {
case _ClientAppointmentDto() when $default != null:
return $default(_that.appointmentId,_that.startsAt,_that.status,_that.services,_that.staffDisplayNames,_that.source,_that.fitIn);case _:
  return null;

}
}

}

/// @nodoc


class _ClientAppointmentDto implements ClientAppointmentDto {
  const _ClientAppointmentDto({this.appointmentId, this.startsAt, this.status,  List<String> services = const [],  List<String> staffDisplayNames = const [], this.source, this.fitIn = false}): _services = services,_staffDisplayNames = staffDisplayNames;
  

@override final  String? appointmentId;
@override final  String? startsAt;
@override final  String? status;
 final  List<String> _services;
@override@JsonKey() List<String> get services {
  if (_services is EqualUnmodifiableListView) return _services;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_services);
}

 final  List<String> _staffDisplayNames;
@override@JsonKey() List<String> get staffDisplayNames {
  if (_staffDisplayNames is EqualUnmodifiableListView) return _staffDisplayNames;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_staffDisplayNames);
}

@override final  String? source;
@override@JsonKey() final  bool fitIn;

/// Create a copy of ClientAppointmentDto
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$ClientAppointmentDtoCopyWith<_ClientAppointmentDto> get copyWith => __$ClientAppointmentDtoCopyWithImpl<_ClientAppointmentDto>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _ClientAppointmentDto&&(identical(other.appointmentId, appointmentId) || other.appointmentId == appointmentId)&&(identical(other.startsAt, startsAt) || other.startsAt == startsAt)&&(identical(other.status, status) || other.status == status)&&const DeepCollectionEquality().equals(other.services, _services)&&const DeepCollectionEquality().equals(other.staffDisplayNames, _staffDisplayNames)&&(identical(other.source, source) || other.source == source)&&(identical(other.fitIn, fitIn) || other.fitIn == fitIn));
}


@override
int get hashCode {
    return Object.hash(runtimeType,appointmentId,startsAt,status,const DeepCollectionEquality().hash(_services),const DeepCollectionEquality().hash(_staffDisplayNames),source,fitIn);
}

@override
String toString() {
    return 'ClientAppointmentDto(appointmentId: $appointmentId, startsAt: $startsAt, status: $status, services: $services, staffDisplayNames: $staffDisplayNames, source: $source, fitIn: $fitIn)';
}


}

/// @nodoc
abstract mixin class _$ClientAppointmentDtoCopyWith<$Res> implements $ClientAppointmentDtoCopyWith<$Res> {
  factory _$ClientAppointmentDtoCopyWith(_ClientAppointmentDto value, $Res Function(_ClientAppointmentDto) _then) = __$ClientAppointmentDtoCopyWithImpl;
@override @useResult
$Res call({
 String? appointmentId, String? startsAt, String? status, List<String> services, List<String> staffDisplayNames, String? source, bool fitIn
});




}
/// @nodoc
class __$ClientAppointmentDtoCopyWithImpl<$Res>
    implements _$ClientAppointmentDtoCopyWith<$Res> {
  __$ClientAppointmentDtoCopyWithImpl(this._self, this._then);

  final _ClientAppointmentDto _self;
  final $Res Function(_ClientAppointmentDto) _then;

/// Create a copy of ClientAppointmentDto
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? appointmentId = freezed,Object? startsAt = freezed,Object? status = freezed,Object? services = null,Object? staffDisplayNames = null,Object? source = freezed,Object? fitIn = null,}) {
  return _then(_ClientAppointmentDto(
appointmentId: freezed == appointmentId ? _self.appointmentId : appointmentId // ignore: cast_nullable_to_non_nullable
as String?,startsAt: freezed == startsAt ? _self.startsAt : startsAt // ignore: cast_nullable_to_non_nullable
as String?,status: freezed == status ? _self.status : status // ignore: cast_nullable_to_non_nullable
as String?,services: null == services ? _self._services : services // ignore: cast_nullable_to_non_nullable
as List<String>,staffDisplayNames: null == staffDisplayNames ? _self._staffDisplayNames : staffDisplayNames // ignore: cast_nullable_to_non_nullable
as List<String>,source: freezed == source ? _self.source : source // ignore: cast_nullable_to_non_nullable
as String?,fitIn: null == fitIn ? _self.fitIn : fitIn // ignore: cast_nullable_to_non_nullable
as bool,
  ));
}


}

/// @nodoc
mixin _$ClientRecordDto {

 String? get mergedIntoClientId; ClientDto? get client; ClientStatsDto? get stats; ClientNoteDto? get note; List<ClientAppointmentDto> get appointments; String? get nextBefore; MergeDto? get merge; ClientActionsDto? get actions;
/// Create a copy of ClientRecordDto
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$ClientRecordDtoCopyWith<ClientRecordDto> get copyWith => _$ClientRecordDtoCopyWithImpl<ClientRecordDto>(this as ClientRecordDto, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as ClientRecordDto;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is ClientRecordDto&&(identical(other.mergedIntoClientId, _this.mergedIntoClientId) || other.mergedIntoClientId == _this.mergedIntoClientId)&&(identical(other.client, _this.client) || other.client == _this.client)&&(identical(other.stats, _this.stats) || other.stats == _this.stats)&&(identical(other.note, _this.note) || other.note == _this.note)&&const DeepCollectionEquality().equals(other.appointments, _this.appointments)&&(identical(other.nextBefore, _this.nextBefore) || other.nextBefore == _this.nextBefore)&&(identical(other.merge, _this.merge) || other.merge == _this.merge)&&(identical(other.actions, _this.actions) || other.actions == _this.actions));
}


@override
int get hashCode {
  final _this = this as ClientRecordDto;
  return Object.hash(runtimeType,_this.mergedIntoClientId,_this.client,_this.stats,_this.note,const DeepCollectionEquality().hash(_this.appointments),_this.nextBefore,_this.merge,_this.actions);
}

@override
String toString() {
  final _this = this as ClientRecordDto;
  return 'ClientRecordDto(mergedIntoClientId: ${_this.mergedIntoClientId}, client: ${_this.client}, stats: ${_this.stats}, note: ${_this.note}, appointments: ${_this.appointments}, nextBefore: ${_this.nextBefore}, merge: ${_this.merge}, actions: ${_this.actions})';
}


}

/// @nodoc
abstract mixin class $ClientRecordDtoCopyWith<$Res>  {
  factory $ClientRecordDtoCopyWith(ClientRecordDto value, $Res Function(ClientRecordDto) _then) = _$ClientRecordDtoCopyWithImpl;
@useResult
$Res call({
 String? mergedIntoClientId, ClientDto? client, ClientStatsDto? stats, ClientNoteDto? note, List<ClientAppointmentDto> appointments, String? nextBefore, MergeDto? merge, ClientActionsDto? actions
});


$ClientDtoCopyWith<$Res>? get client;$ClientStatsDtoCopyWith<$Res>? get stats;$ClientNoteDtoCopyWith<$Res>? get note;$MergeDtoCopyWith<$Res>? get merge;$ClientActionsDtoCopyWith<$Res>? get actions;

}
/// @nodoc
class _$ClientRecordDtoCopyWithImpl<$Res>
    implements $ClientRecordDtoCopyWith<$Res> {
  _$ClientRecordDtoCopyWithImpl(this._self, this._then);

  final ClientRecordDto _self;
  final $Res Function(ClientRecordDto) _then;

/// Create a copy of ClientRecordDto
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? mergedIntoClientId = freezed,Object? client = freezed,Object? stats = freezed,Object? note = freezed,Object? appointments = null,Object? nextBefore = freezed,Object? merge = freezed,Object? actions = freezed,}) {
  return _then(ClientRecordDto(
mergedIntoClientId: freezed == mergedIntoClientId ? _self.mergedIntoClientId : mergedIntoClientId // ignore: cast_nullable_to_non_nullable
as String?,client: freezed == client ? _self.client : client // ignore: cast_nullable_to_non_nullable
as ClientDto?,stats: freezed == stats ? _self.stats : stats // ignore: cast_nullable_to_non_nullable
as ClientStatsDto?,note: freezed == note ? _self.note : note // ignore: cast_nullable_to_non_nullable
as ClientNoteDto?,appointments: null == appointments ? _self.appointments : appointments // ignore: cast_nullable_to_non_nullable
as List<ClientAppointmentDto>,nextBefore: freezed == nextBefore ? _self.nextBefore : nextBefore // ignore: cast_nullable_to_non_nullable
as String?,merge: freezed == merge ? _self.merge : merge // ignore: cast_nullable_to_non_nullable
as MergeDto?,actions: freezed == actions ? _self.actions : actions // ignore: cast_nullable_to_non_nullable
as ClientActionsDto?,
  ));
}
/// Create a copy of ClientRecordDto
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$ClientDtoCopyWith<$Res>? get client {
    if (_self.client == null) {
    return null;
  }

  return $ClientDtoCopyWith<$Res>(_self.client!, (value) {
    return _then(_self.copyWith(client: value));
  });
}/// Create a copy of ClientRecordDto
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$ClientStatsDtoCopyWith<$Res>? get stats {
    if (_self.stats == null) {
    return null;
  }

  return $ClientStatsDtoCopyWith<$Res>(_self.stats!, (value) {
    return _then(_self.copyWith(stats: value));
  });
}/// Create a copy of ClientRecordDto
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$ClientNoteDtoCopyWith<$Res>? get note {
    if (_self.note == null) {
    return null;
  }

  return $ClientNoteDtoCopyWith<$Res>(_self.note!, (value) {
    return _then(_self.copyWith(note: value));
  });
}/// Create a copy of ClientRecordDto
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$MergeDtoCopyWith<$Res>? get merge {
    if (_self.merge == null) {
    return null;
  }

  return $MergeDtoCopyWith<$Res>(_self.merge!, (value) {
    return _then(_self.copyWith(merge: value));
  });
}/// Create a copy of ClientRecordDto
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$ClientActionsDtoCopyWith<$Res>? get actions {
    if (_self.actions == null) {
    return null;
  }

  return $ClientActionsDtoCopyWith<$Res>(_self.actions!, (value) {
    return _then(_self.copyWith(actions: value));
  });
}
}


/// Adds pattern-matching-related methods to [ClientRecordDto].
extension ClientRecordDtoPatterns on ClientRecordDto {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _ClientRecordDto value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _ClientRecordDto() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _ClientRecordDto value)  $default,){
final _that = this;
switch (_that) {
case _ClientRecordDto():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _ClientRecordDto value)?  $default,){
final _that = this;
switch (_that) {
case _ClientRecordDto() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String? mergedIntoClientId,  ClientDto? client,  ClientStatsDto? stats,  ClientNoteDto? note,  List<ClientAppointmentDto> appointments,  String? nextBefore,  MergeDto? merge,  ClientActionsDto? actions)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _ClientRecordDto() when $default != null:
return $default(_that.mergedIntoClientId,_that.client,_that.stats,_that.note,_that.appointments,_that.nextBefore,_that.merge,_that.actions);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String? mergedIntoClientId,  ClientDto? client,  ClientStatsDto? stats,  ClientNoteDto? note,  List<ClientAppointmentDto> appointments,  String? nextBefore,  MergeDto? merge,  ClientActionsDto? actions)  $default,) {final _that = this;
switch (_that) {
case _ClientRecordDto():
return $default(_that.mergedIntoClientId,_that.client,_that.stats,_that.note,_that.appointments,_that.nextBefore,_that.merge,_that.actions);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String? mergedIntoClientId,  ClientDto? client,  ClientStatsDto? stats,  ClientNoteDto? note,  List<ClientAppointmentDto> appointments,  String? nextBefore,  MergeDto? merge,  ClientActionsDto? actions)?  $default,) {final _that = this;
switch (_that) {
case _ClientRecordDto() when $default != null:
return $default(_that.mergedIntoClientId,_that.client,_that.stats,_that.note,_that.appointments,_that.nextBefore,_that.merge,_that.actions);case _:
  return null;

}
}

}

/// @nodoc


class _ClientRecordDto implements ClientRecordDto {
  const _ClientRecordDto({this.mergedIntoClientId, this.client, this.stats, this.note,  List<ClientAppointmentDto> appointments = const [], this.nextBefore, this.merge, this.actions}): _appointments = appointments;
  

@override final  String? mergedIntoClientId;
@override final  ClientDto? client;
@override final  ClientStatsDto? stats;
@override final  ClientNoteDto? note;
 final  List<ClientAppointmentDto> _appointments;
@override@JsonKey() List<ClientAppointmentDto> get appointments {
  if (_appointments is EqualUnmodifiableListView) return _appointments;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_appointments);
}

@override final  String? nextBefore;
@override final  MergeDto? merge;
@override final  ClientActionsDto? actions;

/// Create a copy of ClientRecordDto
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$ClientRecordDtoCopyWith<_ClientRecordDto> get copyWith => __$ClientRecordDtoCopyWithImpl<_ClientRecordDto>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _ClientRecordDto&&(identical(other.mergedIntoClientId, mergedIntoClientId) || other.mergedIntoClientId == mergedIntoClientId)&&(identical(other.client, client) || other.client == client)&&(identical(other.stats, stats) || other.stats == stats)&&(identical(other.note, note) || other.note == note)&&const DeepCollectionEquality().equals(other.appointments, _appointments)&&(identical(other.nextBefore, nextBefore) || other.nextBefore == nextBefore)&&(identical(other.merge, merge) || other.merge == merge)&&(identical(other.actions, actions) || other.actions == actions));
}


@override
int get hashCode {
    return Object.hash(runtimeType,mergedIntoClientId,client,stats,note,const DeepCollectionEquality().hash(_appointments),nextBefore,merge,actions);
}

@override
String toString() {
    return 'ClientRecordDto(mergedIntoClientId: $mergedIntoClientId, client: $client, stats: $stats, note: $note, appointments: $appointments, nextBefore: $nextBefore, merge: $merge, actions: $actions)';
}


}

/// @nodoc
abstract mixin class _$ClientRecordDtoCopyWith<$Res> implements $ClientRecordDtoCopyWith<$Res> {
  factory _$ClientRecordDtoCopyWith(_ClientRecordDto value, $Res Function(_ClientRecordDto) _then) = __$ClientRecordDtoCopyWithImpl;
@override @useResult
$Res call({
 String? mergedIntoClientId, ClientDto? client, ClientStatsDto? stats, ClientNoteDto? note, List<ClientAppointmentDto> appointments, String? nextBefore, MergeDto? merge, ClientActionsDto? actions
});


@override $ClientDtoCopyWith<$Res>? get client;@override $ClientStatsDtoCopyWith<$Res>? get stats;@override $ClientNoteDtoCopyWith<$Res>? get note;@override $MergeDtoCopyWith<$Res>? get merge;@override $ClientActionsDtoCopyWith<$Res>? get actions;

}
/// @nodoc
class __$ClientRecordDtoCopyWithImpl<$Res>
    implements _$ClientRecordDtoCopyWith<$Res> {
  __$ClientRecordDtoCopyWithImpl(this._self, this._then);

  final _ClientRecordDto _self;
  final $Res Function(_ClientRecordDto) _then;

/// Create a copy of ClientRecordDto
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? mergedIntoClientId = freezed,Object? client = freezed,Object? stats = freezed,Object? note = freezed,Object? appointments = null,Object? nextBefore = freezed,Object? merge = freezed,Object? actions = freezed,}) {
  return _then(_ClientRecordDto(
mergedIntoClientId: freezed == mergedIntoClientId ? _self.mergedIntoClientId : mergedIntoClientId // ignore: cast_nullable_to_non_nullable
as String?,client: freezed == client ? _self.client : client // ignore: cast_nullable_to_non_nullable
as ClientDto?,stats: freezed == stats ? _self.stats : stats // ignore: cast_nullable_to_non_nullable
as ClientStatsDto?,note: freezed == note ? _self.note : note // ignore: cast_nullable_to_non_nullable
as ClientNoteDto?,appointments: null == appointments ? _self._appointments : appointments // ignore: cast_nullable_to_non_nullable
as List<ClientAppointmentDto>,nextBefore: freezed == nextBefore ? _self.nextBefore : nextBefore // ignore: cast_nullable_to_non_nullable
as String?,merge: freezed == merge ? _self.merge : merge // ignore: cast_nullable_to_non_nullable
as MergeDto?,actions: freezed == actions ? _self.actions : actions // ignore: cast_nullable_to_non_nullable
as ClientActionsDto?,
  ));
}

/// Create a copy of ClientRecordDto
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$ClientDtoCopyWith<$Res>? get client {
    if (_self.client == null) {
    return null;
  }

  return $ClientDtoCopyWith<$Res>(_self.client!, (value) {
    return _then(_self.copyWith(client: value));
  });
}/// Create a copy of ClientRecordDto
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$ClientStatsDtoCopyWith<$Res>? get stats {
    if (_self.stats == null) {
    return null;
  }

  return $ClientStatsDtoCopyWith<$Res>(_self.stats!, (value) {
    return _then(_self.copyWith(stats: value));
  });
}/// Create a copy of ClientRecordDto
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$ClientNoteDtoCopyWith<$Res>? get note {
    if (_self.note == null) {
    return null;
  }

  return $ClientNoteDtoCopyWith<$Res>(_self.note!, (value) {
    return _then(_self.copyWith(note: value));
  });
}/// Create a copy of ClientRecordDto
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$MergeDtoCopyWith<$Res>? get merge {
    if (_self.merge == null) {
    return null;
  }

  return $MergeDtoCopyWith<$Res>(_self.merge!, (value) {
    return _then(_self.copyWith(merge: value));
  });
}/// Create a copy of ClientRecordDto
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$ClientActionsDtoCopyWith<$Res>? get actions {
    if (_self.actions == null) {
    return null;
  }

  return $ClientActionsDtoCopyWith<$Res>(_self.actions!, (value) {
    return _then(_self.copyWith(actions: value));
  });
}
}

// dart format on
