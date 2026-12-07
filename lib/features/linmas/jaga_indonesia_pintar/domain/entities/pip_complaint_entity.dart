import 'package:equatable/equatable.dart';

enum PipComplaintCategory {
  danaBelumCair('dana_belum_cair', 'Dana Belum Cair'),
  kesalahanDataSk('kesalahan_data_sk', 'Kesalahan Data / SK'),
  kendalaDokumen('kendala_dokumen', 'Kendala Dokumen'),
  sanggahStatus('sanggah_status', 'Sanggah Status'),
  lainnya('lainnya', 'Kendala Lainnya');

  final String apiKey;
  final String label;

  const PipComplaintCategory(this.apiKey, this.label);

  static PipComplaintCategory fromApiKey(String raw) {
    final key = raw.trim().toLowerCase();
    for (final value in PipComplaintCategory.values) {
      if (value.apiKey == key || value.name.toLowerCase() == key) return value;
    }
    return PipComplaintCategory.lainnya;
  }
}

enum PipComplaintStatus {
  terkirim('terkirim', 'Terkirim'),
  diproses('diproses', 'Diproses'),
  selesai('selesai', 'Selesai');

  final String apiKey;
  final String label;

  const PipComplaintStatus(this.apiKey, this.label);

  bool get isOpen => this == terkirim || this == diproses;

  static PipComplaintStatus fromApiKey(String raw) {
    final key = raw.trim().toLowerCase();
    for (final value in PipComplaintStatus.values) {
      if (value.apiKey == key) return value;
    }
    return PipComplaintStatus.terkirim;
  }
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
  final String id;
  final String ticketCode;
  final PipComplaintCategory category;
  final String title;
  final String description;
  final String phoneNumber;
  final PipComplaintStatus status;
  final String createdAtLabel;
  final String? attachmentPath;
  final String? attachmentName;
  final String? studentSummary;
  final String? adminReply;
  final String? adminReplyAtLabel;
  final List<PipComplaintTimelineStep> timeline;

  const PipComplaintTicket({
    this.id = '',
    required this.ticketCode,
    required this.category,
    required this.title,
    required this.description,
    required this.phoneNumber,
    required this.status,
    required this.createdAtLabel,
    this.attachmentPath,
    this.attachmentName,
    this.studentSummary,
    this.adminReply,
    this.adminReplyAtLabel,
    required this.timeline,
  });

  bool get hasRemoteAttachment {
    final path = attachmentPath?.trim().toLowerCase() ?? '';
    return path.startsWith('http://') || path.startsWith('https://');
  }

  String get displayAttachmentName {
    final explicit = attachmentName?.trim();
    if (explicit != null && explicit.isNotEmpty) return explicit;
    final raw = attachmentPath?.trim() ?? '';
    if (raw.isEmpty) return '';
    final uri = Uri.tryParse(raw);
    if (uri != null && uri.pathSegments.isNotEmpty) {
      final last = uri.pathSegments.last.trim();
      if (last.isNotEmpty) return last;
    }
    return raw.split(RegExp(r'[/\\]')).last;
  }

  @override
  List<Object?> get props => [
    id,
    ticketCode,
    category,
    title,
    description,
    phoneNumber,
    status,
    createdAtLabel,
    attachmentPath,
    attachmentName,
    studentSummary,
    adminReply,
    adminReplyAtLabel,
    timeline,
  ];
}

class PipComplaintSummary extends Equatable {
  final int total;
  final int openCount;
  final int completedCount;

  const PipComplaintSummary({
    required this.total,
    required this.openCount,
    required this.completedCount,
  });

  const PipComplaintSummary.empty() : total = 0, openCount = 0, completedCount = 0;

  @override
  List<Object?> get props => [total, openCount, completedCount];
}

class PipComplaintPage extends Equatable {
  final PipComplaintSummary summary;
  final List<PipComplaintTicket> items;
  final int currentPage;
  final int lastPage;
  final int perPage;
  final int total;
  final bool hasMore;

  const PipComplaintPage({
    required this.summary,
    required this.items,
    required this.currentPage,
    required this.lastPage,
    required this.perPage,
    required this.total,
    required this.hasMore,
  });

  @override
  List<Object?> get props => [
    summary,
    items,
    currentPage,
    lastPage,
    perPage,
    total,
    hasMore,
  ];
}
