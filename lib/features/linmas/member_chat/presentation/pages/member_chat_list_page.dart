import 'package:akar/core/routes/app_router.dart';
import 'package:akar/core/theme/app_color_scheme.dart';
import 'package:akar/core/theme/app_text_styles.dart';
import 'package:akar/core/widgets/app_bar_circle_button.dart';
import 'package:akar/core/widgets/app_page_bar.dart';
import 'package:akar/features/linmas/member_chat/presentation/models/member_chat_models.dart';
import 'package:akar/features/linmas/member_chat/presentation/state/member_chat_mock_store.dart';
import 'package:akar/features/linmas/member_chat/presentation/widgets/member_chat_avatar.dart';
import 'package:material_ui/material_ui.dart';

class MemberChatListPage extends StatefulWidget {
  final bool isEmbedded;

  const MemberChatListPage({super.key, this.isEmbedded = false});

  @override
  State<MemberChatListPage> createState() => _MemberChatListPageState();
}

class _MemberChatListPageState extends State<MemberChatListPage> {
  final TextEditingController _searchController = TextEditingController();
  final FocusNode _searchFocusNode = FocusNode();
  String _query = '';
  MemberChatFilter _filter = MemberChatFilter.all;

  @override
  void dispose() {
    _searchController.dispose();
    _searchFocusNode.dispose();
    super.dispose();
  }

  List<MemberChatRoom> _filterRooms(List<MemberChatRoom> rooms) {
    final keyword = _query.trim().toLowerCase();
    final filtered = rooms.where((room) {
      if (_filter == MemberChatFilter.direct && room.isGroup) return false;
      if (_filter == MemberChatFilter.group && !room.isGroup) return false;
      if (keyword.isEmpty) return true;
      final lastText = room.lastMessage?.text.toLowerCase() ?? '';
      return room.name.toLowerCase().contains(keyword) ||
          room.subtitle.toLowerCase().contains(keyword) ||
          lastText.contains(keyword);
    }).toList();
    filtered.sort((a, b) => b.lastActivityAt.compareTo(a.lastActivityAt));
    return filtered;
  }

