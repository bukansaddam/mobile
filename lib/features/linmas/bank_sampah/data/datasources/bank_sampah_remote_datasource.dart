import 'dart:io';

import 'package:dio/dio.dart';
import 'package:akar/core/constants/api_constants.dart';
import 'package:akar/core/network/base_remote_data_source.dart';
import 'package:akar/core/offline/offline_master_cache_local_datasource.dart';
import 'package:akar/core/utils/file_security_utils.dart';
import 'package:akar/core/utils/image_compress_helper.dart';

import 'package:akar/features/linmas/bank_sampah/data/models/bank_sampah_location_model.dart';
import 'package:akar/features/linmas/bank_sampah/data/models/bank_sampah_report_model.dart';

abstract class BankSampahRemoteDataSource {
  Future<BankSampahMyDepositsResponseModel> getMyDeposits({
    int? page,
    int? perPage,
    String? sortBy,
    String? sortDirection,
    int? bankId,
    String? wasteType,
  });

  Future<List<BankSampahLocationModel>> getBankSampahMap();

  Future<BankSampahReportModel> addDeposit({
    required int bankId,
    required String wasteType,
    required double weightKg,
    required String reportDate,
    String? notes,
    File? photo,
    String? idempotencyKey,
    bool skipMediaPreparation = false,
  });

  Future<BankSampahReportModel> updateDeposit({
    required int id,
    required int bankId,
    required String wasteType,
    required double weightKg,
    required String reportDate,
    String? notes,
    File? photo,
    bool skipMediaPreparation = false,
  });

  Future<void> deleteDeposit(int id);
}

