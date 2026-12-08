import 'package:akar/core/errors/failures.dart';
import 'package:akar/features/bansos/domain/entities/bansos_entities.dart';

abstract class BansosRepository {
  Future<Either<Failure, BansosPaginatedProgramsEntity>> getPrograms({
    required String userId,
    int page = 1,
    int perPage = 15,
    String? search,
    BansosReceiptStatus? reportStatus,
    BansosProgramStatus? programStatus,
    String sortBy = 'latest',
  });

  Future<Either<Failure, BansosProgramEntity>> getProgramDetail(int programId);

  Future<Either<Failure, List<BansosGiverOptionEntity>>> searchGivers({
    required bool isOfficer,
    int? programId,
    BansosGiverTier? tier,
    String query = '',
  });

  Future<Either<Failure, BansosReceiptEntity>> submitReceipt({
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
  });

  Future<Either<Failure, BansosReceiptEntity>> updateReceipt({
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
  });

  Future<Either<Failure, void>> deleteReceipt(int receiptId);

  void cancelPending();
}
