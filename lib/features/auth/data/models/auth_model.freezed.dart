// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'auth_model.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$AuthModel {

@JsonKey(name: "message") String? get message;@JsonKey(name: "access_token") String get accessToken;@JsonKey(name: "refresh_token") String? get refreshToken;@JsonKey(name: "token_type") String? get tokenType;@JsonKey(name: "is_initial_quiz_completed", readValue: _readNullableBool) bool? get isInitialQuizCompleted;@JsonKey(name: "is_initial_quiz_filled", readValue: _readNullableBool) bool? get isInitialQuizFilled;@JsonKey(name: "needs_data_update", readValue: _readNullableBool) bool? get needsDataUpdate;@JsonKey(name: "is_data_updated", readValue: _readNullableBool) bool? get isDataUpdated;@JsonKey(name: "data_updated_at", readValue: _readNullableString) String? get dataUpdatedAt;@JsonKey(name: "completion_percentage", readValue: _readNullableInt) int? get completionPercentage;@JsonKey(name: "user") UserModel get user;
/// Create a copy of AuthModel
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$AuthModelCopyWith<AuthModel> get copyWith => _$AuthModelCopyWithImpl<AuthModel>(this as AuthModel, _$identity);

  /// Serializes this AuthModel to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as AuthModel;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is AuthModel&&(identical(other.message, _this.message) || other.message == _this.message)&&(identical(other.accessToken, _this.accessToken) || other.accessToken == _this.accessToken)&&(identical(other.refreshToken, _this.refreshToken) || other.refreshToken == _this.refreshToken)&&(identical(other.tokenType, _this.tokenType) || other.tokenType == _this.tokenType)&&(identical(other.isInitialQuizCompleted, _this.isInitialQuizCompleted) || other.isInitialQuizCompleted == _this.isInitialQuizCompleted)&&(identical(other.isInitialQuizFilled, _this.isInitialQuizFilled) || other.isInitialQuizFilled == _this.isInitialQuizFilled)&&(identical(other.needsDataUpdate, _this.needsDataUpdate) || other.needsDataUpdate == _this.needsDataUpdate)&&(identical(other.isDataUpdated, _this.isDataUpdated) || other.isDataUpdated == _this.isDataUpdated)&&(identical(other.dataUpdatedAt, _this.dataUpdatedAt) || other.dataUpdatedAt == _this.dataUpdatedAt)&&(identical(other.completionPercentage, _this.completionPercentage) || other.completionPercentage == _this.completionPercentage)&&(identical(other.user, _this.user) || other.user == _this.user));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as AuthModel;
  return Object.hash(runtimeType,_this.message,_this.accessToken,_this.refreshToken,_this.tokenType,_this.isInitialQuizCompleted,_this.isInitialQuizFilled,_this.needsDataUpdate,_this.isDataUpdated,_this.dataUpdatedAt,_this.completionPercentage,_this.user);
}

@override
String toString() {
  final _this = this as AuthModel;
  return 'AuthModel(message: ${_this.message}, accessToken: ${_this.accessToken}, refreshToken: ${_this.refreshToken}, tokenType: ${_this.tokenType}, isInitialQuizCompleted: ${_this.isInitialQuizCompleted}, isInitialQuizFilled: ${_this.isInitialQuizFilled}, needsDataUpdate: ${_this.needsDataUpdate}, isDataUpdated: ${_this.isDataUpdated}, dataUpdatedAt: ${_this.dataUpdatedAt}, completionPercentage: ${_this.completionPercentage}, user: ${_this.user})';
}


}

/// @nodoc
abstract mixin class $AuthModelCopyWith<$Res>  {
  factory $AuthModelCopyWith(AuthModel value, $Res Function(AuthModel) _then) = _$AuthModelCopyWithImpl;
@useResult
$Res call({
@JsonKey(name: "message") String? message,@JsonKey(name: "access_token") String accessToken,@JsonKey(name: "refresh_token") String? refreshToken,@JsonKey(name: "token_type") String? tokenType,@JsonKey(name: "is_initial_quiz_completed", readValue: _readNullableBool) bool? isInitialQuizCompleted,@JsonKey(name: "is_initial_quiz_filled", readValue: _readNullableBool) bool? isInitialQuizFilled,@JsonKey(name: "needs_data_update", readValue: _readNullableBool) bool? needsDataUpdate,@JsonKey(name: "is_data_updated", readValue: _readNullableBool) bool? isDataUpdated,@JsonKey(name: "data_updated_at", readValue: _readNullableString) String? dataUpdatedAt,@JsonKey(name: "completion_percentage", readValue: _readNullableInt) int? completionPercentage,@JsonKey(name: "user") UserModel user
});


$UserModelCopyWith<$Res> get user;

}
/// @nodoc
class _$AuthModelCopyWithImpl<$Res>
    implements $AuthModelCopyWith<$Res> {
  _$AuthModelCopyWithImpl(this._self, this._then);

  final AuthModel _self;
  final $Res Function(AuthModel) _then;

/// Create a copy of AuthModel
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? message = freezed,Object? accessToken = null,Object? refreshToken = freezed,Object? tokenType = freezed,Object? isInitialQuizCompleted = freezed,Object? isInitialQuizFilled = freezed,Object? needsDataUpdate = freezed,Object? isDataUpdated = freezed,Object? dataUpdatedAt = freezed,Object? completionPercentage = freezed,Object? user = null,}) {
  return _then(AuthModel(
message: freezed == message ? _self.message : message // ignore: cast_nullable_to_non_nullable
as String?,accessToken: null == accessToken ? _self.accessToken : accessToken // ignore: cast_nullable_to_non_nullable
as String,refreshToken: freezed == refreshToken ? _self.refreshToken : refreshToken // ignore: cast_nullable_to_non_nullable
as String?,tokenType: freezed == tokenType ? _self.tokenType : tokenType // ignore: cast_nullable_to_non_nullable
as String?,isInitialQuizCompleted: freezed == isInitialQuizCompleted ? _self.isInitialQuizCompleted : isInitialQuizCompleted // ignore: cast_nullable_to_non_nullable
as bool?,isInitialQuizFilled: freezed == isInitialQuizFilled ? _self.isInitialQuizFilled : isInitialQuizFilled // ignore: cast_nullable_to_non_nullable
as bool?,needsDataUpdate: freezed == needsDataUpdate ? _self.needsDataUpdate : needsDataUpdate // ignore: cast_nullable_to_non_nullable
as bool?,isDataUpdated: freezed == isDataUpdated ? _self.isDataUpdated : isDataUpdated // ignore: cast_nullable_to_non_nullable
as bool?,dataUpdatedAt: freezed == dataUpdatedAt ? _self.dataUpdatedAt : dataUpdatedAt // ignore: cast_nullable_to_non_nullable
as String?,completionPercentage: freezed == completionPercentage ? _self.completionPercentage : completionPercentage // ignore: cast_nullable_to_non_nullable
as int?,user: null == user ? _self.user : user // ignore: cast_nullable_to_non_nullable
as UserModel,
  ));
}
/// Create a copy of AuthModel
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$UserModelCopyWith<$Res> get user {
  
  return $UserModelCopyWith<$Res>(_self.user, (value) {
    return _then(_self.copyWith(user: value));
  });
}
}


