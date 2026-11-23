// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'service.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$ServiceOption {

 String get id; String get name; int get durationMinutes; Money get price;
/// Create a copy of ServiceOption
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$ServiceOptionCopyWith<ServiceOption> get copyWith => _$ServiceOptionCopyWithImpl<ServiceOption>(this as ServiceOption, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as ServiceOption;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is ServiceOption&&(identical(other.id, _this.id) || other.id == _this.id)&&(identical(other.name, _this.name) || other.name == _this.name)&&(identical(other.durationMinutes, _this.durationMinutes) || other.durationMinutes == _this.durationMinutes)&&(identical(other.price, _this.price) || other.price == _this.price));
}


@override
int get hashCode {
  final _this = this as ServiceOption;
  return Object.hash(runtimeType,_this.id,_this.name,_this.durationMinutes,_this.price);
}

@override
String toString() {
  final _this = this as ServiceOption;
  return 'ServiceOption(id: ${_this.id}, name: ${_this.name}, durationMinutes: ${_this.durationMinutes}, price: ${_this.price})';
}


}

/// @nodoc
abstract mixin class $ServiceOptionCopyWith<$Res>  {
  factory $ServiceOptionCopyWith(ServiceOption value, $Res Function(ServiceOption) _then) = _$ServiceOptionCopyWithImpl;
@useResult
$Res call({
 String id, String name, int durationMinutes, Money price
});




}
/// @nodoc
class _$ServiceOptionCopyWithImpl<$Res>
    implements $ServiceOptionCopyWith<$Res> {
  _$ServiceOptionCopyWithImpl(this._self, this._then);

  final ServiceOption _self;
  final $Res Function(ServiceOption) _then;

/// Create a copy of ServiceOption
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? name = null,Object? durationMinutes = null,Object? price = null,}) {
  return _then(ServiceOption(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,name: null == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String,durationMinutes: null == durationMinutes ? _self.durationMinutes : durationMinutes // ignore: cast_nullable_to_non_nullable
as int,price: null == price ? _self.price : price // ignore: cast_nullable_to_non_nullable
as Money,
  ));
}

}


/// Adds pattern-matching-related methods to [ServiceOption].
extension ServiceOptionPatterns on ServiceOption {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _ServiceOption value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _ServiceOption() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _ServiceOption value)  $default,){
final _that = this;
switch (_that) {
case _ServiceOption():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _ServiceOption value)?  $default,){
final _that = this;
switch (_that) {
case _ServiceOption() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String id,  String name,  int durationMinutes,  Money price)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _ServiceOption() when $default != null:
return $default(_that.id,_that.name,_that.durationMinutes,_that.price);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String id,  String name,  int durationMinutes,  Money price)  $default,) {final _that = this;
switch (_that) {
case _ServiceOption():
return $default(_that.id,_that.name,_that.durationMinutes,_that.price);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String id,  String name,  int durationMinutes,  Money price)?  $default,) {final _that = this;
switch (_that) {
case _ServiceOption() when $default != null:
return $default(_that.id,_that.name,_that.durationMinutes,_that.price);case _:
  return null;

}
}

}

/// @nodoc


class _ServiceOption implements ServiceOption {
  const _ServiceOption({required this.id, required this.name, required this.durationMinutes, required this.price});
  

@override final  String id;
@override final  String name;
@override final  int durationMinutes;
@override final  Money price;

/// Create a copy of ServiceOption
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$ServiceOptionCopyWith<_ServiceOption> get copyWith => __$ServiceOptionCopyWithImpl<_ServiceOption>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _ServiceOption&&(identical(other.id, id) || other.id == id)&&(identical(other.name, name) || other.name == name)&&(identical(other.durationMinutes, durationMinutes) || other.durationMinutes == durationMinutes)&&(identical(other.price, price) || other.price == price));
}


@override
int get hashCode {
    return Object.hash(runtimeType,id,name,durationMinutes,price);
}

@override
String toString() {
    return 'ServiceOption(id: $id, name: $name, durationMinutes: $durationMinutes, price: $price)';
}


}

