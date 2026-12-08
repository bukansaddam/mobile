import 'package:akar/features/linmas/jaga_budidaya_ikan/domain/entities/budidaya_ikan_report_entity.dart';

/// Validator form Jaga Budidaya Ikan (pure Dart, tanpa ketergantungan UI).
class JagaBudidayaIkanFormValidators {
  JagaBudidayaIkanFormValidators._();

  static const int minTitleLength = 5;
  static const int maxTitleLength = 120;
  static const int minDescriptionLength = 10;
  static const int maxDescriptionLength = 1000;
  static const int maxAttachments = 5;
  static const int maxVideos = 1;

  static String? validateSiteSelection({
    required bool isUnregistered,
    int? siteId,
    String? customSiteName,
  }) {
    if (!isUnregistered) {
      if (siteId == null || siteId <= 0) {
        return 'Pilih lokasi budidaya ikan terlebih dahulu.';
      }
      return null;
    }
    final trimmed = customSiteName?.trim() ?? '';
    if (trimmed.isEmpty) {
      return 'Nama lokasi, kolam, atau pokdakan wajib diisi.';
    }
    if (trimmed.length < 3) {
      return 'Nama lokasi budidaya minimal 3 karakter.';
    }
    return null;
  }

  static String? validateUnregisteredRegions({
    required bool isUnregistered,
    String? provinceId,
    String? regencyId,
    String? districtId,
    String? villageId,
  }) {
    if (!isUnregistered) return null;
    if ((provinceId ?? '').trim().isEmpty ||
        (regencyId ?? '').trim().isEmpty ||
        (districtId ?? '').trim().isEmpty ||
        (villageId ?? '').trim().isEmpty) {
      return 'Lengkapi wilayah Provinsi, Kab/Kota, Kecamatan, dan Desa/Kelurahan.';
    }
    return null;
  }

  static String? validateFishType(BudidayaIkanFishType? fishType) {
    if (fishType == null) {
      return 'Pilih jenis ikan atau komoditas budidaya.';
    }
    return null;
  }

  static String? validateCultivationStage(BudidayaIkanStage? stage) {
    if (stage == null) {
      return 'Pilih fase budidaya saat ini.';
    }
    return null;
  }

  static String? validateIssueTags({
    required BudidayaIkanConditionStatus condition,
    required List<BudidayaIkanIssueTag> issueTags,
  }) {
    if (condition == BudidayaIkanConditionStatus.normal) return null;
    if (issueTags.isEmpty) {
      return 'Pilih minimal 1 kendala yang ditemukan di lokasi.';
    }
    return null;
  }

  static String? validateUrgency({
    required BudidayaIkanConditionStatus condition,
    BudidayaIkanUrgencyLevel? urgency,
  }) {
    if (condition == BudidayaIkanConditionStatus.normal) return null;
    if (urgency == null) {
      return 'Pilih tingkat urgensi penanganan.';
    }
    return null;
  }

  static String? validateTitle(String? value) {
    final trimmed = value?.trim() ?? '';
    if (trimmed.isEmpty) {
      return 'Judul atau ringkasan laporan wajib diisi.';
    }
    if (trimmed.length < minTitleLength) {
      return 'Judul minimal $minTitleLength karakter.';
    }
    if (trimmed.length > maxTitleLength) {
      return 'Judul maksimal $maxTitleLength karakter.';
    }
    return null;
  }

  static String? validateDescription(String? value) {
    final trimmed = value?.trim() ?? '';
    if (trimmed.isEmpty) {
      return 'Catatan lapangan wajib diisi.';
    }
    if (trimmed.length < minDescriptionLength) {
      return 'Catatan lapangan minimal $minDescriptionLength karakter.';
    }
    if (trimmed.length > maxDescriptionLength) {
      return 'Catatan lapangan maksimal $maxDescriptionLength karakter.';
    }
    return null;
  }

  static String? validateAttachments({
    required int photoCount,
    required int videoCount,
  }) {
    if (photoCount < 1) {
      return 'Lampirkan minimal 1 foto bukti kondisi kolam.';
    }
    if (videoCount > maxVideos) {
      return 'Maksimal $maxVideos video per laporan.';
    }
    if (photoCount + videoCount > maxAttachments) {
      return 'Maksimal $maxAttachments lampiran per laporan.';
    }
    return null;
  }

  static String buildSuggestedTitle({
    required BudidayaIkanConditionStatus condition,
    required String siteLabel,
  }) {
    final cleanSite = siteLabel.trim();
    final base = cleanSite.isEmpty
        ? 'Kondisi ${condition.label}'
        : 'Kondisi ${condition.label} — $cleanSite';
    if (base.length <= maxTitleLength) return base;
    return base.substring(0, maxTitleLength).trimRight();
  }
}
