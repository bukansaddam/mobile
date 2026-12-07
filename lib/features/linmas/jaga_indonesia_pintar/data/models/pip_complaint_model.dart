import 'package:akar/features/linmas/jaga_indonesia_pintar/domain/entities/pip_complaint_entity.dart';

class PipComplaintTimelineStepModel {
  final String title;
  final String subtitle;
  final String timeLabel;
  final bool isCompleted;
  final bool isActive;

  const PipComplaintTimelineStepModel({
    required this.title,
    required this.subtitle,
    required this.timeLabel,
    required this.isCompleted,
    required this.isActive,
  });

  factory PipComplaintTimelineStepModel.fromJson(Map<String, dynamic> json) {
    return PipComplaintTimelineStepModel(
      title: (json['title'] ?? '').toString().trim(),
      subtitle: (json['subtitle'] ?? '').toString().trim(),
      timeLabel: (json['time_label'] ?? '').toString().trim(),
      isCompleted: json['is_completed'] == true,
      isActive: json['is_active'] == true,
    );
  }
}

class PipComplaintTicketModel {
  final String id;
  final String ticketCode;
  final PipComplaintCategory category;
  final String title;
  final String description;
  final String phoneNumber;
  final PipComplaintStatus status;
  final String createdAtLabel;
  final String? attachmentUrl;
  final String? attachmentName;
  final String? studentSummary;
  final String? adminReply;
  final String? adminReplyAtLabel;
  final List<PipComplaintTimelineStepModel> timeline;

  const PipComplaintTicketModel({
    required this.id,
    required this.ticketCode,
    required this.category,
    required this.title,
    required this.description,
    required this.phoneNumber,
    required this.status,
    required this.createdAtLabel,
    this.attachmentUrl,
    this.attachmentName,
    this.studentSummary,
    this.adminReply,
    this.adminReplyAtLabel,
    required this.timeline,
  });

  factory PipComplaintTicketModel.fromJson(Map<String, dynamic> json) {
    final rawTimeline = json['timeline'];
    return PipComplaintTicketModel(
      id: (json['id'] ?? '').toString().trim(),
      ticketCode: (json['ticket_code'] ?? '').toString().trim(),
      category: PipComplaintCategory.fromApiKey(
        (json['category'] ?? '').toString(),
      ),
      title: (json['title'] ?? '').toString().trim(),
      description: (json['description'] ?? '').toString().trim(),
      phoneNumber: (json['phone_number'] ?? '').toString().trim(),
      status: PipComplaintStatus.fromApiKey((json['status'] ?? '').toString()),
      createdAtLabel:
          _nonEmpty(json['created_at_label']) ??
          _nonEmpty(json['created_at']) ??
          '-',
      attachmentUrl: _nonEmpty(json['attachment_url'] ?? json['attachment']),
      attachmentName: _nonEmpty(json['attachment_name']),
      studentSummary: _nonEmpty(json['student_summary']),
      adminReply: _nonEmpty(json['admin_reply']),
      adminReplyAtLabel:
          _nonEmpty(json['admin_reply_at_label']) ??
          _nonEmpty(json['admin_reply_at']),
      timeline: rawTimeline is List
          ? rawTimeline
                .whereType<Map>()
                .map(
                  (e) => PipComplaintTimelineStepModel.fromJson(
                    Map<String, dynamic>.from(e),
                  ),
                )
                .toList(growable: false)
          : const <PipComplaintTimelineStepModel>[],
    );
  }
}

class PipComplaintSummaryModel {
  final int total;
  final int openCount;
  final int completedCount;

  const PipComplaintSummaryModel({
    required this.total,
    required this.openCount,
    required this.completedCount,
  });

  factory PipComplaintSummaryModel.fromJson(Map<String, dynamic> json) {
    return PipComplaintSummaryModel(
      total: _parseInt(json['total']) ?? 0,
      openCount: _parseInt(json['open_count']) ?? 0,
      completedCount: _parseInt(json['completed_count']) ?? 0,
    );
  }
}