/// @nodoc
abstract mixin class _$ServiceOptionCopyWith<$Res> implements $ServiceOptionCopyWith<$Res> {
  factory _$ServiceOptionCopyWith(_ServiceOption value, $Res Function(_ServiceOption) _then) = __$ServiceOptionCopyWithImpl;
@override @useResult
$Res call({
 String id, String name, int durationMinutes, Money price
});




}
/// @nodoc
class __$ServiceOptionCopyWithImpl<$Res>
    implements _$ServiceOptionCopyWith<$Res> {
  __$ServiceOptionCopyWithImpl(this._self, this._then);

  final _ServiceOption _self;
  final $Res Function(_ServiceOption) _then;

/// Create a copy of ServiceOption
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? name = null,Object? durationMinutes = null,Object? price = null,}) {
  return _then(_ServiceOption(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,name: null == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String,durationMinutes: null == durationMinutes ? _self.durationMinutes : durationMinutes // ignore: cast_nullable_to_non_nullable
as int,price: null == price ? _self.price : price // ignore: cast_nullable_to_non_nullable
as Money,
  ));
}


}

/// @nodoc
mixin _$ServiceAddOn {

 String get id; String get name;/// The time it adds.
 int get durationMinutes;/// What it adds to the price.
 Money get price;
/// Create a copy of ServiceAddOn
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$ServiceAddOnCopyWith<ServiceAddOn> get copyWith => _$ServiceAddOnCopyWithImpl<ServiceAddOn>(this as ServiceAddOn, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as ServiceAddOn;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is ServiceAddOn&&(identical(other.id, _this.id) || other.id == _this.id)&&(identical(other.name, _this.name) || other.name == _this.name)&&(identical(other.durationMinutes, _this.durationMinutes) || other.durationMinutes == _this.durationMinutes)&&(identical(other.price, _this.price) || other.price == _this.price));
}


@override
int get hashCode {
  final _this = this as ServiceAddOn;
  return Object.hash(runtimeType,_this.id,_this.name,_this.durationMinutes,_this.price);
}

@override
String toString() {
  final _this = this as ServiceAddOn;
  return 'ServiceAddOn(id: ${_this.id}, name: ${_this.name}, durationMinutes: ${_this.durationMinutes}, price: ${_this.price})';
}


}

/// @nodoc
abstract mixin class $ServiceAddOnCopyWith<$Res>  {
  factory $ServiceAddOnCopyWith(ServiceAddOn value, $Res Function(ServiceAddOn) _then) = _$ServiceAddOnCopyWithImpl;
@useResult
$Res call({
 String id, String name, int durationMinutes, Money price
});




}
/// @nodoc
class _$ServiceAddOnCopyWithImpl<$Res>
    implements $ServiceAddOnCopyWith<$Res> {
  _$ServiceAddOnCopyWithImpl(this._self, this._then);

  final ServiceAddOn _self;
  final $Res Function(ServiceAddOn) _then;

/// Create a copy of ServiceAddOn
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? name = null,Object? durationMinutes = null,Object? price = null,}) {
  return _then(ServiceAddOn(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,name: null == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String,durationMinutes: null == durationMinutes ? _self.durationMinutes : durationMinutes // ignore: cast_nullable_to_non_nullable
as int,price: null == price ? _self.price : price // ignore: cast_nullable_to_non_nullable
as Money,
  ));
}

}


/// Adds pattern-matching-related methods to [ServiceAddOn].
extension ServiceAddOnPatterns on ServiceAddOn {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _ServiceAddOn value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _ServiceAddOn() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _ServiceAddOn value)  $default,){
final _that = this;
switch (_that) {
case _ServiceAddOn():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _ServiceAddOn value)?  $default,){
final _that = this;
switch (_that) {
case _ServiceAddOn() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String id,  String name,  int durationMinutes,  Money price)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _ServiceAddOn() when $default != null:
return $default(_that.id,_that.name,_that.durationMinutes,_that.price);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String id,  String name,  int durationMinutes,  Money price)  $default,) {final _that = this;
switch (_that) {
case _ServiceAddOn():
return $default(_that.id,_that.name,_that.durationMinutes,_that.price);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String id,  String name,  int durationMinutes,  Money price)?  $default,) {final _that = this;
switch (_that) {
case _ServiceAddOn() when $default != null:
return $default(_that.id,_that.name,_that.durationMinutes,_that.price);case _:
  return null;

}
}

}

