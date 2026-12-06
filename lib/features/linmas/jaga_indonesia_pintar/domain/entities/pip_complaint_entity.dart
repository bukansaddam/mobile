import 'package:equatable/equatable.dart';

enum PipComplaintCategory {
  danaBelumCair('Dana Belum Cair'),
  kesalahanDataSk('Kesalahan Data / SK'),
  kendalaDokumen('Kendala Dokumen'),
  sanggahStatus('Sanggah Status'),
  lainnya('Kendala Lainnya');

  final String label;

  const PipComplaintCategory(this.label);
}

enum PipComplaintStatus {
  terkirim('Terkirim'),
  diproses('Diproses'),
  selesai('Selesai');

  final String label;

  const PipComplaintStatus(this.label);

  bool get isOpen => this == terkirim || this == diproses;
}

class PipComplaintTimelineStep extends Equatable {
  final String title;
  final String subtitle;
  final String timeLabel;
  final bool isCompleted;
  final bool isActive;

  const PipComplaintTimelineStep({
    required this.title,
    required this.subtitle,
    required this.timeLabel,
    this.isCompleted = false,
    this.isActive = false,
  });

  @override
  List<Object?> get props => [title, subtitle, timeLabel, isCompleted, isActive];
}

class PipComplaintTicket extends Equatable {
  final String ticketCode;
  final PipComplaintCategory category;
  final String title;
  final String description;
  final String phoneNumber;
  final PipComplaintStatus status;
  final String createdAtLabel;
  final String? attachmentPath;
  final String? studentSummary;
  final String? adminReply;
  final String? adminReplyAtLabel;
  final List<PipComplaintTimelineStep> timeline;

  const PipComplaintTicket({
    required this.ticketCode,
    required this.category,
    required this.title,
    required this.description,
    required this.phoneNumber,
    required this.status,
    required this.createdAtLabel,
    this.attachmentPath,
    this.studentSummary,
    this.adminReply,
    this.adminReplyAtLabel,
    required this.timeline,
  });

  @override
  List<Object?> get props => [
    ticketCode,
    category,
    title,
    description,
    phoneNumber,
    status,
    createdAtLabel,
    attachmentPath,
    studentSummary,
    adminReply,
    adminReplyAtLabel,
    timeline,
  ];
}
