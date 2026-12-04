import 'package:akar/core/errors/failures.dart';
import 'package:akar/core/theme/app_theme.dart';
import 'package:akar/features/vouchers/domain/entities/redeem_voucher_result_entity.dart';
import 'package:akar/features/vouchers/domain/entities/voucher_entity.dart';
import 'package:akar/features/vouchers/domain/entities/voucher_page_entity.dart';
import 'package:akar/features/vouchers/domain/entities/voucher_status.dart';
import 'package:akar/features/vouchers/domain/entities/voucher_summary_entity.dart';
import 'package:akar/features/vouchers/domain/repositories/voucher_repository.dart';
import 'package:akar/features/vouchers/domain/usecases/get_my_vouchers_usecase.dart';
import 'package:akar/features/vouchers/domain/usecases/redeem_voucher_usecase.dart';
import 'package:akar/features/vouchers/presentation/bloc/redeem_voucher_bloc/redeem_voucher_bloc.dart';
import 'package:akar/features/vouchers/presentation/bloc/voucher_list_bloc/voucher_list_bloc.dart';
import 'package:akar/features/vouchers/presentation/models/voucher_catalog_models.dart';
import 'package:akar/features/vouchers/presentation/pages/voucher_page.dart';
import 'package:akar/features/vouchers/presentation/widgets/voucher_card.dart';
import 'package:akar/features/vouchers/presentation/widgets/voucher_catalog_card.dart';
import 'package:akar/features/vouchers/presentation/widgets/voucher_detail_dialog.dart';
import 'package:akar/features/vouchers/presentation/widgets/voucher_redeem_dialog.dart';
import 'package:akar/features/vouchers/presentation/widgets/voucher_summary_card.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:material_ui/material_ui.dart';

class _FakeVoucherRepository implements VoucherRepository {
  final Map<VoucherStatus, List<VoucherEntity>> data = {
    VoucherStatus.active: [
      VoucherEntity(
        id: 101,
        code: 'VCR-AKTIF-01',
        pointsSpent: 100,
        status: VoucherStatus.active,
        notes: 'Voucher sembako beras',
        redeemedAt: DateTime(2026, 11, 23, 10, 0),
      ),
    ],
    VoucherStatus.used: [
      VoucherEntity(
        id: 201,
        code: 'VCR-USED-01',
        pointsSpent: 100,
        status: VoucherStatus.used,
        notes: 'Sudah dipakai di posko',
        redeemedAt: DateTime(2026, 11, 20, 9, 0),
        usedAt: DateTime(2026, 11, 21, 14, 0),
      ),
    ],
    VoucherStatus.expired: [
      VoucherEntity(
        id: 301,
        code: 'VCR-EXP-01',
        pointsSpent: 100,
        status: VoucherStatus.expired,
        notes: null,
        redeemedAt: DateTime(2026, 10, 1, 8, 0),
      ),
    ],
  };

  int points = 250;

  @override
  Future<Either<Failure, VoucherPageEntity>> getMyVouchers({
    VoucherStatus? status,
    int page = 1,
    int perPage = 20,
  }) async {
    final s = status ?? VoucherStatus.active;
    final list = data[s] ?? [];
    return Right(
      VoucherPageEntity(
        items: list,
        currentPage: page,
        lastPage: 1,
        perPage: perPage,
        total: list.length,
        summary: VoucherSummaryEntity(
          currentPoints: points,
          voucherPointCost: 100,
          canRedeem: points >= 100,
          redeemableCount: points ~/ 100,
        ),
      ),
    );
  }

  @override
  Future<Either<Failure, RedeemVoucherResultEntity>> redeemVoucher({
    String? notes,
    required String idempotencyKey,
  }) async {
    points -= 100;
    final newVoucher = VoucherEntity(
      id: 999,
      code: 'VCR-NEW-999',
      pointsSpent: 100,
      status: VoucherStatus.active,
      notes: notes,
      redeemedAt: DateTime(2026, 11, 23, 11, 30),
    );
    data[VoucherStatus.active]!.insert(0, newVoucher);
    return Right(
      RedeemVoucherResultEntity(
        voucher: newVoucher,
        pointsSpent: 100,
        remainingPoints: points,
        message: 'Voucher berhasil ditukar dengan 100 poin.',
      ),
    );
  }
}

