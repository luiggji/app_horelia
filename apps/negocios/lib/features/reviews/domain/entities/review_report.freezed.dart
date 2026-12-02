// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'review_report.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$ReviewReport {

 String get id; ReviewReportStatus get status; ReviewReportReason get reason; String? get decisionReason; DateTime? get decidedAt; DateTime? get createdAt;
/// Create a copy of ReviewReport
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$ReviewReportCopyWith<ReviewReport> get copyWith => _$ReviewReportCopyWithImpl<ReviewReport>(this as ReviewReport, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as ReviewReport;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is ReviewReport&&(identical(other.id, _this.id) || other.id == _this.id)&&(identical(other.status, _this.status) || other.status == _this.status)&&(identical(other.reason, _this.reason) || other.reason == _this.reason)&&(identical(other.decisionReason, _this.decisionReason) || other.decisionReason == _this.decisionReason)&&(identical(other.decidedAt, _this.decidedAt) || other.decidedAt == _this.decidedAt)&&(identical(other.createdAt, _this.createdAt) || other.createdAt == _this.createdAt));
}


@override
int get hashCode {
  final _this = this as ReviewReport;
  return Object.hash(runtimeType,_this.id,_this.status,_this.reason,_this.decisionReason,_this.decidedAt,_this.createdAt);
}

@override
String toString() {
  final _this = this as ReviewReport;
  return 'ReviewReport(id: ${_this.id}, status: ${_this.status}, reason: ${_this.reason}, decisionReason: ${_this.decisionReason}, decidedAt: ${_this.decidedAt}, createdAt: ${_this.createdAt})';
}


}

/// @nodoc
abstract mixin class $ReviewReportCopyWith<$Res>  {
  factory $ReviewReportCopyWith(ReviewReport value, $Res Function(ReviewReport) _then) = _$ReviewReportCopyWithImpl;
@useResult
$Res call({
 String id, ReviewReportStatus status, ReviewReportReason reason, String? decisionReason, DateTime? decidedAt, DateTime? createdAt
});




}
/// @nodoc
class _$ReviewReportCopyWithImpl<$Res>
    implements $ReviewReportCopyWith<$Res> {
  _$ReviewReportCopyWithImpl(this._self, this._then);

  final ReviewReport _self;
  final $Res Function(ReviewReport) _then;

/// Create a copy of ReviewReport
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? status = null,Object? reason = null,Object? decisionReason = freezed,Object? decidedAt = freezed,Object? createdAt = freezed,}) {
  return _then(ReviewReport(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,status: null == status ? _self.status : status // ignore: cast_nullable_to_non_nullable
as ReviewReportStatus,reason: null == reason ? _self.reason : reason // ignore: cast_nullable_to_non_nullable
as ReviewReportReason,decisionReason: freezed == decisionReason ? _self.decisionReason : decisionReason // ignore: cast_nullable_to_non_nullable
as String?,decidedAt: freezed == decidedAt ? _self.decidedAt : decidedAt // ignore: cast_nullable_to_non_nullable
as DateTime?,createdAt: freezed == createdAt ? _self.createdAt : createdAt // ignore: cast_nullable_to_non_nullable
as DateTime?,
  ));
}

}


/// Adds pattern-matching-related methods to [ReviewReport].
extension ReviewReportPatterns on ReviewReport {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _ReviewReport value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _ReviewReport() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _ReviewReport value)  $default,){
final _that = this;
switch (_that) {
case _ReviewReport():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _ReviewReport value)?  $default,){
final _that = this;
switch (_that) {
case _ReviewReport() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String id,  ReviewReportStatus status,  ReviewReportReason reason,  String? decisionReason,  DateTime? decidedAt,  DateTime? createdAt)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _ReviewReport() when $default != null:
return $default(_that.id,_that.status,_that.reason,_that.decisionReason,_that.decidedAt,_that.createdAt);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String id,  ReviewReportStatus status,  ReviewReportReason reason,  String? decisionReason,  DateTime? decidedAt,  DateTime? createdAt)  $default,) {final _that = this;
switch (_that) {
case _ReviewReport():
return $default(_that.id,_that.status,_that.reason,_that.decisionReason,_that.decidedAt,_that.createdAt);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String id,  ReviewReportStatus status,  ReviewReportReason reason,  String? decisionReason,  DateTime? decidedAt,  DateTime? createdAt)?  $default,) {final _that = this;
switch (_that) {
case _ReviewReport() when $default != null:
return $default(_that.id,_that.status,_that.reason,_that.decisionReason,_that.decidedAt,_that.createdAt);case _:
  return null;

}
}

}

/// @nodoc


class _ReviewReport implements ReviewReport {
  const _ReviewReport({required this.id, required this.status, required this.reason, this.decisionReason, this.decidedAt, this.createdAt});
  

@override final  String id;
@override final  ReviewReportStatus status;
@override final  ReviewReportReason reason;
@override final  String? decisionReason;
@override final  DateTime? decidedAt;
@override final  DateTime? createdAt;

/// Create a copy of ReviewReport
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$ReviewReportCopyWith<_ReviewReport> get copyWith => __$ReviewReportCopyWithImpl<_ReviewReport>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _ReviewReport&&(identical(other.id, id) || other.id == id)&&(identical(other.status, status) || other.status == status)&&(identical(other.reason, reason) || other.reason == reason)&&(identical(other.decisionReason, decisionReason) || other.decisionReason == decisionReason)&&(identical(other.decidedAt, decidedAt) || other.decidedAt == decidedAt)&&(identical(other.createdAt, createdAt) || other.createdAt == createdAt));
}


@override
int get hashCode {
    return Object.hash(runtimeType,id,status,reason,decisionReason,decidedAt,createdAt);
}

@override
String toString() {
    return 'ReviewReport(id: $id, status: $status, reason: $reason, decisionReason: $decisionReason, decidedAt: $decidedAt, createdAt: $createdAt)';
}


}

/// @nodoc
abstract mixin class _$ReviewReportCopyWith<$Res> implements $ReviewReportCopyWith<$Res> {
  factory _$ReviewReportCopyWith(_ReviewReport value, $Res Function(_ReviewReport) _then) = __$ReviewReportCopyWithImpl;
@override @useResult
$Res call({
 String id, ReviewReportStatus status, ReviewReportReason reason, String? decisionReason, DateTime? decidedAt, DateTime? createdAt
});




}
/// @nodoc
class __$ReviewReportCopyWithImpl<$Res>
    implements _$ReviewReportCopyWith<$Res> {
  __$ReviewReportCopyWithImpl(this._self, this._then);

  final _ReviewReport _self;
  final $Res Function(_ReviewReport) _then;

/// Create a copy of ReviewReport
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? status = null,Object? reason = null,Object? decisionReason = freezed,Object? decidedAt = freezed,Object? createdAt = freezed,}) {
  return _then(_ReviewReport(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,status: null == status ? _self.status : status // ignore: cast_nullable_to_non_nullable
as ReviewReportStatus,reason: null == reason ? _self.reason : reason // ignore: cast_nullable_to_non_nullable
as ReviewReportReason,decisionReason: freezed == decisionReason ? _self.decisionReason : decisionReason // ignore: cast_nullable_to_non_nullable
as String?,decidedAt: freezed == decidedAt ? _self.decidedAt : decidedAt // ignore: cast_nullable_to_non_nullable
as DateTime?,createdAt: freezed == createdAt ? _self.createdAt : createdAt // ignore: cast_nullable_to_non_nullable
as DateTime?,
  ));
}


}

// dart format on
