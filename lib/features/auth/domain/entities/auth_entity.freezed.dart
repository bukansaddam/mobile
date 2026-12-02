// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'auth_entity.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$AuthEntity {

 String? get message; String get accessToken; String? get tokenType; bool? get isInitialQuizCompleted; bool? get isInitialQuizFilled; bool? get needsDataUpdate; bool? get isDataUpdated; String? get dataUpdatedAt; int? get completionPercentage; UserEntity get user;
/// Create a copy of AuthEntity
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$AuthEntityCopyWith<AuthEntity> get copyWith => _$AuthEntityCopyWithImpl<AuthEntity>(this as AuthEntity, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as AuthEntity;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is AuthEntity&&(identical(other.message, _this.message) || other.message == _this.message)&&(identical(other.accessToken, _this.accessToken) || other.accessToken == _this.accessToken)&&(identical(other.tokenType, _this.tokenType) || other.tokenType == _this.tokenType)&&(identical(other.isInitialQuizCompleted, _this.isInitialQuizCompleted) || other.isInitialQuizCompleted == _this.isInitialQuizCompleted)&&(identical(other.isInitialQuizFilled, _this.isInitialQuizFilled) || other.isInitialQuizFilled == _this.isInitialQuizFilled)&&(identical(other.needsDataUpdate, _this.needsDataUpdate) || other.needsDataUpdate == _this.needsDataUpdate)&&(identical(other.isDataUpdated, _this.isDataUpdated) || other.isDataUpdated == _this.isDataUpdated)&&(identical(other.dataUpdatedAt, _this.dataUpdatedAt) || other.dataUpdatedAt == _this.dataUpdatedAt)&&(identical(other.completionPercentage, _this.completionPercentage) || other.completionPercentage == _this.completionPercentage)&&(identical(other.user, _this.user) || other.user == _this.user));
}


@override
int get hashCode {
  final _this = this as AuthEntity;
  return Object.hash(runtimeType,_this.message,_this.accessToken,_this.tokenType,_this.isInitialQuizCompleted,_this.isInitialQuizFilled,_this.needsDataUpdate,_this.isDataUpdated,_this.dataUpdatedAt,_this.completionPercentage,_this.user);
}

@override
String toString() {
  final _this = this as AuthEntity;
  return 'AuthEntity(message: ${_this.message}, accessToken: ${_this.accessToken}, tokenType: ${_this.tokenType}, isInitialQuizCompleted: ${_this.isInitialQuizCompleted}, isInitialQuizFilled: ${_this.isInitialQuizFilled}, needsDataUpdate: ${_this.needsDataUpdate}, isDataUpdated: ${_this.isDataUpdated}, dataUpdatedAt: ${_this.dataUpdatedAt}, completionPercentage: ${_this.completionPercentage}, user: ${_this.user})';
}


}

/// @nodoc
abstract mixin class $AuthEntityCopyWith<$Res>  {
  factory $AuthEntityCopyWith(AuthEntity value, $Res Function(AuthEntity) _then) = _$AuthEntityCopyWithImpl;
@useResult
$Res call({
 String? message, String accessToken, String? tokenType, bool? isInitialQuizCompleted, bool? isInitialQuizFilled, bool? needsDataUpdate, bool? isDataUpdated, String? dataUpdatedAt, int? completionPercentage, UserEntity user
});


$UserEntityCopyWith<$Res> get user;

}
/// @nodoc
class _$AuthEntityCopyWithImpl<$Res>
    implements $AuthEntityCopyWith<$Res> {
  _$AuthEntityCopyWithImpl(this._self, this._then);

  final AuthEntity _self;
  final $Res Function(AuthEntity) _then;

/// Create a copy of AuthEntity
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? message = freezed,Object? accessToken = null,Object? tokenType = freezed,Object? isInitialQuizCompleted = freezed,Object? isInitialQuizFilled = freezed,Object? needsDataUpdate = freezed,Object? isDataUpdated = freezed,Object? dataUpdatedAt = freezed,Object? completionPercentage = freezed,Object? user = null,}) {
  return _then(AuthEntity(
message: freezed == message ? _self.message : message // ignore: cast_nullable_to_non_nullable
as String?,accessToken: null == accessToken ? _self.accessToken : accessToken // ignore: cast_nullable_to_non_nullable
as String,tokenType: freezed == tokenType ? _self.tokenType : tokenType // ignore: cast_nullable_to_non_nullable
as String?,isInitialQuizCompleted: freezed == isInitialQuizCompleted ? _self.isInitialQuizCompleted : isInitialQuizCompleted // ignore: cast_nullable_to_non_nullable
as bool?,isInitialQuizFilled: freezed == isInitialQuizFilled ? _self.isInitialQuizFilled : isInitialQuizFilled // ignore: cast_nullable_to_non_nullable
as bool?,needsDataUpdate: freezed == needsDataUpdate ? _self.needsDataUpdate : needsDataUpdate // ignore: cast_nullable_to_non_nullable
as bool?,isDataUpdated: freezed == isDataUpdated ? _self.isDataUpdated : isDataUpdated // ignore: cast_nullable_to_non_nullable
as bool?,dataUpdatedAt: freezed == dataUpdatedAt ? _self.dataUpdatedAt : dataUpdatedAt // ignore: cast_nullable_to_non_nullable
as String?,completionPercentage: freezed == completionPercentage ? _self.completionPercentage : completionPercentage // ignore: cast_nullable_to_non_nullable
as int?,user: null == user ? _self.user : user // ignore: cast_nullable_to_non_nullable
as UserEntity,
  ));
}
/// Create a copy of AuthEntity
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$UserEntityCopyWith<$Res> get user {
  
  return $UserEntityCopyWith<$Res>(_self.user, (value) {
    return _then(_self.copyWith(user: value));
  });
}
}


