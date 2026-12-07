import 'dart:io';

import 'package:akar/core/constants/api_constants.dart';
import 'package:akar/core/network/base_remote_data_source.dart';
import 'package:akar/core/offline/offline_master_cache_local_datasource.dart';
import 'package:akar/core/utils/error_utils.dart';
import 'package:akar/core/utils/file_security_utils.dart';
import 'package:akar/core/utils/image_compress_helper.dart';
import 'package:akar/features/masyarakat/complaint/data/models/complaint_report_model.dart';
import 'package:akar/features/masyarakat/complaint/domain/entities/complaint_category_option.dart';
import 'package:akar/utils/app_logger.dart';
import 'package:dio/dio.dart';

abstract class ComplaintRemoteDatasource {
  Future<ComplaintReportModel> createComplaint({
    required String title,
    required String description,
    required String address,
    required double latitude,
    required double longitude,
    required List<File> attachments,
    String? category,
    int? categoryId,
    bool isInsidentil = false,
    String? idempotencyKey,
    bool skipMediaPreparation = false,
  });

  Future<ComplaintPaginatedModel> getMyComplaints({
    int page = 1,
    int perPage = 15,
    bool isInsidentil = false,
    String? status,
    String? category,
  });

  Future<List<ComplaintCategoryOption>> getIncidentCategories();

  Future<ComplaintPaginatedModel> getPublicComplaints({
    int page = 1,
    int perPage = 15,
    String? status,
    String? category,
    String? query,
  });

  Future<ComplaintReportDetailModel> getComplaintDetail(String id);

  Future<ComplaintReportModel> updateComplaint({
    required String id,
    required String title,
    required String description,
    required String address,
    required double latitude,
    required double longitude,
    List<File> attachments = const [],
    String? category,
    int? categoryId,
    bool isInsidentil = false,
    bool skipMediaPreparation = false,
  });

  Future<void> deleteComplaint({
    required String id,
    bool isInsidentil = false,
  });
}

