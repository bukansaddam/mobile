import 'package:akar/core/errors/failures.dart';
import 'package:akar/features/linmas/mijel/domain/entities/mijel_deposit_entity.dart';
import 'package:akar/features/linmas/mijel/domain/repositories/mijel_repository.dart';

class GetMijelDepositsUseCase {
  final MijelRepository _repository;

  const GetMijelDepositsUseCase(this._repository);

  Future<Either<Failure, MijelPaginatedDepositsEntity>> call({
    int page = 1,
    int perPage = 10,
    MijelSortBy sortBy = MijelSortBy.date,
    MijelSortDirection sortDirection = MijelSortDirection.desc,
    int? locationId,
    String? dateFrom,
    String? dateTo,
  }) {
    return _repository.getMyDeposits(
      page: page,
      perPage: perPage,
      sortBy: sortBy,
      sortDirection: sortDirection,
      locationId: locationId,
      dateFrom: dateFrom,
      dateTo: dateTo,
    );
  }
}
