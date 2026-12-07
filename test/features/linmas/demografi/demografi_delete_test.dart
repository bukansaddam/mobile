import 'dart:async';
import 'dart:convert';
import 'dart:typed_data';

import 'package:dio/dio.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:material_ui/material_ui.dart';

import 'package:akar/core/constants/api_constants.dart';
import 'package:akar/core/errors/exceptions.dart';
import 'package:akar/core/theme/app_theme.dart';
import 'package:akar/features/linmas/demografi/institusi/data/datasources/institusi_remote_datasource.dart';
import 'package:akar/features/linmas/demografi/institusi/data/models/institusi_category_model.dart';
import 'package:akar/features/linmas/demografi/institusi/data/models/institusi_model.dart';
import 'package:akar/features/linmas/demografi/institusi/data/repositories/institusi_repository_impl.dart';
import 'package:akar/features/linmas/demografi/institusi/domain/entities/institusi_entity.dart';
import 'package:akar/features/linmas/demografi/institusi/domain/usecases/add_institusi_usecase.dart';
import 'package:akar/features/linmas/demografi/institusi/domain/usecases/delete_institusi_usecase.dart';
import 'package:akar/features/linmas/demografi/institusi/domain/usecases/get_institusi_categories_usecase.dart';
import 'package:akar/features/linmas/demografi/institusi/domain/usecases/get_institusi_list_usecase.dart';
import 'package:akar/features/linmas/demografi/institusi/domain/usecases/update_institusi_usecase.dart';
import 'package:akar/features/linmas/demografi/institusi/presentation/bloc/institusi_bloc/institusi_bloc.dart';
import 'package:akar/features/linmas/demografi/institusi/presentation/widgets/institusi_detail_sheet.dart';
import 'package:akar/features/linmas/demografi/organisasi/data/datasources/organisasi_remote_datasource.dart';
import 'package:akar/features/linmas/demografi/organisasi/data/models/organisasi_model.dart';
import 'package:akar/features/linmas/demografi/organisasi/data/repositories/organisasi_repository_impl.dart';
import 'package:akar/features/linmas/demografi/organisasi/domain/entities/organisasi_entity.dart';
import 'package:akar/features/linmas/demografi/organisasi/domain/usecases/add_organisasi_usecase.dart';
import 'package:akar/features/linmas/demografi/organisasi/domain/usecases/delete_organisasi_usecase.dart';
import 'package:akar/features/linmas/demografi/organisasi/domain/usecases/get_organisasi_list_usecase.dart';
import 'package:akar/features/linmas/demografi/organisasi/domain/usecases/update_organisasi_usecase.dart';
import 'package:akar/features/linmas/demografi/organisasi/presentation/bloc/organisasi_bloc/organisasi_bloc.dart';
import 'package:akar/features/linmas/demografi/organisasi/presentation/widgets/organisasi_detail_sheet.dart';
import 'package:akar/features/linmas/demografi/presentation/pages/demografi_list_screen.dart';
import 'package:akar/features/linmas/demografi/tokoh/data/datasources/tokoh_remote_datasource.dart';
import 'package:akar/features/linmas/demografi/tokoh/data/models/tokoh_model.dart';
import 'package:akar/features/linmas/demografi/tokoh/data/repositories/tokoh_repository_impl.dart';
import 'package:akar/features/linmas/demografi/tokoh/domain/entities/tokoh_entity.dart';
import 'package:akar/features/linmas/demografi/tokoh/domain/usecases/add_tokoh_usecase.dart';
import 'package:akar/features/linmas/demografi/tokoh/domain/usecases/delete_tokoh_usecase.dart';
import 'package:akar/features/linmas/demografi/tokoh/domain/usecases/get_tokoh_list_usecase.dart';
import 'package:akar/features/linmas/demografi/tokoh/domain/usecases/update_tokoh_usecase.dart';
import 'package:akar/features/linmas/demografi/tokoh/presentation/bloc/tokoh_bloc/tokoh_bloc.dart';
import 'package:akar/features/linmas/demografi/tokoh/presentation/widgets/tokoh_detail_sheet.dart';

class _FakeDioAdapter implements HttpClientAdapter {
  _FakeDioAdapter(this.onFetch);

  final Future<ResponseBody> Function(RequestOptions options) onFetch;

  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<Uint8List>? requestStream,
    Future<void>? cancelFuture,
  ) => onFetch(options);

  @override
  void close({bool force = false}) {}
}

