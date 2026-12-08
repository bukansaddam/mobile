import 'dart:io';

import 'package:akar/core/errors/failures.dart';
import 'package:akar/core/theme/app_theme.dart';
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
import 'package:akar/features/linmas/jaga_budidaya_ikan/presentation/pages/jaga_budidaya_ikan_detail_page.dart';
import 'package:akar/features/linmas/jaga_budidaya_ikan/presentation/pages/jaga_budidaya_ikan_form_page.dart';
import 'package:akar/features/linmas/jaga_budidaya_ikan/presentation/pages/jaga_budidaya_ikan_list_page.dart';
import 'package:akar/features/linmas/jaga_budidaya_ikan/presentation/widgets/budidaya_ikan_summary_card.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

class _WidgetTestRepo implements JagaBudidayaIkanRepository {
  bool returnEmptyList = false;
  BudidayaIkanReportEntity? detailOverride;
  BudidayaIkanReportSubmissionParams? lastSubmitted;

  final List<BudidayaIkanSiteEntity> sites = const [
    BudidayaIkanSiteEntity(
      id: 1,
      code: 'BDI-BDG-001',
      name: 'Kolam Bioflok Pokdakan Karya',
      address: 'Jl. Melati Raya No. 14',
      districtId: '327311',
      districtName: 'Cibeunying Kidul',
      villageName: 'Sukamaju',
      latitude: -6.891234,
      longitude: 107.634567,
      defaultFishType: BudidayaIkanFishType.nila,
      defaultStage: BudidayaIkanStage.harvest,
    ),
    BudidayaIkanSiteEntity(
      id: 2,
      code: 'BDI-BDG-002',
      name: 'Kolam Terpal Tanpa Default',
      address: 'Jl. Dago No. 8',
      districtId: '327308',
      districtName: 'Coblong',
      villageName: 'Dago',
      latitude: -6.8764,
      longitude: 107.6151,
    ),
  ];

  late final BudidayaIkanReportEntity pendingReport = BudidayaIkanReportEntity(
    id: 103,
    ticketNumber: 'BDI-2026-103',
    siteId: 1,
    siteCode: 'BDI-BDG-001',
    siteName: 'Kolam Bioflok Pokdakan Karya',
    isUnregisteredSite: false,
    districtId: '327311',
    districtName: 'Cibeunying Kidul',
    villageName: 'Sukamaju',
    regencyName: 'Kota Bandung',
    address: 'Jl. Melati Raya No. 14',
    latitude: -6.891234,
    longitude: 107.634567,
    fishType: BudidayaIkanFishType.nila,
    cultivationStage: BudidayaIkanStage.harvest,
    conditionStatus: BudidayaIkanConditionStatus.normal,
    title: 'Pengecekan rutin siap panen',
    description: 'Air jernih dan ikan aktif makan.',
    status: BudidayaIkanReportStatus.pending,
    statusCode: 'pending',
    statusLabel: 'Menunggu Verifikasi',
    createdAt: DateTime(2026, 12, 8, 9, 0),
    updatedAt: DateTime(2026, 12, 8, 9, 0),
  );

  late final BudidayaIkanReportEntity lockedReport = BudidayaIkanReportEntity(
    id: 104,
    ticketNumber: 'BDI-2026-104',
    siteId: 1,
    siteCode: 'BDI-BDG-001',
    siteName: 'Kolam Bioflok Pokdakan Karya',
    isUnregisteredSite: false,
    districtId: '327311',
    districtName: 'Cibeunying Kidul',
    villageName: 'Sukamaju',
    regencyName: 'Kota Bandung',
    address: 'Jl. Melati Raya No. 14',
    latitude: -6.891234,
    longitude: 107.634567,
    fishType: BudidayaIkanFishType.lele,
    cultivationStage: BudidayaIkanStage.growOut,
    conditionStatus: BudidayaIkanConditionStatus.critical,
    urgencyLevel: BudidayaIkanUrgencyLevel.high,
    issueTags: const [BudidayaIkanIssueTag.waterQuality],
    title: 'Aerator mati & air keruh',
    description: 'Pompa aerator mati sejak malam.',
    status: BudidayaIkanReportStatus.inProgress,
    statusCode: 'in_progress',
    statusLabel: 'Diproses',
    adminNotes: 'Penyuluh dijadwalkan survei besok pagi.',
    pointsAwarded: 1,
    createdAt: DateTime(2026, 12, 8, 9, 0),
    updatedAt: DateTime(2026, 12, 8, 11, 0),
  );

