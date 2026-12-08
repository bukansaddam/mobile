import 'package:akar/features/linmas/jaga_budidaya_ikan/domain/entities/budidaya_ikan_report_entity.dart';
import 'package:akar/features/linmas/jaga_budidaya_ikan/domain/validators/jaga_budidaya_ikan_form_validators.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('BudidayaIkan Domain Enums & Entities', () {
    test('BudidayaIkanFishType parses API values and defaults to other', () {
      expect(BudidayaIkanFishType.fromApi('lele'), BudidayaIkanFishType.lele);
      expect(BudidayaIkanFishType.fromApi('NILA'), BudidayaIkanFishType.nila);
      expect(
        BudidayaIkanFishType.fromApi('gurame'),
        BudidayaIkanFishType.gurame,
      );
      expect(BudidayaIkanFishType.fromApi('patin'), BudidayaIkanFishType.patin);
      expect(BudidayaIkanFishType.fromApi('mas'), BudidayaIkanFishType.mas);
      expect(BudidayaIkanFishType.fromApi('udang'), BudidayaIkanFishType.udang);
      expect(
        BudidayaIkanFishType.fromApi('unknown_fish'),
        BudidayaIkanFishType.other,
      );
      expect(BudidayaIkanFishType.fromApi(''), isNull);
    });

    test('BudidayaIkanStage parses API values', () {
      expect(
        BudidayaIkanStage.fromApi('preparation'),
        BudidayaIkanStage.preparation,
      );
      expect(BudidayaIkanStage.fromApi('seeding'), BudidayaIkanStage.seeding);
      expect(BudidayaIkanStage.fromApi('grow_out'), BudidayaIkanStage.growOut);
      expect(BudidayaIkanStage.fromApi('harvest'), BudidayaIkanStage.harvest);
      expect(BudidayaIkanStage.fromApi('empty'), BudidayaIkanStage.empty);
      expect(BudidayaIkanStage.fromApi(null), isNull);
    });

    test('BudidayaIkanConditionStatus parses API values', () {
      expect(
        BudidayaIkanConditionStatus.fromApi('normal'),
        BudidayaIkanConditionStatus.normal,
      );
      expect(
        BudidayaIkanConditionStatus.fromApi('maintenance'),
        BudidayaIkanConditionStatus.maintenance,
      );
      expect(
        BudidayaIkanConditionStatus.fromApi('critical'),
        BudidayaIkanConditionStatus.critical,
      );
      expect(
        BudidayaIkanConditionStatus.fromApi('inactive'),
        BudidayaIkanConditionStatus.inactive,
      );
    });

    test('BudidayaIkanReportStatus tracks editability and stepIndex', () {
      expect(BudidayaIkanReportStatus.newReport.isEditable, isTrue);
      expect(BudidayaIkanReportStatus.pending.isEditable, isTrue);
      expect(BudidayaIkanReportStatus.verified.isEditable, isFalse);
      expect(BudidayaIkanReportStatus.inProgress.isEditable, isFalse);
      expect(BudidayaIkanReportStatus.completed.isEditable, isFalse);
      expect(BudidayaIkanReportStatus.rejected.isEditable, isFalse);
      expect(BudidayaIkanReportStatus.cancelled.isEditable, isFalse);

      expect(BudidayaIkanReportStatus.pending.stepIndex, 0);
      expect(BudidayaIkanReportStatus.verified.stepIndex, 1);
      expect(BudidayaIkanReportStatus.inProgress.stepIndex, 2);
      expect(BudidayaIkanReportStatus.completed.stepIndex, 3);
      expect(BudidayaIkanReportStatus.rejected.stepIndex, -1);
    });

    test('BudidayaIkanSummaryEntity computes problemOrInactiveCount', () {
      const summary = BudidayaIkanSummaryEntity(
        totalReports: 12,
        normalCount: 7,
        maintenanceCount: 2,
        criticalCount: 2,
        inactiveCount: 1,
        verifiedCount: 9,
      );
      expect(summary.problemOrInactiveCount, 3);
    });
  });

  group('JagaBudidayaIkanFormValidators', () {
    test('validates registered vs unregistered site selection', () {
      expect(
        JagaBudidayaIkanFormValidators.validateSiteSelection(
          isUnregistered: false,
          siteId: null,
        ),
        isNotNull,
      );
      expect(
        JagaBudidayaIkanFormValidators.validateSiteSelection(
          isUnregistered: false,
          siteId: 1,
        ),
        isNull,
      );
      expect(
        JagaBudidayaIkanFormValidators.validateSiteSelection(
          isUnregistered: true,
          customSiteName: 'AB',
        ),
        isNotNull,
      );
      expect(
        JagaBudidayaIkanFormValidators.validateSiteSelection(
          isUnregistered: true,
          customSiteName: 'Kolam Pokdakan Karya',
        ),
        isNull,
      );
    });

    test('validates 4-level region cascade only when unregistered', () {
      expect(
        JagaBudidayaIkanFormValidators.validateUnregisteredRegions(
          isUnregistered: false,
        ),
        isNull,
      );
      expect(
        JagaBudidayaIkanFormValidators.validateUnregisteredRegions(
          isUnregistered: true,
          provinceId: '32',
          regencyId: '3273',
          districtId: '327311',
          villageId: '',
        ),
        isNotNull,
      );
      expect(
        JagaBudidayaIkanFormValidators.validateUnregisteredRegions(
          isUnregistered: true,
          provinceId: '32',
          regencyId: '3273',
          districtId: '327311',
          villageId: '3273111001',
        ),
        isNull,
      );
    });

    test('validates fishType and cultivationStage required', () {
      expect(JagaBudidayaIkanFormValidators.validateFishType(null), isNotNull);
      expect(
        JagaBudidayaIkanFormValidators.validateFishType(
          BudidayaIkanFishType.lele,
        ),
        isNull,
      );
      expect(
        JagaBudidayaIkanFormValidators.validateCultivationStage(null),
        isNotNull,
      );
      expect(
        JagaBudidayaIkanFormValidators.validateCultivationStage(
          BudidayaIkanStage.growOut,
        ),
        isNull,
      );
    });

    test('validates conditional issueTags and urgency only when not normal', () {
      expect(
        JagaBudidayaIkanFormValidators.validateIssueTags(
          condition: BudidayaIkanConditionStatus.normal,
          issueTags: const [],
        ),
        isNull,
      );
      expect(
        JagaBudidayaIkanFormValidators.validateUrgency(
          condition: BudidayaIkanConditionStatus.normal,
          urgency: null,
        ),
        isNull,
      );

      expect(
        JagaBudidayaIkanFormValidators.validateIssueTags(
          condition: BudidayaIkanConditionStatus.critical,
          issueTags: const [],
        ),
        isNotNull,
      );
      expect(
        JagaBudidayaIkanFormValidators.validateUrgency(
          condition: BudidayaIkanConditionStatus.critical,
          urgency: null,
        ),
        isNotNull,
      );
      expect(
        JagaBudidayaIkanFormValidators.validateIssueTags(
          condition: BudidayaIkanConditionStatus.critical,
          issueTags: const [BudidayaIkanIssueTag.waterQuality],
        ),
        isNull,
      );
      expect(
        JagaBudidayaIkanFormValidators.validateUrgency(
          condition: BudidayaIkanConditionStatus.critical,
          urgency: BudidayaIkanUrgencyLevel.high,
        ),
        isNull,
      );
    });

    test('validates title, description, and attachments limits', () {
      expect(JagaBudidayaIkanFormValidators.validateTitle('Abc'), isNotNull);
      expect(
        JagaBudidayaIkanFormValidators.validateTitle('Kolam Bioflok Normal'),
        isNull,
      );
      expect(
        JagaBudidayaIkanFormValidators.validateDescription('Terlalu p'),
        isNotNull,
      );
      expect(
        JagaBudidayaIkanFormValidators.validateDescription(
          'Air kolam jernih dan ikan aktif makan.',
        ),
        isNull,
      );
      expect(
        JagaBudidayaIkanFormValidators.validateAttachments(
          photoCount: 0,
          videoCount: 1,
        ),
        isNotNull,
      );
      expect(
        JagaBudidayaIkanFormValidators.validateAttachments(
          photoCount: 1,
          videoCount: 2,
        ),
        isNotNull,
      );
      expect(
        JagaBudidayaIkanFormValidators.validateAttachments(
          photoCount: 5,
          videoCount: 1,
        ),
        isNotNull,
      );
      expect(
        JagaBudidayaIkanFormValidators.validateAttachments(
          photoCount: 2,
          videoCount: 1,
        ),
        isNull,
      );
    });
  });
}