ResponseBody _jsonResponse(Map<String, dynamic> body, {int statusCode = 200}) {
  return ResponseBody.fromString(
    jsonEncode(body),
    statusCode,
    headers: {
      Headers.contentTypeHeader: [Headers.jsonContentType],
    },
  );
}

class _FakeTokohRemoteDatasource implements TokohRemoteDatasource {
  TokohResponseModel response = const TokohResponseModel(
    success: true,
    data: [],
  );
  int deleteCallCount = 0;
  String? lastDeletedId;
  Completer<void>? deleteGate;
  Object? deleteError;

  @override
  Future<TokohResponseModel> getTokohList({
    int? page,
    int? perPage,
    String? label,
    String? field,
    String? name,
    String? affiliations,
    String? professions,
  }) async => response;

  @override
  Future<TokohModel> addTokoh(TokohModel model) async => model;

  @override
  Future<TokohModel> updateTokoh(String id, TokohModel model) async => model;

  @override
  Future<void> deleteTokoh(String id) async {
    deleteCallCount++;
    lastDeletedId = id;
    if (deleteGate != null) {
      await deleteGate!.future;
    }
    if (deleteError != null) {
      throw deleteError!;
    }
  }
}

class _FakeOrganisasiRemoteDatasource implements OrganisasiRemoteDatasource {
  OrganisasiResponseModel response = const OrganisasiResponseModel(
    success: true,
    data: [],
  );
  int deleteCallCount = 0;
  String? lastDeletedId;
  Completer<void>? deleteGate;
  Object? deleteError;

  @override
  Future<OrganisasiResponseModel> getOrganisasiList({
    int? page,
    int? perPage,
    String? field,
    String? name,
  }) async => response;

  @override
  Future<OrganisasiModel> addOrganisasi(OrganisasiModel model) async => model;

  @override
  Future<OrganisasiModel> updateOrganisasi(
    String id,
    OrganisasiModel model,
  ) async => model;

  @override
  Future<void> deleteOrganisasi(String id) async {
    deleteCallCount++;
    lastDeletedId = id;
    if (deleteGate != null) {
      await deleteGate!.future;
    }
    if (deleteError != null) {
      throw deleteError!;
    }
  }
}

class _FakeInstitusiRemoteDatasource implements InstitusiRemoteDatasource {
  InstitusiResponseModel response = const InstitusiResponseModel(
    success: true,
    data: [],
  );
  int deleteCallCount = 0;
  String? lastDeletedId;
  Completer<void>? deleteGate;
  Object? deleteError;

  @override
  Future<InstitusiResponseModel> getInstitusiList({
    int? page,
    int? perPage,
    String? scope,
    String? name,
    String? label,
  }) async => response;

  @override
  Future<InstitusiModel> addInstitusi(InstitusiModel model) async => model;

  @override
  Future<InstitusiModel> updateInstitusi(
    String id,
    InstitusiModel model,
  ) async => model;

  @override
  Future<List<InstitusiCategoryModel>> getCategories({
    String domain = 'institution',
  }) async => const [];

  @override
  Future<void> deleteInstitusi(String id) async {
    deleteCallCount++;
    lastDeletedId = id;
    if (deleteGate != null) {
      await deleteGate!.future;
    }
    if (deleteError != null) {
      throw deleteError!;
    }
  }
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUpAll(() async {
    await initializeDateFormatting('id_ID');
  });

  const sampleTokohModel = TokohModel(
    id: '101',
    nama: 'Haji Sulaiman',
    noTelp: '081234567890',
    jenisKelamin: 'Laki-laki',
    profesi: 'Tokoh Agama',
    afiliasi: 'Agama',
    suku: 'Jawa',
  );

  const sampleOrganisasiModel = OrganisasiModel(
    id: '202',
    nama: 'Karang Taruna RW 05',
    jumlahAnggota: 35,
    bidang: 'Kepemudaan',
    alamatSekretariat: 'Jl. Melati No. 5',
  );

  const sampleInstitusiModel = InstitusiModel(
    id: '303',
    nama: 'Kelurahan Menteng',
    scope: 'kelurahan',
    kategori: 'Pemerintahan',
    alamat: 'Jl. Menteng Raya No. 1',
  );