/// Adds pattern-matching-related methods to [AuthEntity].
extension AuthEntityPatterns on AuthEntity {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _AuthEntity value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _AuthEntity() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _AuthEntity value)  $default,){
final _that = this;
switch (_that) {
case _AuthEntity():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _AuthEntity value)?  $default,){
final _that = this;
switch (_that) {
case _AuthEntity() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String? message,  String accessToken,  String? tokenType,  bool? isInitialQuizCompleted,  bool? isInitialQuizFilled,  bool? needsDataUpdate,  bool? isDataUpdated,  String? dataUpdatedAt,  int? completionPercentage,  UserEntity user)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _AuthEntity() when $default != null:
return $default(_that.message,_that.accessToken,_that.tokenType,_that.isInitialQuizCompleted,_that.isInitialQuizFilled,_that.needsDataUpdate,_that.isDataUpdated,_that.dataUpdatedAt,_that.completionPercentage,_that.user);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String? message,  String accessToken,  String? tokenType,  bool? isInitialQuizCompleted,  bool? isInitialQuizFilled,  bool? needsDataUpdate,  bool? isDataUpdated,  String? dataUpdatedAt,  int? completionPercentage,  UserEntity user)  $default,) {final _that = this;
switch (_that) {
case _AuthEntity():
return $default(_that.message,_that.accessToken,_that.tokenType,_that.isInitialQuizCompleted,_that.isInitialQuizFilled,_that.needsDataUpdate,_that.isDataUpdated,_that.dataUpdatedAt,_that.completionPercentage,_that.user);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String? message,  String accessToken,  String? tokenType,  bool? isInitialQuizCompleted,  bool? isInitialQuizFilled,  bool? needsDataUpdate,  bool? isDataUpdated,  String? dataUpdatedAt,  int? completionPercentage,  UserEntity user)?  $default,) {final _that = this;
switch (_that) {
case _AuthEntity() when $default != null:
return $default(_that.message,_that.accessToken,_that.tokenType,_that.isInitialQuizCompleted,_that.isInitialQuizFilled,_that.needsDataUpdate,_that.isDataUpdated,_that.dataUpdatedAt,_that.completionPercentage,_that.user);case _:
  return null;

}
}

}

/// @nodoc


