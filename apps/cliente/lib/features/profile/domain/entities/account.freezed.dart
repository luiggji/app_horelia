// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'account.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$Account {

/// Full name.
 PersonName get name;/// Mobile number with WhatsApp.
 BrazilianMobilePhone get phone;/// The e-mail of the account. It is not changed in the app.
 String get email;/// Where her photo is: an asset path or a URL. Null without one.
 String? get photoRef;/// The ways of signing in linked to the account.
 Set<SignInMethod> get signInMethods;
/// Create a copy of Account
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$AccountCopyWith<Account> get copyWith => _$AccountCopyWithImpl<Account>(this as Account, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as Account;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is Account&&(identical(other.name, _this.name) || other.name == _this.name)&&(identical(other.phone, _this.phone) || other.phone == _this.phone)&&(identical(other.email, _this.email) || other.email == _this.email)&&(identical(other.photoRef, _this.photoRef) || other.photoRef == _this.photoRef)&&const DeepCollectionEquality().equals(other.signInMethods, _this.signInMethods));
}


@override
int get hashCode {
  final _this = this as Account;
  return Object.hash(runtimeType,_this.name,_this.phone,_this.email,_this.photoRef,const DeepCollectionEquality().hash(_this.signInMethods));
}

@override
String toString() {
  final _this = this as Account;
  return 'Account(name: ${_this.name}, phone: ${_this.phone}, email: ${_this.email}, photoRef: ${_this.photoRef}, signInMethods: ${_this.signInMethods})';
}


}

/// @nodoc
abstract mixin class $AccountCopyWith<$Res>  {
  factory $AccountCopyWith(Account value, $Res Function(Account) _then) = _$AccountCopyWithImpl;
@useResult
$Res call({
 PersonName name, BrazilianMobilePhone phone, String email, String? photoRef, Set<SignInMethod> signInMethods
});




}
/// @nodoc
class _$AccountCopyWithImpl<$Res>
    implements $AccountCopyWith<$Res> {
  _$AccountCopyWithImpl(this._self, this._then);

  final Account _self;
  final $Res Function(Account) _then;

/// Create a copy of Account
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? name = null,Object? phone = null,Object? email = null,Object? photoRef = freezed,Object? signInMethods = null,}) {
  return _then(Account(
name: null == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as PersonName,phone: null == phone ? _self.phone : phone // ignore: cast_nullable_to_non_nullable
as BrazilianMobilePhone,email: null == email ? _self.email : email // ignore: cast_nullable_to_non_nullable
as String,photoRef: freezed == photoRef ? _self.photoRef : photoRef // ignore: cast_nullable_to_non_nullable
as String?,signInMethods: null == signInMethods ? _self.signInMethods : signInMethods // ignore: cast_nullable_to_non_nullable
as Set<SignInMethod>,
  ));
}

}


/// Adds pattern-matching-related methods to [Account].
extension AccountPatterns on Account {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _Account value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _Account() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _Account value)  $default,){
final _that = this;
switch (_that) {
case _Account():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _Account value)?  $default,){
final _that = this;
switch (_that) {
case _Account() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( PersonName name,  BrazilianMobilePhone phone,  String email,  String? photoRef,  Set<SignInMethod> signInMethods)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _Account() when $default != null:
return $default(_that.name,_that.phone,_that.email,_that.photoRef,_that.signInMethods);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( PersonName name,  BrazilianMobilePhone phone,  String email,  String? photoRef,  Set<SignInMethod> signInMethods)  $default,) {final _that = this;
switch (_that) {
case _Account():
return $default(_that.name,_that.phone,_that.email,_that.photoRef,_that.signInMethods);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( PersonName name,  BrazilianMobilePhone phone,  String email,  String? photoRef,  Set<SignInMethod> signInMethods)?  $default,) {final _that = this;
switch (_that) {
case _Account() when $default != null:
return $default(_that.name,_that.phone,_that.email,_that.photoRef,_that.signInMethods);case _:
  return null;

}
}

}

/// @nodoc


class _Account implements Account {
  const _Account({required this.name, required this.phone, required this.email, this.photoRef,  Set<SignInMethod> signInMethods = const <SignInMethod>{}}): _signInMethods = signInMethods;
  

/// Full name.
@override final  PersonName name;
/// Mobile number with WhatsApp.
@override final  BrazilianMobilePhone phone;
/// The e-mail of the account. It is not changed in the app.
@override final  String email;
/// Where her photo is: an asset path or a URL. Null without one.
@override final  String? photoRef;
/// The ways of signing in linked to the account.
 final  Set<SignInMethod> _signInMethods;
/// The ways of signing in linked to the account.
@override@JsonKey() Set<SignInMethod> get signInMethods {
  if (_signInMethods is EqualUnmodifiableSetView) return _signInMethods;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableSetView(_signInMethods);
}


/// Create a copy of Account
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$AccountCopyWith<_Account> get copyWith => __$AccountCopyWithImpl<_Account>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _Account&&(identical(other.name, name) || other.name == name)&&(identical(other.phone, phone) || other.phone == phone)&&(identical(other.email, email) || other.email == email)&&(identical(other.photoRef, photoRef) || other.photoRef == photoRef)&&const DeepCollectionEquality().equals(other.signInMethods, _signInMethods));
}