/// @nodoc


class _ServiceAddOn implements ServiceAddOn {
  const _ServiceAddOn({required this.id, required this.name, required this.durationMinutes, required this.price});
  

@override final  String id;
@override final  String name;
/// The time it adds.
@override final  int durationMinutes;
/// What it adds to the price.
@override final  Money price;

/// Create a copy of ServiceAddOn
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$ServiceAddOnCopyWith<_ServiceAddOn> get copyWith => __$ServiceAddOnCopyWithImpl<_ServiceAddOn>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _ServiceAddOn&&(identical(other.id, id) || other.id == id)&&(identical(other.name, name) || other.name == name)&&(identical(other.durationMinutes, durationMinutes) || other.durationMinutes == durationMinutes)&&(identical(other.price, price) || other.price == price));
}


@override
int get hashCode {
    return Object.hash(runtimeType,id,name,durationMinutes,price);
}

@override
String toString() {
    return 'ServiceAddOn(id: $id, name: $name, durationMinutes: $durationMinutes, price: $price)';
}


}

/// @nodoc
abstract mixin class _$ServiceAddOnCopyWith<$Res> implements $ServiceAddOnCopyWith<$Res> {
  factory _$ServiceAddOnCopyWith(_ServiceAddOn value, $Res Function(_ServiceAddOn) _then) = __$ServiceAddOnCopyWithImpl;
@override @useResult
$Res call({
 String id, String name, int durationMinutes, Money price
});




}
/// @nodoc
class __$ServiceAddOnCopyWithImpl<$Res>
    implements _$ServiceAddOnCopyWith<$Res> {
  __$ServiceAddOnCopyWithImpl(this._self, this._then);

  final _ServiceAddOn _self;
  final $Res Function(_ServiceAddOn) _then;

/// Create a copy of ServiceAddOn
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? name = null,Object? durationMinutes = null,Object? price = null,}) {
  return _then(_ServiceAddOn(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,name: null == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String,durationMinutes: null == durationMinutes ? _self.durationMinutes : durationMinutes // ignore: cast_nullable_to_non_nullable
as int,price: null == price ? _self.price : price // ignore: cast_nullable_to_non_nullable
as Money,
  ));
}


}

/// @nodoc
mixin _$Service {

 String get id; String get placeId;/// The type of service it belongs to: "Cabelo".
 String get category; String get name; String get description; PriceMode get priceMode;/// The price, or the lowest one when [priceMode] is [PriceMode.from].
 Money get price; int get durationMinutes;/// Its small photo: an asset path or a URL.
 String get imageRef;/// The large photo of its own screen; the small one when null.
 String? get coverRef;/// What the large photo shows, for screen readers.
 String? get coverDescription;/// The question the options answer: "Escolha o comprimento".
 String? get optionsTitle; List<ServiceOption> get options; List<ServiceAddOn> get addOns;/// What to do before coming: "venha com o cabelo lavado e sem creme."
 String? get preparation;/// The salon confirms the booking by hand instead of at once.
 bool get requiresApproval;
/// Create a copy of Service
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$ServiceCopyWith<Service> get copyWith => _$ServiceCopyWithImpl<Service>(this as Service, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as Service;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is Service&&(identical(other.id, _this.id) || other.id == _this.id)&&(identical(other.placeId, _this.placeId) || other.placeId == _this.placeId)&&(identical(other.category, _this.category) || other.category == _this.category)&&(identical(other.name, _this.name) || other.name == _this.name)&&(identical(other.description, _this.description) || other.description == _this.description)&&(identical(other.priceMode, _this.priceMode) || other.priceMode == _this.priceMode)&&(identical(other.price, _this.price) || other.price == _this.price)&&(identical(other.durationMinutes, _this.durationMinutes) || other.durationMinutes == _this.durationMinutes)&&(identical(other.imageRef, _this.imageRef) || other.imageRef == _this.imageRef)&&(identical(other.coverRef, _this.coverRef) || other.coverRef == _this.coverRef)&&(identical(other.coverDescription, _this.coverDescription) || other.coverDescription == _this.coverDescription)&&(identical(other.optionsTitle, _this.optionsTitle) || other.optionsTitle == _this.optionsTitle)&&const DeepCollectionEquality().equals(other.options, _this.options)&&const DeepCollectionEquality().equals(other.addOns, _this.addOns)&&(identical(other.preparation, _this.preparation) || other.preparation == _this.preparation)&&(identical(other.requiresApproval, _this.requiresApproval) || other.requiresApproval == _this.requiresApproval));
}


