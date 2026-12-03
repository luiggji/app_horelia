// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'service_form_state.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$ServiceForm {

 SalonServices get services; ServiceDraft get draft; ServiceDraft get initial; SalonService? get saved; List<Niche> get niches; List<ServiceType> get types; bool get typesLoading; List<ServiceStaff> get team;
/// Create a copy of ServiceForm
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$ServiceFormCopyWith<ServiceForm> get copyWith => _$ServiceFormCopyWithImpl<ServiceForm>(this as ServiceForm, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as ServiceForm;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is ServiceForm&&(identical(other.services, _this.services) || other.services == _this.services)&&(identical(other.draft, _this.draft) || other.draft == _this.draft)&&(identical(other.initial, _this.initial) || other.initial == _this.initial)&&(identical(other.saved, _this.saved) || other.saved == _this.saved)&&const DeepCollectionEquality().equals(other.niches, _this.niches)&&const DeepCollectionEquality().equals(other.types, _this.types)&&(identical(other.typesLoading, _this.typesLoading) || other.typesLoading == _this.typesLoading)&&const DeepCollectionEquality().equals(other.team, _this.team));
}


@override
int get hashCode {
  final _this = this as ServiceForm;
  return Object.hash(runtimeType,_this.services,_this.draft,_this.initial,_this.saved,const DeepCollectionEquality().hash(_this.niches),const DeepCollectionEquality().hash(_this.types),_this.typesLoading,const DeepCollectionEquality().hash(_this.team));
}

@override
String toString() {
  final _this = this as ServiceForm;
  return 'ServiceForm(services: ${_this.services}, draft: ${_this.draft}, initial: ${_this.initial}, saved: ${_this.saved}, niches: ${_this.niches}, types: ${_this.types}, typesLoading: ${_this.typesLoading}, team: ${_this.team})';
}


}

/// @nodoc
abstract mixin class $ServiceFormCopyWith<$Res>  {
  factory $ServiceFormCopyWith(ServiceForm value, $Res Function(ServiceForm) _then) = _$ServiceFormCopyWithImpl;
@useResult
$Res call({
 SalonServices services, ServiceDraft draft, ServiceDraft initial, SalonService? saved, List<Niche> niches, List<ServiceType> types, bool typesLoading, List<ServiceStaff> team
});




}
/// @nodoc
class _$ServiceFormCopyWithImpl<$Res>
    implements $ServiceFormCopyWith<$Res> {
  _$ServiceFormCopyWithImpl(this._self, this._then);

  final ServiceForm _self;
  final $Res Function(ServiceForm) _then;

/// Create a copy of ServiceForm
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? services = null,Object? draft = null,Object? initial = null,Object? saved = freezed,Object? niches = null,Object? types = null,Object? typesLoading = null,Object? team = null,}) {
  return _then(ServiceForm(
services: null == services ? _self.services : services // ignore: cast_nullable_to_non_nullable
as SalonServices,draft: null == draft ? _self.draft : draft // ignore: cast_nullable_to_non_nullable
as ServiceDraft,initial: null == initial ? _self.initial : initial // ignore: cast_nullable_to_non_nullable
as ServiceDraft,saved: freezed == saved ? _self.saved : saved // ignore: cast_nullable_to_non_nullable
as SalonService?,niches: null == niches ? _self.niches : niches // ignore: cast_nullable_to_non_nullable
as List<Niche>,types: null == types ? _self.types : types // ignore: cast_nullable_to_non_nullable
as List<ServiceType>,typesLoading: null == typesLoading ? _self.typesLoading : typesLoading // ignore: cast_nullable_to_non_nullable
as bool,team: null == team ? _self.team : team // ignore: cast_nullable_to_non_nullable
as List<ServiceStaff>,
  ));
}

}


