part of 'mijel_bloc.dart';

sealed class MijelEvent extends Equatable {
  const MijelEvent();

  @override
  List<Object?> get props => const [];
}

class FetchMijelDepositsEvent extends MijelEvent {
  final bool isRefresh;

  const FetchMijelDepositsEvent({this.isRefresh = false});

  @override
  List<Object?> get props => [isRefresh];
}

class LoadMoreMijelDepositsEvent extends MijelEvent {
  const LoadMoreMijelDepositsEvent();
}

class ApplyMijelFilterEvent extends MijelEvent {
  final MijelSortBy? sortBy;
  final MijelSortDirection? sortDirection;
  final int? locationId;
  final String? locationName;
  final bool clearLocation;

  const ApplyMijelFilterEvent({
    this.sortBy,
    this.sortDirection,
    this.locationId,
    this.locationName,
    this.clearLocation = false,
  });

  @override
  List<Object?> get props => [
    sortBy,
    sortDirection,
    locationId,
    locationName,
    clearLocation,
  ];
}

class ResetMijelFilterEvent extends MijelEvent {
  const ResetMijelFilterEvent();
}

class FetchMijelLocationsEvent extends MijelEvent {
  final bool fetchGps;

  const FetchMijelLocationsEvent({this.fetchGps = true});

  @override
  List<Object?> get props => [fetchGps];
}

class CreateMijelDepositEvent extends MijelEvent {
  final int locationId;
  final String locationName;
  final double volumeLiter;
  final String reportDate;
  final String? notes;
  final String? photoPath;

  const CreateMijelDepositEvent({
    required this.locationId,
    required this.locationName,
    required this.volumeLiter,
    required this.reportDate,
    this.notes,
    this.photoPath,
  });

  @override
  List<Object?> get props => [
    locationId,
    locationName,
    volumeLiter,
    reportDate,
    notes,
    photoPath,
  ];
}

class UpdateMijelDepositEvent extends MijelEvent {
  final int id;
  final int locationId;
  final double volumeLiter;
  final String reportDate;
  final String? notes;
  final String? photoPath;
  final bool removePhoto;

  const UpdateMijelDepositEvent({
    required this.id,
    required this.locationId,
    required this.volumeLiter,
    required this.reportDate,
    this.notes,
    this.photoPath,
    this.removePhoto = false,
  });

  @override
  List<Object?> get props => [
    id,
    locationId,
    volumeLiter,
    reportDate,
    notes,
    photoPath,
    removePhoto,
  ];
}

class DeleteMijelDepositEvent extends MijelEvent {
  final int id;

  const DeleteMijelDepositEvent(this.id);

  @override
  List<Object?> get props => [id];
}

class FetchMijelAnalisisEvent extends MijelEvent {
  final DateTime? dateFrom;
  final DateTime? dateTo;

  const FetchMijelAnalisisEvent({this.dateFrom, this.dateTo});

  @override
  List<Object?> get props => [dateFrom, dateTo];
}

class ClearMijelActionFeedbackEvent extends MijelEvent {
  const ClearMijelActionFeedbackEvent();
}

class ResetMijelSessionEvent extends MijelEvent {
  const ResetMijelSessionEvent();
}