/// Adds pattern-matching-related methods to [AuthModel].
extension AuthModelPatterns on AuthModel {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _AuthModel value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _AuthModel() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _AuthModel value)  $default,){
final _that = this;
switch (_that) {
case _AuthModel():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _AuthModel value)?  $default,){
final _that = this;
switch (_that) {
case _AuthModel() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function(@JsonKey(name: "message")  String? message, @JsonKey(name: "access_token")  String accessToken, @JsonKey(name: "refresh_token")  String? refreshToken, @JsonKey(name: "token_type")  String? tokenType, @JsonKey(name: "is_initial_quiz_completed", readValue: _readNullableBool)  bool? isInitialQuizCompleted, @JsonKey(name: "is_initial_quiz_filled", readValue: _readNullableBool)  bool? isInitialQuizFilled, @JsonKey(name: "needs_data_update", readValue: _readNullableBool)  bool? needsDataUpdate, @JsonKey(name: "is_data_updated", readValue: _readNullableBool)  bool? isDataUpdated, @JsonKey(name: "data_updated_at", readValue: _readNullableString)  String? dataUpdatedAt, @JsonKey(name: "completion_percentage", readValue: _readNullableInt)  int? completionPercentage, @JsonKey(name: "user")  UserModel user)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _AuthModel() when $default != null:
return $default(_that.message,_that.accessToken,_that.refreshToken,_that.tokenType,_that.isInitialQuizCompleted,_that.isInitialQuizFilled,_that.needsDataUpdate,_that.isDataUpdated,_that.dataUpdatedAt,_that.completionPercentage,_that.user);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function(@JsonKey(name: "message")  String? message, @JsonKey(name: "access_token")  String accessToken, @JsonKey(name: "refresh_token")  String? refreshToken, @JsonKey(name: "token_type")  String? tokenType, @JsonKey(name: "is_initial_quiz_completed", readValue: _readNullableBool)  bool? isInitialQuizCompleted, @JsonKey(name: "is_initial_quiz_filled", readValue: _readNullableBool)  bool? isInitialQuizFilled, @JsonKey(name: "needs_data_update", readValue: _readNullableBool)  bool? needsDataUpdate, @JsonKey(name: "is_data_updated", readValue: _readNullableBool)  bool? isDataUpdated, @JsonKey(name: "data_updated_at", readValue: _readNullableString)  String? dataUpdatedAt, @JsonKey(name: "completion_percentage", readValue: _readNullableInt)  int? completionPercentage, @JsonKey(name: "user")  UserModel user)  $default,) {final _that = this;
switch (_that) {
case _AuthModel():
return $default(_that.message,_that.accessToken,_that.refreshToken,_that.tokenType,_that.isInitialQuizCompleted,_that.isInitialQuizFilled,_that.needsDataUpdate,_that.isDataUpdated,_that.dataUpdatedAt,_that.completionPercentage,_that.user);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function(@JsonKey(name: "message")  String? message, @JsonKey(name: "access_token")  String accessToken, @JsonKey(name: "refresh_token")  String? refreshToken, @JsonKey(name: "token_type")  String? tokenType, @JsonKey(name: "is_initial_quiz_completed", readValue: _readNullableBool)  bool? isInitialQuizCompleted, @JsonKey(name: "is_initial_quiz_filled", readValue: _readNullableBool)  bool? isInitialQuizFilled, @JsonKey(name: "needs_data_update", readValue: _readNullableBool)  bool? needsDataUpdate, @JsonKey(name: "is_data_updated", readValue: _readNullableBool)  bool? isDataUpdated, @JsonKey(name: "data_updated_at", readValue: _readNullableString)  String? dataUpdatedAt, @JsonKey(name: "completion_percentage", readValue: _readNullableInt)  int? completionPercentage, @JsonKey(name: "user")  UserModel user)?  $default,) {final _that = this;
switch (_that) {
case _AuthModel() when $default != null:
return $default(_that.message,_that.accessToken,_that.refreshToken,_that.tokenType,_that.isInitialQuizCompleted,_that.isInitialQuizFilled,_that.needsDataUpdate,_that.isDataUpdated,_that.dataUpdatedAt,_that.completionPercentage,_that.user);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _AuthModel extends AuthModel {
  const _AuthModel({@JsonKey(name: "message") this.message, @JsonKey(name: "access_token") required this.accessToken, @JsonKey(name: "refresh_token") this.refreshToken, @JsonKey(name: "token_type") this.tokenType, @JsonKey(name: "is_initial_quiz_completed", readValue: _readNullableBool) this.isInitialQuizCompleted, @JsonKey(name: "is_initial_quiz_filled", readValue: _readNullableBool) this.isInitialQuizFilled, @JsonKey(name: "needs_data_update", readValue: _readNullableBool) this.needsDataUpdate, @JsonKey(name: "is_data_updated", readValue: _readNullableBool) this.isDataUpdated, @JsonKey(name: "data_updated_at", readValue: _readNullableString) this.dataUpdatedAt, @JsonKey(name: "completion_percentage", readValue: _readNullableInt) this.completionPercentage, @JsonKey(name: "user") required this.user}): super._();
  factory _AuthModel.fromJson(Map<String, dynamic> json) => _$AuthModelFromJson(json);

@override@JsonKey(name: "message") final  String? message;
@override@JsonKey(name: "access_token") final  String accessToken;
@override@JsonKey(name: "refresh_token") final  String? refreshToken;
@override@JsonKey(name: "token_type") final  String? tokenType;
@override@JsonKey(name: "is_initial_quiz_completed", readValue: _readNullableBool) final  bool? isInitialQuizCompleted;
@override@JsonKey(name: "is_initial_quiz_filled", readValue: _readNullableBool) final  bool? isInitialQuizFilled;
@override@JsonKey(name: "needs_data_update", readValue: _readNullableBool) final  bool? needsDataUpdate;
@override@JsonKey(name: "is_data_updated", readValue: _readNullableBool) final  bool? isDataUpdated;
@override@JsonKey(name: "data_updated_at", readValue: _readNullableString) final  String? dataUpdatedAt;
@override@JsonKey(name: "completion_percentage", readValue: _readNullableInt) final  int? completionPercentage;
@override@JsonKey(name: "user") final  UserModel user;

/// Create a copy of AuthModel
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$AuthModelCopyWith<_AuthModel> get copyWith => __$AuthModelCopyWithImpl<_AuthModel>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$AuthModelToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _AuthModel&&(identical(other.message, message) || other.message == message)&&(identical(other.accessToken, accessToken) || other.accessToken == accessToken)&&(identical(other.refreshToken, refreshToken) || other.refreshToken == refreshToken)&&(identical(other.tokenType, tokenType) || other.tokenType == tokenType)&&(identical(other.isInitialQuizCompleted, isInitialQuizCompleted) || other.isInitialQuizCompleted == isInitialQuizCompleted)&&(identical(other.isInitialQuizFilled, isInitialQuizFilled) || other.isInitialQuizFilled == isInitialQuizFilled)&&(identical(other.needsDataUpdate, needsDataUpdate) || other.needsDataUpdate == needsDataUpdate)&&(identical(other.isDataUpdated, isDataUpdated) || other.isDataUpdated == isDataUpdated)&&(identical(other.dataUpdatedAt, dataUpdatedAt) || other.dataUpdatedAt == dataUpdatedAt)&&(identical(other.completionPercentage, completionPercentage) || other.completionPercentage == completionPercentage)&&(identical(other.user, user) || other.user == user));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,message,accessToken,refreshToken,tokenType,isInitialQuizCompleted,isInitialQuizFilled,needsDataUpdate,isDataUpdated,dataUpdatedAt,completionPercentage,user);
}

@override
String toString() {
    return 'AuthModel(message: $message, accessToken: $accessToken, refreshToken: $refreshToken, tokenType: $tokenType, isInitialQuizCompleted: $isInitialQuizCompleted, isInitialQuizFilled: $isInitialQuizFilled, needsDataUpdate: $needsDataUpdate, isDataUpdated: $isDataUpdated, dataUpdatedAt: $dataUpdatedAt, completionPercentage: $completionPercentage, user: $user)';
}


}

/// @nodoc
abstract mixin class _$AuthModelCopyWith<$Res> implements $AuthModelCopyWith<$Res> {
  factory _$AuthModelCopyWith(_AuthModel value, $Res Function(_AuthModel) _then) = __$AuthModelCopyWithImpl;
@override @useResult
$Res call({
@JsonKey(name: "message") String? message,@JsonKey(name: "access_token") String accessToken,@JsonKey(name: "refresh_token") String? refreshToken,@JsonKey(name: "token_type") String? tokenType,@JsonKey(name: "is_initial_quiz_completed", readValue: _readNullableBool) bool? isInitialQuizCompleted,@JsonKey(name: "is_initial_quiz_filled", readValue: _readNullableBool) bool? isInitialQuizFilled,@JsonKey(name: "needs_data_update", readValue: _readNullableBool) bool? needsDataUpdate,@JsonKey(name: "is_data_updated", readValue: _readNullableBool) bool? isDataUpdated,@JsonKey(name: "data_updated_at", readValue: _readNullableString) String? dataUpdatedAt,@JsonKey(name: "completion_percentage", readValue: _readNullableInt) int? completionPercentage,@JsonKey(name: "user") UserModel user
});


@override $UserModelCopyWith<$Res> get user;

}
/// @nodoc
class __$AuthModelCopyWithImpl<$Res>
    implements _$AuthModelCopyWith<$Res> {
  __$AuthModelCopyWithImpl(this._self, this._then);

  final _AuthModel _self;
  final $Res Function(_AuthModel) _then;

/// Create a copy of AuthModel
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? message = freezed,Object? accessToken = null,Object? refreshToken = freezed,Object? tokenType = freezed,Object? isInitialQuizCompleted = freezed,Object? isInitialQuizFilled = freezed,Object? needsDataUpdate = freezed,Object? isDataUpdated = freezed,Object? dataUpdatedAt = freezed,Object? completionPercentage = freezed,Object? user = null,}) {
  return _then(_AuthModel(
message: freezed == message ? _self.message : message // ignore: cast_nullable_to_non_nullable
as String?,accessToken: null == accessToken ? _self.accessToken : accessToken // ignore: cast_nullable_to_non_nullable
as String,refreshToken: freezed == refreshToken ? _self.refreshToken : refreshToken // ignore: cast_nullable_to_non_nullable
as String?,tokenType: freezed == tokenType ? _self.tokenType : tokenType // ignore: cast_nullable_to_non_nullable
as String?,isInitialQuizCompleted: freezed == isInitialQuizCompleted ? _self.isInitialQuizCompleted : isInitialQuizCompleted // ignore: cast_nullable_to_non_nullable
as bool?,isInitialQuizFilled: freezed == isInitialQuizFilled ? _self.isInitialQuizFilled : isInitialQuizFilled // ignore: cast_nullable_to_non_nullable
as bool?,needsDataUpdate: freezed == needsDataUpdate ? _self.needsDataUpdate : needsDataUpdate // ignore: cast_nullable_to_non_nullable
as bool?,isDataUpdated: freezed == isDataUpdated ? _self.isDataUpdated : isDataUpdated // ignore: cast_nullable_to_non_nullable
as bool?,dataUpdatedAt: freezed == dataUpdatedAt ? _self.dataUpdatedAt : dataUpdatedAt // ignore: cast_nullable_to_non_nullable
as String?,completionPercentage: freezed == completionPercentage ? _self.completionPercentage : completionPercentage // ignore: cast_nullable_to_non_nullable
as int?,user: null == user ? _self.user : user // ignore: cast_nullable_to_non_nullable
as UserModel,
  ));
}

