import 'package:akar/core/errors/exceptions.dart';
import 'package:akar/features/linmas/jaga_incinerator/data/datasources/jaga_incinerator_demo_datasource.dart';
import 'package:akar/features/linmas/jaga_incinerator/domain/entities/incinerator_report_entity.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('JagaIncineratorDemoDataSourceImpl', () {
    late JagaIncineratorDemoDataSourceImpl ds;

    setUp(() {
      ds = JagaIncineratorDemoDataSourceImpl(simulatedDelay: Duration.zero);
    });

    test('seeds units and reports with summary counts and supports filtering', () async {
      final units = await ds.getUnits();
      expect(units.length, equals(5));

      final all = await ds.getMyReports();
      expect(all.items.length, equals(5));
      expect(all.summary.totalReports, equals(5));
      expect(all.summary.normalCount, equals(2));
      expect(all.summary.maintenanceCount, equals(1));
      expect(all.summary.brokenCount, equals(1));
      expect(all.summary.inactiveCount, equals(1));

      final brokenOnly = await ds.getMyReports(condition: 'broken');
      expect(brokenOnly.items.length, equals(1));
      expect(brokenOnly.items.first.conditionStatus, equals('broken'));

      final searched = await ds.getMyReports(search: 'Cempaka');
      expect(searched.items.length, equals(1));
    });

    test('createReport deduplicates by idempotencyKey and supports unregistered units', () async {
      const params = IncineratorReportSubmissionParams(
        unitId: null,
        unitName: 'Incinerator TPS Baru',
        customUnitName: 'Incinerator TPS Baru',
        provinceId: '32',
        provinceName: 'Jawa Barat',
        regencyId: '3273',
        regencyName: 'Kota Bandung',
        districtId: '327311',
        districtName: 'Cibeunying Kidul',
        villageId: '3273111001',
        villageName: 'Sukamaju',
        address: 'Jl. Baru No. 9',
        latitude: -6.89,
        longitude: 107.63,
        conditionStatus: IncineratorConditionStatus.broken,
        urgencyLevel: IncineratorUrgencyLevel.high,
        issueTags: [IncineratorIssueTag.burnChamber],
        title: 'Ruang bakar retak',
        description: 'Ditemukan retakan pada dinding ruang bakar.',
        attachmentPaths: ['/tmp/foto.webp'],
        idempotencyKey: 'idem-inc-1',
      );

      final first = await ds.createReport(params);
      final second = await ds.createReport(params);
      expect(first.id, equals(second.id));
      expect(first.isUnregisteredUnit, isTrue);

      final list = await ds.getMyReports();
      expect(list.items.length, equals(6));
    });

    test('updateReport and deleteReport enforce pending/new editability (409 otherwise)', () async {
      // ID 104 in seeded demo data has status 'in_progress' -> 409 on edit & delete
      await expectLater(
        () => ds.deleteReport(104),
        throwsA(isA<ServerException>().having((e) => e.statusCode, 'statusCode', 409)),
      );

      // ID 105 in seeded demo data has status 'pending' -> editable & deletable
      final updated = await ds.updateReport(
        id: 105,
        params: const IncineratorReportSubmissionParams(
          unitId: 3,
          unitName: 'Incinerator RW 02 Cempaka',
          provinceId: '32',
          provinceName: 'Jawa Barat',
          regencyId: '3273',
          regencyName: 'Kota Bandung',
          districtId: '327311',
          districtName: 'Cibeunying Kidul',
          villageId: '3273111003',
          villageName: 'Cempaka Putih',
          address: 'Balai Warga RW 02',
          latitude: -6.89412,
          longitude: 107.6389,
          conditionStatus: IncineratorConditionStatus.normal,
          title: 'Sudah normal kembali',
          description: 'Cerobong sudah dibersihkan dan beroperasi normal.',
        ),
      );
      expect(updated.conditionStatus, equals('normal'));

      await ds.deleteReport(105);
      final listAfter = await ds.getMyReports();
      expect(listAfter.items.any((r) => r.id == 105), isFalse);
    });
  });
}
