part of 'jaga_incinerator_form_bloc.dart';

enum JagaIncineratorFormSubmitStatus {
  idle,
  submitting,
  success,
  queuedOffline,
  failure,
}

class JagaIncineratorFormState extends Equatable {
  final List<IncineratorUnitEntity> units;
  final bool isLoadingUnits;
  final double? userLatitude;
  final double? userLongitude;
  final JagaIncineratorFormSubmitStatus submitStatus;
  final IncineratorReportEntity? savedReport;
  final String? message;
  final Map<String, List<String>> fieldErrors;

  const JagaIncineratorFormState({
    this.units = const [],
    this.isLoadingUnits = false,
    this.userLatitude,
    this.userLongitude,
    this.submitStatus = JagaIncineratorFormSubmitStatus.idle,
    this.savedReport,
    this.message,
    this.fieldErrors = const {},
  });

  IncineratorUnitEntity? get nearestUnit =>
      units.isNotEmpty ? units.first : null;

  bool get isSubmitting =>
      submitStatus == JagaIncineratorFormSubmitStatus.submitting;

  JagaIncineratorFormState copyWith({
    List<IncineratorUnitEntity>? units,
    bool? isLoadingUnits,
    double? userLatitude,
    double? userLongitude,
    JagaIncineratorFormSubmitStatus? submitStatus,
    IncineratorReportEntity? savedReport,
    String? message,
    Map<String, List<String>>? fieldErrors,
    bool clearFeedback = false,
  }) {
    return JagaIncineratorFormState(
      units: units ?? this.units,
      isLoadingUnits: isLoadingUnits ?? this.isLoadingUnits,
      userLatitude: userLatitude ?? this.userLatitude,
      userLongitude: userLongitude ?? this.userLongitude,
      submitStatus: submitStatus ?? this.submitStatus,
      savedReport: clearFeedback ? null : (savedReport ?? this.savedReport),
      message: clearFeedback ? null : (message ?? this.message),
      fieldErrors: clearFeedback
          ? const {}
          : (fieldErrors ?? this.fieldErrors),
    );
  }

  @override
  List<Object?> get props => [
    units,
    isLoadingUnits,
    userLatitude,
    userLongitude,
    submitStatus,
    savedReport,
    message,
    fieldErrors,
  ];
}
