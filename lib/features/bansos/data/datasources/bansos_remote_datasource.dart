import 'dart:io';

import 'package:akar/core/constants/api_constants.dart';
import 'package:akar/core/errors/exceptions.dart';
import 'package:akar/core/network/base_remote_data_source.dart';
import 'package:akar/core/utils/error_utils.dart';
import 'package:akar/core/utils/file_security_utils.dart';
import 'package:akar/core/utils/image_compress_helper.dart';
import 'package:akar/features/bansos/data/models/bansos_models.dart';
import 'package:dio/dio.dart';

abstract class BansosRemoteDatasource {
  Future<BansosPaginatedProgramsModel> getPrograms({
    int page = 1,
    int perPage = 15,
    String? search,
    String? reportStatus,
    String? programStatus,
    String sortBy = 'latest',
  });

  Future<BansosProgramModel> getProgramDetail(int programId);

  Future<List<BansosGiverOptionModel>> searchGivers({
    required bool isOfficer,
    int? programId,
    String? tier,
    String query = '',
  });

  Future<BansosReceiptModel> submitReceipt({
    required int programId,
    required List<String> attachmentPaths,
    required String receivedDate,
    required String capturedAt,
    required String giverTier,
    int? giverId,
    String? giverCode,
    required String giverName,
    String? notes,
    double? latitude,
    double? longitude,
    String? idempotencyKey,
    bool skipMediaPreparation = false,
  });

  Future<BansosReceiptModel> updateReceipt({
    required int receiptId,
    List<String> newAttachmentPaths = const [],
    List<int> removedAttachmentIds = const [],
    required String receivedDate,
    required String giverTier,
    int? giverId,
    String? giverCode,
    required String giverName,
    String? notes,
    double? latitude,
    double? longitude,
    bool skipMediaPreparation = false,
  });

  Future<void> deleteReceipt(int receiptId);

  void cancelPending();
}