  group('Demografi RemoteDatasource Delete Tests', () {
    test(
      'TokohRemoteDatasourceImpl.deleteTokoh sends DELETE to figureDetail and throws UnauthorizedException on 403',
      () async {
        RequestOptions? captured;
        var statusCode = 200;
        var body = <String, dynamic>{'success': true, 'message': 'Deleted'};

        final dio = Dio(BaseOptions(baseUrl: 'https://example.test'));
        dio.httpClientAdapter = _FakeDioAdapter((options) async {
          captured = options;
          return _jsonResponse(body, statusCode: statusCode);
        });
        final ds = TokohRemoteDatasourceImpl(dio: dio);

        await ds.deleteTokoh('101');
        expect(captured?.method, 'DELETE');
        expect(captured?.path, ApiConstants.figureDetail('101'));

        statusCode = 403;
        body = {
          'success': false,
          'message': 'Anda tidak berhak menghapus data tokoh ini',
        };
        await expectLater(
          ds.deleteTokoh('101'),
          throwsA(
            isA<UnauthorizedException>()
                .having((e) => e.statusCode, 'statusCode', 403)
                .having(
                  (e) => e.message,
                  'message',
                  contains('Anda tidak berhak menghapus data tokoh ini'),
                ),
          ),
        );
      },
    );

    test(
      'OrganisasiRemoteDatasourceImpl.deleteOrganisasi sends DELETE to figureOrganizationDetail and throws UnauthorizedException on 403',
      () async {
        RequestOptions? captured;
        var statusCode = 200;
        var body = <String, dynamic>{'success': true, 'message': 'Deleted'};

        final dio = Dio(BaseOptions(baseUrl: 'https://example.test'));
        dio.httpClientAdapter = _FakeDioAdapter((options) async {
          captured = options;
          return _jsonResponse(body, statusCode: statusCode);
        });
        final ds = OrganisasiRemoteDatasourceImpl(dio: dio);

        await ds.deleteOrganisasi('202');
        expect(captured?.method, 'DELETE');
        expect(captured?.path, ApiConstants.figureOrganizationDetail('202'));

        statusCode = 403;
        body = {
          'success': false,
          'message': 'Anda tidak berhak menghapus organisasi ini',
        };
        await expectLater(
          ds.deleteOrganisasi('202'),
          throwsA(
            isA<UnauthorizedException>()
                .having((e) => e.statusCode, 'statusCode', 403)
                .having(
                  (e) => e.message,
                  'message',
                  contains('Anda tidak berhak menghapus organisasi ini'),
                ),
          ),
        );
      },
    );

    test(
      'InstitusiRemoteDatasourceImpl.deleteInstitusi sends DELETE to figureInstitutionDetail and throws UnauthorizedException on 403',
      () async {
        RequestOptions? captured;
        var statusCode = 200;
        var body = <String, dynamic>{'success': true, 'message': 'Deleted'};

        final dio = Dio(BaseOptions(baseUrl: 'https://example.test'));
        dio.httpClientAdapter = _FakeDioAdapter((options) async {
          captured = options;
          return _jsonResponse(body, statusCode: statusCode);
        });
        final ds = InstitusiRemoteDatasourceImpl(dio: dio);

        await ds.deleteInstitusi('303');
        expect(captured?.method, 'DELETE');
        expect(captured?.path, ApiConstants.figureInstitutionDetail('303'));

        statusCode = 403;
        body = {
          'success': false,
          'message': 'Anda tidak berhak menghapus institusi ini',
        };
        await expectLater(
          ds.deleteInstitusi('303'),
          throwsA(
            isA<UnauthorizedException>()
                .having((e) => e.statusCode, 'statusCode', 403)
                .having(
                  (e) => e.message,
                  'message',
                  contains('Anda tidak berhak menghapus institusi ini'),
                ),
          ),
        );
      },
    );
  });

