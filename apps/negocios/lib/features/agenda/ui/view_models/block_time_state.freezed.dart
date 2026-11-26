// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'block_time_state.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$BlockForm {

 String? get staffMemberId; SalonDate get date; int get startMinute; int get endMinute; String get note;
/// Create a copy of BlockForm
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$BlockFormCopyWith<BlockForm> get copyWith => _$BlockFormCopyWithImpl<BlockForm>(this as BlockForm, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as BlockForm;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is BlockForm&&(identical(other.staffMemberId, _this.staffMemberId) || other.staffMemberId == _this.staffMemberId)&&(identical(other.date, _this.date) || other.date == _this.date)&&(identical(other.startMinute, _this.startMinute) || other.startMinute == _this.startMinute)&&(identical(other.endMinute, _this.endMinute) || other.endMinute == _this.endMinute)&&(identical(other.note, _this.note) || other.note == _this.note));
}


@override
int get hashCode {
  final _this = this as BlockForm;
  return Object.hash(runtimeType,_this.staffMemberId,_this.date,_this.startMinute,_this.endMinute,_this.note);
}

@override
String toString() {
  final _this = this as BlockForm;
  return 'BlockForm(staffMemberId: ${_this.staffMemberId}, date: ${_this.date}, startMinute: ${_this.startMinute}, endMinute: ${_this.endMinute}, note: ${_this.note})';
}


}

/// @nodoc
abstract mixin class $BlockFormCopyWith<$Res>  {
  factory $BlockFormCopyWith(BlockForm value, $Res Function(BlockForm) _then) = _$BlockFormCopyWithImpl;
@useResult
$Res call({
 String? staffMemberId, SalonDate date, int startMinute, int endMinute, String note
});




}
/// @nodoc
class _$BlockFormCopyWithImpl<$Res>
    implements $BlockFormCopyWith<$Res> {
  _$BlockFormCopyWithImpl(this._self, this._then);

  final BlockForm _self;
  final $Res Function(BlockForm) _then;

/// Create a copy of BlockForm
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? staffMemberId = freezed,Object? date = null,Object? startMinute = null,Object? endMinute = null,Object? note = null,}) {
  return _then(BlockForm(
staffMemberId: freezed == staffMemberId ? _self.staffMemberId : staffMemberId // ignore: cast_nullable_to_non_nullable
as String?,date: null == date ? _self.date : date // ignore: cast_nullable_to_non_nullable
as SalonDate,startMinute: null == startMinute ? _self.startMinute : startMinute // ignore: cast_nullable_to_non_nullable
as int,endMinute: null == endMinute ? _self.endMinute : endMinute // ignore: cast_nullable_to_non_nullable
as int,note: null == note ? _self.note : note // ignore: cast_nullable_to_non_nullable
as String,
  ));
}

}


/// Adds pattern-matching-related methods to [BlockForm].
extension BlockFormPatterns on BlockForm {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _BlockForm value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _BlockForm() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _BlockForm value)  $default,){
final _that = this;
switch (_that) {
case _BlockForm():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _BlockForm value)?  $default,){
final _that = this;
switch (_that) {
case _BlockForm() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String? staffMemberId,  SalonDate date,  int startMinute,  int endMinute,  String note)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _BlockForm() when $default != null:
return $default(_that.staffMemberId,_that.date,_that.startMinute,_that.endMinute,_that.note);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String? staffMemberId,  SalonDate date,  int startMinute,  int endMinute,  String note)  $default,) {final _that = this;
switch (_that) {
case _BlockForm():
return $default(_that.staffMemberId,_that.date,_that.startMinute,_that.endMinute,_that.note);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String? staffMemberId,  SalonDate date,  int startMinute,  int endMinute,  String note)?  $default,) {final _that = this;
switch (_that) {
case _BlockForm() when $default != null:
return $default(_that.staffMemberId,_that.date,_that.startMinute,_that.endMinute,_that.note);case _:
  return null;

}
}

}

/// @nodoc


class _BlockForm implements BlockForm {
  const _BlockForm({required this.staffMemberId, required this.date, required this.startMinute, required this.endMinute, this.note = ''});
  

@override final  String? staffMemberId;
@override final  SalonDate date;
@override final  int startMinute;
@override final  int endMinute;
@override@JsonKey() final  String note;

/// Create a copy of BlockForm
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$BlockFormCopyWith<_BlockForm> get copyWith => __$BlockFormCopyWithImpl<_BlockForm>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _BlockForm&&(identical(other.staffMemberId, staffMemberId) || other.staffMemberId == staffMemberId)&&(identical(other.date, date) || other.date == date)&&(identical(other.startMinute, startMinute) || other.startMinute == startMinute)&&(identical(other.endMinute, endMinute) || other.endMinute == endMinute)&&(identical(other.note, note) || other.note == note));
}