void main() {
  setUpAll(() async {
    await initializeDateFormatting('id_ID');
  });

  group('VoucherPage Catalog & My Vouchers Tests', () {
    late _FakeVoucherRepository fakeRepo;
    late GetMyVouchersUsecase getMyVouchers;
    late RedeemVoucherUsecase redeemVoucher;

    setUp(() {
      VoucherCatalogDemoStore.instance.resetForTest();
      fakeRepo = _FakeVoucherRepository();
      getMyVouchers = GetMyVouchersUsecase(fakeRepo);
      redeemVoucher = RedeemVoucherUsecase(fakeRepo);
    });

    Widget createTestWidget({
      ThemeMode mode = ThemeMode.light,
      double textScale = 1.0,
      Size size = const Size(390, 844),
    }) {
      final listBloc = VoucherListBloc(getMyVouchers: getMyVouchers);
      final redeemBloc = RedeemVoucherBloc(redeemVoucher: redeemVoucher);

      return MediaQuery(
        data: MediaQueryData(
          size: size,
          textScaler: TextScaler.linear(textScale),
        ),
        child: MaterialApp(
          theme: AppTheme.lightTheme,
          darkTheme: AppTheme.darkTheme,
          themeMode: mode,
          home: VoucherPage(
            initialPoints: 250,
            isOfficer: true,
            voucherListBloc: listBloc,
            redeemVoucherBloc: redeemBloc,
          ),
        ),
      );
    }

    testWidgets(
      'renders 2 tabs (Katalog & Voucher Saya) without hardcoded 100 Poin rule in Light and Dark mode',
      (tester) async {
        await tester.binding.setSurfaceSize(const Size(390, 844));
        addTearDown(() => tester.binding.setSurfaceSize(null));

        await tester.pumpWidget(createTestWidget(mode: ThemeMode.light));
        await tester.pumpAndSettle();

        expect(find.text('Poin & Voucher'), findsOneWidget);
        expect(find.byType(VoucherSummaryCard), findsOneWidget);
        expect(find.text('250 Poin'), findsWidgets);
        expect(find.text('Katalog'), findsOneWidget);
        expect(find.text('Voucher Saya'), findsOneWidget);
        expect(find.text('100 Poin = 1 Voucher'), findsNothing);
        expect(find.text('Tukar 100 Poin'), findsNothing);

        expect(find.byType(VoucherCatalogCard), findsWidgets);
        expect(find.text('50 Poin'), findsOneWidget);
        expect(find.text('120 Poin'), findsOneWidget);

        await tester.drag(find.byType(ListView).first, const Offset(0, -500));
        await tester.pumpAndSettle();
        await tester.drag(find.byType(ListView).first, const Offset(0, -500));
        await tester.pumpAndSettle();
        expect(find.text('300 Poin'), findsOneWidget);
        expect(find.text('Kurang 50 poin'), findsOneWidget);

        await tester.pumpWidget(createTestWidget(mode: ThemeMode.dark));
        await tester.pumpAndSettle();
        expect(find.text('Poin & Voucher'), findsOneWidget);
      },
    );

    testWidgets(
      'switches to Voucher Saya tab, filters Aktif/Terpakai/Kedaluwarsa, and opens detail',
      (tester) async {
        await tester.binding.setSurfaceSize(const Size(390, 844));
        addTearDown(() => tester.binding.setSurfaceSize(null));

        await tester.pumpWidget(createTestWidget());
        await tester.pumpAndSettle();

        await tester.tap(find.text('Voucher Saya'));
        await tester.pumpAndSettle();

        expect(find.text('VCR-AKTIF-01'), findsOneWidget);
        await tester.tap(find.byType(VoucherCard).first);
        await tester.pumpAndSettle();
        expect(find.byType(VoucherDetailDialog), findsOneWidget);

        await tester.ensureVisible(find.text('Tutup'));
        await tester.tap(find.text('Tutup'));
        await tester.pumpAndSettle();

        await tester.tap(find.text('Terpakai'));
        await tester.pumpAndSettle();
        expect(find.text('VCR-USED-01'), findsOneWidget);

        await tester.tap(find.text('Kedaluwarsa'));
        await tester.pumpAndSettle();
        expect(find.text('VCR-EXP-01'), findsOneWidget);
      },
    );

    testWidgets(
      'redeeming a 120-point catalog voucher deducts points, shows detail dialog, and adds to Voucher Saya Aktif',
      (tester) async {
        await tester.binding.setSurfaceSize(const Size(390, 844));
        addTearDown(() => tester.binding.setSurfaceSize(null));

        await tester.pumpWidget(createTestWidget());
        await tester.pumpAndSettle();

        await tester.drag(find.byType(NestedScrollView), const Offset(0, -250));
        await tester.pumpAndSettle();
        final card120 = find.ancestor(
          of: find.text('120 Poin'),
          matching: find.byType(VoucherCatalogCard),
        );
        final tukarButton = find.descendant(
          of: card120,
          matching: find.widgetWithText(ElevatedButton, 'Tukar'),
        );
        await tester.tap(tukarButton);
        await tester.pumpAndSettle();

        expect(find.byType(VoucherRedeemDialog), findsOneWidget);
        expect(find.text('-120 Poin'), findsOneWidget);
        expect(find.text('130 Poin'), findsWidgets);

        await tester.enterText(find.byType(TextField), 'Beli paket sembako');
        await tester.pump();

        await tester.ensureVisible(find.text('Tukar Sekarang'));
        await tester.tap(find.text('Tukar Sekarang'));
        await tester.pumpAndSettle();

        expect(find.byType(VoucherDetailDialog), findsOneWidget);
        expect(find.text('Voucher Berhasil Ditukar'), findsOneWidget);

        await tester.ensureVisible(find.text('Tutup'));
        await tester.tap(find.text('Tutup'));
        await tester.pumpAndSettle();

        await tester.drag(find.byType(NestedScrollView), const Offset(0, 300));
        await tester.pumpAndSettle();
        expect(find.text('130 Poin'), findsWidgets);

        await tester.tap(find.text('Voucher Saya'));
        await tester.pumpAndSettle();
        expect(find.text('Beli paket sembako'), findsOneWidget);
      },
    );

    testWidgets(
      'responsive check on narrow screen 320x640 with 200% text scale has zero overflow',
      (tester) async {
        await tester.binding.setSurfaceSize(const Size(320, 640));
        addTearDown(() => tester.binding.setSurfaceSize(null));

        await tester.pumpWidget(
          createTestWidget(size: const Size(320, 640), textScale: 2.0),
        );
        await tester.pumpAndSettle();

        expect(tester.takeException(), isNull);
      },
    );
  });
}
