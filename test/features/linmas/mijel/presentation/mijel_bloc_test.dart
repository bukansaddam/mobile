import 'package:akar/core/errors/failures.dart';
import 'package:akar/core/offline/offline_queue_item.dart';
import 'package:akar/features/linmas/mijel/domain/entities/mijel_deposit_entity.dart';
import 'package:akar/features/linmas/mijel/domain/entities/mijel_location_entity.dart';
import 'package:akar/features/linmas/mijel/domain/usecases/create_mijel_deposit_usecase.dart';
import 'package:akar/features/linmas/mijel/domain/usecases/delete_mijel_deposit_usecase.dart';
import 'package:akar/features/linmas/mijel/domain/usecases/get_mijel_deposits_usecase.dart';
import 'package:akar/features/linmas/mijel/domain/usecases/get_mijel_locations_usecase.dart';
import 'package:akar/features/linmas/mijel/domain/usecases/update_mijel_deposit_usecase.dart';
import 'package:akar/features/linmas/mijel/presentation/bloc/mijel_bloc/mijel_bloc.dart';
import 'package:flutter_test/flutter_test.dart';

import '../helpers/fake_mijel_dependencies.dart';

void main() {
  late FakeMijelRepository repo;
  late FakeMijelOfflineQueue offlineQueue;
  late FakeMijelAuthLocalDataSource authLocal;
  late MijelBloc bloc;

  setUp(() {
    repo = FakeMijelRepository();
    offlineQueue = FakeMijelOfflineQueue();
    authLocal = FakeMijelAuthLocalDataSource();
    bloc = MijelBloc(
      getDepositsUseCase: GetMijelDepositsUseCase(repo),
      getLocationsUseCase: GetMijelLocationsUseCase(repo),
      createDepositUseCase: CreateMijelDepositUseCase(repo),
      updateDepositUseCase: UpdateMijelDepositUseCase(repo),
      deleteDepositUseCase: DeleteMijelDepositUseCase(repo),
      offlineQueue: offlineQueue,
      authLocalDatasource: authLocal,
      positionFetcher: () async => null,
    );
  });

  tearDown(() async {
    await bloc.close();
  });

  test('FetchMijelDepositsEvent loads summary and items, then LoadMore appends page 2 and preserves items on page 2 failure', () async {
    repo.onGetMyDeposits = ({
      required int page,
      required int perPage,
      required MijelSortBy sortBy,
      required MijelSortDirection sortDirection,
      int? locationId,
      String? dateFrom,
      String? dateTo,
    }) async {
      if (page == 1) {
        return Right(
          MijelPaginatedDepositsEntity(
            items: [sampleDeposit(id: 1)],
            summary: const MijelSummaryEntity(
              totalDeposits: 2,
              totalVolumeLiter: 20.5,
              totalValue: 123000,
              pricePerLiter: 6000,
            ),
            total: 2,
            currentPage: 1,
            perPage: 1,
            lastPage: 2,
          ),
        );
      }
      return const Left(NetworkFailure('Koneksi terputus saat memuat halaman 2'));
    };

    bloc.add(const FetchMijelDepositsEvent());
    await Future<void>.delayed(const Duration(milliseconds: 30));

    expect(bloc.state.listStatus, MijelListStatus.loaded);
    expect(bloc.state.deposits, hasLength(1));
    expect(bloc.state.summary.totalDeposits, 2);
    expect(bloc.state.hasNextPage, isTrue);

    bloc.add(const LoadMoreMijelDepositsEvent());
    await Future<void>.delayed(const Duration(milliseconds: 30));

    expect(bloc.state.deposits, hasLength(1));
    expect(bloc.state.loadMoreErrorMessage, contains('Koneksi terputus'));
  });

  test('resolvePricePerLiter prioritizes location price, then defaultPricePerLiter, then summary, else null', () {
    const locWithOverride = MijelLocationEntity(
      id: 2,
      name: 'Titik 2',
      address: 'Alamat',
      pricePerLiter: 6500,
    );
    const locNoOverride = MijelLocationEntity(
      id: 1,
      name: 'Titik 1',
      address: 'Alamat',
    );

    const stateEmpty = MijelState();
    expect(stateEmpty.resolvePricePerLiter(locNoOverride), isNull);
    expect(stateEmpty.resolvePricePerLiter(locWithOverride), 6500.0);

    const stateDefault = MijelState(defaultPricePerLiter: 6000.0);
    expect(stateDefault.resolvePricePerLiter(locNoOverride), 6000.0);
    expect(stateDefault.resolvePricePerLiter(locWithOverride), 6500.0);
  });

  test('CreateMijelDepositEvent enqueues offline item on NetworkFailure', () async {
    repo.nextCreateResult = const Left(NetworkFailure('Tidak ada internet'));

    bloc.add(
      const CreateMijelDepositEvent(
        locationId: 1,
        locationName: 'Titik Kumpul RW 04',
        volumeLiter: 12.5,
        reportDate: '2026-12-08',
        notes: '2 jerigen',
      ),
    );
    await Future<void>.delayed(const Duration(milliseconds: 30));

    expect(bloc.state.actionStatus, MijelActionStatus.queuedOffline);
    expect(offlineQueue.enqueued, hasLength(1));
    expect(offlineQueue.enqueued.first.featureType, OfflineFeatureType.mijel);
    expect(offlineQueue.enqueued.first.payload['location_id'], 1);
  });

  test('CreateMijelDepositEvent preserves 422 fieldErrors in state', () async {
    repo.nextCreateResult = const Left(
      ValidationFailure(
        'Data tidak valid',
        statusCode: 422,
        fieldErrors: {
          'volume_liter': ['Volume minimal 0,1 liter.'],
        },
      ),
    );

    bloc.add(
      const CreateMijelDepositEvent(
        locationId: 1,
        locationName: 'Titik Kumpul RW 04',
        volumeLiter: 0.05,
        reportDate: '2026-12-08',
      ),
    );
    await Future<void>.delayed(const Duration(milliseconds: 30));

    expect(bloc.state.actionStatus, MijelActionStatus.failure);
    expect(bloc.state.fieldErrors['volume_liter'], ['Volume minimal 0,1 liter.']);
  });

  test('DeleteMijelDepositEvent on 409 Conflict sets conflict flag and triggers list refresh', () async {
    repo.nextDepositsResult = Right(
      MijelPaginatedDepositsEntity(
        items: [sampleDeposit(id: 41)],
        total: 1,
      ),
    );
    repo.nextDeleteResult = const Left(
      ServerFailure('Setoran sudah diverifikasi.', statusCode: 409),
    );

    bloc.add(const DeleteMijelDepositEvent(41));
    await Future<void>.delayed(const Duration(milliseconds: 30));

    expect(bloc.state.actionStatus, MijelActionStatus.failure);
    expect(bloc.state.lastConflictDetected, isTrue);
    expect(repo.getDepositsCalls, 1);
  });

  test('FetchMijelAnalisisEvent updates analisisSummary without mutating list filter or deposits', () async {
    repo.onGetMyDeposits = ({
      required int page,
      required int perPage,
      required MijelSortBy sortBy,
      required MijelSortDirection sortDirection,
      int? locationId,
      String? dateFrom,
      String? dateTo,
    }) async {
      if (dateFrom != null) {
        return const Right(
          MijelPaginatedDepositsEntity(
            summary: MijelSummaryEntity(
              totalDeposits: 3,
              totalVolumeLiter: 30.0,
              totalValue: 180000,
            ),
          ),
        );
      }
      return Right(
        MijelPaginatedDepositsEntity(
          items: [sampleDeposit(id: 1)],
          summary: const MijelSummaryEntity(
            totalDeposits: 4,
            totalVolumeLiter: 48.5,
            totalValue: 291000,
          ),
          total: 4,
        ),
      );
    };

    bloc.add(
      const ApplyMijelFilterEvent(
        locationId: 1,
        locationName: 'Titik Kumpul RW 04',
      ),
    );
    await Future<void>.delayed(const Duration(milliseconds: 30));

    bloc.add(
      FetchMijelAnalisisEvent(
        dateFrom: DateTime(2026, 12, 2),
        dateTo: DateTime(2026, 12, 8),
      ),
    );
    await Future<void>.delayed(const Duration(milliseconds: 30));

    expect(bloc.state.analisisSummary.totalDeposits, 3);
    expect(bloc.state.analisisSummary.totalVolumeLiter, 30.0);
    expect(bloc.state.selectedLocationId, 1);
    expect(bloc.state.deposits, hasLength(1));
    expect(repo.lastDateFrom, '2026-12-02');
    expect(repo.lastDateTo, '2026-12-08');
  });
}
