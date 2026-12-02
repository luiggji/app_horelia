// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'review_filter.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$ReviewFilter {

 String get code;
/// Create a copy of ReviewFilter
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$ReviewFilterCopyWith<ReviewFilter> get copyWith => _$ReviewFilterCopyWithImpl<ReviewFilter>(this as ReviewFilter, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as ReviewFilter;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is ReviewFilter&&(identical(other.code, _this.code) || other.code == _this.code));
}


@override
int get hashCode {
  final _this = this as ReviewFilter;
  return Object.hash(runtimeType,_this.code);
}

@override
String toString() {
  final _this = this as ReviewFilter;
  return 'ReviewFilter(code: ${_this.code})';
}


}

/// @nodoc
abstract mixin class $ReviewFilterCopyWith<$Res>  {
  factory $ReviewFilterCopyWith(ReviewFilter value, $Res Function(ReviewFilter) _then) = _$ReviewFilterCopyWithImpl;
@useResult
$Res call({
 String code
});




}
/// @nodoc
class _$ReviewFilterCopyWithImpl<$Res>
    implements $ReviewFilterCopyWith<$Res> {
  _$ReviewFilterCopyWithImpl(this._self, this._then);

  final ReviewFilter _self;
  final $Res Function(ReviewFilter) _then;

/// Create a copy of ReviewFilter
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? code = null,}) {
  return _then(ReviewFilter(
null == code ? _self.code : code // ignore: cast_nullable_to_non_nullable
as String,
  ));
}

}


/// Adds pattern-matching-related methods to [ReviewFilter].
extension ReviewFilterPatterns on ReviewFilter {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _ReviewFilter value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _ReviewFilter() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _ReviewFilter value)  $default,){
final _that = this;
switch (_that) {
case _ReviewFilter():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _ReviewFilter value)?  $default,){
final _that = this;
switch (_that) {
case _ReviewFilter() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String code)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _ReviewFilter() when $default != null:
return $default(_that.code);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String code)  $default,) {final _that = this;
switch (_that) {
case _ReviewFilter():
return $default(_that.code);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String code)?  $default,) {final _that = this;
switch (_that) {
case _ReviewFilter() when $default != null:
return $default(_that.code);case _:
  return null;

}
}

}

/// @nodoc


class _ReviewFilter extends ReviewFilter {
  const _ReviewFilter(this.code): super._();
  

@override final  String code;

/// Create a copy of ReviewFilter
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$ReviewFilterCopyWith<_ReviewFilter> get copyWith => __$ReviewFilterCopyWithImpl<_ReviewFilter>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _ReviewFilter&&(identical(other.code, code) || other.code == code));
}


@override
int get hashCode {
    return Object.hash(runtimeType,code);
}

@override
String toString() {
    return 'ReviewFilter(code: $code)';
}


}

/// @nodoc
abstract mixin class _$ReviewFilterCopyWith<$Res> implements $ReviewFilterCopyWith<$Res> {
  factory _$ReviewFilterCopyWith(_ReviewFilter value, $Res Function(_ReviewFilter) _then) = __$ReviewFilterCopyWithImpl;
@override @useResult
$Res call({
 String code
});




}
/// @nodoc
class __$ReviewFilterCopyWithImpl<$Res>
    implements _$ReviewFilterCopyWith<$Res> {
  __$ReviewFilterCopyWithImpl(this._self, this._then);

  final _ReviewFilter _self;
  final $Res Function(_ReviewFilter) _then;

/// Create a copy of ReviewFilter
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? code = null,}) {
  return _then(_ReviewFilter(
null == code ? _self.code : code // ignore: cast_nullable_to_non_nullable
as String,
  ));
}


}

/// @nodoc
mixin _$ReviewFilterOption {

 ReviewFilter get filter; int get count;/// The name of the niche ("Unhas"); null for "Todas" and "Com fotos",
/// which the app names.
 String? get name;
/// Create a copy of ReviewFilterOption
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$ReviewFilterOptionCopyWith<ReviewFilterOption> get copyWith => _$ReviewFilterOptionCopyWithImpl<ReviewFilterOption>(this as ReviewFilterOption, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as ReviewFilterOption;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is ReviewFilterOption&&(identical(other.filter, _this.filter) || other.filter == _this.filter)&&(identical(other.count, _this.count) || other.count == _this.count)&&(identical(other.name, _this.name) || other.name == _this.name));
}


@override
int get hashCode {
  final _this = this as ReviewFilterOption;
  return Object.hash(runtimeType,_this.filter,_this.count,_this.name);
}

@override
String toString() {
  final _this = this as ReviewFilterOption;
  return 'ReviewFilterOption(filter: ${_this.filter}, count: ${_this.count}, name: ${_this.name})';
}


}