class BankSampahRemoteDataSourceImpl extends BaseRemoteDataSource
    implements BankSampahRemoteDataSource {
  final Dio? _dioOverride;
  final OfflineMasterCacheLocalDatasource? _masterCache;

  BankSampahRemoteDataSourceImpl({
    Dio? dio,
    this._masterCache,
  }) : _dioOverride = dio;

  @override
  Dio get dio => _dioOverride ?? super.dio;
  @override
  Future<BankSampahMyDepositsResponseModel> getMyDeposits({
    int? page,
    int? perPage,
    String? sortBy,
    String? sortDirection,
    int? bankId,
    String? wasteType,
  }) async {
    final queryParams = <String, dynamic>{};
    if (page != null) queryParams['page'] = page;
    if (perPage != null) queryParams['per_page'] = perPage;
    if (sortBy != null && sortBy.trim().isNotEmpty) {
      queryParams['sort_by'] = sortBy.trim();
    }
    if (sortDirection != null && sortDirection.trim().isNotEmpty) {
      queryParams['sort_direction'] = sortDirection.trim();
    }
    if (bankId != null) {
      queryParams['bank_id'] = bankId;
    }
    if (wasteType != null && wasteType.trim().isNotEmpty) {
      queryParams['waste_type'] = wasteType.trim();
    }

    final response = await dio.get(
      ApiConstants.bankSampahMyDeposits,
      queryParameters: queryParams.isNotEmpty ? queryParams : null,
    );

    final rawData = response.data;
    if (rawData is Map<String, dynamic>) {
      return BankSampahMyDepositsResponseModel.fromJson(rawData);
    } else if (rawData is Map) {
      return BankSampahMyDepositsResponseModel.fromJson(
        Map<String, dynamic>.from(rawData),
      );
    }
    throw Exception('Format response bank sampah tidak sesuai');
  }

  static List<BankSampahLocationModel> _parseMapResponse(dynamic rawData) {
    List<dynamic>? list;
    if (rawData is Map) {
      // API mengembalikan { data: { rows: [agregat wilayah], points: [titik unit bank sampah] } }.
      // Titik lokasi bank sampah berada di `points`.
      final data = rawData['data'];
      final source = data is Map ? data : rawData;
      final points = source['points'];
      final rows = source['rows'];
      if (points is List && points.isNotEmpty) {
        list = points;
      } else if (rows is List && rows.isNotEmpty) {
        list = rows;
      } else if (data is List) {
        list = data;
      } else if (source['data'] is List) {
        list = source['data'] as List<dynamic>;
      }
    } else if (rawData is List) {
      list = rawData;
    }
    if (list != null) {
      return list
          .map(
            (item) => BankSampahLocationModel.fromJson(
              Map<String, dynamic>.from(item as Map),
            ),
          )
          .toList();
    }
    return [];
  }

  @override
  Future<List<BankSampahLocationModel>> getBankSampahMap() async {
    try {
      final response = await dio.get(ApiConstants.bankSampahMap);
      await _masterCache?.saveCache(
        OfflineMasterCacheLocalDatasource.keyBankSampahLocations,
        response.data,
      );
      return _parseMapResponse(response.data);
    } catch (_) {
      final cached = await _masterCache?.getCache(
        OfflineMasterCacheLocalDatasource.keyBankSampahLocations,
      );
      if (cached != null) {
        return _parseMapResponse(cached);
      }
      rethrow;
    }
  }

  Future<Map<String, dynamic>> _buildDepositPayload({
    required int bankId,
    required String wasteType,
    required double weightKg,
    required String reportDate,
    String? notes,
    File? photo,
    bool includeEmptyNotes = false,
    bool skipMediaPreparation = false,
  }) async {
    final map = <String, dynamic>{
      'bank_id': bankId,
      'waste_type': wasteType,
      'weight_kg': weightKg,
      'report_date': reportDate,
    };
    if (notes != null) {
      final trimmedNotes = notes.trim();
      if (trimmedNotes.isNotEmpty || includeEmptyNotes) {
        map['notes'] = trimmedNotes;
      }
    }
    if (photo != null) {
      FileSecurityUtils.validateImageFile(photo);
      final preparedPhoto = skipMediaPreparation
          ? photo
          : await ImageCompressHelper.compressToWebp(
              photo,
              resolveDeviceLocationIfMissing: true,
            );
      final fileName = preparedPhoto.path.split('/').last;
      map['photo'] = await MultipartFile.fromFile(
        preparedPhoto.path,
        filename: fileName,
      );
    }
    return map;
  }

  BankSampahReportModel _parseReportModel(dynamic json) {
    return BankSampahReportModel.fromJson(
      json is Map ? Map<String, dynamic>.from(json) : const {},
    );
  }

  @override
  Future<BankSampahReportModel> addDeposit({
    required int bankId,
    required String wasteType,
    required double weightKg,
    required String reportDate,
    String? notes,
    File? photo,
    String? idempotencyKey,
    bool skipMediaPreparation = false,
  }) async {
    final map = await _buildDepositPayload(
      bankId: bankId,
      wasteType: wasteType,
      weightKg: weightKg,
      reportDate: reportDate,
      notes: notes,
      photo: photo,
      skipMediaPreparation: skipMediaPreparation,
    );

    final trimmedKey = idempotencyKey?.trim();
    final headers = (trimmedKey != null && trimmedKey.isNotEmpty)
        ? <String, dynamic>{'X-Idempotency-Key': trimmedKey}
        : null;

    final formData = FormData.fromMap(map);
    final response = await handleRequest<BankSampahReportModel>(
      () => dio.post(
        ApiConstants.bankSampahDeposits,
        data: formData,
        options: Options(contentType: 'multipart/form-data', headers: headers),
      ),
      fromJson: _parseReportModel,
    );

    if (response.success && response.data != null) {
      return response.data!;
    }
    throwResponseError(
      response,
      fallbackMessage: 'Gagal menambahkan setoran sampah',
    );
  }

  @override
  Future<BankSampahReportModel> updateDeposit({
    required int id,
    required int bankId,
    required String wasteType,
    required double weightKg,
    required String reportDate,
    String? notes,
    File? photo,
    bool skipMediaPreparation = false,
  }) async {
    final map = await _buildDepositPayload(
      bankId: bankId,
      wasteType: wasteType,
      weightKg: weightKg,
      reportDate: reportDate,
      notes: notes,
      photo: photo,
      includeEmptyNotes: true,
      skipMediaPreparation: skipMediaPreparation,
    );

    final response = await handleRequest<BankSampahReportModel>(
      () => photo != null
          ? dio.patch(
              ApiConstants.bankSampahDepositDetail(id),
              data: FormData.fromMap(map),
              options: Options(contentType: 'multipart/form-data'),
            )
          : dio.patch(
              ApiConstants.bankSampahDepositDetail(id),
              data: map,
            ),
      fromJson: _parseReportModel,
    );

    if (response.success && response.data != null) {
      return response.data!;
    }
    throwResponseError(
      response,
      fallbackMessage: 'Gagal memperbarui setoran sampah',
    );
  }

  @override
  Future<void> deleteDeposit(int id) async {
    final response = await handleRequest<void>(
      () => dio.delete(ApiConstants.bankSampahDepositDetail(id)),
    );
    if (response.success) {
      return;
    }
    throwResponseError(
      response,
      fallbackMessage: 'Gagal menghapus setoran sampah',
    );
  }
}
