import 'dart:io';

import 'package:akar/core/constants/api_constants.dart';
import 'package:akar/core/errors/exceptions.dart';
import 'package:akar/core/network/base_remote_data_source.dart';
import 'package:akar/core/offline/offline_master_cache_local_datasource.dart';
import 'package:akar/core/utils/error_utils.dart';
import 'package:akar/core/utils/image_compress_helper.dart';
import 'package:akar/features/linmas/jaga_incinerator/data/models/incinerator_report_model.dart';
import 'package:akar/features/linmas/jaga_incinerator/data/models/incinerator_unit_model.dart';
import 'package:akar/features/linmas/jaga_incinerator/domain/entities/incinerator_report_entity.dart';
import 'package:akar/utils/app_logger.dart';
import 'package:dio/dio.dart';

abstract class JagaIncineratorRemoteDataSource {
  Future<List<IncineratorUnitModel>> getUnits({
    String? search,
    String? provinceId,
    String? regencyId,
    String? districtId,
    double? lat,
    double? lng,
  });

  Future<IncineratorMyReportsResponseModel> getMyReports({
    int page = 1,
    int perPage = 10,
    String? status,
    String? condition,
    String? districtId,
    String? search,
  });

  Future<IncineratorReportModel> getReportDetail(int id);

  Future<IncineratorReportModel> createReport(
    IncineratorReportSubmissionParams params, {
    bool skipMediaPreparation = false,
  });

  Future<IncineratorReportModel> updateReport({
    required int id,
    required IncineratorReportSubmissionParams params,
    bool skipMediaPreparation = false,
  });

  Future<void> deleteReport(int id);

  void cancelPending();
}

