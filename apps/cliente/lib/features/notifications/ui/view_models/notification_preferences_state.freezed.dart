// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'notification_preferences_state.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$NotificationPreferencesState {





@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is NotificationPreferencesState);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
    return 'NotificationPreferencesState()';
}


}

/// @nodoc
class $NotificationPreferencesStateCopyWith<$Res>  {
$NotificationPreferencesStateCopyWith(NotificationPreferencesState _, $Res Function(NotificationPreferencesState) __);
}


/// Adds pattern-matching-related methods to [NotificationPreferencesState].
extension NotificationPreferencesStatePatterns on NotificationPreferencesState {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>({TResult Function( NotificationPreferencesInitial value)?  initial,TResult Function( NotificationPreferencesLoading value)?  loading,TResult Function( NotificationPreferencesSuccess value)?  success,TResult Function( NotificationPreferencesFailure value)?  failure,required TResult orElse(),}){
final _that = this;
switch (_that) {
case NotificationPreferencesInitial() when initial != null:
return initial(_that);case NotificationPreferencesLoading() when loading != null:
return loading(_that);case NotificationPreferencesSuccess() when success != null:
return success(_that);case NotificationPreferencesFailure() when failure != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>({required TResult Function( NotificationPreferencesInitial value)  initial,required TResult Function( NotificationPreferencesLoading value)  loading,required TResult Function( NotificationPreferencesSuccess value)  success,required TResult Function( NotificationPreferencesFailure value)  failure,}){
final _that = this;
switch (_that) {
case NotificationPreferencesInitial():
return initial(_that);case NotificationPreferencesLoading():
return loading(_that);case NotificationPreferencesSuccess():
return success(_that);case NotificationPreferencesFailure():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>({TResult? Function( NotificationPreferencesInitial value)?  initial,TResult? Function( NotificationPreferencesLoading value)?  loading,TResult? Function( NotificationPreferencesSuccess value)?  success,TResult? Function( NotificationPreferencesFailure value)?  failure,}){
final _that = this;
switch (_that) {
case NotificationPreferencesInitial() when initial != null:
return initial(_that);case NotificationPreferencesLoading() when loading != null:
return loading(_that);case NotificationPreferencesSuccess() when success != null:
return success(_that);case NotificationPreferencesFailure() when failure != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>({TResult Function()?  initial,TResult Function()?  loading,TResult Function( NotificationPreferences preferences,  bool showsPush,  bool showsEmail,  bool offOnDevice,  Set<PreferenceKey> saving,  bool savingLead,  AppFailure? saveFailure,  bool settingsFailed,  NotificationChannels activeChannels)?  success,TResult Function( AppFailure failure)?  failure,required TResult orElse(),}) {final _that = this;
switch (_that) {
case NotificationPreferencesInitial() when initial != null:
return initial();case NotificationPreferencesLoading() when loading != null:
return loading();case NotificationPreferencesSuccess() when success != null:
return success(_that.preferences,_that.showsPush,_that.showsEmail,_that.offOnDevice,_that.saving,_that.savingLead,_that.saveFailure,_that.settingsFailed,_that.activeChannels);case NotificationPreferencesFailure() when failure != null:
return failure(_that.failure);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>({required TResult Function()  initial,required TResult Function()  loading,required TResult Function( NotificationPreferences preferences,  bool showsPush,  bool showsEmail,  bool offOnDevice,  Set<PreferenceKey> saving,  bool savingLead,  AppFailure? saveFailure,  bool settingsFailed,  NotificationChannels activeChannels)  success,required TResult Function( AppFailure failure)  failure,}) {final _that = this;
switch (_that) {
case NotificationPreferencesInitial():
return initial();case NotificationPreferencesLoading():
return loading();case NotificationPreferencesSuccess():
return success(_that.preferences,_that.showsPush,_that.showsEmail,_that.offOnDevice,_that.saving,_that.savingLead,_that.saveFailure,_that.settingsFailed,_that.activeChannels);case NotificationPreferencesFailure():
return failure(_that.failure);}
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>({TResult? Function()?  initial,TResult? Function()?  loading,TResult? Function( NotificationPreferences preferences,  bool showsPush,  bool showsEmail,  bool offOnDevice,  Set<PreferenceKey> saving,  bool savingLead,  AppFailure? saveFailure,  bool settingsFailed,  NotificationChannels activeChannels)?  success,TResult? Function( AppFailure failure)?  failure,}) {final _that = this;
switch (_that) {
case NotificationPreferencesInitial() when initial != null:
return initial();case NotificationPreferencesLoading() when loading != null:
return loading();case NotificationPreferencesSuccess() when success != null:
return success(_that.preferences,_that.showsPush,_that.showsEmail,_that.offOnDevice,_that.saving,_that.savingLead,_that.saveFailure,_that.settingsFailed,_that.activeChannels);case NotificationPreferencesFailure() when failure != null:
return failure(_that.failure);case _:
  return null;

}
}

}

/// @nodoc


class NotificationPreferencesInitial implements NotificationPreferencesState {
  const NotificationPreferencesInitial();
  






@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is NotificationPreferencesInitial);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
    return 'NotificationPreferencesState.initial()';
}


}




/// @nodoc


class NotificationPreferencesLoading implements NotificationPreferencesState {
  const NotificationPreferencesLoading();
  






@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is NotificationPreferencesLoading);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
    return 'NotificationPreferencesState.loading()';
}


}




/// @nodoc


class NotificationPreferencesSuccess implements NotificationPreferencesState {
  const NotificationPreferencesSuccess(this.preferences, {this.showsPush = false, this.showsEmail = false, this.offOnDevice = false,  Set<PreferenceKey> saving = const <PreferenceKey>{}, this.savingLead = false, this.saveFailure, this.settingsFailed = false, this.activeChannels = const NotificationChannels()}): _saving = saving;
  

 final  NotificationPreferences preferences;
/// "Notificação do app" shows: Android with push in the build and the
/// channel turned on by Horélia (FR-030, FR-018).
@JsonKey() final  bool showsPush;
/// "E-mail" shows: the channel turned on by Horélia.
@JsonKey() final  bool showsEmail;
/// The notifications are off on this phone: "Notificação do app" shows
/// off, with the notice and "Abrir ajustes" (FR-016).
@JsonKey() final  bool offOnDevice;
/// The switches being saved now: each one stays locked until its
/// answer, and the screen does not close (flow rule 13).
 final  Set<PreferenceKey> _saving;
/// The switches being saved now: each one stays locked until its
/// answer, and the screen does not close (flow rule 13).
@JsonKey() Set<PreferenceKey> get saving {
  if (_saving is EqualUnmodifiableSetView) return _saving;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableSetView(_saving);
}

/// The lead of the reminder is being saved.
@JsonKey() final  bool savingLead;
/// Set when the last change could not be saved and went back (FR-034).
 final  AppFailure? saveFailure;
/// "Abrir ajustes" could not open the settings of the phone.
@JsonKey() final  bool settingsFailed;
/// The channels she really gets her notices by now, for the sheet of
/// the lead of the reminder (FR-037).
@JsonKey() final  NotificationChannels activeChannels;

/// Create a copy of NotificationPreferencesState
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$NotificationPreferencesSuccessCopyWith<NotificationPreferencesSuccess> get copyWith => _$NotificationPreferencesSuccessCopyWithImpl<NotificationPreferencesSuccess>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is NotificationPreferencesSuccess&&(identical(other.preferences, preferences) || other.preferences == preferences)&&(identical(other.showsPush, showsPush) || other.showsPush == showsPush)&&(identical(other.showsEmail, showsEmail) || other.showsEmail == showsEmail)&&(identical(other.offOnDevice, offOnDevice) || other.offOnDevice == offOnDevice)&&const DeepCollectionEquality().equals(other.saving, _saving)&&(identical(other.savingLead, savingLead) || other.savingLead == savingLead)&&(identical(other.saveFailure, saveFailure) || other.saveFailure == saveFailure)&&(identical(other.settingsFailed, settingsFailed) || other.settingsFailed == settingsFailed)&&(identical(other.activeChannels, activeChannels) || other.activeChannels == activeChannels));
}


@override
int get hashCode {
    return Object.hash(runtimeType,preferences,showsPush,showsEmail,offOnDevice,const DeepCollectionEquality().hash(_saving),savingLead,saveFailure,settingsFailed,activeChannels);
}

@override
String toString() {
    return 'NotificationPreferencesState.success(preferences: $preferences, showsPush: $showsPush, showsEmail: $showsEmail, offOnDevice: $offOnDevice, saving: $saving, savingLead: $savingLead, saveFailure: $saveFailure, settingsFailed: $settingsFailed, activeChannels: $activeChannels)';
}


}

/// @nodoc
abstract mixin class $NotificationPreferencesSuccessCopyWith<$Res> implements $NotificationPreferencesStateCopyWith<$Res> {
  factory $NotificationPreferencesSuccessCopyWith(NotificationPreferencesSuccess value, $Res Function(NotificationPreferencesSuccess) _then) = _$NotificationPreferencesSuccessCopyWithImpl;
@useResult
$Res call({
 NotificationPreferences preferences, bool showsPush, bool showsEmail, bool offOnDevice, Set<PreferenceKey> saving, bool savingLead, AppFailure? saveFailure, bool settingsFailed, NotificationChannels activeChannels
});


$NotificationPreferencesCopyWith<$Res> get preferences;$NotificationChannelsCopyWith<$Res> get activeChannels;

}
/// @nodoc
class _$NotificationPreferencesSuccessCopyWithImpl<$Res>
    implements $NotificationPreferencesSuccessCopyWith<$Res> {
  _$NotificationPreferencesSuccessCopyWithImpl(this._self, this._then);

  final NotificationPreferencesSuccess _self;
  final $Res Function(NotificationPreferencesSuccess) _then;

/// Create a copy of NotificationPreferencesState
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? preferences = null,Object? showsPush = null,Object? showsEmail = null,Object? offOnDevice = null,Object? saving = null,Object? savingLead = null,Object? saveFailure = freezed,Object? settingsFailed = null,Object? activeChannels = null,}) {
  return _then(NotificationPreferencesSuccess(
null == preferences ? _self.preferences : preferences // ignore: cast_nullable_to_non_nullable
as NotificationPreferences,showsPush: null == showsPush ? _self.showsPush : showsPush // ignore: cast_nullable_to_non_nullable
as bool,showsEmail: null == showsEmail ? _self.showsEmail : showsEmail // ignore: cast_nullable_to_non_nullable
as bool,offOnDevice: null == offOnDevice ? _self.offOnDevice : offOnDevice // ignore: cast_nullable_to_non_nullable
as bool,saving: null == saving ? _self._saving : saving // ignore: cast_nullable_to_non_nullable
as Set<PreferenceKey>,savingLead: null == savingLead ? _self.savingLead : savingLead // ignore: cast_nullable_to_non_nullable
as bool,saveFailure: freezed == saveFailure ? _self.saveFailure : saveFailure // ignore: cast_nullable_to_non_nullable
as AppFailure?,settingsFailed: null == settingsFailed ? _self.settingsFailed : settingsFailed // ignore: cast_nullable_to_non_nullable
as bool,activeChannels: null == activeChannels ? _self.activeChannels : activeChannels // ignore: cast_nullable_to_non_nullable
as NotificationChannels,
  ));
}

/// Create a copy of NotificationPreferencesState
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$NotificationPreferencesCopyWith<$Res> get preferences {
  
  return $NotificationPreferencesCopyWith<$Res>(_self.preferences, (value) {
    return _then(_self.copyWith(preferences: value));
  });
}/// Create a copy of NotificationPreferencesState
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$NotificationChannelsCopyWith<$Res> get activeChannels {
  
  return $NotificationChannelsCopyWith<$Res>(_self.activeChannels, (value) {
    return _then(_self.copyWith(activeChannels: value));
  });
}
}

/// @nodoc


class NotificationPreferencesFailure implements NotificationPreferencesState {
  const NotificationPreferencesFailure(this.failure);
  

