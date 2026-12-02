part of 'data_update_bloc.dart';

sealed class DataUpdateEvent extends Equatable {
  const DataUpdateEvent();

  @override
  List<Object?> get props => const [];
}

class LoadDataUpdateProfileEvent extends DataUpdateEvent {
  const LoadDataUpdateProfileEvent();
}

class ScanKtpForDataUpdateEvent extends DataUpdateEvent {
  final File photo;

  const ScanKtpForDataUpdateEvent(this.photo);

  @override
  List<Object?> get props => [photo.path];
}

class ClearScannedKtpEvent extends DataUpdateEvent {
  const ClearScannedKtpEvent();
}

class ClearFieldErrorEvent extends DataUpdateEvent {
  final String fieldKey;

  const ClearFieldErrorEvent(this.fieldKey);

  @override
  List<Object?> get props => [fieldKey];
}

class SubmitDataUpdateEvent extends DataUpdateEvent {
  final SubmitDataUpdateParams params;

  const SubmitDataUpdateEvent(this.params);

  @override
  List<Object?> get props => [params];
}
