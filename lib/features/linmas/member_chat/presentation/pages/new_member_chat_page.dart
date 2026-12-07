import 'package:akar/core/routes/app_router.dart';
import 'package:akar/core/theme/app_color_scheme.dart';
import 'package:akar/core/theme/app_text_styles.dart';
import 'package:akar/core/widgets/akar_svg_icon.dart';
import 'package:akar/core/widgets/app_page_bar.dart';
import 'package:akar/features/linmas/member_chat/presentation/models/member_chat_models.dart';
import 'package:akar/features/linmas/member_chat/presentation/state/member_chat_mock_store.dart';
import 'package:akar/features/linmas/member_chat/presentation/widgets/member_chat_avatar.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

class NewMemberChatPage extends StatefulWidget {
  const NewMemberChatPage({super.key});

  @override
  State<NewMemberChatPage> createState() => _NewMemberChatPageState();
}

class _NewMemberChatPageState extends State<NewMemberChatPage> {
  final TextEditingController _searchController = TextEditingController();
  final TextEditingController _groupNameController = TextEditingController();
  final FocusNode _searchFocusNode = FocusNode();
  final FocusNode _groupNameFocusNode = FocusNode();

  bool _isGroupMode = false;
  String _query = '';
  final Set<String> _selectedMemberIds = <String>{};

  @override
  void dispose() {
    _searchController.dispose();
    _groupNameController.dispose();
    _searchFocusNode.dispose();
    _groupNameFocusNode.dispose();
    super.dispose();
  }

  List<MemberContact> get _filteredContacts {
    final keyword = _query.trim().toLowerCase();
    if (keyword.isEmpty) return MemberChatMockStore.contacts;
    return MemberChatMockStore.contacts.where((contact) {
      return contact.name.toLowerCase().contains(keyword) ||
          contact.roleLabel.toLowerCase().contains(keyword) ||
          contact.unit.toLowerCase().contains(keyword);
    }).toList();
  }

  bool get _canCreateGroup =>
      _groupNameController.text.trim().isNotEmpty &&
      _selectedMemberIds.length >= 2;

  void _openDirectChat(MemberContact contact) {
    final room = MemberChatMockStore.instance.openOrCreateDirectRoom(contact);
    context.pushReplacementNamed(
      AppRouter.memberChatRoom,
      pathParameters: {'roomId': room.id},
    );
  }

