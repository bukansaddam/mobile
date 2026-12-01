part of 'linmas_application_bloc.dart';

enum LinmasApplicationLoadStatus { initial, loading, loaded, failure }

class LinmasApplicationState extends Equatable {
  final LinmasApplicationLoadStatus loadStatus;
  final LinmasApplicationEntity application;
  final String? errorMessage;
  final String? actionErrorMessage;
  final String? actionSuccessMessage;
  final bool isSubmitting;
  final bool isActivating;
  final AuthEntity? activatedAuth;
  final bool showBenefitIntro;
  final bool isReapplying;
  final bool isOfferDismissed;

  final List<JagaTanahRegionEntity> provinces;
  final List<JagaTanahRegionEntity> regencies;
  final List<JagaTanahRegionEntity> districts;
  final List<JagaTanahRegionEntity> villages;
  final JagaTanahRegionEntity? selectedProvince;
  final JagaTanahRegionEntity? selectedRegency;
  final JagaTanahRegionEntity? selectedDistrict;
  final JagaTanahRegionEntity? selectedVillage;
  final JagaTanahRegionLevel? loadingRegionLevel;
  final String? regionErrorMessage;

  const LinmasApplicationState({
    this.loadStatus = LinmasApplicationLoadStatus.initial,
    this.application = const LinmasApplicationEntity.empty(),
    this.errorMessage,
    this.actionErrorMessage,
    this.actionSuccessMessage,
    this.isSubmitting = false,
    this.isActivating = false,
    this.activatedAuth,
    this.showBenefitIntro = true,
    this.isReapplying = false,
    this.isOfferDismissed = false,
    this.provinces = const [],
    this.regencies = const [],
    this.districts = const [],
    this.villages = const [],
    this.selectedProvince,
    this.selectedRegency,
    this.selectedDistrict,
    this.selectedVillage,
    this.loadingRegionLevel,
    this.regionErrorMessage,
  });

  bool get canSubmitForm =>
      selectedProvince != null &&
      selectedRegency != null &&
      selectedDistrict != null &&
      selectedVillage != null &&
      !isSubmitting;

  LinmasApplicationState copyWith({
    LinmasApplicationLoadStatus? loadStatus,
    LinmasApplicationEntity? application,
    String? errorMessage,
    bool clearErrorMessage = false,
    String? actionErrorMessage,
    bool clearActionErrorMessage = false,
    String? actionSuccessMessage,
    bool clearActionSuccessMessage = false,
    bool? isSubmitting,
    bool? isActivating,
    AuthEntity? activatedAuth,
    bool clearActivatedAuth = false,
    bool? showBenefitIntro,
    bool? isReapplying,
    bool? isOfferDismissed,
    List<JagaTanahRegionEntity>? provinces,
    List<JagaTanahRegionEntity>? regencies,
    List<JagaTanahRegionEntity>? districts,
    List<JagaTanahRegionEntity>? villages,
    JagaTanahRegionEntity? selectedProvince,
    bool clearSelectedProvince = false,
    JagaTanahRegionEntity? selectedRegency,
    bool clearSelectedRegency = false,
    JagaTanahRegionEntity? selectedDistrict,
    bool clearSelectedDistrict = false,
    JagaTanahRegionEntity? selectedVillage,
    bool clearSelectedVillage = false,
    JagaTanahRegionLevel? loadingRegionLevel,
    bool clearLoadingRegionLevel = false,
    String? regionErrorMessage,
    bool clearRegionErrorMessage = false,
  }) {
    return LinmasApplicationState(
      loadStatus: loadStatus ?? this.loadStatus,
      application: application ?? this.application,
      errorMessage: clearErrorMessage
          ? null
          : (errorMessage ?? this.errorMessage),
      actionErrorMessage: clearActionErrorMessage
          ? null
          : (actionErrorMessage ?? this.actionErrorMessage),
      actionSuccessMessage: clearActionSuccessMessage
          ? null
          : (actionSuccessMessage ?? this.actionSuccessMessage),
      isSubmitting: isSubmitting ?? this.isSubmitting,
      isActivating: isActivating ?? this.isActivating,
      activatedAuth: clearActivatedAuth
          ? null
          : (activatedAuth ?? this.activatedAuth),
      showBenefitIntro: showBenefitIntro ?? this.showBenefitIntro,
      isReapplying: isReapplying ?? this.isReapplying,
      isOfferDismissed: isOfferDismissed ?? this.isOfferDismissed,
      provinces: provinces ?? this.provinces,
      regencies: regencies ?? this.regencies,
      districts: districts ?? this.districts,
      villages: villages ?? this.villages,
      selectedProvince: clearSelectedProvince
          ? null
          : (selectedProvince ?? this.selectedProvince),
      selectedRegency: clearSelectedRegency
          ? null
          : (selectedRegency ?? this.selectedRegency),
      selectedDistrict: clearSelectedDistrict
          ? null
          : (selectedDistrict ?? this.selectedDistrict),
      selectedVillage: clearSelectedVillage
          ? null
          : (selectedVillage ?? this.selectedVillage),
      loadingRegionLevel: clearLoadingRegionLevel
          ? null
          : (loadingRegionLevel ?? this.loadingRegionLevel),
      regionErrorMessage: clearRegionErrorMessage
          ? null
          : (regionErrorMessage ?? this.regionErrorMessage),
    );
  }

  @override
  List<Object?> get props => [
    loadStatus,
    application,
    errorMessage,
    actionErrorMessage,
    actionSuccessMessage,
    isSubmitting,
    isActivating,
    activatedAuth,
    showBenefitIntro,
    isReapplying,
    isOfferDismissed,
    provinces,
    regencies,
    districts,
    villages,
    selectedProvince,
    selectedRegency,
    selectedDistrict,
    selectedVillage,
    loadingRegionLevel,
    regionErrorMessage,
  ];
}
