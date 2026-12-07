import 'dart:io';

import 'package:akar/core/routes/app_router.dart';
import 'package:akar/core/theme/app_theme.dart';
import 'package:akar/features/linmas/bank_sampah/data/datasources/bank_sampah_remote_datasource.dart';
import 'package:akar/features/linmas/bank_sampah/data/models/bank_sampah_location_model.dart';
import 'package:akar/features/linmas/bank_sampah/data/models/bank_sampah_report_model.dart';
import 'package:akar/features/linmas/bank_sampah/data/repositories/bank_sampah_repository_impl.dart';
import 'package:akar/features/linmas/bank_sampah/domain/usecases/add_bank_sampah_location_usecase.dart';
import 'package:akar/features/linmas/bank_sampah/domain/usecases/add_bank_sampah_report_usecase.dart';
import 'package:akar/features/linmas/bank_sampah/domain/usecases/delete_bank_sampah_report_usecase.dart';
import 'package:akar/features/linmas/bank_sampah/domain/usecases/get_bank_sampah_locations_usecase.dart';
import 'package:akar/features/linmas/bank_sampah/domain/usecases/get_bank_sampah_reports_usecase.dart';
import 'package:akar/features/linmas/bank_sampah/domain/usecases/update_bank_sampah_report_usecase.dart';
import 'package:akar/features/linmas/bank_sampah/presentation/bloc/bank_sampah_bloc/bank_sampah_bloc.dart';
import 'package:akar/features/linmas/bank_sampah/presentation/pages/bank_sampah_list_screen.dart';
import 'package:akar/features/linmas/demografi/institusi/data/datasources/institusi_remote_datasource.dart';
import 'package:akar/features/linmas/demografi/institusi/data/models/institusi_category_model.dart';
import 'package:akar/features/linmas/demografi/institusi/data/models/institusi_model.dart';
import 'package:akar/features/linmas/demografi/institusi/data/repositories/institusi_repository_impl.dart';
import 'package:akar/features/linmas/demografi/institusi/domain/usecases/add_institusi_usecase.dart';
import 'package:akar/features/linmas/demografi/institusi/domain/usecases/delete_institusi_usecase.dart';
import 'package:akar/features/linmas/demografi/institusi/domain/usecases/get_institusi_categories_usecase.dart';
import 'package:akar/features/linmas/demografi/institusi/domain/usecases/get_institusi_list_usecase.dart';
import 'package:akar/features/linmas/demografi/institusi/domain/usecases/update_institusi_usecase.dart';
import 'package:akar/features/linmas/demografi/institusi/presentation/bloc/institusi_bloc/institusi_bloc.dart';
import 'package:akar/features/linmas/demografi/organisasi/data/datasources/organisasi_remote_datasource.dart';
import 'package:akar/features/linmas/demografi/organisasi/data/models/organisasi_model.dart';
import 'package:akar/features/linmas/demografi/organisasi/data/repositories/organisasi_repository_impl.dart';
import 'package:akar/features/linmas/demografi/organisasi/domain/usecases/add_organisasi_usecase.dart';
import 'package:akar/features/linmas/demografi/organisasi/domain/usecases/delete_organisasi_usecase.dart';
import 'package:akar/features/linmas/demografi/organisasi/domain/usecases/get_organisasi_list_usecase.dart';
import 'package:akar/features/linmas/demografi/organisasi/domain/usecases/update_organisasi_usecase.dart';
import 'package:akar/features/linmas/demografi/organisasi/presentation/bloc/organisasi_bloc/organisasi_bloc.dart';
import 'package:akar/features/linmas/demografi/presentation/pages/demografi_list_screen.dart';
import 'package:akar/features/linmas/demografi/tokoh/data/datasources/tokoh_remote_datasource.dart';
import 'package:akar/features/linmas/demografi/tokoh/data/models/tokoh_model.dart';
import 'package:akar/features/linmas/demografi/tokoh/data/repositories/tokoh_repository_impl.dart';
import 'package:akar/features/linmas/demografi/tokoh/domain/usecases/add_tokoh_usecase.dart';
import 'package:akar/features/linmas/demografi/tokoh/domain/usecases/delete_tokoh_usecase.dart';
import 'package:akar/features/linmas/demografi/tokoh/domain/usecases/get_tokoh_list_usecase.dart';
import 'package:akar/features/linmas/demografi/tokoh/domain/usecases/update_tokoh_usecase.dart';
import 'package:akar/features/linmas/demografi/tokoh/presentation/bloc/tokoh_bloc/tokoh_bloc.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:material_ui/material_ui.dart';

