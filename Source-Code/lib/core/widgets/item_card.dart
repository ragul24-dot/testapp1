import 'package:material_ui/material_ui.dart';

import '../../features/items/domain/item_model.dart';
import '../theme/app_colors.dart';
import '../theme/app_spacing.dart';
import 'status_badge.dart';

/// Visually clear feed card displaying image, status, distance, category, date, and location.
class NeighbourhoodItemCard extends StatelessWidget {
  const NeighbourhoodItemCard({
    super.key,
    required this.item,
    required this.onTap,
    this.isSaved = false,
    this.onToggleSaved,
  });

  final ItemReport item;
  final VoidCallback onTap;
  final bool isSaved;
  final VoidCallback? onToggleSaved;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = AppColors.of(context);
    final initial = item.reporterName.trim().isNotEmpty
        ? item.reporterName.trim()[0].toUpperCase()
        : 'N';
    final dateText = item.eventDateLabel ?? item.timeAgo;
    final hasMemoryImage =
        item.photos.isNotEmpty && item.photos.first.bytes != null;

    return Card(
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(AppRadius.lg),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Visual media header with status and distance overlays
            SizedBox(
              height: 112,
              width: double.infinity,
              child: Stack(
                fit: StackFit.expand,
                children: [
                  if (hasMemoryImage)
                    Image.memory(
                      item.photos.first.bytes!,
                      fit: BoxFit.cover,
                      semanticLabel:
                          '${item.type == ReportType.lost ? 'Lost' : 'Found'} item photo for ${item.title}',
                    )
                  else
                    Semantics(
                      image: true,
                      label: item.primaryPhotoLabel != null
                          ? '${item.category.label} preview: ${item.primaryPhotoLabel}'
                          : '${item.category.label} item illustration for ${item.title}',
                      child: Container(
                        color: colors.trustTint,
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(
                              item.category.icon,
                              color: theme.colorScheme.primary,
                              size: 36,
                            ),
                            if (item.primaryPhotoLabel != null) ...[
                              const SizedBox(height: 4),
                              Padding(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: AppSpacing.md,
                                ),
                                child: Text(
                                  item.primaryPhotoLabel!,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: theme.textTheme.labelSmall?.copyWith(
                                    color: colors.textMuted,
                                  ),
                                ),
                              ),
                            ],
                          ],
                        ),
                      ),
                    ),
                  Positioned(
                    top: AppSpacing.sm,
                    left: AppSpacing.sm,
                    child: ItemStatusBadge(
                      type: item.type,
                      status: item.status,
                    ),
                  ),
                  Positioned(
                    top: AppSpacing.sm,
                    right: AppSpacing.sm,
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: AppSpacing.xs,
                        vertical: 4,
                      ),
                      decoration: BoxDecoration(
                        color: theme.colorScheme.surface.withValues(alpha: 0.92),
                        borderRadius: BorderRadius.circular(AppRadius.pill),
                        border: Border.all(color: colors.borderSubtle),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(
                            Icons.near_me_outlined,
                            size: 13,
                            color: theme.colorScheme.primary,
                          ),
                          const SizedBox(width: 3),
                          Text(
                            item.effectiveDistanceLabel,
                            style: theme.textTheme.labelSmall?.copyWith(
                              color: theme.colorScheme.onSurface,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                  if (item.photos.length > 1)
                    Positioned(
                      right: AppSpacing.sm,
                      bottom: AppSpacing.xs,
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: AppSpacing.xs,
                          vertical: 2,
                        ),
                        decoration: BoxDecoration(
                          color: theme.colorScheme.surface.withValues(alpha: 0.92),
                          borderRadius: BorderRadius.circular(AppRadius.pill),
                        ),
                        child: Text(
                          '+${item.photos.length - 1} photos',
                          style: theme.textTheme.labelSmall,
                        ),
                      ),
                    ),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(AppSpacing.md),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: AppSpacing.xs,
                          vertical: 3,
                        ),
                        decoration: BoxDecoration(
                          color: theme.colorScheme.surfaceContainer,
                          borderRadius: BorderRadius.circular(AppRadius.pill),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(
                              item.category.icon,
                              size: 14,
                              color: theme.colorScheme.primary,
                            ),
                            const SizedBox(width: 4),
                            Text(
                              item.category.label,
                              style: theme.textTheme.labelSmall,
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(width: AppSpacing.xs),
                      Icon(
                        Icons.event_outlined,
                        size: 14,
                        color: colors.textMuted,
                      ),
                      const SizedBox(width: 4),
                      Expanded(
                        child: Text(
                          dateText,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: theme.textTheme.bodySmall?.copyWith(
                            color: colors.textMuted,
                          ),
                        ),
                      ),
                      Text(
                        item.timeAgo,
                        style: theme.textTheme.labelSmall?.copyWith(
                          color: colors.textMuted,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: AppSpacing.xs),
                  Text(
                    item.title,
                    style: theme.textTheme.titleMedium,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
                  const SizedBox(height: AppSpacing.xxs),
                  Text(
                    item.description,
                    style: theme.textTheme.bodyMedium?.copyWith(
                      color: colors.textMuted,
                    ),
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
                  const SizedBox(height: AppSpacing.sm),
                  Divider(height: 1, color: colors.borderSubtle),
                  const SizedBox(height: AppSpacing.sm),
                  Row(
                    children: [
                      CircleAvatar(
                        radius: 12,
                        backgroundColor: theme.colorScheme.secondaryContainer,
                        child: Text(
                          initial,
                          style: theme.textTheme.labelSmall?.copyWith(
                            color: theme.colorScheme.onSecondaryContainer,
                          ),
                        ),
                      ),
                      const SizedBox(width: AppSpacing.xs),
                      Expanded(
                        child: Text(
                          item.publicLocationLabel,
                          style: theme.textTheme.bodySmall?.copyWith(
                            color: theme.colorScheme.onSurface,
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                      if (item.location?.isApproximate ?? false) ...[
                        const SizedBox(width: AppSpacing.xxs),
                        Tooltip(
                          message: 'Privacy-friendly approximate area',
                          child: Icon(
                            Icons.shield_outlined,
                            size: 14,
                            color: theme.colorScheme.primary,
                            semanticLabel: 'Approximate privacy zone',
                          ),
                        ),
                      ],
                      if (onToggleSaved != null) ...[
                        const SizedBox(width: AppSpacing.xxs),
                        IconButton(
                          onPressed: onToggleSaved,
                          tooltip: isSaved
                              ? 'Remove bookmark ${item.title}'
                              : 'Bookmark ${item.title}',
                          constraints: const BoxConstraints(
                            minWidth: AppSizes.minTouchTarget,
                            minHeight: AppSizes.minTouchTarget,
                          ),
                          iconSize: 20,
                          color: isSaved
                              ? theme.colorScheme.primary
                              : colors.textMuted,
                          icon: Icon(
                            isSaved
                                ? Icons.bookmark
                                : Icons.bookmark_border,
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
    );
  }
}