  void _resetFilters() {
    _searchController.clear();
    setState(() {
      _query = '';
      _filter = MemberChatFilter.all;
    });
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;

    return Scaffold(
      backgroundColor: colors.background,
      appBar: widget.isEmbedded
          ? null
          : AppPageBar(
              titleWidget: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Image.asset(
                    MemberChatMockStore.logoAssetPath,
                    width: 30,
                    height: 30,
                    fit: BoxFit.contain,
                    errorBuilder: (context, error, stackTrace) => Icon(
                      Icons.forum_outlined,
                      size: 22,
                      color: colors.primaryDark,
                    ),
                  ),
                  const SizedBox(width: 8),
                  Flexible(
                    child: Text(
                      'ASLINMAS Chat',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: AppTextStyles.headlineSmall.copyWith(
                        color: colors.textPrimary,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ],
              ),
              actions: [
                AppBarCircleButton(
                  onPressed: () => AppRouter.toMemberChatNew(context),
                  icon: Icons.add_comment_outlined,
                  tooltip: 'Percakapan baru',
                ),
              ],
            ),
      body: SafeArea(
        top: false,
        child: Column(
          children: [
            if (widget.isEmbedded)
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 12, 16, 0),
                child: Row(
                  children: [
                    Image.asset(
                      MemberChatMockStore.logoAssetPath,
                      width: 26,
                      height: 26,
                      fit: BoxFit.contain,
                      errorBuilder: (context, error, stackTrace) => Icon(
                        Icons.forum_outlined,
                        size: 20,
                        color: colors.primaryDark,
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        'ASLINMAS Chat',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: AppTextStyles.headlineSmall.copyWith(
                          color: colors.textPrimary,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                    AppBarCircleButton(
                      onPressed: () => AppRouter.toMemberChatNew(context),
                      icon: Icons.add_comment_outlined,
                      tooltip: 'Percakapan baru',
                    ),
                  ],
                ),
              ),
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
              child: TextField(
                controller: _searchController,
                focusNode: _searchFocusNode,
                onChanged: (value) => setState(() => _query = value),
                textInputAction: TextInputAction.search,
                style: AppTextStyles.bodyMedium.copyWith(
                  color: colors.textPrimary,
                ),
                decoration: InputDecoration(
                  hintText: 'Cari anggota atau grup...',
                  hintStyle: AppTextStyles.bodyMedium.copyWith(
                    color: colors.textHint,
                  ),
                  filled: true,
                  fillColor: colors.surface,
                  contentPadding: const EdgeInsets.symmetric(
                    horizontal: 14,
                    vertical: 12,
                  ),
                  prefixIcon: Icon(
                    Icons.search_rounded,
                    color: colors.textHint,
                    size: 22,
                  ),
                  suffixIcon: _query.isNotEmpty
                      ? IconButton(
                          tooltip: 'Hapus pencarian',
                          onPressed: () {
                            _searchController.clear();
                            setState(() => _query = '');
                          },
                          icon: Icon(
                            Icons.close_rounded,
                            color: colors.textMuted,
                            size: 20,
                          ),
                        )
                      : null,
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(14),
                    borderSide: BorderSide(color: colors.border),
                  ),
                  enabledBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(14),
                    borderSide: BorderSide(color: colors.border),
                  ),
                  focusedBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(14),
                    borderSide: BorderSide(color: colors.primary, width: 1.4),
                  ),
                ),
              ),
            ),
            SizedBox(
              height: 46,
              child: ListView.separated(
                scrollDirection: Axis.horizontal,
                padding: const EdgeInsets.symmetric(horizontal: 16),
                itemCount: 3,
                separatorBuilder: (_, _) => const SizedBox(width: 8),
                itemBuilder: (context, index) {
                  const options = <(String, MemberChatFilter)>[
                    ('Semua', MemberChatFilter.all),
                    ('Pribadi', MemberChatFilter.direct),
                    ('Grup', MemberChatFilter.group),
                  ];
                  final (label, value) = options[index];
                  final isSelected = _filter == value;
                  return ChoiceChip(
                    label: Text(
                      label,
                      style: AppTextStyles.labelMedium.copyWith(
                        color: isSelected
                            ? colors.primaryDark
                            : colors.textSecondary,
                        fontWeight: isSelected
                            ? FontWeight.w700
                            : FontWeight.w500,
                      ),
                    ),
                    selected: isSelected,
                    onSelected: (_) => setState(() => _filter = value),
                    backgroundColor: colors.surface,
                    selectedColor: colors.primaryLight,
                    side: BorderSide(
                      color: isSelected ? colors.primary : colors.border,
                    ),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(10),
                    ),
                  );
                },
              ),
            ),
            const SizedBox(height: 8),
            Expanded(
              child: ValueListenableBuilder<List<MemberChatRoom>>(
                valueListenable: MemberChatMockStore.instance,
                builder: (context, rooms, _) {
                  final filtered = _filterRooms(rooms);
                  if (filtered.isEmpty) {
                    return _EmptyChatListView(
                      hasActiveFilter:
                          _query.isNotEmpty || _filter != MemberChatFilter.all,
                      onResetFilter: _resetFilters,
                      onStartNewChat: () => AppRouter.toMemberChatNew(context),
                    );
                  }

                  return ListView.separated(
                    keyboardDismissBehavior:
                        ScrollViewKeyboardDismissBehavior.onDrag,
                    padding: const EdgeInsets.fromLTRB(16, 4, 16, 24),
                    itemCount: filtered.length,
                    separatorBuilder: (_, _) => const SizedBox(height: 10),
                    itemBuilder: (context, index) {
                      final room = filtered[index];
                      return _MemberChatRoomTile(
                        room: room,
                        onTap: () =>
                            AppRouter.toMemberChatRoom(context, room.id),
                      );
                    },
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _MemberChatRoomTile extends StatelessWidget {
  final MemberChatRoom room;
  final VoidCallback onTap;

  const _MemberChatRoomTile({required this.room, required this.onTap});

  String _previewText() {
    final last = room.lastMessage;
    if (last == null) {
      return room.isGroup
          ? 'Grup dibuat. Mulai koordinasi sekarang.'
          : 'Belum ada pesan. Sapa rekan Anda.';
    }
    if (last.isDeleted) {
      return last.isMe
          ? 'Anda menghapus pesan ini'
          : 'Pesan telah dihapus';
    }
    if (room.isGroup) {
      final prefix = last.isMe
          ? 'Anda'
          : last.senderName.split(' ').first;
      return '$prefix: ${last.text}';
    }
    return last.isMe ? 'Anda: ${last.text}' : last.text;
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    final hasUnread = room.unreadCount > 0;
    final last = room.lastMessage;

    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(16),
        child: Container(
          constraints: const BoxConstraints(minHeight: 74),
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
          decoration: BoxDecoration(
            color: colors.surface,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(
              color: hasUnread ? colors.primaryBorder : colors.border,
            ),
          ),
          child: Row(
            children: [
              MemberChatAvatar(
                initials: room.initials,
                isGroup: room.isGroup,
                isOnline: room.isOnline,
                size: 48,
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: Text(
                            room.name,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: AppTextStyles.titleMedium.copyWith(
                              fontSize: 14,
                              fontWeight: FontWeight.w700,
                              color: colors.textPrimary,
                            ),
                          ),
                        ),
                        const SizedBox(width: 8),
                        Text(
                          formatChatListTime(room.lastActivityAt),
                          style: AppTextStyles.caption.copyWith(
                            color: hasUnread
                                ? colors.primaryDark
                                : colors.textMuted,
                            fontWeight: hasUnread
                                ? FontWeight.w700
                                : FontWeight.w400,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 4),
                    Row(
                      children: [
                        Expanded(
                          child: Text(
                            _previewText(),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: AppTextStyles.bodySmall.copyWith(
                              fontStyle: last?.isDeleted == true
                                  ? FontStyle.italic
                                  : FontStyle.normal,
                              fontWeight: hasUnread
                                  ? FontWeight.w600
                                  : FontWeight.w400,
                              color: hasUnread
                                  ? colors.textPrimary
                                  : colors.textSecondary,
                            ),
                          ),
                        ),
                        if (hasUnread) ...[
                          const SizedBox(width: 8),
                          Container(
                            constraints: const BoxConstraints(
                              minWidth: 22,
                              minHeight: 22,
                            ),
                            padding: const EdgeInsets.symmetric(horizontal: 6),
                            alignment: Alignment.center,
                            decoration: BoxDecoration(
                              color: colors.primary,
                              borderRadius: BorderRadius.circular(11),
                            ),
                            child: Text(
                              room.unreadCount > 99
                                  ? '99+'
                                  : '${room.unreadCount}',
                              style: AppTextStyles.labelSmall.copyWith(
                                fontSize: 10,
                                fontWeight: FontWeight.w700,
                                color: colors.onPrimary,
                              ),
                            ),
                          ),
                        ],
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _EmptyChatListView extends StatelessWidget {
  final bool hasActiveFilter;
  final VoidCallback onResetFilter;
  final VoidCallback onStartNewChat;

  const _EmptyChatListView({
    required this.hasActiveFilter,
    required this.onResetFilter,
    required this.onStartNewChat,
  });

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Image.asset(
              MemberChatMockStore.logoAssetPath,
              width: 72,
              height: 72,
              fit: BoxFit.contain,
              errorBuilder: (context, error, stackTrace) => Icon(
                Icons.forum_outlined,
                size: 48,
                color: colors.textHint,
              ),
            ),
            const SizedBox(height: 12),
            Text(
              hasActiveFilter
                  ? 'Percakapan tidak ditemukan'
                  : 'Belum ada percakapan',
              style: AppTextStyles.titleMedium.copyWith(
                fontWeight: FontWeight.w700,
                color: colors.textPrimary,
              ),
            ),
            const SizedBox(height: 6),
            Text(
              hasActiveFilter
                  ? 'Coba kata kunci lain atau ubah filter percakapan.'
                  : 'Mulai obrolan pribadi atau buat grup koordinasi antar anggota.',
              textAlign: TextAlign.center,
              style: AppTextStyles.bodySmall.copyWith(
                color: colors.textSecondary,
              ),
            ),
            const SizedBox(height: 16),
            if (hasActiveFilter)
              TextButton(
                onPressed: onResetFilter,
                child: Text(
                  'Reset Filter',
                  style: AppTextStyles.labelLarge.copyWith(
                    color: colors.primaryDark,
                  ),
                ),
              )
            else
              ElevatedButton(
                onPressed: onStartNewChat,
                style: ElevatedButton.styleFrom(
                  minimumSize: const Size(180, 48),
                  backgroundColor: colors.primary,
                  foregroundColor: colors.onPrimary,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(14),
                  ),
                ),
                child: const Text('Mulai Percakapan'),
              ),
          ],
        ),
      ),
    );
  }
}
