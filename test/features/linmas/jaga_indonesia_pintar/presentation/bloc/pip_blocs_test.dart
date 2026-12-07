import 'dart:async';

import 'package:akar/core/errors/exceptions.dart';
import 'package:akar/features/linmas/jaga_indonesia_pintar/data/repositories/pip_assistance_repository_impl.dart';
import 'package:akar/features/linmas/jaga_indonesia_pintar/data/repositories/pip_complaint_repository_impl.dart';
import 'package:akar/features/linmas/jaga_indonesia_pintar/domain/entities/pip_assistance_entity.dart';
import 'package:akar/features/linmas/jaga_indonesia_pintar/domain/entities/pip_complaint_entity.dart';
import 'package:akar/features/linmas/jaga_indonesia_pintar/domain/usecases/create_pip_complaint_usecase.dart';
import 'package:akar/features/linmas/jaga_indonesia_pintar/domain/usecases/get_pip_assistance_record_usecase.dart';
import 'package:akar/features/linmas/jaga_indonesia_pintar/domain/usecases/get_pip_complaint_detail_usecase.dart';
import 'package:akar/features/linmas/jaga_indonesia_pintar/domain/usecases/get_pip_complaints_usecase.dart';
import 'package:akar/features/linmas/jaga_indonesia_pintar/domain/usecases/submit_pip_student_profile_usecase.dart';
import 'package:akar/features/linmas/jaga_indonesia_pintar/presentation/bloc/pip_assistance_bloc/pip_assistance_bloc.dart';
import 'package:akar/features/linmas/jaga_indonesia_pintar/presentation/bloc/pip_complaint_bloc/pip_complaint_bloc.dart';
import 'package:akar/features/linmas/jaga_indonesia_pintar/data/datasources/pip_remote_datasource.dart';
import 'package:akar/features/linmas/jaga_indonesia_pintar/data/models/pip_assistance_model.dart';
import 'package:akar/features/linmas/jaga_indonesia_pintar/data/models/pip_complaint_model.dart';
import 'package:flutter_test/flutter_test.dart';

class _StubBlocRemote implements PipRemoteDatasource {
  PipAssistanceModel _record = const PipAssistanceModel(
    eligibilityStatus: PipEligibilityStatus.eligible,
    stage: PipStage.pendingStudentData,
    canEditStudent: true,
    academicYear: '2025/2026',
    semesterAmountRupiah: 450000,
    requiredDocuments: PipDocumentType.values,
    estimatedDisbursementLabel: 'Rp 450.000 per semester',
    disbursements: [],
  );
  final List<PipComplaintTicketModel> _tickets = [];
  Object? nextSubmitError;
  int getRecordCallCount = 0;

  void setRecord(PipAssistanceRecord record) {
    _record = PipAssistanceModel(
      eligibilityStatus: record.eligibilityStatus,
      stage: record.stage,
      canEditStudent: record.canEditStudentOverride,
      academicYear: record.academicYear,
      semesterAmountRupiah: record.semesterAmountRupiah,
      requiredDocuments: record.requiredDocuments,
      estimatedDisbursementLabel: record.estimatedDisbursementLabel,
      disbursements: const [],
    );
  }

  @override
  Future<PipAssistanceModel> getAssistanceRecord() async {
    getRecordCallCount++;
    return _record;
  }

  @override
  Future<PipAssistanceModel> submitStudentProfile(
    PipStudentProfile profile, {
    required bool isEdit,
    bool declarationAccepted = true,
  }) async {
    if (nextSubmitError != null) {
      final err = nextSubmitError!;
      nextSubmitError = null;
      throw err;
    }
    _record = PipAssistanceModel(
      eligibilityStatus: _record.eligibilityStatus,
      stage: PipStage.waitingDecree,
      canEditStudent: true,
      academicYear: _record.academicYear,
      semesterAmountRupiah: _record.semesterAmountRupiah,
      requiredDocuments: _record.requiredDocuments,
      estimatedDisbursementLabel: _record.estimatedDisbursementLabel,
      disbursements: const [],
    );
    return _record;
  }

