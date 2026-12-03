// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'photos_state.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$PhotosView {

 SalonPhotos get photos; PhotoSection get section; String? get staffMemberId; List<CatalogPhoto> get portfolio; bool get portfolioLoading; AppFailure? get portfolioFailure;
/// Create a copy of PhotosView
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$PhotosViewCopyWith<PhotosView> get copyWith => _$PhotosViewCopyWithImpl<PhotosView>(this as PhotosView, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as PhotosView;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is PhotosView&&(identical(other.photos, _this.photos) || other.photos == _this.photos)&&(identical(other.section, _this.section) || other.section == _this.section)&&(identical(other.staffMemberId, _this.staffMemberId) || other.staffMemberId == _this.staffMemberId)&&const DeepCollectionEquality().equals(other.portfolio, _this.portfolio)&&(identical(other.portfolioLoading, _this.portfolioLoading) || other.portfolioLoading == _this.portfolioLoading)&&(identical(other.portfolioFailure, _this.portfolioFailure) || other.portfolioFailure == _this.portfolioFailure));
}


@override
int get hashCode {
  final _this = this as PhotosView;
  return Object.hash(runtimeType,_this.photos,_this.section,_this.staffMemberId,const DeepCollectionEquality().hash(_this.portfolio),_this.portfolioLoading,_this.portfolioFailure);
}

@override
String toString() {
  final _this = this as PhotosView;
  return 'PhotosView(photos: ${_this.photos}, section: ${_this.section}, staffMemberId: ${_this.staffMemberId}, portfolio: ${_this.portfolio}, portfolioLoading: ${_this.portfolioLoading}, portfolioFailure: ${_this.portfolioFailure})';
}


}

/// @nodoc
abstract mixin class $PhotosViewCopyWith<$Res>  {
  factory $PhotosViewCopyWith(PhotosView value, $Res Function(PhotosView) _then) = _$PhotosViewCopyWithImpl;
@useResult
$Res call({
 SalonPhotos photos, PhotoSection section, String? staffMemberId, List<CatalogPhoto> portfolio, bool portfolioLoading, AppFailure? portfolioFailure
});


$SalonPhotosCopyWith<$Res> get photos;

}
/// @nodoc
class _$PhotosViewCopyWithImpl<$Res>
    implements $PhotosViewCopyWith<$Res> {
  _$PhotosViewCopyWithImpl(this._self, this._then);

  final PhotosView _self;
  final $Res Function(PhotosView) _then;

/// Create a copy of PhotosView
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? photos = null,Object? section = null,Object? staffMemberId = freezed,Object? portfolio = null,Object? portfolioLoading = null,Object? portfolioFailure = freezed,}) {
  return _then(PhotosView(
photos: null == photos ? _self.photos : photos // ignore: cast_nullable_to_non_nullable
as SalonPhotos,section: null == section ? _self.section : section // ignore: cast_nullable_to_non_nullable
as PhotoSection,staffMemberId: freezed == staffMemberId ? _self.staffMemberId : staffMemberId // ignore: cast_nullable_to_non_nullable
as String?,portfolio: null == portfolio ? _self.portfolio : portfolio // ignore: cast_nullable_to_non_nullable
as List<CatalogPhoto>,portfolioLoading: null == portfolioLoading ? _self.portfolioLoading : portfolioLoading // ignore: cast_nullable_to_non_nullable
as bool,portfolioFailure: freezed == portfolioFailure ? _self.portfolioFailure : portfolioFailure // ignore: cast_nullable_to_non_nullable
as AppFailure?,
  ));
}
/// Create a copy of PhotosView
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$SalonPhotosCopyWith<$Res> get photos {
  
  return $SalonPhotosCopyWith<$Res>(_self.photos, (value) {
    return _then(_self.copyWith(photos: value));
  });
}
}


