import 'package:akar/features/masyarakat/linmas_application/data/datasources/linmas_offer_local_datasource.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  group('LinmasOfferLocalDatasourceImpl', () {
    late SharedPreferences prefs;
    late LinmasOfferLocalDatasourceImpl datasource;

    setUp(() async {
      SharedPreferences.setMockInitialValues({});
      prefs = await SharedPreferences.getInstance();
      datasource = LinmasOfferLocalDatasourceImpl(prefs);
    });

    test('returns true initially for a fresh user', () {
      expect(datasource.shouldShowHomeOffer(101), isTrue);
    });

    test('snoozeOffer hides offer for 7 days then allows again', () async {
      final t0 = DateTime(2026, 11, 30, 10, 0);
      await datasource.snoozeOffer(101, now: t0);

      expect(
        datasource.shouldShowHomeOffer(
          101,
          now: t0.add(const Duration(days: 6, hours: 23)),
        ),
        isFalse,
      );
      expect(
        datasource.shouldShowHomeOffer(101, now: t0.add(const Duration(days: 7))),
        isTrue,
      );
    });

    test('dismissOfferPermanently keeps offer hidden across time', () async {
      final t0 = DateTime(2026, 11, 30, 10, 0);
      await datasource.dismissOfferPermanently(101);

      expect(datasource.shouldShowHomeOffer(101, now: t0), isFalse);
      expect(
        datasource.shouldShowHomeOffer(
          101,
          now: t0.add(const Duration(days: 365)),
        ),
        isFalse,
      );
    });

    test('isolates snooze and dismiss state per userId', () async {
      await datasource.dismissOfferPermanently(101);
      await datasource.snoozeOffer(102, now: DateTime(2026, 11, 30));

      expect(datasource.shouldShowHomeOffer(101), isFalse);
      expect(
        datasource.shouldShowHomeOffer(102, now: DateTime(2026, 12, 1)),
        isFalse,
      );
      expect(datasource.shouldShowHomeOffer(103), isTrue);
    });
  });
}
