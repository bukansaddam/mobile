import 'dart:async';

import 'package:akar/core/errors/failures.dart';
import 'package:akar/core/offline/offline_queue_item.dart';
import 'package:akar/core/offline/offline_queue_local_datasource.dart';
import 'package:akar/core/offline/offline_sync_coordinator.dart';
import 'package:akar/core/theme/app_theme.dart';
import 'package:akar/core/widgets/state_views.dart';
import 'package:akar/features/auth/domain/entities/auth_entity.dart';
import 'package:akar/features/auth/presentation/bloc/auth_bloc/auth_bloc.dart';
import 'package:akar/features/bansos/domain/entities/bansos_entities.dart';
import 'package:akar/features/bansos/domain/repositories/bansos_repository.dart';
import 'package:akar/features/bansos/domain/usecases/bansos_usecases.dart';
import 'package:akar/features/bansos/presentation/bloc/bansos_bloc/bansos_bloc.dart';
import 'package:akar/features/bansos/presentation/pages/bansos_detail_page.dart';
import 'package:akar/features/bansos/presentation/pages/bansos_list_page.dart';
import 'package:akar/features/bansos/presentation/pages/bansos_report_form_page.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

class _StubAuthBloc extends Bloc<AuthEvent, AuthState> implements AuthBloc {
  _StubAuthBloc(UserEntity user)
      : super(AuthAuthenticated(user: user, token: 'tok'));

  @override
  void noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

class _TestBansosRepo implements BansosRepository {
  Either<Failure, BansosPaginatedProgramsEntity> programsResult =
      const Right(
        BansosPaginatedProgramsEntity(
          items: [],
          currentPage: 1,
          lastPage: 1,
          total: 0,
        ),
      );
  Either<Failure, BansosProgramEntity> detailResult = const Right(
    BansosProgramEntity(
      id: 101,
      title: 'Paket Sembako Tahap 1',
      category: 'Sembako',
      description: 'Desc',
      organizer: 'Kel. Sukajadi',
      region: 'Kel. Sukajadi',
      status: BansosProgramStatus.active,
      myReceiptStatus: BansosReceiptStatus.notReported,
    ),
  );
  bool hangPrograms = false;

  @override
  void cancelPending() {}

  @override
  Future<Either<Failure, void>> deleteReceipt(int receiptId) async =>
      const Right(null);

  @override
  Future<Either<Failure, BansosProgramEntity>> getProgramDetail(
    int programId,
  ) async => detailResult;

  @override
  Future<Either<Failure, BansosPaginatedProgramsEntity>> getPrograms({
    required String userId,
    int page = 1,
    int perPage = 15,
    String? search,
    BansosReceiptStatus? reportStatus,
    BansosProgramStatus? programStatus,
    String sortBy = 'latest',
  }) async {
    if (hangPrograms) {
      await Completer<void>().future;
    }
    return programsResult;
  }

  @override
  Future<Either<Failure, List<BansosGiverOptionEntity>>> searchGivers({
    required bool isOfficer,
    int? programId,
    BansosGiverTier? tier,
    String query = '',
  }) async => const Right([]);

  @override
  Future<Either<Failure, BansosReceiptEntity>> submitReceipt({
    required int programId,
    required List<String> attachmentPaths,
    required String receivedDate,
    required String capturedAt,
    required BansosGiverTier giverTier,
    int? giverId,
    String? giverCode,
    required String giverName,
    String? notes,
    double? latitude,
    double? longitude,
    String? idempotencyKey,
  }) async => throw UnimplementedError();

