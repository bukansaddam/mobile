import 'dart:io';

import 'package:akar/core/constants/api_constants.dart';
import 'package:akar/core/errors/exceptions.dart';
import 'package:akar/core/network/base_remote_data_source.dart';
import 'package:akar/core/offline/offline_master_cache_local_datasource.dart';
import 'package:akar/core/utils/error_utils.dart';
import 'package:akar/core/utils/file_security_utils.dart';
import 'package:akar/core/utils/image_compress_helper.dart';
import 'package:akar/features/linmas/mijel/data/models/mijel_deposit_model.dart';
import 'package:akar/features/linmas/mijel/data/models/mijel_location_model.dart';
import 'package:akar/utils/app_logger.dart';
import 'package:dio/dio.dart';

abstract class MijelRemoteDataSource {
  Future<MijelMyDepositsResponseModel> getMyDeposits({
    int page = 1,
    int perPage = 10,
    String sortBy = 'date',
    String sortDirection = 'desc',
    int? locationId,
    String? dateFrom,
    String? dateTo,
  });

  Future<MijelLocationsResponseModel> getLocations({
    String? search,
    double? lat,
    double? lng,
  });

  Future<MijelDepositModel> createDeposit({
    required int locationId,
    required double volumeLiter,
    required String reportDate,
    String? notes,
    String? photoPath,
    String? idempotencyKey,
    bool skipMediaPreparation = false,
  });

  Future<MijelDepositModel> updateDeposit({
    required int id,
    required int locationId,
    required double volumeLiter,
    required String reportDate,
    String? notes,
    String? photoPath,
    bool removePhoto = false,
    bool skipMediaPreparation = false,
  });

  Future<void> deleteDeposit(int id);

  void cancelPending();
}