class PipComplaintPageModel {
  final PipComplaintSummaryModel summary;
  final List<PipComplaintTicketModel> items;
  final int currentPage;
  final int lastPage;
  final int perPage;
  final int total;
  final bool hasMore;

  const PipComplaintPageModel({
    required this.summary,
    required this.items,
    required this.currentPage,
    required this.lastPage,
    required this.perPage,
    required this.total,
    required this.hasMore,
  });

  factory PipComplaintPageModel.fromJson(Map<String, dynamic> json) {
    final rawItems = json['items'];
    final parsedItems = rawItems is List
        ? rawItems
              .whereType<Map>()
              .map(
                (e) => PipComplaintTicketModel.fromJson(
                  Map<String, dynamic>.from(e),
                ),
              )
              .toList(growable: false)
        : const <PipComplaintTicketModel>[];

    final rawSummary = json['summary'];
    final summary = rawSummary is Map
        ? PipComplaintSummaryModel.fromJson(
            Map<String, dynamic>.from(rawSummary),
          )
        : PipComplaintSummaryModel(
            total: parsedItems.length,
            openCount: parsedItems.where((e) => e.status.isOpen).length,
            completedCount: parsedItems
                .where((e) => e.status == PipComplaintStatus.selesai)
                .length,
          );

    final rawPagination = json['pagination'];
    final pagination = rawPagination is Map
        ? Map<String, dynamic>.from(rawPagination)
        : const <String, dynamic>{};

    final currentPage = _parseInt(pagination['current_page']) ?? 1;
    final lastPage = _parseInt(pagination['last_page']) ?? 1;
    final perPage = _parseInt(pagination['per_page']) ?? 20;
    final total = _parseInt(pagination['total']) ?? parsedItems.length;
    final hasMore = pagination['has_more'] is bool
        ? pagination['has_more'] as bool
        : currentPage < lastPage;

    return PipComplaintPageModel(
      summary: summary,
      items: parsedItems,
      currentPage: currentPage,
      lastPage: lastPage,
      perPage: perPage,
      total: total,
      hasMore: hasMore,
    );
  }
}

extension PipComplaintTimelineStepModelMapper on PipComplaintTimelineStepModel {
  PipComplaintTimelineStep toEntity() => PipComplaintTimelineStep(
    title: title,
    subtitle: subtitle,
    timeLabel: timeLabel,
    isCompleted: isCompleted,
    isActive: isActive,
  );
}

extension PipComplaintTicketModelMapper on PipComplaintTicketModel {
  PipComplaintTicket toEntity() => PipComplaintTicket(
    id: id,
    ticketCode: ticketCode,
    category: category,
    title: title,
    description: description,
    phoneNumber: phoneNumber,
    status: status,
    createdAtLabel: createdAtLabel,
    attachmentPath: attachmentUrl,
    attachmentName: attachmentName,
    studentSummary: studentSummary,
    adminReply: adminReply,
    adminReplyAtLabel: adminReplyAtLabel,
    timeline: timeline.map((e) => e.toEntity()).toList(growable: false),
  );
}

extension PipComplaintSummaryModelMapper on PipComplaintSummaryModel {
  PipComplaintSummary toEntity() => PipComplaintSummary(
    total: total,
    openCount: openCount,
    completedCount: completedCount,
  );
}

extension PipComplaintPageModelMapper on PipComplaintPageModel {
  PipComplaintPage toEntity() => PipComplaintPage(
    summary: summary.toEntity(),
    items: items.map((e) => e.toEntity()).toList(growable: false),
    currentPage: currentPage,
    lastPage: lastPage,
    perPage: perPage,
    total: total,
    hasMore: hasMore,
  );
}

String? _nonEmpty(dynamic value) {
  if (value == null) return null;
  final trimmed = value.toString().trim();
  return trimmed.isEmpty ? null : trimmed;
}

int? _parseInt(dynamic value) {
  if (value is int) return value;
  if (value is num) return value.toInt();
  if (value is String) return int.tryParse(value.trim());
  return null;
}