@override
int get hashCode {
    return Object.hash(runtimeType,name,phone,email,photoRef,const DeepCollectionEquality().hash(_signInMethods));
}

@override
String toString() {
    return 'Account(name: $name, phone: $phone, email: $email, photoRef: $photoRef, signInMethods: $signInMethods)';
}


}

/// @nodoc
abstract mixin class _$AccountCopyWith<$Res> implements $AccountCopyWith<$Res> {
  factory _$AccountCopyWith(_Account value, $Res Function(_Account) _then) = __$AccountCopyWithImpl;
@override @useResult
$Res call({
 PersonName name, BrazilianMobilePhone phone, String email, String? photoRef, Set<SignInMethod> signInMethods
});




}
/// @nodoc
class __$AccountCopyWithImpl<$Res>
    implements _$AccountCopyWith<$Res> {
  __$AccountCopyWithImpl(this._self, this._then);

  final _Account _self;
  final $Res Function(_Account) _then;

/// Create a copy of Account
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? name = null,Object? phone = null,Object? email = null,Object? photoRef = freezed,Object? signInMethods = null,}) {
  return _then(_Account(
name: null == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as PersonName,phone: null == phone ? _self.phone : phone // ignore: cast_nullable_to_non_nullable
as BrazilianMobilePhone,email: null == email ? _self.email : email // ignore: cast_nullable_to_non_nullable
as String,photoRef: freezed == photoRef ? _self.photoRef : photoRef // ignore: cast_nullable_to_non_nullable
as String?,signInMethods: null == signInMethods ? _self._signInMethods : signInMethods // ignore: cast_nullable_to_non_nullable
as Set<SignInMethod>,
  ));
}


}

/// @nodoc
mixin _$AccountDeletionSummary {

/// Her first name, for the goodbye.
 String get firstName;/// The appointments still ahead, which are cancelled with the account.
 int get upcomingAppointments;/// The e-mail of the account, where the code that confirms the deletion
/// goes (FR-028).
 String get email;/// The establishments where she is the only active owner and that are
/// in review, approved or suspended: while there is one, the account
/// cannot be deleted, and no code is sent (spec 003, research R3).
 List<String> get blockingEstablishments;/// The drafts of establishments where she is the only owner, closed with
/// the account (P1).
 List<String> get draftsToClose;/// How many of her devices get notifications today: they stop on all of
/// them with the account (spec 006, FR-040).
 int get pushDevices;/// Her reviews on the air: they stay, without her name (spec 007,
/// rule 12).
 int get liveReviews;/// The photos of those reviews: they are deleted.
 int get reviewPhotos;
/// Create a copy of AccountDeletionSummary
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$AccountDeletionSummaryCopyWith<AccountDeletionSummary> get copyWith => _$AccountDeletionSummaryCopyWithImpl<AccountDeletionSummary>(this as AccountDeletionSummary, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as AccountDeletionSummary;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is AccountDeletionSummary&&(identical(other.firstName, _this.firstName) || other.firstName == _this.firstName)&&(identical(other.upcomingAppointments, _this.upcomingAppointments) || other.upcomingAppointments == _this.upcomingAppointments)&&(identical(other.email, _this.email) || other.email == _this.email)&&const DeepCollectionEquality().equals(other.blockingEstablishments, _this.blockingEstablishments)&&const DeepCollectionEquality().equals(other.draftsToClose, _this.draftsToClose)&&(identical(other.pushDevices, _this.pushDevices) || other.pushDevices == _this.pushDevices)&&(identical(other.liveReviews, _this.liveReviews) || other.liveReviews == _this.liveReviews)&&(identical(other.reviewPhotos, _this.reviewPhotos) || other.reviewPhotos == _this.reviewPhotos));
}


