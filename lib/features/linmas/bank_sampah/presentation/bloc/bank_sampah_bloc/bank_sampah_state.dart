part of 'bank_sampah_bloc.dart';

enum BankSampahSortBy {
  date('date', 'Tanggal', AkarIconName.calendar),
  weight('weight', 'Bobot', AkarIconName.scale),
  price('price', 'Nilai', AkarIconName.wallet),
  time('time', 'Waktu', AkarIconName.clock);

  final String apiValue;
  final String label;
  final AkarIconName icon;
  const BankSampahSortBy(this.apiValue, this.label, this.icon);

  static BankSampahSortBy fromApiValue(String? val) {
    return BankSampahSortBy.values.firstWhere(
      (e) => e.apiValue == val,
      orElse: () => BankSampahSortBy.date,
    );
  }
}

enum BankSampahSortDirection {
  desc('desc', 'Menurun', AkarIconName.chevronDown),
  asc('asc', 'Menaik', AkarIconName.chevronUp);

  final String apiValue;
  final String label;
  final AkarIconName icon;
  const BankSampahSortDirection(this.apiValue, this.label, this.icon);

  static BankSampahSortDirection fromApiValue(String? val) {
    return BankSampahSortDirection.values.firstWhere(
      (e) => e.apiValue == val,
      orElse: () => BankSampahSortDirection.desc,
    );
  }
}

enum BankSampahSortOption {
  terbaru(
    'Terbaru',
    AkarIconName.clock,
    BankSampahSortBy.date,
    BankSampahSortDirection.desc,
  ),
  terlama(
    'Terlama',
    AkarIconName.hourglass,
    BankSampahSortBy.date,
    BankSampahSortDirection.asc,
  ),
  bobotTerbanyak(
    'Bobot Terbanyak',
    AkarIconName.chevronUp,
    BankSampahSortBy.weight,
    BankSampahSortDirection.desc,
  ),
  bobotTersedikit(
    'Bobot Tersedikit',
    AkarIconName.chevronDown,
    BankSampahSortBy.weight,
    BankSampahSortDirection.asc,
  ),
  nilaiTertinggi(
    'Nilai Tertinggi',
    AkarIconName.wallet,
    BankSampahSortBy.price,
    BankSampahSortDirection.desc,
  );

  final String label;
  final AkarIconName icon;
  final BankSampahSortBy sortBy;
  final BankSampahSortDirection sortDirection;
  const BankSampahSortOption(
    this.label,
    this.icon,
    this.sortBy,
    this.sortDirection,
  );
}

abstract class BankSampahState extends Equatable {
  const BankSampahState();

  @override
  List<Object?> get props => [];
}

class BankSampahInitial extends BankSampahState {}

class BankSampahLoading extends BankSampahState {}

class BankSampahLoaded extends BankSampahState {
  final BankSampahPaginatedEntity paginatedEntity;

  const BankSampahLoaded(this.paginatedEntity);

  @override
  List<Object?> get props => [paginatedEntity];
}

class BankSampahFailure extends BankSampahState {
  final String message;

  const BankSampahFailure(this.message);

  @override
  List<Object?> get props => [message];
}

class BankSampahActionLoading extends BankSampahState {}

class BankSampahActionSuccess extends BankSampahState {
  final BankSampahReportEntity? report;
  final BankSampahLocationEntity? location;
  final String message;

  const BankSampahActionSuccess({
    this.report,
    this.location,
    required this.message,
  });

  @override
  List<Object?> get props => [report, location, message];
}

class BankSampahActionFailure extends BankSampahState {
  final String message;

  const BankSampahActionFailure(this.message);

  @override
  List<Object?> get props => [message];
}
