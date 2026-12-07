import 'dart:io';

import 'package:akar/core/di/injection_container.dart';
import 'package:akar/core/errors/failures.dart';
import 'package:akar/core/routes/app_router.dart';
import 'package:akar/core/theme/app_colors.dart';
import 'package:akar/core/theme/app_theme.dart';
import 'package:akar/core/widgets/akar_svg_icon.dart';
import 'package:akar/features/masyarakat/complaint/domain/entities/complaint_category_option.dart';
import 'package:akar/features/masyarakat/complaint/domain/entities/complaint_report_entity.dart';
import 'package:akar/features/masyarakat/complaint/domain/repositories/complaint_repository.dart';
import 'package:akar/features/masyarakat/complaint/domain/usecases/get_public_complaints_usecase.dart';
import 'package:akar/features/masyarakat/complaint/presentation/bloc/complaint_list_bloc/complaint_list_bloc.dart';
import 'package:akar/features/masyarakat/complaint/presentation/models/complaint_item.dart';
import 'package:akar/features/masyarakat/complaint/presentation/pages/complaint_list_page.dart';
import 'package:akar/features/masyarakat/complaint/presentation/widgets/complaint_list_widget.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';

class _FakeComplaintListRepository implements ComplaintRepository {
  int publicCalls = 0;
  String currentTitle = 'Aduan Awal';

  @override
  Future<Either<Failure, ComplaintPaginatedEntity>> getPublicComplaints({
    int page = 1,
    int perPage = 15,
    String? status,
    String? category,
    String? query,
  }) async {
    publicCalls++;
    return Right(
      ComplaintPaginatedEntity(
        data: [
          ComplaintReportEntity(
            id: '101',
            ticketNumber: 'PGD-2026-00101',
            title: currentTitle,
            category: 'Lingkungan',
            address: 'Jl. Melati No. 1',
            status: 'pending',
          ),
        ],
        currentPage: 1,
        lastPage: 1,
        total: 1,
      ),
    );
  }

  @override
  Future<Either<Failure, ComplaintPaginatedEntity>> getMyComplaints({
    int page = 1,
    int perPage = 15,
    bool isInsidentil = false,
    String? status,
    String? category,
  }) async => throw UnimplementedError();

  @override
  Future<Either<Failure, List<ComplaintCategoryOption>>>
  getIncidentCategories() async => throw UnimplementedError();

  @override
  Future<Either<Failure, ComplaintReportEntity>> getComplaintDetail(
    String id,
  ) async => throw UnimplementedError();

  @override
  Future<Either<Failure, ComplaintReportEntity>> createComplaint({
    required String title,
    required String description,
    required String address,
    required double latitude,
    required double longitude,
    required List<File> attachments,
    String? category,
    int? categoryId,
    bool isInsidentil = false,
    String? idempotencyKey,
    bool skipMediaPreparation = false,
  }) async => throw UnimplementedError();

  @override
  Future<Either<Failure, ComplaintReportEntity>> updateComplaint({
    required String id,
    required String title,
    required String description,
    required String address,
    required double latitude,
    required double longitude,
    List<File> attachments = const [],
    String? category,
    int? categoryId,
    bool isInsidentil = false,
    bool skipMediaPreparation = false,
  }) async => throw UnimplementedError();

  @override
  Future<Either<Failure, void>> deleteComplaint({
    required String id,
    bool isInsidentil = false,
  }) async => throw UnimplementedError();
}

