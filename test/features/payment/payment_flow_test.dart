import 'package:akar/core/routes/app_router.dart';
import 'package:akar/core/theme/app_theme.dart';
import 'package:akar/features/auth/domain/entities/auth_entity.dart';
import 'package:akar/features/auth/presentation/bloc/auth_bloc/auth_bloc.dart';
import 'package:akar/features/payment/presentation/models/payment_models.dart';
import 'package:akar/features/payment/presentation/pages/payment_confirm_page.dart';
import 'package:akar/features/payment/presentation/pages/payment_history_page.dart';
import 'package:akar/features/payment/presentation/pages/payment_hub_page.dart';
import 'package:akar/features/payment/presentation/pages/payment_receipt_page.dart';
import 'package:akar/features/payment/presentation/pages/payment_service_page.dart';
import 'package:akar/features/payment/presentation/state/payment_mock_store.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

GoRouter _buildTestPaymentRouter() {
  return GoRouter(
    initialLocation: AppRouter.paymentHubPath,
    routes: [
      GoRoute(
        path: AppRouter.paymentHubPath,
        name: AppRouter.paymentHub,
        builder: (context, state) => const PaymentHubPage(),
      ),
      GoRoute(
        path: AppRouter.paymentServicePath,
        name: AppRouter.paymentService,
        builder: (context, state) => PaymentServicePage(
          serviceId: state.pathParameters['serviceId'] ?? '',
        ),
      ),
      GoRoute(
        path: AppRouter.paymentConfirmPath,
        name: AppRouter.paymentConfirm,
        builder: (context, state) {
          final draft = state.extra is PaymentCheckoutDraft
              ? state.extra as PaymentCheckoutDraft
              : null;
          return PaymentConfirmPage(draft: draft);
        },
      ),
      GoRoute(
        path: AppRouter.paymentReceiptPath,
        name: AppRouter.paymentReceipt,
        builder: (context, state) {
          final tx = state.extra is PaymentTransaction
              ? state.extra as PaymentTransaction
              : null;
          return PaymentReceiptPage(
            transaction: tx,
            fromCheckout: state.uri.queryParameters['source'] == 'checkout',
          );
        },
      ),
      GoRoute(
        path: AppRouter.paymentHistoryPath,
        name: AppRouter.paymentHistory,
        builder: (context, state) => const PaymentHistoryPage(),
      ),
    ],
  );
}