@override
int get hashCode {
    return Object.hash(runtimeType,staffMemberId,date,startMinute,endMinute,note);
}

@override
String toString() {
    return 'BlockForm(staffMemberId: $staffMemberId, date: $date, startMinute: $startMinute, endMinute: $endMinute, note: $note)';
}


}

/// @nodoc
abstract mixin class _$BlockFormCopyWith<$Res> implements $BlockFormCopyWith<$Res> {
  factory _$BlockFormCopyWith(_BlockForm value, $Res Function(_BlockForm) _then) = __$BlockFormCopyWithImpl;
@override @useResult
$Res call({
 String? staffMemberId, SalonDate date, int startMinute, int endMinute, String note
});




}
/// @nodoc
class __$BlockFormCopyWithImpl<$Res>
    implements _$BlockFormCopyWith<$Res> {
  __$BlockFormCopyWithImpl(this._self, this._then);

  final _BlockForm _self;
  final $Res Function(_BlockForm) _then;

/// Create a copy of BlockForm
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? staffMemberId = freezed,Object? date = null,Object? startMinute = null,Object? endMinute = null,Object? note = null,}) {
  return _then(_BlockForm(
staffMemberId: freezed == staffMemberId ? _self.staffMemberId : staffMemberId // ignore: cast_nullable_to_non_nullable
as String?,date: null == date ? _self.date : date // ignore: cast_nullable_to_non_nullable
as SalonDate,startMinute: null == startMinute ? _self.startMinute : startMinute // ignore: cast_nullable_to_non_nullable
as int,endMinute: null == endMinute ? _self.endMinute : endMinute // ignore: cast_nullable_to_non_nullable
as int,note: null == note ? _self.note : note // ignore: cast_nullable_to_non_nullable
as String,
  ));
}


}

/// @nodoc
mixin _$BlockTimeState {





@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is BlockTimeState);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
    return 'BlockTimeState()';
}


}

/// @nodoc
class $BlockTimeStateCopyWith<$Res>  {
$BlockTimeStateCopyWith(BlockTimeState _, $Res Function(BlockTimeState) __);
}


