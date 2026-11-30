import 'dart:io';

import 'package:dio/dio.dart';
import 'package:akar/core/constants/api_constants.dart';
import 'package:akar/core/network/base_remote_data_source.dart';
import 'package:akar/core/utils/error_utils.dart';
import 'package:akar/core/utils/file_security_utils.dart';
import 'package:akar/core/utils/image_compress_helper.dart';
import 'package:akar/features/linmas/activation/data/models/activation_run_model.dart';
import 'package:akar/features/linmas/activation/data/models/activation_submission_model.dart';
import 'package:akar/utils/app_logger.dart';

abstract class ActivationRemoteDatasource {
  Future<ActivationRunResponseModel> getActivationRuns({
    int? page,
    int? perPage,
    String? status,
  });

  Future<List<ActivationSubmissionDataModel>> getActivationSubmissions({
    required String participantId,
  });

  Future<ActivationSubmissionResponseModel> submitActivationReport({
    required String participantId,
    required List<File> attachments,
    String? notes,
    String? receiverNik,
    String? receiverName,
    String? idempotencyKey,
    bool skipMediaPreparation = false,
  });

  Future<ActivationSubmissionResponseModel> updateActivationReport({
    required int participantId,
    required int submissionId,
    List<File> attachments = const [],
    String? notes,
    String? receiverNik,
    String? receiverName,
    bool skipMediaPreparation = false,
  });

  Future<void> deleteActivationReport({
    required int participantId,
    required int submissionId,
  });
}