@override
int get hashCode {
  final _this = this as Service;
  return Object.hash(runtimeType,_this.id,_this.placeId,_this.category,_this.name,_this.description,_this.priceMode,_this.price,_this.durationMinutes,_this.imageRef,_this.coverRef,_this.coverDescription,_this.optionsTitle,const DeepCollectionEquality().hash(_this.options),const DeepCollectionEquality().hash(_this.addOns),_this.preparation,_this.requiresApproval);
}

@override
String toString() {
  final _this = this as Service;
  return 'Service(id: ${_this.id}, placeId: ${_this.placeId}, category: ${_this.category}, name: ${_this.name}, description: ${_this.description}, priceMode: ${_this.priceMode}, price: ${_this.price}, durationMinutes: ${_this.durationMinutes}, imageRef: ${_this.imageRef}, coverRef: ${_this.coverRef}, coverDescription: ${_this.coverDescription}, optionsTitle: ${_this.optionsTitle}, options: ${_this.options}, addOns: ${_this.addOns}, preparation: ${_this.preparation}, requiresApproval: ${_this.requiresApproval})';
}


}

/// @nodoc
abstract mixin class $ServiceCopyWith<$Res>  {
  factory $ServiceCopyWith(Service value, $Res Function(Service) _then) = _$ServiceCopyWithImpl;
@useResult
$Res call({
 String id, String placeId, String category, String name, String description, PriceMode priceMode, Money price, int durationMinutes, String imageRef, String? coverRef, String? coverDescription, String? optionsTitle, List<ServiceOption> options, List<ServiceAddOn> addOns, String? preparation, bool requiresApproval
});




}
/// @nodoc
class _$ServiceCopyWithImpl<$Res>
    implements $ServiceCopyWith<$Res> {
  _$ServiceCopyWithImpl(this._self, this._then);

  final Service _self;
  final $Res Function(Service) _then;

/// Create a copy of Service
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? placeId = null,Object? category = null,Object? name = null,Object? description = null,Object? priceMode = null,Object? price = null,Object? durationMinutes = null,Object? imageRef = null,Object? coverRef = freezed,Object? coverDescription = freezed,Object? optionsTitle = freezed,Object? options = null,Object? addOns = null,Object? preparation = freezed,Object? requiresApproval = null,}) {
  return _then(Service(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,placeId: null == placeId ? _self.placeId : placeId // ignore: cast_nullable_to_non_nullable
as String,category: null == category ? _self.category : category // ignore: cast_nullable_to_non_nullable
as String,name: null == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String,description: null == description ? _self.description : description // ignore: cast_nullable_to_non_nullable
as String,priceMode: null == priceMode ? _self.priceMode : priceMode // ignore: cast_nullable_to_non_nullable
as PriceMode,price: null == price ? _self.price : price // ignore: cast_nullable_to_non_nullable
as Money,durationMinutes: null == durationMinutes ? _self.durationMinutes : durationMinutes // ignore: cast_nullable_to_non_nullable
as int,imageRef: null == imageRef ? _self.imageRef : imageRef // ignore: cast_nullable_to_non_nullable
as String,coverRef: freezed == coverRef ? _self.coverRef : coverRef // ignore: cast_nullable_to_non_nullable
as String?,coverDescription: freezed == coverDescription ? _self.coverDescription : coverDescription // ignore: cast_nullable_to_non_nullable
as String?,optionsTitle: freezed == optionsTitle ? _self.optionsTitle : optionsTitle // ignore: cast_nullable_to_non_nullable
as String?,options: null == options ? _self.options : options // ignore: cast_nullable_to_non_nullable
as List<ServiceOption>,addOns: null == addOns ? _self.addOns : addOns // ignore: cast_nullable_to_non_nullable
as List<ServiceAddOn>,preparation: freezed == preparation ? _self.preparation : preparation // ignore: cast_nullable_to_non_nullable
as String?,requiresApproval: null == requiresApproval ? _self.requiresApproval : requiresApproval // ignore: cast_nullable_to_non_nullable
as bool,
  ));
}

}


