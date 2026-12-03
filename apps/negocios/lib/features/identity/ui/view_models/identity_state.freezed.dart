// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'identity_state.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$IdentityForm {

 SalonIdentity get identity; IdentityDraft get draft;/// What `suggest_accent_color` said of `draft.accentColor`; null while
/// it is asked or for the color saved.
 ColorSuggestion? get color; bool get colorChecking;
/// Create a copy of IdentityForm
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$IdentityFormCopyWith<IdentityForm> get copyWith => _$IdentityFormCopyWithImpl<IdentityForm>(this as IdentityForm, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as IdentityForm;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is IdentityForm&&(identical(other.identity, _this.identity) || other.identity == _this.identity)&&(identical(other.draft, _this.draft) || other.draft == _this.draft)&&(identical(other.color, _this.color) || other.color == _this.color)&&(identical(other.colorChecking, _this.colorChecking) || other.colorChecking == _this.colorChecking));
}


@override
int get hashCode {
  final _this = this as IdentityForm;
  return Object.hash(runtimeType,_this.identity,_this.draft,_this.color,_this.colorChecking);
}

@override
String toString() {
  final _this = this as IdentityForm;
  return 'IdentityForm(identity: ${_this.identity}, draft: ${_this.draft}, color: ${_this.color}, colorChecking: ${_this.colorChecking})';
}


}

/// @nodoc
abstract mixin class $IdentityFormCopyWith<$Res>  {
  factory $IdentityFormCopyWith(IdentityForm value, $Res Function(IdentityForm) _then) = _$IdentityFormCopyWithImpl;
@useResult
$Res call({
 SalonIdentity identity, IdentityDraft draft, ColorSuggestion? color, bool colorChecking
});


$SalonIdentityCopyWith<$Res> get identity;$IdentityDraftCopyWith<$Res> get draft;$ColorSuggestionCopyWith<$Res>? get color;

}
/// @nodoc
class _$IdentityFormCopyWithImpl<$Res>
    implements $IdentityFormCopyWith<$Res> {
  _$IdentityFormCopyWithImpl(this._self, this._then);

  final IdentityForm _self;
  final $Res Function(IdentityForm) _then;

/// Create a copy of IdentityForm
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? identity = null,Object? draft = null,Object? color = freezed,Object? colorChecking = null,}) {
  return _then(IdentityForm(
identity: null == identity ? _self.identity : identity // ignore: cast_nullable_to_non_nullable
as SalonIdentity,draft: null == draft ? _self.draft : draft // ignore: cast_nullable_to_non_nullable
as IdentityDraft,color: freezed == color ? _self.color : color // ignore: cast_nullable_to_non_nullable
as ColorSuggestion?,colorChecking: null == colorChecking ? _self.colorChecking : colorChecking // ignore: cast_nullable_to_non_nullable
as bool,
  ));
}
/// Create a copy of IdentityForm
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$SalonIdentityCopyWith<$Res> get identity {
  
  return $SalonIdentityCopyWith<$Res>(_self.identity, (value) {
    return _then(_self.copyWith(identity: value));
  });
}/// Create a copy of IdentityForm
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$IdentityDraftCopyWith<$Res> get draft {
  
  return $IdentityDraftCopyWith<$Res>(_self.draft, (value) {
    return _then(_self.copyWith(draft: value));
  });
}/// Create a copy of IdentityForm
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$ColorSuggestionCopyWith<$Res>? get color {
    if (_self.color == null) {
    return null;
  }

  return $ColorSuggestionCopyWith<$Res>(_self.color!, (value) {
    return _then(_self.copyWith(color: value));
  });
}
}