  void _createGroup() {
    if (!_canCreateGroup) return;
    final selectedContacts = MemberChatMockStore.contacts
        .where((c) => _selectedMemberIds.contains(c.id))
        .toList();
    final room = MemberChatMockStore.instance.createGroupRoom(
      name: _groupNameController.text.trim(),
      members: selectedContacts,
    );
    context.pushReplacementNamed(
      AppRouter.memberChatRoom,
      pathParameters: {'roomId': room.id},
    );
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    final contacts = _filteredContacts;

    return Scaffold(
      backgroundColor: colors.background,
      appBar: const AppPageBar(title: 'Mulai Percakapan'),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 10),
            child: _ChatModeSwitchBar(
              isGroupMode: _isGroupMode,
              onChanged: (isGroup) => setState(() => _isGroupMode = isGroup),
            ),
          ),
          if (_isGroupMode)
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 0, 16, 10),
              child: TextField(
                controller: _groupNameController,
                focusNode: _groupNameFocusNode,
                textCapitalization: TextCapitalization.words,
                onChanged: (_) => setState(() {}),
                style: AppTextStyles.bodyMedium.copyWith(
                  color: colors.textPrimary,
                ),
                decoration: InputDecoration(
                  labelText: 'Nama Grup',
                  hintText: 'Contoh: Patroli Malam RW 03',
                  hintStyle: AppTextStyles.bodyMedium.copyWith(
                    color: colors.textHint,
                  ),
                  filled: true,
                  fillColor: colors.surface,
                  contentPadding: const EdgeInsets.symmetric(
                    horizontal: 14,
                    vertical: 12,
                  ),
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
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 10),
            child: TextField(
              controller: _searchController,
              focusNode: _searchFocusNode,
              onChanged: (value) => setState(() => _query = value),
              textInputAction: TextInputAction.search,
              style: AppTextStyles.bodyMedium.copyWith(
                color: colors.textPrimary,
              ),
              decoration: InputDecoration(
                hintText: 'Cari nama anggota atau pos jaga...',
                hintStyle: AppTextStyles.bodyMedium.copyWith(
                  color: colors.textHint,
                ),
                filled: true,
                fillColor: colors.surface,
                contentPadding: const EdgeInsets.symmetric(
                  horizontal: 14,
                  vertical: 12,
                ),
                prefixIcon: Padding(
                  padding: const EdgeInsets.all(14),
                  child: AkarSvgIcon(
                    AkarIconName.search,
                    color: colors.textHint,
                    size: 20,
                  ),
                ),
                suffixIcon: _query.isNotEmpty
                    ? IconButton(
                        tooltip: 'Hapus pencarian',
                        onPressed: () {
                          _searchController.clear();
                          setState(() => _query = '');
                        },
                        icon: AkarSvgIcon(
                          AkarIconName.close,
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
          if (_isGroupMode)
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 0, 16, 8),
              child: Align(
                alignment: Alignment.centerLeft,
                child: Text(
                  'Pilih minimal 2 anggota (${_selectedMemberIds.length} dipilih)',
                  style: AppTextStyles.caption.copyWith(
                    color: colors.textSecondary,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ),
          Expanded(
            child: contacts.isEmpty
                ? Center(
                    child: Padding(
                      padding: const EdgeInsets.all(24),
                      child: Text(
                        'Anggota tidak ditemukan.',
                        style: AppTextStyles.bodyMedium.copyWith(
                          color: colors.textSecondary,
                        ),
                      ),
                    ),
                  )
                : ListView.separated(
                    keyboardDismissBehavior:
                        ScrollViewKeyboardDismissBehavior.onDrag,
                    padding: const EdgeInsets.fromLTRB(16, 2, 16, 24),
                    itemCount: contacts.length,
                    separatorBuilder: (_, _) => const SizedBox(height: 8),
                    itemBuilder: (context, index) {
                      final contact = contacts[index];
                      final isSelected = _selectedMemberIds.contains(
                        contact.id,
                      );
                      return _MemberContactTile(
                        contact: contact,
                        selectable: _isGroupMode,
                        selected: isSelected,
                        onTap: () {
                          if (_isGroupMode) {
                            setState(() {
                              if (isSelected) {
                                _selectedMemberIds.remove(contact.id);
                              } else {
                                _selectedMemberIds.add(contact.id);
                              }
                            });
                          } else {
                            _openDirectChat(contact);
                          }
                        },
                      );
                    },
                  ),
          ),
          if (_isGroupMode)
            Container(
              decoration: BoxDecoration(
                color: colors.surface,
                border: Border(top: BorderSide(color: colors.border)),
              ),
              child: SafeArea(
                top: false,
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(16, 12, 16, 12),
                  child: SizedBox(
                    width: double.infinity,
                    child: ElevatedButton(
                      onPressed: _canCreateGroup ? _createGroup : null,
                      style: ElevatedButton.styleFrom(
                        minimumSize: const Size.fromHeight(48),
                        backgroundColor: colors.primary,
                        foregroundColor: colors.onPrimary,
                        disabledBackgroundColor: colors.surfaceElevated,
                        disabledForegroundColor: colors.textDisabled,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(14),
                        ),
                      ),
                      child: const Text('Buat Grup'),
                    ),
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}

class _ChatModeSwitchBar extends StatelessWidget {
  final bool isGroupMode;
  final ValueChanged<bool> onChanged;

  const _ChatModeSwitchBar({
    required this.isGroupMode,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    return Container(
      padding: const EdgeInsets.all(4),
      decoration: BoxDecoration(
        color: colors.surface,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: colors.border),
      ),
      child: Row(
        children: [
          Expanded(
            child: _ModeTabButton(
              label: 'Chat Pribadi',
              selected: !isGroupMode,
              onTap: () => onChanged(false),
            ),
          ),
          const SizedBox(width: 4),
          Expanded(
            child: _ModeTabButton(
              label: 'Buat Grup',
              selected: isGroupMode,
              onTap: () => onChanged(true),
            ),
          ),
        ],
      ),
    );
  }
}

class _ModeTabButton extends StatelessWidget {
  final String label;
  final bool selected;
  final VoidCallback onTap;

  const _ModeTabButton({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    return Material(
      color: selected ? colors.primary : Colors.transparent,
      borderRadius: BorderRadius.circular(10),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(10),
        child: Container(
          height: 44,
          alignment: Alignment.center,
          child: Text(
            label,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: AppTextStyles.labelLarge.copyWith(
              fontSize: 13,
              color: selected ? colors.onPrimary : colors.textSecondary,
            ),
          ),
        ),
      ),
    );
  }
}

class _MemberContactTile extends StatelessWidget {
  final MemberContact contact;
  final bool selectable;
  final bool selected;
  final VoidCallback onTap;

  const _MemberContactTile({
    required this.contact,
    required this.selectable,
    required this.selected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(14),
        child: Container(
          constraints: const BoxConstraints(minHeight: 68),
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
          decoration: BoxDecoration(
            color: selected ? colors.primaryLight : colors.surface,
            borderRadius: BorderRadius.circular(14),
            border: Border.all(
              color: selected ? colors.primary : colors.border,
            ),
          ),
          child: Row(
            children: [
              MemberChatAvatar(
                initials: contact.initials,
                isOnline: contact.isOnline,
                size: 44,
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      contact.name,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: AppTextStyles.titleMedium.copyWith(
                        fontSize: 14,
                        fontWeight: FontWeight.w700,
                        color: colors.textPrimary,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      '${contact.roleLabel}, ${contact.unit}',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: AppTextStyles.bodySmall.copyWith(
                        color: colors.textSecondary,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              if (selectable)
                Icon(
                  selected
                      ? Icons.check_box_rounded
                      : Icons.check_box_outline_blank_rounded,
                  color: selected ? colors.primary : colors.textHint,
                  size: 24,
                )
              else
                AkarSvgIcon(
                  AkarIconName.chevronRight,
                  color: colors.textMuted,
                  size: 22,
                ),
            ],
          ),
        ),
      ),
    );
  }
}
