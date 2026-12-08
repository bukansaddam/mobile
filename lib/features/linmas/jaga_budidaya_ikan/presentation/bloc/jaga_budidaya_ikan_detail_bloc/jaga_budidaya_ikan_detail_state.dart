part of 'jaga_budidaya_ikan_detail_bloc.dart';

enum JagaBudidayaIkanDetailStatus { initial, loading, loaded, failure }

class JagaBudidayaIkanDetailState extends Equatable {
  final JagaBudidayaIkanDetailStatus status;
  final BudidayaIkanReportEntity? report;
  final bool isDeleting;
  final bool deleteSuccess;
  final String? errorMessage;
  final String? actionErrorMessage;

  const JagaBudidayaIkanDetailState({
    this.status = JagaBudidayaIkanDetailStatus.initial,
    this.report,
    this.isDeleting = false,
    this.deleteSuccess = false,
    this.errorMessage,
    this.actionErrorMessage,
  });

  JagaBudidayaIkanDetailState copyWith({
    JagaBudidayaIkanDetailStatus? status,
    BudidayaIkanReportEntity? report,
    bool? isDeleting,
    bool? deleteSuccess,
    String? errorMessage,
    bool clearErrorMessage = false,
    String? actionErrorMessage,
    bool clearActionError = false,
  }) {
    return JagaBudidayaIkanDetailState(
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
