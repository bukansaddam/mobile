import 'package:akar/core/theme/app_color_scheme.dart';
import 'package:akar/core/theme/app_text_styles.dart';
import 'package:akar/core/widgets/akar_svg_icon.dart';
import 'package:akar/core/widgets/app_bar_circle_button.dart';
import 'package:akar/core/widgets/app_page_bar.dart';
import 'package:akar/features/linmas/member_chat/presentation/models/member_chat_models.dart';
import 'package:akar/features/linmas/member_chat/presentation/state/member_chat_mock_store.dart';
import 'package:akar/features/linmas/member_chat/presentation/widgets/member_chat_avatar.dart';
import 'package:material_ui/material_ui.dart';

class MemberChatRoomPage extends StatefulWidget {
  final String roomId;

  const MemberChatRoomPage({super.key, required this.roomId});

  @override
  State<MemberChatRoomPage> createState() => _MemberChatRoomPageState();
}

class _MemberChatRoomPageState extends State<MemberChatRoomPage> {
  final TextEditingController _inputController = TextEditingController();
  final FocusNode _inputFocusNode = FocusNode();
  final ScrollController _scrollController = ScrollController();

  MemberChatReplyRef? _replyingTo;
  bool _hasInput = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      MemberChatMockStore.instance.markRoomAsRead(widget.roomId);
      _scrollToBottom(animate: false);
    });
  }

  @override
  void dispose() {
    _inputController.dispose();
    _inputFocusNode.dispose();
    _scrollController.dispose();
    super.dispose();
  }

  void _scrollToBottom({bool animate = true}) {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted || !_scrollController.hasClients) return;
      final target = _scrollController.position.maxScrollExtent;
      if (animate) {
        _scrollController.animateTo(
          target,
          duration: const Duration(milliseconds: 200),
          curve: Curves.easeOut,
        );
      } else {
        _scrollController.jumpTo(target);
      }
    });
  }

  void _sendMessage() {
    final text = _inputController.text.trim();
    if (text.isEmpty) return;
    MemberChatMockStore.instance.sendMessage(
      roomId: widget.roomId,
      text: text,
      replyTo: _replyingTo,
    );
    _inputController.clear();
    setState(() {
      _hasInput = false;
      _replyingTo = null;
    });
    _scrollToBottom();
  }

  void _showMessageActions(MemberChatMessage message) {
    if (message.isDeleted) return;
    final colors = context.appColors;
    showModalBottomSheet<void>(
      context: context,
      backgroundColor: colors.surface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (sheetContext) {
        return SafeArea(
          top: false,
          child: Padding(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 16),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Center(
                  child: Container(
                    width: 40,
                    height: 4,
                    decoration: BoxDecoration(
                      color: colors.borderStrong,
                      borderRadius: BorderRadius.circular(2),
                    ),
                  ),
                ),
                const SizedBox(height: 12),
                Text(
                  message.text,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: AppTextStyles.bodySmall.copyWith(
                    color: colors.textSecondary,
                  ),
                ),
                const SizedBox(height: 8),
                ListTile(
                  contentPadding: const EdgeInsets.symmetric(horizontal: 4),
                  leading: AkarSvgIcon(
                    AkarIconName.chat,
                    color: colors.primaryDark,
                    size: 20,
                  ),
                  title: Text(
                    'Balas Pesan',
                    style: AppTextStyles.bodyMedium.copyWith(
                      fontWeight: FontWeight.w600,
                      color: colors.textPrimary,
                    ),
                  ),
                  onTap: () {
                    Navigator.of(sheetContext).pop();
                    setState(() {
                      _replyingTo = MemberChatReplyRef(
                        messageId: message.id,
                        senderName: message.isMe ? 'Anda' : message.senderName,
                        previewText: message.text,
                      );
                    });
                    _inputFocusNode.requestFocus();
                  },
                ),
                if (message.isMe)
                  ListTile(
                    contentPadding: const EdgeInsets.symmetric(horizontal: 4),
                    leading: AkarSvgIcon(
                      AkarIconName.delete,
                      color: colors.error,
                      size: 20,
                    ),
                    title: Text(
                      'Hapus Pesan',
                      style: AppTextStyles.bodyMedium.copyWith(
                        fontWeight: FontWeight.w600,
                        color: colors.error,
                      ),
                    ),
                    onTap: () {
                      Navigator.of(sheetContext).pop();
                      MemberChatMockStore.instance.deleteOwnMessage(
                        roomId: widget.roomId,
                        messageId: message.id,
                      );
                    },
                  ),
              ],
            ),
          ),
        );
      },
    );
  }

  void _showRoomInfoSheet(MemberChatRoom room) {
    final colors = context.appColors;
    final members = MemberChatMockStore.instance.membersOfRoom(room);
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: colors.surface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (_) => _RoomInfoSheet(room: room, members: members),
    );
  }

  bool _isSameDay(DateTime a, DateTime b) =>
      a.year == b.year && a.month == b.month && a.day == b.day;

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;

    return ValueListenableBuilder<List<MemberChatRoom>>(
      valueListenable: MemberChatMockStore.instance,
      builder: (context, rooms, _) {
        final room = MemberChatMockStore.instance.findRoomById(widget.roomId);
        if (room == null) {
          return Scaffold(
            backgroundColor: colors.background,
            appBar: const AppPageBar(title: 'ASLINMAS Chat'),
            body: Center(
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    AkarSvgIcon(
                      AkarIconName.chat,
                      style: AkarIconStyle.bulk,
                      size: 48,
                      color: colors.textHint,
                    ),
                    const SizedBox(height: 12),
                    Text(
                      'Percakapan tidak ditemukan',
                      style: AppTextStyles.titleLarge.copyWith(
                        color: colors.textPrimary,
                      ),
                    ),
                    const SizedBox(height: 16),
                    ElevatedButton(
                      onPressed: () => Navigator.of(context).maybePop(),
                      style: ElevatedButton.styleFrom(
                        minimumSize: const Size(160, 48),
                        backgroundColor: colors.primary,
                        foregroundColor: colors.onPrimary,
                      ),
                      child: const Text('Kembali'),
                    ),
                  ],
                ),
              ),
            ),
          );
        }

        final statusSubtitle = room.isGroup
            ? '${room.memberIds.length} anggota'
            : (room.isOnline ? 'Online' : 'Offline');

        return Scaffold(
          backgroundColor: colors.background,
          appBar: AppPageBar(
            titleWidget: GestureDetector(
              onTap: () => _showRoomInfoSheet(room),
              behavior: HitTestBehavior.opaque,
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  MemberChatAvatar(
                    initials: room.initials,
                    isGroup: room.isGroup,
                    isOnline: room.isOnline,
                    size: 36,
                  ),
                  const SizedBox(width: 10),
                  Flexible(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          room.name,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: AppTextStyles.titleMedium.copyWith(
                            fontSize: 15,
                            fontWeight: FontWeight.w700,
                            color: colors.textPrimary,
                          ),
                        ),
                        Text(
                          statusSubtitle,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: AppTextStyles.caption.copyWith(
                            color: !room.isGroup && room.isOnline
                                ? colors.primaryDark
                                : colors.textSecondary,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            actions: [
              AppBarCircleButton(
                onPressed: () => _showRoomInfoSheet(room),
                icon: AkarIconName.info,
                tooltip: room.isGroup ? 'Info grup' : 'Info anggota',
              ),
            ],
          ),
          body: Column(
            children: [
              Expanded(
                child: room.messages.isEmpty
                    ? _EmptyRoomMessagesView(room: room)
                    : ListView.builder(
                        controller: _scrollController,
                        keyboardDismissBehavior:
                            ScrollViewKeyboardDismissBehavior.onDrag,
                        padding: const EdgeInsets.fromLTRB(16, 12, 16, 16),
                        itemCount: room.messages.length,
                        itemBuilder: (context, index) {
                          final msg = room.messages[index];
                          final showDateHeader =
                              index == 0 ||
                              !_isSameDay(
                                room.messages[index - 1].sentAt,
                                msg.sentAt,
                              );
                          return Column(
                            children: [
                              if (showDateHeader)
                                _DateDividerChip(dateTime: msg.sentAt),
                              _ChatMessageBubble(
                                message: msg,
                                showSenderName: room.isGroup && !msg.isMe,
                                onLongPress: () => _showMessageActions(msg),
                              ),
                            ],
                          );
                        },
                      ),
              ),
              _ChatComposerBar(
                controller: _inputController,
                focusNode: _inputFocusNode,
                hasInput: _hasInput,
                replyingTo: _replyingTo,
                onChanged: (value) {
                  final nextHasInput = value.trim().isNotEmpty;
                  if (nextHasInput != _hasInput) {
                    setState(() => _hasInput = nextHasInput);
                  }
                },
                onCancelReply: () => setState(() => _replyingTo = null),
                onSend: _sendMessage,
              ),
            ],
          ),
        );
      },
    );
  }
}

