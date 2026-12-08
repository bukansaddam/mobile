import 'package:akar/core/bloc/bloc_transformers.dart';
import 'package:akar/features/linmas/jaga_budidaya_ikan/domain/entities/budidaya_ikan_report_entity.dart';
import 'package:akar/features/linmas/jaga_budidaya_ikan/domain/usecases/delete_budidaya_ikan_report_usecase.dart';
import 'package:akar/features/linmas/jaga_budidaya_ikan/domain/usecases/get_budidaya_ikan_report_detail_usecase.dart';
import 'package:bloc/bloc.dart';
import 'package:equatable/equatable.dart';

part 'jaga_budidaya_ikan_detail_event.dart';
part 'jaga_budidaya_ikan_detail_state.dart';

class JagaBudidayaIkanDetailBloc
    extends Bloc<JagaBudidayaIkanDetailEvent, JagaBudidayaIkanDetailState> {
  final GetBudidayaIkanReportDetailUseCase _getReportDetail;
  final DeleteBudidayaIkanReportUseCase _deleteReport;

  JagaBudidayaIkanDetailBloc({
    required GetBudidayaIkanReportDetailUseCase getReportDetail,
    required DeleteBudidayaIkanReportUseCase deleteReport,
  }) : _getReportDetail = getReportDetail,
       _deleteReport = deleteReport,
       super(const JagaBudidayaIkanDetailState()) {
    on<FetchBudidayaIkanReportDetailEvent>(_onFetch);
    on<DeleteBudidayaIkanReportEvent>(
      _onDelete,
      transformer: droppableTransformer(),
    );
    on<ClearBudidayaIkanDetailFeedbackEvent>(_onClearFeedback);
  }

  Future<void> _onFetch(
    FetchBudidayaIkanReportDetailEvent event,
    Emitter<JagaBudidayaIkanDetailState> emit,
  ) async {
    emit(
      state.copyWith(
        status: JagaBudidayaIkanDetailStatus.loading,
        clearErrorMessage: true,
        clearActionError: true,
      ),
    );

    final result = await _getReportDetail(event.reportId);
    result.fold(
      (failure) {
        emit(
          state.copyWith(
            status: JagaBudidayaIkanDetailStatus.failure,
            errorMessage: failure.message,
          ),
        );
      },
      (report) {
        emit(
          state.copyWith(
            status: JagaBudidayaIkanDetailStatus.loaded,
            report: report,
            clearErrorMessage: true,
          ),
        );
      },
    );
  }

  Future<void> _onDelete(
    DeleteBudidayaIkanReportEvent event,
    Emitter<JagaBudidayaIkanDetailState> emit,
  ) async {
    emit(state.copyWith(isDeleting: true, clearActionError: true));
    final result = await _deleteReport(event.reportId);
    result.fold(
      (failure) {
        emit(
          state.copyWith(
            isDeleting: false,
            actionErrorMessage: failure.message,
          ),
        );
      },
      (_) {
        emit(
          state.copyWith(
            isDeleting: false,
            deleteSuccess: true,
            clearActionError: true,
          ),
        );
      },
    );
  }

  void _onClearFeedback(
    ClearBudidayaIkanDetailFeedbackEvent event,
    Emitter<JagaBudidayaIkanDetailState> emit,
  ) {
    emit(state.copyWith(deleteSuccess: false, clearActionError: true));
  }
}