class JagaIncineratorRemoteDataSourceImpl extends BaseRemoteDataSource
    implements JagaIncineratorRemoteDataSource {
  static final Options _multipartOptions = Options(
    contentType: Headers.multipartFormDataContentType,
    sendTimeout: const Duration(minutes: 2),
    receiveTimeout: const Duration(minutes: 1),
  );

  final Dio? _dioOverride;
  final OfflineMasterCacheLocalDatasource? _masterCache;
  final bool skipImageCompression;

  CancelToken? _unitsToken;
  CancelToken? _listToken;
  CancelToken? _detailToken;
  CancelToken? _createToken;
  CancelToken? _updateToken;
  CancelToken? _deleteToken;

  JagaIncineratorRemoteDataSourceImpl({
    Dio? dioClient,
    this._masterCache,
    this.skipImageCompression = false,
  }) : _dioOverride = dioClient;

  @override
  Dio get dio => _dioOverride ?? super.dio;

  @override
  Future<List<IncineratorUnitModel>> getUnits({
    String? search,
    String? provinceId,
    String? regencyId,
    String? districtId,
    double? lat,
    double? lng,
  }) async {
    _cancel(_unitsToken);
    final token = CancelToken();
    _unitsToken = token;

    try {
      final query = <String, dynamic>{};
      if (search != null && search.trim().isNotEmpty) {
        query['search'] = search.trim();
      }
      if (provinceId != null && provinceId.trim().isNotEmpty) {
        query['province_id'] = provinceId.trim();
      }
      if (regencyId != null && regencyId.trim().isNotEmpty) {
        query['regency_id'] = regencyId.trim();
      }
      if (districtId != null && districtId.trim().isNotEmpty) {
        query['district_id'] = districtId.trim();
      }
      if (lat != null) query['lat'] = lat;
      if (lng != null) query['lng'] = lng;

      final response = await dio.get(
        ApiConstants.incineratorUnits,
        queryParameters: query.isNotEmpty ? query : null,
        cancelToken: token,
      );

      final hasFilters =
          (search ?? '').trim().isNotEmpty ||
          (provinceId ?? '').trim().isNotEmpty ||
          (regencyId ?? '').trim().isNotEmpty ||
          (districtId ?? '').trim().isNotEmpty;
      if (!hasFilters) {
        await _masterCache?.saveCache(
          OfflineMasterCacheLocalDatasource.keyIncineratorUnits,
          response.data,
        );
      }

      return IncineratorUnitModel.listFromResponse(response.data);
    } catch (e, s) {
      final cached = await _masterCache?.getCache(
        OfflineMasterCacheLocalDatasource.keyIncineratorUnits,
      );
      if (cached != null) {
        return IncineratorUnitModel.listFromResponse(cached);
      }
      throw _mapError(
        'getUnits',
        e,
        s,
        'Gagal memuat daftar unit incinerator',
      );
    } finally {
      if (identical(_unitsToken, token)) _unitsToken = null;
    }
  }

  @override
  Future<IncineratorMyReportsResponseModel> getMyReports({
    int page = 1,
    int perPage = 10,
    String? status,
    String? condition,
    String? districtId,
    String? search,
  }) async {
    _cancel(_listToken);
    final token = CancelToken();
    _listToken = token;

    try {
      final query = <String, dynamic>{'page': page, 'per_page': perPage};
      if (status != null && status.trim().isNotEmpty) {
        query['status'] = status.trim();
      }
      if (condition != null && condition.trim().isNotEmpty) {
        query['condition'] = condition.trim();
      }
      if (districtId != null && districtId.trim().isNotEmpty) {
        query['district_id'] = districtId.trim();
      }
      if (search != null && search.trim().isNotEmpty) {
        query['search'] = search.trim();
      }

      final response = await dio.get(
        ApiConstants.incineratorReportsMe,
        queryParameters: query,
        cancelToken: token,
      );
      return IncineratorMyReportsResponseModel.fromJson(_asMap(response.data));
    } catch (e, s) {
      throw _mapError(
        'getMyReports',
        e,
        s,
        'Gagal memuat daftar laporan Jaga Incinerator',
      );
    } finally {
      if (identical(_listToken, token)) _listToken = null;
    }
  }

  @override
  Future<IncineratorReportModel> getReportDetail(int id) async {
    _cancel(_detailToken);
    final token = CancelToken();
    _detailToken = token;

    try {
      final response = await dio.get(
        ApiConstants.incineratorReportDetail(id),
        cancelToken: token,
      );
      final dataMap = _extractDataMap(
        response.data,
        fallbackMessage: 'Gagal memuat detail laporan incinerator',
      );
      return IncineratorReportModel.fromJson(dataMap);
    } catch (e, s) {
      throw _mapError(
        'getReportDetail',
        e,
        s,
        'Gagal memuat detail laporan incinerator',
      );
    } finally {
      if (identical(_detailToken, token)) _detailToken = null;
    }
  }

  @override
  Future<IncineratorReportModel> createReport(
    IncineratorReportSubmissionParams params, {
    bool skipMediaPreparation = false,
  }) async {
    _cancel(_createToken);
    final token = CancelToken();
    _createToken = token;

    try {
      final formData = await _buildFormData(
        params,
        skipMediaPreparation: skipMediaPreparation,
      );
      final key = params.idempotencyKey?.trim();
      final headers = (key != null && key.isNotEmpty)
          ? <String, dynamic>{'X-Idempotency-Key': key}
          : null;

      final response = await dio.post(
        ApiConstants.incineratorReports,
        data: formData,
        cancelToken: token,
        options: _multipartOptions.copyWith(headers: headers),
      );
      final dataMap = _extractDataMap(
        response.data,
        fallbackMessage: 'Gagal mengirim laporan Jaga Incinerator',
      );
      return IncineratorReportModel.fromJson(dataMap);
    } catch (e, s) {
      throw _mapError(
        'createReport',
        e,
        s,
        'Gagal mengirim laporan Jaga Incinerator',
      );
    } finally {
      if (identical(_createToken, token)) _createToken = null;
    }
  }

  @override
  Future<IncineratorReportModel> updateReport({
    required int id,
    required IncineratorReportSubmissionParams params,
    bool skipMediaPreparation = false,
  }) async {
    _cancel(_updateToken);
    final token = CancelToken();
    _updateToken = token;

    try {
      final formData = await _buildFormData(
        params,
        isUpdate: true,
        skipMediaPreparation: skipMediaPreparation,
      );

      final response = await dio.post(
        ApiConstants.incineratorReportDetail(id),
        data: formData,
        cancelToken: token,
        options: _multipartOptions,
      );
      final dataMap = _extractDataMap(
        response.data,
        fallbackMessage: 'Gagal memperbarui laporan Jaga Incinerator',
      );
      return IncineratorReportModel.fromJson(dataMap);
    } catch (e, s) {
      throw _mapError(
        'updateReport',
        e,
        s,
        'Gagal memperbarui laporan Jaga Incinerator',
      );
    } finally {
      if (identical(_updateToken, token)) _updateToken = null;
    }
  }

  @override
  Future<void> deleteReport(int id) async {
    _cancel(_deleteToken);
    final token = CancelToken();
    _deleteToken = token;

    try {
      await dio.delete(
        ApiConstants.incineratorReportDetail(id),
        cancelToken: token,
      );
    } catch (e, s) {
      throw _mapError(
        'deleteReport',
        e,
        s,
        'Gagal menghapus laporan Jaga Incinerator',
      );
    } finally {
      if (identical(_deleteToken, token)) _deleteToken = null;
    }
  }

  Future<FormData> _buildFormData(
    IncineratorReportSubmissionParams params, {
    bool isUpdate = false,
    required bool skipMediaPreparation,
  }) async {
    final formData = FormData();
    if (isUpdate) {
      formData.fields.add(const MapEntry('_method', 'PUT'));
    }

    if (params.unitId != null) {
      formData.fields.add(MapEntry('unit_id', params.unitId.toString()));
    } else {
      final customName = (params.customUnitName ?? params.unitName).trim();
      if (customName.isNotEmpty) {
        formData.fields.add(MapEntry('custom_unit_name', customName));
      }
      if ((params.provinceId ?? '').isNotEmpty) {
        formData.fields.add(MapEntry('province_id', params.provinceId!));
      }
      if ((params.regencyId ?? '').isNotEmpty) {
        formData.fields.add(MapEntry('regency_id', params.regencyId!));
      }
      if ((params.districtId ?? '').isNotEmpty) {
        formData.fields.add(MapEntry('district_id', params.districtId!));
      }
      if ((params.villageId ?? '').isNotEmpty) {
        formData.fields.add(MapEntry('village_id', params.villageId!));
      }
    }

    formData.fields.addAll([
      MapEntry('address', params.address.trim()),
      MapEntry('latitude', params.latitude.toString()),
      MapEntry('longitude', params.longitude.toString()),
      MapEntry('condition_status', params.conditionStatus.apiValue),
      if (params.urgencyLevel != null)
        MapEntry('urgency_level', params.urgencyLevel!.apiValue),
      MapEntry('title', params.title.trim()),
      MapEntry('description', params.description.trim()),
    ]);

    for (final tag in params.issueTags) {
      formData.fields.add(MapEntry('issue_tags[]', tag.apiValue));
    }

    if (isUpdate) {
      for (final existingUrl in params.existingAttachmentUrls) {
        if (existingUrl.trim().isNotEmpty) {
          formData.fields.add(
            MapEntry('existing_attachments[]', existingUrl.trim()),
          );
        }
      }
    }

    final localFiles = params.attachmentPaths
        .map((p) => p.trim())
        .where((p) => p.isNotEmpty && !_isRemoteUrl(p))
        .map(File.new)
        .toList();

    if (localFiles.isNotEmpty) {
      final preparedFiles = (skipMediaPreparation || skipImageCompression)
          ? localFiles
          : await ImageCompressHelper.prepareMediaFiles(
              localFiles,
              latitude: params.latitude,
              longitude: params.longitude,
              address: params.address,
              resolveDeviceLocationIfMissing: true,
            );
      for (final file in preparedFiles) {
        final fileName = file.path.split('/').last;
        formData.files.add(
          MapEntry(
            'attachments[]',
            await MultipartFile.fromFile(file.path, filename: fileName),
          ),
        );
      }
    }

    return formData;
  }

  @override
  void cancelPending() {
    _cancel(_unitsToken);
    _cancel(_listToken);
    _cancel(_detailToken);
    _cancel(_createToken);
    _cancel(_updateToken);
    _cancel(_deleteToken);
    _unitsToken = null;
    _listToken = null;
    _detailToken = null;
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

    AppLogger.e(
      '[JAGA_INCINERATOR_DS] Unexpected error in $action',
      error,
      stackTrace,
    );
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
