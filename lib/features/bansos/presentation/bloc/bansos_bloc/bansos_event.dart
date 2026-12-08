part of 'bansos_bloc.dart';

sealed class BansosEvent extends Equatable {
  const BansosEvent();

  @override
  List<Object?> get props => [];
}

class FetchBansosProgramsEvent extends BansosEvent {
  final String userId;
  final bool isRefresh;

  const FetchBansosProgramsEvent({
    required this.userId,
    this.isRefresh = false,
  });

  @override
  List<Object?> get props => [userId, isRefresh];
}

class LoadMoreBansosProgramsEvent extends BansosEvent {
  final String userId;

  const LoadMoreBansosProgramsEvent({required this.userId});

  @override
  List<Object?> get props => [userId];
}

class SearchBansosProgramsEvent extends BansosEvent {
  final String userId;
  final String query;

  const SearchBansosProgramsEvent({required this.userId, required this.query});

  @override
  List<Object?> get props => [userId, query];
}

class FilterBansosProgramsEvent extends BansosEvent {
  final String userId;
  final BansosReceiptStatus? statusFilter;
  final String sortBy;

  const FilterBansosProgramsEvent({
    required this.userId,
    this.statusFilter,
    this.sortBy = 'latest',
  });

  @override
  List<Object?> get props => [userId, statusFilter, sortBy];
}

class FetchBansosProgramDetailEvent extends BansosEvent {
  final String userId;
  final int programId;

  const FetchBansosProgramDetailEvent({
    required this.userId,
    required this.programId,
  });

  @override
  List<Object?> get props => [userId, programId];
}

class SearchBansosGiversEvent extends BansosEvent {
  final bool isOfficer;
  final int? programId;
  final BansosGiverTier? tier;
  final String query;

  const SearchBansosGiversEvent({
    required this.isOfficer,
    this.programId,
    this.tier,
    this.query = '',
  });

  @override
  List<Object?> get props => [isOfficer, programId, tier, query];
}

class SubmitBansosReceiptEvent extends BansosEvent {
  final String userId;
  final int programId;
  final String programTitle;
  final List<String> attachmentPaths;
  final String receivedDate;
  final BansosGiverTier giverTier;
  final int? giverId;
  final String? giverCode;
  final String giverName;
  final String? notes;
  final double? latitude;
  final double? longitude;

  const SubmitBansosReceiptEvent({
    required this.userId,
    required this.programId,
    required this.programTitle,
    required this.attachmentPaths,
    required this.receivedDate,
    required this.giverTier,
    this.giverId,
    this.giverCode,
    required this.giverName,
    this.notes,
    this.latitude,
    this.longitude,
  });

  @override
  List<Object?> get props => [
        userId,
        programId,
        programTitle,
        attachmentPaths,
        receivedDate,
        giverTier,
        giverId,
        giverCode,
        giverName,
        notes,
        latitude,
        longitude,
      ];
}

class UpdateBansosReceiptEvent extends BansosEvent {
  final String userId;
  final int programId;
  final int receiptId;
  final List<String> newAttachmentPaths;
  final List<int> removedAttachmentIds;
  final String receivedDate;
  final BansosGiverTier giverTier;
  final int? giverId;
  final String? giverCode;
  final String giverName;
  final String? notes;
  final double? latitude;
  final double? longitude;

  const UpdateBansosReceiptEvent({
    required this.userId,
    required this.programId,
    required this.receiptId,
    this.newAttachmentPaths = const [],
    this.removedAttachmentIds = const [],
    required this.receivedDate,
    required this.giverTier,
    this.giverId,
    this.giverCode,
    required this.giverName,
    this.notes,
    this.latitude,
    this.longitude,
  });

  @override
  List<Object?> get props => [
        userId,
        programId,
        receiptId,
        newAttachmentPaths,
        removedAttachmentIds,
        receivedDate,
        giverTier,
        giverId,
        giverCode,
        giverName,
        notes,
        latitude,
        longitude,
      ];
}

class DeleteBansosReceiptEvent extends BansosEvent {
  final String userId;
  final int programId;
  final int receiptId;

  const DeleteBansosReceiptEvent({
    required this.userId,
    required this.programId,
    required this.receiptId,
  });

  @override
  List<Object?> get props => [userId, programId, receiptId];
}

class DeleteLocalQueuedBansosEvent extends BansosEvent {
  final String userId;
  final String queueItemId;

  const DeleteLocalQueuedBansosEvent({
    required this.userId,
    required this.queueItemId,
  });

  @override
  List<Object?> get props => [userId, queueItemId];
}

class SyncPendingBansosEvent extends BansosEvent {
  final String userId;

  const SyncPendingBansosEvent({required this.userId});

  @override
  List<Object?> get props => [userId];
}

class ResetBansosSubmitStateEvent extends BansosEvent {
  const ResetBansosSubmitStateEvent();
}
