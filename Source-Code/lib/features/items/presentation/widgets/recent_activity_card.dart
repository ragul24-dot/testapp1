import 'package:material_ui/material_ui.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../domain/item_model.dart';

/// Compact rounded card highlighting recent neighbourhood lost/found activity.
class RecentActivityCard extends StatelessWidget {
  const RecentActivityCard({
    super.key,
    required this.items,
    required this.onItemTap,
  });

  final List<ItemReport> items;
  final ValueChanged<ItemReport> onItemTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = AppColors.of(context);
    final recent = items.take(3).toList();

    return Card(
      child: Column(
        children: [
          for (var i = 0; i < recent.length; i++) ...[
            _ActivityTile(
              item: recent[i],
              onTap: () => onItemTap(recent[i]),
            ),
            if (i < recent.length - 1)
              Divider(
                height: 1,
                indent: AppSpacing.md,
                endIndent: AppSpacing.md,
                color: colors.borderSubtle,
              ),
          ],
          if (recent.isEmpty)
            Padding(
              padding: const EdgeInsets.all(AppSpacing.md),
              child: Text(
                'No neighbourhood activity yet.',
                style: theme.textTheme.bodyMedium?.copyWith(
                  color: colors.textMuted,
                ),
              ),
            ),
        ],
      ),
    );
  }
}

class _ActivityTile extends StatelessWidget {
  const _ActivityTile({required this.item, required this.onTap});

  final ItemReport item;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = AppColors.of(context);

    final (IconData icon, Color bg, Color fg, String actionText) =
        item.status == ReportStatus.reunited
            ? (
                Icons.verified_outlined,
                colors.reunitedContainer,
                colors.reunited,
                'Reunited · ${item.title}',
              )
            : switch (item.type) {
                ReportType.lost => (
                    Icons.search_outlined,
                    colors.lostContainer,
                    colors.lost,
                    'Lost near ${item.landmark}',
                  ),
                ReportType.found => (
                    Icons.volunteer_activism_outlined,
                    colors.foundContainer,
                    colors.found,
                    'Found near ${item.landmark}',
                  ),
              };

    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(AppRadius.lg),
      child: Padding(
        padding: const EdgeInsets.symmetric(
          horizontal: AppSpacing.md,
          vertical: AppSpacing.sm,
        ),
        child: Row(
          children: [
            Container(
              width: 36,
              height: 36,
              decoration: BoxDecoration(
                color: bg,
                borderRadius: BorderRadius.circular(AppRadius.sm),
              ),
              child: Icon(icon, size: AppSizes.iconSm, color: fg),
            ),
            const SizedBox(width: AppSpacing.sm),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    item.title,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: theme.textTheme.titleSmall,
                  ),
                  Text(
                    '${item.reporterName} · $actionText',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: colors.textMuted,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(width: AppSpacing.xs),
            Text(
              item.timeAgo,
              style: theme.textTheme.labelSmall?.copyWith(
                color: colors.textMuted,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
