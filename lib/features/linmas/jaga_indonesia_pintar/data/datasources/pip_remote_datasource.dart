import 'dart:io';

import 'package:akar/core/constants/api_constants.dart';
import 'package:akar/core/errors/exceptions.dart';
import 'package:akar/core/network/base_remote_data_source.dart';
import 'package:akar/core/utils/error_utils.dart';
import 'package:akar/core/utils/file_security_utils.dart';
import 'package:akar/core/utils/image_compress_helper.dart';
import 'package:akar/features/linmas/jaga_indonesia_pintar/data/models/pip_assistance_model.dart';
import 'package:akar/features/linmas/jaga_indonesia_pintar/data/models/pip_complaint_model.dart';
import 'package:akar/features/linmas/jaga_indonesia_pintar/domain/entities/pip_assistance_entity.dart';
import 'package:akar/features/linmas/jaga_indonesia_pintar/domain/entities/pip_complaint_entity.dart';
import 'package:akar/utils/app_logger.dart';
import 'package:dio/dio.dart';

abstract class PipRemoteDatasource {
  Future<PipAssistanceModel> getAssistanceRecord();

  Future<PipAssistanceModel> submitStudentProfile(
    PipStudentProfile profile, {
    required bool isEdit,
    bool declarationAccepted = true,
  });

  Future<PipComplaintPageModel> getComplaints({
    PipComplaintStatus? status,
    PipComplaintCategory? category,
    String? search,
    int page = 1,
    int perPage = 20,
  });

  Future<PipComplaintTicketModel> getComplaintDetail(String id);

  Future<PipComplaintTicketModel> createComplaint({
    required PipComplaintCategory category,
    required String title,
    required String description,
    required String phoneNumber,
    String? attachmentPath,
    String? studentSummary,
  });

  void cancelPending();
}

