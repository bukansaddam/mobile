import 'package:akar/core/errors/failures.dart';
import 'package:akar/features/linmas/jaga_indonesia_pintar/domain/entities/pip_assistance_entity.dart';
import 'package:akar/features/linmas/jaga_indonesia_pintar/domain/repositories/pip_assistance_repository.dart';

class GetPipAssistanceRecordUsecase {
  final PipAssistanceRepository _repository;

  const GetPipAssistanceRecordUsecase(this._repository);

  Future<Either<Failure, PipAssistanceRecord>> call() {
    return _repository.getAssistanceRecord();
  }
}
