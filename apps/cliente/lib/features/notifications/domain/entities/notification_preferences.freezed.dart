// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'notification_preferences.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$NotificationPreferences {

/// How long before an appointment the reminder comes.
 ReminderLead get reminderLead;/// A time that opened for her on a waiting list.
 bool get waitlist;/// The reminder that a service is due again.
 bool get careReminders;/// News and offers.
 bool get marketing;/// By a notification of the app.
 bool get push;/// By WhatsApp.
 bool get whatsapp;/// By e-mail.
 bool get email;
/// Create a copy of NotificationPreferences
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$NotificationPreferencesCopyWith<NotificationPreferences> get copyWith => _$NotificationPreferencesCopyWithImpl<NotificationPreferences>(this as NotificationPreferences, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as NotificationPreferences;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is NotificationPreferences&&(identical(other.reminderLead, _this.reminderLead) || other.reminderLead == _this.reminderLead)&&(identical(other.waitlist, _this.waitlist) || other.waitlist == _this.waitlist)&&(identical(other.careReminders, _this.careReminders) || other.careReminders == _this.careReminders)&&(identical(other.marketing, _this.marketing) || other.marketing == _this.marketing)&&(identical(other.push, _this.push) || other.push == _this.push)&&(identical(other.whatsapp, _this.whatsapp) || other.whatsapp == _this.whatsapp)&&(identical(other.email, _this.email) || other.email == _this.email));
}


@override
int get hashCode {
  final _this = this as NotificationPreferences;
  return Object.hash(runtimeType,_this.reminderLead,_this.waitlist,_this.careReminders,_this.marketing,_this.push,_this.whatsapp,_this.email);
}

@override
String toString() {
  final _this = this as NotificationPreferences;
  return 'NotificationPreferences(reminderLead: ${_this.reminderLead}, waitlist: ${_this.waitlist}, careReminders: ${_this.careReminders}, marketing: ${_this.marketing}, push: ${_this.push}, whatsapp: ${_this.whatsapp}, email: ${_this.email})';
}


}

/// @nodoc
abstract mixin class $NotificationPreferencesCopyWith<$Res>  {
  factory $NotificationPreferencesCopyWith(NotificationPreferences value, $Res Function(NotificationPreferences) _then) = _$NotificationPreferencesCopyWithImpl;
@useResult
$Res call({
 ReminderLead reminderLead, bool waitlist, bool careReminders, bool marketing, bool push, bool whatsapp, bool email
});




}
/// @nodoc
class _$NotificationPreferencesCopyWithImpl<$Res>
    implements $NotificationPreferencesCopyWith<$Res> {
  _$NotificationPreferencesCopyWithImpl(this._self, this._then);

  final NotificationPreferences _self;
  final $Res Function(NotificationPreferences) _then;

/// Create a copy of NotificationPreferences
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? reminderLead = null,Object? waitlist = null,Object? careReminders = null,Object? marketing = null,Object? push = null,Object? whatsapp = null,Object? email = null,}) {
  return _then(NotificationPreferences(
reminderLead: null == reminderLead ? _self.reminderLead : reminderLead // ignore: cast_nullable_to_non_nullable
as ReminderLead,waitlist: null == waitlist ? _self.waitlist : waitlist // ignore: cast_nullable_to_non_nullable
as bool,careReminders: null == careReminders ? _self.careReminders : careReminders // ignore: cast_nullable_to_non_nullable
as bool,marketing: null == marketing ? _self.marketing : marketing // ignore: cast_nullable_to_non_nullable
as bool,push: null == push ? _self.push : push // ignore: cast_nullable_to_non_nullable
as bool,whatsapp: null == whatsapp ? _self.whatsapp : whatsapp // ignore: cast_nullable_to_non_nullable
as bool,email: null == email ? _self.email : email // ignore: cast_nullable_to_non_nullable
as bool,
  ));
}

}


