import 'package:akar/features/linmas/mijel/domain/entities/mijel_location_entity.dart';

/// Validator pure Dart untuk form Catat & Ubah Setoran Mijel.
class MijelFormValidators {
  MijelFormValidators._();

  static const double minVolumeLiter = 0.1;
  static const double maxVolumeLiter = 10000.0;
  static const int maxNotesLength = 500;

  /// Mengonversi teks volume (mendukung koma `,` dan titik `.`) menjadi double.
  static double? parseVolumeInput(String? raw) {
    if (raw == null) return null;
    final normalized = raw.trim().replaceAll(',', '.');
    if (normalized.isEmpty) return null;
    return double.tryParse(normalized);
  }

  static String? validateLocation(MijelLocationEntity? location) {
    if (location == null || location.id <= 0) {
      return 'Titik kumpul mijel wajib dipilih';
    }
    return null;
  }

  static String? validateVolume(String? raw) {
    final trimmed = (raw ?? '').trim();
    if (trimmed.isEmpty) {
      return 'Volume minyak jelantah wajib diisi';
    }
    final normalized = trimmed.replaceAll(',', '.');
    final parsed = double.tryParse(normalized);
    if (parsed == null) {
      return 'Format volume tidak valid';
    }
    if (parsed < minVolumeLiter) {
      return 'Volume minyak jelantah minimal 0,1 liter';
    }
    if (parsed > maxVolumeLiter) {
      return 'Volume minyak jelantah maksimal 10.000 liter';
    }
    final parts = normalized.split('.');
    if (parts.length == 2 && parts[1].length > 2) {
      return 'Volume maksimal 2 angka di belakang koma';
    }
    return null;
  }

  static String? validateReportDate(DateTime? date, {DateTime? now}) {
    if (date == null) {
      return 'Tanggal penyetoran wajib dipilih';
    }
    final reference = now ?? DateTime.now();
    final today = DateTime(reference.year, reference.month, reference.day);
    final selected = DateTime(date.year, date.month, date.day);
    if (selected.isAfter(today)) {
      return 'Tanggal penyetoran tidak boleh melebihi hari ini';
    }
    return null;
  }

  static String? validateNotes(String? raw) {
    if (raw != null && raw.trim().length > maxNotesLength) {
      return 'Catatan maksimal $maxNotesLength karakter';
    }
    return null;
  }
}
