import 'package:akar/features/bansos/domain/entities/bansos_entities.dart';

class BansosFormValidators {
  BansosFormValidators._();

  static const int maxAttachments = 5;
  static const int maxVideos = 1;
  static const int maxNotesLength = 500;
  static const int maxGiverNameLength = 150;

  static String? validateGiver({
    required bool isOfficer,
    required BansosGiverTier tier,
    required String? giverName,
  }) {
    final trimmed = (giverName ?? '').trim();
    if (trimmed.isEmpty) {
      return isOfficer
          ? 'Unit atau pengurus pemberi wajib diisi.'
          : 'Pemberi bantuan (Anggota Linmas) wajib dipilih atau diisi.';
    }
    if (trimmed.length > maxGiverNameLength) {
      return 'Nama pemberi maksimal $maxGiverNameLength karakter.';
    }
    if (isOfficer && tier == BansosGiverTier.linmas) {
      return 'Pilih tingkatan pemberi (DPC, DPD, DPW, DPP, atau Lainnya).';
    }
    if (!isOfficer && tier != BansosGiverTier.linmas) {
      return 'Pemberi untuk warga harus berasal dari Anggota Linmas.';
    }
    return null;
  }

  static String? validateReceivedDate(
    DateTime? date, {
    DateTime? now,
    DateTime? programStartDate,
  }) {
    if (date == null) {
      return 'Tanggal terima wajib diisi.';
    }
    final ref = now ?? DateTime.now();
    final today = DateTime(ref.year, ref.month, ref.day);
    final selected = DateTime(date.year, date.month, date.day);

    if (selected.isAfter(today)) {
      return 'Tanggal terima tidak boleh melebihi hari ini.';
    }
    if (programStartDate != null) {
      final start = DateTime(
        programStartDate.year,
        programStartDate.month,
        programStartDate.day,
      );
      if (selected.isBefore(start)) {
        return 'Tanggal terima tidak boleh sebelum periode program dimulai.';
      }
    }
    return null;
  }

  static String? validateAttachments({
    required int existingCount,
    required int newPhotoCount,
    required int existingVideoCount,
    required int newVideoCount,
  }) {
    final total = existingCount + newPhotoCount + newVideoCount;
    final totalVideos = existingVideoCount + newVideoCount;

    if (total < 1) {
      return 'Wajib menyertakan minimal 1 foto atau video bukti penerimaan.';
    }
    if (total > maxAttachments) {
      return 'Maksimal $maxAttachments lampiran per laporan.';
    }
    if (totalVideos > maxVideos) {
      return 'Maksimal $maxVideos video per laporan.';
    }
    return null;
  }

  static String? validateNotes(String? notes) {
    final trimmed = (notes ?? '').trim();
    if (trimmed.length > maxNotesLength) {
      return 'Catatan maksimal $maxNotesLength karakter.';
    }
    return null;
  }

  static bool canModifyReceipt({
    required BansosProgramStatus programStatus,
    required BansosReceiptStatus receiptStatus,
  }) {
    if (receiptStatus == BansosReceiptStatus.localQueued) {
      return true;
    }
    return programStatus == BansosProgramStatus.active &&
        receiptStatus == BansosReceiptStatus.pending;
  }
}
