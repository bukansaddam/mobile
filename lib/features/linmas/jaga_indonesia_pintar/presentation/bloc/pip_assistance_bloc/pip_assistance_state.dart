part of 'pip_assistance_bloc.dart';

sealed class PipAssistanceState extends Equatable {
  const PipAssistanceState();

  @override
  List<Object?> get props => const [];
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
  final int submissionCount;
  final String? actionMessage;
  final String? errorMessage;
  final Map<String, String> fieldErrors;

  const PipAssistanceLoaded({
    required this.record,
    this.isSubmitting = false,
    this.submissionCount = 0,
    this.actionMessage,
    this.errorMessage,
    this.fieldErrors = const {},
  });

  PipAssistanceLoaded copyWith({
    PipAssistanceRecord? record,
    bool? isSubmitting,
    int? submissionCount,
    String? actionMessage,
    String? errorMessage,
    Map<String, String>? fieldErrors,
    bool clearActionMessage = false,
    bool clearErrorMessage = false,
  }) {
    return PipAssistanceLoaded(
      record: record ?? this.record,
      isSubmitting: isSubmitting ?? this.isSubmitting,
      submissionCount: submissionCount ?? this.submissionCount,
      actionMessage: clearActionMessage
          ? null
          : (actionMessage ?? this.actionMessage),
      errorMessage: clearErrorMessage
          ? null
          : (errorMessage ?? this.errorMessage),
      fieldErrors: fieldErrors ?? this.fieldErrors,
    );
  }

  @override
  List<Object?> get props => [
    record,
    isSubmitting,
    submissionCount,
    actionMessage,
    errorMessage,
    fieldErrors,
  ];
}

class PipAssistanceError extends PipAssistanceState {
  final String message;

  const PipAssistanceError(this.message);

  @override
  List<Object?> get props => [message];
}