/// Create a copy of AuthModel
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$UserModelCopyWith<$Res> get user {
  
  return $UserModelCopyWith<$Res>(_self.user, (value) {
    return _then(_self.copyWith(user: value));
  });
}
}


/// @nodoc
mixin _$UserModel {

@JsonKey(name: "id") int get id;@JsonKey(name: "name") String? get name;@JsonKey(name: "email") String? get email;@JsonKey(name: "username") String? get username;@JsonKey(name: "phone", readValue: _readPhone) String? get phoneNumber;@JsonKey(name: "nik") String? get nik;@JsonKey(name: "role", readValue: _readRole) String? get role;@JsonKey(name: "latitude") double? get latitude;@JsonKey(name: "longitude") double? get longitude;@JsonKey(name: "email_verified_at") dynamic get emailVerifiedAt;@JsonKey(name: "created_at") DateTime? get createdAt;@JsonKey(name: "updated_at") DateTime? get updatedAt;@JsonKey(name: "village_members_id") int? get villageMembersId;@JsonKey(name: "is_initial_quiz_completed", readValue: _readNullableBool) bool? get isInitialQuizCompleted;@JsonKey(name: "is_initial_quiz_filled", readValue: _readNullableBool) bool? get isInitialQuizFilled;@JsonKey(name: "needs_data_update", readValue: _readNullableBool) bool? get needsDataUpdate;@JsonKey(name: "is_data_updated", readValue: _readNullableBool) bool? get isDataUpdated;@JsonKey(name: "data_updated_at", readValue: _readNullableString) String? get dataUpdatedAt;@JsonKey(name: "completion_percentage", readValue: _readNullableInt) int? get completionPercentage;@JsonKey(name: "birth_place", readValue: _readBirthPlace) String? get birthPlace;@JsonKey(name: "birth_date", readValue: _readBirthDate) String? get birthDate;@JsonKey(name: "address", readValue: _readAddress) String? get address;@JsonKey(name: "profile_pic", readValue: _readProfilePic) String? get profilePic;@JsonKey(name: "ktp_photo", readValue: _readKtpPhoto) String? get ktpPhoto;@JsonKey(name: "points", readValue: _readPoints) int get points;
/// Create a copy of UserModel
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$UserModelCopyWith<UserModel> get copyWith => _$UserModelCopyWithImpl<UserModel>(this as UserModel, _$identity);

  /// Serializes this UserModel to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as UserModel;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is UserModel&&(identical(other.id, _this.id) || other.id == _this.id)&&(identical(other.name, _this.name) || other.name == _this.name)&&(identical(other.email, _this.email) || other.email == _this.email)&&(identical(other.username, _this.username) || other.username == _this.username)&&(identical(other.phoneNumber, _this.phoneNumber) || other.phoneNumber == _this.phoneNumber)&&(identical(other.nik, _this.nik) || other.nik == _this.nik)&&(identical(other.role, _this.role) || other.role == _this.role)&&(identical(other.latitude, _this.latitude) || other.latitude == _this.latitude)&&(identical(other.longitude, _this.longitude) || other.longitude == _this.longitude)&&const DeepCollectionEquality().equals(other.emailVerifiedAt, _this.emailVerifiedAt)&&(identical(other.createdAt, _this.createdAt) || other.createdAt == _this.createdAt)&&(identical(other.updatedAt, _this.updatedAt) || other.updatedAt == _this.updatedAt)&&(identical(other.villageMembersId, _this.villageMembersId) || other.villageMembersId == _this.villageMembersId)&&(identical(other.isInitialQuizCompleted, _this.isInitialQuizCompleted) || other.isInitialQuizCompleted == _this.isInitialQuizCompleted)&&(identical(other.isInitialQuizFilled, _this.isInitialQuizFilled) || other.isInitialQuizFilled == _this.isInitialQuizFilled)&&(identical(other.needsDataUpdate, _this.needsDataUpdate) || other.needsDataUpdate == _this.needsDataUpdate)&&(identical(other.isDataUpdated, _this.isDataUpdated) || other.isDataUpdated == _this.isDataUpdated)&&(identical(other.dataUpdatedAt, _this.dataUpdatedAt) || other.dataUpdatedAt == _this.dataUpdatedAt)&&(identical(other.completionPercentage, _this.completionPercentage) || other.completionPercentage == _this.completionPercentage)&&(identical(other.birthPlace, _this.birthPlace) || other.birthPlace == _this.birthPlace)&&(identical(other.birthDate, _this.birthDate) || other.birthDate == _this.birthDate)&&(identical(other.address, _this.address) || other.address == _this.address)&&(identical(other.profilePic, _this.profilePic) || other.profilePic == _this.profilePic)&&(identical(other.ktpPhoto, _this.ktpPhoto) || other.ktpPhoto == _this.ktpPhoto)&&(identical(other.points, _this.points) || other.points == _this.points));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as UserModel;
  return Object.hashAll([runtimeType,_this.id,_this.name,_this.email,_this.username,_this.phoneNumber,_this.nik,_this.role,_this.latitude,_this.longitude,const DeepCollectionEquality().hash(_this.emailVerifiedAt),_this.createdAt,_this.updatedAt,_this.villageMembersId,_this.isInitialQuizCompleted,_this.isInitialQuizFilled,_this.needsDataUpdate,_this.isDataUpdated,_this.dataUpdatedAt,_this.completionPercentage,_this.birthPlace,_this.birthDate,_this.address,_this.profilePic,_this.ktpPhoto,_this.points]);
}

