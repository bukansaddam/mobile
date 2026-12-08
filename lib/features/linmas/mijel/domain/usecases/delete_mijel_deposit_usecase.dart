import 'package:akar/core/errors/failures.dart';
import 'package:akar/features/linmas/mijel/domain/repositories/mijel_repository.dart';

class DeleteMijelDepositUseCase {
  final MijelRepository _repository;

  const DeleteMijelDepositUseCase(this._repository);

  Future<Either<Failure, void>> call(int id) {
    return _repository.deleteDeposit(id);
  }
}