  group('TokohBloc Delete Tests', () {
    late _FakeTokohRemoteDatasource ds;
    late TokohRepositoryImpl repo;
    late TokohBloc bloc;

    setUp(() {
      ds = _FakeTokohRemoteDatasource()
        ..response = const TokohResponseModel(
          success: true,
          data: [sampleTokohModel],
        );
      repo = TokohRepositoryImpl(remoteDatasource: ds);
      bloc = TokohBloc(
        getTokohListUsecase: GetTokohListUsecase(repo),
        addTokohUsecase: AddTokohUsecase(repo),
        updateTokohUsecase: UpdateTokohUsecase(repo),
        deleteTokohUsecase: DeleteTokohUsecase(repo),
      );
    });

    tearDown(() => bloc.close());

    test(
      'DeleteTokohEvent emits ActionLoading -> ActionSuccess, removes & refreshes item, and ignores duplicate while loading',
      () async {
        await bloc.stream.firstWhere(
          (s) => s is TokohLoaded && bloc.listTokoh.isNotEmpty,
        );

        ds.response = const TokohResponseModel(success: true, data: []);
        final gate = Completer<void>();
        ds.deleteGate = gate;

        final emitted = <TokohState>[];
        final sub = bloc.stream.listen(emitted.add);
        addTearDown(sub.cancel);

        bloc.add(const DeleteTokohEvent('101'));
        bloc.add(const DeleteTokohEvent('101'));
        await pumpEventQueue();
        bloc.add(const DeleteTokohEvent('101'));
        await pumpEventQueue();

        expect(ds.deleteCallCount, 1);

        gate.complete();
        await expectLater(
          bloc.stream,
          emitsThrough(
            predicate<TokohState>(
              (s) => s is TokohLoaded && bloc.listTokoh.isEmpty,
            ),
          ),
        );
        await pumpEventQueue();

        expect(ds.deleteCallCount, 1);
        expect(ds.lastDeletedId, '101');
        expect(emitted.whereType<TokohActionLoading>().length, 1);
        expect(emitted.whereType<TokohActionSuccess>().length, 1);
        expect(bloc.listTokoh, isEmpty);
      },
    );

    test(
      'DeleteTokohEvent on 403 emits ActionFailure without dropping local items',
      () async {
        await bloc.stream.firstWhere(
          (s) => s is TokohLoaded && bloc.listTokoh.isNotEmpty,
        );

        ds.deleteError = const UnauthorizedException(
          'Anda tidak berhak menghapus data tokoh ini',
          statusCode: 403,
        );

        bloc.add(const DeleteTokohEvent('101'));
        await expectLater(
          bloc.stream,
          emitsThrough(
            isA<TokohActionFailure>().having(
              (s) => s.message,
              'message',
              contains('Anda tidak berhak menghapus data tokoh ini'),
            ),
          ),
        );

        expect(bloc.listTokoh.length, 1);
        expect(bloc.listTokoh.first.id, '101');
      },
    );
  });

  group('OrganisasiBloc Delete Tests', () {
    late _FakeOrganisasiRemoteDatasource ds;
    late OrganisasiRepositoryImpl repo;
    late OrganisasiBloc bloc;

    setUp(() {
      ds = _FakeOrganisasiRemoteDatasource()
        ..response = const OrganisasiResponseModel(
          success: true,
          data: [sampleOrganisasiModel],
        );
      repo = OrganisasiRepositoryImpl(remoteDatasource: ds);
      bloc = OrganisasiBloc(
        getOrganisasiListUsecase: GetOrganisasiListUsecase(repo),
        addOrganisasiUsecase: AddOrganisasiUsecase(repo),
        updateOrganisasiUsecase: UpdateOrganisasiUsecase(repo),
        deleteOrganisasiUsecase: DeleteOrganisasiUsecase(repo),
      );
    });

    tearDown(() => bloc.close());

    test(
      'DeleteOrganisasiEvent emits ActionLoading -> ActionSuccess, removes & refreshes item, and ignores duplicate while loading',
      () async {
        await bloc.stream.firstWhere(
          (s) => s is OrganisasiLoaded && bloc.listOrganisasi.isNotEmpty,
        );

        ds.response = const OrganisasiResponseModel(success: true, data: []);
        final gate = Completer<void>();
        ds.deleteGate = gate;

        final emitted = <OrganisasiState>[];
        final sub = bloc.stream.listen(emitted.add);
        addTearDown(sub.cancel);

        bloc.add(const DeleteOrganisasiEvent('202'));
        bloc.add(const DeleteOrganisasiEvent('202'));
        await pumpEventQueue();
        bloc.add(const DeleteOrganisasiEvent('202'));
        await pumpEventQueue();

        expect(ds.deleteCallCount, 1);

        gate.complete();
        await expectLater(
          bloc.stream,
          emitsThrough(
            predicate<OrganisasiState>(
              (s) => s is OrganisasiLoaded && bloc.listOrganisasi.isEmpty,
            ),
          ),
        );
        await pumpEventQueue();

        expect(ds.deleteCallCount, 1);
        expect(ds.lastDeletedId, '202');
        expect(emitted.whereType<OrganisasiActionLoading>().length, 1);
        expect(emitted.whereType<OrganisasiActionSuccess>().length, 1);
        expect(bloc.listOrganisasi, isEmpty);
      },
    );

    test(
      'DeleteOrganisasiEvent on 403 emits ActionFailure without dropping local items',
      () async {
        await bloc.stream.firstWhere(
          (s) => s is OrganisasiLoaded && bloc.listOrganisasi.isNotEmpty,
        );

        ds.deleteError = const UnauthorizedException(
          'Anda tidak berhak menghapus organisasi ini',
          statusCode: 403,
        );

        bloc.add(const DeleteOrganisasiEvent('202'));
        await expectLater(
          bloc.stream,
          emitsThrough(
            isA<OrganisasiActionFailure>().having(
              (s) => s.message,
              'message',
              contains('Anda tidak berhak menghapus organisasi ini'),
            ),
          ),
        );

        expect(bloc.listOrganisasi.length, 1);
        expect(bloc.listOrganisasi.first.id, '202');
      },
    );
  });

