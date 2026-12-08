import 'dart:io';

import 'package:akar/core/errors/failures.dart';
import 'package:akar/core/offline/offline_queue_item.dart';
import 'package:akar/core/offline/offline_queue_local_datasource.dart';
import 'package:akar/features/auth/data/datasources/auth_local_datasource.dart';
import 'package:akar/features/linmas/jaga_budidaya_ikan/domain/entities/budidaya_ikan_report_entity.dart';
import 'package:akar/features/linmas/jaga_budidaya_ikan/domain/entities/budidaya_ikan_site_entity.dart';
import 'package:akar/features/linmas/jaga_budidaya_ikan/domain/repositories/jaga_budidaya_ikan_repository.dart';
import 'package:akar/features/linmas/jaga_budidaya_ikan/domain/usecases/create_budidaya_ikan_report_usecase.dart';
import 'package:akar/features/linmas/jaga_budidaya_ikan/domain/usecases/delete_budidaya_ikan_report_usecase.dart';
import 'package:akar/features/linmas/jaga_budidaya_ikan/domain/usecases/get_budidaya_ikan_report_detail_usecase.dart';
import 'package:akar/features/linmas/jaga_budidaya_ikan/domain/usecases/get_budidaya_ikan_sites_usecase.dart';
import 'package:akar/features/linmas/jaga_budidaya_ikan/domain/usecases/get_my_budidaya_ikan_reports_usecase.dart';
import 'package:akar/features/linmas/jaga_budidaya_ikan/domain/usecases/update_budidaya_ikan_report_usecase.dart';
import 'package:akar/features/linmas/jaga_budidaya_ikan/presentation/bloc/jaga_budidaya_ikan_detail_bloc/jaga_budidaya_ikan_detail_bloc.dart';
import 'package:akar/features/linmas/jaga_budidaya_ikan/presentation/bloc/jaga_budidaya_ikan_form_bloc/jaga_budidaya_ikan_form_bloc.dart';
import 'package:akar/features/linmas/jaga_budidaya_ikan/presentation/bloc/jaga_budidaya_ikan_list_bloc/jaga_budidaya_ikan_list_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

class _FakeBudidayaIkanRepository implements JagaBudidayaIkanRepository {
  bool failWithNetworkOnCreate = false;
  bool failWith409OnDelete = false;
  BudidayaIkanFishType? lastFishTypeFilter;

  final _sampleSite = const BudidayaIkanSiteEntity(
    id: 1,
    code: 'BDI-BDG-001',
    name: 'Kolam Bioflok Pokdakan Karya',
    address: 'Jl. Melati No. 14',
    districtId: '327311',
    districtName: 'Cibeunying Kidul',
    defaultFishType: BudidayaIkanFishType.lele,
    defaultStage: BudidayaIkanStage.growOut,
  );

  late final _sampleReport = BudidayaIkanReportEntity(
    id: 104,
    ticketNumber: 'BDI-2026-104',
    siteId: 1,
    siteCode: 'BDI-BDG-001',
    siteName: 'Kolam Bioflok Pokdakan Karya',
    isUnregisteredSite: false,
    districtId: '327311',
    districtName: 'Cibeunying Kidul',
    address: 'Jl. Melati No. 14',
    latitude: -6.89,
    longitude: 107.63,
    fishType: BudidayaIkanFishType.lele,
    cultivationStage: BudidayaIkanStage.growOut,
    conditionStatus: BudidayaIkanConditionStatus.normal,
    title: 'Kondisi normal',
    description: 'Air jernih dan ikan sehat.',
    status: BudidayaIkanReportStatus.pending,
    statusCode: 'pending',
    statusLabel: 'Menunggu Verifikasi',
    createdAt: DateTime(2026, 12, 8),
    updatedAt: DateTime(2026, 12, 8),
  );

  @override
  Future<Either<Failure, List<BudidayaIkanSiteEntity>>> getSites({
    String? search,
    String? provinceId,
    String? regencyId,
    String? districtId,
    double? lat,
    double? lng,
  }) async {
    return Right([_sampleSite]);
  }

  @override
  Future<Either<Failure, BudidayaIkanReportPageEntity>> getMyReports({
    int page = 1,
    int perPage = 10,
    BudidayaIkanReportStatus? status,
    BudidayaIkanConditionStatus? condition,
    BudidayaIkanFishType? fishType,
    String? districtId,
    String? search,
  }) async {
    lastFishTypeFilter = fishType;
    return Right(
      BudidayaIkanReportPageEntity(
        summary: const BudidayaIkanSummaryEntity(
          totalReports: 1,
          normalCount: 1,
          verifiedCount: 0,
        ),
        items: [_sampleReport],
        currentPage: page,
        lastPage: 2,
        perPage: perPage,
        total: 2,
      ),
    );
  }

  @override
  Future<Either<Failure, BudidayaIkanReportEntity>> getReportDetail(int id) async {
    return Right(_sampleReport);
  }

  @override
  Future<Either<Failure, BudidayaIkanReportEntity>> createReport(
    BudidayaIkanReportSubmissionParams params,
  ) async {
    if (failWithNetworkOnCreate) {
      return const Left(NetworkFailure('Tidak ada koneksi'));
    }
    return Right(_sampleReport);
  }

  @override
  Future<Either<Failure, BudidayaIkanReportEntity>> updateReport({
    required int id,
    required BudidayaIkanReportSubmissionParams params,
  }) async {
    return Right(_sampleReport);
  }