 final  AppFailure failure;

/// Create a copy of NotificationPreferencesState
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$NotificationPreferencesFailureCopyWith<NotificationPreferencesFailure> get copyWith => _$NotificationPreferencesFailureCopyWithImpl<NotificationPreferencesFailure>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is NotificationPreferencesFailure&&(identical(other.failure, failure) || other.failure == failure));
}


@override
int get hashCode {
    return Object.hash(runtimeType,failure);
}

@override
String toString() {
    return 'NotificationPreferencesState.failure(failure: $failure)';
}


}

/// @nodoc
abstract mixin class $NotificationPreferencesFailureCopyWith<$Res> implements $NotificationPreferencesStateCopyWith<$Res> {
  factory $NotificationPreferencesFailureCopyWith(NotificationPreferencesFailure value, $Res Function(NotificationPreferencesFailure) _then) = _$NotificationPreferencesFailureCopyWithImpl;
@useResult
$Res call({
 AppFailure failure
});




}
/// @nodoc
class _$NotificationPreferencesFailureCopyWithImpl<$Res>
    implements $NotificationPreferencesFailureCopyWith<$Res> {
  _$NotificationPreferencesFailureCopyWithImpl(this._self, this._then);

  final NotificationPreferencesFailure _self;
  final $Res Function(NotificationPreferencesFailure) _then;

/// Create a copy of NotificationPreferencesState
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? failure = null,}) {
  return _then(NotificationPreferencesFailure(
null == failure ? _self.failure : failure // ignore: cast_nullable_to_non_nullable
as AppFailure,
  ));
}


}

// dart format on