class PipRemoteDatasourceImpl extends BaseRemoteDataSource
    implements PipRemoteDatasource {
  static const int _maxUploadBytes = 5 * 1024 * 1024;
  static final Options _multipartOptions = Options(
    contentType: Headers.multipartFormDataContentType,
    sendTimeout: const Duration(minutes: 2),
    receiveTimeout: const Duration(minutes: 1),
  );

  final Dio? _dioOverride;
  final bool skipImageCompression;
  CancelToken? _getRecordToken;
  CancelToken? _submitStudentToken;
  CancelToken? _getComplaintsToken;
  CancelToken? _getDetailToken;
  CancelToken? _createComplaintToken;

  PipRemoteDatasourceImpl({
    Dio? dioClient,
    this.skipImageCompression = false,
  }) : _dioOverride = dioClient;

  @override
  Dio get dio => _dioOverride ?? super.dio;

  @override
  Future<PipAssistanceModel> getAssistanceRecord() async {
    _cancel(_getRecordToken);
    final token = CancelToken();
    _getRecordToken = token;
    try {
      final response = await dio.get(ApiConstants.pipMe, cancelToken: token);
      final data = _extractDataMap(
        response,
        fallbackMessage: 'Gagal memuat data bantuan PIP',
      );
      return PipAssistanceModel.fromJson(data);
    } catch (e, s) {
      throw _handleError('getAssistanceRecord', e, s, 'Gagal memuat data bantuan PIP');
    } finally {
      if (identical(_getRecordToken, token)) _getRecordToken = null;
    }
  }

  @override
  Future<PipAssistanceModel> submitStudentProfile(
    PipStudentProfile profile, {
    required bool isEdit,
    bool declarationAccepted = true,
  }) async {
    _cancel(_submitStudentToken);
    final token = CancelToken();
    _submitStudentToken = token;
    try {
      final formMap = <String, dynamic>{
        'student_name': profile.studentName.trim(),
        'nisn': profile.nisn.trim(),
        'nik': profile.nik.trim(),
        'school_name': profile.schoolName.trim(),
        'education_level': profile.educationLevel.trim(),
        'grade_class': profile.gradeClass.trim(),
        'parent_name': profile.parentName.trim(),
        'parent_phone': profile.parentPhone.trim(),
        'declaration_accepted': declarationAccepted ? '1' : '0',
      };

      // Mode edit parsial: hanya upload file lokal yang baru dipilih; URL remote dipertahankan server.
      for (final entry in profile.documents.entries) {
        final rawPath = entry.value.trim();
        if (rawPath.isEmpty || PipStudentProfile.isRemoteUrl(rawPath)) {
          continue;
        }
        formMap['documents[${entry.key.apiKey}]'] = await _prepareImagePart(
          File(rawPath),
        );
      }

      final response = await dio.post(
        ApiConstants.pipStudent,
        data: FormData.fromMap(formMap),
        cancelToken: token,
        options: _multipartOptions,
      );
      final data = _extractDataMap(
        response,
        fallbackMessage: 'Gagal menyimpan data siswa PIP',
      );
      return PipAssistanceModel.fromJson(data);
    } catch (e, s) {
      throw _handleError('submitStudentProfile', e, s, 'Gagal menyimpan data siswa PIP');
    } finally {
      if (identical(_submitStudentToken, token)) _submitStudentToken = null;
    }
  }

  @override
  Future<PipComplaintPageModel> getComplaints({
    PipComplaintStatus? status,
    PipComplaintCategory? category,
    String? search,
    int page = 1,
    int perPage = 20,
  }) async {
    _cancel(_getComplaintsToken);
    final token = CancelToken();
    _getComplaintsToken = token;
    try {
      final trimmedSearch = search?.trim();
      final response = await dio.get(
        ApiConstants.pipComplaints,
        queryParameters: {
          'page': page,
          'per_page': perPage,
          if (status != null) 'status': status.apiKey,
          if (category != null) 'category': category.apiKey,
          if (trimmedSearch != null && trimmedSearch.isNotEmpty)
            'search': trimmedSearch,
        },
        cancelToken: token,
      );
      final data = _extractDataMap(
        response,
        fallbackMessage: 'Gagal memuat daftar pengaduan PIP',
      );
      return PipComplaintPageModel.fromJson(data);
    } catch (e, s) {
      throw _handleError('getComplaints', e, s, 'Gagal memuat daftar pengaduan PIP');
    } finally {
      if (identical(_getComplaintsToken, token)) _getComplaintsToken = null;
    }
  }

  @override
  Future<PipComplaintTicketModel> getComplaintDetail(String id) async {
    _cancel(_getDetailToken);
    final token = CancelToken();
    _getDetailToken = token;
    try {
      final response = await dio.get(
        ApiConstants.pipComplaintDetail(id.trim()),
        cancelToken: token,
      );
      final data = _extractDataMap(
        response,
        fallbackMessage: 'Gagal memuat detail pengaduan PIP',
      );
      return PipComplaintTicketModel.fromJson(data);
    } catch (e, s) {
      throw _handleError('getComplaintDetail', e, s, 'Gagal memuat detail pengaduan PIP');
    } finally {
      if (identical(_getDetailToken, token)) _getDetailToken = null;
    }
  }

  @override
  Future<PipComplaintTicketModel> createComplaint({
    required PipComplaintCategory category,
    required String title,
    required String description,
    required String phoneNumber,
    String? attachmentPath,
    String? studentSummary,
  }) async {
    _cancel(_createComplaintToken);
    final token = CancelToken();
    _createComplaintToken = token;
    try {
      final formMap = <String, dynamic>{
        'category': category.apiKey,
        'title': title.trim(),
        'description': description.trim(),
        'phone_number': phoneNumber.trim(),
      };
      final cleanSummary = studentSummary?.trim() ?? '';
      if (cleanSummary.isNotEmpty) {
        formMap['student_summary'] = cleanSummary;
      }
      final cleanAttachment = attachmentPath?.trim() ?? '';
      if (cleanAttachment.isNotEmpty &&
          !PipStudentProfile.isRemoteUrl(cleanAttachment)) {
        formMap['attachment'] = await _prepareImagePart(File(cleanAttachment));
      }

      final response = await dio.post(
        ApiConstants.pipComplaints,
        data: FormData.fromMap(formMap),
        cancelToken: token,
        options: _multipartOptions,
      );
      final data = _extractDataMap(
        response,
        fallbackMessage: 'Gagal mengirim pengaduan PIP',
      );
      return PipComplaintTicketModel.fromJson(data);
    } catch (e, s) {
      throw _handleError('createComplaint', e, s, 'Gagal mengirim pengaduan PIP');
    } finally {
      if (identical(_createComplaintToken, token)) _createComplaintToken = null;
    }
  }

  @override
  void cancelPending() {
    _cancel(_getRecordToken);
    _getRecordToken = null;
    _cancel(_submitStudentToken);
    _submitStudentToken = null;
    _cancel(_getComplaintsToken);
    _getComplaintsToken = null;
    _cancel(_getDetailToken);
    _getDetailToken = null;
    _cancel(_createComplaintToken);
    _createComplaintToken = null;
  }

  void _cancel(CancelToken? token) {
    if (token != null && !token.isCancelled) {
      token.cancel('Permintaan dibatalkan');
    }
  }

  Future<MultipartFile> _prepareImagePart(File file) async {
    FileSecurityUtils.validateImageFile(file);
    final prepared = skipImageCompression
        ? file
        : await ImageCompressHelper.compressToWebp(
            file,
            watermark: false,
            includeGeoStamp: false,
          );
    FileSecurityUtils.validateImageFile(prepared, maxSizeBytes: _maxUploadBytes);
    final fileName = prepared.path.split(RegExp(r'[/\\]')).last;
    final extension = fileName.contains('.')
        ? fileName.split('.').last.toLowerCase()
        : 'jpeg';
    final subtype = extension == 'jpg' ? 'jpeg' : extension;
    return MultipartFile.fromFile(
      prepared.path,
      filename: fileName,
      contentType: DioMediaType('image', subtype),
    );
  }

  Map<String, dynamic> _extractDataMap(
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
    final inner = map['data'];
    if (inner is Map<String, dynamic>) return inner;
    if (inner is Map) return Map<String, dynamic>.from(inner);
    return map;
  }

  AppException _handleError(
    String operation,
    Object error,
    StackTrace stackTrace,
    String fallbackMessage,
  ) {
    if (error is FileSecurityException) {
      return ValidationException(error.message);
    }
    if (error is AppException) return error;
    if (error is DioException) {
      if (error.type == DioExceptionType.cancel) {
        AppLogger.d('[PIP_DS] $operation dibatalkan');
      } else {
        AppLogger.e(
          '[PIP_DS] $operation DioException (status: ${error.response?.statusCode}, type: ${error.type})',
          null,
          error.stackTrace,
        );
      }
      return ErrorUtils.toAppException(error, fallbackMessage: fallbackMessage);
    }
    AppLogger.e('[PIP_DS] $operation unexpected error (${error.runtimeType})', null, stackTrace);
    return ErrorUtils.toAppException(error, fallbackMessage: fallbackMessage);
  }
}