  group('InstitusiBloc Delete Tests', () {
    late _FakeInstitusiRemoteDatasource ds;
    late InstitusiRepositoryImpl repo;
    late InstitusiBloc bloc;

    setUp(() {
      ds = _FakeInstitusiRemoteDatasource()
        ..response = const InstitusiResponseModel(
          success: true,
          data: [sampleInstitusiModel],
        );
      repo = InstitusiRepositoryImpl(remoteDatasource: ds);
      bloc = InstitusiBloc(
        getInstitusiListUsecase: GetInstitusiListUsecase(repo),
        addInstitusiUsecase: AddInstitusiUsecase(repo),
        updateInstitusiUsecase: UpdateInstitusiUsecase(repo),
        deleteInstitusiUsecase: DeleteInstitusiUsecase(repo),
        getCategoriesUsecase: GetInstitusiCategoriesUsecase(repo),
      );
    });

    tearDown(() => bloc.close());

    test(
      'DeleteInstitusiEvent emits ActionLoading -> ActionSuccess, removes & refreshes item, and ignores duplicate while loading',
      () async {
        await bloc.stream.firstWhere(
          (s) => s is InstitusiLoaded && bloc.listInstitusi.isNotEmpty,
        );

        ds.response = const InstitusiResponseModel(success: true, data: []);
        final gate = Completer<void>();
        ds.deleteGate = gate;

        final emitted = <InstitusiState>[];
        final sub = bloc.stream.listen(emitted.add);
        addTearDown(sub.cancel);

        bloc.add(const DeleteInstitusiEvent('303'));
        bloc.add(const DeleteInstitusiEvent('303'));
        await pumpEventQueue();
        bloc.add(const DeleteInstitusiEvent('303'));
        await pumpEventQueue();

        expect(ds.deleteCallCount, 1);

        gate.complete();
        await expectLater(
          bloc.stream,
          emitsThrough(
            predicate<InstitusiState>(
              (s) => s is InstitusiLoaded && bloc.listInstitusi.isEmpty,
            ),
          ),
        );
        await pumpEventQueue();

        expect(ds.deleteCallCount, 1);
        expect(ds.lastDeletedId, '303');
        expect(emitted.whereType<InstitusiActionLoading>().length, 1);
        expect(emitted.whereType<InstitusiActionSuccess>().length, 1);
        expect(bloc.listInstitusi, isEmpty);
      },
    );

    test(
      'DeleteInstitusiEvent on 403 emits ActionFailure without dropping local items',
      () async {
        await bloc.stream.firstWhere(
          (s) => s is InstitusiLoaded && bloc.listInstitusi.isNotEmpty,
        );

        ds.deleteError = const UnauthorizedException(
          'Anda tidak berhak menghapus institusi ini',
          statusCode: 403,
        );

        bloc.add(const DeleteInstitusiEvent('303'));
        await expectLater(
          bloc.stream,
          emitsThrough(
            isA<InstitusiActionFailure>().having(
              (s) => s.message,
              'message',
              contains('Anda tidak berhak menghapus institusi ini'),
            ),
          ),
        );

        expect(bloc.listInstitusi.length, 1);
        expect(bloc.listInstitusi.first.id, '303');
      },
    );
  });

