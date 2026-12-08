import 'dart:io';

import 'package:akar/core/errors/exceptions.dart';
import 'package:akar/core/offline/offline_master_cache_local_datasource.dart';
import 'package:akar/features/linmas/mijel/data/datasources/mijel_remote_datasource.dart';
import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';

class _CapturedRequest {
  final String method;
  final String path;
  final Map<String, dynamic> queryParameters;
  final Map<String, dynamic> headers;
  final dynamic data;

  _CapturedRequest({
    required this.method,
    required this.path,
    required this.queryParameters,
    required this.headers,
    required this.data,
  });
}

class _FakeMasterCache extends OfflineMasterCacheLocalDatasource {
  final Map<String, dynamic> store = {};

  _FakeMasterCache() : super(rootDirectory: () async => Directory.systemTemp);

  @override
  Future<void> saveCache(String key, dynamic data) async {
    store[key] = data;
  }

  @override
  Future<dynamic> getCache(String key) async => store[key];
}

void main() {
  late Dio dio;
  late _FakeMasterCache masterCache;
  late MijelRemoteDataSourceImpl dataSource;
  late List<_CapturedRequest> captured;
  late Future<Response<dynamic>> Function(RequestOptions options) responder;

  setUp(() {
    captured = [];
    dio = Dio();
    dio.interceptors.add(
      InterceptorsWrapper(
        onRequest: (options, handler) async {
          captured.add(
            _CapturedRequest(
              method: options.method,
              path: options.path,
              queryParameters: Map<String, dynamic>.from(options.queryParameters),
              headers: Map<String, dynamic>.from(options.headers),
              data: options.data,
            ),
          );
          try {
            final res = await responder(options);
            handler.resolve(res);
          } on DioException catch (e) {
            handler.reject(e);
          }
        },
      ),
    );
    masterCache = _FakeMasterCache();
    dataSource = MijelRemoteDataSourceImpl(
      dioClient: dio,
      masterCache: masterCache,
      skipImageCompression: true,
    );
  });

  test('getMyDeposits sends pagination, sort, location, and date filters', () async {
    responder = (options) async => Response(
      requestOptions: options,
      statusCode: 200,
      data: {
        'success': true,
        'data': {
          'summary': {'total_deposits': 0, 'total_volume_liter': 0, 'total_value': 0},
          'items': [],
          'meta': {'total': 0, 'current_page': 2, 'per_page': 1, 'last_page': 2},
        },
      },
    );

    await dataSource.getMyDeposits(
      page: 2,
      perPage: 1,
      sortBy: 'volume',
      sortDirection: 'asc',
      locationId: 3,
      dateFrom: '2026-12-01',
      dateTo: '2026-12-08',
    );

    expect(captured.single.method, 'GET');
    expect(captured.single.queryParameters, {
      'page': 2,
      'per_page': 1,
      'sort_by': 'volume',
      'sort_direction': 'asc',
      'location_id': 3,
      'date_from': '2026-12-01',
      'date_to': '2026-12-08',
    });
  });

  test('getLocations caches response and falls back to cache on network failure', () async {
    final payload = {
      'success': true,
      'data': {
        'default_price_per_liter': 6000,
        'items': [
          {'id': 1, 'name': 'Titik Kumpul RW 04', 'address': 'Jl. Melati'},
        ],
      },
    };
    responder = (options) async => Response(
      requestOptions: options,
      statusCode: 200,
      data: payload,
    );

    final onlineRes = await dataSource.getLocations();
    expect(onlineRes.items, hasLength(1));
    expect(
      masterCache.store[OfflineMasterCacheLocalDatasource.keyMijelLocations],
      isNotNull,
    );

    responder = (options) async => throw DioException(
      requestOptions: options,
      type: DioExceptionType.connectionError,
    );

    final cachedRes = await dataSource.getLocations();
    expect(cachedRes.items, hasLength(1));
    expect(cachedRes.defaultPricePerLiter, 6000.0);
  });

  test('createDeposit sends X-Idempotency-Key and multipart fields', () async {
    responder = (options) async => Response(
      requestOptions: options,
      statusCode: 201,
      data: {
        'success': true,
        'data': {
          'id': 45,
          'code': 'MJL-2026-045',
          'location': {'id': 1, 'name': 'Titik 1', 'address': 'Jl. A'},
          'volume_liter': 12.5,
          'price_per_liter': 6000,
          'total_value': 75000,
          'report_date': '2026-12-08',
          'status': 'pending',
          'status_label': 'Menunggu',
          'created_at': '2026-12-08T09:30:00+07:00',
          'updated_at': '2026-12-08T09:30:00+07:00',
        },
      },
    );

    final model = await dataSource.createDeposit(
      locationId: 1,
      volumeLiter: 12.5,
      reportDate: '2026-12-08',
      notes: 'Catatan',
      idempotencyKey: 'uuid-1234',
    );

    expect(model.id, 45);
    expect(captured.single.headers['X-Idempotency-Key'], 'uuid-1234');
    final form = captured.single.data as FormData;
    final fieldsMap = Map.fromEntries(form.fields);
    expect(fieldsMap, {
      'location_id': '1',
      'volume_liter': '12.5',
      'report_date': '2026-12-08',
      'notes': 'Catatan',
    });
  });

  test('updateDeposit omits photo when unchanged and sends remove_photo=1 when removed', () async {
    responder = (options) async => Response(
      requestOptions: options,
      statusCode: 200,
      data: {
        'success': true,
        'data': {
          'id': 41,
          'code': 'MJL-2026-041',
          'location': {'id': 2, 'name': 'Titik 2', 'address': 'Jl. B'},
          'volume_liter': 10.0,
          'price_per_liter': 6000,
          'total_value': 60000,
          'report_date': '2026-12-07',
          'status': 'pending',
          'status_label': 'Menunggu',
          'created_at': '2026-12-07T16:15:00+07:00',
          'updated_at': '2026-12-08T10:00:00+07:00',
        },
      },
    );

    await dataSource.updateDeposit(
      id: 41,
      locationId: 2,
      volumeLiter: 10.0,
      reportDate: '2026-12-07',
      removePhoto: true,
    );

    final form = captured.single.data as FormData;
    expect(form.files, isEmpty);
    final fieldsMap = Map.fromEntries(form.fields);
    expect(fieldsMap['_method'], 'PUT');
    expect(fieldsMap['remove_photo'], '1');
  });

  test('maps 422 field errors to ValidationException and 409 to ServerException(statusCode: 409)', () async {
    responder = (options) async => throw DioException(
      requestOptions: options,
      type: DioExceptionType.badResponse,
      response: Response(
        requestOptions: options,
        statusCode: 422,
        data: {
          'success': false,
          'message': 'Data tidak valid.',
          'errors': {
            'volume_liter': ['Volume minimal 0,1 liter.'],
          },
        },
      ),
    );

    await expectLater(
      dataSource.createDeposit(
        locationId: 1,
        volumeLiter: 0.0,
        reportDate: '2026-12-08',
      ),
      throwsA(
        isA<ValidationException>().having(
          (e) => e.errors?['volume_liter'],
          'volume_liter errors',
          ['Volume minimal 0,1 liter.'],
        ),
      ),
    );

    responder = (options) async => throw DioException(
      requestOptions: options,
      type: DioExceptionType.badResponse,
      response: Response(
        requestOptions: options,
        statusCode: 409,
        data: {
          'success': false,
          'message': 'Setoran sudah diverifikasi.',
        },
      ),
    );

    await expectLater(
      dataSource.deleteDeposit(41),
      throwsA(
        isA<ServerException>().having((e) => e.statusCode, 'statusCode', 409),
      ),
    );
  });
}
