import 'package:flutter/material.dart';
import 'package:iconsax_plus/iconsax_plus.dart';
import 'package:poseidon/core/constants/app_colors.dart';
import 'package:poseidon/core/theme/app_transitions.dart';
import 'package:poseidon/data/mock/mock_notification_data.dart';
import 'package:poseidon/ui/features/notifications/views/notification_screen.dart';

/// Minimalist, notch-safe top bar for main screens.
/// Intentionally free of redundant logo/title/avatar clutter — renders only
/// the floating tactile Notification button with generous top breathing room.
class PoseidonAppBar extends StatelessWidget implements PreferredSizeWidget {
  final int currentTabIndex;
  final VoidCallback? onNotificationTap;
  final VoidCallback? onProfileTap;

  const PoseidonAppBar({
    super.key,
    this.currentTabIndex = 0,
    this.onNotificationTap,
    this.onProfileTap,
  });

  @override
  Size get preferredSize => const Size.fromHeight(68.0);

  @override
  Widget build(BuildContext context) {
    final topPadding = MediaQuery.paddingOf(context).top;

    return Container(
      color: AppColors.pageBackground,
      padding: EdgeInsets.fromLTRB(20.0, topPadding + 16.0, 20.0, 8.0),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.end,
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          NotificationBubbleButton(onTap: onNotificationTap),
        ],
      ),
    );
  }
}

/// Reusable tactile floating notification bell button with unread count badge.
/// Used cleanly both in [PoseidonAppBar], [PoseidonSubAppBar], and overlaid
/// directly on the full-screen map.
class NotificationBubbleButton extends StatelessWidget {
  final VoidCallback? onTap;
  final double size;

  const NotificationBubbleButton({
    super.key,
    this.onTap,
    this.size = 44.0,
  });

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: MockNotificationData.sharedStore,
      builder: (context, _) {
        final unreadCount = MockNotificationData.sharedStore.unreadCount;
        return Tooltip(
          message: 'Notifikasi',
          child: TactileScale(
            pressedScale: 0.88,
            onTap:
                onTap ??
                () {
                  Navigator.push(context, NotificationScreen.route());
                },
            child: Stack(
              clipBehavior: Clip.none,
              children: [
                Container(
                  key: const Key('header_notification_button'),
                  width: size,
                  height: size,
                  decoration: BoxDecoration(
                    color: Colors.white,
                    shape: BoxShape.circle,
                    border: Border.all(
                      color: unreadCount > 0
                          ? AppColors.primaryRed.withValues(alpha: 0.22)
                          : AppColors.subtleCardBorder,
                      width: 1.2,
                    ),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withValues(alpha: 0.08),
                        blurRadius: 12.0,
                        offset: const Offset(0, 4),
                      ),
                    ],
                  ),
                  alignment: Alignment.center,
                  child: Icon(
                    unreadCount > 0
                        ? IconsaxPlusBold.notification_bing
                        : IconsaxPlusLinear.notification,
                    color: unreadCount > 0
                        ? AppColors.primaryRed
                        : AppColors.textPrimary,
                    size: 20.5,
                  ),
                ),
                if (unreadCount > 0)
                  Positioned(
                    right: -2.0,
                    top: -2.0,
                    child: Container(
                      constraints: const BoxConstraints(
                        minWidth: 18.0,
                        minHeight: 18.0,
                      ),
                      padding: const EdgeInsets.symmetric(
                        horizontal: 4.5,
                        vertical: 1.0,
                      ),
                      decoration: BoxDecoration(
                        color: AppColors.primaryRed,
                        borderRadius: BorderRadius.circular(999.0),
                        border: Border.all(color: Colors.white, width: 1.8),
                      ),
                      alignment: Alignment.center,
                      child: Text(
                        unreadCount > 9 ? '9+' : '$unreadCount',
                        style: const TextStyle(
                          fontSize: 9.5,
                          fontWeight: FontWeight.w800,
                          color: Colors.white,
                          height: 1.1,
                        ),
                      ),
                    ),
                  ),
              ],
            ),
          ),
        );
      },
    );
  }
}
