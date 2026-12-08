import 'package:akar/core/errors/failures.dart';
import 'package:akar/core/theme/app_theme.dart';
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
import 'package:akar/features/linmas/jaga_incinerator/presentation/pages/jaga_incinerator_detail_page.dart';
import 'package:akar/features/linmas/jaga_incinerator/presentation/pages/jaga_incinerator_form_page.dart';
import 'package:akar/features/linmas/jaga_incinerator/presentation/pages/jaga_incinerator_list_page.dart';
import 'package:akar/features/linmas/jaga_incinerator/presentation/widgets/incinerator_summary_card.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

class _EmptyRepo implements JagaIncineratorRepository {
  @override
  Future<Either<Failure, IncineratorReportPageEntity>> getMyReports({
    int page = 1,
    int perPage = 10,
    IncineratorReportStatus? status,
    IncineratorConditionStatus? condition,
    String? districtId,
    String? search,
  }) async {
    return const Right(
      IncineratorReportPageEntity(
        summary: IncineratorSummaryEntity(),
        items: [],
        currentPage: 1,
        lastPage: 1,
        perPage: 10,
        total: 0,
      ),
    );
  }

  @override
  void cancelPending() {}

  @override
  Future<Either<Failure, IncineratorReportEntity>> createReport(
    IncineratorReportSubmissionParams params,
  ) => throw UnimplementedError();

  @override
  Future<Either<Failure, void>> deleteReport(int id) =>
      throw UnimplementedError();

  @override
  Future<Either<Failure, IncineratorReportEntity>> getReportDetail(int id) =>
      throw UnimplementedError();

  @override
  Future<Either<Failure, List<IncineratorUnitEntity>>> getUnits({
    String? search,
    String? provinceId,
    String? regencyId,
    String? districtId,
    double? lat,
    double? lng,
  }) async => const Right([]);

  @override
  Future<Either<Failure, IncineratorReportEntity>> updateReport({
    required int id,
    required IncineratorReportSubmissionParams params,
  }) => throw UnimplementedError();
}

Widget _wrapApp(
  Widget child, {
  ThemeMode themeMode = ThemeMode.light,
  Size size = const Size(390, 844),
  double textScale = 1.0,
}) {
  return MaterialApp(
    theme: AppTheme.lightTheme,
    darkTheme: AppTheme.darkTheme,
    themeMode: themeMode,
    builder: (context, w) => MediaQuery(
      data: MediaQuery.of(context).copyWith(
        size: size,
        textScaler: TextScaler.linear(textScale),
      ),
      child: w!,
    ),
    home: child,
  );
}

