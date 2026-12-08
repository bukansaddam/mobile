import 'dart:io';

import 'package:akar/core/constants/api_constants.dart';
import 'package:akar/core/errors/exceptions.dart';
import 'package:akar/core/network/base_remote_data_source.dart';
import 'package:akar/core/offline/offline_master_cache_local_datasource.dart';
import 'package:akar/core/utils/error_utils.dart';
import 'package:akar/core/utils/image_compress_helper.dart';
import 'package:akar/features/linmas/jaga_budidaya_ikan/data/models/budidaya_ikan_report_model.dart';
import 'package:akar/features/linmas/jaga_budidaya_ikan/data/models/budidaya_ikan_site_model.dart';
import 'package:akar/features/linmas/jaga_budidaya_ikan/domain/entities/budidaya_ikan_report_entity.dart';
import 'package:akar/utils/app_logger.dart';
import 'package:dio/dio.dart';

abstract class JagaBudidayaIkanRemoteDataSource {
  Future<List<BudidayaIkanSiteModel>> getSites({
    String? search,
    String? provinceId,
    String? regencyId,
    String? districtId,
    double? lat,
    double? lng,
  });

  Future<BudidayaIkanMyReportsResponseModel> getMyReports({
    int page = 1,
    int perPage = 10,
    String? status,
    String? condition,
    String? fishType,
    String? districtId,
    String? search,
  });

  Future<BudidayaIkanReportModel> getReportDetail(int id);

  Future<BudidayaIkanReportModel> createReport(
    BudidayaIkanReportSubmissionParams params, {
    bool skipMediaPreparation = false,
  });

  Future<BudidayaIkanReportModel> updateReport({
    required int id,
    required BudidayaIkanReportSubmissionParams params,
    bool skipMediaPreparation = false,
  });

  Future<void> deleteReport(int id);

  void cancelPending();
}

