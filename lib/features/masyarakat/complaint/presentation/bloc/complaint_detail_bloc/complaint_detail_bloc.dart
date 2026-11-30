import 'package:akar/features/masyarakat/complaint/domain/entities/complaint_report_entity.dart';
import 'package:akar/features/masyarakat/complaint/domain/usecases/delete_complaint_usecase.dart';
import 'package:akar/features/masyarakat/complaint/domain/usecases/get_complaint_detail_usecase.dart';
import 'package:akar/features/masyarakat/complaint/presentation/bloc/complaint_bloc_transformers.dart';
import 'package:akar/utils/app_logger.dart';
import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

part 'complaint_detail_event.dart';
part 'complaint_detail_state.dart';

class ComplaintDetailBloc
    extends Bloc<ComplaintDetailEvent, ComplaintDetailState> {
  final GetComplaintDetailUsecase _getComplaintDetail;
  final DeleteComplaintUsecase? _deleteComplaint;
  ComplaintReportEntity? _lastLoadedReport;

  ComplaintDetailBloc({
    required this._getComplaintDetail,
    this._deleteComplaint,
  }) : super(const ComplaintDetailInitial()) {
    on<FetchComplaintDetailEvent>(_onFetch);
    on<DeleteComplaintEvent>(
      _onDelete,
      transformer: droppableComplaintTransformer(),
    );
  }

  Future<void> _onFetch(
    FetchComplaintDetailEvent event,
    Emitter<ComplaintDetailState> emit,
  ) async {
    emit(const ComplaintDetailLoading());

    final result = await _getComplaintDetail(event.id);

    result.fold(
      (failure) {
        AppLogger.e(
          '[COMPLAINT_DETAIL_BLOC] Gagal memuat detail: ${failure.message}',
        );
        emit(ComplaintDetailFailure(failure.message));
      },
      (report) {
        _lastLoadedReport = report;
        emit(ComplaintDetailLoaded(report));
      },
    );
  }

  Future<void> _onDelete(
    DeleteComplaintEvent event,
    Emitter<ComplaintDetailState> emit,
  ) async {
    if (state is ComplaintDetailDeleting) return;
    final deleteComplaint = _deleteComplaint;
    if (deleteComplaint == null) {
      emit(
        ComplaintDetailDeleteFailure(
          'Layanan hapus pengaduan belum tersedia',
          report: _lastLoadedReport,
        ),
      );
      return;
    }

    emit(ComplaintDetailDeleting(report: _lastLoadedReport));

    final result = await deleteComplaint(
      id: event.id,
      isInsidentil: event.isInsidentil,
    );

    result.fold((failure) {
      AppLogger.e(
        '[COMPLAINT_DETAIL_BLOC] Gagal menghapus laporan: ${failure.message}',
      );
      emit(
        ComplaintDetailDeleteFailure(
          failure.message,
          report: _lastLoadedReport,
        ),
      );
    }, (_) => emit(const ComplaintDetailDeleted()));
  }
}
