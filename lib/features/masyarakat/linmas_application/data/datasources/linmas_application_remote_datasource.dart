import 'package:dio/dio.dart';
import 'package:akar/core/constants/api_constants.dart';
import 'package:akar/core/network/base_remote_data_source.dart';
import 'package:akar/features/auth/data/models/auth_model.dart';
import 'package:akar/features/masyarakat/linmas_application/data/models/linmas_application_model.dart';
import 'package:akar/features/masyarakat/linmas_application/domain/entities/linmas_application_entity.dart';

abstract class LinmasApplicationRemoteDatasource {
  Future<LinmasApplicationModel> getMyApplication();

  Future<LinmasApplicationModel> submitApplication(
    SubmitLinmasApplicationParams params,
  );

  Future<AuthModel> activateLinmasRole({String? deviceId});
}

class LinmasApplicationRemoteDatasourceImpl extends BaseRemoteDataSource
    implements LinmasApplicationRemoteDatasource {
  final Dio? _dioOverride;

  LinmasApplicationRemoteDatasourceImpl({Dio? dioClient})
    : _dioOverride = dioClient;

  @override
  Dio get dio => _dioOverride ?? super.dio;

  @override
  Future<LinmasApplicationModel> getMyApplication() async {
    final response = await handleRequest<LinmasApplicationModel>(
      () => dio.get(ApiConstants.linmasApplicationMe),
      fromJson: _parseApplicationModel,
    );
    if (response.success && response.data != null) {
      return response.data!;
    }
    throwResponseError(
      response,
      fallbackMessage: 'Gagal memuat status pengajuan Aslinmas',
    );
  }

  @override
  Future<LinmasApplicationModel> submitApplication(
    SubmitLinmasApplicationParams params,
  ) async {
    final body = <String, dynamic>{
      'province_id': params.provinceId,
      'regency_id': params.regencyId,
      'district_id': params.districtId,
      'village_id': params.villageId,
      if (params.notes != null && params.notes!.trim().isNotEmpty)
        'notes': params.notes!.trim(),
    };
    final response = await handleRequest<LinmasApplicationModel>(
      () => dio.post(ApiConstants.linmasApplications, data: body),
      fromJson: _parseApplicationModel,
    );
    if (response.success && response.data != null) {
      return response.data!;
    }
    throwResponseError(
      response,
      fallbackMessage: 'Gagal mengirim pengajuan Aslinmas',
    );
  }

  @override
  Future<AuthModel> activateLinmasRole({String? deviceId}) async {
    final body = <String, dynamic>{
      if (deviceId != null && deviceId.trim().isNotEmpty)
        'device_id': deviceId.trim(),
    };
    final response = await handleRequest<AuthModel>(
      () => dio.post(ApiConstants.linmasApplicationActivate, data: body),
      fromJson: _parseAuthModel,
    );
    if (response.success && response.data != null) {
      return response.data!;
    }
    throwResponseError(
      response,
      fallbackMessage: 'Gagal mengaktifkan mode Aslinmas',
    );
  }

  LinmasApplicationModel _parseApplicationModel(dynamic json) {
    if (json is Map) {
      final map = Map<String, dynamic>.from(json);
      return LinmasApplicationModel.fromJson(map);
    }
    return const LinmasApplicationModel(
      status: 'none',
      canApply: true,
      offerEligible: false,
    );
  }

  AuthModel _parseAuthModel(dynamic json) {
    final map = json is Map
        ? Map<String, dynamic>.from(json)
        : <String, dynamic>{};
    return AuthModel.fromPayload(map);
  }
}
