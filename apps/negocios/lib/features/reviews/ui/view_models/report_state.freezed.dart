// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'report_state.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$ReportState {





@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is ReportState);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
    return 'ReportState()';
}


}

/// @nodoc
class $ReportStateCopyWith<$Res>  {
$ReportStateCopyWith(ReportState _, $Res Function(ReportState) __);
}


/// Adds pattern-matching-related methods to [ReportState].
extension ReportStatePatterns on ReportState {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>({TResult Function( ReportEditing value)?  editing,TResult Function( ReportSending value)?  sending,TResult Function( ReportSent value)?  sent,required TResult orElse(),}){
final _that = this;
switch (_that) {
case ReportEditing() when editing != null:
return editing(_that);case ReportSending() when sending != null:
return sending(_that);case ReportSent() when sent != null:
return sent(_that);case _:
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

@optionalTypeArgs TResult map<TResult extends Object?>({required TResult Function( ReportEditing value)  editing,required TResult Function( ReportSending value)  sending,required TResult Function( ReportSent value)  sent,}){
final _that = this;
switch (_that) {
case ReportEditing():
return editing(_that);case ReportSending():
return sending(_that);case ReportSent():
return sent(_that);}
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>({TResult? Function( ReportEditing value)?  editing,TResult? Function( ReportSending value)?  sending,TResult? Function( ReportSent value)?  sent,}){
final _that = this;
switch (_that) {
case ReportEditing() when editing != null:
return editing(_that);case ReportSending() when sending != null:
return sending(_that);case ReportSent() when sent != null:
return sent(_that);case _:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>({TResult Function( ReviewReportReason? reason,  String note,  ReportNoteError? noteError,  AppFailure? failure)?  editing,TResult Function( ReviewReportReason reason,  String note)?  sending,TResult Function( ReviewReport report)?  sent,required TResult orElse(),}) {final _that = this;
switch (_that) {
case ReportEditing() when editing != null:
return editing(_that.reason,_that.note,_that.noteError,_that.failure);case ReportSending() when sending != null:
return sending(_that.reason,_that.note);case ReportSent() when sent != null:
return sent(_that.report);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>({required TResult Function( ReviewReportReason? reason,  String note,  ReportNoteError? noteError,  AppFailure? failure)  editing,required TResult Function( ReviewReportReason reason,  String note)  sending,required TResult Function( ReviewReport report)  sent,}) {final _that = this;
switch (_that) {
case ReportEditing():
return editing(_that.reason,_that.note,_that.noteError,_that.failure);case ReportSending():
return sending(_that.reason,_that.note);case ReportSent():
return sent(_that.report);}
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>({TResult? Function( ReviewReportReason? reason,  String note,  ReportNoteError? noteError,  AppFailure? failure)?  editing,TResult? Function( ReviewReportReason reason,  String note)?  sending,TResult? Function( ReviewReport report)?  sent,}) {final _that = this;
switch (_that) {
case ReportEditing() when editing != null:
return editing(_that.reason,_that.note,_that.noteError,_that.failure);case ReportSending() when sending != null:
return sending(_that.reason,_that.note);case ReportSent() when sent != null:
return sent(_that.report);case _:
  return null;

}
}

}

/// @nodoc


class ReportEditing implements ReportState {
  const ReportEditing({this.reason, this.note = '', this.noteError, this.failure});
  

 final  ReviewReportReason? reason;
@JsonKey() final  String note;
 final  ReportNoteError? noteError;
 final  AppFailure? failure;

/// Create a copy of ReportState
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$ReportEditingCopyWith<ReportEditing> get copyWith => _$ReportEditingCopyWithImpl<ReportEditing>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is ReportEditing&&(identical(other.reason, reason) || other.reason == reason)&&(identical(other.note, note) || other.note == note)&&(identical(other.noteError, noteError) || other.noteError == noteError)&&(identical(other.failure, failure) || other.failure == failure));
}


@override
int get hashCode {
    return Object.hash(runtimeType,reason,note,noteError,failure);
}

@override
String toString() {
    return 'ReportState.editing(reason: $reason, note: $note, noteError: $noteError, failure: $failure)';
}


}

/// @nodoc
abstract mixin class $ReportEditingCopyWith<$Res> implements $ReportStateCopyWith<$Res> {
  factory $ReportEditingCopyWith(ReportEditing value, $Res Function(ReportEditing) _then) = _$ReportEditingCopyWithImpl;
@useResult
$Res call({
 ReviewReportReason? reason, String note, ReportNoteError? noteError, AppFailure? failure
});




}
/// @nodoc
class _$ReportEditingCopyWithImpl<$Res>
    implements $ReportEditingCopyWith<$Res> {
  _$ReportEditingCopyWithImpl(this._self, this._then);

  final ReportEditing _self;
  final $Res Function(ReportEditing) _then;

/// Create a copy of ReportState
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? reason = freezed,Object? note = null,Object? noteError = freezed,Object? failure = freezed,}) {
  return _then(ReportEditing(
reason: freezed == reason ? _self.reason : reason // ignore: cast_nullable_to_non_nullable
as ReviewReportReason?,note: null == note ? _self.note : note // ignore: cast_nullable_to_non_nullable
as String,noteError: freezed == noteError ? _self.noteError : noteError // ignore: cast_nullable_to_non_nullable
as ReportNoteError?,failure: freezed == failure ? _self.failure : failure // ignore: cast_nullable_to_non_nullable
as AppFailure?,
  ));
}


}

/// @nodoc


class ReportSending implements ReportState {
  const ReportSending({required this.reason, required this.note});
  

 final  ReviewReportReason reason;
 final  String note;

/// Create a copy of ReportState
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$ReportSendingCopyWith<ReportSending> get copyWith => _$ReportSendingCopyWithImpl<ReportSending>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is ReportSending&&(identical(other.reason, reason) || other.reason == reason)&&(identical(other.note, note) || other.note == note));
}


@override
int get hashCode {
    return Object.hash(runtimeType,reason,note);
}

@override
String toString() {
    return 'ReportState.sending(reason: $reason, note: $note)';
}


}

/// @nodoc
abstract mixin class $ReportSendingCopyWith<$Res> implements $ReportStateCopyWith<$Res> {
  factory $ReportSendingCopyWith(ReportSending value, $Res Function(ReportSending) _then) = _$ReportSendingCopyWithImpl;
@useResult
$Res call({
 ReviewReportReason reason, String note
});




}
/// @nodoc
class _$ReportSendingCopyWithImpl<$Res>
    implements $ReportSendingCopyWith<$Res> {
  _$ReportSendingCopyWithImpl(this._self, this._then);

  final ReportSending _self;
  final $Res Function(ReportSending) _then;

/// Create a copy of ReportState
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? reason = null,Object? note = null,}) {
  return _then(ReportSending(
reason: null == reason ? _self.reason : reason // ignore: cast_nullable_to_non_nullable
as ReviewReportReason,note: null == note ? _self.note : note // ignore: cast_nullable_to_non_nullable
as String,
  ));
}


}

