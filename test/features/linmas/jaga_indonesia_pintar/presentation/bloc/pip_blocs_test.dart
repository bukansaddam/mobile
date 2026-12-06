import 'package:akar/features/linmas/jaga_indonesia_pintar/data/datasources/pip_local_datasource.dart';
import 'package:akar/features/linmas/jaga_indonesia_pintar/data/repositories/pip_assistance_repository_impl.dart';
import 'package:akar/features/linmas/jaga_indonesia_pintar/data/repositories/pip_complaint_repository_impl.dart';
import 'package:akar/features/linmas/jaga_indonesia_pintar/domain/entities/pip_assistance_entity.dart';
import 'package:akar/features/linmas/jaga_indonesia_pintar/domain/entities/pip_complaint_entity.dart';
import 'package:akar/features/linmas/jaga_indonesia_pintar/domain/usecases/create_pip_complaint_usecase.dart';
import 'package:akar/features/linmas/jaga_indonesia_pintar/domain/usecases/get_pip_assistance_record_usecase.dart';
import 'package:akar/features/linmas/jaga_indonesia_pintar/domain/usecases/get_pip_complaints_usecase.dart';
import 'package:akar/features/linmas/jaga_indonesia_pintar/domain/usecases/submit_pip_student_profile_usecase.dart';
import 'package:akar/features/linmas/jaga_indonesia_pintar/presentation/bloc/pip_assistance_bloc/pip_assistance_bloc.dart';
import 'package:akar/features/linmas/jaga_indonesia_pintar/presentation/bloc/pip_complaint_bloc/pip_complaint_bloc.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('PipAssistanceBloc & PipComplaintBloc', () {
    late PipLocalDatasourceImpl localDatasource;
    late PipAssistanceBloc assistanceBloc;
    late PipComplaintBloc complaintBloc;

    setUp(() {
      localDatasource = PipLocalDatasourceImpl();
      final assistanceRepo = PipAssistanceRepositoryImpl(
        localDatasource: localDatasource,
      );
      final complaintRepo = PipComplaintRepositoryImpl(
        localDatasource: localDatasource,
      );
      assistanceBloc = PipAssistanceBloc(
        getRecord: GetPipAssistanceRecordUsecase(assistanceRepo),
        submitProfile: SubmitPipStudentProfileUsecase(assistanceRepo),
      );
      complaintBloc = PipComplaintBloc(
        getComplaints: GetPipComplaintsUsecase(complaintRepo),
        createComplaint: CreatePipComplaintUsecase(complaintRepo),
      );
    });

    tearDown(() async {
      await assistanceBloc.close();
      await complaintBloc.close();
    });

    test('PipAssistanceBloc loads, submits valid 5-doc profile, and blocks post-SK edits', () async {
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

      assistanceBloc.add(
        SubmitPipStudentProfileEvent(profile: profile, isEdit: false),
      );
      await expectLater(
        assistanceBloc.stream,
        emitsThrough(
          isA<PipAssistanceLoaded>()
              .having((s) => s.record.stage, 'stage', PipStage.waitingDecree)
              .having(
                (s) => s.actionMessage,
                'actionMessage',
                contains('Menunggu Surat Keputusan'),
              ),
        ),
      );

      // Simulate post-SK locked state (Review Focus #3)
      localDatasource.setRecordForTest(
        PipAssistanceRecord(
          eligibilityStatus: PipEligibilityStatus.eligible,
          stage: PipStage.waitingDisbursement,
          academicYear: '2025/2026',
          student: profile,
        ),
      );
      assistanceBloc.add(const RefreshPipAssistanceEvent());
      await expectLater(
        assistanceBloc.stream,
        emits(
          isA<PipAssistanceLoaded>().having(
            (s) => s.record.stage,
            'stage',
            PipStage.waitingDisbursement,
          ),
        ),
      );

      assistanceBloc.add(
        SubmitPipStudentProfileEvent(profile: profile, isEdit: true),
      );
      await expectLater(
        assistanceBloc.stream,
        emitsThrough(
          isA<PipAssistanceLoaded>().having(
            (s) => s.errorMessage,
            'errorMessage',
            contains('terkunci'),
          ),
        ),
      );
    });

    test('PipComplaintBloc creates ticket, tracks activeOpenCount, and filters statuses', () async {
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
              .having((s) => s.createdTicket?.ticketCode, 'code', '#PIP-2025-001'),
        ),
      );

      complaintBloc.add(const FilterPipComplaintsEvent(PipComplaintStatus.selesai));
      await expectLater(
        complaintBloc.stream,
        emits(
          isA<PipComplaintLoaded>().having(
            (s) => s.filteredTickets,
            'selesai only',
            isEmpty,
          ),
        ),
      );

      complaintBloc.add(const FilterPipComplaintsEvent(PipComplaintStatus.diproses));
      await expectLater(
        complaintBloc.stream,
        emits(
          isA<PipComplaintLoaded>().having(
            (s) => s.filteredTickets.length,
            'open tickets',
            1,
          ),
        ),
      );
    });
  });
}
