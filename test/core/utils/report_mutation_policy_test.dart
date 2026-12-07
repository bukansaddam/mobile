import 'package:akar/core/utils/report_mutation_policy.dart';
import 'package:akar/features/linmas/activation/domain/entities/activation_activity.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('ReportMutationPolicy.canModifyStatus', () {
    test('returns true for editable initial statuses (case-insensitive)', () {
      expect(ReportMutationPolicy.canModifyStatus('pending'), isTrue);
      expect(ReportMutationPolicy.canModifyStatus('PENDING'), isTrue);
      expect(ReportMutationPolicy.canModifyStatus('  Pending  '), isTrue);
      expect(ReportMutationPolicy.canModifyStatus('new'), isTrue);
      expect(ReportMutationPolicy.canModifyStatus('NEW'), isTrue);
      expect(ReportMutationPolicy.canModifyStatus('created'), isTrue);
      expect(ReportMutationPolicy.canModifyStatus('submitted'), isTrue);
    });

    test('returns false for empty, null, or processed statuses', () {
      expect(ReportMutationPolicy.canModifyStatus(''), isFalse);
      expect(ReportMutationPolicy.canModifyStatus('   '), isFalse);
      expect(ReportMutationPolicy.canModifyStatus(null), isFalse);
      expect(ReportMutationPolicy.canModifyStatus('verified'), isFalse);
      expect(ReportMutationPolicy.canModifyStatus('in_progress'), isFalse);
      expect(ReportMutationPolicy.canModifyStatus('resolved'), isFalse);
      expect(ReportMutationPolicy.canModifyStatus('rejected'), isFalse);
      expect(ReportMutationPolicy.canModifyStatus('completed'), isFalse);
    });
  });

  group('ReportMutationPolicy.canModifyActivationStatus', () {
    test('returns true for terjadwal and sedangBerjalan', () {
      expect(
        ReportMutationPolicy.canModifyActivationStatus(
          ActivationStatus.terjadwal,
        ),
        isTrue,
      );
      expect(
        ReportMutationPolicy.canModifyActivationStatus(
          ActivationStatus.sedangBerjalan,
        ),
        isTrue,
      );
    });

    test('returns false for selesai and dibatalkan', () {
      expect(
        ReportMutationPolicy.canModifyActivationStatus(
          ActivationStatus.selesai,
        ),
        isFalse,
      );
      expect(
        ReportMutationPolicy.canModifyActivationStatus(
          ActivationStatus.dibatalkan,
        ),
        isFalse,
      );
    });
  });
}
