import 'package:akar/core/errors/failures.dart';
import 'package:akar/features/linmas/demografi/institusi/domain/repositories/institusi_repository.dart';

class DeleteInstitusiUsecase {
  final InstitusiRepository repository;

  DeleteInstitusiUsecase(this.repository);

  Future<Either<Failure, bool>> call(String id) async {
    return await repository.deleteInstitusi(id);
  }
}
