import 'package:akar/core/errors/exceptions.dart';
import 'package:akar/core/errors/failures.dart';
import 'package:akar/core/offline/offline_master_cache_local_datasource.dart';
import 'package:akar/features/bansos/data/datasources/bansos_remote_datasource.dart';
import 'package:akar/features/bansos/data/models/bansos_models.dart';
import 'package:akar/features/bansos/domain/entities/bansos_entities.dart';
import 'package:akar/features/bansos/domain/repositories/bansos_repository.dart';
import 'package:akar/utils/app_logger.dart';

class BansosRepositoryImpl implements BansosRepository {
  final BansosRemoteDatasource remoteDatasource;
  final OfflineMasterCacheLocalDatasource cacheDatasource;

  BansosRepositoryImpl({
    required this.remoteDatasource,
    required this.cacheDatasource,
  });

  Failure _mapException(Object error, StackTrace stack) {
    AppLogger.e('[BANSOS_REPO] Error: $error', error, stack);
    if (error is ValidationException) {
      return ValidationFailure(
        error.message,
        fieldErrors: error.errors ?? const {},
      );
    }
    if (error is UnauthorizedException || error is NotFoundException) {
      final appEx = error as AppException;
      return ServerFailure(appEx.message, statusCode: appEx.statusCode);
    }
    if (error is NetworkException) {
      return NetworkFailure(error.message, statusCode: error.statusCode);
    }
    if (error is CacheException) {
      return CacheFailure(error.message);
    }
    if (error is ServerException) {
      return ServerFailure(error.message, statusCode: error.statusCode);
    }
    return ServerFailure(error.toString());
  }

  @override
  void cancelPending() => remoteDatasource.cancelPending();

  @override
  Future<Either<Failure, BansosPaginatedProgramsEntity>> getPrograms({
    required String userId,
    int page = 1,
    int perPage = 15,
    String? search,
    BansosReceiptStatus? reportStatus,
    BansosProgramStatus? programStatus,
    String sortBy = 'latest',
  }) async {
    final cacheKey = 'bansos_programs_$userId';
    try {
      final res = await remoteDatasource.getPrograms(
        page: page,
        perPage: perPage,
        search: search,
        reportStatus: reportStatus?.apiCode,
        programStatus: programStatus?.apiCode,
        sortBy: sortBy,
      );
      final hasFilters =
          (search != null && search.trim().isNotEmpty) ||
          reportStatus != null ||
          programStatus != null;
      if (page == 1 && !hasFilters) {
        await cacheDatasource.saveCache(cacheKey, res.toJson());
      }
      return Right(res.toEntity());
    } on NetworkException catch (e, s) {
      if (page == 1) {
        final cached = await cacheDatasource.getCache(cacheKey);
        if (cached != null) {
          final parsed = BansosPaginatedProgramsModel.fromJson(cached);
          return Right(parsed.toEntity());
        }
      }
      return Left(_mapException(e, s));
    } catch (e, s) {
      return Left(_mapException(e, s));
    }
  }

  @override
  Future<Either<Failure, BansosProgramEntity>> getProgramDetail(
    int programId,
  ) async {
    try {
      final res = await remoteDatasource.getProgramDetail(programId);
      return Right(res.toEntity());
    } catch (e, s) {
      return Left(_mapException(e, s));
    }
  }

  @override
  Future<Either<Failure, List<BansosGiverOptionEntity>>> searchGivers({
    required bool isOfficer,
    int? programId,
    BansosGiverTier? tier,
    String query = '',
  }) async {
    final trimmed = query.trim();

    // Officer 'other' uses manual input only.
    if (isOfficer && tier == BansosGiverTier.other) {
      return const Right([]);
    }

    // Member lookup requires >= 3 chars or digits (KTA code), and NEVER caches PII.
    if (!isOfficer) {
      final isKtaPattern =
          trimmed.toUpperCase().startsWith('AKAR-') ||
          RegExp(r'^\d{3,}$').hasMatch(trimmed);
      if (trimmed.length < 3 && !isKtaPattern) {
        return const Right([]);
      }
      try {
        final list = await remoteDatasource.searchGivers(
          isOfficer: false,
          programId: programId,
          query: trimmed,
        );
        return Right(list.map((e) => e.toEntity()).toList());
      } catch (e, s) {
        return Left(_mapException(e, s));
      }
    }

    // Officer org tiers: cache per tier and filter locally if offline.
    final tierCode = (tier ?? BansosGiverTier.dpc).apiCode;
    final cacheKey = 'bansos_givers_officer_$tierCode';
    try {
      final list = await remoteDatasource.searchGivers(
        isOfficer: true,
        tier: tierCode,
        query: trimmed,
      );
      if (trimmed.isEmpty) {
        await cacheDatasource.saveCache(
          cacheKey,
          list.map((e) => e.toJson()).toList(),
        );
      }
      return Right(list.map((e) => e.toEntity()).toList());
    } on NetworkException catch (e, s) {
      final cached = await cacheDatasource.getCache(cacheKey);
      if (cached is List) {
        final q = trimmed.toLowerCase();
        final parsed = cached
            .whereType<Map>()
            .map(
              (item) => BansosGiverOptionModel.fromJson(
                Map<String, dynamic>.from(item),
              ).toEntity(),
            )
            .where(
              (opt) =>
                  q.isEmpty ||
                  opt.name.toLowerCase().contains(q) ||
                  opt.code.toLowerCase().contains(q),
            )
            .toList();
        return Right(parsed);
      }
      return Left(_mapException(e, s));
    } catch (e, s) {
      return Left(_mapException(e, s));
    }
  }

  @override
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
  }) async {
    try {
      final res = await remoteDatasource.submitReceipt(
        programId: programId,
        attachmentPaths: attachmentPaths,
        receivedDate: receivedDate,
        capturedAt: capturedAt,
        giverTier: giverTier.apiCode,
        giverId: giverId,
        giverCode: giverCode,
        giverName: giverName,
        notes: notes,
        latitude: latitude,
        longitude: longitude,
        idempotencyKey: idempotencyKey,
      );
      return Right(res.toEntity());
    } catch (e, s) {
      return Left(_mapException(e, s));
    }
  }

  @override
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
  }) async {
    try {
      final res = await remoteDatasource.updateReceipt(
        receiptId: receiptId,
        newAttachmentPaths: newAttachmentPaths,
        removedAttachmentIds: removedAttachmentIds,
        receivedDate: receivedDate,
        giverTier: giverTier.apiCode,
        giverId: giverId,
        giverCode: giverCode,
        giverName: giverName,
        notes: notes,
        latitude: latitude,
        longitude: longitude,
      );
      return Right(res.toEntity());
    } catch (e, s) {
      return Left(_mapException(e, s));
    }
  }

  @override
  Future<Either<Failure, void>> deleteReceipt(int receiptId) async {
    try {
      await remoteDatasource.deleteReceipt(receiptId);
      return const Right(null);
    } catch (e, s) {
      return Left(_mapException(e, s));
    }
  }
}
