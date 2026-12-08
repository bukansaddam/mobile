import 'package:akar/features/linmas/mijel/domain/entities/mijel_deposit_entity.dart';
import 'package:akar/features/linmas/mijel/domain/entities/mijel_location_entity.dart';
import 'package:akar/features/linmas/mijel/domain/validators/mijel_form_validators.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('MijelFormValidators', () {
    test('parseVolumeInput handles comma, dot, whitespace, and invalid input', () {
      expect(MijelFormValidators.parseVolumeInput('12,5'), 12.5);
      expect(MijelFormValidators.parseVolumeInput('8.25'), 8.25);
      expect(MijelFormValidators.parseVolumeInput(' 10 '), 10.0);
      expect(MijelFormValidators.parseVolumeInput(''), isNull);
      expect(MijelFormValidators.parseVolumeInput('abc'), isNull);
    });

    test('validateVolume enforces min 0.1, max 10000, and max 2 decimals', () {
      expect(MijelFormValidators.validateVolume(''), isNotNull);
      expect(MijelFormValidators.validateVolume('0'), isNotNull);
      expect(MijelFormValidators.validateVolume('0.05'), isNotNull);
      expect(MijelFormValidators.validateVolume('10001'), isNotNull);
      expect(MijelFormValidators.validateVolume('1.234'), isNotNull);
      expect(MijelFormValidators.validateVolume('12,5'), isNull);
      expect(MijelFormValidators.validateVolume('0.1'), isNull);
    });

    test('validateLocation requires selected location', () {
      expect(MijelFormValidators.validateLocation(null), isNotNull);
      const loc = MijelLocationEntity(
        id: 1,
        name: 'Titik Kumpul RW 04',
        address: 'Jl. Melati',
      );
      expect(MijelFormValidators.validateLocation(loc), isNull);
    });

    test('validateReportDate rejects null and future dates', () {
      final now = DateTime(2026, 12, 8);
      expect(MijelFormValidators.validateReportDate(null, now: now), isNotNull);
      expect(
        MijelFormValidators.validateReportDate(DateTime(2026, 12, 9), now: now),
        isNotNull,
      );
      expect(
        MijelFormValidators.validateReportDate(DateTime(2026, 12, 8), now: now),
        isNull,
      );
    });

    test('validateNotes rejects > 500 characters', () {
      expect(MijelFormValidators.validateNotes(null), isNull);
      expect(MijelFormValidators.validateNotes('a' * 500), isNull);
      expect(MijelFormValidators.validateNotes('a' * 501), isNotNull);
    });
  });

  group('MijelDomainEntities', () {
    test('MijelDepositStatus maps api values and MijelDepositEntity.isEditable is true only for pending', () {
      expect(MijelDepositStatus.fromApiValue('pending'), MijelDepositStatus.pending);
      expect(MijelDepositStatus.fromApiValue('verified'), MijelDepositStatus.verified);
      expect(MijelDepositStatus.fromApiValue('rejected'), MijelDepositStatus.rejected);
      expect(MijelDepositStatus.fromApiValue('unknown'), MijelDepositStatus.pending);

      MijelDepositEntity makeDeposit(MijelDepositStatus status) => MijelDepositEntity(
        id: 1,
        code: 'MJL-1',
        locationId: 1,
        locationName: 'Titik 1',
        locationAddress: 'Alamat',
        locationVillage: 'Desa',
        volumeLiter: 8.0,
        pricePerLiter: 6000.0,
        totalValue: 48000.0,
        reportDate: '2026-12-08',
        status: status,
        statusLabel: status.defaultLabel,
        createdAt: DateTime(2026, 12, 8),
        updatedAt: DateTime(2026, 12, 8),
      );

      expect(makeDeposit(MijelDepositStatus.pending).isEditable, isTrue);
      expect(makeDeposit(MijelDepositStatus.verified).isEditable, isFalse);
      expect(makeDeposit(MijelDepositStatus.rejected).isEditable, isFalse);
    });
  });
}