  @override
  Future<Either<Failure, List<BudidayaIkanSiteEntity>>> getSites({
    String? search,
    String? provinceId,
    String? regencyId,
    String? districtId,
    double? lat,
    double? lng,
  }) async => Right(sites);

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
    if (returnEmptyList) {
      return const Right(
        BudidayaIkanReportPageEntity(
          summary: BudidayaIkanSummaryEntity(),
          items: [],
          currentPage: 1,
          lastPage: 1,
          perPage: 10,
          total: 0,
        ),
      );
    }
    return Right(
      BudidayaIkanReportPageEntity(
        summary: const BudidayaIkanSummaryEntity(
          totalReports: 2,
          normalCount: 1,
          criticalCount: 1,
          verifiedCount: 1,
        ),
        items: [lockedReport, pendingReport],
        currentPage: 1,
        lastPage: 1,
        perPage: 10,
        total: 2,
      ),
    );
  }

  @override
  Future<Either<Failure, BudidayaIkanReportEntity>> getReportDetail(
    int id,
  ) async => Right(detailOverride ?? lockedReport);

  @override
  Future<Either<Failure, BudidayaIkanReportEntity>> createReport(
    BudidayaIkanReportSubmissionParams params,
  ) async {
    lastSubmitted = params;
    return Right(pendingReport);
  }

  @override
  Future<Either<Failure, BudidayaIkanReportEntity>> updateReport({
    required int id,
    required BudidayaIkanReportSubmissionParams params,
  }) async {
    lastSubmitted = params;
    return Right(pendingReport);
  }

  @override
  Future<Either<Failure, void>> deleteReport(int id) async => const Right(null);

  @override
  void cancelPending() {}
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
  group('JagaBudidayaIkan Pages', () {
    testWidgets('ListPage hides FAB on empty state and shows summary + cards when loaded', (
      tester,
    ) async {
      final repo = _WidgetTestRepo()..returnEmptyList = true;
      final emptyBloc = JagaBudidayaIkanListBloc(
        getMyReports: GetMyBudidayaIkanReportsUseCase(repo),
      )..add(const FetchBudidayaIkanReportsEvent());
      addTearDown(emptyBloc.close);

      await tester.pumpWidget(
        _wrapApp(
          BlocProvider.value(
            value: emptyBloc,
            child: const JagaBudidayaIkanListPage(),
          ),
        ),
      );
      await tester.pumpAndSettle();
      expect(find.byType(FloatingActionButton), findsNothing);

      repo.returnEmptyList = false;
      final loadedBloc = JagaBudidayaIkanListBloc(
        getMyReports: GetMyBudidayaIkanReportsUseCase(repo),
      )..add(const FetchBudidayaIkanReportsEvent());
      addTearDown(loadedBloc.close);

      await tester.binding.setSurfaceSize(const Size(320, 640));
      addTearDown(() => tester.binding.setSurfaceSize(null));

      await tester.pumpWidget(
        _wrapApp(
          BlocProvider.value(
            value: loadedBloc,
            child: const JagaBudidayaIkanListPage(),
          ),
          size: const Size(320, 640),
          textScale: 1.3,
        ),
      );
      await tester.pumpAndSettle();
      expect(find.byType(BudidayaIkanSummaryCard), findsOneWidget);
      expect(find.text('Ringkasan Kondisi Budidaya Ikan'), findsOneWidget);
      expect(find.text('Kolam Bioflok Pokdakan Karya'), findsWidgets);
      expect(find.text('Buat Laporan'), findsOneWidget);
      final summaryTop = tester
          .getTopLeft(find.byType(BudidayaIkanSummaryCard))
          .dy;
      final searchTop = tester.getTopLeft(find.byType(TextField)).dy;
      expect(summaryTop, lessThan(searchTop));
      expect(tester.takeException(), isNull);

      await tester.pumpWidget(
        _wrapApp(
          BlocProvider.value(
            value: loadedBloc,
            child: const JagaBudidayaIkanListPage(),
          ),
          themeMode: ThemeMode.dark,
          size: const Size(320, 640),
          textScale: 1.3,
        ),
      );
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
    });

    testWidgets(
      'FormPage auto-prefills fishType/stage from site, clears conditional fields on reset to normal, and hides raw lat/lng',
      (tester) async {
        final tempFile = File('${Directory.systemTemp.path}/bdi_test.jpg')
          ..writeAsBytesSync([0xFF, 0xD8, 0xFF]);
        addTearDown(() {
          if (tempFile.existsSync()) tempFile.deleteSync();
        });

        final repo = _WidgetTestRepo();
        final formBloc = JagaBudidayaIkanFormBloc(
          getSites: GetBudidayaIkanSitesUseCase(repo),
          createReport: CreateBudidayaIkanReportUseCase(repo),
          updateReport: UpdateBudidayaIkanReportUseCase(repo),
          positionFetcher: () async => null,
        )..add(const LoadBudidayaIkanSitesEvent(fetchGps: false));
        addTearDown(formBloc.close);

        await tester.pumpWidget(
          _wrapApp(
            BlocProvider.value(
              value: formBloc,
              child: JagaBudidayaIkanFormPage(
                autoFetchLocationOnInit: false,
                pickPhotoOverride: (_) async => tempFile.path,
              ),
            ),
          ),
        );
        await tester.pumpAndSettle();

        // Buka picker & pilih lokasi 1 (punya defaultFishType: nila, defaultStage: harvest)
        await tester.tap(find.text('Pilih lokasi budidaya ikan'));
        await tester.pumpAndSettle();
        await tester.tap(find.text('Kolam Bioflok Pokdakan Karya'));
        await tester.pumpAndSettle();

        expect(find.text('Ikan Nila'), findsOneWidget);
        expect(find.text('Siap Panen / Panen'), findsOneWidget);
        // Pastikan tidak ada angka lat/lng tampil di UI
        expect(find.textContaining('-6.891'), findsNothing);
        expect(find.textContaining('107.634'), findsNothing);

        // Pilih kondisi Bermasalah -> muncul field kondisional
        await tester.ensureVisible(find.text('Berjalan Normal'));
        await tester.tap(find.text('Berjalan Normal'));
        await tester.pumpAndSettle();
        await tester.tap(find.text('Bermasalah / Gangguan Berat').last);
        await tester.pumpAndSettle();
        expect(find.text('Kendala Ditemukan *'), findsOneWidget);
        expect(find.text('Tingkat Urgensi *'), findsOneWidget);

        // Pilih 1 kendala & urgensi, lalu ubah kembali ke Berjalan Normal
        await tester.ensureVisible(find.text('Pilih kendala yang ditemukan'));
        await tester.tap(find.text('Pilih kendala yang ditemukan'));
        await tester.pumpAndSettle();
        await tester.tap(find.text('Kualitas Air / Keruh'));
        await tester.pumpAndSettle();
        await tester.tap(find.text('Pilih (1)'));
        await tester.pumpAndSettle();

        await tester.ensureVisible(find.text('Bermasalah / Gangguan Berat'));
        await tester.tap(find.text('Bermasalah / Gangguan Berat'));
        await tester.pumpAndSettle();
        await tester.tap(find.text('Berjalan Normal').last);
        await tester.pumpAndSettle();
        expect(find.text('Kendala Ditemukan *'), findsNothing);

        // Isi judul, catatan, foto lalu kirim -> pastikan issueTags & urgencyLevel kosong
        await tester.ensureVisible(
          find.widgetWithText(TextField, 'Ringkasan kondisi kolam budidaya'),
        );
        await tester.enterText(
          find.widgetWithText(TextField, 'Ringkasan kondisi kolam budidaya'),
          'Pengecekan kolam nila normal',
        );
        await tester.ensureVisible(
          find.widgetWithText(
            TextField,
            'Jelaskan kondisi kolam, perkembangan ikan, atau kendala yang ditemukan...',
          ),
        );
        await tester.enterText(
          find.widgetWithText(
            TextField,
            'Jelaskan kondisi kolam, perkembangan ikan, atau kendala yang ditemukan...',
          ),
          'Air kolam bersih dan ikan nila aktif makan.',
        );
        await tester.ensureVisible(find.text('Ambil Foto'));
        await tester.tap(find.text('Ambil Foto'));
        await tester.pumpAndSettle();

        await tester.ensureVisible(find.text('Kirim Laporan'));
        await tester.tap(find.text('Kirim Laporan'));
        await tester.pumpAndSettle();
        await tester.tap(find.text('Ya, Kirim'));
        await tester.pumpAndSettle();

        expect(repo.lastSubmitted, isNotNull);
        expect(repo.lastSubmitted!.fishType, BudidayaIkanFishType.nila);
        expect(
          repo.lastSubmitted!.cultivationStage,
          BudidayaIkanStage.harvest,
        );
        expect(repo.lastSubmitted!.issueTags, isEmpty);
        expect(repo.lastSubmitted!.urgencyLevel, isNull);
      },
    );

    testWidgets(
      'DetailPage hides raw lat/lng, shows fishType & stage, and toggles sticky actions by status',
      (tester) async {
        final repo = _WidgetTestRepo();
        final lockedBloc = JagaBudidayaIkanDetailBloc(
          getReportDetail: GetBudidayaIkanReportDetailUseCase(repo),
          deleteReport: DeleteBudidayaIkanReportUseCase(repo),
        )..add(const FetchBudidayaIkanReportDetailEvent(104));
        addTearDown(lockedBloc.close);

        await tester.pumpWidget(
          _wrapApp(
            BlocProvider.value(
              value: lockedBloc,
              child: const JagaBudidayaIkanDetailPage(reportId: 104),
            ),
          ),
        );
        await tester.pumpAndSettle();
        expect(find.text('Ikan Lele'), findsOneWidget);
        expect(find.text('Pembesaran'), findsOneWidget);
        expect(find.text('Buka Peta'), findsOneWidget);
        expect(find.textContaining('-6.891'), findsNothing);
        expect(find.text('Ubah Laporan'), findsNothing);
        expect(find.text('Hapus'), findsNothing);

        repo.detailOverride = repo.pendingReport;
        final editableBloc = JagaBudidayaIkanDetailBloc(
          getReportDetail: GetBudidayaIkanReportDetailUseCase(repo),
          deleteReport: DeleteBudidayaIkanReportUseCase(repo),
        )..add(const FetchBudidayaIkanReportDetailEvent(103));
        addTearDown(editableBloc.close);

        await tester.pumpWidget(
          _wrapApp(
            BlocProvider.value(
              value: editableBloc,
              child: const JagaBudidayaIkanDetailPage(reportId: 103),
            ),
          ),
        );
        await tester.pumpAndSettle();
        expect(find.text('Ubah Laporan'), findsOneWidget);
        expect(find.text('Hapus'), findsOneWidget);
      },
    );
  });
}
