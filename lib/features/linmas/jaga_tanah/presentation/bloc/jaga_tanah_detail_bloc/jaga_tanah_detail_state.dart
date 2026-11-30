part of 'jaga_tanah_detail_bloc.dart';

enum JagaTanahDetailStatus { initial, loading, loaded, failure }

class JagaTanahDetailState extends Equatable {
  final JagaTanahDetailStatus status;
  final JagaTanahDetailEntity? detail;
  final String? errorMessage;
  final bool isRefreshing;
  final bool isDeleting;
  final bool isDeleted;
  final String? deleteErrorMessage;

  const JagaTanahDetailState({
    this.status = JagaTanahDetailStatus.initial,
    this.detail,
    this.errorMessage,
    this.isRefreshing = false,
    this.isDeleting = false,
    this.isDeleted = false,
    this.deleteErrorMessage,
  });

  bool get isLoading => status == JagaTanahDetailStatus.loading || isRefreshing;

  JagaTanahDetailState copyWith({
    JagaTanahDetailStatus? status,
    JagaTanahDetailEntity? detail,
    String? errorMessage,
    bool clearError = false,
    bool? isRefreshing,
    bool? isDeleting,
    bool? isDeleted,
    String? deleteErrorMessage,
    bool clearDeleteError = false,
  }) {
    return JagaTanahDetailState(
      status: status ?? this.status,
      detail: detail ?? this.detail,
      errorMessage: clearError ? null : (errorMessage ?? this.errorMessage),
      isRefreshing: isRefreshing ?? this.isRefreshing,
      isDeleting: isDeleting ?? this.isDeleting,
      isDeleted: isDeleted ?? this.isDeleted,
      deleteErrorMessage: clearDeleteError
          ? null
          : (deleteErrorMessage ?? this.deleteErrorMessage),
    );
  }

  @override
  List<Object?> get props => [
    status,
    detail,
    errorMessage,
    isRefreshing,
    isDeleting,
    isDeleted,
    deleteErrorMessage,
  ];
}