/// Adds pattern-matching-related methods to [Service].
extension ServicePatterns on Service {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _Service value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _Service() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _Service value)  $default,){
final _that = this;
switch (_that) {
case _Service():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _Service value)?  $default,){
final _that = this;
switch (_that) {
case _Service() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String id,  String placeId,  String category,  String name,  String description,  PriceMode priceMode,  Money price,  int durationMinutes,  String imageRef,  String? coverRef,  String? coverDescription,  String? optionsTitle,  List<ServiceOption> options,  List<ServiceAddOn> addOns,  String? preparation,  bool requiresApproval)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _Service() when $default != null:
return $default(_that.id,_that.placeId,_that.category,_that.name,_that.description,_that.priceMode,_that.price,_that.durationMinutes,_that.imageRef,_that.coverRef,_that.coverDescription,_that.optionsTitle,_that.options,_that.addOns,_that.preparation,_that.requiresApproval);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String id,  String placeId,  String category,  String name,  String description,  PriceMode priceMode,  Money price,  int durationMinutes,  String imageRef,  String? coverRef,  String? coverDescription,  String? optionsTitle,  List<ServiceOption> options,  List<ServiceAddOn> addOns,  String? preparation,  bool requiresApproval)  $default,) {final _that = this;
switch (_that) {
case _Service():
return $default(_that.id,_that.placeId,_that.category,_that.name,_that.description,_that.priceMode,_that.price,_that.durationMinutes,_that.imageRef,_that.coverRef,_that.coverDescription,_that.optionsTitle,_that.options,_that.addOns,_that.preparation,_that.requiresApproval);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String id,  String placeId,  String category,  String name,  String description,  PriceMode priceMode,  Money price,  int durationMinutes,  String imageRef,  String? coverRef,  String? coverDescription,  String? optionsTitle,  List<ServiceOption> options,  List<ServiceAddOn> addOns,  String? preparation,  bool requiresApproval)?  $default,) {final _that = this;
switch (_that) {
case _Service() when $default != null:
return $default(_that.id,_that.placeId,_that.category,_that.name,_that.description,_that.priceMode,_that.price,_that.durationMinutes,_that.imageRef,_that.coverRef,_that.coverDescription,_that.optionsTitle,_that.options,_that.addOns,_that.preparation,_that.requiresApproval);case _:
  return null;

}
}

}

/// @nodoc


class _Service extends Service {
  const _Service({required this.id, required this.placeId, required this.category, required this.name, required this.description, required this.priceMode, required this.price, required this.durationMinutes, required this.imageRef, this.coverRef, this.coverDescription, this.optionsTitle,  List<ServiceOption> options = const <ServiceOption>[],  List<ServiceAddOn> addOns = const <ServiceAddOn>[], this.preparation, this.requiresApproval = false}): _options = options,_addOns = addOns,super._();
  

@override final  String id;
@override final  String placeId;
/// The type of service it belongs to: "Cabelo".
@override final  String category;
@override final  String name;
@override final  String description;
@override final  PriceMode priceMode;
/// The price, or the lowest one when [priceMode] is [PriceMode.from].
@override final  Money price;
@override final  int durationMinutes;
/// Its small photo: an asset path or a URL.
@override final  String imageRef;
/// The large photo of its own screen; the small one when null.
@override final  String? coverRef;
/// What the large photo shows, for screen readers.
@override final  String? coverDescription;
/// The question the options answer: "Escolha o comprimento".
@override final  String? optionsTitle;
 final  List<ServiceOption> _options;
@override@JsonKey() List<ServiceOption> get options {
  if (_options is EqualUnmodifiableListView) return _options;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_options);
}

 final  List<ServiceAddOn> _addOns;