/// Adds pattern-matching-related methods to [ServiceForm].
extension ServiceFormPatterns on ServiceForm {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _ServiceForm value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _ServiceForm() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _ServiceForm value)  $default,){
final _that = this;
switch (_that) {
case _ServiceForm():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _ServiceForm value)?  $default,){
final _that = this;
switch (_that) {
case _ServiceForm() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( SalonServices services,  ServiceDraft draft,  ServiceDraft initial,  SalonService? saved,  List<Niche> niches,  List<ServiceType> types,  bool typesLoading,  List<ServiceStaff> team)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _ServiceForm() when $default != null:
return $default(_that.services,_that.draft,_that.initial,_that.saved,_that.niches,_that.types,_that.typesLoading,_that.team);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( SalonServices services,  ServiceDraft draft,  ServiceDraft initial,  SalonService? saved,  List<Niche> niches,  List<ServiceType> types,  bool typesLoading,  List<ServiceStaff> team)  $default,) {final _that = this;
switch (_that) {
case _ServiceForm():
return $default(_that.services,_that.draft,_that.initial,_that.saved,_that.niches,_that.types,_that.typesLoading,_that.team);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( SalonServices services,  ServiceDraft draft,  ServiceDraft initial,  SalonService? saved,  List<Niche> niches,  List<ServiceType> types,  bool typesLoading,  List<ServiceStaff> team)?  $default,) {final _that = this;
switch (_that) {
case _ServiceForm() when $default != null:
return $default(_that.services,_that.draft,_that.initial,_that.saved,_that.niches,_that.types,_that.typesLoading,_that.team);case _:
  return null;

}
}

}

/// @nodoc


class _ServiceForm extends ServiceForm {
  const _ServiceForm({required this.services, required this.draft, required this.initial, this.saved,  List<Niche> niches = const [],  List<ServiceType> types = const [], this.typesLoading = false,  List<ServiceStaff> team = const []}): _niches = niches,_types = types,_team = team,super._();
  

@override final  SalonServices services;
@override final  ServiceDraft draft;
@override final  ServiceDraft initial;
@override final  SalonService? saved;
 final  List<Niche> _niches;
@override@JsonKey() List<Niche> get niches {
  if (_niches is EqualUnmodifiableListView) return _niches;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_niches);
}

 final  List<ServiceType> _types;
@override@JsonKey() List<ServiceType> get types {
  if (_types is EqualUnmodifiableListView) return _types;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_types);
}

@override@JsonKey() final  bool typesLoading;
 final  List<ServiceStaff> _team;
@override@JsonKey() List<ServiceStaff> get team {
  if (_team is EqualUnmodifiableListView) return _team;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_team);
}


/// Create a copy of ServiceForm
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$ServiceFormCopyWith<_ServiceForm> get copyWith => __$ServiceFormCopyWithImpl<_ServiceForm>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _ServiceForm&&(identical(other.services, services) || other.services == services)&&(identical(other.draft, draft) || other.draft == draft)&&(identical(other.initial, initial) || other.initial == initial)&&(identical(other.saved, saved) || other.saved == saved)&&const DeepCollectionEquality().equals(other.niches, _niches)&&const DeepCollectionEquality().equals(other.types, _types)&&(identical(other.typesLoading, typesLoading) || other.typesLoading == typesLoading)&&const DeepCollectionEquality().equals(other.team, _team));
}


@override
int get hashCode {
    return Object.hash(runtimeType,services,draft,initial,saved,const DeepCollectionEquality().hash(_niches),const DeepCollectionEquality().hash(_types),typesLoading,const DeepCollectionEquality().hash(_team));
}

@override
String toString() {
    return 'ServiceForm(services: $services, draft: $draft, initial: $initial, saved: $saved, niches: $niches, types: $types, typesLoading: $typesLoading, team: $team)';
}


}