class _FakeBankSampahDatasource implements BankSampahRemoteDataSource {
  BankSampahMyDepositsResponseModel response =
      const BankSampahMyDepositsResponseModel(
        success: true,
        data: [],
        summary: BankSampahSummaryModel(),
      );
  bool shouldThrow = false;

  @override
  Future<BankSampahMyDepositsResponseModel> getMyDeposits({
    int? page,
    int? perPage,
    String? sortBy,
    String? sortDirection,
    int? bankId,
    String? wasteType,
  }) async {
    if (shouldThrow) {
      throw Exception('Gagal memuat data bank sampah');
    }
    return response;
  }

  @override
  Future<List<BankSampahLocationModel>> getBankSampahMap() async => const [];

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
  }) => throw UnimplementedError();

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
  }) => throw UnimplementedError();

  @override
  Future<void> deleteDeposit(int id) => throw UnimplementedError();
}

class _FakeTokohDatasource implements TokohRemoteDatasource {
  TokohResponseModel response = const TokohResponseModel(
    success: true,
    data: [],
  );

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
  Future<void> deleteTokoh(String id) async {}
}

class _FakeInstitusiDatasource implements InstitusiRemoteDatasource {
  InstitusiResponseModel response = const InstitusiResponseModel(
    success: true,
    data: [],
  );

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
  Future<void> deleteInstitusi(String id) async {}
}

class _FakeOrganisasiDatasource implements OrganisasiRemoteDatasource {
  OrganisasiResponseModel response = const OrganisasiResponseModel(
    success: true,
    data: [],
  );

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
  Future<void> deleteOrganisasi(String id) async {}
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUpAll(() async {
    await initializeDateFormatting('id_ID');
  });

