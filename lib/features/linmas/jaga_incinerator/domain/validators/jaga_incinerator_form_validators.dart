import 'package:akar/features/linmas/jaga_incinerator/domain/entities/incinerator_report_entity.dart';

/// Validator form Jaga Incinerator (pure Dart, tanpa ketergantungan UI).
class JagaIncineratorFormValidators {
  JagaIncineratorFormValidators._();

  static const int minTitleLength = 5;
  static const int maxTitleLength = 120;
  static const int minDescriptionLength = 10;
  static const int maxDescriptionLength = 1000;
  static const int maxAttachments = 5;
  static const int maxVideos = 1;

  static String? validateUnitSelection({
    required bool isUnregistered,
    int? unitId,
    String? customUnitName,
  }) {
    if (!isUnregistered) {
      if (unitId == null || unitId <= 0) {
        return 'Pilih unit incinerator terlebih dahulu.';
      }
      return null;
    }
    final trimmed = customUnitName?.trim() ?? '';
    if (trimmed.isEmpty) {
      return 'Nama unit atau lokasi incinerator wajib diisi.';
    }
    if (trimmed.length < 3) {
      return 'Nama unit atau lokasi minimal 3 karakter.';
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

  static String? validateLocation({
    required String address,
    double? latitude,
    double? longitude,
  }) {
    if (latitude == null || longitude == null) {
      return 'Titik koordinat GPS lokasi incinerator wajib ditentukan.';
    }
    if (address.trim().isEmpty) {
      return 'Alamat lokasi incinerator wajib diisi.';
    }
    return null;
  }

  static String? validateIssueTags({
    required IncineratorConditionStatus condition,
    required List<IncineratorIssueTag> issueTags,
  }) {
    if (condition == IncineratorConditionStatus.normal) return null;
    if (issueTags.isEmpty) {
      return 'Pilih minimal 1 komponen atau kendala yang ditemukan.';
    }
    return null;
  }

  static String? validateUrgency({
    required IncineratorConditionStatus condition,
    IncineratorUrgencyLevel? urgency,
  }) {
    if (condition == IncineratorConditionStatus.normal) return null;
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
      return 'Lampirkan minimal 1 foto bukti kondisi unit.';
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
    required IncineratorConditionStatus condition,
    required String unitLabel,
  }) {
    final cleanUnit = unitLabel.trim();
    final base = cleanUnit.isEmpty
        ? 'Kondisi ${condition.label}'
        : 'Kondisi ${condition.label} — $cleanUnit';
    if (base.length <= maxTitleLength) return base;
    return base.substring(0, maxTitleLength).trimRight();
  }
}