/// @nodoc
abstract mixin class _$ServiceFormCopyWith<$Res> implements $ServiceFormCopyWith<$Res> {
  factory _$ServiceFormCopyWith(_ServiceForm value, $Res Function(_ServiceForm) _then) = __$ServiceFormCopyWithImpl;
@override @useResult
$Res call({
 SalonServices services, ServiceDraft draft, ServiceDraft initial, SalonService? saved, List<Niche> niches, List<ServiceType> types, bool typesLoading, List<ServiceStaff> team
});




}
/// @nodoc
class __$ServiceFormCopyWithImpl<$Res>
    implements _$ServiceFormCopyWith<$Res> {
  __$ServiceFormCopyWithImpl(this._self, this._then);

  final _ServiceForm _self;
  final $Res Function(_ServiceForm) _then;

/// Create a copy of ServiceForm
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? services = null,Object? draft = null,Object? initial = null,Object? saved = freezed,Object? niches = null,Object? types = null,Object? typesLoading = null,Object? team = null,}) {
  return _then(_ServiceForm(
services: null == services ? _self.services : services // ignore: cast_nullable_to_non_nullable
as SalonServices,draft: null == draft ? _self.draft : draft // ignore: cast_nullable_to_non_nullable
as ServiceDraft,initial: null == initial ? _self.initial : initial // ignore: cast_nullable_to_non_nullable
as ServiceDraft,saved: freezed == saved ? _self.saved : saved // ignore: cast_nullable_to_non_nullable
as SalonService?,niches: null == niches ? _self._niches : niches // ignore: cast_nullable_to_non_nullable
as List<Niche>,types: null == types ? _self._types : types // ignore: cast_nullable_to_non_nullable
as List<ServiceType>,typesLoading: null == typesLoading ? _self.typesLoading : typesLoading // ignore: cast_nullable_to_non_nullable
as bool,team: null == team ? _self._team : team // ignore: cast_nullable_to_non_nullable
as List<ServiceStaff>,
  ));
}


}

/// @nodoc
mixin _$ServiceFormState {





@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is ServiceFormState);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
    return 'ServiceFormState()';
}


}

/// @nodoc
class $ServiceFormStateCopyWith<$Res>  {
$ServiceFormStateCopyWith(ServiceFormState _, $Res Function(ServiceFormState) __);
}


