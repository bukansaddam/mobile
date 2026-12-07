import 'package:akar/core/theme/app_color_scheme.dart';
import 'package:akar/core/widgets/akar_svg_icon.dart';
import 'package:akar/core/widgets/app_bar_notification_badge.dart';
import 'package:akar/features/linmas/member_chat/presentation/models/member_chat_models.dart';
import 'package:akar/features/linmas/member_chat/presentation/state/member_chat_mock_store.dart';
import 'package:material_ui/material_ui.dart';

class MemberChatAppBarButton extends StatelessWidget {
  final VoidCallback onPressed;
  final int? unreadCountOverride;

  const MemberChatAppBarButton({
    super.key,
    required this.onPressed,
    this.unreadCountOverride,
  });

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    return SizedBox(
      width: 48,
      height: 48,
      child: Stack(
        alignment: Alignment.center,
        children: [
          Semantics(
            button: true,
            label: 'ASLINMAS Chat',
            child: Tooltip(
              message: 'ASLINMAS Chat',
              child: IconButton(
                onPressed: onPressed,
                padding: EdgeInsets.zero,
                constraints: const BoxConstraints(minWidth: 48, minHeight: 48),
                style: IconButton.styleFrom(
                  tapTargetSize: MaterialTapTargetSize.padded,
                ),
                icon: Container(
                  width: 36,
                  height: 36,
                  padding: const EdgeInsets.all(4),
                  decoration: BoxDecoration(
                    color: colors.surface.withValues(alpha: 0.92),
                    shape: BoxShape.circle,
                  ),
                  child: Image.asset(
                    MemberChatMockStore.logoAssetPath,
                    fit: BoxFit.contain,
                    errorBuilder: (context, error, stackTrace) => AkarSvgIcon(
                      AkarIconName.chat,
                      size: 20,
                      color: colors.primaryDark,
                    ),
                  ),
                ),
              ),
            ),
          ),
          if (unreadCountOverride != null)
            AppBarNotificationBadge(count: unreadCountOverride!)
          else
            ValueListenableBuilder<List<MemberChatRoom>>(
              valueListenable: MemberChatMockStore.instance,
              builder: (context, rooms, _) {
                final unread = rooms.fold<int>(
                  0,
                  (sum, room) => sum + room.unreadCount,
                );
                return AppBarNotificationBadge(count: unread);
              },
            ),
        ],
      ),
    );
  }
}
