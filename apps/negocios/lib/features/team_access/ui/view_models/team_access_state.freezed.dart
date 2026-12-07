// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'team_access_state.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$TeamAccessState {





@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is TeamAccessState);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
    return 'TeamAccessState()';
}


}

/// @nodoc
class $TeamAccessStateCopyWith<$Res>  {
$TeamAccessStateCopyWith(TeamAccessState _, $Res Function(TeamAccessState) __);
}


/// Adds pattern-matching-related methods to [TeamAccessState].
extension TeamAccessStatePatterns on TeamAccessState {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>({TResult Function( TeamAccessLoading value)?  loading,TResult Function( TeamAccessReady value)?  ready,TResult Function( TeamAccessOwnerOnly value)?  ownerOnly,TResult Function( TeamAccessFailure value)?  failure,required TResult orElse(),}){
final _that = this;
switch (_that) {
case TeamAccessLoading() when loading != null:
return loading(_that);case TeamAccessReady() when ready != null:
return ready(_that);case TeamAccessOwnerOnly() when ownerOnly != null:
return ownerOnly(_that);case TeamAccessFailure() when failure != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>({required TResult Function( TeamAccessLoading value)  loading,required TResult Function( TeamAccessReady value)  ready,required TResult Function( TeamAccessOwnerOnly value)  ownerOnly,required TResult Function( TeamAccessFailure value)  failure,}){
final _that = this;
switch (_that) {
case TeamAccessLoading():
return loading(_that);case TeamAccessReady():
return ready(_that);case TeamAccessOwnerOnly():
return ownerOnly(_that);case TeamAccessFailure():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>({TResult? Function( TeamAccessLoading value)?  loading,TResult? Function( TeamAccessReady value)?  ready,TResult? Function( TeamAccessOwnerOnly value)?  ownerOnly,TResult? Function( TeamAccessFailure value)?  failure,}){
final _that = this;
switch (_that) {
case TeamAccessLoading() when loading != null:
return loading(_that);case TeamAccessReady() when ready != null:
return ready(_that);case TeamAccessOwnerOnly() when ownerOnly != null:
return ownerOnly(_that);case TeamAccessFailure() when failure != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>({TResult Function()?  loading,TResult Function( List<TeamAccessEntry> entries,  bool busy,  TeamDone? done,  String? doneName,  InviteResult? link,  AppFailure? refusal)?  ready,TResult Function()?  ownerOnly,TResult Function( AppFailure failure)?  failure,required TResult orElse(),}) {final _that = this;
switch (_that) {
case TeamAccessLoading() when loading != null:
return loading();case TeamAccessReady() when ready != null:
return ready(_that.entries,_that.busy,_that.done,_that.doneName,_that.link,_that.refusal);case TeamAccessOwnerOnly() when ownerOnly != null:
return ownerOnly();case TeamAccessFailure() when failure != null:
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

@optionalTypeArgs TResult when<TResult extends Object?>({required TResult Function()  loading,required TResult Function( List<TeamAccessEntry> entries,  bool busy,  TeamDone? done,  String? doneName,  InviteResult? link,  AppFailure? refusal)  ready,required TResult Function()  ownerOnly,required TResult Function( AppFailure failure)  failure,}) {final _that = this;
switch (_that) {
case TeamAccessLoading():
return loading();case TeamAccessReady():
return ready(_that.entries,_that.busy,_that.done,_that.doneName,_that.link,_that.refusal);case TeamAccessOwnerOnly():
return ownerOnly();case TeamAccessFailure():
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>({TResult? Function()?  loading,TResult? Function( List<TeamAccessEntry> entries,  bool busy,  TeamDone? done,  String? doneName,  InviteResult? link,  AppFailure? refusal)?  ready,TResult? Function()?  ownerOnly,TResult? Function( AppFailure failure)?  failure,}) {final _that = this;
switch (_that) {
case TeamAccessLoading() when loading != null:
return loading();case TeamAccessReady() when ready != null:
return ready(_that.entries,_that.busy,_that.done,_that.doneName,_that.link,_that.refusal);case TeamAccessOwnerOnly() when ownerOnly != null:
return ownerOnly();case TeamAccessFailure() when failure != null:
return failure(_that.failure);case _:
  return null;

}
}

}

/// @nodoc


class TeamAccessLoading implements TeamAccessState {
  const TeamAccessLoading();
  






@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is TeamAccessLoading);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
    return 'TeamAccessState.loading()';
}


}




/// @nodoc


class TeamAccessReady implements TeamAccessState {
  const TeamAccessReady( List<TeamAccessEntry> entries, {this.busy = false, this.done, this.doneName, this.link, this.refusal}): _entries = entries;
  

 final  List<TeamAccessEntry> _entries;
 List<TeamAccessEntry> get entries {
  if (_entries is EqualUnmodifiableListView) return _entries;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_entries);
}

@JsonKey() final  bool busy;
 final  TeamDone? done;
 final  String? doneName;
 final  InviteResult? link;
 final  AppFailure? refusal;

/// Create a copy of TeamAccessState
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$TeamAccessReadyCopyWith<TeamAccessReady> get copyWith => _$TeamAccessReadyCopyWithImpl<TeamAccessReady>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is TeamAccessReady&&const DeepCollectionEquality().equals(other.entries, _entries)&&(identical(other.busy, busy) || other.busy == busy)&&(identical(other.done, done) || other.done == done)&&(identical(other.doneName, doneName) || other.doneName == doneName)&&(identical(other.link, link) || other.link == link)&&(identical(other.refusal, refusal) || other.refusal == refusal));
}


@override
int get hashCode {
    return Object.hash(runtimeType,const DeepCollectionEquality().hash(_entries),busy,done,doneName,link,refusal);
}

@override
String toString() {
    return 'TeamAccessState.ready(entries: $entries, busy: $busy, done: $done, doneName: $doneName, link: $link, refusal: $refusal)';
}


}

/// @nodoc
abstract mixin class $TeamAccessReadyCopyWith<$Res> implements $TeamAccessStateCopyWith<$Res> {
  factory $TeamAccessReadyCopyWith(TeamAccessReady value, $Res Function(TeamAccessReady) _then) = _$TeamAccessReadyCopyWithImpl;
@useResult
$Res call({
 List<TeamAccessEntry> entries, bool busy, TeamDone? done, String? doneName, InviteResult? link, AppFailure? refusal
});




}
/// @nodoc
class _$TeamAccessReadyCopyWithImpl<$Res>
    implements $TeamAccessReadyCopyWith<$Res> {
  _$TeamAccessReadyCopyWithImpl(this._self, this._then);

  final TeamAccessReady _self;
  final $Res Function(TeamAccessReady) _then;

/// Create a copy of TeamAccessState
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? entries = null,Object? busy = null,Object? done = freezed,Object? doneName = freezed,Object? link = freezed,Object? refusal = freezed,}) {
  return _then(TeamAccessReady(
null == entries ? _self._entries : entries // ignore: cast_nullable_to_non_nullable
as List<TeamAccessEntry>,busy: null == busy ? _self.busy : busy // ignore: cast_nullable_to_non_nullable
as bool,done: freezed == done ? _self.done : done // ignore: cast_nullable_to_non_nullable
as TeamDone?,doneName: freezed == doneName ? _self.doneName : doneName // ignore: cast_nullable_to_non_nullable
as String?,link: freezed == link ? _self.link : link // ignore: cast_nullable_to_non_nullable
as InviteResult?,refusal: freezed == refusal ? _self.refusal : refusal // ignore: cast_nullable_to_non_nullable
as AppFailure?,
  ));
}


}

/// @nodoc


class TeamAccessOwnerOnly implements TeamAccessState {
  const TeamAccessOwnerOnly();
  






@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is TeamAccessOwnerOnly);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
    return 'TeamAccessState.ownerOnly()';
}


}




/// @nodoc


class TeamAccessFailure implements TeamAccessState {
  const TeamAccessFailure(this.failure);
  

