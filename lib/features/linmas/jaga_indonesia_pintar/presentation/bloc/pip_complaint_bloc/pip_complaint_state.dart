part of 'pip_complaint_bloc.dart';

abstract class PipComplaintState extends Equatable {
  const PipComplaintState();

  @override
  List<Object?> get props => [];
}

class PipComplaintInitial extends PipComplaintState {
  const PipComplaintInitial();
}

class PipComplaintLoading extends PipComplaintState {
  const PipComplaintLoading();
}

class PipComplaintLoaded extends PipComplaintState {
  final List<PipComplaintTicket> allTickets;
  final List<PipComplaintTicket> filteredTickets;
  final PipComplaintStatus? activeFilter;
  final bool isSubmitting;
  final PipComplaintTicket? createdTicket;
  final String? errorMessage;

  const PipComplaintLoaded({
    required this.allTickets,
    required this.filteredTickets,
    required this.activeFilter,
    this.isSubmitting = false,
    this.createdTicket,
    this.errorMessage,
  });

  factory PipComplaintLoaded.fromTickets({
    required List<PipComplaintTicket> allTickets,
    required PipComplaintStatus? activeFilter,
    bool isSubmitting = false,
    PipComplaintTicket? createdTicket,
    String? errorMessage,
  }) {
    final filtered = activeFilter == null
        ? allTickets
        : allTickets.where((t) {
            if (activeFilter == PipComplaintStatus.diproses) {
              return t.status.isOpen;
            }
            return t.status == activeFilter;
          }).toList(growable: false);

    return PipComplaintLoaded(
      allTickets: allTickets,
      filteredTickets: filtered,
      activeFilter: activeFilter,
      isSubmitting: isSubmitting,
      createdTicket: createdTicket,
      errorMessage: errorMessage,
    );
  }

  int get activeOpenCount => allTickets.where((t) => t.status.isOpen).length;

  int get completedCount =>
      allTickets.where((t) => t.status == PipComplaintStatus.selesai).length;

  PipComplaintLoaded copyWith({
    List<PipComplaintTicket>? allTickets,
    List<PipComplaintTicket>? filteredTickets,
    PipComplaintStatus? activeFilter,
    bool? isSubmitting,
    PipComplaintTicket? createdTicket,
    String? errorMessage,
    bool clearCreatedTicket = false,
    bool clearErrorMessage = false,
  }) {
    return PipComplaintLoaded(
      allTickets: allTickets ?? this.allTickets,
      filteredTickets: filteredTickets ?? this.filteredTickets,
      activeFilter: activeFilter ?? this.activeFilter,
      isSubmitting: isSubmitting ?? this.isSubmitting,
      createdTicket: clearCreatedTicket
          ? null
          : (createdTicket ?? this.createdTicket),
      errorMessage: clearErrorMessage
          ? null
          : (errorMessage ?? this.errorMessage),
    );
  }

  @override
  List<Object?> get props => [
    allTickets,
    filteredTickets,
    activeFilter,
    isSubmitting,
    createdTicket,
    errorMessage,
  ];
}

class PipComplaintError extends PipComplaintState {
  final String message;

  const PipComplaintError(this.message);

  @override
  List<Object?> get props => [message];
}