class BansosRemoteDatasourceImpl extends BaseRemoteDataSource
    implements BansosRemoteDatasource {
  final Dio? _dioOverride;
  CancelToken? _programsCancelToken;
  CancelToken? _giversCancelToken;

  BansosRemoteDatasourceImpl({Dio? dio}) : _dioOverride = dio;

  @override
  Dio get dio => _dioOverride ?? super.dio;

  @override
  void cancelPending() {
    _programsCancelToken?.cancel('Cancelled by new request');
    _giversCancelToken?.cancel('Cancelled by new request');
  }

  @override
  Future<BansosPaginatedProgramsModel> getPrograms({
    int page = 1,
    int perPage = 15,
    String? search,
    String? reportStatus,
    String? programStatus,
    String sortBy = 'latest',
  }) async {
    _programsCancelToken?.cancel('Superseded');
    _programsCancelToken = CancelToken();

    final queryParams = <String, dynamic>{
      'page': page,
      'per_page': perPage,
      'sort_by': sortBy,
      if (search != null && search.trim().isNotEmpty) 'search': search.trim(),
      if (reportStatus != null && reportStatus.isNotEmpty)
        'report_status': reportStatus,
      if (programStatus != null && programStatus.isNotEmpty)
        'program_status': programStatus,
    };

    final response = await handleRequest<BansosPaginatedProgramsModel>(
      () => dio.get(
        ApiConstants.bansosPrograms,
        queryParameters: queryParams,
        cancelToken: _programsCancelToken,
      ),
      fromJson: BansosPaginatedProgramsModel.fromJson,
    );

    if (!response.success) {
      throwResponseError(
        response,
        fallbackMessage: 'Gagal memuat daftar program bansos',
      );
    }
    if (response.data == null) {
      throw ServerException(
        response.message ?? 'Gagal memuat daftar program bansos',
        statusCode: response.statusCode ?? 500,
      );
    }
    return response.data!;
  }

  @override
  Future<BansosProgramModel> getProgramDetail(int programId) async {
    final response = await handleRequest<BansosProgramModel>(
      () => dio.get(ApiConstants.bansosProgramDetail(programId)),
      fromJson: (json) =>
          BansosProgramModel.fromJson(Map<String, dynamic>.from(json as Map)),
    );

    if (!response.success) {
      throwResponseError(
        response,
        fallbackMessage: 'Gagal memuat detail program bansos',
      );
    }
    if (response.data == null) {
      throw ServerException(
        response.message ?? 'Gagal memuat detail program bansos',
        statusCode: response.statusCode ?? 500,
      );
    }
    return response.data!;
  }

  @override
  Future<List<BansosGiverOptionModel>> searchGivers({
    required bool isOfficer,
    int? programId,
    String? tier,
    String query = '',
  }) async {
    _giversCancelToken?.cancel('Superseded');
    _giversCancelToken = CancelToken();

    final queryParams = <String, dynamic>{
      if (query.trim().isNotEmpty) 'q': query.trim(),
      if (!isOfficer && programId != null) 'program_id': programId,
      if (isOfficer && tier != null && tier.isNotEmpty) 'tier': tier,
    };

    final response = await handleRequest<List<BansosGiverOptionModel>>(
      () => dio.get(
        ApiConstants.bansosGivers,
        queryParameters: queryParams,
        cancelToken: _giversCancelToken,
      ),
      fromJson: (json) {
        if (json is List) {
          return json
              .whereType<Map>()
              .map(
                (e) => BansosGiverOptionModel.fromJson(
                  Map<String, dynamic>.from(e),
                ),
              )
              .toList();
        }
        return const [];
      },
    );

    if (!response.success) {
      throwResponseError(
        response,
        fallbackMessage: 'Gagal mencari pemberi bansos',
      );
    }
    return response.data ?? const [];
  }

  Future<List<MultipartFile>> _buildMultipartFiles(
    List<String> paths, {
    required bool skipMediaPreparation,
    double? latitude,
    double? longitude,
  }) async {
    if (paths.isEmpty) return const [];
    final rawFiles = paths.map(File.new).where((f) => f.existsSync()).toList();
    if (rawFiles.isEmpty) return const [];

    final preparedFiles = skipMediaPreparation
        ? rawFiles
        : await ImageCompressHelper.prepareMediaFiles(
            rawFiles,
            latitude: latitude,
            longitude: longitude,
            resolveDeviceLocationIfMissing: false,
          );

    final result = <MultipartFile>[];
    for (final file in preparedFiles) {
      final isVideo = FileSecurityUtils.isVideoPath(file.path);
      final name = file.path.split(Platform.pathSeparator).last;
      result.add(
        await MultipartFile.fromFile(
          file.path,
          filename: name,
          contentType: DioMediaType.parse(
            isVideo ? 'video/mp4' : 'image/webp',
          ),
        ),
      );
    }
    return result;
  }

  Future<BansosReceiptModel> _postMultipartWithFieldErrors({
    required String url,
    required FormData formData,
    Map<String, dynamic>? headers,
    required String fallbackError,
  }) async {
    try {
      final response = await dio.post(
        url,
        data: formData,
        options: Options(
          headers: (headers == null || headers.isEmpty) ? null : headers,
        ),
      );
      final raw = response.data;
      final map = raw is Map
          ? Map<String, dynamic>.from(raw)
          : <String, dynamic>{};
      if (map['success'] == false) {
        throw ServerException(
          ErrorUtils.parseErrorMessage(map),
          statusCode: response.statusCode ?? 400,
        );
      }
      final payload = map['data'] ?? map;
      return BansosReceiptModel.fromJson(
        Map<String, dynamic>.from(payload as Map),
      );
    } on DioException catch (e) {
      final status = e.response?.statusCode;
      if (ErrorUtils.isNetworkException(e)) {
        throw NetworkException(
          ErrorUtils.parseErrorMessage(e),
          statusCode: status,
        );
      }
      final body = e.response?.data;
      final msg = ErrorUtils.parseErrorMessage(e);
      if (status == 422 && body is Map && body['errors'] is Map) {
        final rawErrors = Map<String, dynamic>.from(body['errors'] as Map);
        final parsedErrors = <String, List<String>>{};
        for (final entry in rawErrors.entries) {
          if (entry.value is List) {
            parsedErrors[entry.key] = (entry.value as List)
                .map((v) => v.toString())
                .toList();
          } else if (entry.value != null) {
            parsedErrors[entry.key] = [entry.value.toString()];
          }
        }
        throw ValidationException(
          msg.isNotEmpty ? msg : fallbackError,
          errors: parsedErrors,
        );
      }
      if (status == 401 || status == 403) {
        throw UnauthorizedException(msg, statusCode: status);
      }
      if (status == 404) {
        throw NotFoundException(msg);
      }
      if (status == 400 || status == 422) {
        throw ValidationException(msg, statusCode: status ?? 422);
      }
      throw ServerException(
        msg.isNotEmpty ? msg : fallbackError,
        statusCode: status ?? 500,
      );
    }
  }

  @override
  Future<BansosReceiptModel> submitReceipt({
    required int programId,
    required List<String> attachmentPaths,
    required String receivedDate,
    required String capturedAt,
    required String giverTier,
    int? giverId,
    String? giverCode,
    required String giverName,
    String? notes,
    double? latitude,
    double? longitude,
    String? idempotencyKey,
    bool skipMediaPreparation = false,
  }) async {
    final files = await _buildMultipartFiles(
      attachmentPaths,
      skipMediaPreparation: skipMediaPreparation,
      latitude: latitude,
      longitude: longitude,
    );

    final formMap = <String, dynamic>{
      'files[]': files,
      'received_date': receivedDate,
      'captured_at': capturedAt,
      'giver_tier': giverTier,
      'giver_name': giverName.trim(),
      if (giverId != null) 'giver_id': giverId,
      if (giverCode != null && giverCode.trim().isNotEmpty)
        'giver_code': giverCode.trim(),
      if (notes != null && notes.trim().isNotEmpty) 'notes': notes.trim(),
      if (latitude != null) 'latitude': latitude,
      if (longitude != null) 'longitude': longitude,
    };

    return _postMultipartWithFieldErrors(
      url: ApiConstants.bansosProgramReceipts(programId),
      formData: FormData.fromMap(formMap),
      headers: {
        if (idempotencyKey != null && idempotencyKey.isNotEmpty)
          'X-Idempotency-Key': idempotencyKey,
      },
      fallbackError: 'Gagal mengirim laporan bansos',
    );
  }

  @override
  Future<BansosReceiptModel> updateReceipt({
    required int receiptId,
    List<String> newAttachmentPaths = const [],
    List<int> removedAttachmentIds = const [],
    required String receivedDate,
    required String giverTier,
    int? giverId,
    String? giverCode,
    required String giverName,
    String? notes,
    double? latitude,
    double? longitude,
    bool skipMediaPreparation = false,
  }) async {
    final files = await _buildMultipartFiles(
      newAttachmentPaths,
      skipMediaPreparation: skipMediaPreparation,
      latitude: latitude,
      longitude: longitude,
    );

    final formMap = <String, dynamic>{
      '_method': 'PUT',
      if (files.isNotEmpty) 'files[]': files,
      if (removedAttachmentIds.isNotEmpty)
        'removed_attachment_ids[]': removedAttachmentIds,
      'received_date': receivedDate,
      'giver_tier': giverTier,
      'giver_name': giverName.trim(),
      if (giverId != null) 'giver_id': giverId,
      if (giverCode != null && giverCode.trim().isNotEmpty)
        'giver_code': giverCode.trim(),
      if (notes != null) 'notes': notes.trim(),
      if (latitude != null) 'latitude': latitude,
      if (longitude != null) 'longitude': longitude,
    };

    return _postMultipartWithFieldErrors(
      url: ApiConstants.bansosReceiptDetail(receiptId),
      formData: FormData.fromMap(formMap),
      fallbackError: 'Gagal memperbarui laporan bansos',
    );
  }

  @override
  Future<void> deleteReceipt(int receiptId) async {
    final response = await handleRequest<void>(
      () => dio.delete(ApiConstants.bansosReceiptDetail(receiptId)),
    );

    if (!response.success) {
      throwResponseError(
        response,
        fallbackMessage: 'Gagal menghapus laporan bansos',
      );
    }
  }
}
