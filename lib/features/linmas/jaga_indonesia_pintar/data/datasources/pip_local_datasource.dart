import 'package:akar/features/linmas/jaga_indonesia_pintar/domain/entities/pip_assistance_entity.dart';
import 'package:akar/features/linmas/jaga_indonesia_pintar/domain/entities/pip_complaint_entity.dart';

abstract class PipLocalDatasource {
  Future<PipAssistanceRecord> getAssistanceRecord();

  Future<PipAssistanceRecord> submitStudentProfile(
    PipStudentProfile profile, {
    required bool isEdit,
  });

  Future<List<PipComplaintTicket>> getComplaints();

  Future<PipComplaintTicket> createComplaint({
    required PipComplaintCategory category,
    required String title,
    required String description,
    required String phoneNumber,
    String? attachmentPath,
    String? studentSummary,
  });

  void setRecordForTest(PipAssistanceRecord record);

  void setComplaintsForTest(List<PipComplaintTicket> tickets);

  void resetForTest();
}

// shortcut: in-memory PIP local datasource, swap to PipRemoteDatasourceImpl via GetIt once backend API contract is finalized.
class PipLocalDatasourceImpl implements PipLocalDatasource {
  PipAssistanceRecord _record = _initialRecord();
  List<PipComplaintTicket> _tickets = <PipComplaintTicket>[];
  int _ticketSequence = 1;

  static PipAssistanceRecord _initialRecord() => const PipAssistanceRecord(
    eligibilityStatus: PipEligibilityStatus.eligible,
    stage: PipStage.pendingStudentData,
    academicYear: '2025/2026',
    semesterAmountRupiah: PipAssistanceRecord.defaultSemesterAmountRupiah,
    requiredDocuments: PipDocumentType.values,
    estimatedDisbursementLabel: 'Rp 450.000 per semester setelah SK terbit',
  );

  @override
  Future<PipAssistanceRecord> getAssistanceRecord() async => _record;

  @override
  Future<PipAssistanceRecord> submitStudentProfile(
    PipStudentProfile profile, {
    required bool isEdit,
  }) async {
    final nextStage = _record.stage == PipStage.pendingStudentData
        ? PipStage.waitingDecree
        : _record.stage;
    _record = _record.copyWith(
      stage: nextStage,
      estimatedDisbursementLabel: 'Rp 450.000 per semester setelah SK terbit',
      student: profile,
    );
    return _record;
  }

  @override
  Future<List<PipComplaintTicket>> getComplaints() async =>
      List<PipComplaintTicket>.unmodifiable(_tickets);

  @override
  Future<PipComplaintTicket> createComplaint({
    required PipComplaintCategory category,
    required String title,
    required String description,
    required String phoneNumber,
    String? attachmentPath,
    String? studentSummary,
  }) async {
    final code = '#PIP-2025-${_ticketSequence.toString().padLeft(3, '0')}';
    _ticketSequence++;

    final now = DateTime.now();
    final hh = now.hour.toString().padLeft(2, '0');
    final mm = now.minute.toString().padLeft(2, '0');
    final createdLabel = 'Hari ini · $hh:$mm WIB';

    final ticket = PipComplaintTicket(
      ticketCode: code,
      category: category,
      title: title,
      description: description,
      phoneNumber: phoneNumber,
      status: PipComplaintStatus.terkirim,
      createdAtLabel: createdLabel,
      attachmentPath: attachmentPath,
      studentSummary: studentSummary,
      timeline: [
        PipComplaintTimelineStep(
          title: 'Pengaduan Terkirim',
          subtitle: 'Tiket $code diterima sistem layanan PIP.',
          timeLabel: '$hh:$mm',
          isCompleted: true,
        ),
        const PipComplaintTimelineStep(
          title: 'Ditinjau Admin PIP',
          subtitle: 'Menunggu peninjauan oleh Tim Layanan PIP (maks. 2×24 jam kerja).',
          timeLabel: 'Menunggu',
          isActive: true,
        ),
        const PipComplaintTimelineStep(
          title: 'Selesai',
          subtitle: 'Konfirmasi penyelesaian kendala dari Tim Layanan PIP.',
          timeLabel: 'Menunggu',
        ),
      ],
    );

    _tickets = [ticket, ..._tickets];
    return ticket;
  }

  @override
  void setRecordForTest(PipAssistanceRecord record) {
    _record = record;
  }

  @override
  void setComplaintsForTest(List<PipComplaintTicket> tickets) {
    _tickets = List<PipComplaintTicket>.from(tickets);
  }

  @override
  void resetForTest() {
    _record = _initialRecord();
    _tickets = <PipComplaintTicket>[];
    _ticketSequence = 1;
  }
}