class _AuthEntity implements AuthEntity {
  const _AuthEntity({this.message, required this.accessToken, this.tokenType, this.isInitialQuizCompleted, this.isInitialQuizFilled, this.needsDataUpdate, this.isDataUpdated, this.dataUpdatedAt, this.completionPercentage, required this.user});
  

@override final  String? message;
@override final  String accessToken;
@override final  String? tokenType;
@override final  bool? isInitialQuizCompleted;
@override final  bool? isInitialQuizFilled;
@override final  bool? needsDataUpdate;
@override final  bool? isDataUpdated;
@override final  String? dataUpdatedAt;
@override final  int? completionPercentage;
@override final  UserEntity user;

/// Create a copy of AuthEntity
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$AuthEntityCopyWith<_AuthEntity> get copyWith => __$AuthEntityCopyWithImpl<_AuthEntity>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _AuthEntity&&(identical(other.message, message) || other.message == message)&&(identical(other.accessToken, accessToken) || other.accessToken == accessToken)&&(identical(other.tokenType, tokenType) || other.tokenType == tokenType)&&(identical(other.isInitialQuizCompleted, isInitialQuizCompleted) || other.isInitialQuizCompleted == isInitialQuizCompleted)&&(identical(other.isInitialQuizFilled, isInitialQuizFilled) || other.isInitialQuizFilled == isInitialQuizFilled)&&(identical(other.needsDataUpdate, needsDataUpdate) || other.needsDataUpdate == needsDataUpdate)&&(identical(other.isDataUpdated, isDataUpdated) || other.isDataUpdated == isDataUpdated)&&(identical(other.dataUpdatedAt, dataUpdatedAt) || other.dataUpdatedAt == dataUpdatedAt)&&(identical(other.completionPercentage, completionPercentage) || other.completionPercentage == completionPercentage)&&(identical(other.user, user) || other.user == user));
}


@override
int get hashCode {
    return Object.hash(runtimeType,message,accessToken,tokenType,isInitialQuizCompleted,isInitialQuizFilled,needsDataUpdate,isDataUpdated,dataUpdatedAt,completionPercentage,user);
}

@override
String toString() {
    return 'AuthEntity(message: $message, accessToken: $accessToken, tokenType: $tokenType, isInitialQuizCompleted: $isInitialQuizCompleted, isInitialQuizFilled: $isInitialQuizFilled, needsDataUpdate: $needsDataUpdate, isDataUpdated: $isDataUpdated, dataUpdatedAt: $dataUpdatedAt, completionPercentage: $completionPercentage, user: $user)';
}


}

/// @nodoc
abstract mixin class _$AuthEntityCopyWith<$Res> implements $AuthEntityCopyWith<$Res> {
  factory _$AuthEntityCopyWith(_AuthEntity value, $Res Function(_AuthEntity) _then) = __$AuthEntityCopyWithImpl;
@override @useResult
$Res call({
 String? message, String accessToken, String? tokenType, bool? isInitialQuizCompleted, bool? isInitialQuizFilled, bool? needsDataUpdate, bool? isDataUpdated, String? dataUpdatedAt, int? completionPercentage, UserEntity user
});


@override $UserEntityCopyWith<$Res> get user;

}
/// @nodoc
class __$AuthEntityCopyWithImpl<$Res>
    implements _$AuthEntityCopyWith<$Res> {
  __$AuthEntityCopyWithImpl(this._self, this._then);

  final _AuthEntity _self;
  final $Res Function(_AuthEntity) _then;

/// Create a copy of AuthEntity
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? message = freezed,Object? accessToken = null,Object? tokenType = freezed,Object? isInitialQuizCompleted = freezed,Object? isInitialQuizFilled = freezed,Object? needsDataUpdate = freezed,Object? isDataUpdated = freezed,Object? dataUpdatedAt = freezed,Object? completionPercentage = freezed,Object? user = null,}) {
  return _then(_AuthEntity(
message: freezed == message ? _self.message : message // ignore: cast_nullable_to_non_nullable
as String?,accessToken: null == accessToken ? _self.accessToken : accessToken // ignore: cast_nullable_to_non_nullable
as String,tokenType: freezed == tokenType ? _self.tokenType : tokenType // ignore: cast_nullable_to_non_nullable
as String?,isInitialQuizCompleted: freezed == isInitialQuizCompleted ? _self.isInitialQuizCompleted : isInitialQuizCompleted // ignore: cast_nullable_to_non_nullable
as bool?,isInitialQuizFilled: freezed == isInitialQuizFilled ? _self.isInitialQuizFilled : isInitialQuizFilled // ignore: cast_nullable_to_non_nullable
as bool?,needsDataUpdate: freezed == needsDataUpdate ? _self.needsDataUpdate : needsDataUpdate // ignore: cast_nullable_to_non_nullable
as bool?,isDataUpdated: freezed == isDataUpdated ? _self.isDataUpdated : isDataUpdated // ignore: cast_nullable_to_non_nullable
as bool?,dataUpdatedAt: freezed == dataUpdatedAt ? _self.dataUpdatedAt : dataUpdatedAt // ignore: cast_nullable_to_non_nullable
as String?,completionPercentage: freezed == completionPercentage ? _self.completionPercentage : completionPercentage // ignore: cast_nullable_to_non_nullable
as int?,user: null == user ? _self.user : user // ignore: cast_nullable_to_non_nullable
as UserEntity,
  ));
}

