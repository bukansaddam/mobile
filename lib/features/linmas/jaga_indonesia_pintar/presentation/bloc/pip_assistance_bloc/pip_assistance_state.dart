part of 'pip_assistance_bloc.dart';

abstract class PipAssistanceState extends Equatable {
  const PipAssistanceState();

  @override
  List<Object?> get props => [];
}

class PipAssistanceInitial extends PipAssistanceState {
  const PipAssistanceInitial();
}

class PipAssistanceLoading extends PipAssistanceState {
  const PipAssistanceLoading();
}

class PipAssistanceLoaded extends PipAssistanceState {
  final PipAssistanceRecord record;
  final bool isSubmitting;
  final String? actionMessage;
  final String? errorMessage;

  const PipAssistanceLoaded({
    required this.record,
    this.isSubmitting = false,
    this.actionMessage,
    this.errorMessage,
  });

  PipAssistanceLoaded copyWith({
    PipAssistanceRecord? record,
    bool? isSubmitting,
    String? actionMessage,
    String? errorMessage,
    bool clearActionMessage = false,
    bool clearErrorMessage = false,
  }) {
    return PipAssistanceLoaded(
      record: record ?? this.record,
      isSubmitting: isSubmitting ?? this.isSubmitting,
      actionMessage: clearActionMessage
          ? null
          : (actionMessage ?? this.actionMessage),
      errorMessage: clearErrorMessage
          ? null
          : (errorMessage ?? this.errorMessage),
    );
  }

  @override
  List<Object?> get props => [record, isSubmitting, actionMessage, errorMessage];
}

class PipAssistanceError extends PipAssistanceState {
  final String message;

  const PipAssistanceError(this.message);

  @override
  List<Object?> get props => [message];
}
