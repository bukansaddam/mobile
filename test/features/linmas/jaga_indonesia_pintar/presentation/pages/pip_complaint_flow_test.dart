import 'package:akar/core/theme/app_theme.dart';
import 'package:akar/features/linmas/jaga_indonesia_pintar/data/repositories/pip_complaint_repository_impl.dart';
import 'package:akar/features/linmas/jaga_indonesia_pintar/domain/entities/pip_assistance_entity.dart';
import 'package:akar/features/linmas/jaga_indonesia_pintar/domain/entities/pip_complaint_entity.dart';
import 'package:akar/features/linmas/jaga_indonesia_pintar/domain/usecases/create_pip_complaint_usecase.dart';
import 'package:akar/features/linmas/jaga_indonesia_pintar/domain/usecases/get_pip_complaint_detail_usecase.dart';
import 'package:akar/features/linmas/jaga_indonesia_pintar/domain/usecases/get_pip_complaints_usecase.dart';
import 'package:akar/features/linmas/jaga_indonesia_pintar/presentation/bloc/pip_complaint_bloc/pip_complaint_bloc.dart';
import 'package:akar/features/linmas/jaga_indonesia_pintar/presentation/pages/pip_complaint_detail_page.dart';
import 'package:akar/features/linmas/jaga_indonesia_pintar/presentation/pages/pip_complaint_list_page.dart';
import 'package:akar/features/linmas/jaga_indonesia_pintar/data/datasources/pip_remote_datasource.dart';
import 'package:akar/features/linmas/jaga_indonesia_pintar/data/models/pip_assistance_model.dart';
import 'package:akar/features/linmas/jaga_indonesia_pintar/data/models/pip_complaint_model.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

class _StubComplaintRemote implements PipRemoteDatasource {
  final List<PipComplaintTicketModel> _tickets = [];

  @override
  Future<PipAssistanceModel> getAssistanceRecord() => throw UnimplementedError();

  @override
  Future<PipAssistanceModel> submitStudentProfile(
    PipStudentProfile profile, {
    required bool isEdit,
    bool declarationAccepted = true,
  }) => throw UnimplementedError();

  @override
  Future<PipComplaintPageModel> getComplaints({
    PipComplaintStatus? status,
    PipComplaintCategory? category,
    String? search,
    int page = 1,
    int perPage = 20,
  }) async {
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
      items: List.unmodifiable(filtered),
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
      attachmentUrl: attachmentPath,
      studentSummary: studentSummary,
      timeline: const [
        PipComplaintTimelineStepModel(
          title: 'Pengaduan Terkirim',
          subtitle: 'Tiket diterima.',
          timeLabel: '10:00',
          isCompleted: true,
          isActive: false,
        ),
      ],
    );
    _tickets.insert(0, t);
    return t;
  }

  @override
  void cancelPending() {}
}

