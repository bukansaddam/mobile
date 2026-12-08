import 'dart:io';

import 'package:akar/core/errors/failures.dart';
import 'package:akar/core/offline/offline_queue_local_datasource.dart';
import 'package:akar/features/linmas/jaga_incinerator/data/datasources/jaga_incinerator_demo_datasource.dart';
import 'package:akar/features/linmas/jaga_incinerator/data/repositories/jaga_incinerator_repository_impl.dart';
import 'package:akar/features/linmas/jaga_incinerator/domain/entities/incinerator_report_entity.dart';
import 'package:akar/features/linmas/jaga_incinerator/domain/entities/incinerator_unit_entity.dart';
import 'package:akar/features/linmas/jaga_incinerator/domain/repositories/jaga_incinerator_repository.dart';
import 'package:akar/features/linmas/jaga_incinerator/domain/usecases/create_incinerator_report_usecase.dart';
import 'package:akar/features/linmas/jaga_incinerator/domain/usecases/delete_incinerator_report_usecase.dart';
import 'package:akar/features/linmas/jaga_incinerator/domain/usecases/get_incinerator_report_detail_usecase.dart';
import 'package:akar/features/linmas/jaga_incinerator/domain/usecases/get_incinerator_units_usecase.dart';
import 'package:akar/features/linmas/jaga_incinerator/domain/usecases/get_my_incinerator_reports_usecase.dart';
import 'package:akar/features/linmas/jaga_incinerator/domain/usecases/update_incinerator_report_usecase.dart';
import 'package:akar/features/linmas/jaga_incinerator/presentation/bloc/jaga_incinerator_detail_bloc/jaga_incinerator_detail_bloc.dart';
import 'package:akar/features/linmas/jaga_incinerator/presentation/bloc/jaga_incinerator_form_bloc/jaga_incinerator_form_bloc.dart';
import 'package:akar/features/linmas/jaga_incinerator/presentation/bloc/jaga_incinerator_list_bloc/jaga_incinerator_list_bloc.dart';
import 'package:flutter_test/flutter_test.dart';

class _OfflineFailingRepo implements JagaIncineratorRepository {
  @override
  Future<Either<Failure, IncineratorReportEntity>> createReport(
    IncineratorReportSubmissionParams params,
  ) async {
    return const Left(NetworkFailure('Tidak ada koneksi internet.'));
  }

  @override
  Future<Either<Failure, List<IncineratorUnitEntity>>> getUnits({
    String? search,
    String? provinceId,
    String? regencyId,
    String? districtId,
    double? lat,
    double? lng,
  }) async {
    return const Right([]);
  }

  @override
  void cancelPending() {}

  @override
  Future<Either<Failure, void>> deleteReport(int id) async => const Right(null);

  @override
  Future<Either<Failure, IncineratorReportPageEntity>> getMyReports({
    int page = 1,
    int perPage = 10,
    IncineratorReportStatus? status,
    IncineratorConditionStatus? condition,
    String? districtId,
    String? search,
  }) => throw UnimplementedError();

  @override
  Future<Either<Failure, IncineratorReportEntity>> getReportDetail(int id) =>
      throw UnimplementedError();

  @override
  Future<Either<Failure, IncineratorReportEntity>> updateReport({
    required int id,
    required IncineratorReportSubmissionParams params,
  }) => throw UnimplementedError();
}