@override
String toString() {
  final _this = this as UserModel;
  return 'UserModel(id: ${_this.id}, name: ${_this.name}, email: ${_this.email}, username: ${_this.username}, phoneNumber: ${_this.phoneNumber}, nik: ${_this.nik}, role: ${_this.role}, latitude: ${_this.latitude}, longitude: ${_this.longitude}, emailVerifiedAt: ${_this.emailVerifiedAt}, createdAt: ${_this.createdAt}, updatedAt: ${_this.updatedAt}, villageMembersId: ${_this.villageMembersId}, isInitialQuizCompleted: ${_this.isInitialQuizCompleted}, isInitialQuizFilled: ${_this.isInitialQuizFilled}, needsDataUpdate: ${_this.needsDataUpdate}, isDataUpdated: ${_this.isDataUpdated}, dataUpdatedAt: ${_this.dataUpdatedAt}, completionPercentage: ${_this.completionPercentage}, birthPlace: ${_this.birthPlace}, birthDate: ${_this.birthDate}, address: ${_this.address}, profilePic: ${_this.profilePic}, ktpPhoto: ${_this.ktpPhoto}, points: ${_this.points})';
}


}

/// @nodoc
abstract mixin class $UserModelCopyWith<$Res>  {
  factory $UserModelCopyWith(UserModel value, $Res Function(UserModel) _then) = _$UserModelCopyWithImpl;
@useResult
$Res call({
@JsonKey(name: "id") int id,@JsonKey(name: "name") String? name,@JsonKey(name: "email") String? email,@JsonKey(name: "username") String? username,@JsonKey(name: "phone", readValue: _readPhone) String? phoneNumber,@JsonKey(name: "nik") String? nik,@JsonKey(name: "role", readValue: _readRole) String? role,@JsonKey(name: "latitude") double? latitude,@JsonKey(name: "longitude") double? longitude,@JsonKey(name: "email_verified_at") dynamic emailVerifiedAt,@JsonKey(name: "created_at") DateTime? createdAt,@JsonKey(name: "updated_at") DateTime? updatedAt,@JsonKey(name: "village_members_id") int? villageMembersId,@JsonKey(name: "is_initial_quiz_completed", readValue: _readNullableBool) bool? isInitialQuizCompleted,@JsonKey(name: "is_initial_quiz_filled", readValue: _readNullableBool) bool? isInitialQuizFilled,@JsonKey(name: "needs_data_update", readValue: _readNullableBool) bool? needsDataUpdate,@JsonKey(name: "is_data_updated", readValue: _readNullableBool) bool? isDataUpdated,@JsonKey(name: "data_updated_at", readValue: _readNullableString) String? dataUpdatedAt,@JsonKey(name: "completion_percentage", readValue: _readNullableInt) int? completionPercentage,@JsonKey(name: "birth_place", readValue: _readBirthPlace) String? birthPlace,@JsonKey(name: "birth_date", readValue: _readBirthDate) String? birthDate,@JsonKey(name: "address", readValue: _readAddress) String? address,@JsonKey(name: "profile_pic", readValue: _readProfilePic) String? profilePic,@JsonKey(name: "ktp_photo", readValue: _readKtpPhoto) String? ktpPhoto,@JsonKey(name: "points", readValue: _readPoints) int points
});




}
/// @nodoc
class _$UserModelCopyWithImpl<$Res>
    implements $UserModelCopyWith<$Res> {
  _$UserModelCopyWithImpl(this._self, this._then);

  final UserModel _self;
  final $Res Function(UserModel) _then;

/// Create a copy of UserModel
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? name = freezed,Object? email = freezed,Object? username = freezed,Object? phoneNumber = freezed,Object? nik = freezed,Object? role = freezed,Object? latitude = freezed,Object? longitude = freezed,Object? emailVerifiedAt = freezed,Object? createdAt = freezed,Object? updatedAt = freezed,Object? villageMembersId = freezed,Object? isInitialQuizCompleted = freezed,Object? isInitialQuizFilled = freezed,Object? needsDataUpdate = freezed,Object? isDataUpdated = freezed,Object? dataUpdatedAt = freezed,Object? completionPercentage = freezed,Object? birthPlace = freezed,Object? birthDate = freezed,Object? address = freezed,Object? profilePic = freezed,Object? ktpPhoto = freezed,Object? points = null,}) {
  return _then(UserModel(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as int,name: freezed == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String?,email: freezed == email ? _self.email : email // ignore: cast_nullable_to_non_nullable
as String?,username: freezed == username ? _self.username : username // ignore: cast_nullable_to_non_nullable
as String?,phoneNumber: freezed == phoneNumber ? _self.phoneNumber : phoneNumber // ignore: cast_nullable_to_non_nullable
as String?,nik: freezed == nik ? _self.nik : nik // ignore: cast_nullable_to_non_nullable
as String?,role: freezed == role ? _self.role : role // ignore: cast_nullable_to_non_nullable
as String?,latitude: freezed == latitude ? _self.latitude : latitude // ignore: cast_nullable_to_non_nullable
as double?,longitude: freezed == longitude ? _self.longitude : longitude // ignore: cast_nullable_to_non_nullable
as double?,emailVerifiedAt: freezed == emailVerifiedAt ? _self.emailVerifiedAt : emailVerifiedAt // ignore: cast_nullable_to_non_nullable
as dynamic,createdAt: freezed == createdAt ? _self.createdAt : createdAt // ignore: cast_nullable_to_non_nullable
as DateTime?,updatedAt: freezed == updatedAt ? _self.updatedAt : updatedAt // ignore: cast_nullable_to_non_nullable
as DateTime?,villageMembersId: freezed == villageMembersId ? _self.villageMembersId : villageMembersId // ignore: cast_nullable_to_non_nullable
as int?,isInitialQuizCompleted: freezed == isInitialQuizCompleted ? _self.isInitialQuizCompleted : isInitialQuizCompleted // ignore: cast_nullable_to_non_nullable
as bool?,isInitialQuizFilled: freezed == isInitialQuizFilled ? _self.isInitialQuizFilled : isInitialQuizFilled // ignore: cast_nullable_to_non_nullable
as bool?,needsDataUpdate: freezed == needsDataUpdate ? _self.needsDataUpdate : needsDataUpdate // ignore: cast_nullable_to_non_nullable
as bool?,isDataUpdated: freezed == isDataUpdated ? _self.isDataUpdated : isDataUpdated // ignore: cast_nullable_to_non_nullable
as bool?,dataUpdatedAt: freezed == dataUpdatedAt ? _self.dataUpdatedAt : dataUpdatedAt // ignore: cast_nullable_to_non_nullable
as String?,completionPercentage: freezed == completionPercentage ? _self.completionPercentage : completionPercentage // ignore: cast_nullable_to_non_nullable
as int?,birthPlace: freezed == birthPlace ? _self.birthPlace : birthPlace // ignore: cast_nullable_to_non_nullable
as String?,birthDate: freezed == birthDate ? _self.birthDate : birthDate // ignore: cast_nullable_to_non_nullable
as String?,address: freezed == address ? _self.address : address // ignore: cast_nullable_to_non_nullable
as String?,profilePic: freezed == profilePic ? _self.profilePic : profilePic // ignore: cast_nullable_to_non_nullable
as String?,ktpPhoto: freezed == ktpPhoto ? _self.ktpPhoto : ktpPhoto // ignore: cast_nullable_to_non_nullable
as String?,points: null == points ? _self.points : points // ignore: cast_nullable_to_non_nullable
as int,
  ));
}

}