  group('Demografi DetailSheet Widget Tests', () {
    testWidgets(
      'TokohDetailSheet shows Hapus (>= 48dp) alongside Ubah Data (>= 48dp) when onDelete != null and invokes callback',
      (tester) async {
        var deleteTapped = false;
        const tokoh = TokohEntity(
          id: '101',
          nama: 'Haji Sulaiman',
          profesi: 'Tokoh Agama',
          afiliasi: 'Agama',
          suku: 'Jawa',
        );

        await tester.pumpWidget(
          MaterialApp(
            theme: AppTheme.lightTheme,
            home: Scaffold(
              body: TokohDetailSheet(
                tokoh: tokoh,
                onDelete: () => deleteTapped = true,
              ),
            ),
          ),
        );

        final hapusFinder = find.text('Hapus');
        final ubahFinder = find.text('Ubah Data');
        expect(hapusFinder, findsOneWidget);
        expect(ubahFinder, findsOneWidget);

        final hapusButtonFinder = find.ancestor(
          of: hapusFinder,
          matching: find.byType(OutlinedButton),
        );
        final ubahButtonFinder = find.ancestor(
          of: ubahFinder,
          matching: find.byType(ElevatedButton),
        );
        expect(tester.getSize(hapusButtonFinder).height, greaterThanOrEqualTo(48));
        expect(tester.getSize(ubahButtonFinder).height, greaterThanOrEqualTo(48));

        await tester.tap(hapusButtonFinder);
        await tester.pump();
        expect(deleteTapped, isTrue);

        await tester.pumpWidget(
          MaterialApp(
            theme: AppTheme.lightTheme,
            home: const Scaffold(body: TokohDetailSheet(tokoh: tokoh)),
          ),
        );
        expect(find.text('Hapus'), findsNothing);
        expect(find.text('Ubah Data'), findsOneWidget);
      },
    );

    testWidgets(
      'OrganisasiDetailSheet shows Hapus (>= 48dp) alongside Ubah Data (>= 48dp) when onDelete != null and invokes callback',
      (tester) async {
        var deleteTapped = false;
        const organisasi = OrganisasiEntity(
          id: '202',
          nama: 'Karang Taruna RW 05',
          jumlahAnggota: 35,
          bidang: 'Kepemudaan',
        );

        await tester.pumpWidget(
          MaterialApp(
            theme: AppTheme.lightTheme,
            home: Scaffold(
              body: OrganisasiDetailSheet(
                organisasi: organisasi,
                onDelete: () => deleteTapped = true,
              ),
            ),
          ),
        );

        final hapusFinder = find.text('Hapus');
        final ubahFinder = find.text('Ubah Data');
        expect(hapusFinder, findsOneWidget);
        expect(ubahFinder, findsOneWidget);

        final hapusButtonFinder = find.ancestor(
          of: hapusFinder,
          matching: find.byType(OutlinedButton),
        );
        final ubahButtonFinder = find.ancestor(
          of: ubahFinder,
          matching: find.byType(ElevatedButton),
        );
        expect(tester.getSize(hapusButtonFinder).height, greaterThanOrEqualTo(48));
        expect(tester.getSize(ubahButtonFinder).height, greaterThanOrEqualTo(48));

        await tester.tap(hapusButtonFinder);
        await tester.pump();
        expect(deleteTapped, isTrue);

        await tester.pumpWidget(
          MaterialApp(
            theme: AppTheme.lightTheme,
            home: const Scaffold(
              body: OrganisasiDetailSheet(organisasi: organisasi),
            ),
          ),
        );
        expect(find.text('Hapus'), findsNothing);
        expect(find.text('Ubah Data'), findsOneWidget);
      },
    );

    testWidgets(
      'InstitusiDetailSheet shows Hapus (>= 48dp) alongside Ubah Data (>= 48dp) when onDelete != null and invokes callback',
      (tester) async {
        var deleteTapped = false;
        const institusi = InstitusiEntity(
          id: '303',
          nama: 'Kelurahan Menteng',
          scope: 'kelurahan',
        );

        await tester.pumpWidget(
          MaterialApp(
            theme: AppTheme.lightTheme,
            home: Scaffold(
              body: InstitusiDetailSheet(
                institusi: institusi,
                onDelete: () => deleteTapped = true,
              ),
            ),
          ),
        );

        final hapusFinder = find.text('Hapus');
        final ubahFinder = find.text('Ubah Data');
        expect(hapusFinder, findsOneWidget);
        expect(ubahFinder, findsOneWidget);

        final hapusButtonFinder = find.ancestor(
          of: hapusFinder,
          matching: find.byType(OutlinedButton),
        );
        final ubahButtonFinder = find.ancestor(
          of: ubahFinder,
          matching: find.byType(ElevatedButton),
        );
        expect(tester.getSize(hapusButtonFinder).height, greaterThanOrEqualTo(48));
        expect(tester.getSize(ubahButtonFinder).height, greaterThanOrEqualTo(48));

        await tester.tap(hapusButtonFinder);
        await tester.pump();
        expect(deleteTapped, isTrue);

        await tester.pumpWidget(
          MaterialApp(
            theme: AppTheme.lightTheme,
            home: const Scaffold(
              body: InstitusiDetailSheet(institusi: institusi),
            ),
          ),
        );
        expect(find.text('Hapus'), findsNothing);
        expect(find.text('Ubah Data'), findsOneWidget);
      },
    );

    testWidgets(
      'DemografiListScreen opens confirmation dialog on Hapus, dispatches DeleteTokohEvent, and shows success toast',
      (tester) async {
        final tokohDs = _FakeTokohRemoteDatasource()
          ..response = const TokohResponseModel(
            success: true,
            data: [sampleTokohModel],
          );
        final orgDs = _FakeOrganisasiRemoteDatasource();
        final instDs = _FakeInstitusiRemoteDatasource();

        final tokohRepo = TokohRepositoryImpl(remoteDatasource: tokohDs);
        final orgRepo = OrganisasiRepositoryImpl(remoteDatasource: orgDs);
        final instRepo = InstitusiRepositoryImpl(remoteDatasource: instDs);

        final tokohBloc = TokohBloc(
          getTokohListUsecase: GetTokohListUsecase(tokohRepo),
          addTokohUsecase: AddTokohUsecase(tokohRepo),
          updateTokohUsecase: UpdateTokohUsecase(tokohRepo),
          deleteTokohUsecase: DeleteTokohUsecase(tokohRepo),
        );
        final orgBloc = OrganisasiBloc(
          getOrganisasiListUsecase: GetOrganisasiListUsecase(orgRepo),
          addOrganisasiUsecase: AddOrganisasiUsecase(orgRepo),
          updateOrganisasiUsecase: UpdateOrganisasiUsecase(orgRepo),
          deleteOrganisasiUsecase: DeleteOrganisasiUsecase(orgRepo),
        );
        final instBloc = InstitusiBloc(
          getInstitusiListUsecase: GetInstitusiListUsecase(instRepo),
          addInstitusiUsecase: AddInstitusiUsecase(instRepo),
          updateInstitusiUsecase: UpdateInstitusiUsecase(instRepo),
          deleteInstitusiUsecase: DeleteInstitusiUsecase(instRepo),
          getCategoriesUsecase: GetInstitusiCategoriesUsecase(instRepo),
        );

        addTearDown(() {
          tokohBloc.close();
          orgBloc.close();
          instBloc.close();
        });

        await tester.pumpWidget(
          MultiBlocProvider(
            providers: [
              BlocProvider<TokohBloc>.value(value: tokohBloc),
              BlocProvider<OrganisasiBloc>.value(value: orgBloc),
              BlocProvider<InstitusiBloc>.value(value: instBloc),
            ],
            child: MaterialApp(
              theme: AppTheme.lightTheme,
              home: const DemografiListScreen(),
            ),
          ),
        );
        await tester.pumpAndSettle();

        await tester.tap(find.text('Haji Sulaiman'));
        await tester.pumpAndSettle();

        final sheetHapus = find.descendant(
          of: find.byType(TokohDetailSheet),
          matching: find.text('Hapus'),
        );
        expect(sheetHapus, findsOneWidget);

        await tester.tap(sheetHapus);
        await tester.pumpAndSettle();

        expect(find.text('Hapus Data Tokoh'), findsOneWidget);

        tokohDs.response = const TokohResponseModel(success: true, data: []);

        final dialogConfirm = find.widgetWithText(ElevatedButton, 'Hapus');
        expect(dialogConfirm, findsOneWidget);
        await tester.tap(dialogConfirm);
        await tester.pump();
        await tester.runAsync(() => Future<void>.delayed(Duration.zero));
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 300));

        expect(tokohDs.deleteCallCount, 1);
        expect(tokohDs.lastDeletedId, '101');
        expect(find.text('Data tokoh berhasil dihapus'), findsOneWidget);
      },
    );
  });
}