@override
int get hashCode {
  final _this = this as AccountDeletionSummary;
  return Object.hash(runtimeType,_this.firstName,_this.upcomingAppointments,_this.email,const DeepCollectionEquality().hash(_this.blockingEstablishments),const DeepCollectionEquality().hash(_this.draftsToClose),_this.pushDevices,_this.liveReviews,_this.reviewPhotos);
}

@override
String toString() {
  final _this = this as AccountDeletionSummary;
  return 'AccountDeletionSummary(firstName: ${_this.firstName}, upcomingAppointments: ${_this.upcomingAppointments}, email: ${_this.email}, blockingEstablishments: ${_this.blockingEstablishments}, draftsToClose: ${_this.draftsToClose}, pushDevices: ${_this.pushDevices}, liveReviews: ${_this.liveReviews}, reviewPhotos: ${_this.reviewPhotos})';
}


}

/// @nodoc
abstract mixin class $AccountDeletionSummaryCopyWith<$Res>  {
  factory $AccountDeletionSummaryCopyWith(AccountDeletionSummary value, $Res Function(AccountDeletionSummary) _then) = _$AccountDeletionSummaryCopyWithImpl;
@useResult
$Res call({
 String firstName, int upcomingAppointments, String email, List<String> blockingEstablishments, List<String> draftsToClose, int pushDevices, int liveReviews, int reviewPhotos
});




}
/// @nodoc
class _$AccountDeletionSummaryCopyWithImpl<$Res>
    implements $AccountDeletionSummaryCopyWith<$Res> {
  _$AccountDeletionSummaryCopyWithImpl(this._self, this._then);

  final AccountDeletionSummary _self;
  final $Res Function(AccountDeletionSummary) _then;

/// Create a copy of AccountDeletionSummary
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? firstName = null,Object? upcomingAppointments = null,Object? email = null,Object? blockingEstablishments = null,Object? draftsToClose = null,Object? pushDevices = null,Object? liveReviews = null,Object? reviewPhotos = null,}) {
  return _then(AccountDeletionSummary(
firstName: null == firstName ? _self.firstName : firstName // ignore: cast_nullable_to_non_nullable
as String,upcomingAppointments: null == upcomingAppointments ? _self.upcomingAppointments : upcomingAppointments // ignore: cast_nullable_to_non_nullable
as int,email: null == email ? _self.email : email // ignore: cast_nullable_to_non_nullable
as String,blockingEstablishments: null == blockingEstablishments ? _self.blockingEstablishments : blockingEstablishments // ignore: cast_nullable_to_non_nullable
as List<String>,draftsToClose: null == draftsToClose ? _self.draftsToClose : draftsToClose // ignore: cast_nullable_to_non_nullable
as List<String>,pushDevices: null == pushDevices ? _self.pushDevices : pushDevices // ignore: cast_nullable_to_non_nullable
as int,liveReviews: null == liveReviews ? _self.liveReviews : liveReviews // ignore: cast_nullable_to_non_nullable
as int,reviewPhotos: null == reviewPhotos ? _self.reviewPhotos : reviewPhotos // ignore: cast_nullable_to_non_nullable
as int,
  ));
}

}