@override@JsonKey() List<ServiceAddOn> get addOns {
  if (_addOns is EqualUnmodifiableListView) return _addOns;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_addOns);
}

/// What to do before coming: "venha com o cabelo lavado e sem creme."
@override final  String? preparation;
/// The salon confirms the booking by hand instead of at once.
@override@JsonKey() final  bool requiresApproval;

/// Create a copy of Service
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$ServiceCopyWith<_Service> get copyWith => __$ServiceCopyWithImpl<_Service>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _Service&&(identical(other.id, id) || other.id == id)&&(identical(other.placeId, placeId) || other.placeId == placeId)&&(identical(other.category, category) || other.category == category)&&(identical(other.name, name) || other.name == name)&&(identical(other.description, description) || other.description == description)&&(identical(other.priceMode, priceMode) || other.priceMode == priceMode)&&(identical(other.price, price) || other.price == price)&&(identical(other.durationMinutes, durationMinutes) || other.durationMinutes == durationMinutes)&&(identical(other.imageRef, imageRef) || other.imageRef == imageRef)&&(identical(other.coverRef, coverRef) || other.coverRef == coverRef)&&(identical(other.coverDescription, coverDescription) || other.coverDescription == coverDescription)&&(identical(other.optionsTitle, optionsTitle) || other.optionsTitle == optionsTitle)&&const DeepCollectionEquality().equals(other.options, _options)&&const DeepCollectionEquality().equals(other.addOns, _addOns)&&(identical(other.preparation, preparation) || other.preparation == preparation)&&(identical(other.requiresApproval, requiresApproval) || other.requiresApproval == requiresApproval));
}


@override
int get hashCode {
    return Object.hash(runtimeType,id,placeId,category,name,description,priceMode,price,durationMinutes,imageRef,coverRef,coverDescription,optionsTitle,const DeepCollectionEquality().hash(_options),const DeepCollectionEquality().hash(_addOns),preparation,requiresApproval);
}

@override
String toString() {
    return 'Service(id: $id, placeId: $placeId, category: $category, name: $name, description: $description, priceMode: $priceMode, price: $price, durationMinutes: $durationMinutes, imageRef: $imageRef, coverRef: $coverRef, coverDescription: $coverDescription, optionsTitle: $optionsTitle, options: $options, addOns: $addOns, preparation: $preparation, requiresApproval: $requiresApproval)';
}


}

