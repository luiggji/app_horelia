// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'booking_draft.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$BookingLine {

 ServiceChoice get choice;/// Who she chose; null for "sem preferência" (whoever is free first).
 Professional? get professional;
/// Create a copy of BookingLine
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$BookingLineCopyWith<BookingLine> get copyWith => _$BookingLineCopyWithImpl<BookingLine>(this as BookingLine, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as BookingLine;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is BookingLine&&(identical(other.choice, _this.choice) || other.choice == _this.choice)&&(identical(other.professional, _this.professional) || other.professional == _this.professional));
}


@override
int get hashCode {
  final _this = this as BookingLine;
  return Object.hash(runtimeType,_this.choice,_this.professional);
}

@override
String toString() {
  final _this = this as BookingLine;
  return 'BookingLine(choice: ${_this.choice}, professional: ${_this.professional})';
}


}

/// @nodoc
abstract mixin class $BookingLineCopyWith<$Res>  {
  factory $BookingLineCopyWith(BookingLine value, $Res Function(BookingLine) _then) = _$BookingLineCopyWithImpl;
@useResult
$Res call({
 ServiceChoice choice, Professional? professional
});


$ServiceChoiceCopyWith<$Res> get choice;$ProfessionalCopyWith<$Res>? get professional;

}
/// @nodoc
class _$BookingLineCopyWithImpl<$Res>
    implements $BookingLineCopyWith<$Res> {
  _$BookingLineCopyWithImpl(this._self, this._then);

  final BookingLine _self;
  final $Res Function(BookingLine) _then;

/// Create a copy of BookingLine
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? choice = null,Object? professional = freezed,}) {
  return _then(BookingLine(
choice: null == choice ? _self.choice : choice // ignore: cast_nullable_to_non_nullable
as ServiceChoice,professional: freezed == professional ? _self.professional : professional // ignore: cast_nullable_to_non_nullable
as Professional?,
  ));
}
/// Create a copy of BookingLine
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$ServiceChoiceCopyWith<$Res> get choice {
  
  return $ServiceChoiceCopyWith<$Res>(_self.choice, (value) {
    return _then(_self.copyWith(choice: value));
  });
}/// Create a copy of BookingLine
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$ProfessionalCopyWith<$Res>? get professional {
    if (_self.professional == null) {
    return null;
  }

  return $ProfessionalCopyWith<$Res>(_self.professional!, (value) {
    return _then(_self.copyWith(professional: value));
  });
}
}


/// Adds pattern-matching-related methods to [BookingLine].
extension BookingLinePatterns on BookingLine {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _BookingLine value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _BookingLine() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _BookingLine value)  $default,){
final _that = this;
switch (_that) {
case _BookingLine():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _BookingLine value)?  $default,){
final _that = this;
switch (_that) {
case _BookingLine() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( ServiceChoice choice,  Professional? professional)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _BookingLine() when $default != null:
return $default(_that.choice,_that.professional);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( ServiceChoice choice,  Professional? professional)  $default,) {final _that = this;
switch (_that) {
case _BookingLine():
return $default(_that.choice,_that.professional);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( ServiceChoice choice,  Professional? professional)?  $default,) {final _that = this;
switch (_that) {
case _BookingLine() when $default != null:
return $default(_that.choice,_that.professional);case _:
  return null;

}
}

}

/// @nodoc


class _BookingLine implements BookingLine {
  const _BookingLine({required this.choice, this.professional});
  

@override final  ServiceChoice choice;
/// Who she chose; null for "sem preferência" (whoever is free first).
@override final  Professional? professional;

/// Create a copy of BookingLine
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$BookingLineCopyWith<_BookingLine> get copyWith => __$BookingLineCopyWithImpl<_BookingLine>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _BookingLine&&(identical(other.choice, choice) || other.choice == choice)&&(identical(other.professional, professional) || other.professional == professional));
}


@override
int get hashCode {
    return Object.hash(runtimeType,choice,professional);
}

@override
String toString() {
    return 'BookingLine(choice: $choice, professional: $professional)';
}


}