void main() {
  group('Pengaduan & Bantuan PIP Flow (Empty -> Form -> List -> Detail)', () {
    testWidgets(
      'non-eligible sanggah user (student == null) creates complaint via dropdown without AKAR copy & views detail',
      (tester) async {
        await tester.binding.setSurfaceSize(const Size(390, 844));
        addTearDown(() => tester.binding.setSurfaceSize(null));

        final remoteDatasource = _StubComplaintRemote();
        final repo = PipComplaintRepositoryImpl(
          remoteDatasource: remoteDatasource,
        );
        final complaintBloc = PipComplaintBloc(
          getComplaints: GetPipComplaintsUsecase(repo),
          getComplaintDetail: GetPipComplaintDetailUsecase(repo),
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

        // Empty state (no FAB when empty, centered status view with CTA)
        expect(find.text('Belum Ada Pengaduan PIP'), findsOneWidget);
        expect(find.textContaining('2×24 jam kerja'), findsOneWidget);
        expect(find.byType(FloatingActionButton), findsNothing);

        await tester.tap(find.text('Buat Pengaduan'));
        await tester.pumpAndSettle();

        // Review Focus #4: student == null hides auto-attached student strip
        expect(find.text('Data Terlampir Otomatis'), findsNothing);
        expect(
          find.byKey(const ValueKey('pip_complaint_category_dropdown')),
          findsOneWidget,
        );
        expect(find.text('Sanggah Status'), findsOneWidget);
        // Photo-only square attachment tile matching Insidentil style
        expect(find.text('Lampiran Foto'), findsOneWidget);
        expect(find.text('0/1 lampiran'), findsOneWidget);
        expect(find.text('Foto'), findsOneWidget);
        expect(find.text('Video'), findsNothing);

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

        // Back on list with created ticket + Extended FAB + Search & Filter
        expect(find.byType(FloatingActionButton), findsOneWidget);
        expect(find.text('Sanggah kuota penerima PIP'), findsOneWidget);
        expect(find.text('Terkirim'), findsOneWidget);
        expect(find.text('#PIP-2026-001 · Hari ini · 10:00 WIB'), findsOneWidget);

        // Open filter sheet and filter by Selesai -> empty filtered state -> reset
        await tester.tap(find.byTooltip('Filter pengaduan'));
        await tester.pumpAndSettle();
        expect(find.text('Filter Pengaduan'), findsOneWidget);
        await tester.tap(find.text('Selesai'));
        await tester.pumpAndSettle();
        await tester.tap(find.text('Terapkan Filter'));
        await tester.pumpAndSettle();

        expect(find.text('Pengaduan Tidak Ditemukan'), findsOneWidget);
        await tester.tap(find.text('Reset Filter'));
        await tester.pumpAndSettle();
        expect(find.text('Sanggah kuota penerima PIP'), findsOneWidget);

        // Open detail page
        await tester.tap(find.text('Sanggah kuota penerima PIP'));
        await tester.pumpAndSettle();

        expect(find.text('Detail Pengaduan'), findsOneWidget);
        expect(find.text('Status Pengaduan'), findsOneWidget);
        expect(find.text('Deskripsi Pengaduan'), findsOneWidget);
        expect(find.text('Perkembangan Status Pengaduan'), findsOneWidget);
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
          studentSummary: 'Raka Pratama · NISN 0123456789 (SDN Cicalengka 01)',
          status: PipComplaintStatus.diproses,
          createdAtLabel: '18 Mei 2025 · 09:40 WIB',
          attachmentPath: '/tmp/buku_tabungan_budi.jpg',
          adminReply: 'Pencairan dijadwalkan maksimal 22 Mei 2025.',
          adminReplyAtLabel: 'Diperbarui 19 Mei 2025 · 11:15 WIB',
          timeline: [
            PipComplaintTimelineStep(
              title: 'Pengaduan Terkirim',
              subtitle: 'Tiket diterima.',
              timeLabel: '18 Mei · 09:40',
              isCompleted: true,
            ),
            PipComplaintTimelineStep(
              title: 'Ditinjau Admin PIP',
              subtitle: 'Sedang diproses.',
              timeLabel: '19 Mei · 11:15',
              isActive: true,
            ),
            PipComplaintTimelineStep(
              title: 'Selesai',
              subtitle: 'Menunggu konfirmasi.',
              timeLabel: 'Menunggu',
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

        expect(find.text('Status Pengaduan'), findsOneWidget);
        expect(find.text('Data Siswa Terkait'), findsOneWidget);
        expect(find.text('Nomor HP / WhatsApp'), findsOneWidget);
        expect(find.text('Lampiran Foto'), findsOneWidget);
        expect(find.text('Tim Layanan PIP'), findsOneWidget);
        expect(find.text('Perkembangan Status Pengaduan'), findsOneWidget);
        expect(find.textContaining('AKAR'), findsNothing);
        expect(find.text('buku_tabungan_budi.jpg'), findsOneWidget);
        expect(tester.takeException(), isNull);
      },
    );
  });
}