  @override
  Future<Either<Failure, BansosReceiptEntity>> updateReceipt({
    required int receiptId,
    List<String> newAttachmentPaths = const [],
    List<int> removedAttachmentIds = const [],
    required String receivedDate,
    required BansosGiverTier giverTier,
    int? giverId,
    String? giverCode,
    required String giverName,
    String? notes,
    double? latitude,
    double? longitude,
  }) async => throw UnimplementedError();
}

class _TestQueueDs extends OfflineQueueLocalDatasource {
  @override
  Future<List<OfflineQueueItem>> getPending(String userId) async => const [];
}

class _TestSyncCoord extends OfflineSyncCoordinator {
  _TestSyncCoord(OfflineQueueLocalDatasource ds)
      : super(queueDatasource: ds, currentUserIdResolver: () => '1');
}

BansosBloc _makeBloc(_TestBansosRepo repo) {
  final q = _TestQueueDs();
  return BansosBloc(
    getProgramsUsecase: GetBansosProgramsUsecase(repo),
    getProgramDetailUsecase: GetBansosProgramDetailUsecase(repo),
    searchGiversUsecase: SearchBansosGiversUsecase(repo),
    submitReceiptUsecase: SubmitBansosReceiptUsecase(repo),
    updateReceiptUsecase: UpdateBansosReceiptUsecase(repo),
    deleteReceiptUsecase: DeleteBansosReceiptUsecase(repo),
    queueDatasource: q,
    syncCoordinator: _TestSyncCoord(q),
  );
}

Widget _wrap({
  required Widget child,
  required BansosBloc bansosBloc,
  required UserEntity user,
}) {
  return MultiBlocProvider(
    providers: [
      BlocProvider<AuthBloc>.value(value: _StubAuthBloc(user)),
      BlocProvider<BansosBloc>.value(value: bansosBloc),
    ],
    child: MaterialApp(theme: AppTheme.lightTheme, home: child),
  );
}

void main() {
  const memberUser = UserEntity(id: 7, name: 'Warga', role: 'member');

  group('BansosListPage', () {
    testWidgets('renders Search + Filter button and opens Filter sheet', (
      tester,
    ) async {
      final repo = _TestBansosRepo()
        ..programsResult = const Right(
          BansosPaginatedProgramsEntity(
            items: [
              BansosProgramEntity(
                id: 101,
                title: 'Paket Sembako Tahap 1',
                category: 'Sembako',
                description: 'Desc',
                organizer: 'Kel. Sukajadi',
                region: 'Kel. Sukajadi',
                status: BansosProgramStatus.active,
                myReceiptStatus: BansosReceiptStatus.notReported,
              ),
            ],
            currentPage: 1,
            lastPage: 1,
            total: 1,
          ),
        );
      final bloc = _makeBloc(repo);
      addTearDown(bloc.close);

      await tester.pumpWidget(
        _wrap(child: const BansosListPage(), bansosBloc: bloc, user: memberUser),
      );
      await tester.pumpAndSettle();

      expect(find.text('Bantuan Sosial'), findsOneWidget);
      expect(find.text('Paket Sembako Tahap 1'), findsOneWidget);
      final filterBtn = find.byKey(const Key('bansos_filter_button'));
      expect(filterBtn, findsOneWidget);

      await tester.tap(filterBtn);
      await tester.pumpAndSettle();
      expect(find.text('Filter & Urutkan'), findsOneWidget);
    });

    testWidgets('renders EmptyStateView without FAB when empty', (tester) async {
      final repo = _TestBansosRepo();
      final bloc = _makeBloc(repo);
      addTearDown(bloc.close);

      await tester.pumpWidget(
        _wrap(child: const BansosListPage(), bansosBloc: bloc, user: memberUser),
      );
      await tester.pumpAndSettle();

      expect(find.byType(EmptyStateView), findsOneWidget);
      expect(find.byType(FloatingActionButton), findsNothing);
    });

    testWidgets('renders ErrorStateView with Coba Lagi on failure', (
      tester,
    ) async {
      final repo = _TestBansosRepo()
        ..programsResult = const Left(ServerFailure('Server error'));
      final bloc = _makeBloc(repo);
      addTearDown(bloc.close);

      await tester.pumpWidget(
        _wrap(child: const BansosListPage(), bansosBloc: bloc, user: memberUser),
      );
      await tester.pumpAndSettle();

      expect(find.byType(ErrorStateView), findsOneWidget);
      expect(find.text('Coba Lagi'), findsOneWidget);
    });
  });

  group('BansosDetailPage', () {
    testWidgets('rejected + active shows Alasan Penolakan & Kirim Ulang Laporan', (
      tester,
    ) async {
      final repo = _TestBansosRepo()
        ..detailResult = Right(
          BansosProgramEntity(
            id: 103,
            title: 'Bantuan Beras',
            category: 'Pangan',
            description: 'Desc',
            organizer: 'Kel. Sukajadi',
            region: 'Kel. Sukajadi',
            status: BansosProgramStatus.active,
            myReceiptStatus: BansosReceiptStatus.rejected,
            myReport: BansosReceiptEntity(
              id: 502,
              programId: 103,
              status: BansosReceiptStatus.rejected,
              rejectionReason: 'Foto kurang jelas',
              receivedDate: DateTime(2026, 12, 6),
              giverTier: BansosGiverTier.linmas,
              giverName: 'Agus Setiawan',
            ),
          ),
        );
      final bloc = _makeBloc(repo);
      addTearDown(bloc.close);

      await tester.pumpWidget(
        _wrap(
          child: const BansosDetailPage(programId: 103),
          bansosBloc: bloc,
          user: memberUser,
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('Alasan Penolakan'), findsOneWidget);
      expect(find.text('Foto kurang jelas'), findsOneWidget);
      expect(find.text('Kirim Ulang Laporan'), findsOneWidget);
    });

    testWidgets('pending + active shows text-only Hapus & Ubah Laporan and opens AppDialogs', (
      tester,
    ) async {
      final repo = _TestBansosRepo()
        ..detailResult = Right(
          BansosProgramEntity(
            id: 102,
            title: 'Bantuan Kesehatan',
            category: 'Kesehatan',
            description: 'Desc',
            organizer: 'DPC Bandung',
            region: 'Bandung',
            status: BansosProgramStatus.active,
            myReceiptStatus: BansosReceiptStatus.pending,
            myReport: BansosReceiptEntity(
              id: 501,
              programId: 102,
              status: BansosReceiptStatus.pending,
              receivedDate: DateTime(2026, 12, 5),
              giverTier: BansosGiverTier.dpc,
              giverName: 'DPC Kota Bandung',
            ),
          ),
        );
      final bloc = _makeBloc(repo);
      addTearDown(bloc.close);

      await tester.pumpWidget(
        _wrap(
          child: const BansosDetailPage(programId: 102),
          bansosBloc: bloc,
          user: memberUser,
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('Hapus'), findsOneWidget);
      expect(find.text('Ubah Laporan'), findsOneWidget);

      await tester.tap(find.text('Hapus'));
      await tester.pumpAndSettle();
      expect(find.text('Hapus Laporan Penerimaan?'), findsOneWidget);
    });

    testWidgets('closed program hides edit and delete buttons', (tester) async {
      final repo = _TestBansosRepo()
        ..detailResult = Right(
          BansosProgramEntity(
            id: 104,
            title: 'Bantuan Banjir',
            category: 'Darurat',
            description: 'Desc',
            organizer: 'DPD Jabar',
            region: 'Jawa Barat',
            status: BansosProgramStatus.closed,
            myReceiptStatus: BansosReceiptStatus.pending,
            myReport: BansosReceiptEntity(
              id: 503,
              programId: 104,
              status: BansosReceiptStatus.pending,
              receivedDate: DateTime(2026, 11, 2),
              giverTier: BansosGiverTier.dpd,
              giverName: 'DPD Jawa Barat',
            ),
          ),
        );
      final bloc = _makeBloc(repo);
      addTearDown(bloc.close);

      await tester.pumpWidget(
        _wrap(
          child: const BansosDetailPage(programId: 104),
          bansosBloc: bloc,
          user: memberUser,
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('Hapus'), findsNothing);
      expect(find.text('Ubah Laporan'), findsNothing);
    });
  });

  group('BansosReportFormPage', () {
    const officerUser = UserEntity(id: 9, name: 'Linmas', role: 'officer');
    const program = BansosProgramEntity(
      id: 101,
      title: 'Paket Sembako Tahap 1',
      category: 'Sembako',
      description: 'Desc',
      organizer: 'Kel. Sukajadi',
      region: 'Kel. Sukajadi',
      status: BansosProgramStatus.active,
      myReceiptStatus: BansosReceiptStatus.notReported,
    );

    testWidgets('member role shows Linmas KTA/name search and manual fallback', (
      tester,
    ) async {
      final repo = _TestBansosRepo();
      final bloc = _makeBloc(repo);
      addTearDown(bloc.close);

      await tester.pumpWidget(
        _wrap(
          child: const BansosReportFormPage(program: program),
          bansosBloc: bloc,
          user: memberUser,
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('Pemberi Bansos (Anggota Linmas)'), findsOneWidget);
      expect(find.text('Input Manual'), findsOneWidget);
      expect(find.byType(DropdownButtonFormField<BansosGiverTier>), findsNothing);
    });

    testWidgets('officer role shows Dropdown Tingkatan Pemberi and switches Lainnya to manual', (
      tester,
    ) async {
      final repo = _TestBansosRepo();
      final bloc = _makeBloc(repo);
      addTearDown(bloc.close);

      await tester.pumpWidget(
        _wrap(
          child: const BansosReportFormPage(program: program),
          bansosBloc: bloc,
          user: officerUser,
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('Tingkatan Pemberi'), findsOneWidget);
      final dropdown = find.byType(DropdownButtonFormField<BansosGiverTier>);
      expect(dropdown, findsOneWidget);

      await tester.tap(dropdown);
      await tester.pumpAndSettle();
      await tester.tap(find.text('Lainnya (Input Manual)').last);
      await tester.pumpAndSettle();

      expect(find.text('Nama Pemberi (Lainnya)'), findsOneWidget);
    });

    testWidgets('resubmit mode prefills giver & notes but requires new attachment', (
      tester,
    ) async {
      final repo = _TestBansosRepo();
      final bloc = _makeBloc(repo);
      addTearDown(bloc.close);

      final rejected = BansosReceiptEntity(
        id: 502,
        programId: 101,
        status: BansosReceiptStatus.rejected,
        rejectionReason: 'Foto buram',
        receivedDate: DateTime(2026, 12, 6),
        giverTier: BansosGiverTier.linmas,
        giverId: 128,
        giverCode: 'AKAR-000128',
        giverName: 'Agus Setiawan',
        notes: 'Catatan lama',
      );

      await tester.pumpWidget(
        _wrap(
          child: BansosReportFormPage(
            program: program,
            existingReceipt: rejected,
            isResubmit: true,
          ),
          bansosBloc: bloc,
          user: memberUser,
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('Agus Setiawan'), findsOneWidget);
      expect(find.text('Catatan lama'), findsOneWidget);

      await tester.tap(find.text('Kirim Laporan Terima'));
      await tester.pumpAndSettle();

      expect(
        find.text('Wajib menyertakan minimal 1 foto atau video bukti penerimaan.'),
        findsOneWidget,
      );
    });
  });
}
