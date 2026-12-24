import 'package:material_ui/material_ui.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../items/domain/item_model.dart';
import '../../domain/match_suggestion.dart';

/// Rounded card displaying a ranked Lost <-> Found match suggestion and reasons.
class MatchSuggestionCard extends StatelessWidget {
  const MatchSuggestionCard({
    super.key,
    required this.suggestion,
    required this.onItemTap,
    this.focusItemId,
  });

  final MatchSuggestion suggestion;
  final ValueChanged<ItemReport> onItemTap;

  /// When set, shows a compact single-candidate card for the opposite item.
  final String? focusItemId;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = AppColors.of(context);

    final (Color bg, Color fg) = switch (suggestion.confidence) {
      MatchConfidence.high => (colors.foundContainer, colors.found),
      MatchConfidence.strong => (
          theme.colorScheme.primaryContainer,
          theme.colorScheme.onPrimaryContainer,
        ),
      MatchConfidence.possible => (
          colors.reunitedContainer,
          colors.reunited,
        ),
    };

    final singleTarget = focusItemId != null
        ? suggestion.otherItemFor(focusItemId!)
        : null;

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.md),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Flexible(
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: AppSpacing.sm,
                      vertical: AppSpacing.xxs + 1,
                    ),
                    decoration: BoxDecoration(
                      color: bg,
                      borderRadius: BorderRadius.circular(AppRadius.pill),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(Icons.auto_awesome_outlined, size: 14, color: fg),
                        const SizedBox(width: AppSpacing.xxs),
                        Flexible(
                          child: Text(
                            '${suggestion.scorePercent}% ${suggestion.confidence.label}',
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: theme.textTheme.labelMedium?.copyWith(
                              color: fg,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(width: AppSpacing.xs),
                Text(
                  suggestion.lostItem.category.label,
                  style: theme.textTheme.labelMedium?.copyWith(
                    color: colors.textMuted,
                  ),
                ),
              ],
            ),
            const SizedBox(height: AppSpacing.sm),
            if (singleTarget != null)
              _MatchRowItem(
                item: singleTarget,
                onTap: () => onItemTap(singleTarget),
              )
            else ...[
              _MatchRowItem(
                item: suggestion.lostItem,
                onTap: () => onItemTap(suggestion.lostItem),
              ),
              const SizedBox(height: AppSpacing.xs),
              _MatchRowItem(
                item: suggestion.foundItem,
                onTap: () => onItemTap(suggestion.foundItem),
              ),
            ],
            if (suggestion.reasons.isNotEmpty) ...[
              const SizedBox(height: AppSpacing.sm),
              Wrap(
                spacing: AppSpacing.xs,
                runSpacing: AppSpacing.xxs,
                children: suggestion.reasons.map((reason) {
                  return Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: AppSpacing.xs,
                      vertical: 3,
                    ),
                    decoration: BoxDecoration(
                      color: theme.colorScheme.surfaceContainer,
                      borderRadius: BorderRadius.circular(AppRadius.pill),
                    ),
                    child: Text(
                      reason,
                      style: theme.textTheme.labelSmall,
                    ),
                  );
                }).toList(),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class _MatchRowItem extends StatelessWidget {
  const _MatchRowItem({
    required this.item,
    required this.onTap,
  });

  final ItemReport item;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = AppColors.of(context);
    final isLost = item.type == ReportType.lost;

    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(AppRadius.md),
      child: Container(
        padding: const EdgeInsets.all(AppSpacing.sm),
        decoration: BoxDecoration(
          color: colors.surfaceElevated,
          borderRadius: BorderRadius.circular(AppRadius.md),
          border: Border.all(color: colors.borderSubtle),
        ),
        child: Row(
          children: [
            Container(
              padding: const EdgeInsets.symmetric(
                horizontal: AppSpacing.xs,
                vertical: 3,
              ),
              decoration: BoxDecoration(
                color: isLost ? colors.lostContainer : colors.foundContainer,
                borderRadius: BorderRadius.circular(AppRadius.pill),
              ),
              child: Text(
                isLost ? 'Lost' : 'Found',
                style: theme.textTheme.labelSmall?.copyWith(
                  color: isLost ? colors.lost : colors.found,
                ),
              ),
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
                    item.publicLocationLabel,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: colors.textMuted,
                    ),
                  ),
                ],
              ),
            ),
            const Icon(Icons.chevron_right, size: 18),
          ],
        ),
      ),
    );
  }
}
