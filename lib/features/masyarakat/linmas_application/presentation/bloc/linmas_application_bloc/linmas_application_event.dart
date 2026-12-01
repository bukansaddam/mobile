part of 'linmas_application_bloc.dart';

abstract class LinmasApplicationEvent extends Equatable {
  const LinmasApplicationEvent();

  @override
  List<Object?> get props => [];
}

class FetchLinmasApplicationEvent extends LinmasApplicationEvent {
  final int? userId;

  const FetchLinmasApplicationEvent({this.userId});

  @override
  List<Object?> get props => [userId];
}

class ProceedToLinmasFormEvent extends LinmasApplicationEvent {
  const ProceedToLinmasFormEvent();
}

class StartReapplyLinmasEvent extends LinmasApplicationEvent {
  const StartReapplyLinmasEvent();
}

class OpenLinmasBenefitInfoEvent extends LinmasApplicationEvent {
  const OpenLinmasBenefitInfoEvent();
}

class CloseLinmasBenefitInfoEvent extends LinmasApplicationEvent {
  const CloseLinmasBenefitInfoEvent();
}

class LoadLinmasProvincesEvent extends LinmasApplicationEvent {
  final bool forceRefresh;

  const LoadLinmasProvincesEvent({this.forceRefresh = false});

  @override
  List<Object?> get props => [forceRefresh];
}

class SelectLinmasProvinceEvent extends LinmasApplicationEvent {
  final JagaTanahRegionEntity region;

  const SelectLinmasProvinceEvent(this.region);

  @override
  List<Object?> get props => [region];
}

class SelectLinmasRegencyEvent extends LinmasApplicationEvent {
  final JagaTanahRegionEntity region;

  const SelectLinmasRegencyEvent(this.region);

  @override
  List<Object?> get props => [region];
}

class SelectLinmasDistrictEvent extends LinmasApplicationEvent {
  final JagaTanahRegionEntity region;

  const SelectLinmasDistrictEvent(this.region);

  @override
  List<Object?> get props => [region];
}

class SelectLinmasVillageEvent extends LinmasApplicationEvent {
  final JagaTanahRegionEntity region;

  const SelectLinmasVillageEvent(this.region);

  @override
  List<Object?> get props => [region];
}

class SubmitLinmasApplicationEvent extends LinmasApplicationEvent {
  final String? notes;

  const SubmitLinmasApplicationEvent({this.notes});

  @override
  List<Object?> get props => [notes];
}

class ActivateLinmasRoleEvent extends LinmasApplicationEvent {
  final String? deviceId;

  const ActivateLinmasRoleEvent({this.deviceId});

  @override
  List<Object?> get props => [deviceId];
}

class SnoozeLinmasOfferEvent extends LinmasApplicationEvent {
  final int userId;

  const SnoozeLinmasOfferEvent(this.userId);

  @override
  List<Object?> get props => [userId];
}

class DismissLinmasOfferEvent extends LinmasApplicationEvent {
  final int userId;

  const DismissLinmasOfferEvent(this.userId);

  @override
  List<Object?> get props => [userId];
}

class ClearLinmasApplicationFeedbackEvent extends LinmasApplicationEvent {
  const ClearLinmasApplicationFeedbackEvent();
}