/// @nodoc
abstract mixin class _$BookingLineCopyWith<$Res> implements $BookingLineCopyWith<$Res> {
  factory _$BookingLineCopyWith(_BookingLine value, $Res Function(_BookingLine) _then) = __$BookingLineCopyWithImpl;
@override @useResult
$Res call({
 ServiceChoice choice, Professional? professional
});


@override $ServiceChoiceCopyWith<$Res> get choice;@override $ProfessionalCopyWith<$Res>? get professional;

}
/// @nodoc
class __$BookingLineCopyWithImpl<$Res>
    implements _$BookingLineCopyWith<$Res> {
  __$BookingLineCopyWithImpl(this._self, this._then);

  final _BookingLine _self;
  final $Res Function(_BookingLine) _then;

/// Create a copy of BookingLine
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? choice = null,Object? professional = freezed,}) {
  return _then(_BookingLine(
choice: null == choice ? _self.choice : choice // ignore: cast_nullable_to_non_nullable
as ServiceChoice,professional: freezed == professional ? _self.professional : professional // ignore: cast_nullable_to_non_nullable
as Professional?,
  ));
}

/// Create a copy of BookingLine
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$ServiceChoiceCopyWith<$Res> get choice {
  
  return $ServiceChoiceCopyWith<$Res>(_self.choice, (value) {
    return _then(_self.copyWith(choice: value));
  });
}/// Create a copy of BookingLine
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$ProfessionalCopyWith<$Res>? get professional {
    if (_self.professional == null) {
    return null;
  }

  return $ProfessionalCopyWith<$Res>(_self.professional!, (value) {
    return _then(_self.copyWith(professional: value));
  });
}
}

/// @nodoc
mixin _$BookingDraft {

 Place get place;/// The services, in the order they happen.
 List<BookingLine> get lines;/// When the first service starts, in the time zone of the place; null
/// until she picks a time.
 ZonedDateTime? get start;/// What she wants the place to know ("tenho alergia a acetona").
 String? get note;
/// Create a copy of BookingDraft
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$BookingDraftCopyWith<BookingDraft> get copyWith => _$BookingDraftCopyWithImpl<BookingDraft>(this as BookingDraft, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as BookingDraft;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is BookingDraft&&(identical(other.place, _this.place) || other.place == _this.place)&&const DeepCollectionEquality().equals(other.lines, _this.lines)&&(identical(other.start, _this.start) || other.start == _this.start)&&(identical(other.note, _this.note) || other.note == _this.note));
}


@override
int get hashCode {
  final _this = this as BookingDraft;
  return Object.hash(runtimeType,_this.place,const DeepCollectionEquality().hash(_this.lines),_this.start,_this.note);
}

@override
String toString() {
  final _this = this as BookingDraft;
  return 'BookingDraft(place: ${_this.place}, lines: ${_this.lines}, start: ${_this.start}, note: ${_this.note})';
}


}

