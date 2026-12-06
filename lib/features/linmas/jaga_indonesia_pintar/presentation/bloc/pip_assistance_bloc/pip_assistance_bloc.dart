import 'package:akar/features/linmas/jaga_indonesia_pintar/domain/entities/pip_assistance_entity.dart';
import 'package:akar/features/linmas/jaga_indonesia_pintar/domain/usecases/get_pip_assistance_record_usecase.dart';
import 'package:akar/features/linmas/jaga_indonesia_pintar/domain/usecases/submit_pip_student_profile_usecase.dart';
import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

part 'pip_assistance_event.dart';
part 'pip_assistance_state.dart';

class PipAssistanceBloc extends Bloc<PipAssistanceEvent, PipAssistanceState> {
  final GetPipAssistanceRecordUsecase getRecord;
  final SubmitPipStudentProfileUsecase submitProfile;

  PipAssistanceBloc({
    required this.getRecord,
    required this.submitProfile,
  }) : super(const PipAssistanceInitial()) {
    on<LoadPipAssistanceEvent>(_onLoad);
    on<RefreshPipAssistanceEvent>(_onRefresh);
    on<SubmitPipStudentProfileEvent>(_onSubmitProfile);
  }

  Future<void> _onLoad(
    LoadPipAssistanceEvent event,
    Emitter<PipAssistanceState> emit,
  ) async {
    emit(const PipAssistanceLoading());
    final result = await getRecord();
    result.fold(
      (failure) => emit(PipAssistanceError(failure.message)),
      (record) => emit(PipAssistanceLoaded(record: record)),
    );
  }

  Future<void> _onRefresh(
    RefreshPipAssistanceEvent event,
    Emitter<PipAssistanceState> emit,
  ) async {
    final result = await getRecord();
    result.fold(
      (failure) => emit(PipAssistanceError(failure.message)),
      (record) => emit(PipAssistanceLoaded(record: record)),
    );
  }

  Future<void> _onSubmitProfile(
    SubmitPipStudentProfileEvent event,
    Emitter<PipAssistanceState> emit,
  ) async {
    final current = state;
    if (current is PipAssistanceLoaded) {
      if (current.isSubmitting) return;
      emit(
        current.copyWith(
          isSubmitting: true,
          clearActionMessage: true,
          clearErrorMessage: true,
        ),
      );
    }

    final result = await submitProfile(event.profile, isEdit: event.isEdit);
    result.fold(
      (failure) {
        if (current is PipAssistanceLoaded) {
          emit(
            current.copyWith(
              isSubmitting: false,
              errorMessage: failure.message,
              clearActionMessage: true,
            ),
          );
        } else {
          emit(PipAssistanceError(failure.message));
        }
      },
      (updatedRecord) {
        final msg = event.isEdit
            ? 'Data siswa berhasil diperbarui.'
            : 'Data siswa valid dan terkirim. Menunggu Surat Keputusan (SK).';
        emit(
          PipAssistanceLoaded(
            record: updatedRecord,
            isSubmitting: false,
            actionMessage: msg,
          ),
        );
      },
    );
  }
}