/// Adds pattern-matching-related methods to [ServiceFormState].
extension ServiceFormStatePatterns on ServiceFormState {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>({TResult Function( ServiceFormLoading value)?  loading,TResult Function( ServiceFormFailure value)?  failure,TResult Function( ServiceFormNotAllowed value)?  notAllowed,TResult Function( ServiceFormEditing value)?  editing,TResult Function( ServiceFormSaving value)?  saving,TResult Function( ServiceFormSaved value)?  saved,TResult Function( ServiceFormDeleted value)?  deleted,required TResult orElse(),}){
final _that = this;
switch (_that) {
case ServiceFormLoading() when loading != null:
return loading(_that);case ServiceFormFailure() when failure != null:
return failure(_that);case ServiceFormNotAllowed() when notAllowed != null:
return notAllowed(_that);case ServiceFormEditing() when editing != null:
return editing(_that);case ServiceFormSaving() when saving != null:
return saving(_that);case ServiceFormSaved() when saved != null:
return saved(_that);case ServiceFormDeleted() when deleted != null:
return deleted(_that);case _:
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

@optionalTypeArgs TResult map<TResult extends Object?>({required TResult Function( ServiceFormLoading value)  loading,required TResult Function( ServiceFormFailure value)  failure,required TResult Function( ServiceFormNotAllowed value)  notAllowed,required TResult Function( ServiceFormEditing value)  editing,required TResult Function( ServiceFormSaving value)  saving,required TResult Function( ServiceFormSaved value)  saved,required TResult Function( ServiceFormDeleted value)  deleted,}){
final _that = this;
switch (_that) {
case ServiceFormLoading():
return loading(_that);case ServiceFormFailure():
return failure(_that);case ServiceFormNotAllowed():
return notAllowed(_that);case ServiceFormEditing():
return editing(_that);case ServiceFormSaving():
return saving(_that);case ServiceFormSaved():
return saved(_that);case ServiceFormDeleted():
return deleted(_that);}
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>({TResult? Function( ServiceFormLoading value)?  loading,TResult? Function( ServiceFormFailure value)?  failure,TResult? Function( ServiceFormNotAllowed value)?  notAllowed,TResult? Function( ServiceFormEditing value)?  editing,TResult? Function( ServiceFormSaving value)?  saving,TResult? Function( ServiceFormSaved value)?  saved,TResult? Function( ServiceFormDeleted value)?  deleted,}){
final _that = this;
switch (_that) {
case ServiceFormLoading() when loading != null:
return loading(_that);case ServiceFormFailure() when failure != null:
return failure(_that);case ServiceFormNotAllowed() when notAllowed != null:
return notAllowed(_that);case ServiceFormEditing() when editing != null:
return editing(_that);case ServiceFormSaving() when saving != null:
return saving(_that);case ServiceFormSaved() when saved != null:
return saved(_that);case ServiceFormDeleted() when deleted != null:
return deleted(_that);case _:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>({TResult Function()?  loading,TResult Function( AppFailure failure)?  failure,TResult Function()?  notAllowed,TResult Function( ServiceForm form,  Map<ServiceField, String> errors,  AppFailure? failure)?  editing,TResult Function( ServiceForm form)?  saving,TResult Function( String serviceId,  bool created)?  saved,TResult Function()?  deleted,required TResult orElse(),}) {final _that = this;
switch (_that) {
case ServiceFormLoading() when loading != null:
return loading();case ServiceFormFailure() when failure != null:
return failure(_that.failure);case ServiceFormNotAllowed() when notAllowed != null:
return notAllowed();case ServiceFormEditing() when editing != null:
return editing(_that.form,_that.errors,_that.failure);case ServiceFormSaving() when saving != null:
return saving(_that.form);case ServiceFormSaved() when saved != null:
return saved(_that.serviceId,_that.created);case ServiceFormDeleted() when deleted != null:
return deleted();case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>({required TResult Function()  loading,required TResult Function( AppFailure failure)  failure,required TResult Function()  notAllowed,required TResult Function( ServiceForm form,  Map<ServiceField, String> errors,  AppFailure? failure)  editing,required TResult Function( ServiceForm form)  saving,required TResult Function( String serviceId,  bool created)  saved,required TResult Function()  deleted,}) {final _that = this;
switch (_that) {
case ServiceFormLoading():
return loading();case ServiceFormFailure():
return failure(_that.failure);case ServiceFormNotAllowed():
return notAllowed();case ServiceFormEditing():
return editing(_that.form,_that.errors,_that.failure);case ServiceFormSaving():
return saving(_that.form);case ServiceFormSaved():
return saved(_that.serviceId,_that.created);case ServiceFormDeleted():
return deleted();}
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>({TResult? Function()?  loading,TResult? Function( AppFailure failure)?  failure,TResult? Function()?  notAllowed,TResult? Function( ServiceForm form,  Map<ServiceField, String> errors,  AppFailure? failure)?  editing,TResult? Function( ServiceForm form)?  saving,TResult? Function( String serviceId,  bool created)?  saved,TResult? Function()?  deleted,}) {final _that = this;
switch (_that) {
case ServiceFormLoading() when loading != null:
return loading();case ServiceFormFailure() when failure != null:
return failure(_that.failure);case ServiceFormNotAllowed() when notAllowed != null:
return notAllowed();case ServiceFormEditing() when editing != null:
return editing(_that.form,_that.errors,_that.failure);case ServiceFormSaving() when saving != null:
return saving(_that.form);case ServiceFormSaved() when saved != null:
return saved(_that.serviceId,_that.created);case ServiceFormDeleted() when deleted != null:
return deleted();case _:
  return null;

}
}

}

/// @nodoc


class ServiceFormLoading implements ServiceFormState {
  const ServiceFormLoading();
  






@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is ServiceFormLoading);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
    return 'ServiceFormState.loading()';
}


}




/// @nodoc


class ServiceFormFailure implements ServiceFormState {
  const ServiceFormFailure(this.failure);
  

 final  AppFailure failure;

/// Create a copy of ServiceFormState
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$ServiceFormFailureCopyWith<ServiceFormFailure> get copyWith => _$ServiceFormFailureCopyWithImpl<ServiceFormFailure>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is ServiceFormFailure&&(identical(other.failure, failure) || other.failure == failure));
}


@override
int get hashCode {
    return Object.hash(runtimeType,failure);
}

@override
String toString() {
    return 'ServiceFormState.failure(failure: $failure)';
}


}

/// @nodoc
abstract mixin class $ServiceFormFailureCopyWith<$Res> implements $ServiceFormStateCopyWith<$Res> {
  factory $ServiceFormFailureCopyWith(ServiceFormFailure value, $Res Function(ServiceFormFailure) _then) = _$ServiceFormFailureCopyWithImpl;
@useResult
$Res call({
 AppFailure failure
});




}
/// @nodoc
class _$ServiceFormFailureCopyWithImpl<$Res>
    implements $ServiceFormFailureCopyWith<$Res> {
  _$ServiceFormFailureCopyWithImpl(this._self, this._then);

  final ServiceFormFailure _self;
  final $Res Function(ServiceFormFailure) _then;

/// Create a copy of ServiceFormState
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? failure = null,}) {
  return _then(ServiceFormFailure(
null == failure ? _self.failure : failure // ignore: cast_nullable_to_non_nullable
as AppFailure,
  ));
}


}

/// @nodoc


class ServiceFormNotAllowed implements ServiceFormState {
  const ServiceFormNotAllowed();
  






@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is ServiceFormNotAllowed);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
    return 'ServiceFormState.notAllowed()';
}


}