class _DateDividerChip extends StatelessWidget {
  final DateTime dateTime;

  const _DateDividerChip({required this.dateTime});

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 10),
      child: Center(
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
          decoration: BoxDecoration(
            color: colors.surfaceElevated,
            borderRadius: BorderRadius.circular(10),
            border: Border.all(color: colors.border),
          ),
          child: Text(
            formatChatDateDivider(dateTime),
            style: AppTextStyles.caption.copyWith(
              color: colors.textSecondary,
              fontWeight: FontWeight.w600,
            ),
          ),
        ),
      ),
    );
  }
}

class _ChatMessageBubble extends StatelessWidget {
  final MemberChatMessage message;
  final bool showSenderName;
  final VoidCallback onLongPress;

  const _ChatMessageBubble({
    required this.message,
    required this.showSenderName,
    required this.onLongPress,
  });

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    final isMe = message.isMe;
    final maxBubbleWidth = MediaQuery.sizeOf(context).width * 0.78;

    final bubbleColor = isMe ? colors.primary : colors.surface;
    final textColor = isMe ? colors.onPrimary : colors.textPrimary;
    final metaColor = isMe
        ? colors.onPrimary.withValues(alpha: 0.78)
        : colors.textMuted;

    return Align(
      alignment: isMe ? Alignment.centerRight : Alignment.centerLeft,
      child: Padding(
        padding: const EdgeInsets.only(bottom: 8),
        child: ConstrainedBox(
          constraints: BoxConstraints(maxWidth: maxBubbleWidth),
          child: GestureDetector(
            onLongPress: onLongPress,
            child: Container(
              padding: const EdgeInsets.fromLTRB(12, 9, 12, 8),
              decoration: BoxDecoration(
                color: bubbleColor,
                borderRadius: BorderRadius.only(
                  topLeft: const Radius.circular(16),
                  topRight: const Radius.circular(16),
                  bottomLeft: Radius.circular(isMe ? 16 : 4),
                  bottomRight: Radius.circular(isMe ? 4 : 16),
                ),
                border: isMe ? null : Border.all(color: colors.border),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  if (showSenderName) ...[
                    Text(
                      message.senderName,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: AppTextStyles.labelSmall.copyWith(
                        fontSize: 11,
                        fontWeight: FontWeight.w700,
                        color: colors.primaryDark,
                      ),
                    ),
                    const SizedBox(height: 4),
                  ],
                  if (message.replyTo != null && !message.isDeleted) ...[
                    Container(
                      width: double.infinity,
                      margin: const EdgeInsets.only(bottom: 6),
                      padding: const EdgeInsets.symmetric(
                        horizontal: 8,
                        vertical: 6,
                      ),
                      decoration: BoxDecoration(
                        color: isMe
                            ? colors.onPrimary.withValues(alpha: 0.14)
                            : colors.surfaceVariant,
                        borderRadius: BorderRadius.circular(8),
                        border: Border(
                          left: BorderSide(
                            color: isMe ? colors.onPrimary : colors.primary,
                            width: 3,
                          ),
                        ),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            message.replyTo!.senderName,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: AppTextStyles.caption.copyWith(
                              fontWeight: FontWeight.w700,
                              color: isMe
                                  ? colors.onPrimary
                                  : colors.primaryDark,
                            ),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            message.replyTo!.previewText,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: AppTextStyles.caption.copyWith(
                              color: metaColor,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                  Text(
                    message.isDeleted
                        ? (isMe
                              ? 'Anda menghapus pesan ini'
                              : 'Pesan telah dihapus')
                        : message.text,
                    style: AppTextStyles.bodyMedium.copyWith(
                      color: message.isDeleted ? metaColor : textColor,
                      fontStyle: message.isDeleted
                          ? FontStyle.italic
                          : FontStyle.normal,
                      height: 1.35,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Row(
                    mainAxisSize: MainAxisSize.min,
                    mainAxisAlignment: MainAxisAlignment.end,
                    children: [
                      Text(
                        formatChatHourMinute(message.sentAt),
                        style: AppTextStyles.caption.copyWith(
                          fontSize: 10,
                          color: metaColor,
                        ),
                      ),
                      if (isMe && !message.isDeleted) ...[
                        const SizedBox(width: 4),
                        AkarSvgIcon(
                          AkarIconName.check,
                          size: 14,
                          color: metaColor,
                        ),
                      ],
                    ],
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _ChatComposerBar extends StatelessWidget {
  final TextEditingController controller;
  final FocusNode focusNode;
  final bool hasInput;
  final MemberChatReplyRef? replyingTo;
  final ValueChanged<String> onChanged;
  final VoidCallback onCancelReply;
  final VoidCallback onSend;

  const _ChatComposerBar({
    required this.controller,
    required this.focusNode,
    required this.hasInput,
    required this.replyingTo,
    required this.onChanged,
    required this.onCancelReply,
    required this.onSend,
  });

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    return Container(
      decoration: BoxDecoration(
        color: colors.surface,
        border: Border(top: BorderSide(color: colors.border)),
      ),
      child: SafeArea(
        top: false,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(12, 8, 12, 8),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              if (replyingTo != null)
                Container(
                  width: double.infinity,
                  margin: const EdgeInsets.only(bottom: 8),
                  padding: const EdgeInsets.fromLTRB(10, 6, 4, 6),
                  decoration: BoxDecoration(
                    color: colors.surfaceVariant,
                    borderRadius: BorderRadius.circular(10),
                    border: Border(
                      left: BorderSide(color: colors.primary, width: 3),
                    ),
                  ),
                  child: Row(
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Membalas ${replyingTo!.senderName}',
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: AppTextStyles.caption.copyWith(
                                fontWeight: FontWeight.w700,
                                color: colors.primaryDark,
                              ),
                            ),
                            Text(
                              replyingTo!.previewText,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: AppTextStyles.caption.copyWith(
                                color: colors.textSecondary,
                              ),
                            ),
                          ],
                        ),
                      ),
                      IconButton(
                        tooltip: 'Batalkan balasan',
                        onPressed: onCancelReply,
                        icon: AkarSvgIcon(
                          AkarIconName.close,
                          size: 18,
                          color: colors.textMuted,
                        ),
                      ),
                    ],
                  ),
                ),
              Row(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Expanded(
                    child: TextField(
                      controller: controller,
                      focusNode: focusNode,
                      minLines: 1,
                      maxLines: 4,
                      textCapitalization: TextCapitalization.sentences,
                      onChanged: onChanged,
                      style: AppTextStyles.bodyMedium.copyWith(
                        color: colors.textPrimary,
                      ),
                      decoration: InputDecoration(
                        hintText: 'Tulis pesan...',
                        hintStyle: AppTextStyles.bodyMedium.copyWith(
                          color: colors.textHint,
                        ),
                        filled: true,
                        fillColor: colors.surfaceVariant,
                        contentPadding: const EdgeInsets.symmetric(
                          horizontal: 14,
                          vertical: 12,
                        ),
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(20),
                          borderSide: BorderSide(color: colors.border),
                        ),
                        enabledBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(20),
                          borderSide: BorderSide(color: colors.border),
                        ),
                        focusedBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(20),
                          borderSide: BorderSide(
                            color: colors.primary,
                            width: 1.4,
                          ),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  SizedBox(
                    width: 48,
                    height: 48,
                    child: IconButton(
                      tooltip: 'Kirim pesan',
                      onPressed: hasInput ? onSend : null,
                      style: IconButton.styleFrom(
                        backgroundColor: hasInput
                            ? colors.primary
                            : colors.surfaceElevated,
                        foregroundColor: hasInput
                            ? colors.onPrimary
                            : colors.textDisabled,
                        shape: const CircleBorder(),
                      ),
                      icon: AkarSvgIcon(
                        AkarIconName.send,
                        style: AkarIconStyle.bold,
                        size: 20,
                        color: hasInput
                            ? colors.onPrimary
                            : colors.textDisabled,
                        cutoutColor: hasInput
                            ? colors.primary
                            : colors.surfaceElevated,
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _EmptyRoomMessagesView extends StatelessWidget {
  final MemberChatRoom room;

  const _EmptyRoomMessagesView({required this.room});

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            MemberChatAvatar(
              initials: room.initials,
              isGroup: room.isGroup,
              isOnline: room.isOnline,
              size: 64,
            ),
            const SizedBox(height: 12),
            Text(
              room.name,
              textAlign: TextAlign.center,
              style: AppTextStyles.titleMedium.copyWith(
                fontWeight: FontWeight.w700,
                color: colors.textPrimary,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              room.subtitle,
              textAlign: TextAlign.center,
              style: AppTextStyles.bodySmall.copyWith(
                color: colors.textSecondary,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              'Kirim pesan pertama untuk memulai koordinasi.',
              textAlign: TextAlign.center,
              style: AppTextStyles.caption.copyWith(color: colors.textMuted),
            ),
          ],
        ),
      ),
    );
  }
}

class _RoomInfoSheet extends StatelessWidget {
  final MemberChatRoom room;
  final List<MemberContact> members;

  const _RoomInfoSheet({required this.room, required this.members});

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    return SafeArea(
      top: false,
      child: ConstrainedBox(
        constraints: BoxConstraints(
          maxHeight: MediaQuery.sizeOf(context).height * 0.7,
        ),
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 20),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 40,
                height: 4,
                decoration: BoxDecoration(
                  color: colors.borderStrong,
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
              const SizedBox(height: 16),
              MemberChatAvatar(
                initials: room.initials,
                isGroup: room.isGroup,
                isOnline: room.isOnline,
                size: 56,
              ),
              const SizedBox(height: 10),
              Text(
                room.name,
                textAlign: TextAlign.center,
                style: AppTextStyles.titleLarge.copyWith(
                  fontWeight: FontWeight.w700,
                  color: colors.textPrimary,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                room.subtitle,
                textAlign: TextAlign.center,
                style: AppTextStyles.bodySmall.copyWith(
                  color: colors.textSecondary,
                ),
              ),
              Divider(height: 24, color: colors.divider),
              Align(
                alignment: Alignment.centerLeft,
                child: Text(
                  room.isGroup
                      ? 'Anggota Grup (${members.length})'
                      : 'Informasi Anggota',
                  style: AppTextStyles.labelLarge.copyWith(
                    color: colors.textPrimary,
                  ),
                ),
              ),
              const SizedBox(height: 8),
              Flexible(
                child: ListView.separated(
                  shrinkWrap: true,
                  itemCount: members.length,
                  separatorBuilder: (_, _) => const SizedBox(height: 6),
                  itemBuilder: (context, index) {
                    final member = members[index];
                    return ListTile(
                      contentPadding: EdgeInsets.zero,
                      leading: MemberChatAvatar(
                        initials: member.initials,
                        isOnline: member.isOnline,
                        size: 40,
                      ),
                      title: Text(
                        member.name,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: AppTextStyles.bodyMedium.copyWith(
                          fontWeight: FontWeight.w600,
                          color: colors.textPrimary,
                        ),
                      ),
                      subtitle: Text(
                        '${member.roleLabel}, ${member.unit}',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: AppTextStyles.caption.copyWith(
                          color: colors.textSecondary,
                        ),
                      ),
                    );
                  },
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
