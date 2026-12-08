import 'package:akar/core/errors/failures.dart';
import 'package:akar/features/linmas/mijel/domain/entities/mijel_deposit_entity.dart';
import 'package:akar/features/linmas/mijel/domain/repositories/mijel_repository.dart';

class CreateMijelDepositUseCase {
  final MijelRepository _repository;

  const CreateMijelDepositUseCase(this._repository);

  Future<Either<Failure, MijelDepositEntity>> call({
    required int locationId,
    required double volumeLiter,
    required String reportDate,
    String? notes,
    String? photoPath,
    String? idempotencyKey,
  }) {
    return _repository.createDeposit(
      locationId: locationId,
      volumeLiter: volumeLiter,
      reportDate: reportDate,
      notes: notes,
      photoPath: photoPath,
      idempotencyKey: idempotencyKey,
    );
  }
}