/// @nodoc


class ServiceFormEditing implements ServiceFormState {
  const ServiceFormEditing(this.form, { Map<ServiceField, String> errors = const {}, this.failure}): _errors = errors;
  

 final  ServiceForm form;
 final  Map<ServiceField, String> _errors;
@JsonKey() Map<ServiceField, String> get errors {
  if (_errors is EqualUnmodifiableMapView) return _errors;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableMapView(_errors);
}

 final  AppFailure? failure;

/// Create a copy of ServiceFormState
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$ServiceFormEditingCopyWith<ServiceFormEditing> get copyWith => _$ServiceFormEditingCopyWithImpl<ServiceFormEditing>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is ServiceFormEditing&&(identical(other.form, form) || other.form == form)&&const DeepCollectionEquality().equals(other.errors, _errors)&&(identical(other.failure, failure) || other.failure == failure));
}


@override
int get hashCode {
    return Object.hash(runtimeType,form,const DeepCollectionEquality().hash(_errors),failure);
}

@override
String toString() {
    return 'ServiceFormState.editing(form: $form, errors: $errors, failure: $failure)';
}


}

/// @nodoc
abstract mixin class $ServiceFormEditingCopyWith<$Res> implements $ServiceFormStateCopyWith<$Res> {
  factory $ServiceFormEditingCopyWith(ServiceFormEditing value, $Res Function(ServiceFormEditing) _then) = _$ServiceFormEditingCopyWithImpl;
@useResult
$Res call({
 ServiceForm form, Map<ServiceField, String> errors, AppFailure? failure
});


$ServiceFormCopyWith<$Res> get form;

}
/// @nodoc
class _$ServiceFormEditingCopyWithImpl<$Res>
    implements $ServiceFormEditingCopyWith<$Res> {
  _$ServiceFormEditingCopyWithImpl(this._self, this._then);

  final ServiceFormEditing _self;
  final $Res Function(ServiceFormEditing) _then;

/// Create a copy of ServiceFormState
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? form = null,Object? errors = null,Object? failure = freezed,}) {
  return _then(ServiceFormEditing(
null == form ? _self.form : form // ignore: cast_nullable_to_non_nullable
as ServiceForm,errors: null == errors ? _self._errors : errors // ignore: cast_nullable_to_non_nullable
as Map<ServiceField, String>,failure: freezed == failure ? _self.failure : failure // ignore: cast_nullable_to_non_nullable
as AppFailure?,
  ));
}

