// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'team_state.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$TeamState {





@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is TeamState);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
    return 'TeamState()';
}


}

/// @nodoc
class $TeamStateCopyWith<$Res>  {
$TeamStateCopyWith(TeamState _, $Res Function(TeamState) __);
}


/// Adds pattern-matching-related methods to [TeamState].
extension TeamStatePatterns on TeamState {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>({TResult Function( TeamLoading value)?  loading,TResult Function( TeamFailure value)?  failure,TResult Function( TeamEmpty value)?  empty,TResult Function( TeamSuccess value)?  success,required TResult orElse(),}){
final _that = this;
switch (_that) {
case TeamLoading() when loading != null:
return loading(_that);case TeamFailure() when failure != null:
return failure(_that);case TeamEmpty() when empty != null:
return empty(_that);case TeamSuccess() when success != null:
return success(_that);case _:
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

@optionalTypeArgs TResult map<TResult extends Object?>({required TResult Function( TeamLoading value)  loading,required TResult Function( TeamFailure value)  failure,required TResult Function( TeamEmpty value)  empty,required TResult Function( TeamSuccess value)  success,}){
final _that = this;
switch (_that) {
case TeamLoading():
return loading(_that);case TeamFailure():
return failure(_that);case TeamEmpty():
return empty(_that);case TeamSuccess():
return success(_that);}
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>({TResult? Function( TeamLoading value)?  loading,TResult? Function( TeamFailure value)?  failure,TResult? Function( TeamEmpty value)?  empty,TResult? Function( TeamSuccess value)?  success,}){
final _that = this;
switch (_that) {
case TeamLoading() when loading != null:
return loading(_that);case TeamFailure() when failure != null:
return failure(_that);case TeamEmpty() when empty != null:
return empty(_that);case TeamSuccess() when success != null:
return success(_that);case _:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>({TResult Function()?  loading,TResult Function( AppFailure failure)?  failure,TResult Function( SalonTeam team)?  empty,TResult Function( SalonTeam team,  String? busyId,  AppFailure? failure,  TeamMoveAnnouncement? moved,  bool limit)?  success,required TResult orElse(),}) {final _that = this;
switch (_that) {
case TeamLoading() when loading != null:
return loading();case TeamFailure() when failure != null:
return failure(_that.failure);case TeamEmpty() when empty != null:
return empty(_that.team);case TeamSuccess() when success != null:
return success(_that.team,_that.busyId,_that.failure,_that.moved,_that.limit);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>({required TResult Function()  loading,required TResult Function( AppFailure failure)  failure,required TResult Function( SalonTeam team)  empty,required TResult Function( SalonTeam team,  String? busyId,  AppFailure? failure,  TeamMoveAnnouncement? moved,  bool limit)  success,}) {final _that = this;
switch (_that) {
case TeamLoading():
return loading();case TeamFailure():
return failure(_that.failure);case TeamEmpty():
return empty(_that.team);case TeamSuccess():
return success(_that.team,_that.busyId,_that.failure,_that.moved,_that.limit);}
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>({TResult? Function()?  loading,TResult? Function( AppFailure failure)?  failure,TResult? Function( SalonTeam team)?  empty,TResult? Function( SalonTeam team,  String? busyId,  AppFailure? failure,  TeamMoveAnnouncement? moved,  bool limit)?  success,}) {final _that = this;
switch (_that) {
case TeamLoading() when loading != null:
return loading();case TeamFailure() when failure != null:
return failure(_that.failure);case TeamEmpty() when empty != null:
return empty(_that.team);case TeamSuccess() when success != null:
return success(_that.team,_that.busyId,_that.failure,_that.moved,_that.limit);case _:
  return null;

}
}

}

/// @nodoc


class TeamLoading implements TeamState {
  const TeamLoading();
  






@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is TeamLoading);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
    return 'TeamState.loading()';
}


}




/// @nodoc


class TeamFailure implements TeamState {
  const TeamFailure(this.failure);
  

 final  AppFailure failure;

/// Create a copy of TeamState
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$TeamFailureCopyWith<TeamFailure> get copyWith => _$TeamFailureCopyWithImpl<TeamFailure>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is TeamFailure&&(identical(other.failure, failure) || other.failure == failure));
}


@override
int get hashCode {
    return Object.hash(runtimeType,failure);
}

@override
String toString() {
    return 'TeamState.failure(failure: $failure)';
}


}

/// @nodoc
abstract mixin class $TeamFailureCopyWith<$Res> implements $TeamStateCopyWith<$Res> {
  factory $TeamFailureCopyWith(TeamFailure value, $Res Function(TeamFailure) _then) = _$TeamFailureCopyWithImpl;
@useResult
$Res call({
 AppFailure failure
});




}
/// @nodoc
class _$TeamFailureCopyWithImpl<$Res>
    implements $TeamFailureCopyWith<$Res> {
  _$TeamFailureCopyWithImpl(this._self, this._then);

  final TeamFailure _self;
  final $Res Function(TeamFailure) _then;

/// Create a copy of TeamState
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? failure = null,}) {
  return _then(TeamFailure(
null == failure ? _self.failure : failure // ignore: cast_nullable_to_non_nullable
as AppFailure,
  ));
}


}

/// @nodoc


class TeamEmpty implements TeamState {
  const TeamEmpty(this.team);
  