/// Adds pattern-matching-related methods to [PhotosView].
extension PhotosViewPatterns on PhotosView {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _PhotosView value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _PhotosView() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _PhotosView value)  $default,){
final _that = this;
switch (_that) {
case _PhotosView():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _PhotosView value)?  $default,){
final _that = this;
switch (_that) {
case _PhotosView() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( SalonPhotos photos,  PhotoSection section,  String? staffMemberId,  List<CatalogPhoto> portfolio,  bool portfolioLoading,  AppFailure? portfolioFailure)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _PhotosView() when $default != null:
return $default(_that.photos,_that.section,_that.staffMemberId,_that.portfolio,_that.portfolioLoading,_that.portfolioFailure);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( SalonPhotos photos,  PhotoSection section,  String? staffMemberId,  List<CatalogPhoto> portfolio,  bool portfolioLoading,  AppFailure? portfolioFailure)  $default,) {final _that = this;
switch (_that) {
case _PhotosView():
return $default(_that.photos,_that.section,_that.staffMemberId,_that.portfolio,_that.portfolioLoading,_that.portfolioFailure);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( SalonPhotos photos,  PhotoSection section,  String? staffMemberId,  List<CatalogPhoto> portfolio,  bool portfolioLoading,  AppFailure? portfolioFailure)?  $default,) {final _that = this;
switch (_that) {
case _PhotosView() when $default != null:
return $default(_that.photos,_that.section,_that.staffMemberId,_that.portfolio,_that.portfolioLoading,_that.portfolioFailure);case _:
  return null;

}
}

}

/// @nodoc


class _PhotosView extends PhotosView {
  const _PhotosView({required this.photos, this.section = PhotoSection.gallery, this.staffMemberId,  List<CatalogPhoto> portfolio = const [], this.portfolioLoading = false, this.portfolioFailure}): _portfolio = portfolio,super._();
  

@override final  SalonPhotos photos;
@override@JsonKey() final  PhotoSection section;
@override final  String? staffMemberId;
 final  List<CatalogPhoto> _portfolio;
@override@JsonKey() List<CatalogPhoto> get portfolio {
  if (_portfolio is EqualUnmodifiableListView) return _portfolio;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_portfolio);
}

@override@JsonKey() final  bool portfolioLoading;
@override final  AppFailure? portfolioFailure;

/// Create a copy of PhotosView
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$PhotosViewCopyWith<_PhotosView> get copyWith => __$PhotosViewCopyWithImpl<_PhotosView>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _PhotosView&&(identical(other.photos, photos) || other.photos == photos)&&(identical(other.section, section) || other.section == section)&&(identical(other.staffMemberId, staffMemberId) || other.staffMemberId == staffMemberId)&&const DeepCollectionEquality().equals(other.portfolio, _portfolio)&&(identical(other.portfolioLoading, portfolioLoading) || other.portfolioLoading == portfolioLoading)&&(identical(other.portfolioFailure, portfolioFailure) || other.portfolioFailure == portfolioFailure));
}


@override
int get hashCode {
    return Object.hash(runtimeType,photos,section,staffMemberId,const DeepCollectionEquality().hash(_portfolio),portfolioLoading,portfolioFailure);
}

@override
String toString() {
    return 'PhotosView(photos: $photos, section: $section, staffMemberId: $staffMemberId, portfolio: $portfolio, portfolioLoading: $portfolioLoading, portfolioFailure: $portfolioFailure)';
}


}

/// @nodoc
abstract mixin class _$PhotosViewCopyWith<$Res> implements $PhotosViewCopyWith<$Res> {
  factory _$PhotosViewCopyWith(_PhotosView value, $Res Function(_PhotosView) _then) = __$PhotosViewCopyWithImpl;
@override @useResult
$Res call({
 SalonPhotos photos, PhotoSection section, String? staffMemberId, List<CatalogPhoto> portfolio, bool portfolioLoading, AppFailure? portfolioFailure
});


@override $SalonPhotosCopyWith<$Res> get photos;

}
/// @nodoc
class __$PhotosViewCopyWithImpl<$Res>
    implements _$PhotosViewCopyWith<$Res> {
  __$PhotosViewCopyWithImpl(this._self, this._then);

  final _PhotosView _self;
  final $Res Function(_PhotosView) _then;

/// Create a copy of PhotosView
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? photos = null,Object? section = null,Object? staffMemberId = freezed,Object? portfolio = null,Object? portfolioLoading = null,Object? portfolioFailure = freezed,}) {
  return _then(_PhotosView(
photos: null == photos ? _self.photos : photos // ignore: cast_nullable_to_non_nullable
as SalonPhotos,section: null == section ? _self.section : section // ignore: cast_nullable_to_non_nullable
as PhotoSection,staffMemberId: freezed == staffMemberId ? _self.staffMemberId : staffMemberId // ignore: cast_nullable_to_non_nullable
as String?,portfolio: null == portfolio ? _self._portfolio : portfolio // ignore: cast_nullable_to_non_nullable
as List<CatalogPhoto>,portfolioLoading: null == portfolioLoading ? _self.portfolioLoading : portfolioLoading // ignore: cast_nullable_to_non_nullable
as bool,portfolioFailure: freezed == portfolioFailure ? _self.portfolioFailure : portfolioFailure // ignore: cast_nullable_to_non_nullable
as AppFailure?,
  ));
}

