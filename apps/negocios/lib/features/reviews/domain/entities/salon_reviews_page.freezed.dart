// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'salon_reviews_page.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$SalonReviewsSummary {

 int get count; int get unanswered; int get publicThreshold;/// Null while [count] is below [publicThreshold] (the rule of the 3
/// reviews, answer 5).
 double? get average;
/// Create a copy of SalonReviewsSummary
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$SalonReviewsSummaryCopyWith<SalonReviewsSummary> get copyWith => _$SalonReviewsSummaryCopyWithImpl<SalonReviewsSummary>(this as SalonReviewsSummary, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as SalonReviewsSummary;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is SalonReviewsSummary&&(identical(other.count, _this.count) || other.count == _this.count)&&(identical(other.unanswered, _this.unanswered) || other.unanswered == _this.unanswered)&&(identical(other.publicThreshold, _this.publicThreshold) || other.publicThreshold == _this.publicThreshold)&&(identical(other.average, _this.average) || other.average == _this.average));
}


@override
int get hashCode {
  final _this = this as SalonReviewsSummary;
  return Object.hash(runtimeType,_this.count,_this.unanswered,_this.publicThreshold,_this.average);
}

@override
String toString() {
  final _this = this as SalonReviewsSummary;
  return 'SalonReviewsSummary(count: ${_this.count}, unanswered: ${_this.unanswered}, publicThreshold: ${_this.publicThreshold}, average: ${_this.average})';
}


}

/// @nodoc
abstract mixin class $SalonReviewsSummaryCopyWith<$Res>  {
  factory $SalonReviewsSummaryCopyWith(SalonReviewsSummary value, $Res Function(SalonReviewsSummary) _then) = _$SalonReviewsSummaryCopyWithImpl;
@useResult
$Res call({
 int count, int unanswered, int publicThreshold, double? average
});




}
/// @nodoc
class _$SalonReviewsSummaryCopyWithImpl<$Res>
    implements $SalonReviewsSummaryCopyWith<$Res> {
  _$SalonReviewsSummaryCopyWithImpl(this._self, this._then);

  final SalonReviewsSummary _self;
  final $Res Function(SalonReviewsSummary) _then;

/// Create a copy of SalonReviewsSummary
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? count = null,Object? unanswered = null,Object? publicThreshold = null,Object? average = freezed,}) {
  return _then(SalonReviewsSummary(
count: null == count ? _self.count : count // ignore: cast_nullable_to_non_nullable
as int,unanswered: null == unanswered ? _self.unanswered : unanswered // ignore: cast_nullable_to_non_nullable
as int,publicThreshold: null == publicThreshold ? _self.publicThreshold : publicThreshold // ignore: cast_nullable_to_non_nullable
as int,average: freezed == average ? _self.average : average // ignore: cast_nullable_to_non_nullable
as double?,
  ));
}

}


/// Adds pattern-matching-related methods to [SalonReviewsSummary].
extension SalonReviewsSummaryPatterns on SalonReviewsSummary {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _SalonReviewsSummary value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _SalonReviewsSummary() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _SalonReviewsSummary value)  $default,){
final _that = this;
switch (_that) {
case _SalonReviewsSummary():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _SalonReviewsSummary value)?  $default,){
final _that = this;
switch (_that) {
case _SalonReviewsSummary() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( int count,  int unanswered,  int publicThreshold,  double? average)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _SalonReviewsSummary() when $default != null:
return $default(_that.count,_that.unanswered,_that.publicThreshold,_that.average);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( int count,  int unanswered,  int publicThreshold,  double? average)  $default,) {final _that = this;
switch (_that) {
case _SalonReviewsSummary():
return $default(_that.count,_that.unanswered,_that.publicThreshold,_that.average);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( int count,  int unanswered,  int publicThreshold,  double? average)?  $default,) {final _that = this;
switch (_that) {
case _SalonReviewsSummary() when $default != null:
return $default(_that.count,_that.unanswered,_that.publicThreshold,_that.average);case _:
  return null;

}
}

}

/// @nodoc


class _SalonReviewsSummary extends SalonReviewsSummary {
  const _SalonReviewsSummary({required this.count, required this.unanswered, required this.publicThreshold, this.average}): super._();
  

@override final  int count;
@override final  int unanswered;
@override final  int publicThreshold;
/// Null while [count] is below [publicThreshold] (the rule of the 3
/// reviews, answer 5).
@override final  double? average;

/// Create a copy of SalonReviewsSummary
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$SalonReviewsSummaryCopyWith<_SalonReviewsSummary> get copyWith => __$SalonReviewsSummaryCopyWithImpl<_SalonReviewsSummary>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _SalonReviewsSummary&&(identical(other.count, count) || other.count == count)&&(identical(other.unanswered, unanswered) || other.unanswered == unanswered)&&(identical(other.publicThreshold, publicThreshold) || other.publicThreshold == publicThreshold)&&(identical(other.average, average) || other.average == average));
}