 final  SalonTeam team;

/// Create a copy of TeamState
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$TeamEmptyCopyWith<TeamEmpty> get copyWith => _$TeamEmptyCopyWithImpl<TeamEmpty>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is TeamEmpty&&(identical(other.team, team) || other.team == team));
}


@override
int get hashCode {
    return Object.hash(runtimeType,team);
}

@override
String toString() {
    return 'TeamState.empty(team: $team)';
}


}

/// @nodoc
abstract mixin class $TeamEmptyCopyWith<$Res> implements $TeamStateCopyWith<$Res> {
  factory $TeamEmptyCopyWith(TeamEmpty value, $Res Function(TeamEmpty) _then) = _$TeamEmptyCopyWithImpl;
@useResult
$Res call({
 SalonTeam team
});




}
/// @nodoc
class _$TeamEmptyCopyWithImpl<$Res>
    implements $TeamEmptyCopyWith<$Res> {
  _$TeamEmptyCopyWithImpl(this._self, this._then);

  final TeamEmpty _self;
  final $Res Function(TeamEmpty) _then;

/// Create a copy of TeamState
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? team = null,}) {
  return _then(TeamEmpty(
null == team ? _self.team : team // ignore: cast_nullable_to_non_nullable
as SalonTeam,
  ));
}


}

/// @nodoc


class TeamSuccess implements TeamState {
  const TeamSuccess(this.team, {this.busyId, this.failure, this.moved, this.limit = false});
  

 final  SalonTeam team;
 final  String? busyId;
 final  AppFailure? failure;
 final  TeamMoveAnnouncement? moved;
@JsonKey() final  bool limit;

/// Create a copy of TeamState
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$TeamSuccessCopyWith<TeamSuccess> get copyWith => _$TeamSuccessCopyWithImpl<TeamSuccess>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is TeamSuccess&&(identical(other.team, team) || other.team == team)&&(identical(other.busyId, busyId) || other.busyId == busyId)&&(identical(other.failure, failure) || other.failure == failure)&&(identical(other.moved, moved) || other.moved == moved)&&(identical(other.limit, limit) || other.limit == limit));
}


@override
int get hashCode {
    return Object.hash(runtimeType,team,busyId,failure,moved,limit);
}

@override
String toString() {
    return 'TeamState.success(team: $team, busyId: $busyId, failure: $failure, moved: $moved, limit: $limit)';
}


}

/// @nodoc
abstract mixin class $TeamSuccessCopyWith<$Res> implements $TeamStateCopyWith<$Res> {
  factory $TeamSuccessCopyWith(TeamSuccess value, $Res Function(TeamSuccess) _then) = _$TeamSuccessCopyWithImpl;
@useResult
$Res call({
 SalonTeam team, String? busyId, AppFailure? failure, TeamMoveAnnouncement? moved, bool limit
});




}
/// @nodoc
class _$TeamSuccessCopyWithImpl<$Res>
    implements $TeamSuccessCopyWith<$Res> {
  _$TeamSuccessCopyWithImpl(this._self, this._then);

  final TeamSuccess _self;
  final $Res Function(TeamSuccess) _then;

/// Create a copy of TeamState
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? team = null,Object? busyId = freezed,Object? failure = freezed,Object? moved = freezed,Object? limit = null,}) {
  return _then(TeamSuccess(
null == team ? _self.team : team // ignore: cast_nullable_to_non_nullable
as SalonTeam,busyId: freezed == busyId ? _self.busyId : busyId // ignore: cast_nullable_to_non_nullable
as String?,failure: freezed == failure ? _self.failure : failure // ignore: cast_nullable_to_non_nullable
as AppFailure?,moved: freezed == moved ? _self.moved : moved // ignore: cast_nullable_to_non_nullable
as TeamMoveAnnouncement?,limit: null == limit ? _self.limit : limit // ignore: cast_nullable_to_non_nullable
as bool,
  ));
}


}

// dart format on