/// Adds pattern-matching-related methods to [AccountDeletionSummary].
extension AccountDeletionSummaryPatterns on AccountDeletionSummary {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _AccountDeletionSummary value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _AccountDeletionSummary() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _AccountDeletionSummary value)  $default,){
final _that = this;
switch (_that) {
case _AccountDeletionSummary():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _AccountDeletionSummary value)?  $default,){
final _that = this;
switch (_that) {
case _AccountDeletionSummary() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String firstName,  int upcomingAppointments,  String email,  List<String> blockingEstablishments,  List<String> draftsToClose,  int pushDevices,  int liveReviews,  int reviewPhotos)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _AccountDeletionSummary() when $default != null:
return $default(_that.firstName,_that.upcomingAppointments,_that.email,_that.blockingEstablishments,_that.draftsToClose,_that.pushDevices,_that.liveReviews,_that.reviewPhotos);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String firstName,  int upcomingAppointments,  String email,  List<String> blockingEstablishments,  List<String> draftsToClose,  int pushDevices,  int liveReviews,  int reviewPhotos)  $default,) {final _that = this;
switch (_that) {
case _AccountDeletionSummary():
return $default(_that.firstName,_that.upcomingAppointments,_that.email,_that.blockingEstablishments,_that.draftsToClose,_that.pushDevices,_that.liveReviews,_that.reviewPhotos);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String firstName,  int upcomingAppointments,  String email,  List<String> blockingEstablishments,  List<String> draftsToClose,  int pushDevices,  int liveReviews,  int reviewPhotos)?  $default,) {final _that = this;
switch (_that) {
case _AccountDeletionSummary() when $default != null:
return $default(_that.firstName,_that.upcomingAppointments,_that.email,_that.blockingEstablishments,_that.draftsToClose,_that.pushDevices,_that.liveReviews,_that.reviewPhotos);case _:
  return null;

}
}

}

/// @nodoc


class _AccountDeletionSummary implements AccountDeletionSummary {
  const _AccountDeletionSummary({required this.firstName, required this.upcomingAppointments, required this.email,  List<String> blockingEstablishments = const <String>[],  List<String> draftsToClose = const <String>[], this.pushDevices = 0, this.liveReviews = 0, this.reviewPhotos = 0}): _blockingEstablishments = blockingEstablishments,_draftsToClose = draftsToClose;
  

/// Her first name, for the goodbye.
@override final  String firstName;
/// The appointments still ahead, which are cancelled with the account.
@override final  int upcomingAppointments;
/// The e-mail of the account, where the code that confirms the deletion
/// goes (FR-028).
@override final  String email;
/// The establishments where she is the only active owner and that are
/// in review, approved or suspended: while there is one, the account
/// cannot be deleted, and no code is sent (spec 003, research R3).
 final  List<String> _blockingEstablishments;
/// The establishments where she is the only active owner and that are
/// in review, approved or suspended: while there is one, the account
/// cannot be deleted, and no code is sent (spec 003, research R3).
@override@JsonKey() List<String> get blockingEstablishments {
  if (_blockingEstablishments is EqualUnmodifiableListView) return _blockingEstablishments;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_blockingEstablishments);
}

/// The drafts of establishments where she is the only owner, closed with
/// the account (P1).
 final  List<String> _draftsToClose;
/// The drafts of establishments where she is the only owner, closed with
/// the account (P1).
@override@JsonKey() List<String> get draftsToClose {
  if (_draftsToClose is EqualUnmodifiableListView) return _draftsToClose;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_draftsToClose);
}

/// How many of her devices get notifications today: they stop on all of
/// them with the account (spec 006, FR-040).
@override@JsonKey() final  int pushDevices;
/// Her reviews on the air: they stay, without her name (spec 007,
/// rule 12).
@override@JsonKey() final  int liveReviews;
/// The photos of those reviews: they are deleted.
@override@JsonKey() final  int reviewPhotos;

/// Create a copy of AccountDeletionSummary
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$AccountDeletionSummaryCopyWith<_AccountDeletionSummary> get copyWith => __$AccountDeletionSummaryCopyWithImpl<_AccountDeletionSummary>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _AccountDeletionSummary&&(identical(other.firstName, firstName) || other.firstName == firstName)&&(identical(other.upcomingAppointments, upcomingAppointments) || other.upcomingAppointments == upcomingAppointments)&&(identical(other.email, email) || other.email == email)&&const DeepCollectionEquality().equals(other.blockingEstablishments, _blockingEstablishments)&&const DeepCollectionEquality().equals(other.draftsToClose, _draftsToClose)&&(identical(other.pushDevices, pushDevices) || other.pushDevices == pushDevices)&&(identical(other.liveReviews, liveReviews) || other.liveReviews == liveReviews)&&(identical(other.reviewPhotos, reviewPhotos) || other.reviewPhotos == reviewPhotos));
}


