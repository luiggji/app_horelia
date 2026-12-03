// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'photo_upload_state.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$PhotoUploadState {





@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is PhotoUploadState);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
    return 'PhotoUploadState()';
}


}

/// @nodoc
class $PhotoUploadStateCopyWith<$Res>  {
$PhotoUploadStateCopyWith(PhotoUploadState _, $Res Function(PhotoUploadState) __);
}


/// Adds pattern-matching-related methods to [PhotoUploadState].
extension PhotoUploadStatePatterns on PhotoUploadState {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>({TResult Function( PhotoUploadChoosing value)?  choosing,TResult Function( PhotoUploadPreparing value)?  preparing,TResult Function( PhotoUploadReady value)?  ready,TResult Function( PhotoUploadSending value)?  sending,TResult Function( PhotoUploadSent value)?  sent,required TResult orElse(),}){
final _that = this;
switch (_that) {
case PhotoUploadChoosing() when choosing != null:
return choosing(_that);case PhotoUploadPreparing() when preparing != null:
return preparing(_that);case PhotoUploadReady() when ready != null:
return ready(_that);case PhotoUploadSending() when sending != null:
return sending(_that);case PhotoUploadSent() when sent != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>({required TResult Function( PhotoUploadChoosing value)  choosing,required TResult Function( PhotoUploadPreparing value)  preparing,required TResult Function( PhotoUploadReady value)  ready,required TResult Function( PhotoUploadSending value)  sending,required TResult Function( PhotoUploadSent value)  sent,}){
final _that = this;
switch (_that) {
case PhotoUploadChoosing():
return choosing(_that);case PhotoUploadPreparing():
return preparing(_that);case PhotoUploadReady():
return ready(_that);case PhotoUploadSending():
return sending(_that);case PhotoUploadSent():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>({TResult? Function( PhotoUploadChoosing value)?  choosing,TResult? Function( PhotoUploadPreparing value)?  preparing,TResult? Function( PhotoUploadReady value)?  ready,TResult? Function( PhotoUploadSending value)?  sending,TResult? Function( PhotoUploadSent value)?  sent,}){
final _that = this;
switch (_that) {
case PhotoUploadChoosing() when choosing != null:
return choosing(_that);case PhotoUploadPreparing() when preparing != null:
return preparing(_that);case PhotoUploadReady() when ready != null:
return ready(_that);case PhotoUploadSending() when sending != null:
return sending(_that);case PhotoUploadSent() when sent != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>({TResult Function( AppFailure? failure)?  choosing,TResult Function()?  preparing,TResult Function( PreparedPhoto photo,  PhotoDetails details,  AppFailure? failure)?  ready,TResult Function( PreparedPhoto photo,  PhotoDetails details)?  sending,TResult Function( AddedPhoto photo)?  sent,required TResult orElse(),}) {final _that = this;
switch (_that) {
case PhotoUploadChoosing() when choosing != null:
return choosing(_that.failure);case PhotoUploadPreparing() when preparing != null:
return preparing();case PhotoUploadReady() when ready != null:
return ready(_that.photo,_that.details,_that.failure);case PhotoUploadSending() when sending != null:
return sending(_that.photo,_that.details);case PhotoUploadSent() when sent != null:
return sent(_that.photo);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>({required TResult Function( AppFailure? failure)  choosing,required TResult Function()  preparing,required TResult Function( PreparedPhoto photo,  PhotoDetails details,  AppFailure? failure)  ready,required TResult Function( PreparedPhoto photo,  PhotoDetails details)  sending,required TResult Function( AddedPhoto photo)  sent,}) {final _that = this;
switch (_that) {
case PhotoUploadChoosing():
return choosing(_that.failure);case PhotoUploadPreparing():
return preparing();case PhotoUploadReady():
return ready(_that.photo,_that.details,_that.failure);case PhotoUploadSending():
return sending(_that.photo,_that.details);case PhotoUploadSent():
return sent(_that.photo);}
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>({TResult? Function( AppFailure? failure)?  choosing,TResult? Function()?  preparing,TResult? Function( PreparedPhoto photo,  PhotoDetails details,  AppFailure? failure)?  ready,TResult? Function( PreparedPhoto photo,  PhotoDetails details)?  sending,TResult? Function( AddedPhoto photo)?  sent,}) {final _that = this;
switch (_that) {
case PhotoUploadChoosing() when choosing != null:
return choosing(_that.failure);case PhotoUploadPreparing() when preparing != null:
return preparing();case PhotoUploadReady() when ready != null:
return ready(_that.photo,_that.details,_that.failure);case PhotoUploadSending() when sending != null:
return sending(_that.photo,_that.details);case PhotoUploadSent() when sent != null:
return sent(_that.photo);case _:
  return null;

}
}

}

/// @nodoc


class PhotoUploadChoosing implements PhotoUploadState {
  const PhotoUploadChoosing({this.failure});
  

 final  AppFailure? failure;

/// Create a copy of PhotoUploadState
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$PhotoUploadChoosingCopyWith<PhotoUploadChoosing> get copyWith => _$PhotoUploadChoosingCopyWithImpl<PhotoUploadChoosing>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is PhotoUploadChoosing&&(identical(other.failure, failure) || other.failure == failure));
}


@override
int get hashCode {
    return Object.hash(runtimeType,failure);
}

@override
String toString() {
    return 'PhotoUploadState.choosing(failure: $failure)';
}


}

/// @nodoc
abstract mixin class $PhotoUploadChoosingCopyWith<$Res> implements $PhotoUploadStateCopyWith<$Res> {
  factory $PhotoUploadChoosingCopyWith(PhotoUploadChoosing value, $Res Function(PhotoUploadChoosing) _then) = _$PhotoUploadChoosingCopyWithImpl;
@useResult
$Res call({
 AppFailure? failure
});




}
/// @nodoc
class _$PhotoUploadChoosingCopyWithImpl<$Res>
    implements $PhotoUploadChoosingCopyWith<$Res> {
  _$PhotoUploadChoosingCopyWithImpl(this._self, this._then);

  final PhotoUploadChoosing _self;
  final $Res Function(PhotoUploadChoosing) _then;

/// Create a copy of PhotoUploadState
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? failure = freezed,}) {
  return _then(PhotoUploadChoosing(
failure: freezed == failure ? _self.failure : failure // ignore: cast_nullable_to_non_nullable
as AppFailure?,
  ));
}


}

/// @nodoc


class PhotoUploadPreparing implements PhotoUploadState {
  const PhotoUploadPreparing();
  






@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is PhotoUploadPreparing);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
    return 'PhotoUploadState.preparing()';
}


}




/// @nodoc


class PhotoUploadReady implements PhotoUploadState {
  const PhotoUploadReady(this.photo, this.details, {this.failure});
  

 final  PreparedPhoto photo;
 final  PhotoDetails details;
 final  AppFailure? failure;

/// Create a copy of PhotoUploadState
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$PhotoUploadReadyCopyWith<PhotoUploadReady> get copyWith => _$PhotoUploadReadyCopyWithImpl<PhotoUploadReady>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is PhotoUploadReady&&(identical(other.photo, photo) || other.photo == photo)&&(identical(other.details, details) || other.details == details)&&(identical(other.failure, failure) || other.failure == failure));
}


@override
int get hashCode {
    return Object.hash(runtimeType,photo,details,failure);
}

@override
String toString() {
    return 'PhotoUploadState.ready(photo: $photo, details: $details, failure: $failure)';
}


}

/// @nodoc
abstract mixin class $PhotoUploadReadyCopyWith<$Res> implements $PhotoUploadStateCopyWith<$Res> {
  factory $PhotoUploadReadyCopyWith(PhotoUploadReady value, $Res Function(PhotoUploadReady) _then) = _$PhotoUploadReadyCopyWithImpl;
@useResult
$Res call({
 PreparedPhoto photo, PhotoDetails details, AppFailure? failure
});


$PreparedPhotoCopyWith<$Res> get photo;$PhotoDetailsCopyWith<$Res> get details;

}
/// @nodoc
class _$PhotoUploadReadyCopyWithImpl<$Res>
    implements $PhotoUploadReadyCopyWith<$Res> {
  _$PhotoUploadReadyCopyWithImpl(this._self, this._then);

  final PhotoUploadReady _self;
  final $Res Function(PhotoUploadReady) _then;

/// Create a copy of PhotoUploadState
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? photo = null,Object? details = null,Object? failure = freezed,}) {
  return _then(PhotoUploadReady(
null == photo ? _self.photo : photo // ignore: cast_nullable_to_non_nullable
as PreparedPhoto,null == details ? _self.details : details // ignore: cast_nullable_to_non_nullable
as PhotoDetails,failure: freezed == failure ? _self.failure : failure // ignore: cast_nullable_to_non_nullable
as AppFailure?,
  ));
}