void main() {
  const linmasUser = UserEntity(
    id: 1,
    name: 'Petugas Linmas',
    role: 'officer',
    needsDataUpdate: false,
    isDataUpdated: true,
    isInitialQuizCompleted: true,
  );

  const masyarakatUser = UserEntity(
    id: 2,
    name: 'Warga Masyarakat',
    role: 'member',
    needsDataUpdate: false,
    isDataUpdated: true,
  );

  const authLinmas = AuthAuthenticated(user: linmasUser, token: 'linmas-token');
  const authMasyarakat = AuthAuthenticated(
    user: masyarakatUser,
    token: 'member-token',
  );

  setUp(() {
    PaymentMockStore.instance.resetForTest();
  });

  group('Payment route guards (ASLINMAS & Masyarakat)', () {
    const sharedPaymentLocations = [
      AppRouter.paymentHubPath,
      '/pembayaran/layanan/pulsa',
      AppRouter.paymentConfirmPath,
      AppRouter.paymentReceiptPath,
      AppRouter.paymentHistoryPath,
    ];

    test('allows authenticated ASLINMAS to access all payment routes', () {
      for (final location in sharedPaymentLocations) {
        final redirect = AppRouter.resolveRedirect(
          authState: authLinmas,
          location: location,
          hasAllPermissions: true,
          hasCompletedSurvey: true,
        );
        expect(redirect, isNull, reason: 'ASLINMAS should reach $location');
      }
    });

    test('allows authenticated Masyarakat to access all payment routes', () {
      for (final location in sharedPaymentLocations) {
        final redirect = AppRouter.resolveRedirect(
          authState: authMasyarakat,
          location: location,
          hasAllPermissions: true,
          hasCompletedSurvey: false,
        );
        expect(redirect, isNull, reason: 'Masyarakat should reach $location');
      }
    });

    test('redirects unauthenticated user on payment routes to /welcome', () {
      final redirect = AppRouter.resolveRedirect(
        authState: const AuthUnauthenticated(),
        location: AppRouter.paymentHubPath,
        hasAllPermissions: true,
        hasCompletedSurvey: true,
      );
      expect(redirect, AppRouter.welcomePath);
    });
  });

  group('Payment models & mock store', () {
    test('catalog has 8 distinct services and seed transaction matches reference', () {
      expect(kPaymentServices.length, 8);
      expect(kPaymentServices.map((s) => s.id).toSet().length, 8);
      expect(detectIndonesianOperator('081234567890'), 'Telkomsel');
      expect(formatRupiah(15000), 'Rp 15.000');

      final initial = PaymentMockStore.instance.value;
      expect(initial.length, 1);
      expect(initial.first.title, 'Pulsa Telkomsel');
      expect(initial.first.targetNumber, '081234567890');
      expect(initial.first.total, 15000);
      expect(initial.first.status, PaymentTransactionStatus.sukses);
    });
  });

  group('Payment UI & routing flow', () {
    testWidgets(
      'Hub renders 8 services, filters locally, completes Pulsa flow and updates history',
      (tester) async {
        final router = _buildTestPaymentRouter();
        await tester.pumpWidget(
          MaterialApp.router(
            theme: AppTheme.lightTheme,
            darkTheme: AppTheme.darkTheme,
            routerConfig: router,
          ),
        );
        await tester.pumpAndSettle();

        for (final service in kPaymentServices) {
          expect(find.text(service.label), findsOneWidget);
        }
        expect(find.text('TRANSAKSI TERAKHIR'), findsOneWidget);
        expect(find.text('Pulsa Telkomsel'), findsOneWidget);
        expect(find.text('081234567890'), findsOneWidget);
        expect(find.text('Rp 15.000'), findsOneWidget);
        expect(find.text('SUKSES'), findsOneWidget);

        // Search filter
        await tester.enterText(find.byType(TextField), 'PLN');
        await tester.pumpAndSettle();
        expect(find.text('Token PLN'), findsOneWidget);
        expect(find.text('Tagihan PLN'), findsOneWidget);
        expect(find.text('Pulsa'), findsNothing);

        // Empty search state + reset
        await tester.enterText(find.byType(TextField), 'tidakada');
        await tester.pumpAndSettle();
        expect(find.text('Layanan tidak ditemukan'), findsOneWidget);
        await tester.tap(find.text('Tampilkan Semua Layanan'));
        await tester.pumpAndSettle();
        expect(find.text('Pulsa'), findsOneWidget);

        // Prepaid flow: Hub -> Pulsa -> Confirm -> Receipt -> Back to Hub
        await tester.tap(find.text('Pulsa'));
        await tester.pumpAndSettle();
        expect(find.text('Nomor HP'), findsOneWidget);

        await tester.enterText(find.byType(TextField), '081299887766');
        await tester.pumpAndSettle();
        expect(find.text('Telkomsel'), findsOneWidget);

        await tester.tap(find.text('Pulsa 25.000'));
        await tester.pumpAndSettle();

        await tester.tap(find.text('Lanjutkan'));
        await tester.pumpAndSettle();
        expect(find.text('Konfirmasi Pembayaran'), findsOneWidget);
        expect(find.text('Bayar Sekarang'), findsOneWidget);

        await tester.tap(find.text('Bayar Sekarang'));
        await tester.pumpAndSettle();
        expect(find.text('Detail Transaksi'), findsOneWidget);
        expect(find.text('Transaksi Berhasil'), findsOneWidget);
        expect(find.text('081299887766'), findsOneWidget);

        // Return from checkout receipt directly to Hub and verify new transaction appears
        await tester.tap(find.text('Selesai'));
        await tester.pumpAndSettle();

        expect(find.text('TRANSAKSI TERAKHIR'), findsOneWidget);
        expect(find.text('081299887766'), findsOneWidget);

        // Navigate to history and verify both transactions exist
        await tester.tap(find.text('Lihat Semua'));
        await tester.pumpAndSettle();
        expect(find.text('Riwayat Transaksi'), findsOneWidget);
        expect(find.text('081299887766'), findsOneWidget);
        expect(find.text('081234567890'), findsOneWidget);
      },
    );

    testWidgets(
      'Postpaid BPJS bill inquiry works in Dark Mode and advances to Confirm',
      (tester) async {
        final router = _buildTestPaymentRouter();
        await tester.pumpWidget(
          MaterialApp.router(
            theme: AppTheme.lightTheme,
            darkTheme: AppTheme.darkTheme,
            themeMode: ThemeMode.dark,
            routerConfig: router,
          ),
        );
        await tester.pumpAndSettle();

        await tester.tap(find.text('BPJS'));
        await tester.pumpAndSettle();

        await tester.enterText(find.byType(TextField), '8888801234567890');
        await tester.pumpAndSettle();

        await tester.tap(find.text('Cek Tagihan'));
        await tester.pumpAndSettle();
        expect(find.text('Tagihan Ditemukan'), findsOneWidget);

        await tester.tap(find.text('Lanjutkan'));
        await tester.pumpAndSettle();
        expect(find.text('Konfirmasi Pembayaran'), findsOneWidget);
        expect(find.text('8888801234567890'), findsOneWidget);
      },
    );
  });
}
