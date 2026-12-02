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
      if (response.statusCode == 404 || response.statusCode == 501) {
        return await _fetchFromMeFallback(cancelToken);
      }
      final map = _extractPayloadMap(
        response,
        fallbackMessage: 'Gagal memuat data pengkinian petugas',
      );
      return DataUpdateProfileModel.fromJson(map);
    } on DioException catch (e) {
      final statusCode = e.response?.statusCode;
      if (statusCode == 404 || statusCode == 501) {
        AppLogger.w(
          '[DATA_UPDATE_DS] GET officerDataUpdate returned $statusCode, falling back to me endpoint',
        );
        return await _fetchFromMeFallback(cancelToken);
      }
      AppLogger.e(
        '[DATA_UPDATE_DS] getDataUpdateProfile DioException (status: $statusCode, type: ${e.type})',
        null,
        e.stackTrace,
      );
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

  Future<DataUpdateProfileModel> _fetchFromMeFallback(
    CancelToken cancelToken,
  ) async {
    try {
      final response = await dio.get(
        ApiConstants.me,
        cancelToken: cancelToken,
      );
      final map = _extractPayloadMap(
        response,
        fallbackMessage: 'Gagal memuat profil petugas',
      );
      return DataUpdateProfileModel.fromMePayload(map);
    } on AppException {
      rethrow;
    } on DioException catch (e) {
      AppLogger.e(
        '[DATA_UPDATE_DS] Fallback GET me DioException (status: ${e.response?.statusCode}, type: ${e.type})',
        null,
        e.stackTrace,
      );
      throw ErrorUtils.toAppException(
        e,
        fallbackMessage: 'Gagal memuat profil petugas',
      );
    }
  }

  @override
  Future<UserModel> submitDataUpdate(SubmitDataUpdateParams params) async {
    _cancelToken(_activeSubmitCancelToken);
    final cancelToken = CancelToken();
    _activeSubmitCancelToken = cancelToken;

    try {
      final formMap = <String, dynamic>{
        'nik': params.nik.trim(),
        'name': params.name.trim(),
        'birth_place': params.birthPlace.trim(),
        'birth_date': params.birthDate.trim(),
        'address': params.address.trim(),
        'phone': params.phoneNumber.trim(),
        'email': params.email.trim(),
        'domicile_province_id': params.domicileProvinceId.trim(),
        'domicile_province_name': params.domicileProvinceName.trim(),
        'domicile_regency_id': params.domicileRegencyId.trim(),
        'domicile_regency_name': params.domicileRegencyName.trim(),
        'domicile_district_id': params.domicileDistrictId.trim(),
        'domicile_district_name': params.domicileDistrictName.trim(),
        'domicile_village_id': params.domicileVillageId.trim(),
        'domicile_village_name': params.domicileVillageName.trim(),
        'domicile_postal_code': params.domicilePostalCode.trim(),
        'domicile_address': params.domicileAddress.trim(),
        if (params.domicileLatitude != null)
          'domicile_latitude': params.domicileLatitude,
        if (params.domicileLongitude != null)
          'domicile_longitude': params.domicileLongitude,
        'member_category_id': params.memberCategoryId.trim(),
        if (params.memberCategory != null &&
            params.memberCategory!.trim().isNotEmpty)
          'member_category': params.memberCategory!.trim(),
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
      AppLogger.e(
        '[DATA_UPDATE_DS] submitDataUpdate DioException (status: ${e.response?.statusCode}, type: ${e.type})',
        null,
        e.stackTrace,
      );
      // Forward DioException directly through ErrorUtils so 422 field errors stay intact.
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
    final outer = rawMap['data'] is Map &&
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
        'birth_place',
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
