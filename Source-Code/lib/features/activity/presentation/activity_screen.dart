import 'package:material_ui/material_ui.dart';

import '../../../core/responsive/breakpoints.dart';
import '../../../core/responsive/responsive_layout.dart';
import '../../../core/routing/app_routes.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/widgets/empty_state_view.dart';
import '../../../core/widgets/section_header.dart';
import '../../items/domain/item_model.dart';
import '../../notifications/application/notifications_controller.dart';
import '../../notifications/domain/app_notification.dart';

/// Notifications center covering new messages, possible matches, report updates,
/// saved searches, and community announcements.
class ActivityScreen extends StatefulWidget {
  const ActivityScreen({
    super.key,
    required this.notificationsController,
    required this.items,
    required this.onBrowseNearby,
    required this.onOpenMessages,
  });

  final NotificationsController notificationsController;
  final List<ItemReport> items;
  final VoidCallback onBrowseNearby;
  final ValueChanged<String?> onOpenMessages;

  @override
  State<ActivityScreen> createState() => _ActivityScreenState();
}

class _ActivityScreenState extends State<ActivityScreen> {
  NotificationType? _selectedType;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = AppColors.of(context);

    return ListenableBuilder(
      listenable: widget.notificationsController,
      builder: (context, _) {
        final controller = widget.notificationsController;
        final all = controller.notifications;
        final filtered = _selectedType == null
            ? all
            : all.where((n) => n.type == _selectedType).toList();
        final savedSearches = controller.savedSearches;

        return ResponsiveContainer(
          maxWidth: AppBreakpoints.formMaxWidth + 120,
          applyVerticalPadding: true,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              SectionHeader(
                title: 'Notifications',
                subtitle: controller.unreadCount > 0
                    ? '${controller.unreadCount} unread neighbourhood updates'
                    : 'You are all caught up',
                actionLabel:
                    controller.unreadCount > 0 ? 'Mark all read' : null,
                onAction: controller.unreadCount > 0
                    ? controller.markAllRead
                    : null,
              ),
              const SizedBox(height: AppSpacing.sm),
              Wrap(
                spacing: AppSpacing.xs,
                runSpacing: AppSpacing.xs,
                children: [
                  ChoiceChip(
                    label: const Text('All'),
                    selected: _selectedType == null,
                    onSelected: (_) {
                      setState(() => _selectedType = null);
                    },
                  ),
                  for (final type in NotificationType.values)
                    ChoiceChip(
                      avatar: Icon(type.icon, size: 16),
                      label: Text(type.label),
                      selected: _selectedType == type,
                      onSelected: (_) {
                        setState(() => _selectedType = type);
                      },
                    ),
                ],
              ),
              if (savedSearches.isNotEmpty) ...[
                const SizedBox(height: AppSpacing.sm),
                Text(
                  'Active saved searches',
                  style: theme.textTheme.labelMedium?.copyWith(
                    color: colors.textMuted,
                  ),
                ),
                const SizedBox(height: AppSpacing.xxs),
                Wrap(
                  spacing: AppSpacing.xs,
                  runSpacing: AppSpacing.xxs,
                  children: savedSearches.map((alert) {
                    return InputChip(
                      avatar: const Icon(Icons.bookmark_outline, size: 16),
                      label: Text(alert.label),
                      onDeleted: () => controller.removeSavedSearch(alert.id),
                    );
                  }).toList(),
                ),
              ],
              const SizedBox(height: AppSpacing.md),
              if (filtered.isEmpty)
                Expanded(
                  child: EmptyStateView(
                    icon: Icons.notifications_none_outlined,
                    title: 'No notifications here',
                    subtitle:
                        'New messages, matches, report updates, and community notices will appear here.',
                    actionLabel: 'Browse nearby posts',
                    onAction: widget.onBrowseNearby,
                  ),
                )
              else
                Expanded(
                  child: ListView.separated(
                    itemCount: filtered.length,
                    separatorBuilder: (_, _) =>
                        const SizedBox(height: AppSpacing.xs),
                    itemBuilder: (context, index) {
                      final notification = filtered[index];
                      return _NotificationCard(
                        notification: notification,
                        onTap: () => _handleTap(context, notification),
                      );
                    },
                  ),
                ),
            ],
          ),
        );
      },
    );
  }

  void _handleTap(BuildContext context, AppNotification notification) {
    widget.notificationsController.markRead(notification.id);

    if (notification.relatedConversationId != null) {
      widget.onOpenMessages(notification.relatedConversationId);
      return;
    }

    if (notification.relatedItemId != null) {
      final matched = widget.items
          .where((item) => item.id == notification.relatedItemId)
          .firstOrNull;
      if (matched != null) {
        Navigator.of(context).pushNamed(
          AppRoutes.itemDetail,
          arguments: ItemDetailArgs(item: matched),
        );
      }
    }
  }
}

class _NotificationCard extends StatelessWidget {
  const _NotificationCard({
    required this.notification,
    required this.onTap,
  });

  final AppNotification notification;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = AppColors.of(context);

    final (Color bg, Color fg) = switch (notification.type) {
      NotificationType.newMessage => (
          theme.colorScheme.primaryContainer,
          theme.colorScheme.onPrimaryContainer,
        ),
      NotificationType.possibleMatch => (
          colors.foundContainer,
          colors.found,
        ),
      NotificationType.reportUpdate => (
          colors.reunitedContainer,
          colors.reunited,
        ),
      NotificationType.savedSearch => (
          theme.colorScheme.secondaryContainer,
          theme.colorScheme.onSecondaryContainer,
        ),
      NotificationType.communityAnnouncement => (
          colors.trustTint,
          theme.colorScheme.primary,
        ),
    };

    return Card(
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(AppRadius.lg),
        child: Padding(
          padding: const EdgeInsets.all(AppSpacing.md),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                width: 40,
                height: 40,
                decoration: BoxDecoration(
                  color: bg,
                  borderRadius: BorderRadius.circular(AppRadius.md),
                ),
                child: Icon(notification.type.icon, color: fg, size: 20),
              ),
              const SizedBox(width: AppSpacing.sm),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Flexible(
                          child: Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: AppSpacing.xs,
                              vertical: 2,
                            ),
                            decoration: BoxDecoration(
                              color: bg,
                              borderRadius: BorderRadius.circular(AppRadius.pill),
                            ),
                            child: Text(
                              notification.type.label,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: theme.textTheme.labelSmall?.copyWith(color: fg),
                            ),
                          ),
                        ),
                        const SizedBox(width: AppSpacing.xs),
                        Expanded(
                          child: Text(
                            notification.timestampLabel,
                            textAlign: TextAlign.end,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: theme.textTheme.labelSmall?.copyWith(
                              color: colors.textMuted,
                            ),
                          ),
                        ),
                        if (!notification.isRead) ...[
                          const SizedBox(width: 6),
                          Container(
                            width: 8,
                            height: 8,
                            decoration: BoxDecoration(
                              color: theme.colorScheme.primary,
                              shape: BoxShape.circle,
                            ),
                          ),
                        ],
                      ],
                    ),
                    const SizedBox(height: AppSpacing.xs),
                    Text(
                      notification.title,
                      style: theme.textTheme.titleSmall,
                    ),
                    const SizedBox(height: 2),
                    Text(
                      notification.body,
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: colors.textMuted,
                      ),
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
