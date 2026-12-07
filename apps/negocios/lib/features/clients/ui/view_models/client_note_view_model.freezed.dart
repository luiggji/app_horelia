// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'client_note_view_model.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$ClientNoteState {

/// The version on the server the screen read; null without a note.
 ClientNote? get read; String get text; bool get saving;/// Just saved ("Observação salva").
 bool get saved; AppFailure? get failure;/// Someone saved another version while she wrote: shown beside her
/// text, with "Salvar o meu" and "Ficar com o dela".
 ClientNote? get changed;
/// Create a copy of ClientNoteState
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$ClientNoteStateCopyWith<ClientNoteState> get copyWith => _$ClientNoteStateCopyWithImpl<ClientNoteState>(this as ClientNoteState, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as ClientNoteState;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is ClientNoteState&&(identical(other.read, _this.read) || other.read == _this.read)&&(identical(other.text, _this.text) || other.text == _this.text)&&(identical(other.saving, _this.saving) || other.saving == _this.saving)&&(identical(other.saved, _this.saved) || other.saved == _this.saved)&&(identical(other.failure, _this.failure) || other.failure == _this.failure)&&(identical(other.changed, _this.changed) || other.changed == _this.changed));
}


@override
int get hashCode {
  final _this = this as ClientNoteState;
  return Object.hash(runtimeType,_this.read,_this.text,_this.saving,_this.saved,_this.failure,_this.changed);
}

@override
String toString() {
  final _this = this as ClientNoteState;
  return 'ClientNoteState(read: ${_this.read}, text: ${_this.text}, saving: ${_this.saving}, saved: ${_this.saved}, failure: ${_this.failure}, changed: ${_this.changed})';
}


}

/// @nodoc
abstract mixin class $ClientNoteStateCopyWith<$Res>  {
  factory $ClientNoteStateCopyWith(ClientNoteState value, $Res Function(ClientNoteState) _then) = _$ClientNoteStateCopyWithImpl;
@useResult
$Res call({
 ClientNote? read, String text, bool saving, bool saved, AppFailure? failure, ClientNote? changed
});




}
/// @nodoc
class _$ClientNoteStateCopyWithImpl<$Res>
    implements $ClientNoteStateCopyWith<$Res> {
  _$ClientNoteStateCopyWithImpl(this._self, this._then);

  final ClientNoteState _self;
  final $Res Function(ClientNoteState) _then;

/// Create a copy of ClientNoteState
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? read = freezed,Object? text = null,Object? saving = null,Object? saved = null,Object? failure = freezed,Object? changed = freezed,}) {
  return _then(ClientNoteState(
read: freezed == read ? _self.read : read // ignore: cast_nullable_to_non_nullable
as ClientNote?,text: null == text ? _self.text : text // ignore: cast_nullable_to_non_nullable
as String,saving: null == saving ? _self.saving : saving // ignore: cast_nullable_to_non_nullable
as bool,saved: null == saved ? _self.saved : saved // ignore: cast_nullable_to_non_nullable
as bool,failure: freezed == failure ? _self.failure : failure // ignore: cast_nullable_to_non_nullable
as AppFailure?,changed: freezed == changed ? _self.changed : changed // ignore: cast_nullable_to_non_nullable
as ClientNote?,
  ));
}

}


/// Adds pattern-matching-related methods to [ClientNoteState].
extension ClientNoteStatePatterns on ClientNoteState {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _ClientNoteState value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _ClientNoteState() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _ClientNoteState value)  $default,){
final _that = this;
switch (_that) {
case _ClientNoteState():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _ClientNoteState value)?  $default,){
final _that = this;
switch (_that) {
case _ClientNoteState() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( ClientNote? read,  String text,  bool saving,  bool saved,  AppFailure? failure,  ClientNote? changed)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _ClientNoteState() when $default != null:
return $default(_that.read,_that.text,_that.saving,_that.saved,_that.failure,_that.changed);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( ClientNote? read,  String text,  bool saving,  bool saved,  AppFailure? failure,  ClientNote? changed)  $default,) {final _that = this;
switch (_that) {
case _ClientNoteState():
return $default(_that.read,_that.text,_that.saving,_that.saved,_that.failure,_that.changed);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( ClientNote? read,  String text,  bool saving,  bool saved,  AppFailure? failure,  ClientNote? changed)?  $default,) {final _that = this;
switch (_that) {
case _ClientNoteState() when $default != null:
return $default(_that.read,_that.text,_that.saving,_that.saved,_that.failure,_that.changed);case _:
  return null;

}
}

}

/// @nodoc


class _ClientNoteState extends ClientNoteState {
  const _ClientNoteState({this.read, this.text = '', this.saving = false, this.saved = false, this.failure, this.changed}): super._();
  

/// The version on the server the screen read; null without a note.
@override final  ClientNote? read;
@override@JsonKey() final  String text;
@override@JsonKey() final  bool saving;
/// Just saved ("Observação salva").
@override@JsonKey() final  bool saved;
@override final  AppFailure? failure;
/// Someone saved another version while she wrote: shown beside her
/// text, with "Salvar o meu" and "Ficar com o dela".
@override final  ClientNote? changed;

/// Create a copy of ClientNoteState
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$ClientNoteStateCopyWith<_ClientNoteState> get copyWith => __$ClientNoteStateCopyWithImpl<_ClientNoteState>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _ClientNoteState&&(identical(other.read, read) || other.read == read)&&(identical(other.text, text) || other.text == text)&&(identical(other.saving, saving) || other.saving == saving)&&(identical(other.saved, saved) || other.saved == saved)&&(identical(other.failure, failure) || other.failure == failure)&&(identical(other.changed, changed) || other.changed == changed));
}


@override
int get hashCode {
    return Object.hash(runtimeType,read,text,saving,saved,failure,changed);
}

@override
String toString() {
    return 'ClientNoteState(read: $read, text: $text, saving: $saving, saved: $saved, failure: $failure, changed: $changed)';
}


}

/// @nodoc
abstract mixin class _$ClientNoteStateCopyWith<$Res> implements $ClientNoteStateCopyWith<$Res> {
  factory _$ClientNoteStateCopyWith(_ClientNoteState value, $Res Function(_ClientNoteState) _then) = __$ClientNoteStateCopyWithImpl;
@override @useResult
$Res call({
 ClientNote? read, String text, bool saving, bool saved, AppFailure? failure, ClientNote? changed
});




}
/// @nodoc
class __$ClientNoteStateCopyWithImpl<$Res>
    implements _$ClientNoteStateCopyWith<$Res> {
  __$ClientNoteStateCopyWithImpl(this._self, this._then);

  final _ClientNoteState _self;
  final $Res Function(_ClientNoteState) _then;

/// Create a copy of ClientNoteState
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? read = freezed,Object? text = null,Object? saving = null,Object? saved = null,Object? failure = freezed,Object? changed = freezed,}) {
  return _then(_ClientNoteState(
read: freezed == read ? _self.read : read // ignore: cast_nullable_to_non_nullable
as ClientNote?,text: null == text ? _self.text : text // ignore: cast_nullable_to_non_nullable
as String,saving: null == saving ? _self.saving : saving // ignore: cast_nullable_to_non_nullable
as bool,saved: null == saved ? _self.saved : saved // ignore: cast_nullable_to_non_nullable
as bool,failure: freezed == failure ? _self.failure : failure // ignore: cast_nullable_to_non_nullable
as AppFailure?,changed: freezed == changed ? _self.changed : changed // ignore: cast_nullable_to_non_nullable
as ClientNote?,
  ));
}


}

// dart format on