class MijelRemoteDataSourceImpl extends BaseRemoteDataSource
    implements MijelRemoteDataSource {
  static final Options _multipartOptions = Options(
    contentType: Headers.multipartFormDataContentType,
    sendTimeout: const Duration(minutes: 2),
    receiveTimeout: const Duration(minutes: 1),
  );

  final Dio? _dioOverride;
  final OfflineMasterCacheLocalDatasource? _masterCache;
  final bool skipImageCompression;

  CancelToken? _depositsToken;
  CancelToken? _locationsToken;
  CancelToken? _createToken;
  CancelToken? _updateToken;
  CancelToken? _deleteToken;

  MijelRemoteDataSourceImpl({
    Dio? dioClient,
    OfflineMasterCacheLocalDatasource? masterCache,
    this.skipImageCompression = false,
  }) : _dioOverride = dioClient,
       _masterCache = masterCache;

  @override
  Dio get dio => _dioOverride ?? super.dio;

  @override
  Future<MijelMyDepositsResponseModel> getMyDeposits({
    int page = 1,
    int perPage = 10,
    String sortBy = 'date',
    String sortDirection = 'desc',
    int? locationId,
    String? dateFrom,
    String? dateTo,
  }) async {
    _cancel(_depositsToken);
    final token = CancelToken();
    _depositsToken = token;

    try {
      final query = <String, dynamic>{
        'page': page,
        'per_page': perPage,
        'sort_by': sortBy,
        'sort_direction': sortDirection,
      };
      if (locationId != null) query['location_id'] = locationId;
      if (dateFrom != null && dateFrom.trim().isNotEmpty) {
        query['date_from'] = dateFrom.trim();
      }
      if (dateTo != null && dateTo.trim().isNotEmpty) {
        query['date_to'] = dateTo.trim();
      }

      final response = await dio.get(
        ApiConstants.mijelMyDeposits,
        queryParameters: query,
        cancelToken: token,
      );
      final map = _asMap(response.data);
      return MijelMyDepositsResponseModel.fromJson(map);
    } catch (e, s) {
      throw _mapError(
        'getMyDeposits',
        e,
        s,
        'Gagal memuat daftar setoran mijel',
      );
    } finally {
      if (identical(_depositsToken, token)) _depositsToken = null;
    }
  }

  @override
  Future<MijelLocationsResponseModel> getLocations({
    String? search,
    double? lat,
    double? lng,
  }) async {
    _cancel(_locationsToken);
    final token = CancelToken();
    _locationsToken = token;

    try {
      final query = <String, dynamic>{};
      if (search != null && search.trim().isNotEmpty) {
        query['search'] = search.trim();
      }
      if (lat != null) query['lat'] = lat;
      if (lng != null) query['lng'] = lng;

      final response = await dio.get(
        ApiConstants.mijelLocations,
        queryParameters: query.isNotEmpty ? query : null,
        cancelToken: token,
      );
      if (query.isEmpty) {
        await _masterCache?.saveCache(
          OfflineMasterCacheLocalDatasource.keyMijelLocations,
          response.data,
        );
      }
      return MijelLocationsResponseModel.fromJson(_asMap(response.data));
    } catch (e, s) {
      final cached = await _masterCache?.getCache(
        OfflineMasterCacheLocalDatasource.keyMijelLocations,
      );
      if (cached is Map) {
        return MijelLocationsResponseModel.fromJson(
          Map<String, dynamic>.from(cached),
        );
      }
      throw _mapError(
        'getLocations',
        e,
        s,
        'Gagal memuat daftar titik kumpul mijel',
      );
    } finally {
      if (identical(_locationsToken, token)) _locationsToken = null;
    }
  }

  @override
  Future<MijelDepositModel> createDeposit({
    required int locationId,
    required double volumeLiter,
    required String reportDate,
    String? notes,
    String? photoPath,
    String? idempotencyKey,
    bool skipMediaPreparation = false,
  }) async {
    _cancel(_createToken);
    final token = CancelToken();
    _createToken = token;

    try {
      final formMap = <String, dynamic>{
        'location_id': locationId,
        'volume_liter': volumeLiter,
        'report_date': reportDate,
      };
      final trimmedNotes = notes?.trim();
      if (trimmedNotes != null && trimmedNotes.isNotEmpty) {
        formMap['notes'] = trimmedNotes;
      }

      final trimmedPhoto = photoPath?.trim();
      if (trimmedPhoto != null &&
          trimmedPhoto.isNotEmpty &&
          !_isRemoteUrl(trimmedPhoto)) {
        formMap['photo'] = await _preparePhotoPart(
          File(trimmedPhoto),
          skipCompression: skipMediaPreparation || skipImageCompression,
        );
      }

      final trimmedKey = idempotencyKey?.trim();
      final headers = (trimmedKey != null && trimmedKey.isNotEmpty)
          ? <String, dynamic>{'X-Idempotency-Key': trimmedKey}
          : null;

      final response = await dio.post(
        ApiConstants.mijelDeposits,
        data: FormData.fromMap(formMap),
        cancelToken: token,
        options: _multipartOptions.copyWith(headers: headers),
      );

      final dataMap = _extractDataMap(
        response.data,
        fallbackMessage: 'Gagal mencatat setoran mijel',
      );
      return MijelDepositModel.fromJson(dataMap);
    } catch (e, s) {
      throw _mapError('createDeposit', e, s, 'Gagal mencatat setoran mijel');
    } finally {
      if (identical(_createToken, token)) _createToken = null;
    }
  }

  @override
  Future<MijelDepositModel> updateDeposit({
    required int id,
    required int locationId,
    required double volumeLiter,
    required String reportDate,
    String? notes,
    String? photoPath,
    bool removePhoto = false,
    bool skipMediaPreparation = false,
  }) async {
    _cancel(_updateToken);
    final token = CancelToken();
    _updateToken = token;

    try {
      final formMap = <String, dynamic>{
        '_method': 'PUT',
        'location_id': locationId,
        'volume_liter': volumeLiter,
        'report_date': reportDate,
        'notes': notes?.trim() ?? '',
      };

      final trimmedPhoto = photoPath?.trim();
      if (trimmedPhoto != null &&
          trimmedPhoto.isNotEmpty &&
          !_isRemoteUrl(trimmedPhoto)) {
        formMap['photo'] = await _preparePhotoPart(
          File(trimmedPhoto),
          skipCompression: skipMediaPreparation || skipImageCompression,
        );
      } else if (removePhoto) {
        formMap['remove_photo'] = '1';
      }

      final response = await dio.post(
        ApiConstants.mijelDepositDetail(id),
        data: FormData.fromMap(formMap),
        cancelToken: token,
        options: _multipartOptions,
      );

      final dataMap = _extractDataMap(
        response.data,
        fallbackMessage: 'Gagal memperbarui setoran mijel',
      );
      return MijelDepositModel.fromJson(dataMap);
    } catch (e, s) {
      throw _mapError(
        'updateDeposit',
        e,
        s,
        'Gagal memperbarui setoran mijel',
      );
    } finally {
      if (identical(_updateToken, token)) _updateToken = null;
    }
  }

  @override
  Future<void> deleteDeposit(int id) async {
    _cancel(_deleteToken);
    final token = CancelToken();
    _deleteToken = token;

    try {
      await dio.delete(
        ApiConstants.mijelDepositDetail(id),
        cancelToken: token,
      );
    } catch (e, s) {
      throw _mapError('deleteDeposit', e, s, 'Gagal menghapus setoran mijel');
    } finally {
      if (identical(_deleteToken, token)) _deleteToken = null;
    }
  }

  @override
  void cancelPending() {
    _cancel(_depositsToken);
    _cancel(_locationsToken);
    _cancel(_createToken);
    _cancel(_updateToken);
    _cancel(_deleteToken);
    _depositsToken = null;
    _locationsToken = null;
    _createToken = null;
    _updateToken = null;
    _deleteToken = null;
  }

  void _cancel(CancelToken? token) {
    if (token != null && !token.isCancelled) {
      token.cancel('Cancelled by caller');
    }
  }

  bool _isRemoteUrl(String path) =>
      path.startsWith('http://') || path.startsWith('https://');

  Future<MultipartFile> _preparePhotoPart(
    File file, {
    required bool skipCompression,
  }) async {
    FileSecurityUtils.validateImageFile(file);
    final prepared = skipCompression
        ? file
        : await ImageCompressHelper.compressToWebp(
            file,
            resolveDeviceLocationIfMissing: true,
          );
    final fileName = prepared.path.split('/').last;
    return MultipartFile.fromFile(prepared.path, filename: fileName);
  }

  Map<String, dynamic> _asMap(dynamic raw) {
    if (raw is Map<String, dynamic>) return raw;
    if (raw is Map) return Map<String, dynamic>.from(raw);
    throw const ServerException('Format response server tidak sesuai');
  }

  Map<String, dynamic> _extractDataMap(
    dynamic raw, {
    required String fallbackMessage,
  }) {
    final map = _asMap(raw);
    if (map['success'] == false) {
      final msg = ErrorUtils.parseErrorMessage(map);
      throw ServerException(msg.isNotEmpty ? msg : fallbackMessage);
    }
    final data = map['data'];
    if (data is Map<String, dynamic>) return data;
    if (data is Map) return Map<String, dynamic>.from(data);
    return map;
  }

  AppException _mapError(
    String action,
    Object error,
    StackTrace stackTrace,
    String fallbackMessage,
  ) {
    if (error is AppException) return error;

    if (error is DioException) {
      if (error.type == DioExceptionType.cancel) {
        return const NetworkException('Permintaan dibatalkan');
      }
      if (ErrorUtils.isNetworkException(error)) {
        return NetworkException(
          ErrorUtils.parseErrorMessage(error),
          statusCode: error.response?.statusCode,
        );
      }

      final statusCode = error.response?.statusCode;
      final body = error.response?.data;
      final msg = ErrorUtils.parseErrorMessage(error);
      final effectiveMsg = msg.isNotEmpty ? msg : fallbackMessage;

      if (statusCode == 401 || statusCode == 403) {
        return UnauthorizedException(effectiveMsg, statusCode: statusCode);
      }
      if (statusCode == 404) {
        return NotFoundException(effectiveMsg);
      }
      if (statusCode == 400 || statusCode == 422) {
        return ValidationException(
          effectiveMsg,
          errors: _parseFieldErrors(body),
          statusCode: statusCode ?? 422,
        );
      }
      return ServerException(effectiveMsg, statusCode: statusCode ?? 500);
    }

    AppLogger.e('[MIJEL_DS] Unexpected error in $action', error, stackTrace);
    return ServerException(fallbackMessage);
  }

  Map<String, List<String>>? _parseFieldErrors(dynamic body) {
    if (body is! Map) return null;
    final errors = body['errors'];
    if (errors is! Map) return null;
    final result = <String, List<String>>{};
    errors.forEach((key, value) {
      final field = key.toString();
      if (value is List) {
        final msgs = value
            .map((e) => e?.toString().trim() ?? '')
            .where((e) => e.isNotEmpty)
            .toList();
        if (msgs.isNotEmpty) result[field] = msgs;
      } else if (value != null && value.toString().trim().isNotEmpty) {
        result[field] = [value.toString().trim()];
      }
    });
    return result.isEmpty ? null : result;
  }
}
