import 'package:akar/core/errors/failures.dart';
import 'package:akar/features/bansos/domain/entities/bansos_entities.dart';
import 'package:akar/features/bansos/domain/repositories/bansos_repository.dart';

class GetBansosProgramsUsecase {
  final BansosRepository repository;

  const GetBansosProgramsUsecase(this.repository);

  Future<Either<Failure, BansosPaginatedProgramsEntity>> call({
    required String userId,
    int page = 1,
    int perPage = 15,
    String? search,
    BansosReceiptStatus? reportStatus,
    BansosProgramStatus? programStatus,
    String sortBy = 'latest',
  }) {
    return repository.getPrograms(
      userId: userId,
      page: page,
      perPage: perPage,
      search: search,
      reportStatus: reportStatus,
      programStatus: programStatus,
      sortBy: sortBy,
    );
  }
}

class GetBansosProgramDetailUsecase {
  final BansosRepository repository;

  const GetBansosProgramDetailUsecase(this.repository);

  Future<Either<Failure, BansosProgramEntity>> call(int programId) {
    return repository.getProgramDetail(programId);
  }
}

class SearchBansosGiversUsecase {
  final BansosRepository repository;

  const SearchBansosGiversUsecase(this.repository);

  Future<Either<Failure, List<BansosGiverOptionEntity>>> call({
    required bool isOfficer,
    int? programId,
    BansosGiverTier? tier,
    String query = '',
  }) {
    return repository.searchGivers(
      isOfficer: isOfficer,
      programId: programId,
      tier: tier,
      query: query,
    );
  }
}

class SubmitBansosReceiptUsecase {
  final BansosRepository repository;

  const SubmitBansosReceiptUsecase(this.repository);

  Future<Either<Failure, BansosReceiptEntity>> call({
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
  }) {
    return repository.submitReceipt(
      programId: programId,
      attachmentPaths: attachmentPaths,
      receivedDate: receivedDate,
      capturedAt: capturedAt,
      giverTier: giverTier,
      giverId: giverId,
      giverCode: giverCode,
      giverName: giverName,
      notes: notes,
      latitude: latitude,
      longitude: longitude,
      idempotencyKey: idempotencyKey,
    );
  }
}

class UpdateBansosReceiptUsecase {
  final BansosRepository repository;

  const UpdateBansosReceiptUsecase(this.repository);

  Future<Either<Failure, BansosReceiptEntity>> call({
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
  }) {
    return repository.updateReceipt(
      receiptId: receiptId,
      newAttachmentPaths: newAttachmentPaths,
      removedAttachmentIds: removedAttachmentIds,
      receivedDate: receivedDate,
      giverTier: giverTier,
      giverId: giverId,
      giverCode: giverCode,
      giverName: giverName,
      notes: notes,
      latitude: latitude,
      longitude: longitude,
    );
  }
}

class DeleteBansosReceiptUsecase {
  final BansosRepository repository;

  const DeleteBansosReceiptUsecase(this.repository);

  Future<Either<Failure, void>> call(int receiptId) {
    return repository.deleteReceipt(receiptId);
  }
}
