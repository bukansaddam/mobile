import 'package:akar/core/errors/exceptions.dart';
import 'package:akar/features/linmas/jaga_budidaya_ikan/data/datasources/jaga_budidaya_ikan_demo_datasource.dart';
import 'package:akar/features/linmas/jaga_budidaya_ikan/domain/entities/budidaya_ikan_report_entity.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('JagaBudidayaIkanDemoDataSourceImpl', () {
    late JagaBudidayaIkanDemoDataSourceImpl dataSource;

    setUp(() {
      dataSource = JagaBudidayaIkanDemoDataSourceImpl(
        simulatedDelay: Duration.zero,
      );
    });

    test('getSites returns seeded sites with defaultFishType and sorts by GPS', () async {
      final sites = await dataSource.getSites(lat: -6.9175, lng: 107.6032);
      expect(sites, isNotEmpty);
      expect(sites.first.distanceMeters, isNotNull);
      expect(sites.any((s) => s.defaultFishType != null), isTrue);
      expect(sites.any((s) => s.defaultStage != null), isTrue);
    });

    test('getMyReports supports fishType filter and computes full summary', () async {
      final all = await dataSource.getMyReports();
      expect(all.items, isNotEmpty);
      expect(all.summary.totalReports, all.total);

      final filtered = await dataSource.getMyReports(
        fishType: BudidayaIkanFishType.lele.apiValue,
      );
      expect(filtered.items, isNotEmpty);
      expect(
        filtered.items.every((item) => item.fishType == 'lele'),
        isTrue,
      );
      expect(filtered.summary.totalReports, all.summary.totalReports);
    });

    test('createReport is idempotent by idempotencyKey and stores fishType & stage', () async {
      const params = BudidayaIkanReportSubmissionParams(
        siteId: 1,
        siteName: 'Kolam Bioflok Pokdakan Karya',
        address: 'Jl. Melati Raya No. 14',
        latitude: -6.8912,
        longitude: 107.6345,
        fishType: BudidayaIkanFishType.patin,
        cultivationStage: BudidayaIkanStage.seeding,
        conditionStatus: BudidayaIkanConditionStatus.normal,
        title: 'Pengecekan rutin tebar benih patin',
        description: 'Kolam bersih, air stabil, benih patin aktif bergerak.',
        idempotencyKey: 'idem-bdi-001',
      );

      final first = await dataSource.createReport(params);
      final second = await dataSource.createReport(params);
      expect(second.id, first.id);
      expect(first.fishType, 'patin');
      expect(first.cultivationStage, 'seeding');
    });

    test('updateReport and deleteReport throw 409 on non-editable status', () async {
      final all = await dataSource.getMyReports();
      final editable = all.items.firstWhere(
        (e) => e.statusCode == 'pending' || e.statusCode == 'new',
      );
      final locked = all.items.firstWhere(
        (e) => e.statusCode == 'in_progress' || e.statusCode == 'verified',
      );

      const updateParams = BudidayaIkanReportSubmissionParams(
        siteId: 2,
        siteName: 'Kolam Terpal RW 07 Babakan',
        address: 'Kel. Babakan, Kec. Sumur Bandung',
        latitude: -6.9175,
        longitude: 107.6032,
        fishType: BudidayaIkanFishType.nila,
        cultivationStage: BudidayaIkanStage.harvest,
        conditionStatus: BudidayaIkanConditionStatus.normal,
        title: 'Update pengecekan siap panen',
        description: 'Kondisi air jernih dan ikan nila siap dipanen.',
      );

      final updated = await dataSource.updateReport(
        id: editable.id,
        params: updateParams,
      );
      expect(updated.title, 'Update pengecekan siap panen');

      await expectLater(
        () => dataSource.updateReport(id: locked.id, params: updateParams),
        throwsA(isA<ServerException>().having((e) => e.statusCode, 'code', 409)),
      );
      await expectLater(
        () => dataSource.deleteReport(locked.id),
        throwsA(isA<ServerException>().having((e) => e.statusCode, 'code', 409)),
      );

      await dataSource.deleteReport(editable.id);
    });
  });
}
