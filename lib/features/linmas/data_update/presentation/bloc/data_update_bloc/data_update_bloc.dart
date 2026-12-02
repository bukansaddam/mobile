import 'dart:async';
import 'dart:io';

import 'package:akar/core/errors/failures.dart';
import 'package:akar/features/auth/domain/entities/auth_entity.dart';
import 'package:akar/features/auth/domain/entities/ktp_ocr_entity.dart';
import 'package:akar/features/auth/domain/usecases/scan_ktp_usecase.dart';
import 'package:akar/features/linmas/data_update/domain/entities/data_update_profile_entity.dart';
import 'package:akar/features/linmas/data_update/domain/entities/submit_data_update_params.dart';
import 'package:akar/features/linmas/data_update/domain/usecases/get_data_update_profile_usecase.dart';
import 'package:akar/features/linmas/data_update/domain/usecases/submit_data_update_usecase.dart';
import 'package:bloc/bloc.dart';
import 'package:equatable/equatable.dart';

part 'data_update_event.dart';
part 'data_update_state.dart';

class DataUpdateBloc extends Bloc<DataUpdateEvent, DataUpdateState> {
  final GetDataUpdateProfileUsecase _getDataUpdateProfileUsecase;
  final SubmitDataUpdateUsecase _submitDataUpdateUsecase;
  final ScanKtpUsecase _scanKtpUsecase;

  DataUpdateBloc({
    required this._getDataUpdateProfileUsecase,
    required this._submitDataUpdateUsecase,
    required this._scanKtpUsecase,
  }) : super(const DataUpdateState()) {
    on<LoadDataUpdateProfileEvent>(_onLoadProfile);
    on<ScanKtpForDataUpdateEvent>(_onScanKtp);
    on<ClearScannedKtpEvent>(_onClearScannedKtp);
    on<ClearFieldErrorEvent>(_onClearFieldError);
    on<SubmitDataUpdateEvent>(_onSubmit);
  }

  Future<void> _onLoadProfile(
    LoadDataUpdateProfileEvent event,
    Emitter<DataUpdateState> emit,
  ) async {
    if (state.status == DataUpdateStatus.loadingProfile) return;

    emit(
      state.copyWith(
        status: DataUpdateStatus.loadingProfile,
        fieldErrors: const {},
        clearErrorMessage: true,
        isInvalidKtpPhoto: false,
      ),
    );

    final result = await _getDataUpdateProfileUsecase();
    if (isClosed) return;

    result.fold(
      (failure) => emit(
        state.copyWith(
          status: DataUpdateStatus.loadError,
          errorMessage: failure.message,
        ),
      ),
      (profile) {
        if (!profile.requiresDataUpdate) {
          emit(
            state.copyWith(
              status: DataUpdateStatus.alreadyCompleted,
              profile: profile,
              clearErrorMessage: true,
            ),
          );
          return;
        }
        emit(
          state.copyWith(
            status: DataUpdateStatus.ready,
            profile: profile,
            clearErrorMessage: true,
          ),
        );
      },
    );
  }

  Future<void> _onScanKtp(
    ScanKtpForDataUpdateEvent event,
    Emitter<DataUpdateState> emit,
  ) async {
    if (state.status == DataUpdateStatus.scanningKtp ||
        state.status == DataUpdateStatus.submitting) {
      return;
    }

    emit(
      state.copyWith(
        status: DataUpdateStatus.scanningKtp,
        clearErrorMessage: true,
        isInvalidKtpPhoto: false,
        clearOcrResult: true,
        clearOcrPhotoPath: true,
      ),
    );

    final result = await _scanKtpUsecase(event.photo);
    if (isClosed) return;

    result.fold(
      (failure) {
        if (failure is ValidationFailure) {
          emit(
            state.copyWith(
              status: DataUpdateStatus.failure,
              errorMessage: failure.message,
              isInvalidKtpPhoto: true,
              clearOcrResult: true,
              clearOcrPhotoPath: true,
            ),
          );
          return;
        }
        emit(
          state.copyWith(
            status: DataUpdateStatus.failure,
            errorMessage: failure.message,
            isInvalidKtpPhoto: false,
          ),
        );
      },
      (ocr) {
        final nextErrors = state.fieldErrors.containsKey('ktp_photo')
            ? (Map<String, List<String>>.from(state.fieldErrors)
                ..remove('ktp_photo'))
            : null;
        emit(
          state.copyWith(
            status: DataUpdateStatus.ready,
            ocrResult: ocr,
            ocrPhotoPath: event.photo.path,
            fieldErrors: nextErrors,
            clearErrorMessage: true,
            isInvalidKtpPhoto: false,
          ),
        );
      },
    );
  }

  void _onClearScannedKtp(
    ClearScannedKtpEvent event,
    Emitter<DataUpdateState> emit,
  ) {
    final nextStatus =
        (state.status == DataUpdateStatus.failure || state.profile != null)
        ? DataUpdateStatus.ready
        : state.status;
    emit(
      state.copyWith(
        status: nextStatus,
        clearOcrResult: true,
        clearOcrPhotoPath: true,
        isInvalidKtpPhoto: false,
        clearErrorMessage: true,
      ),
    );
  }

  void _onClearFieldError(
    ClearFieldErrorEvent event,
    Emitter<DataUpdateState> emit,
  ) {
    if (!state.fieldErrors.containsKey(event.fieldKey)) return;
    final nextErrors = Map<String, List<String>>.from(state.fieldErrors)
      ..remove(event.fieldKey);
    emit(state.copyWith(fieldErrors: nextErrors));
  }

  Future<void> _onSubmit(
    SubmitDataUpdateEvent event,
    Emitter<DataUpdateState> emit,
  ) async {
    if (state.status == DataUpdateStatus.submitting) return;

    emit(
      state.copyWith(
        status: DataUpdateStatus.submitting,
        fieldErrors: const {},
        clearErrorMessage: true,
        isInvalidKtpPhoto: false,
        submissionSeq: state.submissionSeq + 1,
      ),
    );

    final result = await _submitDataUpdateUsecase(event.params);
    if (isClosed) return;

    result.fold(
      (failure) {
        emit(
          state.copyWith(
            status: DataUpdateStatus.failure,
            fieldErrors: failure is ValidationFailure
                ? failure.fieldErrors
                : const {},
            errorMessage: failure.message,
            isInvalidKtpPhoto: false,
          ),
        );
      },
      (user) {
        emit(
          state.copyWith(
            status: DataUpdateStatus.submitted,
            updatedUser: user,
            fieldErrors: const {},
            clearErrorMessage: true,
            isInvalidKtpPhoto: false,
          ),
        );
      },
    );
  }

  @override
  Future<void> close() {
    _getDataUpdateProfileUsecase.cancel();
    _submitDataUpdateUsecase.cancel();
    return super.close();
  }
}
