part of 'jaga_incinerator_detail_bloc.dart';

enum JagaIncineratorDetailStatus { initial, loading, loaded, failure }

class JagaIncineratorDetailState extends Equatable {
  final JagaIncineratorDetailStatus status;
  final IncineratorReportEntity? report;
  final bool isDeleting;
  final bool deleteSuccess;
  final String? errorMessage;
  final String? actionErrorMessage;

  const JagaIncineratorDetailState({
    this.status = JagaIncineratorDetailStatus.initial,
    this.report,
    this.isDeleting = false,
    this.deleteSuccess = false,
    this.errorMessage,
    this.actionErrorMessage,
  });

  JagaIncineratorDetailState copyWith({
    JagaIncineratorDetailStatus? status,
    IncineratorReportEntity? report,
    bool? isDeleting,
    bool? deleteSuccess,
    String? errorMessage,
    bool clearErrorMessage = false,
    String? actionErrorMessage,
    bool clearActionError = false,
  }) {
    return JagaIncineratorDetailState(
      status: status ?? this.status,
      report: report ?? this.report,
      isDeleting: isDeleting ?? this.isDeleting,
      deleteSuccess: deleteSuccess ?? this.deleteSuccess,
      errorMessage: clearErrorMessage
          ? null
          : (errorMessage ?? this.errorMessage),
      actionErrorMessage: clearActionError
          ? null
          : (actionErrorMessage ?? this.actionErrorMessage),
    );
  }

  @override
  List<Object?> get props => [
    status,
    report,
    isDeleting,
    deleteSuccess,
    errorMessage,
    actionErrorMessage,
  ];
}