/// @nodoc
abstract mixin class _$ServiceCopyWith<$Res> implements $ServiceCopyWith<$Res> {
  factory _$ServiceCopyWith(_Service value, $Res Function(_Service) _then) = __$ServiceCopyWithImpl;
@override @useResult
$Res call({
 String id, String placeId, String category, String name, String description, PriceMode priceMode, Money price, int durationMinutes, String imageRef, String? coverRef, String? coverDescription, String? optionsTitle, List<ServiceOption> options, List<ServiceAddOn> addOns, String? preparation, bool requiresApproval
});




}
/// @nodoc
class __$ServiceCopyWithImpl<$Res>
    implements _$ServiceCopyWith<$Res> {
  __$ServiceCopyWithImpl(this._self, this._then);

  final _Service _self;
  final $Res Function(_Service) _then;

/// Create a copy of Service
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? placeId = null,Object? category = null,Object? name = null,Object? description = null,Object? priceMode = null,Object? price = null,Object? durationMinutes = null,Object? imageRef = null,Object? coverRef = freezed,Object? coverDescription = freezed,Object? optionsTitle = freezed,Object? options = null,Object? addOns = null,Object? preparation = freezed,Object? requiresApproval = null,}) {
  return _then(_Service(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,placeId: null == placeId ? _self.placeId : placeId // ignore: cast_nullable_to_non_nullable
as String,category: null == category ? _self.category : category // ignore: cast_nullable_to_non_nullable
as String,name: null == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String,description: null == description ? _self.description : description // ignore: cast_nullable_to_non_nullable
as String,priceMode: null == priceMode ? _self.priceMode : priceMode // ignore: cast_nullable_to_non_nullable
as PriceMode,price: null == price ? _self.price : price // ignore: cast_nullable_to_non_nullable
as Money,durationMinutes: null == durationMinutes ? _self.durationMinutes : durationMinutes // ignore: cast_nullable_to_non_nullable
as int,imageRef: null == imageRef ? _self.imageRef : imageRef // ignore: cast_nullable_to_non_nullable
as String,coverRef: freezed == coverRef ? _self.coverRef : coverRef // ignore: cast_nullable_to_non_nullable
as String?,coverDescription: freezed == coverDescription ? _self.coverDescription : coverDescription // ignore: cast_nullable_to_non_nullable
as String?,optionsTitle: freezed == optionsTitle ? _self.optionsTitle : optionsTitle // ignore: cast_nullable_to_non_nullable
as String?,options: null == options ? _self._options : options // ignore: cast_nullable_to_non_nullable
as List<ServiceOption>,addOns: null == addOns ? _self._addOns : addOns // ignore: cast_nullable_to_non_nullable
as List<ServiceAddOn>,preparation: freezed == preparation ? _self.preparation : preparation // ignore: cast_nullable_to_non_nullable
as String?,requiresApproval: null == requiresApproval ? _self.requiresApproval : requiresApproval // ignore: cast_nullable_to_non_nullable
as bool,
  ));
}


}

/// @nodoc
mixin _$ServiceChoice {

 Service get service;/// The chosen one of the service's options; null when it has none or
/// none was chosen yet.
 String? get optionId; List<String> get addOnIds;
/// Create a copy of ServiceChoice
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$ServiceChoiceCopyWith<ServiceChoice> get copyWith => _$ServiceChoiceCopyWithImpl<ServiceChoice>(this as ServiceChoice, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as ServiceChoice;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is ServiceChoice&&(identical(other.service, _this.service) || other.service == _this.service)&&(identical(other.optionId, _this.optionId) || other.optionId == _this.optionId)&&const DeepCollectionEquality().equals(other.addOnIds, _this.addOnIds));
}


@override
int get hashCode {
  final _this = this as ServiceChoice;
  return Object.hash(runtimeType,_this.service,_this.optionId,const DeepCollectionEquality().hash(_this.addOnIds));
}

@override
String toString() {
  final _this = this as ServiceChoice;
  return 'ServiceChoice(service: ${_this.service}, optionId: ${_this.optionId}, addOnIds: ${_this.addOnIds})';
}


}

/// @nodoc
abstract mixin class $ServiceChoiceCopyWith<$Res>  {
  factory $ServiceChoiceCopyWith(ServiceChoice value, $Res Function(ServiceChoice) _then) = _$ServiceChoiceCopyWithImpl;
@useResult
$Res call({
 Service service, String? optionId, List<String> addOnIds
});


$ServiceCopyWith<$Res> get service;

}
/// @nodoc
class _$ServiceChoiceCopyWithImpl<$Res>
    implements $ServiceChoiceCopyWith<$Res> {
  _$ServiceChoiceCopyWithImpl(this._self, this._then);

  final ServiceChoice _self;
  final $Res Function(ServiceChoice) _then;

/// Create a copy of ServiceChoice
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? service = null,Object? optionId = freezed,Object? addOnIds = null,}) {
  return _then(ServiceChoice(
service: null == service ? _self.service : service // ignore: cast_nullable_to_non_nullable
as Service,optionId: freezed == optionId ? _self.optionId : optionId // ignore: cast_nullable_to_non_nullable
as String?,addOnIds: null == addOnIds ? _self.addOnIds : addOnIds // ignore: cast_nullable_to_non_nullable
as List<String>,
  ));
}
/// Create a copy of ServiceChoice
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$ServiceCopyWith<$Res> get service {
  
  return $ServiceCopyWith<$Res>(_self.service, (value) {
    return _then(_self.copyWith(service: value));
  });
}
}