/// Create a copy of PhotosView
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$SalonPhotosCopyWith<$Res> get photos {
  
  return $SalonPhotosCopyWith<$Res>(_self.photos, (value) {
    return _then(_self.copyWith(photos: value));
  });
}
}

/// @nodoc
mixin _$PhotosState {





@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is PhotosState);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
    return 'PhotosState()';
}


}

/// @nodoc
class $PhotosStateCopyWith<$Res>  {
$PhotosStateCopyWith(PhotosState _, $Res Function(PhotosState) __);
}


/// Adds pattern-matching-related methods to [PhotosState].
extension PhotosStatePatterns on PhotosState {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>({TResult Function( PhotosLoading value)?  loading,TResult Function( PhotosFailure value)?  failure,TResult Function( PhotosSuccess value)?  success,required TResult orElse(),}){
final _that = this;
switch (_that) {
case PhotosLoading() when loading != null:
return loading(_that);case PhotosFailure() when failure != null:
return failure(_that);case PhotosSuccess() when success != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>({required TResult Function( PhotosLoading value)  loading,required TResult Function( PhotosFailure value)  failure,required TResult Function( PhotosSuccess value)  success,}){
final _that = this;
switch (_that) {
case PhotosLoading():
return loading(_that);case PhotosFailure():
return failure(_that);case PhotosSuccess():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>({TResult? Function( PhotosLoading value)?  loading,TResult? Function( PhotosFailure value)?  failure,TResult? Function( PhotosSuccess value)?  success,}){
final _that = this;
switch (_that) {
case PhotosLoading() when loading != null:
return loading(_that);case PhotosFailure() when failure != null:
return failure(_that);case PhotosSuccess() when success != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>({TResult Function()?  loading,TResult Function( AppFailure failure)?  failure,TResult Function( PhotosView view,  bool busy,  AppFailure? failure,  PhotosNotice? notice)?  success,required TResult orElse(),}) {final _that = this;
switch (_that) {
case PhotosLoading() when loading != null:
return loading();case PhotosFailure() when failure != null:
return failure(_that.failure);case PhotosSuccess() when success != null:
return success(_that.view,_that.busy,_that.failure,_that.notice);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>({required TResult Function()  loading,required TResult Function( AppFailure failure)  failure,required TResult Function( PhotosView view,  bool busy,  AppFailure? failure,  PhotosNotice? notice)  success,}) {final _that = this;
switch (_that) {
case PhotosLoading():
return loading();case PhotosFailure():
return failure(_that.failure);case PhotosSuccess():
return success(_that.view,_that.busy,_that.failure,_that.notice);}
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>({TResult? Function()?  loading,TResult? Function( AppFailure failure)?  failure,TResult? Function( PhotosView view,  bool busy,  AppFailure? failure,  PhotosNotice? notice)?  success,}) {final _that = this;
switch (_that) {
case PhotosLoading() when loading != null:
return loading();case PhotosFailure() when failure != null:
return failure(_that.failure);case PhotosSuccess() when success != null:
return success(_that.view,_that.busy,_that.failure,_that.notice);case _:
  return null;

}
}

}

/// @nodoc


class PhotosLoading implements PhotosState {
  const PhotosLoading();
  






@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is PhotosLoading);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
    return 'PhotosState.loading()';
}


}




/// @nodoc


class PhotosFailure implements PhotosState {
  const PhotosFailure(this.failure);
  

 final  AppFailure failure;

/// Create a copy of PhotosState
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$PhotosFailureCopyWith<PhotosFailure> get copyWith => _$PhotosFailureCopyWithImpl<PhotosFailure>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is PhotosFailure&&(identical(other.failure, failure) || other.failure == failure));
}


@override
int get hashCode {
    return Object.hash(runtimeType,failure);
}

@override
String toString() {
    return 'PhotosState.failure(failure: $failure)';
}


}

/// @nodoc
abstract mixin class $PhotosFailureCopyWith<$Res> implements $PhotosStateCopyWith<$Res> {
  factory $PhotosFailureCopyWith(PhotosFailure value, $Res Function(PhotosFailure) _then) = _$PhotosFailureCopyWithImpl;
@useResult
$Res call({
 AppFailure failure
});




}
/// @nodoc
class _$PhotosFailureCopyWithImpl<$Res>
    implements $PhotosFailureCopyWith<$Res> {
  _$PhotosFailureCopyWithImpl(this._self, this._then);

  final PhotosFailure _self;
  final $Res Function(PhotosFailure) _then;

/// Create a copy of PhotosState
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? failure = null,}) {
  return _then(PhotosFailure(
null == failure ? _self.failure : failure // ignore: cast_nullable_to_non_nullable
as AppFailure,
  ));
}


}

/// @nodoc


class PhotosSuccess implements PhotosState {
  const PhotosSuccess(this.view, {this.busy = false, this.failure, this.notice});
  

 final  PhotosView view;
@JsonKey() final  bool busy;
 final  AppFailure? failure;
 final  PhotosNotice? notice;

/// Create a copy of PhotosState
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$PhotosSuccessCopyWith<PhotosSuccess> get copyWith => _$PhotosSuccessCopyWithImpl<PhotosSuccess>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is PhotosSuccess&&(identical(other.view, view) || other.view == view)&&(identical(other.busy, busy) || other.busy == busy)&&(identical(other.failure, failure) || other.failure == failure)&&(identical(other.notice, notice) || other.notice == notice));
}


@override
int get hashCode {
    return Object.hash(runtimeType,view,busy,failure,notice);
}

@override
String toString() {
    return 'PhotosState.success(view: $view, busy: $busy, failure: $failure, notice: $notice)';
}


}

/// @nodoc
abstract mixin class $PhotosSuccessCopyWith<$Res> implements $PhotosStateCopyWith<$Res> {
  factory $PhotosSuccessCopyWith(PhotosSuccess value, $Res Function(PhotosSuccess) _then) = _$PhotosSuccessCopyWithImpl;
@useResult
$Res call({
 PhotosView view, bool busy, AppFailure? failure, PhotosNotice? notice
});


$PhotosViewCopyWith<$Res> get view;

}
/// @nodoc
class _$PhotosSuccessCopyWithImpl<$Res>
    implements $PhotosSuccessCopyWith<$Res> {
  _$PhotosSuccessCopyWithImpl(this._self, this._then);

  final PhotosSuccess _self;
  final $Res Function(PhotosSuccess) _then;

/// Create a copy of PhotosState
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? view = null,Object? busy = null,Object? failure = freezed,Object? notice = freezed,}) {
  return _then(PhotosSuccess(
null == view ? _self.view : view // ignore: cast_nullable_to_non_nullable
as PhotosView,busy: null == busy ? _self.busy : busy // ignore: cast_nullable_to_non_nullable
as bool,failure: freezed == failure ? _self.failure : failure // ignore: cast_nullable_to_non_nullable
as AppFailure?,notice: freezed == notice ? _self.notice : notice // ignore: cast_nullable_to_non_nullable
as PhotosNotice?,
  ));
}

/// Create a copy of PhotosState
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$PhotosViewCopyWith<$Res> get view {
  
  return $PhotosViewCopyWith<$Res>(_self.view, (value) {
    return _then(_self.copyWith(view: value));
  });
}
}

// dart format on
