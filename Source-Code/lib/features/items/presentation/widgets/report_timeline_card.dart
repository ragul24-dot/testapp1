import 'package:material_ui/material_ui.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../domain/item_model.dart';

/// Displays chronological milestones and current resolution state for a report.
class ReportTimelineCard extends StatelessWidget {
  const ReportTimelineCard({super.key, required this.events});

  final List<ReportTimelineEvent> events;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = AppColors.of(context);

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.md),
        child: Column(
          children: [
            for (var i = 0; i < events.length; i++)
              _TimelineStepRow(
                event: events[i],
                isLast: i == events.length - 1,
                theme: theme,
                colors: colors,
              ),
          ],
        ),
      ),
    );
  }
}

class _TimelineStepRow extends StatelessWidget {
  const _TimelineStepRow({
    required this.event,
    required this.isLast,
    required this.theme,
    required this.colors,
  });

  final ReportTimelineEvent event;
  final bool isLast;
  final ThemeData theme;
  final AppColors colors;

  @override
  Widget build(BuildContext context) {
    final nodeColor =
        event.isCompleted ? theme.colorScheme.primary : colors.borderSubtle;

    return IntrinsicHeight(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          SizedBox(
            width: 32,
            child: Column(
              children: [
                Container(
                  width: 28,
                  height: 28,
                  decoration: BoxDecoration(
                    color: event.isCompleted
                        ? theme.colorScheme.primaryContainer
                        : theme.colorScheme.surfaceContainer,
                    shape: BoxShape.circle,
                    border: Border.all(color: nodeColor, width: 1.5),
                  ),
                  child: Icon(
                    event.icon,
                    size: 15,
                    color: event.isCompleted
                        ? theme.colorScheme.primary
                        : colors.textMuted,
                  ),
                ),
                if (!isLast)
                  Expanded(
                    child: Container(
                      width: 2,
                      margin: const EdgeInsets.symmetric(vertical: 3),
                      color: colors.borderSubtle,
                    ),
                  ),
              ],
            ),
          ),
          const SizedBox(width: AppSpacing.sm),
          Expanded(
            child: Padding(
              padding: EdgeInsets.only(bottom: isLast ? 0 : AppSpacing.md),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          event.title,
                          style: theme.textTheme.titleSmall,
                        ),
                      ),
                      const SizedBox(width: AppSpacing.xs),
                      Text(
                        event.timestampLabel,
                        style: theme.textTheme.labelSmall?.copyWith(
                          color: event.isCompleted
                              ? theme.colorScheme.primary
                              : colors.textMuted,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 2),
                  Text(
                    event.subtitle,
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: colors.textMuted,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
