import 'package:flutter/foundation.dart';

enum MemberChatType { direct, group }

enum MemberChatFilter { all, direct, group }

@immutable
class MemberContact {
  final String id;
  final String name;
  final String roleLabel;
  final String unit;
  final bool isOnline;

  const MemberContact({
    required this.id,
    required this.name,
    required this.roleLabel,
    required this.unit,
    this.isOnline = false,
  });

  String get initials {
    final parts = name
        .trim()
        .split(RegExp(r'\s+'))
        .where((part) => part.isNotEmpty)
        .toList();
    if (parts.isEmpty) return 'A';
    if (parts.length == 1) return parts.first.substring(0, 1).toUpperCase();
    return '${parts.first[0]}${parts[1][0]}'.toUpperCase();
  }
}

@immutable
class MemberChatReplyRef {
  final String messageId;
  final String senderName;
  final String previewText;

  const MemberChatReplyRef({
    required this.messageId,
    required this.senderName,
    required this.previewText,
  });
}

@immutable
class MemberChatMessage {
  final String id;
  final String senderId;
  final String senderName;
  final String text;
  final DateTime sentAt;
  final bool isMe;
  final MemberChatReplyRef? replyTo;
  final bool isDeleted;

  const MemberChatMessage({
    required this.id,
    required this.senderId,
    required this.senderName,
    required this.text,
    required this.sentAt,
    required this.isMe,
    this.replyTo,
    this.isDeleted = false,
  });

  MemberChatMessage copyWith({bool? isDeleted}) {
    return MemberChatMessage(
      id: id,
      senderId: senderId,
      senderName: senderName,
      text: text,
      sentAt: sentAt,
      isMe: isMe,
      replyTo: replyTo,
      isDeleted: isDeleted ?? this.isDeleted,
    );
  }
}

@immutable
class MemberChatRoom {
  final String id;
  final MemberChatType type;
  final String name;
  final String subtitle;
  final List<String> memberIds;
  final List<MemberChatMessage> messages;
  final int unreadCount;
  final bool isOnline;
  final DateTime createdAt;

  const MemberChatRoom({
    required this.id,
    required this.type,
    required this.name,
    required this.subtitle,
    required this.memberIds,
    required this.messages,
    this.unreadCount = 0,
    this.isOnline = false,
    required this.createdAt,
  });

  bool get isGroup => type == MemberChatType.group;

  MemberChatMessage? get lastMessage =>
      messages.isEmpty ? null : messages.last;

  DateTime get lastActivityAt => lastMessage?.sentAt ?? createdAt;

  String get initials {
    final parts = name
        .trim()
        .split(RegExp(r'\s+'))
        .where((part) => part.isNotEmpty)
        .toList();
    if (parts.isEmpty) return 'A';
    if (parts.length == 1) return parts.first.substring(0, 1).toUpperCase();
    return '${parts.first[0]}${parts[1][0]}'.toUpperCase();
  }

  MemberChatRoom copyWith({
    String? name,
    String? subtitle,
    List<String>? memberIds,
    List<MemberChatMessage>? messages,
    int? unreadCount,
    bool? isOnline,
  }) {
    return MemberChatRoom(
      id: id,
      type: type,
      name: name ?? this.name,
      subtitle: subtitle ?? this.subtitle,
      memberIds: memberIds ?? this.memberIds,
      messages: messages ?? this.messages,
      unreadCount: unreadCount ?? this.unreadCount,
      isOnline: isOnline ?? this.isOnline,
      createdAt: createdAt,
    );
  }
}

const List<String> _chatMonths = [
  'Jan',
  'Feb',
  'Mar',
  'Apr',
  'Mei',
  'Jun',
  'Jul',
  'Agu',
  'Sep',
  'Okt',
  'Nov',
  'Des',
];

String formatChatHourMinute(DateTime dateTime) {
  final hour = dateTime.hour.toString().padLeft(2, '0');
  final minute = dateTime.minute.toString().padLeft(2, '0');
  return '$hour:$minute';
}

String formatChatListTime(DateTime dateTime, {DateTime? now}) {
  final ref = now ?? DateTime.now();
  final today = DateTime(ref.year, ref.month, ref.day);
  final target = DateTime(dateTime.year, dateTime.month, dateTime.day);
  final diffDays = today.difference(target).inDays;

  if (diffDays == 0) {
    return formatChatHourMinute(dateTime);
  }
  if (diffDays == 1) {
    return 'Kemarin';
  }
  return '${dateTime.day.toString().padLeft(2, '0')} ${_chatMonths[dateTime.month - 1]}';
}

String formatChatDateDivider(DateTime dateTime, {DateTime? now}) {
  final ref = now ?? DateTime.now();
  final today = DateTime(ref.year, ref.month, ref.day);
  final target = DateTime(dateTime.year, dateTime.month, dateTime.day);
  final diffDays = today.difference(target).inDays;

  if (diffDays == 0) return 'Hari ini';
  if (diffDays == 1) return 'Kemarin';
  return '${dateTime.day} ${_chatMonths[dateTime.month - 1]} ${dateTime.year}';
}