/// Adds pattern-matching-related methods to [ServiceChoice].
extension ServiceChoicePatterns on ServiceChoice {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _ServiceChoice value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _ServiceChoice() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _ServiceChoice value)  $default,){
final _that = this;
switch (_that) {
case _ServiceChoice():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _ServiceChoice value)?  $default,){
final _that = this;
switch (_that) {
case _ServiceChoice() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( Service service,  String? optionId,  List<String> addOnIds)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _ServiceChoice() when $default != null:
return $default(_that.service,_that.optionId,_that.addOnIds);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( Service service,  String? optionId,  List<String> addOnIds)  $default,) {final _that = this;
switch (_that) {
case _ServiceChoice():
return $default(_that.service,_that.optionId,_that.addOnIds);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( Service service,  String? optionId,  List<String> addOnIds)?  $default,) {final _that = this;
switch (_that) {
case _ServiceChoice() when $default != null:
return $default(_that.service,_that.optionId,_that.addOnIds);case _:
  return null;

}
}

}

/// @nodoc


class _ServiceChoice extends ServiceChoice {
  const _ServiceChoice({required this.service, this.optionId,  List<String> addOnIds = const <String>[]}): _addOnIds = addOnIds,super._();
  

@override final  Service service;
/// The chosen one of the service's options; null when it has none or
/// none was chosen yet.
@override final  String? optionId;
 final  List<String> _addOnIds;
@override@JsonKey() List<String> get addOnIds {
  if (_addOnIds is EqualUnmodifiableListView) return _addOnIds;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_addOnIds);
}


/// Create a copy of ServiceChoice
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$ServiceChoiceCopyWith<_ServiceChoice> get copyWith => __$ServiceChoiceCopyWithImpl<_ServiceChoice>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _ServiceChoice&&(identical(other.service, service) || other.service == service)&&(identical(other.optionId, optionId) || other.optionId == optionId)&&const DeepCollectionEquality().equals(other.addOnIds, _addOnIds));
}


@override
int get hashCode {
    return Object.hash(runtimeType,service,optionId,const DeepCollectionEquality().hash(_addOnIds));
}

@override
String toString() {
    return 'ServiceChoice(service: $service, optionId: $optionId, addOnIds: $addOnIds)';
}


}

/// @nodoc
abstract mixin class _$ServiceChoiceCopyWith<$Res> implements $ServiceChoiceCopyWith<$Res> {
  factory _$ServiceChoiceCopyWith(_ServiceChoice value, $Res Function(_ServiceChoice) _then) = __$ServiceChoiceCopyWithImpl;
@override @useResult
$Res call({
 Service service, String? optionId, List<String> addOnIds
});


@override $ServiceCopyWith<$Res> get service;

}
/// @nodoc
class __$ServiceChoiceCopyWithImpl<$Res>
    implements _$ServiceChoiceCopyWith<$Res> {
  __$ServiceChoiceCopyWithImpl(this._self, this._then);

  final _ServiceChoice _self;
  final $Res Function(_ServiceChoice) _then;

/// Create a copy of ServiceChoice
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? service = null,Object? optionId = freezed,Object? addOnIds = null,}) {
  return _then(_ServiceChoice(
service: null == service ? _self.service : service // ignore: cast_nullable_to_non_nullable
as Service,optionId: freezed == optionId ? _self.optionId : optionId // ignore: cast_nullable_to_non_nullable
as String?,addOnIds: null == addOnIds ? _self._addOnIds : addOnIds // ignore: cast_nullable_to_non_nullable
as List<String>,
  ));
}

/// Create a copy of ServiceChoice
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$ServiceCopyWith<$Res> get service {
  
  return $ServiceCopyWith<$Res>(_self.service, (value) {
    return _then(_self.copyWith(service: value));
  });
}
}

// dart format on