  PipComplaintStatus? lastStatusQuery;
  PipComplaintCategory? lastCategoryQuery;
  String? lastSearchQuery;

  @override
  Future<PipComplaintPageModel> getComplaints({
    PipComplaintStatus? status,
    PipComplaintCategory? category,
    String? search,
    int page = 1,
    int perPage = 20,
  }) async {
    lastStatusQuery = status;
    lastCategoryQuery = category;
    lastSearchQuery = search;
    final query = search?.trim().toLowerCase() ?? '';
    final filtered = _tickets
        .where((t) {
          if (status != null && t.status != status) return false;
          if (category != null && t.category != category) return false;
          if (query.isNotEmpty) {
            final matchesTitle = t.title.toLowerCase().contains(query);
            final matchesCode = t.ticketCode.toLowerCase().contains(query);
            if (!matchesTitle && !matchesCode) return false;
          }
          return true;
        })
        .toList(growable: false);
    return PipComplaintPageModel(
      summary: PipComplaintSummaryModel(
        total: _tickets.length,
        openCount: _tickets.where((t) => t.status.isOpen).length,
        completedCount: _tickets
            .where((t) => t.status == PipComplaintStatus.selesai)
            .length,
      ),
      items: filtered,
      currentPage: page,
      lastPage: 1,
      perPage: perPage,
      total: filtered.length,
      hasMore: false,
    );
  }

  @override
  Future<PipComplaintTicketModel> getComplaintDetail(String id) async =>
      _tickets.firstWhere((t) => t.id == id);

  @override
  Future<PipComplaintTicketModel> createComplaint({
    required PipComplaintCategory category,
    required String title,
    required String description,
    required String phoneNumber,
    String? attachmentPath,
    String? studentSummary,
  }) async {
    final t = PipComplaintTicketModel(
      id: '1',
      ticketCode: '#PIP-2026-001',
      category: category,
      title: title,
      description: description,
      phoneNumber: phoneNumber,
      status: PipComplaintStatus.terkirim,
      createdAtLabel: 'Hari ini · 10:00 WIB',
      timeline: const [],
    );
    _tickets.insert(0, t);
    return t;
  }

  @override
  void cancelPending() {}
}