/// Create a copy of PhotoUploadState
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$PreparedPhotoCopyWith<$Res> get photo {
  
  return $PreparedPhotoCopyWith<$Res>(_self.photo, (value) {
    return _then(_self.copyWith(photo: value));
  });
}/// Create a copy of PhotoUploadState
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$PhotoDetailsCopyWith<$Res> get details {
  
  return $PhotoDetailsCopyWith<$Res>(_self.details, (value) {
    return _then(_self.copyWith(details: value));
  });
}
}

/// @nodoc


class PhotoUploadSending implements PhotoUploadState {
  const PhotoUploadSending(this.photo, this.details);
  

 final  PreparedPhoto photo;
 final  PhotoDetails details;

/// Create a copy of PhotoUploadState
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$PhotoUploadSendingCopyWith<PhotoUploadSending> get copyWith => _$PhotoUploadSendingCopyWithImpl<PhotoUploadSending>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is PhotoUploadSending&&(identical(other.photo, photo) || other.photo == photo)&&(identical(other.details, details) || other.details == details));
}


@override
int get hashCode {
    return Object.hash(runtimeType,photo,details);
}

@override
String toString() {
    return 'PhotoUploadState.sending(photo: $photo, details: $details)';
}


}

/// @nodoc
abstract mixin class $PhotoUploadSendingCopyWith<$Res> implements $PhotoUploadStateCopyWith<$Res> {
  factory $PhotoUploadSendingCopyWith(PhotoUploadSending value, $Res Function(PhotoUploadSending) _then) = _$PhotoUploadSendingCopyWithImpl;
@useResult
$Res call({
 PreparedPhoto photo, PhotoDetails details
});


$PreparedPhotoCopyWith<$Res> get photo;$PhotoDetailsCopyWith<$Res> get details;

}
/// @nodoc
class _$PhotoUploadSendingCopyWithImpl<$Res>
    implements $PhotoUploadSendingCopyWith<$Res> {
  _$PhotoUploadSendingCopyWithImpl(this._self, this._then);

  final PhotoUploadSending _self;
  final $Res Function(PhotoUploadSending) _then;

/// Create a copy of PhotoUploadState
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? photo = null,Object? details = null,}) {
  return _then(PhotoUploadSending(
null == photo ? _self.photo : photo // ignore: cast_nullable_to_non_nullable
as PreparedPhoto,null == details ? _self.details : details // ignore: cast_nullable_to_non_nullable
as PhotoDetails,
  ));
}

