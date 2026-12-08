import 'package:akar/features/linmas/jaga_indonesia_pintar/domain/entities/pip_assistance_entity.dart';
import 'package:akar/features/linmas/jaga_indonesia_pintar/domain/entities/pip_complaint_entity.dart';
import 'package:akar/features/linmas/mijel/data/datasources/mijel_demo_datasource.dart';
import 'package:akar/web_demo/datasources/web_demo_jaga_datasources.dart';
import 'package:akar/web_demo/store/web_demo_session_store.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  late WebDemoSessionStore store;

  setUp(() {
    store = WebDemoSessionStore.instance;
    store.reset();
    store.switchRole(WebDemoRole.linmas);
  });

  group('WebDemoBankSampahRemoteDataSource', () {
    test('returns demo bank sampah locations', () async {
      final ds = WebDemoBankSampahRemoteDataSource(
        simulatedDelay: Duration.zero,
      );

      final locations = await ds.getBankSampahMap();

      expect(locations, isNotEmpty);
      expect(locations.first.nama, isNotEmpty);
      expect(locations.first.latitude, isNotNull);
      expect(locations.first.longitude, isNotNull);
    });

    test('creates, lists, updates, and deletes deposits and resets cleanly',
        () async {
      final ds = WebDemoBankSampahRemoteDataSource(
        simulatedDelay: Duration.zero,
      );

      final initial = await ds.getMyDeposits();
      expect(initial.data, isNotEmpty);
      final initialCount = initial.data.length;

      final created = await ds.addDeposit(
        bankId: 1,
        wasteType: 'Kardus & Kertas',
        weightKg: 6.0,
        reportDate: '2026-12-08',
        notes: 'Kardus bersih terikat rapi',
      );

      expect(created.id, isNotEmpty);
      expect(created.jenisSampah, 'Kardus & Kertas');
      expect(created.beratKg, 6.0);

      final afterCreate = await ds.getMyDeposits();
      expect(afterCreate.data.length, initialCount + 1);

      final updated = await ds.updateDeposit(
        id: int.parse(created.id),
        bankId: 1,
        wasteType: 'Kardus & Kertas',
        weightKg: 7.5,
        reportDate: '2026-12-10',
        notes: 'Penyesuaian berat timbangan',
      );
      expect(updated.beratKg, 7.5);
      expect(updated.catatan, 'Penyesuaian berat timbangan');
      expect(
        updated.createdAt.toUtc(),
        DateTime.utc(2026, 12, 10, 9),
      );

      await ds.deleteDeposit(int.parse(created.id));
      final afterDelete = await ds.getMyDeposits();
      expect(afterDelete.data.length, initialCount);

      await ds.addDeposit(
        bankId: 2,
        wasteType: 'Logam & Kaleng',
        weightKg: 3.0,
        reportDate: '2026-12-08',
      );
      store.reset();
      final afterReset = await ds.getMyDeposits();
      expect(afterReset.data.length, initialCount);
    });
  });

  group('WebDemoJagaTanahRemoteDatasource', () {
    test('returns list and detail with non-empty polygon coordinates',
        () async {
      final ds = WebDemoJagaTanahRemoteDatasource(
        simulatedDelay: Duration.zero,
      );

      final list = await ds.getMyReports();
      expect(list.data, isNotEmpty);

      final detail = await ds.getReportDetail('${list.data.first.id}');
      expect(detail.entity.id, isNotEmpty);
      expect(detail.entity.title, isNotEmpty);
      expect(detail.entity.polygonPoints.length, greaterThanOrEqualTo(3));
      expect(detail.entity.hasPolygon, isTrue);
    });

    test('returns categories and baseline regions/villages', () async {
      final ds = WebDemoJagaTanahRemoteDatasource(
        simulatedDelay: Duration.zero,
      );

      final categories = await ds.getCategories();
      expect(categories, isNotEmpty);
      expect(categories.first.children, isNotEmpty);

      final provinces = await ds.getProvinces();
      expect(provinces, isNotEmpty);

      final regencies = await ds.getRegencies(provinces.first.id);
      expect(regencies, isNotEmpty);

      final districts = await ds.getDistricts(regencies.first.id);
      expect(districts, isNotEmpty);

      final villages = await ds.getVillages(districts.first.id);
      expect(villages, isNotEmpty);
    });

    test('creates, updates, deletes report and resets cleanly', () async {
      final ds = WebDemoJagaTanahRemoteDatasource(
        simulatedDelay: Duration.zero,
      );
      final initialCount = (await ds.getMyReports()).data.length;

      final created = await ds.createReport(
        title: 'Lahan Kosong RT 05',
        description: 'Perlu verifikasi patok batas timur.',
        address: 'Jl. Kenanga No. 8, Kel. Sukamaju',
        latitude: -6.4850,
        longitude: 106.8480,
        attachments: const [],
        categoryId: 1,
        subCategoryId: 101,
        type: 'polygon',
        boundaryGeojson: const <String, dynamic>{
          'type': 'Polygon',
          'coordinates': [
            [
              [106.8478, -6.4848],
              [106.8482, -6.4848],
              [106.8482, -6.4852],
              [106.8478, -6.4852],
              [106.8478, -6.4848],
            ],
          ],
        },
        estimatedArea: '450 m²',
      );

      expect(created.id, isNotNull);
      expect(created.title, 'Lahan Kosong RT 05');

      final detail = await ds.getReportDetail('${created.id}');
      expect(detail.entity.polygonPoints.length, greaterThanOrEqualTo(3));
      expect(detail.entity.estimatedArea, '450 m²');

      final updated = await ds.updateReport(
        id: '${created.id}',
        title: 'Lahan Kosong RT 05 (Revisi)',
        description: 'Pembaruan keterangan batas.',
        address: 'Jl. Kenanga No. 8, Kel. Sukamaju',
        latitude: -6.4850,
        longitude: 106.8480,
        categoryId: 1,
        type: 'polygon',
        locationAccess: 'Jalan setapak konblok',
        fieldCondition: 'Patok baru terpasang',
        dominantLandCover: 'Rumput pendek',
        visibleUsage: 'Taman warga sementara',
        usageLevel: 'Sedang',
        maintenanceStatus: 'Baru dibersihkan',
        conditionInfoSource: 'Ketua RT 05',
        tenureInfoSource: 'Buku tanah kelurahan',
        possessionMarkers: 'Pagar bambu keliling',
        conflictInfo: 'Tidak ada keberatan tetangga',
      );
      expect(updated.title, 'Lahan Kosong RT 05 (Revisi)');

      final updatedDetail = await ds.getReportDetail('${created.id}');
      expect(updatedDetail.entity.geometryType, 'polygon');
      expect(updatedDetail.entity.locationAccess, 'Jalan setapak konblok');
      expect(updatedDetail.entity.fieldCondition, 'Patok baru terpasang');
      expect(updatedDetail.entity.dominantLandCover, 'Rumput pendek');
      expect(updatedDetail.entity.visibleUsage, 'Taman warga sementara');
      expect(updatedDetail.entity.usageLevel, 'Sedang');
      expect(updatedDetail.entity.maintenanceStatus, 'Baru dibersihkan');
      expect(updatedDetail.entity.conditionInfoSource, 'Ketua RT 05');
      expect(updatedDetail.entity.tenureInfoSource, 'Buku tanah kelurahan');
      expect(updatedDetail.entity.possessionMarkers, 'Pagar bambu keliling');
      expect(updatedDetail.entity.conflictInfo, 'Tidak ada keberatan tetangga');

      await ds.deleteReport('${created.id}');
      final afterDelete = await ds.getMyReports();
      expect(afterDelete.data.length, initialCount);

      await ds.createReport(
        title: 'Laporan Sementara',
        description: 'Akan direset',
        address: 'Jl. Melati No. 1',
        latitude: -6.4810,
        longitude: 106.8440,
        attachments: const [],
        categoryId: 1,
      );
      store.reset();
      final afterReset = await ds.getMyReports();
      expect(afterReset.data.length, initialCount);
    });
  });

  group('WebDemoPipRemoteDatasource', () {
    test('submits student profile and retrieves updated assistance record',
        () async {
      final ds = WebDemoPipRemoteDatasource(
        simulatedDelay: Duration.zero,
      );

      final initial = await ds.getAssistanceRecord();
      expect(initial.eligibilityStatus, PipEligibilityStatus.eligible);

      final profile = PipStudentProfile(
        studentName: 'Bagas Pratama',
        nisn: '0123456789',
        nik: '3201000000000099',
        schoolName: 'SDN Sukamaju 01',
        educationLevel: 'SD',
        gradeClass: '5',
        parentName: 'Budi Santoso',
        parentPhone: '080000000002',
        documents: const <PipDocumentType, String>{
          PipDocumentType.fotoAnak: 'demo_assets/photos/demo_kegiatan.webp',
        },
        submittedAt: DateTime(2026, 12, 8),
      );

      final updated = await ds.submitStudentProfile(
        profile,
        isEdit: false,
      );
      expect(updated.student, isNotNull);
      expect(updated.student!.studentName, 'Bagas Pratama');
      expect(updated.stage, PipStage.waitingDecree);

      final fetched = await ds.getAssistanceRecord();
      expect(fetched.student?.nisn, '0123456789');
    });

    test('creates, lists, and fetches complaint detail and resets cleanly',
        () async {
      final ds = WebDemoPipRemoteDatasource(
        simulatedDelay: Duration.zero,
      );

      final initialPage = await ds.getComplaints();
      expect(initialPage.items, isNotEmpty);
      final initialTotal = initialPage.total;

      final created = await ds.createComplaint(
        category: PipComplaintCategory.kendalaDokumen,
        title: 'Perbaikan Penulisan Nama Sekolah',
        description: 'Mohon penyesuaian nama sekolah pada berkas siswa.',
        phoneNumber: '080000000002',
      );
      expect(created.id, isNotEmpty);
      expect(created.ticketCode, isNotEmpty);
      expect(created.title, 'Perbaikan Penulisan Nama Sekolah');

      final detail = await ds.getComplaintDetail(created.id);
      expect(detail.id, created.id);
      expect(detail.timeline, isNotEmpty);

      final afterCreate = await ds.getComplaints();
      expect(afterCreate.total, initialTotal + 1);

      store.reset();
      final afterReset = await ds.getComplaints();
      expect(afterReset.total, initialTotal);
    });
  });

  group('MijelDemoDataSourceImpl', () {
    test('works standalone and resets cleanly', () async {
      final ds = MijelDemoDataSourceImpl(
        simulatedDelay: Duration.zero,
      );

      final locations = await ds.getLocations();
      expect(locations.items, isNotEmpty);

      final initial = await ds.getMyDeposits();
      final initialCount = initial.items.length;

      final created = await ds.createDeposit(
        locationId: locations.items.first.id,
        volumeLiter: 5.0,
        reportDate: '2026-12-08',
        notes: 'Setoran demo uji coba',
      );
      expect(created.volumeLiter, 5.0);

      final afterCreate = await ds.getMyDeposits();
      expect(afterCreate.items.length, initialCount + 1);

      ds.reset();
      final afterReset = await ds.getMyDeposits();
      expect(afterReset.items.length, initialCount);
    });
  });
}
