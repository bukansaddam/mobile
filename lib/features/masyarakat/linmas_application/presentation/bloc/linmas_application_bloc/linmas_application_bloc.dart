import 'package:bloc/bloc.dart';
import 'package:equatable/equatable.dart';
import 'package:akar/features/auth/domain/entities/auth_entity.dart';
import 'package:akar/features/linmas/jaga_tanah/domain/entities/jaga_tanah_region_entity.dart';
// shortcut: reuse GetJagaTanahRegionsUsecase lintas fitur, ekstrak ke core/region jika fitur ke-3 butuh master wilayah
import 'package:akar/features/linmas/jaga_tanah/domain/usecases/get_jaga_tanah_regions_usecase.dart';
import 'package:akar/features/masyarakat/linmas_application/data/datasources/linmas_offer_local_datasource.dart';
import 'package:akar/features/masyarakat/linmas_application/domain/entities/linmas_application_entity.dart';
import 'package:akar/features/masyarakat/linmas_application/domain/usecases/activate_linmas_role_usecase.dart';
import 'package:akar/features/masyarakat/linmas_application/domain/usecases/get_my_linmas_application_usecase.dart';
import 'package:akar/features/masyarakat/linmas_application/domain/usecases/submit_linmas_application_usecase.dart';

part 'linmas_application_event.dart';
part 'linmas_application_state.dart';

