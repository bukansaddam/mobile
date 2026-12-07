import 'dart:async';

import 'package:akar/core/errors/failures.dart';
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

  PipAssistanceBloc({required this.getRecord, required this.submitProfile})
    : super(const PipAssistanceInitial()) {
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
    try {
      final current = state;
      final result = await getRecord();
      result.fold(
        (failure) {
          if (current is PipAssistanceLoaded) {
            emit(
              current.copyWith(
                errorMessage: failure.message,
                clearActionMessage: true,
              ),
            );
          } else {
            emit(PipAssistanceError(failure.message));
          }
        },
        (record) => emit(
          PipAssistanceLoaded(
            record: record,
            submissionCount: current is PipAssistanceLoaded
                ? current.submissionCount
                : 0,
          ),
        ),
      );
    } finally {
      if (event.completer != null && !event.completer!.isCompleted) {
        event.completer!.complete();
      }
    }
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
          fieldErrors: const {},
        ),
      );
    }

    final requiredDocs = current is PipAssistanceLoaded
        ? current.record.requiredDocuments
        : PipDocumentType.values;
    final canEdit = current is PipAssistanceLoaded
        ? current.record.canEditStudent
        : true;

    final result = await submitProfile(
      event.profile,
      isEdit: event.isEdit,
      requiredDocuments: requiredDocs,
      canEditStudent: canEdit,
      declarationAccepted: event.declarationAccepted,
    );

    await result.fold(
      (failure) async {
        final fieldErrors = failure is ValidationFailure
            ? {
                for (final e in failure.fieldErrors.entries)
                  if (e.value.isNotEmpty) e.key: e.value.first,
              }
            : const <String, String>{};
        if (current is PipAssistanceLoaded) {
          var latestRecord = current.record;
          if (failure.statusCode == 409) {
            final refreshed = await getRecord();
            refreshed.fold((_) {}, (r) => latestRecord = r);
          }
          emit(
            current.copyWith(
              record: latestRecord,
              isSubmitting: false,
              errorMessage: failure.message,
              fieldErrors: fieldErrors,
              clearActionMessage: true,
            ),
          );
        } else {
          emit(PipAssistanceError(failure.message));
        }
      },
      (updatedRecord) async {
        final msg = event.isEdit
            ? 'Data siswa berhasil diperbarui.'
            : 'Data siswa valid dan terkirim. Menunggu Surat Keputusan (SK).';
        final nextCount = current is PipAssistanceLoaded
            ? current.submissionCount + 1
            : 1;
        emit(
          PipAssistanceLoaded(
            record: updatedRecord,
            isSubmitting: false,
            submissionCount: nextCount,
            actionMessage: msg,
            fieldErrors: const {},
          ),
        );
      },
    );
  }
}
