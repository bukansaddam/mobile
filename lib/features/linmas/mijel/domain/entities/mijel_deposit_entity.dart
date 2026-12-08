import 'package:equatable/equatable.dart';

/// Status verifikasi setoran minyak jelantah.
enum MijelDepositStatus {
  pending('pending', 'Menunggu'),
  verified('verified', 'Terverifikasi'),
  rejected('rejected', 'Ditolak');

  final String apiValue;
  final String defaultLabel;

  const MijelDepositStatus(this.apiValue, this.defaultLabel);

  static MijelDepositStatus fromApiValue(String? value) {
    final normalized = (value ?? '').trim().toLowerCase();
    for (final status in MijelDepositStatus.values) {
      if (status.apiValue == normalized) return status;
    }
    return MijelDepositStatus.pending;
  }
}

/// Kriteria pengurutan daftar setoran Mijel.
enum MijelSortBy {
  date('date', 'Tanggal'),
  volume('volume', 'Volume (L)'),
  value('value', 'Nilai (Rp)');

  final String apiValue;
  final String label;

  const MijelSortBy(this.apiValue, this.label);
}

/// Arah pengurutan daftar setoran Mijel.
enum MijelSortDirection {
  desc('desc', 'Terbesar ke Terkecil'),
  asc('asc', 'Terkecil ke Terbesar');

  final String apiValue;
  final String label;

  const MijelSortDirection(this.apiValue, this.label);
}

/// Ringkasan agregat setoran Mijel dari server.
class MijelSummaryEntity extends Equatable {
  final int totalDeposits;
  final double totalVolumeLiter;
  final double totalValue;
  final double verifiedVolumeLiter;
  final double verifiedValue;
  final double pendingVolumeLiter;
  final double pendingValue;

  /// Tarif aktif per liter dari server (nullable bila server belum mengirim).
  final double? pricePerLiter;

  const MijelSummaryEntity({
    this.totalDeposits = 0,
    this.totalVolumeLiter = 0.0,
    this.totalValue = 0.0,
    this.verifiedVolumeLiter = 0.0,
    this.verifiedValue = 0.0,
    this.pendingVolumeLiter = 0.0,
    this.pendingValue = 0.0,
    this.pricePerLiter,
  });

  static const MijelSummaryEntity empty = MijelSummaryEntity();

  @override
  List<Object?> get props => [
    totalDeposits,
    totalVolumeLiter,
    totalValue,
    verifiedVolumeLiter,
    verifiedValue,
    pendingVolumeLiter,
    pendingValue,
    pricePerLiter,
  ];
}

/// Entitas domain untuk satu record setoran minyak jelantah.
class MijelDepositEntity extends Equatable {
  final int id;
  final String code;
  final int locationId;
  final String locationName;
  final String locationAddress;
  final String locationVillage;
  final double volumeLiter;
  final double pricePerLiter;
  final double totalValue;
  final String reportDate;
  final MijelDepositStatus status;
  final String statusLabel;
  final String? rejectionReason;
  final String? notes;
  final String? photoUrl;
  final DateTime createdAt;
  final DateTime updatedAt;

  const MijelDepositEntity({
    required this.id,
    required this.code,
    required this.locationId,
    required this.locationName,
    required this.locationAddress,
    required this.locationVillage,
    required this.volumeLiter,
    required this.pricePerLiter,
    required this.totalValue,
    required this.reportDate,
    required this.status,
    required this.statusLabel,
    this.rejectionReason,
    this.notes,
    this.photoUrl,
    required this.createdAt,
    required this.updatedAt,
  });

  /// Hanya status `pending` (`Menunggu`) yang diizinkan untuk diubah atau dihapus.
  bool get isEditable => status == MijelDepositStatus.pending;

  @override
  List<Object?> get props => [
    id,
    code,
    locationId,
    locationName,
    locationAddress,
    locationVillage,
    volumeLiter,
    pricePerLiter,
    totalValue,
    reportDate,
    status,
    statusLabel,
    rejectionReason,
    notes,
    photoUrl,
    createdAt,
    updatedAt,
  ];
}

/// Hasil paginasi daftar setoran Mijel beserta ringkasannya.
class MijelPaginatedDepositsEntity extends Equatable {
  final List<MijelDepositEntity> items;
  final MijelSummaryEntity summary;
  final int total;
  final int currentPage;
  final int perPage;
  final int lastPage;

  const MijelPaginatedDepositsEntity({
    this.items = const [],
    this.summary = MijelSummaryEntity.empty,
    this.total = 0,
    this.currentPage = 1,
    this.perPage = 10,
    this.lastPage = 1,
  });

  bool get hasNextPage => currentPage < lastPage;

  @override
  List<Object?> get props => [
    items,
    summary,
    total,
    currentPage,
    perPage,
    lastPage,
  ];
}