/// Adds pattern-matching-related methods to [UserModel].
extension UserModelPatterns on UserModel {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _UserModel value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _UserModel() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _UserModel value)  $default,){
final _that = this;
switch (_that) {
case _UserModel():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _UserModel value)?  $default,){
final _that = this;
switch (_that) {
case _UserModel() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function(@JsonKey(name: "id")  int id, @JsonKey(name: "name")  String? name, @JsonKey(name: "email")  String? email, @JsonKey(name: "username")  String? username, @JsonKey(name: "phone", readValue: _readPhone)  String? phoneNumber, @JsonKey(name: "nik")  String? nik, @JsonKey(name: "role", readValue: _readRole)  String? role, @JsonKey(name: "latitude")  double? latitude, @JsonKey(name: "longitude")  double? longitude, @JsonKey(name: "email_verified_at")  dynamic emailVerifiedAt, @JsonKey(name: "created_at")  DateTime? createdAt, @JsonKey(name: "updated_at")  DateTime? updatedAt, @JsonKey(name: "village_members_id")  int? villageMembersId, @JsonKey(name: "is_initial_quiz_completed", readValue: _readNullableBool)  bool? isInitialQuizCompleted, @JsonKey(name: "is_initial_quiz_filled", readValue: _readNullableBool)  bool? isInitialQuizFilled, @JsonKey(name: "needs_data_update", readValue: _readNullableBool)  bool? needsDataUpdate, @JsonKey(name: "is_data_updated", readValue: _readNullableBool)  bool? isDataUpdated, @JsonKey(name: "data_updated_at", readValue: _readNullableString)  String? dataUpdatedAt, @JsonKey(name: "completion_percentage", readValue: _readNullableInt)  int? completionPercentage, @JsonKey(name: "birth_place", readValue: _readBirthPlace)  String? birthPlace, @JsonKey(name: "birth_date", readValue: _readBirthDate)  String? birthDate, @JsonKey(name: "address", readValue: _readAddress)  String? address, @JsonKey(name: "profile_pic", readValue: _readProfilePic)  String? profilePic, @JsonKey(name: "ktp_photo", readValue: _readKtpPhoto)  String? ktpPhoto, @JsonKey(name: "points", readValue: _readPoints)  int points)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _UserModel() when $default != null:
return $default(_that.id,_that.name,_that.email,_that.username,_that.phoneNumber,_that.nik,_that.role,_that.latitude,_that.longitude,_that.emailVerifiedAt,_that.createdAt,_that.updatedAt,_that.villageMembersId,_that.isInitialQuizCompleted,_that.isInitialQuizFilled,_that.needsDataUpdate,_that.isDataUpdated,_that.dataUpdatedAt,_that.completionPercentage,_that.birthPlace,_that.birthDate,_that.address,_that.profilePic,_that.ktpPhoto,_that.points);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function(@JsonKey(name: "id")  int id, @JsonKey(name: "name")  String? name, @JsonKey(name: "email")  String? email, @JsonKey(name: "username")  String? username, @JsonKey(name: "phone", readValue: _readPhone)  String? phoneNumber, @JsonKey(name: "nik")  String? nik, @JsonKey(name: "role", readValue: _readRole)  String? role, @JsonKey(name: "latitude")  double? latitude, @JsonKey(name: "longitude")  double? longitude, @JsonKey(name: "email_verified_at")  dynamic emailVerifiedAt, @JsonKey(name: "created_at")  DateTime? createdAt, @JsonKey(name: "updated_at")  DateTime? updatedAt, @JsonKey(name: "village_members_id")  int? villageMembersId, @JsonKey(name: "is_initial_quiz_completed", readValue: _readNullableBool)  bool? isInitialQuizCompleted, @JsonKey(name: "is_initial_quiz_filled", readValue: _readNullableBool)  bool? isInitialQuizFilled, @JsonKey(name: "needs_data_update", readValue: _readNullableBool)  bool? needsDataUpdate, @JsonKey(name: "is_data_updated", readValue: _readNullableBool)  bool? isDataUpdated, @JsonKey(name: "data_updated_at", readValue: _readNullableString)  String? dataUpdatedAt, @JsonKey(name: "completion_percentage", readValue: _readNullableInt)  int? completionPercentage, @JsonKey(name: "birth_place", readValue: _readBirthPlace)  String? birthPlace, @JsonKey(name: "birth_date", readValue: _readBirthDate)  String? birthDate, @JsonKey(name: "address", readValue: _readAddress)  String? address, @JsonKey(name: "profile_pic", readValue: _readProfilePic)  String? profilePic, @JsonKey(name: "ktp_photo", readValue: _readKtpPhoto)  String? ktpPhoto, @JsonKey(name: "points", readValue: _readPoints)  int points)  $default,) {final _that = this;
switch (_that) {
case _UserModel():
return $default(_that.id,_that.name,_that.email,_that.username,_that.phoneNumber,_that.nik,_that.role,_that.latitude,_that.longitude,_that.emailVerifiedAt,_that.createdAt,_that.updatedAt,_that.villageMembersId,_that.isInitialQuizCompleted,_that.isInitialQuizFilled,_that.needsDataUpdate,_that.isDataUpdated,_that.dataUpdatedAt,_that.completionPercentage,_that.birthPlace,_that.birthDate,_that.address,_that.profilePic,_that.ktpPhoto,_that.points);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function(@JsonKey(name: "id")  int id, @JsonKey(name: "name")  String? name, @JsonKey(name: "email")  String? email, @JsonKey(name: "username")  String? username, @JsonKey(name: "phone", readValue: _readPhone)  String? phoneNumber, @JsonKey(name: "nik")  String? nik, @JsonKey(name: "role", readValue: _readRole)  String? role, @JsonKey(name: "latitude")  double? latitude, @JsonKey(name: "longitude")  double? longitude, @JsonKey(name: "email_verified_at")  dynamic emailVerifiedAt, @JsonKey(name: "created_at")  DateTime? createdAt, @JsonKey(name: "updated_at")  DateTime? updatedAt, @JsonKey(name: "village_members_id")  int? villageMembersId, @JsonKey(name: "is_initial_quiz_completed", readValue: _readNullableBool)  bool? isInitialQuizCompleted, @JsonKey(name: "is_initial_quiz_filled", readValue: _readNullableBool)  bool? isInitialQuizFilled, @JsonKey(name: "needs_data_update", readValue: _readNullableBool)  bool? needsDataUpdate, @JsonKey(name: "is_data_updated", readValue: _readNullableBool)  bool? isDataUpdated, @JsonKey(name: "data_updated_at", readValue: _readNullableString)  String? dataUpdatedAt, @JsonKey(name: "completion_percentage", readValue: _readNullableInt)  int? completionPercentage, @JsonKey(name: "birth_place", readValue: _readBirthPlace)  String? birthPlace, @JsonKey(name: "birth_date", readValue: _readBirthDate)  String? birthDate, @JsonKey(name: "address", readValue: _readAddress)  String? address, @JsonKey(name: "profile_pic", readValue: _readProfilePic)  String? profilePic, @JsonKey(name: "ktp_photo", readValue: _readKtpPhoto)  String? ktpPhoto, @JsonKey(name: "points", readValue: _readPoints)  int points)?  $default,) {final _that = this;
switch (_that) {
case _UserModel() when $default != null:
return $default(_that.id,_that.name,_that.email,_that.username,_that.phoneNumber,_that.nik,_that.role,_that.latitude,_that.longitude,_that.emailVerifiedAt,_that.createdAt,_that.updatedAt,_that.villageMembersId,_that.isInitialQuizCompleted,_that.isInitialQuizFilled,_that.needsDataUpdate,_that.isDataUpdated,_that.dataUpdatedAt,_that.completionPercentage,_that.birthPlace,_that.birthDate,_that.address,_that.profilePic,_that.ktpPhoto,_that.points);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _UserModel extends UserModel {
  const _UserModel({@JsonKey(name: "id") required this.id, @JsonKey(name: "name") this.name, @JsonKey(name: "email") this.email, @JsonKey(name: "username") this.username, @JsonKey(name: "phone", readValue: _readPhone) this.phoneNumber, @JsonKey(name: "nik") this.nik, @JsonKey(name: "role", readValue: _readRole) this.role, @JsonKey(name: "latitude") this.latitude, @JsonKey(name: "longitude") this.longitude, @JsonKey(name: "email_verified_at") this.emailVerifiedAt, @JsonKey(name: "created_at") this.createdAt, @JsonKey(name: "updated_at") this.updatedAt, @JsonKey(name: "village_members_id") this.villageMembersId, @JsonKey(name: "is_initial_quiz_completed", readValue: _readNullableBool) this.isInitialQuizCompleted, @JsonKey(name: "is_initial_quiz_filled", readValue: _readNullableBool) this.isInitialQuizFilled, @JsonKey(name: "needs_data_update", readValue: _readNullableBool) this.needsDataUpdate, @JsonKey(name: "is_data_updated", readValue: _readNullableBool) this.isDataUpdated, @JsonKey(name: "data_updated_at", readValue: _readNullableString) this.dataUpdatedAt, @JsonKey(name: "completion_percentage", readValue: _readNullableInt) this.completionPercentage, @JsonKey(name: "birth_place", readValue: _readBirthPlace) this.birthPlace, @JsonKey(name: "birth_date", readValue: _readBirthDate) this.birthDate, @JsonKey(name: "address", readValue: _readAddress) this.address, @JsonKey(name: "profile_pic", readValue: _readProfilePic) this.profilePic, @JsonKey(name: "ktp_photo", readValue: _readKtpPhoto) this.ktpPhoto, @JsonKey(name: "points", readValue: _readPoints) this.points = 0}): super._();
  factory _UserModel.fromJson(Map<String, dynamic> json) => _$UserModelFromJson(json);

@override@JsonKey(name: "id") final  int id;
@override@JsonKey(name: "name") final  String? name;
@override@JsonKey(name: "email") final  String? email;
@override@JsonKey(name: "username") final  String? username;
@override@JsonKey(name: "phone", readValue: _readPhone) final  String? phoneNumber;
@override@JsonKey(name: "nik") final  String? nik;
@override@JsonKey(name: "role", readValue: _readRole) final  String? role;
@override@JsonKey(name: "latitude") final  double? latitude;
@override@JsonKey(name: "longitude") final  double? longitude;
@override@JsonKey(name: "email_verified_at") final  dynamic emailVerifiedAt;
@override@JsonKey(name: "created_at") final  DateTime? createdAt;
@override@JsonKey(name: "updated_at") final  DateTime? updatedAt;
@override@JsonKey(name: "village_members_id") final  int? villageMembersId;
@override@JsonKey(name: "is_initial_quiz_completed", readValue: _readNullableBool) final  bool? isInitialQuizCompleted;
@override@JsonKey(name: "is_initial_quiz_filled", readValue: _readNullableBool) final  bool? isInitialQuizFilled;
@override@JsonKey(name: "needs_data_update", readValue: _readNullableBool) final  bool? needsDataUpdate;
@override@JsonKey(name: "is_data_updated", readValue: _readNullableBool) final  bool? isDataUpdated;
@override@JsonKey(name: "data_updated_at", readValue: _readNullableString) final  String? dataUpdatedAt;
@override@JsonKey(name: "completion_percentage", readValue: _readNullableInt) final  int? completionPercentage;
@override@JsonKey(name: "birth_place", readValue: _readBirthPlace) final  String? birthPlace;
@override@JsonKey(name: "birth_date", readValue: _readBirthDate) final  String? birthDate;
@override@JsonKey(name: "address", readValue: _readAddress) final  String? address;
@override@JsonKey(name: "profile_pic", readValue: _readProfilePic) final  String? profilePic;
@override@JsonKey(name: "ktp_photo", readValue: _readKtpPhoto) final  String? ktpPhoto;
@override@JsonKey(name: "points", readValue: _readPoints) final  int points;

/// Create a copy of UserModel
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$UserModelCopyWith<_UserModel> get copyWith => __$UserModelCopyWithImpl<_UserModel>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$UserModelToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _UserModel&&(identical(other.id, id) || other.id == id)&&(identical(other.name, name) || other.name == name)&&(identical(other.email, email) || other.email == email)&&(identical(other.username, username) || other.username == username)&&(identical(other.phoneNumber, phoneNumber) || other.phoneNumber == phoneNumber)&&(identical(other.nik, nik) || other.nik == nik)&&(identical(other.role, role) || other.role == role)&&(identical(other.latitude, latitude) || other.latitude == latitude)&&(identical(other.longitude, longitude) || other.longitude == longitude)&&const DeepCollectionEquality().equals(other.emailVerifiedAt, emailVerifiedAt)&&(identical(other.createdAt, createdAt) || other.createdAt == createdAt)&&(identical(other.updatedAt, updatedAt) || other.updatedAt == updatedAt)&&(identical(other.villageMembersId, villageMembersId) || other.villageMembersId == villageMembersId)&&(identical(other.isInitialQuizCompleted, isInitialQuizCompleted) || other.isInitialQuizCompleted == isInitialQuizCompleted)&&(identical(other.isInitialQuizFilled, isInitialQuizFilled) || other.isInitialQuizFilled == isInitialQuizFilled)&&(identical(other.needsDataUpdate, needsDataUpdate) || other.needsDataUpdate == needsDataUpdate)&&(identical(other.isDataUpdated, isDataUpdated) || other.isDataUpdated == isDataUpdated)&&(identical(other.dataUpdatedAt, dataUpdatedAt) || other.dataUpdatedAt == dataUpdatedAt)&&(identical(other.completionPercentage, completionPercentage) || other.completionPercentage == completionPercentage)&&(identical(other.birthPlace, birthPlace) || other.birthPlace == birthPlace)&&(identical(other.birthDate, birthDate) || other.birthDate == birthDate)&&(identical(other.address, address) || other.address == address)&&(identical(other.profilePic, profilePic) || other.profilePic == profilePic)&&(identical(other.ktpPhoto, ktpPhoto) || other.ktpPhoto == ktpPhoto)&&(identical(other.points, points) || other.points == points));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hashAll([runtimeType,id,name,email,username,phoneNumber,nik,role,latitude,longitude,const DeepCollectionEquality().hash(emailVerifiedAt),createdAt,updatedAt,villageMembersId,isInitialQuizCompleted,isInitialQuizFilled,needsDataUpdate,isDataUpdated,dataUpdatedAt,completionPercentage,birthPlace,birthDate,address,profilePic,ktpPhoto,points]);
}

@override
String toString() {
    return 'UserModel(id: $id, name: $name, email: $email, username: $username, phoneNumber: $phoneNumber, nik: $nik, role: $role, latitude: $latitude, longitude: $longitude, emailVerifiedAt: $emailVerifiedAt, createdAt: $createdAt, updatedAt: $updatedAt, villageMembersId: $villageMembersId, isInitialQuizCompleted: $isInitialQuizCompleted, isInitialQuizFilled: $isInitialQuizFilled, needsDataUpdate: $needsDataUpdate, isDataUpdated: $isDataUpdated, dataUpdatedAt: $dataUpdatedAt, completionPercentage: $completionPercentage, birthPlace: $birthPlace, birthDate: $birthDate, address: $address, profilePic: $profilePic, ktpPhoto: $ktpPhoto, points: $points)';
}


}

/// @nodoc
abstract mixin class _$UserModelCopyWith<$Res> implements $UserModelCopyWith<$Res> {
  factory _$UserModelCopyWith(_UserModel value, $Res Function(_UserModel) _then) = __$UserModelCopyWithImpl;
@override @useResult
$Res call({
@JsonKey(name: "id") int id,@JsonKey(name: "name") String? name,@JsonKey(name: "email") String? email,@JsonKey(name: "username") String? username,@JsonKey(name: "phone", readValue: _readPhone) String? phoneNumber,@JsonKey(name: "nik") String? nik,@JsonKey(name: "role", readValue: _readRole) String? role,@JsonKey(name: "latitude") double? latitude,@JsonKey(name: "longitude") double? longitude,@JsonKey(name: "email_verified_at") dynamic emailVerifiedAt,@JsonKey(name: "created_at") DateTime? createdAt,@JsonKey(name: "updated_at") DateTime? updatedAt,@JsonKey(name: "village_members_id") int? villageMembersId,@JsonKey(name: "is_initial_quiz_completed", readValue: _readNullableBool) bool? isInitialQuizCompleted,@JsonKey(name: "is_initial_quiz_filled", readValue: _readNullableBool) bool? isInitialQuizFilled,@JsonKey(name: "needs_data_update", readValue: _readNullableBool) bool? needsDataUpdate,@JsonKey(name: "is_data_updated", readValue: _readNullableBool) bool? isDataUpdated,@JsonKey(name: "data_updated_at", readValue: _readNullableString) String? dataUpdatedAt,@JsonKey(name: "completion_percentage", readValue: _readNullableInt) int? completionPercentage,@JsonKey(name: "birth_place", readValue: _readBirthPlace) String? birthPlace,@JsonKey(name: "birth_date", readValue: _readBirthDate) String? birthDate,@JsonKey(name: "address", readValue: _readAddress) String? address,@JsonKey(name: "profile_pic", readValue: _readProfilePic) String? profilePic,@JsonKey(name: "ktp_photo", readValue: _readKtpPhoto) String? ktpPhoto,@JsonKey(name: "points", readValue: _readPoints) int points
});




}
/// @nodoc
class __$UserModelCopyWithImpl<$Res>
    implements _$UserModelCopyWith<$Res> {
  __$UserModelCopyWithImpl(this._self, this._then);

  final _UserModel _self;
  final $Res Function(_UserModel) _then;

/// Create a copy of UserModel
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? name = freezed,Object? email = freezed,Object? username = freezed,Object? phoneNumber = freezed,Object? nik = freezed,Object? role = freezed,Object? latitude = freezed,Object? longitude = freezed,Object? emailVerifiedAt = freezed,Object? createdAt = freezed,Object? updatedAt = freezed,Object? villageMembersId = freezed,Object? isInitialQuizCompleted = freezed,Object? isInitialQuizFilled = freezed,Object? needsDataUpdate = freezed,Object? isDataUpdated = freezed,Object? dataUpdatedAt = freezed,Object? completionPercentage = freezed,Object? birthPlace = freezed,Object? birthDate = freezed,Object? address = freezed,Object? profilePic = freezed,Object? ktpPhoto = freezed,Object? points = null,}) {
  return _then(_UserModel(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as int,name: freezed == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String?,email: freezed == email ? _self.email : email // ignore: cast_nullable_to_non_nullable
as String?,username: freezed == username ? _self.username : username // ignore: cast_nullable_to_non_nullable
as String?,phoneNumber: freezed == phoneNumber ? _self.phoneNumber : phoneNumber // ignore: cast_nullable_to_non_nullable
as String?,nik: freezed == nik ? _self.nik : nik // ignore: cast_nullable_to_non_nullable
as String?,role: freezed == role ? _self.role : role // ignore: cast_nullable_to_non_nullable
as String?,latitude: freezed == latitude ? _self.latitude : latitude // ignore: cast_nullable_to_non_nullable
as double?,longitude: freezed == longitude ? _self.longitude : longitude // ignore: cast_nullable_to_non_nullable
as double?,emailVerifiedAt: freezed == emailVerifiedAt ? _self.emailVerifiedAt : emailVerifiedAt // ignore: cast_nullable_to_non_nullable
as dynamic,createdAt: freezed == createdAt ? _self.createdAt : createdAt // ignore: cast_nullable_to_non_nullable
as DateTime?,updatedAt: freezed == updatedAt ? _self.updatedAt : updatedAt // ignore: cast_nullable_to_non_nullable
as DateTime?,villageMembersId: freezed == villageMembersId ? _self.villageMembersId : villageMembersId // ignore: cast_nullable_to_non_nullable
as int?,isInitialQuizCompleted: freezed == isInitialQuizCompleted ? _self.isInitialQuizCompleted : isInitialQuizCompleted // ignore: cast_nullable_to_non_nullable
as bool?,isInitialQuizFilled: freezed == isInitialQuizFilled ? _self.isInitialQuizFilled : isInitialQuizFilled // ignore: cast_nullable_to_non_nullable
as bool?,needsDataUpdate: freezed == needsDataUpdate ? _self.needsDataUpdate : needsDataUpdate // ignore: cast_nullable_to_non_nullable
as bool?,isDataUpdated: freezed == isDataUpdated ? _self.isDataUpdated : isDataUpdated // ignore: cast_nullable_to_non_nullable
as bool?,dataUpdatedAt: freezed == dataUpdatedAt ? _self.dataUpdatedAt : dataUpdatedAt // ignore: cast_nullable_to_non_nullable
as String?,completionPercentage: freezed == completionPercentage ? _self.completionPercentage : completionPercentage // ignore: cast_nullable_to_non_nullable
as int?,birthPlace: freezed == birthPlace ? _self.birthPlace : birthPlace // ignore: cast_nullable_to_non_nullable
as String?,birthDate: freezed == birthDate ? _self.birthDate : birthDate // ignore: cast_nullable_to_non_nullable
as String?,address: freezed == address ? _self.address : address // ignore: cast_nullable_to_non_nullable
as String?,profilePic: freezed == profilePic ? _self.profilePic : profilePic // ignore: cast_nullable_to_non_nullable
as String?,ktpPhoto: freezed == ktpPhoto ? _self.ktpPhoto : ktpPhoto // ignore: cast_nullable_to_non_nullable
as String?,points: null == points ? _self.points : points // ignore: cast_nullable_to_non_nullable
as int,
  ));
}


}

// dart format on