/// Adds pattern-matching-related methods to [IdentityForm].
extension IdentityFormPatterns on IdentityForm {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _IdentityForm value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _IdentityForm() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _IdentityForm value)  $default,){
final _that = this;
switch (_that) {
case _IdentityForm():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _IdentityForm value)?  $default,){
final _that = this;
switch (_that) {
case _IdentityForm() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( SalonIdentity identity,  IdentityDraft draft,  ColorSuggestion? color,  bool colorChecking)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _IdentityForm() when $default != null:
return $default(_that.identity,_that.draft,_that.color,_that.colorChecking);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( SalonIdentity identity,  IdentityDraft draft,  ColorSuggestion? color,  bool colorChecking)  $default,) {final _that = this;
switch (_that) {
case _IdentityForm():
return $default(_that.identity,_that.draft,_that.color,_that.colorChecking);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( SalonIdentity identity,  IdentityDraft draft,  ColorSuggestion? color,  bool colorChecking)?  $default,) {final _that = this;
switch (_that) {
case _IdentityForm() when $default != null:
return $default(_that.identity,_that.draft,_that.color,_that.colorChecking);case _:
  return null;

}
}

}

/// @nodoc


class _IdentityForm extends IdentityForm {
  const _IdentityForm({required this.identity, required this.draft, this.color, this.colorChecking = false}): super._();
  

@override final  SalonIdentity identity;
@override final  IdentityDraft draft;
/// What `suggest_accent_color` said of `draft.accentColor`; null while
/// it is asked or for the color saved.
@override final  ColorSuggestion? color;
@override@JsonKey() final  bool colorChecking;

/// Create a copy of IdentityForm
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$IdentityFormCopyWith<_IdentityForm> get copyWith => __$IdentityFormCopyWithImpl<_IdentityForm>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _IdentityForm&&(identical(other.identity, identity) || other.identity == identity)&&(identical(other.draft, draft) || other.draft == draft)&&(identical(other.color, color) || other.color == color)&&(identical(other.colorChecking, colorChecking) || other.colorChecking == colorChecking));
}


@override
int get hashCode {
    return Object.hash(runtimeType,identity,draft,color,colorChecking);
}

@override
String toString() {
    return 'IdentityForm(identity: $identity, draft: $draft, color: $color, colorChecking: $colorChecking)';
}


}

/// @nodoc
abstract mixin class _$IdentityFormCopyWith<$Res> implements $IdentityFormCopyWith<$Res> {
  factory _$IdentityFormCopyWith(_IdentityForm value, $Res Function(_IdentityForm) _then) = __$IdentityFormCopyWithImpl;
@override @useResult
$Res call({
 SalonIdentity identity, IdentityDraft draft, ColorSuggestion? color, bool colorChecking
});


@override $SalonIdentityCopyWith<$Res> get identity;@override $IdentityDraftCopyWith<$Res> get draft;@override $ColorSuggestionCopyWith<$Res>? get color;

}
/// @nodoc
class __$IdentityFormCopyWithImpl<$Res>
    implements _$IdentityFormCopyWith<$Res> {
  __$IdentityFormCopyWithImpl(this._self, this._then);

  final _IdentityForm _self;
  final $Res Function(_IdentityForm) _then;

/// Create a copy of IdentityForm
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? identity = null,Object? draft = null,Object? color = freezed,Object? colorChecking = null,}) {
  return _then(_IdentityForm(
identity: null == identity ? _self.identity : identity // ignore: cast_nullable_to_non_nullable
as SalonIdentity,draft: null == draft ? _self.draft : draft // ignore: cast_nullable_to_non_nullable
as IdentityDraft,color: freezed == color ? _self.color : color // ignore: cast_nullable_to_non_nullable
as ColorSuggestion?,colorChecking: null == colorChecking ? _self.colorChecking : colorChecking // ignore: cast_nullable_to_non_nullable
as bool,
  ));
}

/// Create a copy of IdentityForm
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$SalonIdentityCopyWith<$Res> get identity {
  
  return $SalonIdentityCopyWith<$Res>(_self.identity, (value) {
    return _then(_self.copyWith(identity: value));
  });
}/// Create a copy of IdentityForm
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$IdentityDraftCopyWith<$Res> get draft {
  
  return $IdentityDraftCopyWith<$Res>(_self.draft, (value) {
    return _then(_self.copyWith(draft: value));
  });
}/// Create a copy of IdentityForm
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$ColorSuggestionCopyWith<$Res>? get color {
    if (_self.color == null) {
    return null;
  }

  return $ColorSuggestionCopyWith<$Res>(_self.color!, (value) {
    return _then(_self.copyWith(color: value));
  });
}
}

/// @nodoc
mixin _$IdentityState {





@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is IdentityState);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
    return 'IdentityState()';
}


}

/// @nodoc
class $IdentityStateCopyWith<$Res>  {
$IdentityStateCopyWith(IdentityState _, $Res Function(IdentityState) __);
}


