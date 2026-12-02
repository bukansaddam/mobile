import 'dart:io';

import 'package:akar/core/constants/api_constants.dart';
import 'package:akar/core/errors/exceptions.dart';
import 'package:akar/core/network/base_remote_data_source.dart';
import 'package:akar/core/utils/error_utils.dart';
import 'package:akar/core/utils/file_security_utils.dart';
import 'package:akar/core/utils/image_compress_helper.dart';
import 'package:akar/features/auth/data/models/auth_model.dart';
import 'package:akar/features/linmas/data_update/data/models/data_update_profile_model.dart';
import 'package:akar/features/linmas/data_update/domain/entities/submit_data_update_params.dart';
import 'package:akar/utils/app_logger.dart';
import 'package:dio/dio.dart';

abstract class DataUpdateRemoteDatasource {
  Future<DataUpdateProfileModel> getDataUpdateProfile();

  Future<UserModel> submitDataUpdate(SubmitDataUpdateParams params);

  void cancelPending();
}

class DataUpdateRemoteDatasourceImpl extends BaseRemoteDataSource
    implements DataUpdateRemoteDatasource {
  static const int _maxUploadBytes = 5 * 1024 * 1024;

  final Dio? _dioOverride;
  CancelToken? _activeGetCancelToken;
  CancelToken? _activeSubmitCancelToken;

  DataUpdateRemoteDatasourceImpl({Dio? dioClient}) : _dioOverride = dioClient;

  @override
  Dio get dio => _dioOverride ?? super.dio;

  @override
  Future<DataUpdateProfileModel> getDataUpdateProfile() async {
    _cancelToken(_activeGetCancelToken);
    final cancelToken = CancelToken();
    _activeGetCancelToken = cancelToken;

    try {
      final response = await dio.get(
        ApiConstants.officerDataUpdate,
        cancelToken: cancelToken,
      );
      final map = _extractPayloadMap(
        response,
        fallbackMessage: 'Gagal memuat data pengkinian petugas',
      );
      return DataUpdateProfileModel.fromJson(map);
    } on DioException catch (e) {
      if (e.type == DioExceptionType.cancel) {
        AppLogger.d('[DATA_UPDATE_DS] getDataUpdateProfile dibatalkan');
      } else {
        AppLogger.e(
          '[DATA_UPDATE_DS] getDataUpdateProfile DioException (status: ${e.response?.statusCode}, type: ${e.type})',
          null,
          e.stackTrace,
        );
      }
      throw ErrorUtils.toAppException(
        e,
        fallbackMessage: 'Gagal memuat data pengkinian petugas',
      );
    } on AppException {
      rethrow;
    } catch (e, s) {
      AppLogger.e(
        '[DATA_UPDATE_DS] getDataUpdateProfile unexpected error (${e.runtimeType})',
        null,
        s,
      );
      throw ErrorUtils.toAppException(
        e,
        fallbackMessage: 'Gagal memuat data pengkinian petugas',
      );
    } finally {
      if (identical(_activeGetCancelToken, cancelToken)) {
        _activeGetCancelToken = null;
      }
    }
  }

  @override
  Future<UserModel> submitDataUpdate(SubmitDataUpdateParams params) async {
    _cancelToken(_activeSubmitCancelToken);
    final cancelToken = CancelToken();
    _activeSubmitCancelToken = cancelToken;

    try {
      final gender = params.gender?.trim();
      final position = params.position?.trim();

      final formMap = <String, dynamic>{
        'nik': params.nik.trim(),
        'name': params.name.trim(),
        'birth_date': params.birthDate.trim(),
        if (gender != null && gender.isNotEmpty) 'gender': gender,
        'religion': params.religion.trim(),
        'address': params.address.trim(),
        'phone': params.phoneNumber.trim(),
        'email': params.email.trim(),
        'province_id': params.provinceId.trim(),
        'regency_id': params.regencyId.trim(),
        'district_id': params.districtId.trim(),
        'village_id': params.villageId.trim(),
        if (params.latitude != null) 'latitude': params.latitude,
        if (params.longitude != null) 'longitude': params.longitude,
        if (position != null && position.isNotEmpty) 'position': position,
        'declaration_accepted': params.declarationAccepted ? '1' : '0',
      };

      if (params.ktpPhoto != null) {
        formMap['ktp_photo'] = await _prepareImagePart(params.ktpPhoto!);
      }
      if (params.profilePic != null) {
        formMap['profile_pic'] = await _prepareImagePart(params.profilePic!);
      }

      final response = await dio.post(
        ApiConstants.officerDataUpdate,
        data: FormData.fromMap(formMap),
        cancelToken: cancelToken,
        options: Options(
          contentType: Headers.multipartFormDataContentType,
          sendTimeout: const Duration(minutes: 2),
          receiveTimeout: const Duration(minutes: 1),
        ),
      );

      final payload = _extractPayloadMap(
        response,
        fallbackMessage: 'Gagal menyimpan pengkinian data',
      );
      return _parseUpdatedUser(payload);
    } on FileSecurityException {
      rethrow;
    } on AppException {
      rethrow;
    } on DioException catch (e) {
      if (e.type == DioExceptionType.cancel) {
        AppLogger.d('[DATA_UPDATE_DS] submitDataUpdate dibatalkan');
      } else {
        AppLogger.e(
          '[DATA_UPDATE_DS] submitDataUpdate DioException (status: ${e.response?.statusCode}, type: ${e.type})',
          null,
          e.stackTrace,
        );
      }
      throw ErrorUtils.toAppException(
        e,
        fallbackMessage: 'Gagal menyimpan pengkinian data',
      );
    } catch (e, s) {
      AppLogger.e(
        '[DATA_UPDATE_DS] submitDataUpdate unexpected error (${e.runtimeType})',
        null,
        s,
      );
      throw ErrorUtils.toAppException(
        e,
        fallbackMessage: 'Gagal menyimpan pengkinian data',
      );
    } finally {
      if (identical(_activeSubmitCancelToken, cancelToken)) {
        _activeSubmitCancelToken = null;
      }
    }
  }

  @override
  void cancelPending() {
    _cancelToken(_activeGetCancelToken);
    _activeGetCancelToken = null;
    _cancelToken(_activeSubmitCancelToken);
    _activeSubmitCancelToken = null;
  }

  void _cancelToken(CancelToken? token) {
    if (token != null && !token.isCancelled) {
      token.cancel('Permintaan dibatalkan');
    }
  }

  Future<MultipartFile> _prepareImagePart(File file) async {
    FileSecurityUtils.validateImageFile(file);
    final compressed = await ImageCompressHelper.compressToWebp(
      file,
      watermark: false,
    );
    FileSecurityUtils.validateImageFile(
      compressed,
      maxSizeBytes: _maxUploadBytes,
    );
    final fileName = compressed.path.split('/').last;
    final extension = fileName.split('.').last.toLowerCase();
    final subtype = extension == 'jpg' ? 'jpeg' : extension;
    return MultipartFile.fromFile(
      compressed.path,
      filename: fileName,
      contentType: DioMediaType('image', subtype),
    );
  }

  Map<String, dynamic> _extractPayloadMap(
    Response<dynamic> response, {
    required String fallbackMessage,
  }) {
    final raw = response.data;
    final map = raw is Map<String, dynamic>
        ? raw
        : raw is Map
        ? Map<String, dynamic>.from(raw)
        : null;
    final statusCode = response.statusCode ?? 200;
    final explicitSuccess = map?['success'] ?? map?['is_success'];
    if (statusCode >= 400 || explicitSuccess == false) {
      throw ErrorUtils.toAppException(
        DioException(
          requestOptions: response.requestOptions,
          response: response,
          type: DioExceptionType.badResponse,
        ),
        fallbackMessage: fallbackMessage,
      );
    }
    if (map == null) {
      throw const ServerException('Format respons server tidak sesuai');
    }
    return map;
  }

  UserModel _parseUpdatedUser(Map<String, dynamic> rawMap) {
    final outer =
        rawMap['data'] is Map &&
            rawMap['user'] == null &&
            rawMap['id'] == null
        ? Map<String, dynamic>.from(rawMap['data'] as Map)
        : rawMap;

    final hasNestedUser = outer['user'] is Map;
    final userMap = hasNestedUser
        ? Map<String, dynamic>.from(outer['user'] as Map)
        : Map<String, dynamic>.from(outer);

    if (hasNestedUser) {
      AuthModel.copyRootFlagsToUserMap(outer, userMap);
      if (userMap['village_member'] == null && outer['village_member'] is Map) {
        userMap['village_member'] = outer['village_member'];
      }
      if (userMap['public_member'] == null && outer['public_member'] is Map) {
        userMap['public_member'] = outer['public_member'];
      }
      for (final key in const [
        'birth_date',
        'address',
        'profile_pic',
        'photo_url',
        'ktp_photo_url',
        'ktp_url',
        'ktp_photo',
      ]) {
        if (userMap[key] == null && outer[key] != null) {
          userMap[key] = outer[key];
        }
      }
    }

    return UserModel.fromJson(userMap);
  }
}
