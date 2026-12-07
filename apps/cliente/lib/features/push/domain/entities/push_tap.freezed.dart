// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'push_tap.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$PushTap {

 PushKind get kind; String get notificationId;/// Whether the notification is of the account signed in now. One of
/// another account opens Início and shows nothing of it (FR-026).
 bool get forThisAccount; String? get appointmentId;/// The request of a salon to join her history (spec 008).
 String? get mergeRequestId;
/// Create a copy of PushTap
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$PushTapCopyWith<PushTap> get copyWith => _$PushTapCopyWithImpl<PushTap>(this as PushTap, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as PushTap;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is PushTap&&(identical(other.kind, _this.kind) || other.kind == _this.kind)&&(identical(other.notificationId, _this.notificationId) || other.notificationId == _this.notificationId)&&(identical(other.forThisAccount, _this.forThisAccount) || other.forThisAccount == _this.forThisAccount)&&(identical(other.appointmentId, _this.appointmentId) || other.appointmentId == _this.appointmentId)&&(identical(other.mergeRequestId, _this.mergeRequestId) || other.mergeRequestId == _this.mergeRequestId));
}


@override
int get hashCode {
  final _this = this as PushTap;
  return Object.hash(runtimeType,_this.kind,_this.notificationId,_this.forThisAccount,_this.appointmentId,_this.mergeRequestId);
}

@override
String toString() {
  final _this = this as PushTap;
  return 'PushTap(kind: ${_this.kind}, notificationId: ${_this.notificationId}, forThisAccount: ${_this.forThisAccount}, appointmentId: ${_this.appointmentId}, mergeRequestId: ${_this.mergeRequestId})';
}


}

/// @nodoc
abstract mixin class $PushTapCopyWith<$Res>  {
  factory $PushTapCopyWith(PushTap value, $Res Function(PushTap) _then) = _$PushTapCopyWithImpl;
@useResult
$Res call({
 PushKind kind, String notificationId, bool forThisAccount, String? appointmentId, String? mergeRequestId
});




}
/// @nodoc
class _$PushTapCopyWithImpl<$Res>
    implements $PushTapCopyWith<$Res> {
  _$PushTapCopyWithImpl(this._self, this._then);

  final PushTap _self;
  final $Res Function(PushTap) _then;

/// Create a copy of PushTap
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? kind = null,Object? notificationId = null,Object? forThisAccount = null,Object? appointmentId = freezed,Object? mergeRequestId = freezed,}) {
  return _then(PushTap(
kind: null == kind ? _self.kind : kind // ignore: cast_nullable_to_non_nullable
as PushKind,notificationId: null == notificationId ? _self.notificationId : notificationId // ignore: cast_nullable_to_non_nullable
as String,forThisAccount: null == forThisAccount ? _self.forThisAccount : forThisAccount // ignore: cast_nullable_to_non_nullable
as bool,appointmentId: freezed == appointmentId ? _self.appointmentId : appointmentId // ignore: cast_nullable_to_non_nullable
as String?,mergeRequestId: freezed == mergeRequestId ? _self.mergeRequestId : mergeRequestId // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}

}


/// Adds pattern-matching-related methods to [PushTap].
extension PushTapPatterns on PushTap {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( PushTapData value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case PushTapData() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( PushTapData value)  $default,){
final _that = this;
switch (_that) {
case PushTapData():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( PushTapData value)?  $default,){
final _that = this;
switch (_that) {
case PushTapData() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( PushKind kind,  String notificationId,  bool forThisAccount,  String? appointmentId,  String? mergeRequestId)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case PushTapData() when $default != null:
return $default(_that.kind,_that.notificationId,_that.forThisAccount,_that.appointmentId,_that.mergeRequestId);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( PushKind kind,  String notificationId,  bool forThisAccount,  String? appointmentId,  String? mergeRequestId)  $default,) {final _that = this;
switch (_that) {
case PushTapData():
return $default(_that.kind,_that.notificationId,_that.forThisAccount,_that.appointmentId,_that.mergeRequestId);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( PushKind kind,  String notificationId,  bool forThisAccount,  String? appointmentId,  String? mergeRequestId)?  $default,) {final _that = this;
switch (_that) {
case PushTapData() when $default != null:
return $default(_that.kind,_that.notificationId,_that.forThisAccount,_that.appointmentId,_that.mergeRequestId);case _:
  return null;

}
}

}

/// @nodoc


class PushTapData implements PushTap {
  const PushTapData({required this.kind, required this.notificationId, required this.forThisAccount, this.appointmentId, this.mergeRequestId});
  

@override final  PushKind kind;
@override final  String notificationId;
/// Whether the notification is of the account signed in now. One of
/// another account opens Início and shows nothing of it (FR-026).
@override final  bool forThisAccount;
@override final  String? appointmentId;
/// The request of a salon to join her history (spec 008).
@override final  String? mergeRequestId;

/// Create a copy of PushTap
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$PushTapDataCopyWith<PushTapData> get copyWith => _$PushTapDataCopyWithImpl<PushTapData>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is PushTapData&&(identical(other.kind, kind) || other.kind == kind)&&(identical(other.notificationId, notificationId) || other.notificationId == notificationId)&&(identical(other.forThisAccount, forThisAccount) || other.forThisAccount == forThisAccount)&&(identical(other.appointmentId, appointmentId) || other.appointmentId == appointmentId)&&(identical(other.mergeRequestId, mergeRequestId) || other.mergeRequestId == mergeRequestId));
}


@override
int get hashCode {
    return Object.hash(runtimeType,kind,notificationId,forThisAccount,appointmentId,mergeRequestId);
}

@override
String toString() {
    return 'PushTap(kind: $kind, notificationId: $notificationId, forThisAccount: $forThisAccount, appointmentId: $appointmentId, mergeRequestId: $mergeRequestId)';
}


}

/// @nodoc
abstract mixin class $PushTapDataCopyWith<$Res> implements $PushTapCopyWith<$Res> {
  factory $PushTapDataCopyWith(PushTapData value, $Res Function(PushTapData) _then) = _$PushTapDataCopyWithImpl;
@override @useResult
$Res call({
 PushKind kind, String notificationId, bool forThisAccount, String? appointmentId, String? mergeRequestId
});




}
/// @nodoc
class _$PushTapDataCopyWithImpl<$Res>
    implements $PushTapDataCopyWith<$Res> {
  _$PushTapDataCopyWithImpl(this._self, this._then);

  final PushTapData _self;
  final $Res Function(PushTapData) _then;

/// Create a copy of PushTap
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? kind = null,Object? notificationId = null,Object? forThisAccount = null,Object? appointmentId = freezed,Object? mergeRequestId = freezed,}) {
  return _then(PushTapData(
kind: null == kind ? _self.kind : kind // ignore: cast_nullable_to_non_nullable
as PushKind,notificationId: null == notificationId ? _self.notificationId : notificationId // ignore: cast_nullable_to_non_nullable
as String,forThisAccount: null == forThisAccount ? _self.forThisAccount : forThisAccount // ignore: cast_nullable_to_non_nullable
as bool,appointmentId: freezed == appointmentId ? _self.appointmentId : appointmentId // ignore: cast_nullable_to_non_nullable
as String?,mergeRequestId: freezed == mergeRequestId ? _self.mergeRequestId : mergeRequestId // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}


}

// dart format on
