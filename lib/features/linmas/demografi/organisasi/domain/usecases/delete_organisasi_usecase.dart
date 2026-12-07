import 'package:akar/core/errors/failures.dart';
import 'package:akar/features/linmas/demografi/organisasi/domain/repositories/organisasi_repository.dart';

class DeleteOrganisasiUsecase {
  final OrganisasiRepository repository;

  DeleteOrganisasiUsecase(this.repository);

  Future<Either<Failure, bool>> call(String id) async {
    return await repository.deleteOrganisasi(id);
  }
}