/// @nodoc
abstract mixin class $ReviewFilterOptionCopyWith<$Res>  {
  factory $ReviewFilterOptionCopyWith(ReviewFilterOption value, $Res Function(ReviewFilterOption) _then) = _$ReviewFilterOptionCopyWithImpl;
@useResult
$Res call({
 ReviewFilter filter, int count, String? name
});


$ReviewFilterCopyWith<$Res> get filter;

}
/// @nodoc
class _$ReviewFilterOptionCopyWithImpl<$Res>
    implements $ReviewFilterOptionCopyWith<$Res> {
  _$ReviewFilterOptionCopyWithImpl(this._self, this._then);

  final ReviewFilterOption _self;
  final $Res Function(ReviewFilterOption) _then;

/// Create a copy of ReviewFilterOption
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? filter = null,Object? count = null,Object? name = freezed,}) {
  return _then(ReviewFilterOption(
filter: null == filter ? _self.filter : filter // ignore: cast_nullable_to_non_nullable
as ReviewFilter,count: null == count ? _self.count : count // ignore: cast_nullable_to_non_nullable
as int,name: freezed == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}
/// Create a copy of ReviewFilterOption
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$ReviewFilterCopyWith<$Res> get filter {
  
  return $ReviewFilterCopyWith<$Res>(_self.filter, (value) {
    return _then(_self.copyWith(filter: value));
  });
}
}


/// Adds pattern-matching-related methods to [ReviewFilterOption].
extension ReviewFilterOptionPatterns on ReviewFilterOption {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _ReviewFilterOption value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _ReviewFilterOption() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _ReviewFilterOption value)  $default,){
final _that = this;
switch (_that) {
case _ReviewFilterOption():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _ReviewFilterOption value)?  $default,){
final _that = this;
switch (_that) {
case _ReviewFilterOption() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( ReviewFilter filter,  int count,  String? name)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _ReviewFilterOption() when $default != null:
return $default(_that.filter,_that.count,_that.name);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( ReviewFilter filter,  int count,  String? name)  $default,) {final _that = this;
switch (_that) {
case _ReviewFilterOption():
return $default(_that.filter,_that.count,_that.name);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( ReviewFilter filter,  int count,  String? name)?  $default,) {final _that = this;
switch (_that) {
case _ReviewFilterOption() when $default != null:
return $default(_that.filter,_that.count,_that.name);case _:
  return null;

}
}

}

/// @nodoc


class _ReviewFilterOption implements ReviewFilterOption {
  const _ReviewFilterOption({required this.filter, required this.count, this.name});
  

@override final  ReviewFilter filter;
@override final  int count;
/// The name of the niche ("Unhas"); null for "Todas" and "Com fotos",
/// which the app names.
@override final  String? name;

/// Create a copy of ReviewFilterOption
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$ReviewFilterOptionCopyWith<_ReviewFilterOption> get copyWith => __$ReviewFilterOptionCopyWithImpl<_ReviewFilterOption>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _ReviewFilterOption&&(identical(other.filter, filter) || other.filter == filter)&&(identical(other.count, count) || other.count == count)&&(identical(other.name, name) || other.name == name));
}


@override
int get hashCode {
    return Object.hash(runtimeType,filter,count,name);
}

@override
String toString() {
    return 'ReviewFilterOption(filter: $filter, count: $count, name: $name)';
}


}

/// @nodoc
abstract mixin class _$ReviewFilterOptionCopyWith<$Res> implements $ReviewFilterOptionCopyWith<$Res> {
  factory _$ReviewFilterOptionCopyWith(_ReviewFilterOption value, $Res Function(_ReviewFilterOption) _then) = __$ReviewFilterOptionCopyWithImpl;
@override @useResult
$Res call({
 ReviewFilter filter, int count, String? name
});


@override $ReviewFilterCopyWith<$Res> get filter;

}
/// @nodoc
class __$ReviewFilterOptionCopyWithImpl<$Res>
    implements _$ReviewFilterOptionCopyWith<$Res> {
  __$ReviewFilterOptionCopyWithImpl(this._self, this._then);

  final _ReviewFilterOption _self;
  final $Res Function(_ReviewFilterOption) _then;

/// Create a copy of ReviewFilterOption
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? filter = null,Object? count = null,Object? name = freezed,}) {
  return _then(_ReviewFilterOption(
filter: null == filter ? _self.filter : filter // ignore: cast_nullable_to_non_nullable
as ReviewFilter,count: null == count ? _self.count : count // ignore: cast_nullable_to_non_nullable
as int,name: freezed == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}

/// Create a copy of ReviewFilterOption
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$ReviewFilterCopyWith<$Res> get filter {
  
  return $ReviewFilterCopyWith<$Res>(_self.filter, (value) {
    return _then(_self.copyWith(filter: value));
  });
}
}

// dart format on