void main() {
  group('JagaIncinerator BLoCs', () {
    late JagaIncineratorDemoDataSourceImpl demoDs;
    late JagaIncineratorRepositoryImpl repo;

    setUp(() {
      demoDs = JagaIncineratorDemoDataSourceImpl(simulatedDelay: Duration.zero);
      repo = JagaIncineratorRepositoryImpl(remoteDataSource: demoDs);
    });

    test('JagaIncineratorListBloc loads, filters, searches, and resets', () async {
      final bloc = JagaIncineratorListBloc(
        getMyReports: GetMyIncineratorReportsUseCase(repo),
      );
      addTearDown(bloc.close);

      bloc.add(const FetchIncineratorReportsEvent());
      await expectLater(
        bloc.stream,
        emitsThrough(
          isA<JagaIncineratorListState>()
              .having((s) => s.status, 'status', JagaIncineratorListStatus.loaded)
              .having((s) => s.reports.length, 'count', 5),
        ),
      );

      bloc.add(
        const ApplyIncineratorFilterEvent(
          condition: IncineratorConditionStatus.broken,
        ),
      );
      await expectLater(
        bloc.stream,
        emitsThrough(
          isA<JagaIncineratorListState>()
              .having((s) => s.status, 'status', JagaIncineratorListStatus.loaded)
              .having((s) => s.reports.length, 'filtered count', 1),
        ),
      );

      bloc.add(const ResetIncineratorFilterEvent());
      await expectLater(
        bloc.stream,
        emitsThrough(
          isA<JagaIncineratorListState>()
              .having((s) => s.status, 'status', JagaIncineratorListStatus.loaded)
              .having((s) => s.reports.length, 'reset count', 5),
        ),
      );
    });

    test('JagaIncineratorFormBloc loads units and submits online or queues offline', () async {
      final formBloc = JagaIncineratorFormBloc(
        getUnits: GetIncineratorUnitsUseCase(repo),
        createReport: CreateIncineratorReportUseCase(repo),
        updateReport: UpdateIncineratorReportUseCase(repo),
        positionFetcher: () async => null,
      );
      addTearDown(formBloc.close);

      formBloc.add(const LoadIncineratorUnitsEvent(fetchGps: false));
      await expectLater(
        formBloc.stream,
        emitsThrough(
          isA<JagaIncineratorFormState>()
              .having((s) => s.isLoadingUnits, 'isLoadingUnits', isFalse)
              .having((s) => s.units.length, 'units', 5),
        ),
      );

      const params = IncineratorReportSubmissionParams(
        unitId: 1,
        unitName: 'Incinerator TPS RW 04 Sukamaju',
        address: 'Jl. Melati Raya No. 14',
        latitude: -6.89123,
        longitude: 107.63456,
        conditionStatus: IncineratorConditionStatus.normal,
        title: 'Kondisi Beroperasi Normal — Incinerator RW 04',
        description: 'Pengecekan rutin pagi hari berjalan lancar.',
      );

      formBloc.add(const SubmitIncineratorReportEvent(params: params));
      await expectLater(
        formBloc.stream,
        emitsThrough(
          isA<JagaIncineratorFormState>().having(
            (s) => s.submitStatus,
            'submitStatus',
            JagaIncineratorFormSubmitStatus.success,
          ),
        ),
      );

      // Offline queue fallback test
      final tempDir = await Directory.systemTemp.createTemp('inc_queue_test');
      addTearDown(() async {
        if (tempDir.existsSync()) await tempDir.delete(recursive: true);
      });
      final queue = OfflineQueueLocalDatasource(rootDirectory: () async => tempDir);
      final failingRepo = _OfflineFailingRepo();
      final offlineBloc = JagaIncineratorFormBloc(
        getUnits: GetIncineratorUnitsUseCase(failingRepo),
        createReport: CreateIncineratorReportUseCase(failingRepo),
        updateReport: UpdateIncineratorReportUseCase(failingRepo),
        offlineQueue: queue,
        positionFetcher: () async => null,
      );
      addTearDown(offlineBloc.close);

      offlineBloc.add(const SubmitIncineratorReportEvent(params: params));
      await expectLater(
        offlineBloc.stream,
        emitsThrough(
          isA<JagaIncineratorFormState>().having(
            (s) => s.submitStatus,
            'submitStatus',
            JagaIncineratorFormSubmitStatus.queuedOffline,
          ),
        ),
      );

      final pending = await queue.getPending('unknown');
      expect(pending.length, equals(1));
    });

    test('JagaIncineratorDetailBloc fetches detail and deletes editable report', () async {
      final detailBloc = JagaIncineratorDetailBloc(
        getReportDetail: GetIncineratorReportDetailUseCase(repo),
        deleteReport: DeleteIncineratorReportUseCase(repo),
      );
      addTearDown(detailBloc.close);

      detailBloc.add(const FetchIncineratorReportDetailEvent(105));
      await expectLater(
        detailBloc.stream,
        emitsThrough(
          isA<JagaIncineratorDetailState>()
              .having((s) => s.status, 'status', JagaIncineratorDetailStatus.loaded)
              .having((s) => s.report?.id, 'id', 105),
        ),
      );

      detailBloc.add(const DeleteIncineratorReportEvent(105));
      await expectLater(
        detailBloc.stream,
        emitsThrough(
          isA<JagaIncineratorDetailState>().having(
            (s) => s.deleteSuccess,
            'deleteSuccess',
            isTrue,
          ),
        ),
      );
    });
  });
}