 final  AppFailure failure;

/// Create a copy of TeamAccessState
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$TeamAccessFailureCopyWith<TeamAccessFailure> get copyWith => _$TeamAccessFailureCopyWithImpl<TeamAccessFailure>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is TeamAccessFailure&&(identical(other.failure, failure) || other.failure == failure));
}


@override
int get hashCode {
    return Object.hash(runtimeType,failure);
}

@override
String toString() {
    return 'TeamAccessState.failure(failure: $failure)';
}


}

/// @nodoc
abstract mixin class $TeamAccessFailureCopyWith<$Res> implements $TeamAccessStateCopyWith<$Res> {
  factory $TeamAccessFailureCopyWith(TeamAccessFailure value, $Res Function(TeamAccessFailure) _then) = _$TeamAccessFailureCopyWithImpl;
@useResult
$Res call({
 AppFailure failure
});




}
/// @nodoc
class _$TeamAccessFailureCopyWithImpl<$Res>
    implements $TeamAccessFailureCopyWith<$Res> {
  _$TeamAccessFailureCopyWithImpl(this._self, this._then);

  final TeamAccessFailure _self;
  final $Res Function(TeamAccessFailure) _then;

/// Create a copy of TeamAccessState
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? failure = null,}) {
  return _then(TeamAccessFailure(
null == failure ? _self.failure : failure // ignore: cast_nullable_to_non_nullable
as AppFailure,
  ));
}


}

// dart format on