void main() {
  testWidgets(
    'ComplaintListWidget empty state interaktif tanpa overflow pada layar sempit dan skala teks 200%',
    (tester) async {
      var createTapped = false;

      for (final mediaData in [
        const MediaQueryData(size: Size(320, 640)),
        const MediaQueryData(
          size: Size(320, 640),
          textScaler: TextScaler.linear(2.0),
        ),
      ]) {
        await tester.binding.setSurfaceSize(const Size(320, 640));
        await tester.pumpWidget(
          MaterialApp(
            theme: AppTheme.lightTheme,
            home: MediaQuery(
              data: mediaData,
              child: Scaffold(
                body: SingleChildScrollView(
                  padding: const EdgeInsets.all(16),
                  child: ComplaintListWidget(
                    items: const [],
                    onCreateTap: () => createTapped = true,
                  ),
                ),
              ),
            ),
          ),
        );
        await tester.pumpAndSettle();

        expect(tester.takeException(), isNull);
        expect(find.text('Belum Ada Pengaduan Saya'), findsOneWidget);
        expect(find.text('Buat Pengaduan'), findsOneWidget);
        final createButton = tester.widget<ElevatedButton>(
          find.byType(ElevatedButton),
        );
        expect(
          createButton.style?.backgroundColor?.resolve(<WidgetState>{}),
          AppColors.primary,
        );
        expect(
          find.byWidgetPredicate(
            (w) => w is AkarSvgIcon && w.name == AkarIconName.add,
          ),
          findsNothing,
        );
        expect(find.text('Lihat Aduan Warga'), findsNothing);
      }

      await tester.ensureVisible(find.text('Buat Pengaduan'));
      await tester.tap(find.text('Buat Pengaduan'));
      await tester.pump();
      expect(createTapped, isTrue);

      await tester.binding.setSurfaceSize(null);
    },
  );

  testWidgets(
    'ComplaintListWidget menampilkan aksi Coba Lagi saat gagal muat',
    (tester) async {
      var refreshTapped = false;

      await tester.binding.setSurfaceSize(const Size(360, 640));
      await tester.pumpWidget(
        MaterialApp(
          theme: AppTheme.lightTheme,
          home: Scaffold(
            body: SingleChildScrollView(
              padding: const EdgeInsets.all(16),
              child: ComplaintListWidget(
                items: const [],
                isError: true,
                errorMessage: 'Koneksi terputus',
                onRefreshTap: () => refreshTapped = true,
              ),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(tester.takeException(), isNull);
      expect(find.text('Gagal Memuat Pengaduan'), findsOneWidget);
      expect(find.text('Koneksi terputus'), findsOneWidget);

      await tester.tap(find.text('Coba Lagi'));
      await tester.pump();
      expect(refreshTapped, isTrue);

      await tester.binding.setSurfaceSize(null);
    },
  );

  testWidgets(
    'ComplaintListPage refreshes list when ComplaintDetailPage pops true',
    (tester) async {
      final repository = _FakeComplaintListRepository();
      if (sl.isRegistered<ComplaintListBloc>()) {
        sl.unregister<ComplaintListBloc>();
      }
      sl.registerFactory<ComplaintListBloc>(
        () => ComplaintListBloc(
          getComplaints: GetPublicComplaintsUsecase(repository),
        ),
      );
      addTearDown(() {
        if (sl.isRegistered<ComplaintListBloc>()) {
          sl.unregister<ComplaintListBloc>();
        }
      });

      final router = GoRouter(
        initialLocation: '/',
        routes: [
          GoRoute(
            path: '/',
            builder: (context, state) => const ComplaintListPage(),
          ),
          GoRoute(
            path: AppRouter.complaintDetailPath,
            name: AppRouter.complaintDetail,
            builder: (context, state) {
              final item = state.extra as ComplaintItem;
              return Scaffold(
                body: Center(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text('Detail ${item.id}'),
                      ElevatedButton(
                        onPressed: () => Navigator.pop(context, false),
                        child: const Text('Pop False'),
                      ),
                      ElevatedButton(
                        onPressed: () => Navigator.pop(context, true),
                        child: const Text('Pop True'),
                      ),
                    ],
                  ),
                ),
              );
            },
          ),
        ],
      );

      await tester.pumpWidget(
        MaterialApp.router(
          theme: AppTheme.lightTheme,
          routerConfig: router,
        ),
      );
      await tester.pumpAndSettle();

      expect(repository.publicCalls, 1);
      expect(find.text('Aduan Awal'), findsOneWidget);

      // Popping false/null should NOT trigger refresh.
      await tester.tap(find.text('Aduan Awal'));
      await tester.pumpAndSettle();
      expect(find.text('Detail PGD-2026-00101'), findsOneWidget);

      await tester.tap(find.text('Pop False'));
      await tester.pumpAndSettle();
      expect(repository.publicCalls, 1);

      // Popping true after edit/delete MUST trigger refresh and show updated data.
      repository.currentTitle = 'Aduan Diperbarui';
      await tester.tap(find.text('Aduan Awal'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Pop True'));
      await tester.pumpAndSettle();

      expect(repository.publicCalls, 2);
      expect(find.text('Aduan Diperbarui'), findsOneWidget);
    },
  );
}