/// Create a copy of AuthEntity
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$UserEntityCopyWith<$Res> get user {
  
  return $UserEntityCopyWith<$Res>(_self.user, (value) {
    return _then(_self.copyWith(user: value));
  });
}
}

/// @nodoc
mixin _$UserEntity {

 int get id; String? get name; String? get email; String? get username; String? get phoneNumber; String? get nik; String? get role; double? get latitude; double? get longitude; dynamic get emailVerifiedAt; DateTime? get createdAt; DateTime? get updatedAt; int? get villageMembersId; bool? get isInitialQuizCompleted; bool? get isInitialQuizFilled; bool? get needsDataUpdate; bool? get isDataUpdated; String? get dataUpdatedAt; int? get completionPercentage; String? get birthPlace; String? get birthDate; String? get address; String? get profilePic; String? get ktpPhoto; int get points;
/// Create a copy of UserEntity
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$UserEntityCopyWith<UserEntity> get copyWith => _$UserEntityCopyWithImpl<UserEntity>(this as UserEntity, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as UserEntity;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is UserEntity&&(identical(other.id, _this.id) || other.id == _this.id)&&(identical(other.name, _this.name) || other.name == _this.name)&&(identical(other.email, _this.email) || other.email == _this.email)&&(identical(other.username, _this.username) || other.username == _this.username)&&(identical(other.phoneNumber, _this.phoneNumber) || other.phoneNumber == _this.phoneNumber)&&(identical(other.nik, _this.nik) || other.nik == _this.nik)&&(identical(other.role, _this.role) || other.role == _this.role)&&(identical(other.latitude, _this.latitude) || other.latitude == _this.latitude)&&(identical(other.longitude, _this.longitude) || other.longitude == _this.longitude)&&const DeepCollectionEquality().equals(other.emailVerifiedAt, _this.emailVerifiedAt)&&(identical(other.createdAt, _this.createdAt) || other.createdAt == _this.createdAt)&&(identical(other.updatedAt, _this.updatedAt) || other.updatedAt == _this.updatedAt)&&(identical(other.villageMembersId, _this.villageMembersId) || other.villageMembersId == _this.villageMembersId)&&(identical(other.isInitialQuizCompleted, _this.isInitialQuizCompleted) || other.isInitialQuizCompleted == _this.isInitialQuizCompleted)&&(identical(other.isInitialQuizFilled, _this.isInitialQuizFilled) || other.isInitialQuizFilled == _this.isInitialQuizFilled)&&(identical(other.needsDataUpdate, _this.needsDataUpdate) || other.needsDataUpdate == _this.needsDataUpdate)&&(identical(other.isDataUpdated, _this.isDataUpdated) || other.isDataUpdated == _this.isDataUpdated)&&(identical(other.dataUpdatedAt, _this.dataUpdatedAt) || other.dataUpdatedAt == _this.dataUpdatedAt)&&(identical(other.completionPercentage, _this.completionPercentage) || other.completionPercentage == _this.completionPercentage)&&(identical(other.birthPlace, _this.birthPlace) || other.birthPlace == _this.birthPlace)&&(identical(other.birthDate, _this.birthDate) || other.birthDate == _this.birthDate)&&(identical(other.address, _this.address) || other.address == _this.address)&&(identical(other.profilePic, _this.profilePic) || other.profilePic == _this.profilePic)&&(identical(other.ktpPhoto, _this.ktpPhoto) || other.ktpPhoto == _this.ktpPhoto)&&(identical(other.points, _this.points) || other.points == _this.points));
}


@override
int get hashCode {
  final _this = this as UserEntity;
  return Object.hashAll([runtimeType,_this.id,_this.name,_this.email,_this.username,_this.phoneNumber,_this.nik,_this.role,_this.latitude,_this.longitude,const DeepCollectionEquality().hash(_this.emailVerifiedAt),_this.createdAt,_this.updatedAt,_this.villageMembersId,_this.isInitialQuizCompleted,_this.isInitialQuizFilled,_this.needsDataUpdate,_this.isDataUpdated,_this.dataUpdatedAt,_this.completionPercentage,_this.birthPlace,_this.birthDate,_this.address,_this.profilePic,_this.ktpPhoto,_this.points]);
}