/// Adds pattern-matching-related methods to [NotificationPreferences].
extension NotificationPreferencesPatterns on NotificationPreferences {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _NotificationPreferences value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _NotificationPreferences() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _NotificationPreferences value)  $default,){
final _that = this;
switch (_that) {
case _NotificationPreferences():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _NotificationPreferences value)?  $default,){
final _that = this;
switch (_that) {
case _NotificationPreferences() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( ReminderLead reminderLead,  bool waitlist,  bool careReminders,  bool marketing,  bool push,  bool whatsapp,  bool email)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _NotificationPreferences() when $default != null:
return $default(_that.reminderLead,_that.waitlist,_that.careReminders,_that.marketing,_that.push,_that.whatsapp,_that.email);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( ReminderLead reminderLead,  bool waitlist,  bool careReminders,  bool marketing,  bool push,  bool whatsapp,  bool email)  $default,) {final _that = this;
switch (_that) {
case _NotificationPreferences():
return $default(_that.reminderLead,_that.waitlist,_that.careReminders,_that.marketing,_that.push,_that.whatsapp,_that.email);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( ReminderLead reminderLead,  bool waitlist,  bool careReminders,  bool marketing,  bool push,  bool whatsapp,  bool email)?  $default,) {final _that = this;
switch (_that) {
case _NotificationPreferences() when $default != null:
return $default(_that.reminderLead,_that.waitlist,_that.careReminders,_that.marketing,_that.push,_that.whatsapp,_that.email);case _:
  return null;

}
}

}

/// @nodoc


class _NotificationPreferences implements NotificationPreferences {
  const _NotificationPreferences({this.reminderLead = ReminderLead.hours24, this.waitlist = true, this.careReminders = true, this.marketing = false, this.push = true, this.whatsapp = true, this.email = false});
  

/// How long before an appointment the reminder comes.
@override@JsonKey() final  ReminderLead reminderLead;
/// A time that opened for her on a waiting list.
@override@JsonKey() final  bool waitlist;
/// The reminder that a service is due again.
@override@JsonKey() final  bool careReminders;
/// News and offers.
@override@JsonKey() final  bool marketing;
/// By a notification of the app.
@override@JsonKey() final  bool push;
/// By WhatsApp.
@override@JsonKey() final  bool whatsapp;
/// By e-mail.
@override@JsonKey() final  bool email;

/// Create a copy of NotificationPreferences
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$NotificationPreferencesCopyWith<_NotificationPreferences> get copyWith => __$NotificationPreferencesCopyWithImpl<_NotificationPreferences>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _NotificationPreferences&&(identical(other.reminderLead, reminderLead) || other.reminderLead == reminderLead)&&(identical(other.waitlist, waitlist) || other.waitlist == waitlist)&&(identical(other.careReminders, careReminders) || other.careReminders == careReminders)&&(identical(other.marketing, marketing) || other.marketing == marketing)&&(identical(other.push, push) || other.push == push)&&(identical(other.whatsapp, whatsapp) || other.whatsapp == whatsapp)&&(identical(other.email, email) || other.email == email));
}


@override
int get hashCode {
    return Object.hash(runtimeType,reminderLead,waitlist,careReminders,marketing,push,whatsapp,email);
}

@override
String toString() {
    return 'NotificationPreferences(reminderLead: $reminderLead, waitlist: $waitlist, careReminders: $careReminders, marketing: $marketing, push: $push, whatsapp: $whatsapp, email: $email)';
}


}

/// @nodoc
abstract mixin class _$NotificationPreferencesCopyWith<$Res> implements $NotificationPreferencesCopyWith<$Res> {
  factory _$NotificationPreferencesCopyWith(_NotificationPreferences value, $Res Function(_NotificationPreferences) _then) = __$NotificationPreferencesCopyWithImpl;
@override @useResult
$Res call({
 ReminderLead reminderLead, bool waitlist, bool careReminders, bool marketing, bool push, bool whatsapp, bool email
});




}
/// @nodoc
class __$NotificationPreferencesCopyWithImpl<$Res>
    implements _$NotificationPreferencesCopyWith<$Res> {
  __$NotificationPreferencesCopyWithImpl(this._self, this._then);

  final _NotificationPreferences _self;
  final $Res Function(_NotificationPreferences) _then;

/// Create a copy of NotificationPreferences
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? reminderLead = null,Object? waitlist = null,Object? careReminders = null,Object? marketing = null,Object? push = null,Object? whatsapp = null,Object? email = null,}) {
  return _then(_NotificationPreferences(
reminderLead: null == reminderLead ? _self.reminderLead : reminderLead // ignore: cast_nullable_to_non_nullable
as ReminderLead,waitlist: null == waitlist ? _self.waitlist : waitlist // ignore: cast_nullable_to_non_nullable
as bool,careReminders: null == careReminders ? _self.careReminders : careReminders // ignore: cast_nullable_to_non_nullable
as bool,marketing: null == marketing ? _self.marketing : marketing // ignore: cast_nullable_to_non_nullable
as bool,push: null == push ? _self.push : push // ignore: cast_nullable_to_non_nullable
as bool,whatsapp: null == whatsapp ? _self.whatsapp : whatsapp // ignore: cast_nullable_to_non_nullable
as bool,email: null == email ? _self.email : email // ignore: cast_nullable_to_non_nullable
as bool,
  ));
}


}

// dart format on
