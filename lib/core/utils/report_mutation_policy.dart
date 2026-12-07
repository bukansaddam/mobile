import 'package:akar/features/linmas/activation/domain/entities/activation_activity.dart';

/// Policy terpusat untuk menentukan apakah laporan atau aktivasi masih dapat diubah/dihapus.
class ReportMutationPolicy {
  ReportMutationPolicy._();

  static const Set<String> _editableStatuses = {
    'pending',
    'new',
    'created',
    'submitted',
  };

  /// Mengembalikan `true` jika status laporan masih pada tahap awal yang dapat diedit/dihapus.
  static bool canModifyStatus(String? status) {
    final normalized = (status ?? '').trim().toLowerCase();
    return _editableStatuses.contains(normalized);
  }

  /// Mengembalikan `true` jika status aktivasi belum selesai dan tidak dibatalkan.
  static bool canModifyActivationStatus(ActivationStatus status) {
    return status == ActivationStatus.terjadwal ||
        status == ActivationStatus.sedangBerjalan;
  }
}
