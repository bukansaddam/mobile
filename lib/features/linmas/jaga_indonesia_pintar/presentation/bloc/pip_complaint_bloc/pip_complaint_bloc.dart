import 'package:akar/features/linmas/jaga_indonesia_pintar/domain/entities/pip_complaint_entity.dart';
import 'package:akar/features/linmas/jaga_indonesia_pintar/domain/usecases/create_pip_complaint_usecase.dart';
import 'package:akar/features/linmas/jaga_indonesia_pintar/domain/usecases/get_pip_complaints_usecase.dart';
import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

part 'pip_complaint_event.dart';
part 'pip_complaint_state.dart';

class PipComplaintBloc extends Bloc<PipComplaintEvent, PipComplaintState> {
  final GetPipComplaintsUsecase getComplaints;
  final CreatePipComplaintUsecase createComplaint;

  PipComplaintBloc({
    required this.getComplaints,
    required this.createComplaint,
  }) : super(const PipComplaintInitial()) {
    on<LoadPipComplaintsEvent>(_onLoad);
    on<FilterPipComplaintsEvent>(_onFilter);
    on<CreatePipComplaintEvent>(_onCreate);
  }

  Future<void> _onLoad(
    LoadPipComplaintsEvent event,
    Emitter<PipComplaintState> emit,
  ) async {
    final previousFilter = state is PipComplaintLoaded
        ? (state as PipComplaintLoaded).activeFilter
        : null;
    if (state is PipComplaintInitial) {
      emit(const PipComplaintLoading());
    }

    final result = await getComplaints();
    result.fold(
      (failure) => emit(PipComplaintError(failure.message)),
      (tickets) => emit(
        PipComplaintLoaded.fromTickets(
          allTickets: tickets,
          activeFilter: previousFilter,
        ),
      ),
    );
  }

  void _onFilter(
    FilterPipComplaintsEvent event,
    Emitter<PipComplaintState> emit,
  ) {
    final current = state;
    if (current is! PipComplaintLoaded) return;
    emit(
      PipComplaintLoaded.fromTickets(
        allTickets: current.allTickets,
        activeFilter: event.filter,
      ),
    );
  }

  Future<void> _onCreate(
    CreatePipComplaintEvent event,
    Emitter<PipComplaintState> emit,
  ) async {
    final current = state;
    final previousTickets = current is PipComplaintLoaded
        ? current.allTickets
        : const <PipComplaintTicket>[];
    final previousFilter = current is PipComplaintLoaded
        ? current.activeFilter
        : null;

    if (current is PipComplaintLoaded) {
      if (current.isSubmitting) return;
      emit(
        current.copyWith(
          isSubmitting: true,
          clearCreatedTicket: true,
          clearErrorMessage: true,
        ),
      );
    }

    final result = await createComplaint(
      category: event.category,
      title: event.title,
      description: event.description,
      phoneNumber: event.phoneNumber,
      attachmentPath: event.attachmentPath,
      studentSummary: event.studentSummary,
    );

    await result.fold(
      (failure) async {
        emit(
          PipComplaintLoaded.fromTickets(
            allTickets: previousTickets,
            activeFilter: previousFilter,
            errorMessage: failure.message,
          ),
        );
      },
      (createdTicket) async {
        final refreshed = await getComplaints();
        refreshed.fold(
          (_) => emit(
            PipComplaintLoaded.fromTickets(
              allTickets: [createdTicket, ...previousTickets],
              activeFilter: previousFilter,
              createdTicket: createdTicket,
            ),
          ),
          (tickets) => emit(
            PipComplaintLoaded.fromTickets(
              allTickets: tickets,
              activeFilter: previousFilter,
              createdTicket: createdTicket,
            ),
          ),
        );
      },
    );
  }
}
