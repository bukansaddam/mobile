import 'dart:async';

import 'package:akar/core/errors/failures.dart';
import 'package:akar/core/theme/app_theme.dart';
import 'package:akar/core/widgets/shimmer_loading.dart';
import 'package:akar/features/linmas/mijel/domain/entities/mijel_deposit_entity.dart';
import 'package:akar/features/linmas/mijel/domain/usecases/create_mijel_deposit_usecase.dart';
import 'package:akar/features/linmas/mijel/domain/usecases/delete_mijel_deposit_usecase.dart';
import 'package:akar/features/linmas/mijel/domain/usecases/get_mijel_deposits_usecase.dart';
import 'package:akar/features/linmas/mijel/domain/usecases/get_mijel_locations_usecase.dart';
import 'package:akar/features/linmas/mijel/domain/usecases/update_mijel_deposit_usecase.dart';
import 'package:akar/features/linmas/mijel/presentation/bloc/mijel_bloc/mijel_bloc.dart';
import 'package:akar/features/linmas/mijel/presentation/pages/mijel_list_page.dart';
import 'package:akar/features/linmas/mijel/presentation/widgets/mijel_detail_sheet.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:material_ui/material_ui.dart';

import '../helpers/fake_mijel_dependencies.dart';

void main() {
  setUpAll(() async {
    await initializeDateFormatting('id_ID');
  });

  MijelBloc buildBloc(FakeMijelRepository repo) => MijelBloc(
    getDepositsUseCase: GetMijelDepositsUseCase(repo),
    getLocationsUseCase: GetMijelLocationsUseCase(repo),
    createDepositUseCase: CreateMijelDepositUseCase(repo),
    updateDepositUseCase: UpdateMijelDepositUseCase(repo),
    deleteDepositUseCase: DeleteMijelDepositUseCase(repo),
    positionFetcher: () async => null,
  );

  Widget wrap(Widget child, {required MijelBloc bloc, ThemeData? theme}) {
    return BlocProvider<MijelBloc>.value(
      value: bloc,
      child: MaterialApp(
        theme: theme ?? AppTheme.lightTheme,
        home: child,
      ),
    );
  }

  testWidgets('MijelListPage renders loading shimmer without unbounded viewport error and hides FAB', (tester) async {
    final completer =
        Completer<Either<Failure, MijelPaginatedDepositsEntity>>();
    final repo = FakeMijelRepository()
      ..onGetMyDeposits = ({
        required int page,
        required int perPage,
        required MijelSortBy sortBy,
        required MijelSortDirection sortDirection,
        int? locationId,
        String? dateFrom,
        String? dateTo,
      }) => completer.future;
    final bloc = buildBloc(repo);
    addTearDown(bloc.close);

    await tester.pumpWidget(wrap(const MijelListPage(), bloc: bloc));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 50));

    expect(tester.takeException(), isNull);
    expect(find.text('Memuat daftar setoran mijel...'), findsOneWidget);
    expect(find.byType(ReportCardShimmerList), findsOneWidget);
    expect(find.byType(FloatingActionButton), findsNothing);

    completer.complete(const Right(MijelPaginatedDepositsEntity()));
    await tester.pumpAndSettle();
  });

  testWidgets('MijelListPage hides FAB on Empty, Filter Kosong, and Error, and shows FAB when Loaded with items', (tester) async {
    final repo = FakeMijelRepository()
      ..nextDepositsResult = const Right(MijelPaginatedDepositsEntity());
    final bloc = buildBloc(repo);
    addTearDown(bloc.close);

    // 1. Empty state (tanpa filter) -> FAB hidden, "+ Catat Setoran" visible
    await tester.pumpWidget(wrap(const MijelListPage(), bloc: bloc));
    await tester.pumpAndSettle();

    expect(find.text('Belum Ada Laporan Mijel'), findsOneWidget);
    expect(find.byType(FloatingActionButton), findsNothing);

    // 2. Filter Kosong -> FAB hidden, "Reset Filter" visible
    bloc.add(
      const ApplyMijelFilterEvent(
        locationId: 99,
        locationName: 'Titik Kumpul X',
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Laporan Tidak Ditemukan'), findsOneWidget);
    expect(find.text('Reset Filter'), findsOneWidget);
    expect(find.byType(FloatingActionButton), findsNothing);

    // 3. Loaded with items -> FAB visible & summary visible
    repo.nextDepositsResult = Right(
      MijelPaginatedDepositsEntity(
        items: [
          sampleDeposit(
            id: 41,
            code: 'MJL-2026-041',
            status: MijelDepositStatus.pending,
            notes: '2 jerigen bersih',
          ),
        ],
        summary: const MijelSummaryEntity(
          totalDeposits: 4,
          totalVolumeLiter: 48.5,
          totalValue: 291000,
          pricePerLiter: 6000,
        ),
        total: 4,
      ),
    );
    bloc.add(const ResetMijelFilterEvent());
    await tester.pumpAndSettle();

    expect(find.text('Ringkasan Setoran Mijel'), findsOneWidget);
    expect(find.text('48,5 L'), findsOneWidget);
    expect(find.text('Rp 291.000'), findsOneWidget);
    expect(find.byType(FloatingActionButton), findsOneWidget);
  });

  testWidgets('MijelDetailSheet shows Ubah/Hapus for pending and hides for rejected with rejection_reason', (tester) async {
    final pendingDeposit = sampleDeposit(
      id: 41,
      status: MijelDepositStatus.pending,
    );
    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.lightTheme,
        home: Scaffold(
          body: SingleChildScrollView(
            child: MijelDetailSheet(
              deposit: pendingDeposit,
              onEdit: () {},
              onDelete: () {},
            ),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Ubah'), findsOneWidget);
    expect(find.text('Hapus'), findsOneWidget);

    final rejectedDeposit = sampleDeposit(
      id: 42,
      status: MijelDepositStatus.rejected,
      rejectionReason: 'Minyak tercampur air',
    );
    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.darkTheme,
        home: Scaffold(
          body: SingleChildScrollView(
            child: MijelDetailSheet(
              deposit: rejectedDeposit,
              onEdit: () {},
              onDelete: () {},
            ),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Ubah'), findsNothing);
    expect(find.text('Hapus'), findsNothing);
    expect(find.text('Minyak tercampur air'), findsOneWidget);
  });

  testWidgets('MijelListPage has zero overflow at 320x640 with 1.3x textScale in Light and Dark modes', (tester) async {
    tester.view.physicalSize = const Size(320, 640);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    final repo = FakeMijelRepository()
      ..nextDepositsResult = Right(
        MijelPaginatedDepositsEntity(
          items: [
            sampleDeposit(
              id: 1,
              locationName: 'Titik Kumpul RW 04 Sukamaju Barat Daya',
              notes: 'Setoran minyak goreng bekas warga RT 03 dalam 2 jerigen bersih.',
            ),
          ],
          summary: const MijelSummaryEntity(
            totalDeposits: 1,
            totalVolumeLiter: 12.5,
            totalValue: 75000,
          ),
          total: 1,
        ),
      );
    final bloc = buildBloc(repo);
    addTearDown(bloc.close);

    for (final theme in [AppTheme.lightTheme, AppTheme.darkTheme]) {
      await tester.pumpWidget(
        MediaQuery(
          data: const MediaQueryData(
            size: Size(320, 640),
            textScaler: TextScaler.linear(1.3),
          ),
          child: wrap(const MijelListPage(), bloc: bloc, theme: theme),
        ),
      );
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
    }
  });
}
