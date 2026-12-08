import 'package:akar/core/bloc/bloc_transformers.dart';
import 'package:akar/features/linmas/jaga_incinerator/domain/entities/incinerator_report_entity.dart';
import 'package:akar/features/linmas/jaga_incinerator/domain/usecases/delete_incinerator_report_usecase.dart';
import 'package:akar/features/linmas/jaga_incinerator/domain/usecases/get_incinerator_report_detail_usecase.dart';
import 'package:bloc/bloc.dart';
import 'package:equatable/equatable.dart';

part 'jaga_incinerator_detail_event.dart';
part 'jaga_incinerator_detail_state.dart';

class JagaIncineratorDetailBloc
    extends Bloc<JagaIncineratorDetailEvent, JagaIncineratorDetailState> {
  final GetIncineratorReportDetailUseCase _getReportDetail;
  final DeleteIncineratorReportUseCase _deleteReport;

  JagaIncineratorDetailBloc({
    required this._getReportDetail,
    required this._deleteReport,
  }) : super(const JagaIncineratorDetailState()) {
    on<FetchIncineratorReportDetailEvent>(_onFetchDetail);
    on<DeleteIncineratorReportEvent>(
      _onDelete,
      transformer: droppableTransformer(),
    );
    on<ClearIncineratorDetailFeedbackEvent>(_onClearFeedback);
  }

  Future<void> _onFetchDetail(
    FetchIncineratorReportDetailEvent event,
    Emitter<JagaIncineratorDetailState> emit,
  ) async {
    emit(
      state.copyWith(
        status: JagaIncineratorDetailStatus.loading,
        clearErrorMessage: true,
      ),
    );

    final result = await _getReportDetail(event.reportId);
    result.fold(
      (failure) {
        emit(
          state.copyWith(
            status: JagaIncineratorDetailStatus.failure,
            errorMessage: failure.message,
          ),
        );
      },
      (report) {
        emit(
          state.copyWith(
            status: JagaIncineratorDetailStatus.loaded,
            report: report,
            clearErrorMessage: true,
          ),
        );
      },
    );
  }

  Future<void> _onDelete(
    DeleteIncineratorReportEvent event,
    Emitter<JagaIncineratorDetailState> emit,
  ) async {
    emit(
      state.copyWith(
        isDeleting: true,
        deleteSuccess: false,
        clearActionError: true,
      ),
    );

    final result = await _deleteReport(event.reportId);
    result.fold(
      (failure) {
        emit(
          state.copyWith(
            isDeleting: false,
            deleteSuccess: false,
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
    ClearIncineratorDetailFeedbackEvent event,
    Emitter<JagaIncineratorDetailState> emit,
  ) {
    emit(state.copyWith(deleteSuccess: false, clearActionError: true));
  }
}
