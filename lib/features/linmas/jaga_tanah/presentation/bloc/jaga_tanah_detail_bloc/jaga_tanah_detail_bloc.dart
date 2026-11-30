import 'package:akar/features/linmas/jaga_tanah/domain/entities/jaga_tanah_detail_entity.dart';
import 'package:akar/features/linmas/jaga_tanah/domain/usecases/delete_jaga_tanah_report_usecase.dart';
import 'package:akar/features/linmas/jaga_tanah/domain/usecases/get_jaga_tanah_detail_usecase.dart';
import 'package:akar/features/linmas/jaga_tanah/presentation/bloc/jaga_tanah_bloc_transformers.dart';
import 'package:akar/utils/app_logger.dart';
import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

part 'jaga_tanah_detail_event.dart';
part 'jaga_tanah_detail_state.dart';

class JagaTanahDetailBloc
    extends Bloc<JagaTanahDetailEvent, JagaTanahDetailState> {
  final GetJagaTanahDetailUsecase _getReportDetail;
  final DeleteJagaTanahReportUsecase? _deleteReport;

  JagaTanahDetailBloc({
    required this._getReportDetail,
    this._deleteReport,
  }) : super(const JagaTanahDetailState()) {
    on<FetchJagaTanahDetailEvent>(_onFetchDetail);
    on<DeleteJagaTanahReportEvent>(
      _onDelete,
      transformer: droppableJagaTanahTransformer(),
    );
  }

  Future<void> _onFetchDetail(
    FetchJagaTanahDetailEvent event,
    Emitter<JagaTanahDetailState> emit,
  ) async {
    if (state.status == JagaTanahDetailStatus.loading || state.isRefreshing) {
      return;
    }

    final hasExisting = state.detail != null;
    if (event.isRefresh && hasExisting) {
      emit(state.copyWith(isRefreshing: true, clearError: true));
    } else {
      emit(
        state.copyWith(
          status: JagaTanahDetailStatus.loading,
          isRefreshing: false,
          clearError: true,
        ),
      );
    }

    final result = await _getReportDetail(event.id);

    result.fold(
      (failure) {
        AppLogger.e(
          '[JAGA_TANAH_DETAIL_BLOC] Gagal memuat detail: ${failure.message}',
        );
        emit(
          state.copyWith(
            status: JagaTanahDetailStatus.failure,
            isRefreshing: false,
            errorMessage: failure.message,
          ),
        );
      },
      (detail) {
        emit(
          state.copyWith(
            status: JagaTanahDetailStatus.loaded,
            detail: detail,
            isRefreshing: false,
            clearError: true,
          ),
        );
      },
    );
  }

  Future<void> _onDelete(
    DeleteJagaTanahReportEvent event,
    Emitter<JagaTanahDetailState> emit,
  ) async {
    if (state.isDeleting || state.isDeleted) return;
    final deleteReport = _deleteReport;
    if (deleteReport == null) {
      emit(
        state.copyWith(
          isDeleting: false,
          deleteErrorMessage: 'Layanan hapus laporan belum tersedia.',
        ),
      );
      return;
    }

    emit(
      state.copyWith(
        isDeleting: true,
        isDeleted: false,
        clearDeleteError: true,
      ),
    );

    final result = await deleteReport(event.id);
    result.fold(
      (failure) {
        AppLogger.e(
          '[JAGA_TANAH_DETAIL_BLOC] Gagal menghapus laporan: ${failure.message}',
        );
        emit(
          state.copyWith(
            isDeleting: false,
            isDeleted: false,
            deleteErrorMessage: failure.message,
          ),
        );
      },
      (_) => emit(
        state.copyWith(
          isDeleting: false,
          isDeleted: true,
          clearDeleteError: true,
        ),
      ),
    );
  }
}
