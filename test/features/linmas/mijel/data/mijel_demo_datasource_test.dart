import 'package:akar/core/errors/exceptions.dart';
import 'package:akar/features/linmas/mijel/data/datasources/mijel_demo_datasource.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  late MijelDemoDataSourceImpl demo;

  setUp(() {
    demo = MijelDemoDataSourceImpl(simulatedDelay: Duration.zero);
  });

  test('seeds 4 locations and 4 deposits matching FigCraft specimen totals', () async {
    final locationsRes = await demo.getLocations();
    expect(locationsRes.defaultPricePerLiter, 6000.0);
    expect(locationsRes.items, hasLength(4));

    final depositsRes = await demo.getMyDeposits();
    expect(depositsRes.items, hasLength(4));
    expect(depositsRes.summary.totalDeposits, 4);
    expect(depositsRes.summary.totalVolumeLiter, 48.5);
    expect(depositsRes.summary.totalValue, 291000.0);
    expect(depositsRes.summary.pricePerLiter, 6000.0);
  });

  test('supports location filter, sort by volume, and date_from/date_to filtering', () async {
    final byLocation = await demo.getMyDeposits(locationId: 1);
    expect(byLocation.items, hasLength(1));
    expect(byLocation.summary.totalVolumeLiter, 12.5);

    final sortedByVolume = await demo.getMyDeposits(
      sortBy: 'volume',
      sortDirection: 'desc',
    );
    expect(sortedByVolume.items.first.volumeLiter, 20.0);

    final futureRange = await demo.getMyDeposits(
      dateFrom: '2099-01-01',
      dateTo: '2099-01-31',
    );
    expect(futureRange.items, isEmpty);
    expect(futureRange.summary.totalDeposits, 0);
  });

  test('supports create with idempotency, pending update/delete, and 409 on verified/rejected', () async {
    final created = await demo.createDeposit(
      locationId: 1,
      volumeLiter: 5.0,
      reportDate: '2026-12-08',
      notes: 'Uji demo',
      idempotencyKey: 'demo-key-1',
    );
    expect(created.status, 'pending');
    expect(created.totalValue, 30000.0);

    final deduped = await demo.createDeposit(
      locationId: 1,
      volumeLiter: 5.0,
      reportDate: '2026-12-08',
      idempotencyKey: 'demo-key-1',
    );
    expect(deduped.id, created.id);

    final updated = await demo.updateDeposit(
      id: created.id,
      locationId: 2,
      volumeLiter: 10.0,
      reportDate: '2026-12-08',
      removePhoto: true,
    );
    expect(updated.volumeLiter, 10.0);
    expect(updated.totalValue, 60000.0);
    expect(updated.photoUrl, isNull);

    await demo.deleteDeposit(created.id);
    final afterDelete = await demo.getMyDeposits();
    expect(afterDelete.items, hasLength(4));

    await expectLater(
      demo.updateDeposit(
        id: 42, // seeded verified
        locationId: 1,
        volumeLiter: 10.0,
        reportDate: '2026-12-08',
      ),
      throwsA(
        isA<ServerException>().having((e) => e.statusCode, 'statusCode', 409),
      ),
    );

    await expectLater(
      demo.deleteDeposit(37), // seeded rejected
      throwsA(
        isA<ServerException>().having((e) => e.statusCode, 'statusCode', 409),
      ),
    );
  });
}