@override
int get hashCode {
    return Object.hash(runtimeType,count,unanswered,publicThreshold,average);
}

@override
String toString() {
    return 'SalonReviewsSummary(count: $count, unanswered: $unanswered, publicThreshold: $publicThreshold, average: $average)';
}


}

/// @nodoc
abstract mixin class _$SalonReviewsSummaryCopyWith<$Res> implements $SalonReviewsSummaryCopyWith<$Res> {
  factory _$SalonReviewsSummaryCopyWith(_SalonReviewsSummary value, $Res Function(_SalonReviewsSummary) _then) = __$SalonReviewsSummaryCopyWithImpl;
@override @useResult
$Res call({
 int count, int unanswered, int publicThreshold, double? average
});




}
/// @nodoc
class __$SalonReviewsSummaryCopyWithImpl<$Res>
    implements _$SalonReviewsSummaryCopyWith<$Res> {
  __$SalonReviewsSummaryCopyWithImpl(this._self, this._then);

  final _SalonReviewsSummary _self;
  final $Res Function(_SalonReviewsSummary) _then;

/// Create a copy of SalonReviewsSummary
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? count = null,Object? unanswered = null,Object? publicThreshold = null,Object? average = freezed,}) {
  return _then(_SalonReviewsSummary(
count: null == count ? _self.count : count // ignore: cast_nullable_to_non_nullable
as int,unanswered: null == unanswered ? _self.unanswered : unanswered // ignore: cast_nullable_to_non_nullable
as int,publicThreshold: null == publicThreshold ? _self.publicThreshold : publicThreshold // ignore: cast_nullable_to_non_nullable
as int,average: freezed == average ? _self.average : average // ignore: cast_nullable_to_non_nullable
as double?,
  ));
}


}

/// @nodoc
mixin _$SalonReviewsPage {

 MembershipRole get role;/// Only the owner and the manager reply and ask for analysis (answer 6).
 bool get canReply; SalonReviewsSummary get summary; List<SalonReview> get reviews; String? get nextCursor;
/// Create a copy of SalonReviewsPage
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$SalonReviewsPageCopyWith<SalonReviewsPage> get copyWith => _$SalonReviewsPageCopyWithImpl<SalonReviewsPage>(this as SalonReviewsPage, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as SalonReviewsPage;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is SalonReviewsPage&&(identical(other.role, _this.role) || other.role == _this.role)&&(identical(other.canReply, _this.canReply) || other.canReply == _this.canReply)&&(identical(other.summary, _this.summary) || other.summary == _this.summary)&&const DeepCollectionEquality().equals(other.reviews, _this.reviews)&&(identical(other.nextCursor, _this.nextCursor) || other.nextCursor == _this.nextCursor));
}


@override
int get hashCode {
  final _this = this as SalonReviewsPage;
  return Object.hash(runtimeType,_this.role,_this.canReply,_this.summary,const DeepCollectionEquality().hash(_this.reviews),_this.nextCursor);
}

@override
String toString() {
  final _this = this as SalonReviewsPage;
  return 'SalonReviewsPage(role: ${_this.role}, canReply: ${_this.canReply}, summary: ${_this.summary}, reviews: ${_this.reviews}, nextCursor: ${_this.nextCursor})';
}


}