void main() {
  group('JagaIncinerator Widgets', () {
    testWidgets(
      'ListPage renders SummaryCard above Search, shows FAB when populated, and handles Light/Dark/narrow 320x640 @ 1.3x without overflow',
      (tester) async {
        final demoDs = JagaIncineratorDemoDataSourceImpl(
          simulatedDelay: Duration.zero,
        );
        final repo = JagaIncineratorRepositoryImpl(remoteDataSource: demoDs);
        final bloc = JagaIncineratorListBloc(
          getMyReports: GetMyIncineratorReportsUseCase(repo),
        )..add(const FetchIncineratorReportsEvent());
        addTearDown(bloc.close);

        await tester.binding.setSurfaceSize(const Size(320, 640));
        addTearDown(() => tester.binding.setSurfaceSize(null));

        await tester.pumpWidget(
          _wrapApp(
            BlocProvider.value(
              value: bloc,
              child: const JagaIncineratorListPage(),
            ),
            size: const Size(320, 640),
            textScale: 1.3,
          ),
        );
        await tester.pumpAndSettle();

        expect(find.byType(IncineratorSummaryCard), findsOneWidget);
        expect(find.byType(FloatingActionButton), findsOneWidget);
        expect(find.text('Ringkasan Kondisi Incinerator'), findsOneWidget);

        // Verify SummaryCard appears above Search TextField
        final summaryTop = tester.getTopLeft(find.byType(IncineratorSummaryCard)).dy;
        final searchTop = tester.getTopLeft(find.byType(TextField)).dy;
        expect(summaryTop, lessThan(searchTop));
        expect(tester.takeException(), isNull);

        // Dark mode check
        await tester.pumpWidget(
          _wrapApp(
            BlocProvider.value(
              value: bloc,
              child: const JagaIncineratorListPage(),
            ),
            themeMode: ThemeMode.dark,
            size: const Size(320, 640),
            textScale: 1.3,
          ),
        );
        await tester.pumpAndSettle();
        expect(tester.takeException(), isNull);
      },
    );

    testWidgets('ListPage hides FAB on empty state', (tester) async {
      final emptyBloc = JagaIncineratorListBloc(
        getMyReports: GetMyIncineratorReportsUseCase(_EmptyRepo()),
      )..add(const FetchIncineratorReportsEvent());
      addTearDown(emptyBloc.close);

      await tester.pumpWidget(
        _wrapApp(
          BlocProvider.value(
            value: emptyBloc,
            child: const JagaIncineratorListPage(),
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.byType(FloatingActionButton), findsNothing);
      expect(find.text('Belum Ada Laporan Incinerator'), findsOneWidget);
    });

    testWidgets('FormPage toggles conditional issue chips & urgency when condition != normal', (
      tester,
    ) async {
      final demoDs = JagaIncineratorDemoDataSourceImpl(
        simulatedDelay: Duration.zero,
      );
      final repo = JagaIncineratorRepositoryImpl(remoteDataSource: demoDs);
      final formBloc = JagaIncineratorFormBloc(
        getUnits: GetIncineratorUnitsUseCase(repo),
        createReport: CreateIncineratorReportUseCase(repo),
        updateReport: UpdateIncineratorReportUseCase(repo),
        positionFetcher: () async => null,
      )..add(const LoadIncineratorUnitsEvent(fetchGps: false));
      addTearDown(formBloc.close);

      await tester.pumpWidget(
        _wrapApp(
          BlocProvider.value(
            value: formBloc,
            child: const JagaIncineratorFormPage(autoFetchLocationOnInit: false),
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('Lokasi & Titik GPS *'), findsNothing);
      expect(find.text('Komponen / Kendala Ditemukan *'), findsNothing);
      expect(find.text('Tingkat Urgensi *'), findsNothing);

      await tester.tap(find.text('Beroperasi Normal'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Rusak / Tidak Beroperasi').last);
      await tester.pumpAndSettle();

      expect(find.text('Komponen / Kendala Ditemukan *'), findsOneWidget);
      expect(find.text('Tingkat Urgensi *'), findsOneWidget);
      expect(find.text('Pilih komponen / kendala'), findsOneWidget);
      expect(find.text('Pilih tingkat urgensi'), findsOneWidget);
    });

    testWidgets('DetailPage shows Hapus & Ubah Laporan only when pending/new', (
      tester,
    ) async {
      final demoDs = JagaIncineratorDemoDataSourceImpl(
        simulatedDelay: Duration.zero,
      );
      final repo = JagaIncineratorRepositoryImpl(remoteDataSource: demoDs);

      // ID 105 is pending -> action bar visible
      final pendingBloc = JagaIncineratorDetailBloc(
        getReportDetail: GetIncineratorReportDetailUseCase(repo),
        deleteReport: DeleteIncineratorReportUseCase(repo),
      )..add(const FetchIncineratorReportDetailEvent(105));
      addTearDown(pendingBloc.close);

      await tester.pumpWidget(
        _wrapApp(
          BlocProvider.value(
            value: pendingBloc,
            child: const JagaIncineratorDetailPage(reportId: 105),
          ),
        ),
      );
      await tester.pumpAndSettle();
      expect(find.text('Hapus'), findsOneWidget);
      expect(find.text('Ubah Laporan'), findsOneWidget);
      expect(find.text('Perkembangan Status Laporan'), findsOneWidget);

      // ID 104 is in_progress -> action bar hidden
      final inProgressBloc = JagaIncineratorDetailBloc(
        getReportDetail: GetIncineratorReportDetailUseCase(repo),
        deleteReport: DeleteIncineratorReportUseCase(repo),
      )..add(const FetchIncineratorReportDetailEvent(104));
      addTearDown(inProgressBloc.close);

      await tester.pumpWidget(
        _wrapApp(
          BlocProvider.value(
            value: inProgressBloc,
            child: const JagaIncineratorDetailPage(reportId: 104),
          ),
        ),
      );
      await tester.pumpAndSettle();
      expect(find.text('Hapus'), findsNothing);
      expect(find.text('Ubah Laporan'), findsNothing);
      expect(find.text('+1 Poin'), findsOneWidget);
    });
  });
}