/// Create a copy of ServiceFormState
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$ServiceFormCopyWith<$Res> get form {
  
  return $ServiceFormCopyWith<$Res>(_self.form, (value) {
    return _then(_self.copyWith(form: value));
  });
}
}

/// @nodoc


class ServiceFormSaving implements ServiceFormState {
  const ServiceFormSaving(this.form);
  

 final  ServiceForm form;

/// Create a copy of ServiceFormState
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$ServiceFormSavingCopyWith<ServiceFormSaving> get copyWith => _$ServiceFormSavingCopyWithImpl<ServiceFormSaving>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is ServiceFormSaving&&(identical(other.form, form) || other.form == form));
}


@override
int get hashCode {
    return Object.hash(runtimeType,form);
}

@override
String toString() {
    return 'ServiceFormState.saving(form: $form)';
}


}

/// @nodoc
abstract mixin class $ServiceFormSavingCopyWith<$Res> implements $ServiceFormStateCopyWith<$Res> {
  factory $ServiceFormSavingCopyWith(ServiceFormSaving value, $Res Function(ServiceFormSaving) _then) = _$ServiceFormSavingCopyWithImpl;
@useResult
$Res call({
 ServiceForm form
});


$ServiceFormCopyWith<$Res> get form;

}
/// @nodoc
class _$ServiceFormSavingCopyWithImpl<$Res>
    implements $ServiceFormSavingCopyWith<$Res> {
  _$ServiceFormSavingCopyWithImpl(this._self, this._then);

  final ServiceFormSaving _self;
  final $Res Function(ServiceFormSaving) _then;

/// Create a copy of ServiceFormState
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? form = null,}) {
  return _then(ServiceFormSaving(
null == form ? _self.form : form // ignore: cast_nullable_to_non_nullable
as ServiceForm,
  ));
}

/// Create a copy of ServiceFormState
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$ServiceFormCopyWith<$Res> get form {
  
  return $ServiceFormCopyWith<$Res>(_self.form, (value) {
    return _then(_self.copyWith(form: value));
  });
}
}

/// @nodoc


class ServiceFormSaved implements ServiceFormState {
  const ServiceFormSaved({required this.serviceId, required this.created});
  

 final  String serviceId;
 final  bool created;

/// Create a copy of ServiceFormState
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$ServiceFormSavedCopyWith<ServiceFormSaved> get copyWith => _$ServiceFormSavedCopyWithImpl<ServiceFormSaved>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is ServiceFormSaved&&(identical(other.serviceId, serviceId) || other.serviceId == serviceId)&&(identical(other.created, created) || other.created == created));
}


@override
int get hashCode {
    return Object.hash(runtimeType,serviceId,created);
}

@override
String toString() {
    return 'ServiceFormState.saved(serviceId: $serviceId, created: $created)';
}


}

/// @nodoc
abstract mixin class $ServiceFormSavedCopyWith<$Res> implements $ServiceFormStateCopyWith<$Res> {
  factory $ServiceFormSavedCopyWith(ServiceFormSaved value, $Res Function(ServiceFormSaved) _then) = _$ServiceFormSavedCopyWithImpl;
@useResult
$Res call({
 String serviceId, bool created
});




}
/// @nodoc
class _$ServiceFormSavedCopyWithImpl<$Res>
    implements $ServiceFormSavedCopyWith<$Res> {
  _$ServiceFormSavedCopyWithImpl(this._self, this._then);

  final ServiceFormSaved _self;
  final $Res Function(ServiceFormSaved) _then;

/// Create a copy of ServiceFormState
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? serviceId = null,Object? created = null,}) {
  return _then(ServiceFormSaved(
serviceId: null == serviceId ? _self.serviceId : serviceId // ignore: cast_nullable_to_non_nullable
as String,created: null == created ? _self.created : created // ignore: cast_nullable_to_non_nullable
as bool,
  ));
}


}

/// @nodoc


class ServiceFormDeleted implements ServiceFormState {
  const ServiceFormDeleted();
  






@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is ServiceFormDeleted);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
    return 'ServiceFormState.deleted()';
}


}




// dart format on