/// @nodoc
abstract mixin class $SalonReviewsPageCopyWith<$Res>  {
  factory $SalonReviewsPageCopyWith(SalonReviewsPage value, $Res Function(SalonReviewsPage) _then) = _$SalonReviewsPageCopyWithImpl;
@useResult
$Res call({
 MembershipRole role, bool canReply, SalonReviewsSummary summary, List<SalonReview> reviews, String? nextCursor
});


$SalonReviewsSummaryCopyWith<$Res> get summary;

}
/// @nodoc
class _$SalonReviewsPageCopyWithImpl<$Res>
    implements $SalonReviewsPageCopyWith<$Res> {
  _$SalonReviewsPageCopyWithImpl(this._self, this._then);

  final SalonReviewsPage _self;
  final $Res Function(SalonReviewsPage) _then;

/// Create a copy of SalonReviewsPage
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? role = null,Object? canReply = null,Object? summary = null,Object? reviews = null,Object? nextCursor = freezed,}) {
  return _then(SalonReviewsPage(
role: null == role ? _self.role : role // ignore: cast_nullable_to_non_nullable
as MembershipRole,canReply: null == canReply ? _self.canReply : canReply // ignore: cast_nullable_to_non_nullable
as bool,summary: null == summary ? _self.summary : summary // ignore: cast_nullable_to_non_nullable
as SalonReviewsSummary,reviews: null == reviews ? _self.reviews : reviews // ignore: cast_nullable_to_non_nullable
as List<SalonReview>,nextCursor: freezed == nextCursor ? _self.nextCursor : nextCursor // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}
/// Create a copy of SalonReviewsPage
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$SalonReviewsSummaryCopyWith<$Res> get summary {
  
  return $SalonReviewsSummaryCopyWith<$Res>(_self.summary, (value) {
    return _then(_self.copyWith(summary: value));
  });
}
}


/// Adds pattern-matching-related methods to [SalonReviewsPage].
extension SalonReviewsPagePatterns on SalonReviewsPage {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _SalonReviewsPage value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _SalonReviewsPage() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _SalonReviewsPage value)  $default,){
final _that = this;
switch (_that) {
case _SalonReviewsPage():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _SalonReviewsPage value)?  $default,){
final _that = this;
switch (_that) {
case _SalonReviewsPage() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( MembershipRole role,  bool canReply,  SalonReviewsSummary summary,  List<SalonReview> reviews,  String? nextCursor)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _SalonReviewsPage() when $default != null:
return $default(_that.role,_that.canReply,_that.summary,_that.reviews,_that.nextCursor);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( MembershipRole role,  bool canReply,  SalonReviewsSummary summary,  List<SalonReview> reviews,  String? nextCursor)  $default,) {final _that = this;
switch (_that) {
case _SalonReviewsPage():
return $default(_that.role,_that.canReply,_that.summary,_that.reviews,_that.nextCursor);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( MembershipRole role,  bool canReply,  SalonReviewsSummary summary,  List<SalonReview> reviews,  String? nextCursor)?  $default,) {final _that = this;
switch (_that) {
case _SalonReviewsPage() when $default != null:
return $default(_that.role,_that.canReply,_that.summary,_that.reviews,_that.nextCursor);case _:
  return null;

}
}

}

/// @nodoc


class _SalonReviewsPage implements SalonReviewsPage {
  const _SalonReviewsPage({required this.role, required this.canReply, required this.summary,  List<SalonReview> reviews = const <SalonReview>[], this.nextCursor}): _reviews = reviews;
  

@override final  MembershipRole role;
/// Only the owner and the manager reply and ask for analysis (answer 6).
@override final  bool canReply;
@override final  SalonReviewsSummary summary;
 final  List<SalonReview> _reviews;
@override@JsonKey() List<SalonReview> get reviews {
  if (_reviews is EqualUnmodifiableListView) return _reviews;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_reviews);
}

@override final  String? nextCursor;

/// Create a copy of SalonReviewsPage
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$SalonReviewsPageCopyWith<_SalonReviewsPage> get copyWith => __$SalonReviewsPageCopyWithImpl<_SalonReviewsPage>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _SalonReviewsPage&&(identical(other.role, role) || other.role == role)&&(identical(other.canReply, canReply) || other.canReply == canReply)&&(identical(other.summary, summary) || other.summary == summary)&&const DeepCollectionEquality().equals(other.reviews, _reviews)&&(identical(other.nextCursor, nextCursor) || other.nextCursor == nextCursor));
}


@override
int get hashCode {
    return Object.hash(runtimeType,role,canReply,summary,const DeepCollectionEquality().hash(_reviews),nextCursor);
}

@override
String toString() {
    return 'SalonReviewsPage(role: $role, canReply: $canReply, summary: $summary, reviews: $reviews, nextCursor: $nextCursor)';
}


}

/// @nodoc
abstract mixin class _$SalonReviewsPageCopyWith<$Res> implements $SalonReviewsPageCopyWith<$Res> {
  factory _$SalonReviewsPageCopyWith(_SalonReviewsPage value, $Res Function(_SalonReviewsPage) _then) = __$SalonReviewsPageCopyWithImpl;
@override @useResult
$Res call({
 MembershipRole role, bool canReply, SalonReviewsSummary summary, List<SalonReview> reviews, String? nextCursor
});


@override $SalonReviewsSummaryCopyWith<$Res> get summary;

}
/// @nodoc
class __$SalonReviewsPageCopyWithImpl<$Res>
    implements _$SalonReviewsPageCopyWith<$Res> {
  __$SalonReviewsPageCopyWithImpl(this._self, this._then);

  final _SalonReviewsPage _self;
  final $Res Function(_SalonReviewsPage) _then;

/// Create a copy of SalonReviewsPage
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? role = null,Object? canReply = null,Object? summary = null,Object? reviews = null,Object? nextCursor = freezed,}) {
  return _then(_SalonReviewsPage(
role: null == role ? _self.role : role // ignore: cast_nullable_to_non_nullable
as MembershipRole,canReply: null == canReply ? _self.canReply : canReply // ignore: cast_nullable_to_non_nullable
as bool,summary: null == summary ? _self.summary : summary // ignore: cast_nullable_to_non_nullable
as SalonReviewsSummary,reviews: null == reviews ? _self._reviews : reviews // ignore: cast_nullable_to_non_nullable
as List<SalonReview>,nextCursor: freezed == nextCursor ? _self.nextCursor : nextCursor // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}

/// Create a copy of SalonReviewsPage
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$SalonReviewsSummaryCopyWith<$Res> get summary {
  
  return $SalonReviewsSummaryCopyWith<$Res>(_self.summary, (value) {
    return _then(_self.copyWith(summary: value));
  });
}
}

// dart format on
