import 'package:akar/core/errors/failures.dart';
import 'package:akar/features/linmas/demografi/tokoh/domain/repositories/tokoh_repository.dart';

class DeleteTokohUsecase {
  final TokohRepository repository;

  DeleteTokohUsecase(this.repository);

  Future<Either<Failure, bool>> call(String id) async {
    return await repository.deleteTokoh(id);
  }
}
