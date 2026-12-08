import 'package:akar/core/errors/failures.dart';
import 'package:akar/features/linmas/mijel/domain/entities/mijel_deposit_entity.dart';
import 'package:akar/features/linmas/mijel/domain/repositories/mijel_repository.dart';

class UpdateMijelDepositUseCase {
  final MijelRepository _repository;

  const UpdateMijelDepositUseCase(this._repository);

  Future<Either<Failure, MijelDepositEntity>> call({
    required int id,
    required int locationId,
    required double volumeLiter,
    required String reportDate,
    String? notes,
    String? photoPath,
    bool removePhoto = false,
  }) {
    return _repository.updateDeposit(
      id: id,
      locationId: locationId,
      volumeLiter: volumeLiter,
      reportDate: reportDate,
      notes: notes,
      photoPath: photoPath,
      removePhoto: removePhoto,
    );
  }
}