  @override
  Future<Either<Failure, void>> deleteReport(int id) async {
    if (failWith409OnDelete) {
      return const Left(
        ServerFailure('Laporan sudah diproses', statusCode: 409),
      );
    }
    return const Right(null);
  }

  @override
  void cancelPending() {}
}

class _FakeAuthLocalDatasource implements AuthLocalDatasource {
  @override
  String? getCachedUserId() => 'officer-42';

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  group('JagaBudidayaIkan BLoCs', () {
    late _FakeBudidayaIkanRepository repo;

    setUp(() {
      SharedPreferences.setMockInitialValues({});
      repo = _FakeBudidayaIkanRepository();
    });

    test('ListBloc fetches, applies fishType filter, loads more, and resets', () async {
      final bloc = JagaBudidayaIkanListBloc(
        getMyReports: GetMyBudidayaIkanReportsUseCase(repo),
      );

      bloc.add(const FetchBudidayaIkanReportsEvent());
      await Future<void>.delayed(const Duration(milliseconds: 50));

      expect(bloc.state.status, JagaBudidayaIkanListStatus.loaded);
      expect(bloc.state.reports, hasLength(1));
      expect(bloc.state.availableDistricts['327311'], 'Cibeunying Kidul');

      bloc.add(
        const ApplyBudidayaIkanFilterEvent(
          fishType: BudidayaIkanFishType.lele,
        ),
      );
      await Future<void>.delayed(const Duration(milliseconds: 50));
      expect(repo.lastFishTypeFilter, BudidayaIkanFishType.lele);
      expect(bloc.state.activeFilterCount, 1);

      bloc.add(const LoadMoreBudidayaIkanReportsEvent());
      await Future<void>.delayed(const Duration(milliseconds: 50));
      expect(bloc.state.currentPage, 2);
      expect(bloc.state.reports, hasLength(2));

      bloc.add(const ResetBudidayaIkanFilterEvent());
      await Future<void>.delayed(const Duration(milliseconds: 50));
      expect(bloc.state.selectedFishType, isNull);
      expect(bloc.state.activeFilterCount, 0);

      await bloc.close();
    });

    test('FormBloc loads sites and queues offline with fish_type & cultivation_stage on NetworkFailure', () async {
      await SharedPreferences.getInstance();
      final tempDir = Directory.systemTemp.createTempSync('bdi_queue_test_');
      addTearDown(() {
        if (tempDir.existsSync()) tempDir.deleteSync(recursive: true);
      });
      final queue = OfflineQueueLocalDatasource(rootDirectory: () async => tempDir);
      final auth = _FakeAuthLocalDatasource();
      repo.failWithNetworkOnCreate = true;

      final bloc = JagaBudidayaIkanFormBloc(
        getSites: GetBudidayaIkanSitesUseCase(repo),
        createReport: CreateBudidayaIkanReportUseCase(repo),
        updateReport: UpdateBudidayaIkanReportUseCase(repo),
        offlineQueue: queue,
        authLocalDatasource: auth,
        positionFetcher: () async => null,
      );

      bloc.add(const LoadBudidayaIkanSitesEvent(fetchGps: false));
      await Future<void>.delayed(const Duration(milliseconds: 50));
      expect(bloc.state.sites, hasLength(1));

      bloc.add(
        const SubmitBudidayaIkanReportEvent(
          params: BudidayaIkanReportSubmissionParams(
            siteId: 1,
            siteName: 'Kolam Bioflok Pokdakan Karya',
            address: 'Jl. Melati No. 14',
            latitude: -6.89,
            longitude: 107.63,
            fishType: BudidayaIkanFishType.gurame,
            cultivationStage: BudidayaIkanStage.seeding,
            conditionStatus: BudidayaIkanConditionStatus.normal,
            title: 'Pengecekan rutin gurame',
            description: 'Air bersih dan benih aktif.',
          ),
        ),
      );
      await Future<void>.delayed(const Duration(milliseconds: 80));

      expect(
        bloc.state.submitStatus,
        JagaBudidayaIkanFormSubmitStatus.queuedOffline,
      );
      final pending = await queue.getPending('officer-42');
      expect(pending, hasLength(1));
      expect(pending.first.featureType, OfflineFeatureType.jagaBudidayaIkan);
      expect(pending.first.payload['fish_type'], 'gurame');
      expect(pending.first.payload['cultivation_stage'], 'seeding');

      await bloc.close();
    });

    test('DetailBloc fetches detail and handles delete success / 409 error', () async {
      final bloc = JagaBudidayaIkanDetailBloc(
        getReportDetail: GetBudidayaIkanReportDetailUseCase(repo),
        deleteReport: DeleteBudidayaIkanReportUseCase(repo),
      );

      bloc.add(const FetchBudidayaIkanReportDetailEvent(104));
      await Future<void>.delayed(const Duration(milliseconds: 50));
      expect(bloc.state.report?.id, 104);

      repo.failWith409OnDelete = true;
      bloc.add(const DeleteBudidayaIkanReportEvent(104));
      await Future<void>.delayed(const Duration(milliseconds: 50));
      expect(bloc.state.deleteSuccess, isFalse);
      expect(bloc.state.actionErrorMessage, contains('Laporan sudah diproses'));

      repo.failWith409OnDelete = false;
      bloc.add(const DeleteBudidayaIkanReportEvent(104));
      await Future<void>.delayed(const Duration(milliseconds: 50));
      expect(bloc.state.deleteSuccess, isTrue);

      await bloc.close();
    });
  });
}