class LinmasApplicationBloc
    extends Bloc<LinmasApplicationEvent, LinmasApplicationState> {
  final GetMyLinmasApplicationUsecase getMyApplicationUsecase;
  final SubmitLinmasApplicationUsecase submitApplicationUsecase;
  final ActivateLinmasRoleUsecase activateLinmasRoleUsecase;
  final GetJagaTanahRegionsUsecase regionsUsecase;
  final LinmasOfferLocalDatasource offerLocalDatasource;

  LinmasApplicationBloc({
    required this.getMyApplicationUsecase,
    required this.submitApplicationUsecase,
    required this.activateLinmasRoleUsecase,
    required this.regionsUsecase,
    required this.offerLocalDatasource,
  }) : super(const LinmasApplicationState()) {
    on<FetchLinmasApplicationEvent>(_onFetch);
    on<ProceedToLinmasFormEvent>(_onProceedToForm);
    on<StartReapplyLinmasEvent>(_onStartReapply);
    on<OpenLinmasBenefitInfoEvent>(_onOpenBenefitInfo);
    on<CloseLinmasBenefitInfoEvent>(_onCloseBenefitInfo);
    on<LoadLinmasProvincesEvent>(_onLoadProvinces);
    on<SelectLinmasProvinceEvent>(_onSelectProvince);
    on<SelectLinmasRegencyEvent>(_onSelectRegency);
    on<SelectLinmasDistrictEvent>(_onSelectDistrict);
    on<SelectLinmasVillageEvent>(_onSelectVillage);
    on<SubmitLinmasApplicationEvent>(_onSubmit);
    on<ActivateLinmasRoleEvent>(_onActivate);
    on<SnoozeLinmasOfferEvent>(_onSnoozeOffer);
    on<DismissLinmasOfferEvent>(_onDismissOffer);
    on<ClearLinmasApplicationFeedbackEvent>(_onClearFeedback);
  }

  Future<void> _onFetch(
    FetchLinmasApplicationEvent event,
    Emitter<LinmasApplicationState> emit,
  ) async {
    final offerDismissed = event.userId != null
        ? !offerLocalDatasource.shouldShowHomeOffer(event.userId!)
        : state.isOfferDismissed;

    emit(
      state.copyWith(
        loadStatus: LinmasApplicationLoadStatus.loading,
        isOfferDismissed: offerDismissed,
        clearErrorMessage: true,
      ),
    );

    final result = await getMyApplicationUsecase();
    result.fold(
      (failure) => emit(
        state.copyWith(
          loadStatus: LinmasApplicationLoadStatus.failure,
          errorMessage: failure.message,
        ),
      ),
      (entity) {
        final isFreshApplicant = entity.status == LinmasApplicationStatus.none;
        emit(
          state.copyWith(
            loadStatus: LinmasApplicationLoadStatus.loaded,
            application: entity,
            showBenefitIntro: isFreshApplicant ? state.showBenefitIntro : false,
            isReapplying: false,
            clearErrorMessage: true,
          ),
        );
      },
    );
  }

  void _onProceedToForm(
    ProceedToLinmasFormEvent event,
    Emitter<LinmasApplicationState> emit,
  ) {
    emit(state.copyWith(showBenefitIntro: false, isReapplying: false));
    if (state.provinces.isEmpty) {
      add(const LoadLinmasProvincesEvent());
    }
  }

  void _onStartReapply(
    StartReapplyLinmasEvent event,
    Emitter<LinmasApplicationState> emit,
  ) {
    emit(state.copyWith(showBenefitIntro: false, isReapplying: true));
    if (state.provinces.isEmpty) {
      add(const LoadLinmasProvincesEvent());
    }
  }

  void _onOpenBenefitInfo(
    OpenLinmasBenefitInfoEvent event,
    Emitter<LinmasApplicationState> emit,
  ) {
    emit(state.copyWith(showBenefitIntro: true));
  }

  void _onCloseBenefitInfo(
    CloseLinmasBenefitInfoEvent event,
    Emitter<LinmasApplicationState> emit,
  ) {
    emit(state.copyWith(showBenefitIntro: false));
  }

  Future<void> _onLoadProvinces(
    LoadLinmasProvincesEvent event,
    Emitter<LinmasApplicationState> emit,
  ) async {
    emit(
      state.copyWith(
        loadingRegionLevel: JagaTanahRegionLevel.province,
        clearRegionErrorMessage: true,
      ),
    );
    final result = await regionsUsecase.getProvinces(
      forceRefresh: event.forceRefresh,
    );
    result.fold(
      (failure) => emit(
        state.copyWith(
          clearLoadingRegionLevel: true,
          regionErrorMessage: failure.message,
        ),
      ),
      (items) => emit(
        state.copyWith(clearLoadingRegionLevel: true, provinces: items),
      ),
    );
  }

  Future<void> _onSelectProvince(
    SelectLinmasProvinceEvent event,
    Emitter<LinmasApplicationState> emit,
  ) async {
    emit(
      state.copyWith(
        selectedProvince: event.region,
        clearSelectedRegency: true,
        clearSelectedDistrict: true,
        clearSelectedVillage: true,
        regencies: const [],
        districts: const [],
        villages: const [],
        loadingRegionLevel: JagaTanahRegionLevel.regency,
        clearRegionErrorMessage: true,
      ),
    );
    final result = await regionsUsecase.getRegencies(event.region.id);
    result.fold(
      (failure) => emit(
        state.copyWith(
          clearLoadingRegionLevel: true,
          regionErrorMessage: failure.message,
        ),
      ),
      (items) => emit(
        state.copyWith(clearLoadingRegionLevel: true, regencies: items),
      ),
    );
  }

  Future<void> _onSelectRegency(
    SelectLinmasRegencyEvent event,
    Emitter<LinmasApplicationState> emit,
  ) async {
    emit(
      state.copyWith(
        selectedRegency: event.region,
        clearSelectedDistrict: true,
        clearSelectedVillage: true,
        districts: const [],
        villages: const [],
        loadingRegionLevel: JagaTanahRegionLevel.district,
        clearRegionErrorMessage: true,
      ),
    );
    final result = await regionsUsecase.getDistricts(event.region.id);
    result.fold(
      (failure) => emit(
        state.copyWith(
          clearLoadingRegionLevel: true,
          regionErrorMessage: failure.message,
        ),
      ),
      (items) => emit(
        state.copyWith(clearLoadingRegionLevel: true, districts: items),
      ),
    );
  }

  Future<void> _onSelectDistrict(
    SelectLinmasDistrictEvent event,
    Emitter<LinmasApplicationState> emit,
  ) async {
    emit(
      state.copyWith(
        selectedDistrict: event.region,
        clearSelectedVillage: true,
        villages: const [],
        loadingRegionLevel: JagaTanahRegionLevel.village,
        clearRegionErrorMessage: true,
      ),
    );
    final result = await regionsUsecase.getVillages(event.region.id);
    result.fold(
      (failure) => emit(
        state.copyWith(
          clearLoadingRegionLevel: true,
          regionErrorMessage: failure.message,
        ),
      ),
      (items) =>
          emit(state.copyWith(clearLoadingRegionLevel: true, villages: items)),
    );
  }

  void _onSelectVillage(
    SelectLinmasVillageEvent event,
    Emitter<LinmasApplicationState> emit,
  ) {
    emit(
      state.copyWith(
        selectedVillage: event.region,
        clearRegionErrorMessage: true,
      ),
    );
  }

  Future<void> _onSubmit(
    SubmitLinmasApplicationEvent event,
    Emitter<LinmasApplicationState> emit,
  ) async {
    if (state.isSubmitting) return;
    final province = state.selectedProvince;
    final regency = state.selectedRegency;
    final district = state.selectedDistrict;
    final village = state.selectedVillage;
    if (province == null ||
        regency == null ||
        district == null ||
        village == null) {
      emit(
        state.copyWith(
          actionErrorMessage: 'Lengkapi wilayah tugas hingga Desa/Kelurahan.',
        ),
      );
      return;
    }

    emit(
      state.copyWith(
        isSubmitting: true,
        clearActionErrorMessage: true,
        clearActionSuccessMessage: true,
      ),
    );

    final result = await submitApplicationUsecase(
      SubmitLinmasApplicationParams(
        provinceId: province.id,
        regencyId: regency.id,
        districtId: district.id,
        villageId: village.id,
        notes: event.notes,
      ),
    );

    result.fold(
      (failure) => emit(
        state.copyWith(isSubmitting: false, actionErrorMessage: failure.message),
      ),
      (entity) => emit(
        state.copyWith(
          isSubmitting: false,
          loadStatus: LinmasApplicationLoadStatus.loaded,
          application: entity,
          showBenefitIntro: false,
          isReapplying: false,
          actionSuccessMessage:
              'Pengajuan Aslinmas berhasil dikirim dan sedang menunggu verifikasi admin.',
        ),
      ),
    );
  }

  Future<void> _onActivate(
    ActivateLinmasRoleEvent event,
    Emitter<LinmasApplicationState> emit,
  ) async {
    if (state.isActivating) return;
    emit(
      state.copyWith(
        isActivating: true,
        clearActionErrorMessage: true,
        clearActivatedAuth: true,
      ),
    );

    final result = await activateLinmasRoleUsecase(deviceId: event.deviceId);
    result.fold(
      (failure) => emit(
        state.copyWith(isActivating: false, actionErrorMessage: failure.message),
      ),
      (authEntity) =>
          emit(state.copyWith(isActivating: false, activatedAuth: authEntity)),
    );
  }

  Future<void> _onSnoozeOffer(
    SnoozeLinmasOfferEvent event,
    Emitter<LinmasApplicationState> emit,
  ) async {
    await offerLocalDatasource.snoozeOffer(event.userId);
    emit(state.copyWith(isOfferDismissed: true));
  }

  Future<void> _onDismissOffer(
    DismissLinmasOfferEvent event,
    Emitter<LinmasApplicationState> emit,
  ) async {
    await offerLocalDatasource.dismissOfferPermanently(event.userId);
    emit(state.copyWith(isOfferDismissed: true));
  }

  void _onClearFeedback(
    ClearLinmasApplicationFeedbackEvent event,
    Emitter<LinmasApplicationState> emit,
  ) {
    emit(
      state.copyWith(
        clearActionErrorMessage: true,
        clearActionSuccessMessage: true,
      ),
    );
  }
}