  group('BankSampahListScreen empty state & FAB consistency', () {
    late _FakeBankSampahDatasource datasource;
    late BankSampahBloc bloc;

    setUp(() {
      datasource = _FakeBankSampahDatasource();
      final repo = BankSampahRepositoryImpl(remoteDataSource: datasource);
      bloc = BankSampahBloc(
        getReportsUsecase: GetBankSampahReportsUsecase(repo),
        addReportUsecase: AddBankSampahReportUsecase(repo),
        updateReportUsecase: UpdateBankSampahReportUsecase(repo),
        deleteReportUsecase: DeleteBankSampahReportUsecase(repo),
        getLocationsUsecase: GetBankSampahLocationsUsecase(repo),
        addLocationUsecase: AddBankSampahLocationUsecase(repo),
      );
    });

    tearDown(() => bloc.close());

    testWidgets(
      'hides FAB on empty, filtered empty, and error states; shows FAB only when reports exist',
      (tester) async {
        if (bloc.state is! BankSampahLoaded) {
          await tester.runAsync(
            () => bloc.stream.firstWhere((s) => s is BankSampahLoaded),
          );
        }

        final router = GoRouter(
          initialLocation: '/bank-sampah',
          routes: [
            GoRoute(
              path: '/bank-sampah',
              builder: (_, _) => BlocProvider.value(
                value: bloc,
                child: const BankSampahListScreen(),
              ),
            ),
            GoRoute(
              path: AppRouter.tambahBankSampahPath,
              name: AppRouter.tambahBankSampah,
              builder: (_, _) =>
                  const Scaffold(body: Center(child: Text('Form Bank Sampah'))),
            ),
          ],
        );

        Future<void> pumpUntilSettledState() async {
          await tester.pump();
          await tester.pump(const Duration(milliseconds: 100));
          await tester.pump(const Duration(milliseconds: 250));
        }

        await tester.pumpWidget(
          MaterialApp.router(theme: AppTheme.lightTheme, routerConfig: router),
        );

        // 1. First-run empty: single CTA in empty state, FAB hidden
        await pumpUntilSettledState();

        expect(find.text('Belum Ada Laporan Bank Sampah'), findsOneWidget);
        expect(find.text('Catat Setoran'), findsOneWidget);
        expect(find.byType(FloatingActionButton), findsNothing);

        // 2. Sort-only change on empty list still keeps first-run empty CTA (not Reset Filter)
        final sortLoaded = bloc.stream.firstWhere((s) => s is BankSampahLoaded);
        bloc.add(
          const SetBankSampahFilterEvent.sort(
            sortBy: BankSampahSortBy.weight,
            sortDirection: BankSampahSortDirection.asc,
          ),
        );
        await tester.runAsync(() => sortLoaded);
        await pumpUntilSettledState();
        expect(find.text('Catat Setoran'), findsOneWidget);
        expect(find.text('Reset Filter'), findsNothing);
        expect(find.byType(FloatingActionButton), findsNothing);

        // 3. Narrowing filter with 0 results shows Reset Filter, FAB still hidden
        final filterLoaded = bloc.stream.firstWhere(
          (s) => s is BankSampahLoaded,
        );
        bloc.add(const SetBankSampahFilterEvent.jenis('Organik'));
        await tester.runAsync(() => filterLoaded);
        await pumpUntilSettledState();
        expect(find.text('Laporan Tidak Ditemukan'), findsOneWidget);
        expect(find.text('Reset Filter'), findsOneWidget);
        expect(find.byType(FloatingActionButton), findsNothing);

        // 4. Reset Filter loads data and reveals FAB with unified label
        datasource.response = BankSampahMyDepositsResponseModel(
          success: true,
          data: [
            BankSampahReportModel(
              id: '1',
              bankSampahId: '10',
              bankSampahNama: 'Bank Sampah Melati',
              jenisSampah: 'Anorganik',
              beratKg: 4.5,
              nilaiRupiah: 22500,
              createdAt: DateTime(2026, 6, 1),
            ),
          ],
          summary: const BankSampahSummaryModel(),
        );
        final resetLoaded = bloc.stream.firstWhere(
          (s) => s is BankSampahLoaded && bloc.listReports.isNotEmpty,
        );
        await tester.tap(find.text('Reset Filter'));
        await tester.runAsync(() => resetLoaded);
        await pumpUntilSettledState();

        expect(find.text('Bank Sampah Melati'), findsOneWidget);
        expect(find.byType(FloatingActionButton), findsOneWidget);
        expect(find.text('Catat Setoran'), findsOneWidget);

        // 5. Initial error state hides FAB and exposes Coba Lagi
        datasource.shouldThrow = true;
        final errorState = bloc.stream.firstWhere(
          (s) => s is BankSampahFailure,
        );
        bloc.add(const RefreshBankSampahReportsEvent());
        await tester.runAsync(() => errorState);
        await pumpUntilSettledState();

        expect(find.text('Gagal Memuat Laporan'), findsOneWidget);
        expect(find.text('Coba Lagi'), findsOneWidget);
        expect(find.byType(FloatingActionButton), findsNothing);
      },
    );
  });