class ComplaintRemoteDatasourceImpl extends BaseRemoteDataSource
    implements ComplaintRemoteDatasource {
  static const String _attachmentsField = 'attachments[]';

  static final Options _uploadOptions = Options(
    sendTimeout: const Duration(minutes: 10),
    receiveTimeout: const Duration(minutes: 3),
  );

  final Dio? _dioOverride;
  final OfflineMasterCacheLocalDatasource? _masterCache;

  ComplaintRemoteDatasourceImpl({
    Dio? dio,
    this._masterCache,
  }) : _dioOverride = dio;

  @override
  Dio get dio => _dioOverride ?? super.dio;

  @override
  Future<ComplaintReportModel> createComplaint({
    required String title,
    required String description,
    required String address,
    required double latitude,
    required double longitude,
    required List<File> attachments,
    String? category,
    int? categoryId,
    bool isInsidentil = false,
    String? idempotencyKey,
    bool skipMediaPreparation = false,
  }) async {
    try {
      final prepared = skipMediaPreparation
          ? attachments
          : await ImageCompressHelper.prepareMediaFiles(
              attachments,
              latitude: latitude,
              longitude: longitude,
              address: address,
              resolveDeviceLocationIfMissing: address.trim().isEmpty,
            );
      final trimmedKey = idempotencyKey?.trim();
      final requestOptions = (trimmedKey != null && trimmedKey.isNotEmpty)
          ? _uploadOptions.copyWith(
              headers: {
                ...?_uploadOptions.headers,
                'X-Idempotency-Key': trimmedKey,
              },
            )
          : _uploadOptions;

      final endpoint = isInsidentil
          ? ApiConstants.incidentReports
          : ApiConstants.reports;
      final response = await handleRequest<ComplaintReportModel>(
        () async => dio.post(
          endpoint,
          data: await _createFormData(
            title: title,
            description: description,
            address: address,
            latitude: latitude,
            longitude: longitude,
            attachments: prepared,
            category: category,
            categoryId: categoryId,
            isInsidentil: isInsidentil,
          ),
          options: requestOptions,
        ),
        fromJson: _parseReportModel,
      );

      if (!response.success) {
        throwResponseError(
          response,
          fallbackMessage: 'Gagal mengirim pengaduan',
        );
      }
      return response.data ?? const ComplaintReportModel();
    } catch (e, s) {
      AppLogger.e('[COMPLAINT_DS] Error in createComplaint: $e', e, s);
      rethrow;
    }
  }

  @override
  Future<ComplaintPaginatedModel> getMyComplaints({
    int page = 1,
    int perPage = 15,
    bool isInsidentil = false,
    String? status,
    String? category,
  }) => _getPaginated(
    isInsidentil ? ApiConstants.incidentReportsMe : ApiConstants.reportsMe,
    page: page,
    perPage: perPage,
    status: status,
    category: category,
  );

  static List<ComplaintCategoryOption> _parseCategories(dynamic body) {
    final rawList = body is Map && body['data'] is List
        ? body['data'] as List
        : (body is List ? body : const []);
    return rawList
        .whereType<Map>()
        .map((raw) {
          final map = Map<String, dynamic>.from(raw);
          final label = (map['label'] ?? map['name'] ?? '').toString().trim();
          final code = (map['code'] ?? '').toString().trim();
          final isActive = map['is_active'] != false;
          return (
            active: isActive,
            item: ComplaintCategoryOption(
              id: (map['id'] as num?)?.toInt() ?? 0,
              code: code.isNotEmpty ? code : label,
              label: label,
            ),
          );
        })
        .where((entry) => entry.active && entry.item.label.isNotEmpty)
        .map((entry) => entry.item)
        .toList();
  }

  @override
  Future<List<ComplaintCategoryOption>> getIncidentCategories() async {
    try {
      final response = await dio.get(
        ApiConstants.categories,
        queryParameters: const {'domain': 'report'},
      );
      await _masterCache?.saveCache(
        OfflineMasterCacheLocalDatasource.keyCategoriesReport,
        response.data,
      );
      return _parseCategories(response.data);
    } on DioException catch (e) {
      final cached = await _masterCache?.getCache(
        OfflineMasterCacheLocalDatasource.keyCategoriesReport,
      );
      if (cached != null) {
        return _parseCategories(cached);
      }
      AppLogger.e(
        '[COMPLAINT_DS] DioException in categories: ${e.message}',
        e,
        e.stackTrace,
      );
      throw Exception(ErrorUtils.parseErrorMessage(e));
    }
  }

  @override
  Future<ComplaintPaginatedModel> getPublicComplaints({
    int page = 1,
    int perPage = 15,
    String? status,
    String? category,
    String? query,
  }) => _getPaginated(
    ApiConstants.reports,
    page: page,
    perPage: perPage,
    status: status,
    category: category,
    query: query,
  );

  Future<ComplaintPaginatedModel> _getPaginated(
    String path, {
    required int page,
    required int perPage,
    String? status,
    String? category,
    String? query,
  }) async {
    try {
      final response = await dio.get(
        path,
        queryParameters: {
          'page': page,
          'per_page': perPage,
          'status': ?status,
          'category': ?category,
          'q': ?query,
        },
      );
      final body = response.data is Map
          ? Map<String, dynamic>.from(response.data as Map)
          : const <String, dynamic>{};
      return ComplaintPaginatedModel.fromJson(body);
    } on DioException catch (e) {
      AppLogger.e(
        '[COMPLAINT_DS] DioException in $path: ${e.message}',
        e,
        e.stackTrace,
      );
      throw Exception(ErrorUtils.parseErrorMessage(e));
    }
  }

  @override
  Future<ComplaintReportDetailModel> getComplaintDetail(String id) async {
    final response = await handleRequest<ComplaintReportDetailModel>(
      () => dio.get(ApiConstants.reportDetail(id)),
      fromJson: (json) => ComplaintReportDetailModel.fromJson(
        json is Map ? Map<String, dynamic>.from(json) : const {},
      ),
    );

    if (!response.success) {
      throw Exception(response.message ?? 'Gagal memuat detail pengaduan');
    }
    return response.data ?? const ComplaintReportDetailModel();
  }

  @override
  Future<ComplaintReportModel> updateComplaint({
    required String id,
    required String title,
    required String description,
    required String address,
    required double latitude,
    required double longitude,
    List<File> attachments = const [],
    String? category,
    int? categoryId,
    bool isInsidentil = false,
    bool skipMediaPreparation = false,
  }) async {
    try {
      final endpoint = isInsidentil
          ? ApiConstants.incidentReportDetail(id)
          : ApiConstants.reportDetail(id);
      final prepared = attachments.isEmpty || skipMediaPreparation
          ? attachments
          : await ImageCompressHelper.prepareMediaFiles(
              attachments,
              latitude: latitude,
              longitude: longitude,
              address: address,
              resolveDeviceLocationIfMissing: address.trim().isEmpty,
            );

      final response = await handleRequest<ComplaintReportModel>(
        () async {
          if (prepared.isEmpty) {
            return dio.patch(
              endpoint,
              data: _buildComplaintPayload(
                title: title,
                description: description,
                address: address,
                latitude: latitude,
                longitude: longitude,
                category: category,
                categoryId: categoryId,
                isInsidentil: isInsidentil,
              ),
            );
          }
          return dio.patch(
            endpoint,
            data: await _createFormData(
              title: title,
              description: description,
              address: address,
              latitude: latitude,
              longitude: longitude,
              attachments: prepared,
              category: category,
              categoryId: categoryId,
              isInsidentil: isInsidentil,
            ),
            options: _uploadOptions.copyWith(contentType: 'multipart/form-data'),
          );
        },
        fromJson: _parseReportModel,
      );

      if (!response.success) {
        throwResponseError(
          response,
          fallbackMessage: 'Gagal memperbarui pengaduan',
        );
      }
      return response.data ?? const ComplaintReportModel();
    } catch (e, s) {
      AppLogger.e('[COMPLAINT_DS] Error in updateComplaint: $e', e, s);
      rethrow;
    }
  }

  @override
  Future<void> deleteComplaint({
    required String id,
    bool isInsidentil = false,
  }) async {
    try {
      final endpoint = isInsidentil
          ? ApiConstants.incidentReportDetail(id)
          : ApiConstants.reportDetail(id);
      final response = await handleRequest<void>(() => dio.delete(endpoint));
      if (!response.success) {
        throwResponseError(
          response,
          fallbackMessage: 'Gagal menghapus pengaduan',
        );
      }
    } catch (e, s) {
      AppLogger.e('[COMPLAINT_DS] Error in deleteComplaint: $e', e, s);
      rethrow;
    }
  }

  ComplaintReportModel _parseReportModel(dynamic json) {
    return ComplaintReportModel.fromJson(
      json is Map ? Map<String, dynamic>.from(json) : const {},
    );
  }

  Map<String, dynamic> _buildComplaintPayload({
    required String title,
    required String description,
    required String address,
    required double latitude,
    required double longitude,
    String? category,
    int? categoryId,
    bool isInsidentil = false,
  }) {
    final data = <String, dynamic>{
      'title': title,
      'description': description,
      'address': address,
      'latitude': latitude,
      'longitude': longitude,
    };
    if (isInsidentil) {
      if (categoryId != null) {
        data['report_category_id'] = categoryId;
      } else if (category != null && int.tryParse(category) != null) {
        data['report_category_id'] = int.parse(category);
      }
    } else {
      if (category != null && category.trim().isNotEmpty) {
        data['category'] = category.trim();
      }
      if (categoryId != null) {
        data['category_id'] = categoryId;
      }
    }
    return data;
  }

  Future<FormData> _createFormData({
    required String title,
    required String description,
    required String address,
    required double latitude,
    required double longitude,
    required List<File> attachments,
    String? category,
    int? categoryId,
    bool isInsidentil = false,
  }) async {
    final files = <MultipartFile>[];
    for (final file in attachments) {
      files.add(await _multipartFile(file));
    }

    final data = _buildComplaintPayload(
      title: title,
      description: description,
      address: address,
      latitude: latitude,
      longitude: longitude,
      category: category,
      categoryId: categoryId,
      isInsidentil: isInsidentil,
    );
    data[_attachmentsField] = files;

    return FormData.fromMap(data);
  }

  Future<MultipartFile> _multipartFile(File file) {
    return MultipartFile.fromFile(
      file.path,
      filename: file.path.split('/').last,
      contentType: _mediaTypeOf(file.path),
    );
  }

  DioMediaType _mediaTypeOf(String path) {
    final extension = path.split('.').last.toLowerCase();
    if (FileSecurityUtils.isVideoPath(path)) {
      return DioMediaType(
        'video',
        extension == 'mov' ? 'quicktime' : extension,
      );
    }
    return DioMediaType('image', extension == 'jpg' ? 'jpeg' : extension);
  }
}
