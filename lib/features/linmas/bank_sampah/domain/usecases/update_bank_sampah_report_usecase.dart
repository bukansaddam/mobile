import 'package:akar/core/errors/failures.dart';
import 'package:akar/features/linmas/bank_sampah/domain/entities/bank_sampah_report_entity.dart';
import 'package:akar/features/linmas/bank_sampah/domain/repositories/bank_sampah_repository.dart';

class UpdateBankSampahReportUsecase {
  final BankSampahRepository repository;

  UpdateBankSampahReportUsecase(this.repository);

  Future<Either<Failure, BankSampahReportEntity>> call(
    BankSampahReportEntity report, {
    bool skipMediaPreparation = false,
  }) {
    return repository.updateReport(
      report,
      skipMediaPreparation: skipMediaPreparation,
    );
  }
}