/// Adds pattern-matching-related methods to [BlockTimeState].
extension BlockTimeStatePatterns on BlockTimeState {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>({TResult Function( BlockEditing value)?  editing,TResult Function( BlockSending value)?  sending,TResult Function( BlockDone value)?  done,required TResult orElse(),}){
final _that = this;
switch (_that) {
case BlockEditing() when editing != null:
return editing(_that);case BlockSending() when sending != null:
return sending(_that);case BlockDone() when done != null:
return done(_that);case _:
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

@optionalTypeArgs TResult map<TResult extends Object?>({required TResult Function( BlockEditing value)  editing,required TResult Function( BlockSending value)  sending,required TResult Function( BlockDone value)  done,}){
final _that = this;
switch (_that) {
case BlockEditing():
return editing(_that);case BlockSending():
return sending(_that);case BlockDone():
return done(_that);}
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>({TResult? Function( BlockEditing value)?  editing,TResult? Function( BlockSending value)?  sending,TResult? Function( BlockDone value)?  done,}){
final _that = this;
switch (_that) {
case BlockEditing() when editing != null:
return editing(_that);case BlockSending() when sending != null:
return sending(_that);case BlockDone() when done != null:
return done(_that);case _:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>({TResult Function( BlockForm form,  List<AgendaConflictItem> conflicts,  AppFailure? failure)?  editing,TResult Function( BlockForm form)?  sending,TResult Function()?  done,required TResult orElse(),}) {final _that = this;
switch (_that) {
case BlockEditing() when editing != null:
return editing(_that.form,_that.conflicts,_that.failure);case BlockSending() when sending != null:
return sending(_that.form);case BlockDone() when done != null:
return done();case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>({required TResult Function( BlockForm form,  List<AgendaConflictItem> conflicts,  AppFailure? failure)  editing,required TResult Function( BlockForm form)  sending,required TResult Function()  done,}) {final _that = this;
switch (_that) {
case BlockEditing():
return editing(_that.form,_that.conflicts,_that.failure);case BlockSending():
return sending(_that.form);case BlockDone():
return done();}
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>({TResult? Function( BlockForm form,  List<AgendaConflictItem> conflicts,  AppFailure? failure)?  editing,TResult? Function( BlockForm form)?  sending,TResult? Function()?  done,}) {final _that = this;
switch (_that) {
case BlockEditing() when editing != null:
return editing(_that.form,_that.conflicts,_that.failure);case BlockSending() when sending != null:
return sending(_that.form);case BlockDone() when done != null:
return done();case _:
  return null;

}
}

}

/// @nodoc


class BlockEditing implements BlockTimeState {
  const BlockEditing({required this.form,  List<AgendaConflictItem> conflicts = const <AgendaConflictItem>[], this.failure}): _conflicts = conflicts;
  

 final  BlockForm form;
 final  List<AgendaConflictItem> _conflicts;
@JsonKey() List<AgendaConflictItem> get conflicts {
  if (_conflicts is EqualUnmodifiableListView) return _conflicts;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_conflicts);
}

 final  AppFailure? failure;

/// Create a copy of BlockTimeState
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$BlockEditingCopyWith<BlockEditing> get copyWith => _$BlockEditingCopyWithImpl<BlockEditing>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is BlockEditing&&(identical(other.form, form) || other.form == form)&&const DeepCollectionEquality().equals(other.conflicts, _conflicts)&&(identical(other.failure, failure) || other.failure == failure));
}


@override
int get hashCode {
    return Object.hash(runtimeType,form,const DeepCollectionEquality().hash(_conflicts),failure);
}

@override
String toString() {
    return 'BlockTimeState.editing(form: $form, conflicts: $conflicts, failure: $failure)';
}


}

/// @nodoc
abstract mixin class $BlockEditingCopyWith<$Res> implements $BlockTimeStateCopyWith<$Res> {
  factory $BlockEditingCopyWith(BlockEditing value, $Res Function(BlockEditing) _then) = _$BlockEditingCopyWithImpl;
@useResult
$Res call({
 BlockForm form, List<AgendaConflictItem> conflicts, AppFailure? failure
});


$BlockFormCopyWith<$Res> get form;

}
/// @nodoc
class _$BlockEditingCopyWithImpl<$Res>
    implements $BlockEditingCopyWith<$Res> {
  _$BlockEditingCopyWithImpl(this._self, this._then);

  final BlockEditing _self;
  final $Res Function(BlockEditing) _then;

/// Create a copy of BlockTimeState
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? form = null,Object? conflicts = null,Object? failure = freezed,}) {
  return _then(BlockEditing(
form: null == form ? _self.form : form // ignore: cast_nullable_to_non_nullable
as BlockForm,conflicts: null == conflicts ? _self._conflicts : conflicts // ignore: cast_nullable_to_non_nullable
as List<AgendaConflictItem>,failure: freezed == failure ? _self.failure : failure // ignore: cast_nullable_to_non_nullable
as AppFailure?,
  ));
}

/// Create a copy of BlockTimeState
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$BlockFormCopyWith<$Res> get form {
  
  return $BlockFormCopyWith<$Res>(_self.form, (value) {
    return _then(_self.copyWith(form: value));
  });
}
}

/// @nodoc


class BlockSending implements BlockTimeState {
  const BlockSending({required this.form});
  

 final  BlockForm form;

/// Create a copy of BlockTimeState
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$BlockSendingCopyWith<BlockSending> get copyWith => _$BlockSendingCopyWithImpl<BlockSending>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is BlockSending&&(identical(other.form, form) || other.form == form));
}


@override
int get hashCode {
    return Object.hash(runtimeType,form);
}

@override
String toString() {
    return 'BlockTimeState.sending(form: $form)';
}


}

/// @nodoc
abstract mixin class $BlockSendingCopyWith<$Res> implements $BlockTimeStateCopyWith<$Res> {
  factory $BlockSendingCopyWith(BlockSending value, $Res Function(BlockSending) _then) = _$BlockSendingCopyWithImpl;
@useResult
$Res call({
 BlockForm form
});


$BlockFormCopyWith<$Res> get form;

}
/// @nodoc
class _$BlockSendingCopyWithImpl<$Res>
    implements $BlockSendingCopyWith<$Res> {
  _$BlockSendingCopyWithImpl(this._self, this._then);

  final BlockSending _self;
  final $Res Function(BlockSending) _then;

/// Create a copy of BlockTimeState
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? form = null,}) {
  return _then(BlockSending(
form: null == form ? _self.form : form // ignore: cast_nullable_to_non_nullable
as BlockForm,
  ));
}

/// Create a copy of BlockTimeState
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$BlockFormCopyWith<$Res> get form {
  
  return $BlockFormCopyWith<$Res>(_self.form, (value) {
    return _then(_self.copyWith(form: value));
  });
}
}

/// @nodoc


class BlockDone implements BlockTimeState {
  const BlockDone();
  






@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is BlockDone);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
    return 'BlockTimeState.done()';
}


}




// dart format on
