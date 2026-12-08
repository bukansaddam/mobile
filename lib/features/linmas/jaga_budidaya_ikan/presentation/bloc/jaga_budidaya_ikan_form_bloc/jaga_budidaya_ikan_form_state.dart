part of 'jaga_budidaya_ikan_form_bloc.dart';

enum JagaBudidayaIkanFormSubmitStatus {
  idle,
  submitting,
  success,
  queuedOffline,
  failure,
}

class JagaBudidayaIkanFormState extends Equatable {
  final List<BudidayaIkanSiteEntity> sites;
  final bool isLoadingSites;
  final double? userLatitude;
  final double? userLongitude;
  final JagaBudidayaIkanFormSubmitStatus submitStatus;
  final BudidayaIkanReportEntity? savedReport;
  final String? message;
  final Map<String, List<String>>? fieldErrors;

  const JagaBudidayaIkanFormState({
    this.sites = const [],
    this.isLoadingSites = false,
    this.userLatitude,
    this.userLongitude,
    this.submitStatus = JagaBudidayaIkanFormSubmitStatus.idle,
    this.savedReport,
    this.message,
    this.fieldErrors,
  });

  bool get isSubmitting =>
      submitStatus == JagaBudidayaIkanFormSubmitStatus.submitting;

  JagaBudidayaIkanFormState copyWith({
    List<BudidayaIkanSiteEntity>? sites,
    bool? isLoadingSites,
    double? userLatitude,
    double? userLongitude,
    JagaBudidayaIkanFormSubmitStatus? submitStatus,
    BudidayaIkanReportEntity? savedReport,
    String? message,
    Map<String, List<String>>? fieldErrors,
    bool clearFeedback = false,
  }) {
    return JagaBudidayaIkanFormState(
      sites: sites ?? this.sites,
      isLoadingSites: isLoadingSites ?? this.isLoadingSites,
      userLatitude: userLatitude ?? this.userLatitude,
      userLongitude: userLongitude ?? this.userLongitude,
      submitStatus: submitStatus ?? this.submitStatus,
      savedReport: clearFeedback ? null : (savedReport ?? this.savedReport),
      message: clearFeedback ? null : (message ?? this.message),
      fieldErrors: clearFeedback ? null : (fieldErrors ?? this.fieldErrors),
    );
  }

  @override
  List<Object?> get props => [
    sites,
    isLoadingSites,
    userLatitude,
    userLongitude,
    submitStatus,
    savedReport,
    message,
    fieldErrors,
  ];
}