class ActivationRemoteDatasourceImpl extends BaseRemoteDataSource
    implements ActivationRemoteDatasource {
  final Dio? _dioOverride;

  ActivationRemoteDatasourceImpl({Dio? dio}) : _dioOverride = dio;

  @override
  Dio get dio => _dioOverride ?? super.dio;
  @override
  Future<ActivationRunResponseModel> getActivationRuns({
    int? page,
    int? perPage,
    String? status,
  }) async {
    final queryParams = <String, dynamic>{};
    if (page != null) queryParams['page'] = page;
    if (perPage != null) queryParams['per_page'] = perPage;
    if (status != null && status.isNotEmpty) queryParams['status'] = status;

    try {
      final response = await handleRequest<ActivationRunResponseModel>(
        () =>
            dio.get(ApiConstants.activationRuns, queryParameters: queryParams),
        fromJson: (json) {
          if (json is Map<String, dynamic>) {
            return ActivationRunResponseModel.fromJson(json);
          }
          if (json is List) {
            return ActivationRunResponseModel(
              success: true,
              data: json
                  .map(
                    (e) => ActivationRunModel.fromJson(
                      Map<String, dynamic>.from(e as Map),
                    ),
                  )
                  .toList(),
            );
          }
          return const ActivationRunResponseModel();
        },
      );

      if (response.success && response.data != null) {
        return response.data!;
      } else {
        throw Exception(response.message ?? 'Gagal mengambil data penugasan');
      }
    } on DioException catch (e) {
      AppLogger.e(
        '[ACTIVATION_DS] DioException in getActivationRuns: ${e.message}',
        e,
        e.stackTrace,
      );
      throw Exception(ErrorUtils.parseErrorMessage(e));
    } catch (e, s) {
      AppLogger.e('[ACTIVATION_DS] Error in getActivationRuns: $e', e, s);
      rethrow;
    }
  }

  static const String _attachmentsField = 'files[]';

  Map<String, dynamic> _buildPayloadMap({
    String? notes,
    String? receiverNik,
    String? receiverName,
    bool includeEmptyNotes = false,
  }) {
    final map = <String, dynamic>{};

    if (notes != null) {
      final trimmedNotes = notes.trim();
      if (trimmedNotes.isNotEmpty || includeEmptyNotes) {
        map['notes'] = trimmedNotes;
      }
    }
    if (receiverNik != null && receiverNik.trim().isNotEmpty) {
      map['receiver_nik'] = receiverNik.trim();
    }
    if (receiverName != null && receiverName.trim().isNotEmpty) {
      map['receiver_name'] = receiverName.trim();
    }

    return map;
  }

  Future<FormData> _createFormData({
    required List<File> attachments,
    String? notes,
    String? receiverNik,
    String? receiverName,
    bool includeEmptyNotes = false,
  }) async {
    final map = _buildPayloadMap(
      notes: notes,
      receiverNik: receiverNik,
      receiverName: receiverName,
      includeEmptyNotes: includeEmptyNotes,
    );
    map[_attachmentsField] = [
      for (final file in attachments)
        await MultipartFile.fromFile(
          file.path,
          filename: file.path.split('/').last,
          contentType: _mediaTypeOf(file.path),
        ),
    ];

    return FormData.fromMap(map);
  }

  ActivationSubmissionResponseModel _parseSubmissionResponse(dynamic json) {
    if (json is Map<String, dynamic>) {
      return ActivationSubmissionResponseModel(
        success: true,
        data: ActivationSubmissionDataModel.fromJson(
          _normalizeSubmission(json),
        ),
      );
    }
    if (json is Map) {
      return ActivationSubmissionResponseModel(
        success: true,
        data: ActivationSubmissionDataModel.fromJson(
          _normalizeSubmission(Map<String, dynamic>.from(json)),
        ),
      );
    }
    return const ActivationSubmissionResponseModel();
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

  // Unggah lampiran jauh lebih lama dari timeout default 30 detik.
  static final Options _uploadOptions = Options(
    sendTimeout: const Duration(minutes: 10),
    receiveTimeout: const Duration(minutes: 3),
  );

  @override
  Future<List<ActivationSubmissionDataModel>> getActivationSubmissions({
    required String participantId,
  }) async {
    try {
      final response = await handleRequest<List<ActivationSubmissionDataModel>>(
        () => dio.get(ApiConstants.participantSubmissions(participantId)),
        fromJson: _parseSubmissionList,
      );

      if (response.success) {
        return response.data ?? const [];
      }
      throw Exception(response.message ?? 'Gagal mengambil daftar laporan');
    } on DioException catch (e) {
      AppLogger.e(
        '[ACTIVATION_DS] DioException in getActivationSubmissions: ${e.message}',
        e,
        e.stackTrace,
      );
      throw Exception(ErrorUtils.parseErrorMessage(e));
    } catch (e, s) {
      AppLogger.e(
        '[ACTIVATION_DS] Error in getActivationSubmissions: $e',
        e,
        s,
      );
      rethrow;
    }
  }

  List<ActivationSubmissionDataModel> _parseSubmissionList(dynamic json) {
    dynamic payload = json;
    if (json is Map) {
      payload = json['data'] ?? json['items'] ?? json;
    }

    if (payload is List) {
      return payload
          .whereType<Map>()
          .map(
            (item) => ActivationSubmissionDataModel.fromJson(
              _normalizeSubmission(Map<String, dynamic>.from(item)),
            ),
          )
          .toList();
    }
    if (payload is Map) {
      return [
        ActivationSubmissionDataModel.fromJson(
          _normalizeSubmission(Map<String, dynamic>.from(payload)),
        ),
      ];
    }
    return const [];
  }

  // Server mengirim file_url relatif (mis. /api/activations/...); jadikan absolut.
  Map<String, dynamic> _normalizeSubmission(Map<String, dynamic> json) {
    final attachments = json['attachments'];
    if (attachments is! List) return json;

    final baseUri = Uri.tryParse(ApiConstants.baseUrl);
    final normalized = attachments.map<Map<String, dynamic>>((item) {
      final map = Map<String, dynamic>.from(item as Map);
      final fileUrl = map['file_url'];
      if (fileUrl is String && fileUrl.startsWith('/') && baseUri != null) {
        map['file_url'] = baseUri.resolve(fileUrl).toString();
      }
      return map;
    }).toList();

    return {...json, 'attachments': normalized};
  }

  @override
  Future<ActivationSubmissionResponseModel> submitActivationReport({
    required String participantId,
    required List<File> attachments,
    String? notes,
    String? receiverNik,
    String? receiverName,
    String? idempotencyKey,
    bool skipMediaPreparation = false,
  }) async {
    try {
      final prepared = skipMediaPreparation
          ? attachments
          : await ImageCompressHelper.prepareMediaFiles(
              attachments,
              resolveDeviceLocationIfMissing: true,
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

      final response = await handleRequest<ActivationSubmissionResponseModel>(
        () async => dio.post(
          ApiConstants.participantSubmissions(participantId),
          data: await _createFormData(
            attachments: prepared,
            notes: notes,
            receiverNik: receiverNik,
            receiverName: receiverName,
          ),
          options: requestOptions,
        ),
        fromJson: _parseSubmissionResponse,
      );

      if (response.success && response.data != null) {
        return response.data!;
      } else {
        throwResponseError(
          response,
          fallbackMessage: 'Gagal mengunggah laporan penugasan',
        );
      }
    } catch (e, s) {
      AppLogger.e('[ACTIVATION_DS] Error in submitActivationReport: $e', e, s);
      rethrow;
    }
  }

  @override
  Future<ActivationSubmissionResponseModel> updateActivationReport({
    required int participantId,
    required int submissionId,
    List<File> attachments = const [],
    String? notes,
    String? receiverNik,
    String? receiverName,
    bool skipMediaPreparation = false,
  }) async {
    try {
      final endpoint = ApiConstants.participantSubmissionDetail(
        participantId,
        submissionId,
      );
      final prepared = attachments.isEmpty || skipMediaPreparation
          ? attachments
          : await ImageCompressHelper.prepareMediaFiles(
              attachments,
              resolveDeviceLocationIfMissing: true,
            );

      final response = await handleRequest<ActivationSubmissionResponseModel>(
        () async {
          if (prepared.isEmpty) {
            return dio.patch(
              endpoint,
              data: _buildPayloadMap(
                notes: notes,
                receiverNik: receiverNik,
                receiverName: receiverName,
                includeEmptyNotes: true,
              ),
            );
          }
          return dio.patch(
            endpoint,
            data: await _createFormData(
              attachments: prepared,
              notes: notes,
              receiverNik: receiverNik,
              receiverName: receiverName,
              includeEmptyNotes: true,
            ),
            options: _uploadOptions.copyWith(contentType: 'multipart/form-data'),
          );
        },
        fromJson: _parseSubmissionResponse,
      );

      if (response.success && response.data != null) {
        return response.data!;
      }
      throwResponseError(
        response,
        fallbackMessage: 'Gagal memperbarui laporan penugasan',
      );
    } catch (e, s) {
      AppLogger.e('[ACTIVATION_DS] Error in updateActivationReport: $e', e, s);
      rethrow;
    }
  }

  @override
  Future<void> deleteActivationReport({
    required int participantId,
    required int submissionId,
  }) async {
    try {
      final response = await handleRequest<void>(
        () => dio.delete(
          ApiConstants.participantSubmissionDetail(participantId, submissionId),
        ),
      );

      if (response.success) return;
      throwResponseError(
        response,
        fallbackMessage: 'Gagal menghapus laporan penugasan',
      );
    } catch (e, s) {
      AppLogger.e('[ACTIVATION_DS] Error in deleteActivationReport: $e', e, s);
      rethrow;
    }
  }
}
