import 'package:akar/features/linmas/jaga_incinerator/domain/entities/incinerator_report_entity.dart';
import 'package:akar/features/linmas/jaga_incinerator/domain/validators/jaga_incinerator_form_validators.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('JagaIncineratorFormValidators', () {
    test('validates registered vs unregistered unit selection', () {
      expect(
        JagaIncineratorFormValidators.validateUnitSelection(
          isUnregistered: false,
          unitId: null,
        ),
        isNotNull,
      );
      expect(
        JagaIncineratorFormValidators.validateUnitSelection(
          isUnregistered: false,
          unitId: 1,
        ),
        isNull,
      );
      expect(
        JagaIncineratorFormValidators.validateUnitSelection(
          isUnregistered: true,
          customUnitName: 'AB',
        ),
        isNotNull,
      );
      expect(
        JagaIncineratorFormValidators.validateUnitSelection(
          isUnregistered: true,
          customUnitName: 'Incinerator TPS RW 05',
        ),
        isNull,
      );
    });

    test('validates 4-level region cascade only for unregistered units', () {
      expect(
        JagaIncineratorFormValidators.validateUnregisteredRegions(
          isUnregistered: false,
        ),
        isNull,
      );
      expect(
        JagaIncineratorFormValidators.validateUnregisteredRegions(
          isUnregistered: true,
          provinceId: '32',
          regencyId: '3273',
        ),
        isNotNull,
      );
      expect(
        JagaIncineratorFormValidators.validateUnregisteredRegions(
          isUnregistered: true,
          provinceId: '32',
          regencyId: '3273',
          districtId: '327311',
          villageId: '3273111001',
        ),
        isNull,
      );
    });

    test('requires issue tags and urgency only when condition != normal', () {
      expect(
        JagaIncineratorFormValidators.validateIssueTags(
          condition: IncineratorConditionStatus.normal,
          issueTags: const [],
        ),
        isNull,
      );
      expect(
        JagaIncineratorFormValidators.validateUrgency(
          condition: IncineratorConditionStatus.normal,
          urgency: null,
        ),
        isNull,
      );

      expect(
        JagaIncineratorFormValidators.validateIssueTags(
          condition: IncineratorConditionStatus.broken,
          issueTags: const [],
        ),
        isNotNull,
      );
      expect(
        JagaIncineratorFormValidators.validateUrgency(
          condition: IncineratorConditionStatus.broken,
          urgency: null,
        ),
        isNotNull,
      );
      expect(
        JagaIncineratorFormValidators.validateIssueTags(
          condition: IncineratorConditionStatus.maintenance,
          issueTags: const [IncineratorIssueTag.chimneySmoke],
        ),
        isNull,
      );
      expect(
        JagaIncineratorFormValidators.validateUrgency(
          condition: IncineratorConditionStatus.maintenance,
          urgency: IncineratorUrgencyLevel.medium,
        ),
        isNull,
      );
    });

    test('validates title, description, and media attachment rules', () {
      expect(JagaIncineratorFormValidators.validateTitle('abc'), isNotNull);
      expect(
        JagaIncineratorFormValidators.validateTitle('Kondisi Normal TPS'),
        isNull,
      );

      expect(
        JagaIncineratorFormValidators.validateDescription('Singkat'),
        isNotNull,
      );
      expect(
        JagaIncineratorFormValidators.validateDescription(
          'Pengecekan unit incinerator pagi hari berjalan lancar.',
        ),
        isNull,
      );

      expect(
        JagaIncineratorFormValidators.validateAttachments(
          photoCount: 0,
          videoCount: 1,
        ),
        isNotNull,
      );
      expect(
        JagaIncineratorFormValidators.validateAttachments(
          photoCount: 4,
          videoCount: 2,
        ),
        isNotNull,
      );
      expect(
        JagaIncineratorFormValidators.validateAttachments(
          photoCount: 5,
          videoCount: 1,
        ),
        isNotNull,
      );
      expect(
        JagaIncineratorFormValidators.validateAttachments(
          photoCount: 1,
          videoCount: 1,
        ),
        isNull,
      );
    });

    test('buildSuggestedTitle builds concise title within maxTitleLength', () {
      final title = JagaIncineratorFormValidators.buildSuggestedTitle(
        condition: IncineratorConditionStatus.normal,
        unitLabel: 'Incinerator TPS RW 04',
      );
      expect(
        title,
        equals('Kondisi Beroperasi Normal — Incinerator TPS RW 04'),
      );
    });
  });
}
