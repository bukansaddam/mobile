import 'package:akar/features/masyarakat/linmas_application/domain/entities/linmas_application_entity.dart';
import 'package:akar/features/payment/presentation/models/payment_models.dart';
import 'package:akar/features/payment/presentation/state/payment_mock_store.dart';
import 'package:akar/features/survey/data/models/survey_model.dart';
import 'package:akar/features/vouchers/domain/entities/voucher_status.dart';
import 'package:akar/web_demo/datasources/web_demo_masyarakat_datasources.dart';
import 'package:akar/web_demo/services/demo_location_provider.dart';
import 'package:akar/web_demo/store/web_demo_session_store.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';

void main() {
  late WebDemoSessionStore store;

  setUp(() {
    store = WebDemoSessionStore.instance;
    store.reset();
    PaymentMockStore.instance.reset();
  });

  group('WebDemoAnnouncementRemoteDatasource', () {
    test('returns seeded announcements and filters by category and isPinned', () async {
      final ds = WebDemoAnnouncementRemoteDatasource();

      final all = await ds.getAnnouncements();
      expect(all.success, isTrue);
      expect(all.data.length, 2);

      final pinned = await ds.getAnnouncements(isPinned: true);
      expect(pinned.data.length, 1);
      expect(pinned.data.first.isPinned, isTrue);

      final social = await ds.getAnnouncements(category: 'Sosial');
      expect(social.data.length, 1);
      expect(social.data.first.category, 'Sosial');
    });
  });

  group('WebDemoComplaintRemoteDatasource', () {
    test('creating a complaint appears in getMyComplaints and getComplaintDetail', () async {
      final ds = WebDemoComplaintRemoteDatasource();
      final initial = await ds.getMyComplaints();
      final initialCount = initial.data.length;

      final created = await ds.createComplaint(
        title: 'Saluran Air Tersumbat',
        description: 'Air meluap saat hujan deras di depan pos ronda.',
        address: 'Jl. Diponegoro No. 22, Bandung',
        latitude: -6.9175,
        longitude: 107.6191,
        attachments: const [],
        category: 'Infrastruktur',
      );

      expect(created.id, isNotNull);
      expect(created.title, 'Saluran Air Tersumbat');

      final afterCreate = await ds.getMyComplaints();
      expect(afterCreate.data.length, initialCount + 1);
      expect(afterCreate.data.first.title, 'Saluran Air Tersumbat');

      final detail = await ds.getComplaintDetail(created.id.toString());
      expect(detail.complaint.id, created.id);
      expect(detail.complaint.title, 'Saluran Air Tersumbat');
      expect(detail.location?.address, 'Jl. Diponegoro No. 22, Bandung');
    });

    test('supports categories, public search, update, and delete', () async {
      final ds = WebDemoComplaintRemoteDatasource();
      final categories = await ds.getIncidentCategories();
      expect(categories, isNotEmpty);

      final publicSearch = await ds.getPublicComplaints(query: 'Lampu');
      expect(publicSearch.data, isNotEmpty);

      final targetId = publicSearch.data.first.id.toString();
      final updated = await ds.updateComplaint(
        id: targetId,
        title: 'Lampu Jalan Sudah Diperbaiki Sebagian',
        description: 'Tinggal satu titik di ujung gang.',
        address: 'Jl. Melati RT 02/RW 04',
        latitude: -6.4819,
        longitude: 106.8448,
      );
      expect(updated.title, 'Lampu Jalan Sudah Diperbaiki Sebagian');

      await ds.deleteComplaint(id: targetId);
      final remaining = await ds.getMyComplaints();
      expect(remaining.data.any((e) => e.id.toString() == targetId), isFalse);
    });
  });

  group('WebDemoLocation datasources', () {
    test('fetches suggestions and resolves coordinates/addresses from DemoLocationProvider', () async {
      final remote = WebDemoLocationRemoteDataSource();
      final native = WebDemoLocationNativeDataSource();

      final suggestions = await remote.fetchSuggestions('Bandung');
      expect(suggestions, isNotEmpty);
      expect(suggestions.first.displayName, contains('Bandung'));

      final address = await native.getAddressFromLatLng(
        const LatLng(-6.9175, 107.6191),
      );
      expect(address, contains('Citarum'));

      final coords = await native.getCoordinatesFromAddress('Gambir');
      expect(coords.latitude, closeTo(-6.1754, 0.01));

      final current = await native.getCurrentPosition();
      expect(current, DemoLocationProvider.defaultLatLng);
    });
  });

  group('WebDemoLinmasApplicationRemoteDatasource', () {
    test('submitApplication updates getMyApplication and activateLinmasRole switches role', () async {
      final ds = WebDemoLinmasApplicationRemoteDatasource();

      final submitted = await ds.submitApplication(
        const SubmitLinmasApplicationParams(
          provinceId: '32',
          regencyId: '3273',
          districtId: '327301',
          villageId: '3273011001',
          notes: 'Siap bertugas menjaga keamanan lingkungan.',
        ),
      );
      expect(submitted.status, 'pending');
      expect(submitted.notes, 'Siap bertugas menjaga keamanan lingkungan.');

      final current = await ds.getMyApplication();
      expect(current.status, 'pending');
      expect(current.provinceId, '32');

      final auth = await ds.activateLinmasRole(deviceId: 'web-demo-device');
      expect(store.activeRole, WebDemoRole.linmas);
      expect(auth.user.id, store.userForRole(WebDemoRole.linmas).id);
    });
  });

  group('WebDemoSurveyRemoteDatasource', () {
    test('submitSurveyAnswers records submission and updates survey status', () async {
      final ds = WebDemoSurveyRemoteDatasource();

      final initialSurveys = await ds.getSurveys();
      expect(initialSurveys.data, isNotEmpty);
      final surveyId = initialSurveys.data.first.id;

      final ok = await ds.submitSurveyAnswers(
        surveyId: surveyId,
        request: const SurveySubmitRequestModel(
          answers: [
            SurveyQuestionAnswerModel(questionId: 1, value: 'Sangat Baik'),
          ],
        ),
      );
      expect(ok, isTrue);
      expect(store.submittedSurveyIds, contains(surveyId));

      final afterSubmit = await ds.getSurveys();
      expect(
        afterSubmit.data.firstWhere((s) => s.id == surveyId).status,
        'completed',
      );

      final quiz = await ds.getInitialQuiz();
      expect(quiz.success, isTrue);
      expect(await ds.submitInitialQuizAnswers(<String, dynamic>{}), isTrue);
    });
  });

  group('WebDemoNotificationRemoteDatasource', () {
    test('markAllAsRead drops unread count to 0', () async {
      final ds = WebDemoNotificationRemoteDatasource();

      final before = await ds.getNotificationCount();
      expect(before.unreadCount, greaterThan(0));

      await ds.markAllAsRead();

      final after = await ds.getNotificationCount();
      expect(after.unreadCount, 0);

      final page = await ds.getNotifications(unreadOnly: true);
      expect(page.items, isEmpty);
    });
  });

  group('WebDemoVoucherRemoteDatasource', () {
    test('redeemVoucher creates active voucher and deducts user points', () async {
      final ds = WebDemoVoucherRemoteDatasource();
      final startingPoints = store.activeUser.points;

      final result = await ds.redeemVoucher(
        notes: 'Penukaran sembako RW 04',
        idempotencyKey: 'idem-demo-1',
      );

      expect(result.voucher.status, VoucherStatus.active);
      expect(result.remainingPoints, lessThan(startingPoints));

      final page = await ds.getMyVouchers(status: VoucherStatus.active);
      expect(page.items.length, 1);
      expect(page.items.first.code, result.voucher.code);
    });
  });

  group('Session and MockStore reset', () {
    test('reset() restores initial seed counts across Group 2 and PaymentMockStore', () async {
      final complaintDs = WebDemoComplaintRemoteDatasource();
      final notifDs = WebDemoNotificationRemoteDatasource();
      final voucherDs = WebDemoVoucherRemoteDatasource();
      final surveyDs = WebDemoSurveyRemoteDatasource();

      final initialComplaintCount = (await complaintDs.getMyComplaints()).data.length;
      final initialUnread = (await notifDs.getNotificationCount()).unreadCount;
      final initialPaymentCount = PaymentMockStore.instance.value.length;

      await complaintDs.createComplaint(
        title: 'Laporan Sementara',
        description: 'Uji reset',
        address: 'Jl. Uji No. 1',
        latitude: -6.9,
        longitude: 107.6,
        attachments: const [],
      );
      await notifDs.markAllAsRead();
      await voucherDs.redeemVoucher(idempotencyKey: 'idem-reset');
      await surveyDs.submitSurveyAnswers(
        surveyId: 1,
        request: const SurveySubmitRequestModel(),
      );
      PaymentMockStore.instance.recordCompletedCheckout(
        draft: PaymentCheckoutDraft(
          service: kPaymentServices.first,
          productTitle: 'Pulsa 10rb',
          targetNumber: '08123456789',
          providerName: 'Telkomsel',
          amount: 10000,
          adminFee: 0,
        ),
        method: kPaymentMethods.first,
      );

      store.reset();
      PaymentMockStore.instance.reset();

      expect((await complaintDs.getMyComplaints()).data.length, initialComplaintCount);
      expect((await notifDs.getNotificationCount()).unreadCount, initialUnread);
      expect((await voucherDs.getMyVouchers()).items, isEmpty);
      expect(store.submittedSurveyIds, isEmpty);
      expect(PaymentMockStore.instance.value.length, initialPaymentCount);
    });

    test('seeded LinmasApplication normalizes submitted to pending', () async {
      final appDs = WebDemoLinmasApplicationRemoteDatasource();
      final app = await appDs.getMyApplication();
      expect(app.status, 'pending');
      expect(
        WebDemoSessionStore.instance.linmasApplications.first['status'],
        'pending',
      );
    });
  });
}