@override
int get hashCode {
    return Object.hash(runtimeType,firstName,upcomingAppointments,email,const DeepCollectionEquality().hash(_blockingEstablishments),const DeepCollectionEquality().hash(_draftsToClose),pushDevices,liveReviews,reviewPhotos);
}

@override
String toString() {
    return 'AccountDeletionSummary(firstName: $firstName, upcomingAppointments: $upcomingAppointments, email: $email, blockingEstablishments: $blockingEstablishments, draftsToClose: $draftsToClose, pushDevices: $pushDevices, liveReviews: $liveReviews, reviewPhotos: $reviewPhotos)';
}


}

/// @nodoc
abstract mixin class _$AccountDeletionSummaryCopyWith<$Res> implements $AccountDeletionSummaryCopyWith<$Res> {
  factory _$AccountDeletionSummaryCopyWith(_AccountDeletionSummary value, $Res Function(_AccountDeletionSummary) _then) = __$AccountDeletionSummaryCopyWithImpl;
@override @useResult
$Res call({
 String firstName, int upcomingAppointments, String email, List<String> blockingEstablishments, List<String> draftsToClose, int pushDevices, int liveReviews, int reviewPhotos
});




}
/// @nodoc
class __$AccountDeletionSummaryCopyWithImpl<$Res>
    implements _$AccountDeletionSummaryCopyWith<$Res> {
  __$AccountDeletionSummaryCopyWithImpl(this._self, this._then);

  final _AccountDeletionSummary _self;
  final $Res Function(_AccountDeletionSummary) _then;

/// Create a copy of AccountDeletionSummary
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? firstName = null,Object? upcomingAppointments = null,Object? email = null,Object? blockingEstablishments = null,Object? draftsToClose = null,Object? pushDevices = null,Object? liveReviews = null,Object? reviewPhotos = null,}) {
  return _then(_AccountDeletionSummary(
firstName: null == firstName ? _self.firstName : firstName // ignore: cast_nullable_to_non_nullable
as String,upcomingAppointments: null == upcomingAppointments ? _self.upcomingAppointments : upcomingAppointments // ignore: cast_nullable_to_non_nullable
as int,email: null == email ? _self.email : email // ignore: cast_nullable_to_non_nullable
as String,blockingEstablishments: null == blockingEstablishments ? _self._blockingEstablishments : blockingEstablishments // ignore: cast_nullable_to_non_nullable
as List<String>,draftsToClose: null == draftsToClose ? _self._draftsToClose : draftsToClose // ignore: cast_nullable_to_non_nullable
as List<String>,pushDevices: null == pushDevices ? _self.pushDevices : pushDevices // ignore: cast_nullable_to_non_nullable
as int,liveReviews: null == liveReviews ? _self.liveReviews : liveReviews // ignore: cast_nullable_to_non_nullable
as int,reviewPhotos: null == reviewPhotos ? _self.reviewPhotos : reviewPhotos // ignore: cast_nullable_to_non_nullable
as int,
  ));
}


}

/// @nodoc
mixin _$DataCopyRequest {

/// When it was asked, in UTC.
 DateTime get requestedAt;/// A request was already open: this is the same one.
 bool get alreadyRequested;
/// Create a copy of DataCopyRequest
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$DataCopyRequestCopyWith<DataCopyRequest> get copyWith => _$DataCopyRequestCopyWithImpl<DataCopyRequest>(this as DataCopyRequest, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as DataCopyRequest;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is DataCopyRequest&&(identical(other.requestedAt, _this.requestedAt) || other.requestedAt == _this.requestedAt)&&(identical(other.alreadyRequested, _this.alreadyRequested) || other.alreadyRequested == _this.alreadyRequested));
}


@override
int get hashCode {
  final _this = this as DataCopyRequest;
  return Object.hash(runtimeType,_this.requestedAt,_this.alreadyRequested);
}

@override
String toString() {
  final _this = this as DataCopyRequest;
  return 'DataCopyRequest(requestedAt: ${_this.requestedAt}, alreadyRequested: ${_this.alreadyRequested})';
}


}