@override
String toString() {
  final _this = this as UserEntity;
  return 'UserEntity(id: ${_this.id}, name: ${_this.name}, email: ${_this.email}, username: ${_this.username}, phoneNumber: ${_this.phoneNumber}, nik: ${_this.nik}, role: ${_this.role}, latitude: ${_this.latitude}, longitude: ${_this.longitude}, emailVerifiedAt: ${_this.emailVerifiedAt}, createdAt: ${_this.createdAt}, updatedAt: ${_this.updatedAt}, villageMembersId: ${_this.villageMembersId}, isInitialQuizCompleted: ${_this.isInitialQuizCompleted}, isInitialQuizFilled: ${_this.isInitialQuizFilled}, needsDataUpdate: ${_this.needsDataUpdate}, isDataUpdated: ${_this.isDataUpdated}, dataUpdatedAt: ${_this.dataUpdatedAt}, completionPercentage: ${_this.completionPercentage}, birthPlace: ${_this.birthPlace}, birthDate: ${_this.birthDate}, address: ${_this.address}, profilePic: ${_this.profilePic}, ktpPhoto: ${_this.ktpPhoto}, points: ${_this.points})';
}


}

/// @nodoc
abstract mixin class $UserEntityCopyWith<$Res>  {
  factory $UserEntityCopyWith(UserEntity value, $Res Function(UserEntity) _then) = _$UserEntityCopyWithImpl;
@useResult
$Res call({
 int id, String? name, String? email, String? username, String? phoneNumber, String? nik, String? role, double? latitude, double? longitude, dynamic emailVerifiedAt, DateTime? createdAt, DateTime? updatedAt, int? villageMembersId, bool? isInitialQuizCompleted, bool? isInitialQuizFilled, bool? needsDataUpdate, bool? isDataUpdated, String? dataUpdatedAt, int? completionPercentage, String? birthPlace, String? birthDate, String? address, String? profilePic, String? ktpPhoto, int points
});




}
/// @nodoc
class _$UserEntityCopyWithImpl<$Res>
    implements $UserEntityCopyWith<$Res> {
  _$UserEntityCopyWithImpl(this._self, this._then);

  final UserEntity _self;
  final $Res Function(UserEntity) _then;

/// Create a copy of UserEntity
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? name = freezed,Object? email = freezed,Object? username = freezed,Object? phoneNumber = freezed,Object? nik = freezed,Object? role = freezed,Object? latitude = freezed,Object? longitude = freezed,Object? emailVerifiedAt = freezed,Object? createdAt = freezed,Object? updatedAt = freezed,Object? villageMembersId = freezed,Object? isInitialQuizCompleted = freezed,Object? isInitialQuizFilled = freezed,Object? needsDataUpdate = freezed,Object? isDataUpdated = freezed,Object? dataUpdatedAt = freezed,Object? completionPercentage = freezed,Object? birthPlace = freezed,Object? birthDate = freezed,Object? address = freezed,Object? profilePic = freezed,Object? ktpPhoto = freezed,Object? points = null,}) {
  return _then(UserEntity(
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


/// Adds pattern-matching-related methods to [UserEntity].
extension UserEntityPatterns on UserEntity {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _UserEntity value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _UserEntity() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _UserEntity value)  $default,){
final _that = this;
switch (_that) {
case _UserEntity():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _UserEntity value)?  $default,){
final _that = this;
switch (_that) {
case _UserEntity() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( int id,  String? name,  String? email,  String? username,  String? phoneNumber,  String? nik,  String? role,  double? latitude,  double? longitude,  dynamic emailVerifiedAt,  DateTime? createdAt,  DateTime? updatedAt,  int? villageMembersId,  bool? isInitialQuizCompleted,  bool? isInitialQuizFilled,  bool? needsDataUpdate,  bool? isDataUpdated,  String? dataUpdatedAt,  int? completionPercentage,  String? birthPlace,  String? birthDate,  String? address,  String? profilePic,  String? ktpPhoto,  int points)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _UserEntity() when $default != null:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( int id,  String? name,  String? email,  String? username,  String? phoneNumber,  String? nik,  String? role,  double? latitude,  double? longitude,  dynamic emailVerifiedAt,  DateTime? createdAt,  DateTime? updatedAt,  int? villageMembersId,  bool? isInitialQuizCompleted,  bool? isInitialQuizFilled,  bool? needsDataUpdate,  bool? isDataUpdated,  String? dataUpdatedAt,  int? completionPercentage,  String? birthPlace,  String? birthDate,  String? address,  String? profilePic,  String? ktpPhoto,  int points)  $default,) {final _that = this;
switch (_that) {
case _UserEntity():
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( int id,  String? name,  String? email,  String? username,  String? phoneNumber,  String? nik,  String? role,  double? latitude,  double? longitude,  dynamic emailVerifiedAt,  DateTime? createdAt,  DateTime? updatedAt,  int? villageMembersId,  bool? isInitialQuizCompleted,  bool? isInitialQuizFilled,  bool? needsDataUpdate,  bool? isDataUpdated,  String? dataUpdatedAt,  int? completionPercentage,  String? birthPlace,  String? birthDate,  String? address,  String? profilePic,  String? ktpPhoto,  int points)?  $default,) {final _that = this;
switch (_that) {
case _UserEntity() when $default != null:
return $default(_that.id,_that.name,_that.email,_that.username,_that.phoneNumber,_that.nik,_that.role,_that.latitude,_that.longitude,_that.emailVerifiedAt,_that.createdAt,_that.updatedAt,_that.villageMembersId,_that.isInitialQuizCompleted,_that.isInitialQuizFilled,_that.needsDataUpdate,_that.isDataUpdated,_that.dataUpdatedAt,_that.completionPercentage,_that.birthPlace,_that.birthDate,_that.address,_that.profilePic,_that.ktpPhoto,_that.points);case _:
  return null;

}
}

}

/// @nodoc


class _UserEntity extends UserEntity {
  const _UserEntity({required this.id, this.name, this.email, this.username, this.phoneNumber, this.nik, this.role, this.latitude, this.longitude, this.emailVerifiedAt, this.createdAt, this.updatedAt, this.villageMembersId, this.isInitialQuizCompleted, this.isInitialQuizFilled, this.needsDataUpdate, this.isDataUpdated, this.dataUpdatedAt, this.completionPercentage, this.birthPlace, this.birthDate, this.address, this.profilePic, this.ktpPhoto, this.points = 0}): super._();
  

@override final  int id;
@override final  String? name;
@override final  String? email;
@override final  String? username;
@override final  String? phoneNumber;
@override final  String? nik;
@override final  String? role;
@override final  double? latitude;
@override final  double? longitude;
@override final  dynamic emailVerifiedAt;
@override final  DateTime? createdAt;
@override final  DateTime? updatedAt;
@override final  int? villageMembersId;
@override final  bool? isInitialQuizCompleted;
@override final  bool? isInitialQuizFilled;
@override final  bool? needsDataUpdate;
@override final  bool? isDataUpdated;
@override final  String? dataUpdatedAt;
@override final  int? completionPercentage;
@override final  String? birthPlace;
@override final  String? birthDate;
@override final  String? address;
@override final  String? profilePic;
@override final  String? ktpPhoto;
@override@JsonKey() final  int points;

/// Create a copy of UserEntity
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$UserEntityCopyWith<_UserEntity> get copyWith => __$UserEntityCopyWithImpl<_UserEntity>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _UserEntity&&(identical(other.id, id) || other.id == id)&&(identical(other.name, name) || other.name == name)&&(identical(other.email, email) || other.email == email)&&(identical(other.username, username) || other.username == username)&&(identical(other.phoneNumber, phoneNumber) || other.phoneNumber == phoneNumber)&&(identical(other.nik, nik) || other.nik == nik)&&(identical(other.role, role) || other.role == role)&&(identical(other.latitude, latitude) || other.latitude == latitude)&&(identical(other.longitude, longitude) || other.longitude == longitude)&&const DeepCollectionEquality().equals(other.emailVerifiedAt, emailVerifiedAt)&&(identical(other.createdAt, createdAt) || other.createdAt == createdAt)&&(identical(other.updatedAt, updatedAt) || other.updatedAt == updatedAt)&&(identical(other.villageMembersId, villageMembersId) || other.villageMembersId == villageMembersId)&&(identical(other.isInitialQuizCompleted, isInitialQuizCompleted) || other.isInitialQuizCompleted == isInitialQuizCompleted)&&(identical(other.isInitialQuizFilled, isInitialQuizFilled) || other.isInitialQuizFilled == isInitialQuizFilled)&&(identical(other.needsDataUpdate, needsDataUpdate) || other.needsDataUpdate == needsDataUpdate)&&(identical(other.isDataUpdated, isDataUpdated) || other.isDataUpdated == isDataUpdated)&&(identical(other.dataUpdatedAt, dataUpdatedAt) || other.dataUpdatedAt == dataUpdatedAt)&&(identical(other.completionPercentage, completionPercentage) || other.completionPercentage == completionPercentage)&&(identical(other.birthPlace, birthPlace) || other.birthPlace == birthPlace)&&(identical(other.birthDate, birthDate) || other.birthDate == birthDate)&&(identical(other.address, address) || other.address == address)&&(identical(other.profilePic, profilePic) || other.profilePic == profilePic)&&(identical(other.ktpPhoto, ktpPhoto) || other.ktpPhoto == ktpPhoto)&&(identical(other.points, points) || other.points == points));
}


@override
int get hashCode {
    return Object.hashAll([runtimeType,id,name,email,username,phoneNumber,nik,role,latitude,longitude,const DeepCollectionEquality().hash(emailVerifiedAt),createdAt,updatedAt,villageMembersId,isInitialQuizCompleted,isInitialQuizFilled,needsDataUpdate,isDataUpdated,dataUpdatedAt,completionPercentage,birthPlace,birthDate,address,profilePic,ktpPhoto,points]);
}

@override
String toString() {
    return 'UserEntity(id: $id, name: $name, email: $email, username: $username, phoneNumber: $phoneNumber, nik: $nik, role: $role, latitude: $latitude, longitude: $longitude, emailVerifiedAt: $emailVerifiedAt, createdAt: $createdAt, updatedAt: $updatedAt, villageMembersId: $villageMembersId, isInitialQuizCompleted: $isInitialQuizCompleted, isInitialQuizFilled: $isInitialQuizFilled, needsDataUpdate: $needsDataUpdate, isDataUpdated: $isDataUpdated, dataUpdatedAt: $dataUpdatedAt, completionPercentage: $completionPercentage, birthPlace: $birthPlace, birthDate: $birthDate, address: $address, profilePic: $profilePic, ktpPhoto: $ktpPhoto, points: $points)';
}


}

/// @nodoc
abstract mixin class _$UserEntityCopyWith<$Res> implements $UserEntityCopyWith<$Res> {
  factory _$UserEntityCopyWith(_UserEntity value, $Res Function(_UserEntity) _then) = __$UserEntityCopyWithImpl;
@override @useResult
$Res call({
 int id, String? name, String? email, String? username, String? phoneNumber, String? nik, String? role, double? latitude, double? longitude, dynamic emailVerifiedAt, DateTime? createdAt, DateTime? updatedAt, int? villageMembersId, bool? isInitialQuizCompleted, bool? isInitialQuizFilled, bool? needsDataUpdate, bool? isDataUpdated, String? dataUpdatedAt, int? completionPercentage, String? birthPlace, String? birthDate, String? address, String? profilePic, String? ktpPhoto, int points
});




}
/// @nodoc
class __$UserEntityCopyWithImpl<$Res>
    implements _$UserEntityCopyWith<$Res> {
  __$UserEntityCopyWithImpl(this._self, this._then);

  final _UserEntity _self;
  final $Res Function(_UserEntity) _then;

/// Create a copy of UserEntity
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? name = freezed,Object? email = freezed,Object? username = freezed,Object? phoneNumber = freezed,Object? nik = freezed,Object? role = freezed,Object? latitude = freezed,Object? longitude = freezed,Object? emailVerifiedAt = freezed,Object? createdAt = freezed,Object? updatedAt = freezed,Object? villageMembersId = freezed,Object? isInitialQuizCompleted = freezed,Object? isInitialQuizFilled = freezed,Object? needsDataUpdate = freezed,Object? isDataUpdated = freezed,Object? dataUpdatedAt = freezed,Object? completionPercentage = freezed,Object? birthPlace = freezed,Object? birthDate = freezed,Object? address = freezed,Object? profilePic = freezed,Object? ktpPhoto = freezed,Object? points = null,}) {
  return _then(_UserEntity(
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