class JagaBudidayaIkanRemoteDataSourceImpl extends BaseRemoteDataSource
    implements JagaBudidayaIkanRemoteDataSource {
  static final Options _multipartOptions = Options(
    contentType: Headers.multipartFormDataContentType,
    sendTimeout: const Duration(minutes: 2),
    receiveTimeout: const Duration(minutes: 1),
  );

  final Dio? _dioOverride;
  final OfflineMasterCacheLocalDatasource? _masterCache;
  final bool skipImageCompression;

  CancelToken? _sitesToken;
  CancelToken? _listToken;
  CancelToken? _detailToken;
  CancelToken? _createToken;
  CancelToken? _updateToken;
  CancelToken? _deleteToken;

  JagaBudidayaIkanRemoteDataSourceImpl({
    Dio? dioClient,
    OfflineMasterCacheLocalDatasource? masterCache,
    this.skipImageCompression = false,
  }) : _dioOverride = dioClient,
       _masterCache = masterCache;

  @override
  Dio get dio => _dioOverride ?? super.dio;

  @override
  Future<List<BudidayaIkanSiteModel>> getSites({
    String? search,
    String? provinceId,
    String? regencyId,
    String? districtId,
    double? lat,
    double? lng,
  }) async {
    _cancel(_sitesToken);
    final token = CancelToken();
    _sitesToken = token;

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
        ApiConstants.budidayaIkanSites,
        queryParameters: query.isNotEmpty ? query : null,
        cancelToken: token,
      );

      final hasFilters =
          (search ?? '').trim().isNotEmpty ||
          (provinceId ?? '').trim().isNotEmpty ||
          (regencyId ?? '').trim().isNotEmpty ||
          (districtId ?? '').trim().isNotEmpty;

      final list = _extractList(response.data);
      final parsed = list.map(BudidayaIkanSiteModel.fromJson).toList();
      if (!hasFilters && _masterCache != null) {
        await _masterCache.saveCache(
          OfflineMasterCacheLocalDatasource.keyBudidayaIkanSites,
          parsed.map((e) => e.toJson()).toList(),
        );
      }
      return parsed;
    } on DioException catch (e) {
      if (_masterCache != null &&
          e.type != DioExceptionType.cancel &&
          e.response == null) {
        final cached = await _masterCache.getCache(
          OfflineMasterCacheLocalDatasource.keyBudidayaIkanSites,
        );
        if (cached is List) {
          return cached
              .whereType<Map>()
              .map(
                (item) => BudidayaIkanSiteModel.fromJson(
                  Map<String, dynamic>.from(item),
                ),
              )
              .toList();
        }
      }
      throw _mapError(
        'getSites',
        e,
        e.stackTrace,
        'Gagal mengambil daftar lokasi budidaya ikan.',
      );
    } catch (e, s) {
      throw _mapError(
        'getSites',
        e,
        s,
        'Gagal mengambil daftar lokasi budidaya ikan.',
      );
    }
  }

  @override
  Future<BudidayaIkanMyReportsResponseModel> getMyReports({
    int page = 1,
    int perPage = 10,
    String? status,
    String? condition,
    String? fishType,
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
      if (fishType != null && fishType.trim().isNotEmpty) {
        query['fish_type'] = fishType.trim();
      }
      if (districtId != null && districtId.trim().isNotEmpty) {
        query['district_id'] = districtId.trim();
      }
      if (search != null && search.trim().isNotEmpty) {
        query['search'] = search.trim();
      }

      final response = await dio.get(
        ApiConstants.budidayaIkanReportsMe,
        queryParameters: query,
        cancelToken: token,
      );
      return BudidayaIkanMyReportsResponseModel.fromEnvelope(response.data);
    } catch (e, s) {
      throw _mapError(
        'getMyReports',
        e,
        s,
        'Gagal memuat daftar laporan Jaga Budidaya Ikan.',
      );
    }
  }

  @override
  Future<BudidayaIkanReportModel> getReportDetail(int id) async {
    _cancel(_detailToken);
    final token = CancelToken();
    _detailToken = token;

    try {
      final response = await dio.get(
        ApiConstants.budidayaIkanReportDetail(id),
        cancelToken: token,
      );
      return _extractReportModel(response.data);
    } catch (e, s) {
      throw _mapError(
        'getReportDetail',
        e,
        s,
        'Gagal memuat detail laporan Jaga Budidaya Ikan.',
      );
    }
  }

  @override
  Future<BudidayaIkanReportModel> createReport(
    BudidayaIkanReportSubmissionParams params, {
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
      final headers = <String, dynamic>{};
      if (params.idempotencyKey != null &&
          params.idempotencyKey!.trim().isNotEmpty) {
        headers['X-Idempotency-Key'] = params.idempotencyKey!.trim();
      }
      final response = await dio.post(
        ApiConstants.budidayaIkanReports,
        data: formData,
        options: _multipartOptions.copyWith(
          headers: headers.isNotEmpty ? headers : null,
        ),
        cancelToken: token,
      );
      return _extractReportModel(response.data);
    } catch (e, s) {
      throw _mapError(
        'createReport',
        e,
        s,
        'Gagal mengirim laporan Jaga Budidaya Ikan.',
      );
    }
  }

  @override
  Future<BudidayaIkanReportModel> updateReport({
    required int id,
    required BudidayaIkanReportSubmissionParams params,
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
        ApiConstants.budidayaIkanReportDetail(id),
        data: formData,
        options: _multipartOptions,
        cancelToken: token,
      );
      return _extractReportModel(response.data);
    } catch (e, s) {
      throw _mapError(
        'updateReport',
        e,
        s,
        'Gagal memperbarui laporan Jaga Budidaya Ikan.',
      );
    }
  }

  @override
  Future<void> deleteReport(int id) async {
    _cancel(_deleteToken);
    final token = CancelToken();
    _deleteToken = token;

    try {
      await dio.delete(
        ApiConstants.budidayaIkanReportDetail(id),
        cancelToken: token,
      );
    } catch (e, s) {
      throw _mapError(
        'deleteReport',
        e,
        s,
        'Gagal menghapus laporan Jaga Budidaya Ikan.',
      );
    }
  }

  @override
  void cancelPending() {
    _cancel(_sitesToken);
    _cancel(_listToken);
    _cancel(_detailToken);
    _cancel(_createToken);
    _cancel(_updateToken);
    _cancel(_deleteToken);
  }

  Future<FormData> _buildFormData(
    BudidayaIkanReportSubmissionParams params, {
    bool isUpdate = false,
    bool skipMediaPreparation = false,
  }) async {
    final fields = <String, dynamic>{
      if (isUpdate) '_method': 'PUT',
      if (!params.isUnregisteredSite && params.siteId != null)
        'site_id': params.siteId.toString(),
      if (params.isUnregisteredSite) ...{
        'custom_site_name': (params.customSiteName ?? params.siteName).trim(),
        if (params.provinceId != null) 'province_id': params.provinceId!,
        if (params.regencyId != null) 'regency_id': params.regencyId!,
        if (params.districtId != null) 'district_id': params.districtId!,
        if (params.villageId != null) 'village_id': params.villageId!,
      },
      'address': params.address.trim(),
      'latitude': params.latitude.toString(),
      'longitude': params.longitude.toString(),
      'fish_type': params.fishType.apiValue,
      'cultivation_stage': params.cultivationStage.apiValue,
      'condition_status': params.conditionStatus.apiValue,
      if (params.conditionStatus != BudidayaIkanConditionStatus.normal &&
          params.urgencyLevel != null)
        'urgency_level': params.urgencyLevel!.apiValue,
      'title': params.title.trim(),
      'description': params.description.trim(),
    };

    final formData = FormData.fromMap(fields);

    if (params.conditionStatus != BudidayaIkanConditionStatus.normal) {
      for (final tag in params.issueTags) {
        formData.fields.add(MapEntry('issue_tags[]', tag.apiValue));
      }
    }

    if (isUpdate) {
      for (final existingUrl in params.existingAttachmentUrls) {
        formData.fields.add(MapEntry('existing_attachments[]', existingUrl));
      }
    }

    final localFiles = params.attachmentPaths
        .map((p) => p.trim())
        .where(
          (p) =>
              p.isNotEmpty &&
              !p.startsWith('http://') &&
              !p.startsWith('https://'),
        )
        .map(File.new)
        .where((f) => f.existsSync())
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

  List<Map<String, dynamic>> _extractList(dynamic root) {
    if (root is List) {
      return root
          .whereType<Map>()
          .map((e) => Map<String, dynamic>.from(e))
          .toList();
    }
    if (root is Map) {
      final map = Map<String, dynamic>.from(root);
      final data = map['data'];
      if (data is List) {
        return data
            .whereType<Map>()
            .map((e) => Map<String, dynamic>.from(e))
            .toList();
      }
      if (data is Map && data['items'] is List) {
        return (data['items'] as List)
            .whereType<Map>()
            .map((e) => Map<String, dynamic>.from(e))
            .toList();
      }
    }
    return const [];
  }

  BudidayaIkanReportModel _extractReportModel(dynamic root) {
    final map = root is Map
        ? Map<String, dynamic>.from(root)
        : <String, dynamic>{};
    final data = map['data'] is Map
        ? Map<String, dynamic>.from(map['data'] as Map)
        : map;
    return BudidayaIkanReportModel.fromJson(data);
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
      '[JAGA_BUDIDAYA_IKAN_DS] Unexpected error in $action',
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

  void _cancel(CancelToken? token) {
    if (token != null && !token.isCancelled) {
      token.cancel('superseded');
    }
  }
}