/// @nodoc
abstract mixin class $DataCopyRequestCopyWith<$Res>  {
  factory $DataCopyRequestCopyWith(DataCopyRequest value, $Res Function(DataCopyRequest) _then) = _$DataCopyRequestCopyWithImpl;
@useResult
$Res call({
 DateTime requestedAt, bool alreadyRequested
});




}
/// @nodoc
class _$DataCopyRequestCopyWithImpl<$Res>
    implements $DataCopyRequestCopyWith<$Res> {
  _$DataCopyRequestCopyWithImpl(this._self, this._then);

  final DataCopyRequest _self;
  final $Res Function(DataCopyRequest) _then;

/// Create a copy of DataCopyRequest
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? requestedAt = null,Object? alreadyRequested = null,}) {
  return _then(DataCopyRequest(
requestedAt: null == requestedAt ? _self.requestedAt : requestedAt // ignore: cast_nullable_to_non_nullable
as DateTime,alreadyRequested: null == alreadyRequested ? _self.alreadyRequested : alreadyRequested // ignore: cast_nullable_to_non_nullable
as bool,
  ));
}

}


/// Adds pattern-matching-related methods to [DataCopyRequest].
extension DataCopyRequestPatterns on DataCopyRequest {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _DataCopyRequest value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _DataCopyRequest() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _DataCopyRequest value)  $default,){
final _that = this;
switch (_that) {
case _DataCopyRequest():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _DataCopyRequest value)?  $default,){
final _that = this;
switch (_that) {
case _DataCopyRequest() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( DateTime requestedAt,  bool alreadyRequested)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _DataCopyRequest() when $default != null:
return $default(_that.requestedAt,_that.alreadyRequested);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( DateTime requestedAt,  bool alreadyRequested)  $default,) {final _that = this;
switch (_that) {
case _DataCopyRequest():
return $default(_that.requestedAt,_that.alreadyRequested);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( DateTime requestedAt,  bool alreadyRequested)?  $default,) {final _that = this;
switch (_that) {
case _DataCopyRequest() when $default != null:
return $default(_that.requestedAt,_that.alreadyRequested);case _:
  return null;

}
}

}

/// @nodoc


class _DataCopyRequest implements DataCopyRequest {
  const _DataCopyRequest({required this.requestedAt, this.alreadyRequested = false});
  

/// When it was asked, in UTC.
@override final  DateTime requestedAt;
/// A request was already open: this is the same one.
@override@JsonKey() final  bool alreadyRequested;

/// Create a copy of DataCopyRequest
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$DataCopyRequestCopyWith<_DataCopyRequest> get copyWith => __$DataCopyRequestCopyWithImpl<_DataCopyRequest>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _DataCopyRequest&&(identical(other.requestedAt, requestedAt) || other.requestedAt == requestedAt)&&(identical(other.alreadyRequested, alreadyRequested) || other.alreadyRequested == alreadyRequested));
}


@override
int get hashCode {
    return Object.hash(runtimeType,requestedAt,alreadyRequested);
}

@override
String toString() {
    return 'DataCopyRequest(requestedAt: $requestedAt, alreadyRequested: $alreadyRequested)';
}


}

/// @nodoc
abstract mixin class _$DataCopyRequestCopyWith<$Res> implements $DataCopyRequestCopyWith<$Res> {
  factory _$DataCopyRequestCopyWith(_DataCopyRequest value, $Res Function(_DataCopyRequest) _then) = __$DataCopyRequestCopyWithImpl;
@override @useResult
$Res call({
 DateTime requestedAt, bool alreadyRequested
});




}
/// @nodoc
class __$DataCopyRequestCopyWithImpl<$Res>
    implements _$DataCopyRequestCopyWith<$Res> {
  __$DataCopyRequestCopyWithImpl(this._self, this._then);

  final _DataCopyRequest _self;
  final $Res Function(_DataCopyRequest) _then;

/// Create a copy of DataCopyRequest
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? requestedAt = null,Object? alreadyRequested = null,}) {
  return _then(_DataCopyRequest(
requestedAt: null == requestedAt ? _self.requestedAt : requestedAt // ignore: cast_nullable_to_non_nullable
as DateTime,alreadyRequested: null == alreadyRequested ? _self.alreadyRequested : alreadyRequested // ignore: cast_nullable_to_non_nullable
as bool,
  ));
}


}

// dart format on
