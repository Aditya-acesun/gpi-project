import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../core/theme/app_theme.dart';
import '../../models/app_notification.dart';
import '../../state/app_state.dart';
import '../../widgets/avatar_badge.dart';

class NotificationsTab extends StatelessWidget {
  const NotificationsTab({super.key});

  @override
  Widget build(BuildContext context) {
    final appState = context.watch<AppState>();
    final items = appState.notifications;

    return ListView(
      padding: const EdgeInsets.fromLTRB(12, 12, 12, 24),
      children: [
        Card(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
            child: Row(
              children: [
                const Icon(
                  Icons.notifications_active_outlined,
                  color: AppColors.primary,
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(
                    appState.unreadNotificationsCount > 0
                        ? '${appState.unreadNotificationsCount} unread update${appState.unreadNotificationsCount == 1 ? '' : 's'}'
                        : 'All caught up',
                    style: const TextStyle(
                      fontWeight: FontWeight.w700,
                      fontSize: 15,
                    ),
                  ),
                ),
                if (appState.unreadNotificationsCount > 0)
                  TextButton(
                    onPressed: appState.markAllNotificationsRead,
                    child: const Text('Mark all read'),
                  ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 10),
        if (items.isEmpty)
          const Card(
            child: Padding(
              padding: EdgeInsets.all(24),
              child: Center(
                child: Text(
                  'No notifications yet.',
                  style: TextStyle(color: AppColors.textMuted),
                ),
              ),
            ),
          )
        else
          ...items.map(
            (n) => Padding(
              padding: const EdgeInsets.only(bottom: 8),
              child: Card(
                color: n.isRead
                    ? AppColors.surface
                    : AppColors.primarySoft.withValues(alpha: 0.45),
                child: ListTile(
                  contentPadding: const EdgeInsets.symmetric(
                    horizontal: 14,
                    vertical: 8,
                  ),
                  leading: _NotificationIcon(kind: n.kind),
                  title: Text(
                    n.title,
                    style: TextStyle(
                      fontWeight: n.isRead ? FontWeight.w600 : FontWeight.w700,
                      fontSize: 14,
                      color: AppColors.textPrimary,
                    ),
                  ),
                  subtitle: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const SizedBox(height: 3),
                      Text(
                        n.body,
                        style: const TextStyle(
                          fontSize: 12.5,
                          color: AppColors.textSecondary,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        formatTimeAgo(n.createdAt),
                        style: const TextStyle(
                          fontSize: 11,
                          color: AppColors.textMuted,
                        ),
                      ),
                    ],
                  ),
                  trailing: n.isRead
                      ? const Icon(
                          Icons.chevron_right,
                          color: AppColors.textMuted,
                        )
                      : Container(
                          width: 10,
                          height: 10,
                          decoration: const BoxDecoration(
                            color: AppColors.primary,
                            shape: BoxShape.circle,
                          ),
                        ),
                  onTap: () {
                    appState.markNotificationRead(n.id);
                    appState.setTab(n.targetTabIndex);
                  },
                ),
              ),
            ),
          ),
      ],
    );
  }
}

class _NotificationIcon extends StatelessWidget {
  const _NotificationIcon({required this.kind});

  final NotificationKind kind;

  @override
  Widget build(BuildContext context) {
    final (IconData icon, Color bg, Color fg) = switch (kind) {
      NotificationKind.connection => (
          Icons.person_add_alt_1,
          AppColors.primarySoft,
          AppColors.primary,
        ),
      NotificationKind.job => (
          Icons.work_outline,
          AppColors.accentGoldSoft,
          AppColors.warning,
        ),
      NotificationKind.learning => (
          Icons.workspace_premium,
          AppColors.successSoft,
          AppColors.success,
        ),
      NotificationKind.mentor => (
          Icons.school_outlined,
          AppColors.purpleSoft,
          AppColors.purpleAccent,
        ),
      NotificationKind.reaction || NotificationKind.comment => (
          Icons.thumb_up_outlined,
          AppColors.primarySoft,
          AppColors.primary,
        ),
    };

    return CircleAvatar(
      radius: 21,
      backgroundColor: bg,
      child: Icon(icon, color: fg, size: 20),
    );
  }
}