/// @nodoc
abstract mixin class $BookingDraftCopyWith<$Res>  {
  factory $BookingDraftCopyWith(BookingDraft value, $Res Function(BookingDraft) _then) = _$BookingDraftCopyWithImpl;
@useResult
$Res call({
 Place place, List<BookingLine> lines, ZonedDateTime? start, String? note
});


$PlaceCopyWith<$Res> get place;

}
/// @nodoc
class _$BookingDraftCopyWithImpl<$Res>
    implements $BookingDraftCopyWith<$Res> {
  _$BookingDraftCopyWithImpl(this._self, this._then);

  final BookingDraft _self;
  final $Res Function(BookingDraft) _then;

/// Create a copy of BookingDraft
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? place = null,Object? lines = null,Object? start = freezed,Object? note = freezed,}) {
  return _then(BookingDraft(
place: null == place ? _self.place : place // ignore: cast_nullable_to_non_nullable
as Place,lines: null == lines ? _self.lines : lines // ignore: cast_nullable_to_non_nullable
as List<BookingLine>,start: freezed == start ? _self.start : start // ignore: cast_nullable_to_non_nullable
as ZonedDateTime?,note: freezed == note ? _self.note : note // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}
/// Create a copy of BookingDraft
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$PlaceCopyWith<$Res> get place {
  
  return $PlaceCopyWith<$Res>(_self.place, (value) {
    return _then(_self.copyWith(place: value));
  });
}
}


/// Adds pattern-matching-related methods to [BookingDraft].
extension BookingDraftPatterns on BookingDraft {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _BookingDraft value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _BookingDraft() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _BookingDraft value)  $default,){
final _that = this;
switch (_that) {
case _BookingDraft():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _BookingDraft value)?  $default,){
final _that = this;
switch (_that) {
case _BookingDraft() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( Place place,  List<BookingLine> lines,  ZonedDateTime? start,  String? note)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _BookingDraft() when $default != null:
return $default(_that.place,_that.lines,_that.start,_that.note);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( Place place,  List<BookingLine> lines,  ZonedDateTime? start,  String? note)  $default,) {final _that = this;
switch (_that) {
case _BookingDraft():
return $default(_that.place,_that.lines,_that.start,_that.note);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( Place place,  List<BookingLine> lines,  ZonedDateTime? start,  String? note)?  $default,) {final _that = this;
switch (_that) {
case _BookingDraft() when $default != null:
return $default(_that.place,_that.lines,_that.start,_that.note);case _:
  return null;

}
}

}

/// @nodoc


class _BookingDraft extends BookingDraft {
  const _BookingDraft({required this.place, required  List<BookingLine> lines, this.start, this.note}): _lines = lines,super._();
  

@override final  Place place;
/// The services, in the order they happen.
 final  List<BookingLine> _lines;
/// The services, in the order they happen.
@override List<BookingLine> get lines {
  if (_lines is EqualUnmodifiableListView) return _lines;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_lines);
}

/// When the first service starts, in the time zone of the place; null
/// until she picks a time.
@override final  ZonedDateTime? start;
/// What she wants the place to know ("tenho alergia a acetona").
@override final  String? note;

/// Create a copy of BookingDraft
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$BookingDraftCopyWith<_BookingDraft> get copyWith => __$BookingDraftCopyWithImpl<_BookingDraft>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _BookingDraft&&(identical(other.place, place) || other.place == place)&&const DeepCollectionEquality().equals(other.lines, _lines)&&(identical(other.start, start) || other.start == start)&&(identical(other.note, note) || other.note == note));
}


@override
int get hashCode {
    return Object.hash(runtimeType,place,const DeepCollectionEquality().hash(_lines),start,note);
}

@override
String toString() {
    return 'BookingDraft(place: $place, lines: $lines, start: $start, note: $note)';
}


}

/// @nodoc
abstract mixin class _$BookingDraftCopyWith<$Res> implements $BookingDraftCopyWith<$Res> {
  factory _$BookingDraftCopyWith(_BookingDraft value, $Res Function(_BookingDraft) _then) = __$BookingDraftCopyWithImpl;
@override @useResult
$Res call({
 Place place, List<BookingLine> lines, ZonedDateTime? start, String? note
});


@override $PlaceCopyWith<$Res> get place;

}
/// @nodoc
class __$BookingDraftCopyWithImpl<$Res>
    implements _$BookingDraftCopyWith<$Res> {
  __$BookingDraftCopyWithImpl(this._self, this._then);

  final _BookingDraft _self;
  final $Res Function(_BookingDraft) _then;

/// Create a copy of BookingDraft
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? place = null,Object? lines = null,Object? start = freezed,Object? note = freezed,}) {
  return _then(_BookingDraft(
place: null == place ? _self.place : place // ignore: cast_nullable_to_non_nullable
as Place,lines: null == lines ? _self._lines : lines // ignore: cast_nullable_to_non_nullable
as List<BookingLine>,start: freezed == start ? _self.start : start // ignore: cast_nullable_to_non_nullable
as ZonedDateTime?,note: freezed == note ? _self.note : note // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}

/// Create a copy of BookingDraft
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$PlaceCopyWith<$Res> get place {
  
  return $PlaceCopyWith<$Res>(_self.place, (value) {
    return _then(_self.copyWith(place: value));
  });
}
}

// dart format on