/// Adds pattern-matching-related methods to [IdentityState].
extension IdentityStatePatterns on IdentityState {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>({TResult Function( IdentityLoading value)?  loading,TResult Function( IdentityFailure value)?  failure,TResult Function( IdentityEditing value)?  editing,TResult Function( IdentitySaving value)?  saving,required TResult orElse(),}){
final _that = this;
switch (_that) {
case IdentityLoading() when loading != null:
return loading(_that);case IdentityFailure() when failure != null:
return failure(_that);case IdentityEditing() when editing != null:
return editing(_that);case IdentitySaving() when saving != null:
return saving(_that);case _:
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

@optionalTypeArgs TResult map<TResult extends Object?>({required TResult Function( IdentityLoading value)  loading,required TResult Function( IdentityFailure value)  failure,required TResult Function( IdentityEditing value)  editing,required TResult Function( IdentitySaving value)  saving,}){
final _that = this;
switch (_that) {
case IdentityLoading():
return loading(_that);case IdentityFailure():
return failure(_that);case IdentityEditing():
return editing(_that);case IdentitySaving():
return saving(_that);}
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>({TResult? Function( IdentityLoading value)?  loading,TResult? Function( IdentityFailure value)?  failure,TResult? Function( IdentityEditing value)?  editing,TResult? Function( IdentitySaving value)?  saving,}){
final _that = this;
switch (_that) {
case IdentityLoading() when loading != null:
return loading(_that);case IdentityFailure() when failure != null:
return failure(_that);case IdentityEditing() when editing != null:
return editing(_that);case IdentitySaving() when saving != null:
return saving(_that);case _:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>({TResult Function()?  loading,TResult Function( AppFailure failure)?  failure,TResult Function( IdentityForm form,  Map<IdentityField, String> errors,  AppFailure? failure,  bool saved)?  editing,TResult Function( IdentityForm form)?  saving,required TResult orElse(),}) {final _that = this;
switch (_that) {
case IdentityLoading() when loading != null:
return loading();case IdentityFailure() when failure != null:
return failure(_that.failure);case IdentityEditing() when editing != null:
return editing(_that.form,_that.errors,_that.failure,_that.saved);case IdentitySaving() when saving != null:
return saving(_that.form);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>({required TResult Function()  loading,required TResult Function( AppFailure failure)  failure,required TResult Function( IdentityForm form,  Map<IdentityField, String> errors,  AppFailure? failure,  bool saved)  editing,required TResult Function( IdentityForm form)  saving,}) {final _that = this;
switch (_that) {
case IdentityLoading():
return loading();case IdentityFailure():
return failure(_that.failure);case IdentityEditing():
return editing(_that.form,_that.errors,_that.failure,_that.saved);case IdentitySaving():
return saving(_that.form);}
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>({TResult? Function()?  loading,TResult? Function( AppFailure failure)?  failure,TResult? Function( IdentityForm form,  Map<IdentityField, String> errors,  AppFailure? failure,  bool saved)?  editing,TResult? Function( IdentityForm form)?  saving,}) {final _that = this;
switch (_that) {
case IdentityLoading() when loading != null:
return loading();case IdentityFailure() when failure != null:
return failure(_that.failure);case IdentityEditing() when editing != null:
return editing(_that.form,_that.errors,_that.failure,_that.saved);case IdentitySaving() when saving != null:
return saving(_that.form);case _:
  return null;

}
}

}

/// @nodoc


class IdentityLoading implements IdentityState {
  const IdentityLoading();
  






@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is IdentityLoading);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
    return 'IdentityState.loading()';
}


}




/// @nodoc


class IdentityFailure implements IdentityState {
  const IdentityFailure(this.failure);
  

 final  AppFailure failure;

/// Create a copy of IdentityState
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$IdentityFailureCopyWith<IdentityFailure> get copyWith => _$IdentityFailureCopyWithImpl<IdentityFailure>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is IdentityFailure&&(identical(other.failure, failure) || other.failure == failure));
}


@override
int get hashCode {
    return Object.hash(runtimeType,failure);
}

@override
String toString() {
    return 'IdentityState.failure(failure: $failure)';
}


}

/// @nodoc
abstract mixin class $IdentityFailureCopyWith<$Res> implements $IdentityStateCopyWith<$Res> {
  factory $IdentityFailureCopyWith(IdentityFailure value, $Res Function(IdentityFailure) _then) = _$IdentityFailureCopyWithImpl;
@useResult
$Res call({
 AppFailure failure
});




}
/// @nodoc
class _$IdentityFailureCopyWithImpl<$Res>
    implements $IdentityFailureCopyWith<$Res> {
  _$IdentityFailureCopyWithImpl(this._self, this._then);

  final IdentityFailure _self;
  final $Res Function(IdentityFailure) _then;

/// Create a copy of IdentityState
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? failure = null,}) {
  return _then(IdentityFailure(
null == failure ? _self.failure : failure // ignore: cast_nullable_to_non_nullable
as AppFailure,
  ));
}


}

/// @nodoc


class IdentityEditing implements IdentityState {
  const IdentityEditing(this.form, { Map<IdentityField, String> errors = const {}, this.failure, this.saved = false}): _errors = errors;
  