/// Create a copy of PhotoUploadState
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$PreparedPhotoCopyWith<$Res> get photo {
  
  return $PreparedPhotoCopyWith<$Res>(_self.photo, (value) {
    return _then(_self.copyWith(photo: value));
  });
}/// Create a copy of PhotoUploadState
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$PhotoDetailsCopyWith<$Res> get details {
  
  return $PhotoDetailsCopyWith<$Res>(_self.details, (value) {
    return _then(_self.copyWith(details: value));
  });
}
}

/// @nodoc


class PhotoUploadSent implements PhotoUploadState {
  const PhotoUploadSent(this.photo);
  

 final  AddedPhoto photo;

/// Create a copy of PhotoUploadState
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$PhotoUploadSentCopyWith<PhotoUploadSent> get copyWith => _$PhotoUploadSentCopyWithImpl<PhotoUploadSent>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is PhotoUploadSent&&(identical(other.photo, photo) || other.photo == photo));
}


@override
int get hashCode {
    return Object.hash(runtimeType,photo);
}

@override
String toString() {
    return 'PhotoUploadState.sent(photo: $photo)';
}


}

/// @nodoc
abstract mixin class $PhotoUploadSentCopyWith<$Res> implements $PhotoUploadStateCopyWith<$Res> {
  factory $PhotoUploadSentCopyWith(PhotoUploadSent value, $Res Function(PhotoUploadSent) _then) = _$PhotoUploadSentCopyWithImpl;
@useResult
$Res call({
 AddedPhoto photo
});


$AddedPhotoCopyWith<$Res> get photo;

}
/// @nodoc
class _$PhotoUploadSentCopyWithImpl<$Res>
    implements $PhotoUploadSentCopyWith<$Res> {
  _$PhotoUploadSentCopyWithImpl(this._self, this._then);

  final PhotoUploadSent _self;
  final $Res Function(PhotoUploadSent) _then;

/// Create a copy of PhotoUploadState
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? photo = null,}) {
  return _then(PhotoUploadSent(
null == photo ? _self.photo : photo // ignore: cast_nullable_to_non_nullable
as AddedPhoto,
  ));
}

/// Create a copy of PhotoUploadState
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$AddedPhotoCopyWith<$Res> get photo {
  
  return $AddedPhotoCopyWith<$Res>(_self.photo, (value) {
    return _then(_self.copyWith(photo: value));
  });
}
}

// dart format on