/// @nodoc


class ReportSent implements ReportState {
  const ReportSent({required this.report});
  

 final  ReviewReport report;

/// Create a copy of ReportState
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$ReportSentCopyWith<ReportSent> get copyWith => _$ReportSentCopyWithImpl<ReportSent>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is ReportSent&&(identical(other.report, report) || other.report == report));
}


@override
int get hashCode {
    return Object.hash(runtimeType,report);
}

@override
String toString() {
    return 'ReportState.sent(report: $report)';
}


}

/// @nodoc
abstract mixin class $ReportSentCopyWith<$Res> implements $ReportStateCopyWith<$Res> {
  factory $ReportSentCopyWith(ReportSent value, $Res Function(ReportSent) _then) = _$ReportSentCopyWithImpl;
@useResult
$Res call({
 ReviewReport report
});


$ReviewReportCopyWith<$Res> get report;

}
/// @nodoc
class _$ReportSentCopyWithImpl<$Res>
    implements $ReportSentCopyWith<$Res> {
  _$ReportSentCopyWithImpl(this._self, this._then);

  final ReportSent _self;
  final $Res Function(ReportSent) _then;

/// Create a copy of ReportState
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? report = null,}) {
  return _then(ReportSent(
report: null == report ? _self.report : report // ignore: cast_nullable_to_non_nullable
as ReviewReport,
  ));
}

/// Create a copy of ReportState
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$ReviewReportCopyWith<$Res> get report {
  
  return $ReviewReportCopyWith<$Res>(_self.report, (value) {
    return _then(_self.copyWith(report: value));
  });
}
}

// dart format on