void main() {
  group('PipAssistanceBloc & PipComplaintBloc', () {
    late _StubBlocRemote remoteDatasource;
    late PipAssistanceBloc assistanceBloc;
    late PipComplaintBloc complaintBloc;

    setUp(() {
      remoteDatasource = _StubBlocRemote();
      final assistanceRepo = PipAssistanceRepositoryImpl(
        remoteDatasource: remoteDatasource,
      );
      final complaintRepo = PipComplaintRepositoryImpl(
        remoteDatasource: remoteDatasource,
      );
      assistanceBloc = PipAssistanceBloc(
        getRecord: GetPipAssistanceRecordUsecase(assistanceRepo),
        submitProfile: SubmitPipStudentProfileUsecase(assistanceRepo),
      );
      complaintBloc = PipComplaintBloc(
        getComplaints: GetPipComplaintsUsecase(complaintRepo),
        getComplaintDetail: GetPipComplaintDetailUsecase(complaintRepo),
        createComplaint: CreatePipComplaintUsecase(complaintRepo),
      );
    });

    tearDown(() async {
      await assistanceBloc.close();
      await complaintBloc.close();
    });

    test('PipAssistanceBloc loads, handles 422 fieldErrors, submits, and syncs on 409 lock', () async {
      assistanceBloc.add(const LoadPipAssistanceEvent());
      await expectLater(
        assistanceBloc.stream,
        emitsInOrder([
          const PipAssistanceLoading(),
          isA<PipAssistanceLoaded>().having(
            (s) => s.record.stage,
            'stage',
            PipStage.pendingStudentData,
          ),
        ]),
      );

      final profile = PipStudentProfile(
        studentName: 'Budi Santoso',
        nisn: '1234567890',
        nik: '3175010101010001',
        schoolName: 'SD Negeri 01 Jakarta',
        educationLevel: 'SD',
        gradeClass: '5',
        parentName: 'Ahmad Santoso',
        parentPhone: '081234567890',
        documents: {
          for (final d in PipDocumentType.values) d: '/tmp/${d.name}.jpg',
        },
        submittedAt: DateTime(2025, 5, 15),
      );

      // 422 field error keeps submissionCount unchanged and exposes fieldErrors
      remoteDatasource.nextSubmitError = const ValidationException(
        'Validasi gagal',
        errors: {
          'nisn': ['NISN sudah terdaftar'],
        },
        statusCode: 422,
      );
      assistanceBloc.add(
        SubmitPipStudentProfileEvent(profile: profile, isEdit: false),
      );
      await expectLater(
        assistanceBloc.stream,
        emitsThrough(
          isA<PipAssistanceLoaded>()
              .having((s) => s.submissionCount, 'count', 0)
              .having((s) => s.fieldErrors['nisn'], 'nisn err', 'NISN sudah terdaftar'),
        ),
      );

      // Valid submit succeeds without extra GET /api/pip/me call
      final callsBeforeSubmit = remoteDatasource.getRecordCallCount;
      assistanceBloc.add(
        SubmitPipStudentProfileEvent(profile: profile, isEdit: false),
      );
      await expectLater(
        assistanceBloc.stream,
        emitsThrough(
          isA<PipAssistanceLoaded>()
              .having((s) => s.record.stage, 'stage', PipStage.waitingDecree)
              .having((s) => s.submissionCount, 'count', 1)
              .having(
                (s) => s.actionMessage,
                'actionMessage',
                contains('Menunggu Surat Keputusan'),
              ),
        ),
      );
      expect(remoteDatasource.getRecordCallCount, callsBeforeSubmit);

      // 409 conflict mid-session triggers automatic refresh to locked state
      remoteDatasource.setRecord(
        PipAssistanceRecord(
          eligibilityStatus: PipEligibilityStatus.eligible,
          stage: PipStage.waitingDisbursement,
          canEditStudentOverride: false,
          academicYear: '2025/2026',
          student: profile,
        ),
      );
      remoteDatasource.nextSubmitError = const ServerException(
        'Data siswa sudah terkunci karena SK terbit.',
        statusCode: 409,
      );
      assistanceBloc.add(
        SubmitPipStudentProfileEvent(profile: profile, isEdit: true),
      );
      await expectLater(
        assistanceBloc.stream,
        emitsThrough(
          isA<PipAssistanceLoaded>()
              .having((s) => s.record.canEditStudent, 'locked', isFalse)
              .having((s) => s.errorMessage, 'err', contains('terkunci')),
        ),
      );

      final completer = Completer<void>();
      assistanceBloc.add(RefreshPipAssistanceEvent(completer: completer));
      await completer.future;
    });

    test('PipComplaintBloc creates ticket, filters locally by status/category/search, preserves summary, and loads detail', () async {
      complaintBloc.add(const LoadPipComplaintsEvent());
      await expectLater(
        complaintBloc.stream,
        emitsThrough(
          isA<PipComplaintLoaded>().having(
            (s) => s.allTickets,
            'empty',
            isEmpty,
          ),
        ),
      );

      complaintBloc.add(
        const CreatePipComplaintEvent(
          category: PipComplaintCategory.danaBelumCair,
          title: 'Dana belum masuk',
          description: 'Sudah terbit SK tapi dana belum masuk rekening.',
          phoneNumber: '081234567890',
        ),
      );
      await expectLater(
        complaintBloc.stream,
        emitsThrough(
          isA<PipComplaintLoaded>()
              .having((s) => s.activeOpenCount, 'openCount', 1)
              .having((s) => s.createdTicket?.ticketCode, 'code', '#PIP-2026-001'),
        ),
      );

      // Filter to selesai: filteredTickets empty, summary keeps total=1 & openCount=1
      complaintBloc.add(
        const ApplyPipComplaintFilterEvent(
          status: PipComplaintStatus.selesai,
          category: null,
        ),
      );
      await expectLater(
        complaintBloc.stream,
        emitsThrough(
          isA<PipComplaintLoaded>()
              .having((s) => s.isFiltering, 'done', isFalse)
              .having((s) => s.filteredTickets, 'selesai only', isEmpty)
              .having((s) => s.activeFilterCount, 'filter count', 1)
              .having((s) => s.totalCount, 'total from summary', 1)
              .having((s) => s.activeOpenCount, 'open from summary', 1),
        ),
      );
      expect(remoteDatasource.lastStatusQuery, PipComplaintStatus.selesai);
      expect(remoteDatasource.lastCategoryQuery, isNull);

      // Filter by exact status terkirim + matching category
      complaintBloc.add(
        const ApplyPipComplaintFilterEvent(
          status: PipComplaintStatus.terkirim,
          category: PipComplaintCategory.danaBelumCair,
        ),
      );
      await expectLater(
        complaintBloc.stream,
        emitsThrough(
          isA<PipComplaintLoaded>()
              .having((s) => s.isFiltering, 'done', isFalse)
              .having((s) => s.filteredTickets.length, 'matched ticket', 1)
              .having((s) => s.activeFilterCount, 'two filters', 2),
        ),
      );
      expect(remoteDatasource.lastStatusQuery, PipComplaintStatus.terkirim);
      expect(
        remoteDatasource.lastCategoryQuery,
        PipComplaintCategory.danaBelumCair,
      );

      // Search by ticket code and mismatch query
      complaintBloc.add(const SearchPipComplaintsEvent('tidak-cocok'));
      await expectLater(
        complaintBloc.stream,
        emitsThrough(
          isA<PipComplaintLoaded>()
              .having((s) => s.isFiltering, 'done', isFalse)
              .having((s) => s.filteredTickets, 'search mismatch', isEmpty),
        ),
      );
      expect(remoteDatasource.lastSearchQuery, 'tidak-cocok');

      complaintBloc.add(const SearchPipComplaintsEvent('#PIP-2026-001'));
      await expectLater(
        complaintBloc.stream,
        emitsThrough(
          isA<PipComplaintLoaded>()
              .having((s) => s.isFiltering, 'done', isFalse)
              .having((s) => s.filteredTickets.length, 'search by code', 1),
        ),
      );
      expect(remoteDatasource.lastSearchQuery, '#PIP-2026-001');

      // Reset filter & search
      complaintBloc.add(const SearchPipComplaintsEvent(''));
      complaintBloc.add(
        const ApplyPipComplaintFilterEvent(status: null, category: null),
      );
      await expectLater(
        complaintBloc.stream,
        emitsThrough(
          isA<PipComplaintLoaded>()
              .having((s) => s.isFiltering, 'done', isFalse)
              .having((s) => s.activeFilterCount, 'cleared', 0)
              .having((s) => s.filteredTickets.length, 'all back', 1),
        ),
      );
      expect(remoteDatasource.lastSearchQuery, isNull);
      expect(remoteDatasource.lastStatusQuery, isNull);
      expect(remoteDatasource.lastCategoryQuery, isNull);

      final detailDone = Completer<void>();
      complaintBloc.add(LoadPipComplaintDetailEvent('1', completer: detailDone));
      await detailDone.future;
      expect(
        (complaintBloc.state as PipComplaintLoaded).selectedDetail?.ticketCode,
        '#PIP-2026-001',
      );
    });
  });
}
