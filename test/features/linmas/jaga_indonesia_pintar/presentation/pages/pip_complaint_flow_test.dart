import 'package:akar/core/theme/app_theme.dart';
import 'package:akar/features/linmas/jaga_indonesia_pintar/data/datasources/pip_local_datasource.dart';
import 'package:akar/features/linmas/jaga_indonesia_pintar/data/repositories/pip_complaint_repository_impl.dart';
import 'package:akar/features/linmas/jaga_indonesia_pintar/domain/entities/pip_assistance_entity.dart';
import 'package:akar/features/linmas/jaga_indonesia_pintar/domain/entities/pip_complaint_entity.dart';
import 'package:akar/features/linmas/jaga_indonesia_pintar/domain/usecases/create_pip_complaint_usecase.dart';
import 'package:akar/features/linmas/jaga_indonesia_pintar/domain/usecases/get_pip_complaints_usecase.dart';
import 'package:akar/features/linmas/jaga_indonesia_pintar/presentation/bloc/pip_complaint_bloc/pip_complaint_bloc.dart';
import 'package:akar/features/linmas/jaga_indonesia_pintar/presentation/pages/pip_complaint_detail_page.dart';
import 'package:akar/features/linmas/jaga_indonesia_pintar/presentation/pages/pip_complaint_list_page.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  group('Pengaduan & Bantuan PIP Flow (Empty -> Form -> List -> Detail)', () {
    testWidgets(
      'non-eligible sanggah user (student == null) creates complaint via dropdown without AKAR copy & views detail',
      (tester) async {
        await tester.binding.setSurfaceSize(const Size(390, 844));
        addTearDown(() => tester.binding.setSurfaceSize(null));

        final localDatasource = PipLocalDatasourceImpl();
        final repo = PipComplaintRepositoryImpl(
          localDatasource: localDatasource,
        );
        final complaintBloc = PipComplaintBloc(
          getComplaints: GetPipComplaintsUsecase(repo),
          createComplaint: CreatePipComplaintUsecase(repo),
        )..add(const LoadPipComplaintsEvent());
        addTearDown(() async => complaintBloc.close());

        await tester.pumpWidget(
          MaterialApp(
            theme: AppTheme.lightTheme,
            home: BlocProvider<PipComplaintBloc>.value(
              value: complaintBloc,
              child: const PipComplaintListPage(
                activeStudent: null,
                eligibilityStatus: PipEligibilityStatus.notEligible,
              ),
            ),
          ),
        );
        await tester.pumpAndSettle();

        // Empty state
        expect(find.text('Belum Ada Pengaduan PIP'), findsOneWidget);
        expect(find.textContaining('2×24 jam kerja'), findsOneWidget);

        await tester.tap(find.text('Buat Pengaduan Baru'));
        await tester.pumpAndSettle();

        // Review Focus #4: student == null hides auto-attached student strip
        expect(find.text('Data Terlampir Otomatis'), findsNothing);
        expect(
          find.byKey(const ValueKey('pip_complaint_category_dropdown')),
          findsOneWidget,
        );
        expect(find.text('Sanggah Status'), findsOneWidget);

        await tester.enterText(
          find.widgetWithText(
            TextFormField,
            'Contoh: Dana PIP Semester 1 belum masuk rekening',
          ),
          'Sanggah kuota penerima PIP',
        );
        await tester.enterText(
          find.widgetWithText(
            TextFormField,
            'Jelaskan kendala atau kronologi secara jelas agar mudah diverifikasi',
          ),
          'Anak aktif di SD Negeri 01 namun status belum terdaftar penerima.',
        );
        final phoneField = find.widgetWithText(
          TextFormField,
          'Nomor HP / WhatsApp yang bisa dihubungi',
        );
        await tester.ensureVisible(phoneField);
        await tester.pumpAndSettle();
        await tester.enterText(phoneField, '081234567890');
        await tester.pumpAndSettle();

        await tester.tap(find.text('Kirim Pengaduan'));
        await tester.pumpAndSettle();

        // Back on list with created ticket
        expect(find.text('#PIP-2025-001 · Hari ini · '), findsNothing);
        expect(find.text('Sanggah kuota penerima PIP'), findsOneWidget);
        expect(find.text('Terkirim'), findsOneWidget);

        // Open detail page
        await tester.tap(find.text('Sanggah kuota penerima PIP'));
        await tester.pumpAndSettle();

        expect(find.text('Detail Pengaduan'), findsOneWidget);
        expect(find.text('Progres Penanganan'), findsOneWidget);
        expect(find.textContaining('AKAR'), findsNothing);
      },
    );

    testWidgets(
      'PipComplaintDetailPage renders Tim Layanan PIP reply without AKAR copy in Dark Mode 320x640 1.3x',
      (tester) async {
        await tester.binding.setSurfaceSize(const Size(320, 640));
        addTearDown(() => tester.binding.setSurfaceSize(null));

        const ticket = PipComplaintTicket(
          ticketCode: '#PIP-2025-014',
          category: PipComplaintCategory.danaBelumCair,
          title: 'Dana PIP Semester 1 belum masuk rekening',
          description: 'SK sudah terbit namun dana belum masuk.',
          phoneNumber: '081234567890',
          status: PipComplaintStatus.diproses,
          createdAtLabel: '18 Mei 2025 · 09:40 WIB',
          attachmentPath: '/tmp/buku_tabungan_budi.jpg',
          adminReply: 'Pencairan dijadwalkan maksimal 22 Mei 2025.',
          adminReplyAtLabel: 'Diperbarui 19 Mei 2025 · 11:15 WIB',
          timeline: [
            PipComplaintTimelineStep(
              title: 'Pengaduan Terkirim',
              subtitle: 'Tiket diterima.',
              timeLabel: '18 Mei',
              isCompleted: true,
            ),
            PipComplaintTimelineStep(
              title: 'Ditinjau Admin PIP',
              subtitle: 'Sedang diproses.',
              timeLabel: '19 Mei',
              isActive: true,
            ),
          ],
        );

        await tester.pumpWidget(
          MediaQuery(
            data: const MediaQueryData(
              size: Size(320, 640),
              textScaler: TextScaler.linear(1.3),
            ),
            child: MaterialApp(
              theme: AppTheme.lightTheme,
              darkTheme: AppTheme.darkTheme,
              themeMode: ThemeMode.dark,
              home: const PipComplaintDetailPage(ticket: ticket),
            ),
          ),
        );
        await tester.pumpAndSettle();

        expect(find.text('Tim Layanan PIP'), findsOneWidget);
        expect(find.textContaining('AKAR'), findsNothing);
        expect(find.text('buku_tabungan_budi.jpg'), findsOneWidget);
        expect(tester.takeException(), isNull);
      },
    );
  });
}