 final  IdentityForm form;
 final  Map<IdentityField, String> _errors;
@JsonKey() Map<IdentityField, String> get errors {
  if (_errors is EqualUnmodifiableMapView) return _errors;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableMapView(_errors);
}

 final  AppFailure? failure;
@JsonKey() final  bool saved;

/// Create a copy of IdentityState
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$IdentityEditingCopyWith<IdentityEditing> get copyWith => _$IdentityEditingCopyWithImpl<IdentityEditing>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is IdentityEditing&&(identical(other.form, form) || other.form == form)&&const DeepCollectionEquality().equals(other.errors, _errors)&&(identical(other.failure, failure) || other.failure == failure)&&(identical(other.saved, saved) || other.saved == saved));
}


@override
int get hashCode {
    return Object.hash(runtimeType,form,const DeepCollectionEquality().hash(_errors),failure,saved);
}

@override
String toString() {
    return 'IdentityState.editing(form: $form, errors: $errors, failure: $failure, saved: $saved)';
}


}

/// @nodoc
abstract mixin class $IdentityEditingCopyWith<$Res> implements $IdentityStateCopyWith<$Res> {
  factory $IdentityEditingCopyWith(IdentityEditing value, $Res Function(IdentityEditing) _then) = _$IdentityEditingCopyWithImpl;
@useResult
$Res call({
 IdentityForm form, Map<IdentityField, String> errors, AppFailure? failure, bool saved
});


$IdentityFormCopyWith<$Res> get form;

}
/// @nodoc
class _$IdentityEditingCopyWithImpl<$Res>
    implements $IdentityEditingCopyWith<$Res> {
  _$IdentityEditingCopyWithImpl(this._self, this._then);

  final IdentityEditing _self;
  final $Res Function(IdentityEditing) _then;

/// Create a copy of IdentityState
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? form = null,Object? errors = null,Object? failure = freezed,Object? saved = null,}) {
  return _then(IdentityEditing(
null == form ? _self.form : form // ignore: cast_nullable_to_non_nullable
as IdentityForm,errors: null == errors ? _self._errors : errors // ignore: cast_nullable_to_non_nullable
as Map<IdentityField, String>,failure: freezed == failure ? _self.failure : failure // ignore: cast_nullable_to_non_nullable
as AppFailure?,saved: null == saved ? _self.saved : saved // ignore: cast_nullable_to_non_nullable
as bool,
  ));
}

/// Create a copy of IdentityState
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$IdentityFormCopyWith<$Res> get form {
  
  return $IdentityFormCopyWith<$Res>(_self.form, (value) {
    return _then(_self.copyWith(form: value));
  });
}
}

/// @nodoc


class IdentitySaving implements IdentityState {
  const IdentitySaving(this.form);
  

 final  IdentityForm form;

/// Create a copy of IdentityState
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$IdentitySavingCopyWith<IdentitySaving> get copyWith => _$IdentitySavingCopyWithImpl<IdentitySaving>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is IdentitySaving&&(identical(other.form, form) || other.form == form));
}


@override
int get hashCode {
    return Object.hash(runtimeType,form);
}

@override
String toString() {
    return 'IdentityState.saving(form: $form)';
}


}

/// @nodoc
abstract mixin class $IdentitySavingCopyWith<$Res> implements $IdentityStateCopyWith<$Res> {
  factory $IdentitySavingCopyWith(IdentitySaving value, $Res Function(IdentitySaving) _then) = _$IdentitySavingCopyWithImpl;
@useResult
$Res call({
 IdentityForm form
});


$IdentityFormCopyWith<$Res> get form;

}
/// @nodoc
class _$IdentitySavingCopyWithImpl<$Res>
    implements $IdentitySavingCopyWith<$Res> {
  _$IdentitySavingCopyWithImpl(this._self, this._then);

  final IdentitySaving _self;
  final $Res Function(IdentitySaving) _then;

/// Create a copy of IdentityState
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? form = null,}) {
  return _then(IdentitySaving(
null == form ? _self.form : form // ignore: cast_nullable_to_non_nullable
as IdentityForm,
  ));
}

/// Create a copy of IdentityState
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$IdentityFormCopyWith<$Res> get form {
  
  return $IdentityFormCopyWith<$Res>(_self.form, (value) {
    return _then(_self.copyWith(form: value));
  });
}
}

// dart format on
