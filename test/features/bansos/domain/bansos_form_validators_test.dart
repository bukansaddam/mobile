import 'package:akar/features/bansos/domain/entities/bansos_entities.dart';
import 'package:akar/features/bansos/domain/validators/bansos_form_validators.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('BansosFormValidators.validateAttachments', () {
    test('rejects 0 total attachments', () {
      expect(
        BansosFormValidators.validateAttachments(
          existingCount: 0,
          newPhotoCount: 0,
          existingVideoCount: 0,
          newVideoCount: 0,
        ),
        isNotNull,
      );
    });

    test('rejects more than 5 total attachments', () {
      expect(
        BansosFormValidators.validateAttachments(
          existingCount: 2,
          newPhotoCount: 4,
          existingVideoCount: 0,
          newVideoCount: 0,
        ),
        isNotNull,
      );
    });

    test('rejects more than 1 video across existing and new', () {
      expect(
        BansosFormValidators.validateAttachments(
          existingCount: 1,
          newPhotoCount: 1,
          existingVideoCount: 1,
          newVideoCount: 1,
        ),
        isNotNull,
      );
    });

    test('accepts 4 photos + 1 video', () {
      expect(
        BansosFormValidators.validateAttachments(
          existingCount: 0,
          newPhotoCount: 4,
          existingVideoCount: 0,
          newVideoCount: 1,
        ),
        isNull,
      );
    });
  });

  group('BansosFormValidators.validateReceivedDate', () {
    final now = DateTime(2026, 12, 8);
    final start = DateTime(2026, 12, 1);

    test('rejects future date', () {
      expect(
        BansosFormValidators.validateReceivedDate(
          DateTime(2026, 12, 9),
          now: now,
          programStartDate: start,
        ),
        isNotNull,
      );
    });

    test('rejects date before programStartDate', () {
      expect(
        BansosFormValidators.validateReceivedDate(
          DateTime(2026, 11, 30),
          now: now,
          programStartDate: start,
        ),
        isNotNull,
      );
    });

    test('accepts today', () {
      expect(
        BansosFormValidators.validateReceivedDate(
          DateTime(2026, 12, 8),
          now: now,
          programStartDate: start,
        ),
        isNull,
      );
    });
  });

  group('BansosFormValidators.validateGiver', () {
    test('rejects empty giverName', () {
      expect(
        BansosFormValidators.validateGiver(
          isOfficer: false,
          tier: BansosGiverTier.linmas,
          giverName: '   ',
        ),
        isNotNull,
      );
    });

    test('rejects linmas tier for officer', () {
      expect(
        BansosFormValidators.validateGiver(
          isOfficer: true,
          tier: BansosGiverTier.linmas,
          giverName: 'DPC Kota Bandung',
        ),
        isNotNull,
      );
    });

    test('requires linmas tier for member', () {
      expect(
        BansosFormValidators.validateGiver(
          isOfficer: false,
          tier: BansosGiverTier.dpc,
          giverName: 'Agus Setiawan',
        ),
        isNotNull,
      );
    });

    test('accepts valid giver for both roles', () {
      expect(
        BansosFormValidators.validateGiver(
          isOfficer: false,
          tier: BansosGiverTier.linmas,
          giverName: 'Agus Setiawan',
        ),
        isNull,
      );
      expect(
        BansosFormValidators.validateGiver(
          isOfficer: true,
          tier: BansosGiverTier.dpc,
          giverName: 'DPC Kota Bandung',
        ),
        isNull,
      );
    });
  });

  group('BansosFormValidators.validateNotes & canModifyReceipt', () {
    test('allows empty/null notes and rejects >500 chars', () {
      expect(BansosFormValidators.validateNotes(null), isNull);
      expect(BansosFormValidators.validateNotes(''), isNull);
      expect(BansosFormValidators.validateNotes('a' * 500), isNull);
      expect(BansosFormValidators.validateNotes('a' * 501), isNotNull);
    });

    test('canModifyReceipt follows program and receipt status rules', () {
      expect(
        BansosFormValidators.canModifyReceipt(
          programStatus: BansosProgramStatus.active,
          receiptStatus: BansosReceiptStatus.pending,
        ),
        isTrue,
      );
      expect(
        BansosFormValidators.canModifyReceipt(
          programStatus: BansosProgramStatus.active,
          receiptStatus: BansosReceiptStatus.localQueued,
        ),
        isTrue,
      );
      expect(
        BansosFormValidators.canModifyReceipt(
          programStatus: BansosProgramStatus.closed,
          receiptStatus: BansosReceiptStatus.localQueued,
        ),
        isTrue,
      );
      expect(
        BansosFormValidators.canModifyReceipt(
          programStatus: BansosProgramStatus.closed,
          receiptStatus: BansosReceiptStatus.pending,
        ),
        isFalse,
      );
      expect(
        BansosFormValidators.canModifyReceipt(
          programStatus: BansosProgramStatus.active,
          receiptStatus: BansosReceiptStatus.verified,
        ),
        isFalse,
      );
      expect(
        BansosFormValidators.canModifyReceipt(
          programStatus: BansosProgramStatus.active,
          receiptStatus: BansosReceiptStatus.rejected,
        ),
        isFalse,
      );
    });
  });
}