  group('DemografiListScreen empty state & FAB consistency', () {
    testWidgets(
      'shows contextual empty CTA without FAB per tab, resets search/filter, and toggles FAB on tab switch',
      (tester) async {
        final tokohDs = _FakeTokohDatasource();
        final instDs = _FakeInstitusiDatasource()
          ..response = const InstitusiResponseModel(
            success: true,
            data: [
              InstitusiModel(
                id: '303',
                nama: 'Kelurahan Menteng',
                scope: 'kelurahan',
                kategori: 'Pemerintahan',
                alamat: 'Jl. Menteng Raya No. 1',
              ),
            ],
          );
        final orgDs = _FakeOrganisasiDatasource();

        final tokohRepo = TokohRepositoryImpl(remoteDatasource: tokohDs);
        final instRepo = InstitusiRepositoryImpl(remoteDatasource: instDs);
        final orgRepo = OrganisasiRepositoryImpl(remoteDatasource: orgDs);

        final tokohBloc = TokohBloc(
          getTokohListUsecase: GetTokohListUsecase(tokohRepo),
          addTokohUsecase: AddTokohUsecase(tokohRepo),
          updateTokohUsecase: UpdateTokohUsecase(tokohRepo),
          deleteTokohUsecase: DeleteTokohUsecase(tokohRepo),
        );
        final instBloc = InstitusiBloc(
          getInstitusiListUsecase: GetInstitusiListUsecase(instRepo),
          addInstitusiUsecase: AddInstitusiUsecase(instRepo),
          updateInstitusiUsecase: UpdateInstitusiUsecase(instRepo),
          deleteInstitusiUsecase: DeleteInstitusiUsecase(instRepo),
          getCategoriesUsecase: GetInstitusiCategoriesUsecase(instRepo),
        );
        final orgBloc = OrganisasiBloc(
          getOrganisasiListUsecase: GetOrganisasiListUsecase(orgRepo),
          addOrganisasiUsecase: AddOrganisasiUsecase(orgRepo),
          updateOrganisasiUsecase: UpdateOrganisasiUsecase(orgRepo),
          deleteOrganisasiUsecase: DeleteOrganisasiUsecase(orgRepo),
        );
        addTearDown(() async {
          await tokohBloc.close();
          await instBloc.close();
          await orgBloc.close();
        });

        final router = GoRouter(
          initialLocation: '/demografi',
          routes: [
            GoRoute(
              path: '/demografi',
              builder: (_, _) => MultiBlocProvider(
                providers: [
                  BlocProvider.value(value: tokohBloc),
                  BlocProvider.value(value: instBloc),
                  BlocProvider.value(value: orgBloc),
                ],
                child: const DemografiListScreen(),
              ),
            ),
            GoRoute(
              path: '/tambah-tokoh',
              name: 'tambahTokoh',
              builder: (_, _) =>
                  const Scaffold(body: Center(child: Text('Form Tambah Tokoh'))),
            ),
            GoRoute(
              path: '/tambah-institusi',
              name: 'tambahInstitusi',
              builder: (_, _) => const Scaffold(
                body: Center(child: Text('Form Tambah Institusi')),
              ),
            ),
            GoRoute(
              path: '/tambah-organisasi',
              name: 'tambahOrganisasi',
              builder: (_, _) => const Scaffold(
                body: Center(child: Text('Form Tambah Organisasi')),
              ),
            ),
          ],
        );

        Future<void> pumpDemografi() async {
          await tester.pump();
          await tester.pump(const Duration(milliseconds: 100));
          await tester.pump(const Duration(milliseconds: 300));
        }

        await tester.pumpWidget(
          MaterialApp.router(theme: AppTheme.lightTheme, routerConfig: router),
        );

        tokohBloc.add(const GetTokohEvent());
        instBloc.add(const GetInstitusiEvent());
        orgBloc.add(const GetOrganisasiEvent());
        await pumpDemografi();

        // Tab 0 (Tokoh) empty: CTA in empty state, no FAB
        expect(find.text('Belum Ada Data Tokoh'), findsOneWidget);
        expect(find.text('Tambah Tokoh'), findsOneWidget);
        expect(find.byType(FloatingActionButton), findsNothing);

        // Switch to Tab 1 (Institusi) with data: FAB appears
        await tester.tap(find.text('Institusi'));
        await pumpDemografi();
        expect(find.text('Kelurahan Menteng'), findsOneWidget);
        expect(find.byType(FloatingActionButton), findsOneWidget);
        expect(find.text('Tambah Institusi'), findsOneWidget);

        // Search with no match on Tab 1: hides FAB and shows Reset Pencarian
        await tester.enterText(find.byType(TextField), 'tidak-ada');
        await tester.pump(const Duration(milliseconds: 550));
        await pumpDemografi();
        expect(find.text('Data Institusi Tidak Ditemukan'), findsOneWidget);
        expect(find.text('Reset Pencarian'), findsOneWidget);
        expect(find.byType(FloatingActionButton), findsNothing);

        // Tap Reset Pencarian: restores list and FAB
        await tester.tap(find.text('Reset Pencarian'));
        await pumpDemografi();
        expect(find.text('Kelurahan Menteng'), findsOneWidget);
        expect(find.byType(FloatingActionButton), findsOneWidget);

        // Switch to Tab 2 (Organisasi) empty: FAB hides again, CTA appears in empty state
        await tester.tap(find.text('Organisasi'));
        await pumpDemografi();
        expect(find.text('Belum Ada Data Organisasi'), findsOneWidget);
        expect(find.text('Tambah Organisasi'), findsOneWidget);
        expect(find.byType(FloatingActionButton), findsNothing);
      },
    );
  });
}
