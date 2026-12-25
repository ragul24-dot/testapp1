import 'package:material_ui/material_ui.dart';

import '../../../core/responsive/breakpoints.dart';
import '../../../core/responsive/responsive_layout.dart';
import '../../../core/routing/app_routes.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/widgets/empty_state_view.dart';
import '../../../core/widgets/section_header.dart';
import '../../items/domain/item_model.dart';
import 'report_item_screen.dart';

enum MyReportsFilter {
  all('All'),
  active('Active'),
  matched('Matched'),
  returned('Returned'),
  closed('Closed'),
  archived('Archived');

  const MyReportsFilter(this.label);

  final String label;
}

/// Report Management screen allowing users to edit, delete, archive,
/// and update statuses (Active, Matched, Returned, Closed) on their own reports.
class MyReportsScreen extends StatefulWidget {
  const MyReportsScreen({
    super.key,
    required this.items,
    required this.currentUserName,
    required this.onItemUpdated,
    required this.onItemDeleted,
  });

  final List<ItemReport> items;
  final String currentUserName;
  final ValueChanged<ItemReport> onItemUpdated;
  final ValueChanged<String> onItemDeleted;

  @override
  State<MyReportsScreen> createState() => _MyReportsScreenState();
}

class _MyReportsScreenState extends State<MyReportsScreen> {
  MyReportsFilter _filter = MyReportsFilter.all;

  List<ItemReport> get _ownItems => widget.items
      .where(
        (item) =>
            item.isOwnReport || item.reporterName == widget.currentUserName,
      )
      .toList();

  List<ItemReport> get _filteredOwnItems {
    final own = _ownItems;
    return switch (_filter) {
      MyReportsFilter.all => own.where((i) => !i.isArchived).toList(),
      MyReportsFilter.active => own
          .where(
            (i) => !i.isArchived && i.effectiveLifecycle == ReportLifecycle.active,
          )
          .toList(),
      MyReportsFilter.matched => own
          .where(
            (i) =>
                !i.isArchived && i.effectiveLifecycle == ReportLifecycle.matched,
          )
          .toList(),
      MyReportsFilter.returned => own
          .where(
            (i) =>
                !i.isArchived &&
                i.effectiveLifecycle == ReportLifecycle.returned,
          )
          .toList(),
      MyReportsFilter.closed => own
          .where(
            (i) => !i.isArchived && i.effectiveLifecycle == ReportLifecycle.closed,
          )
          .toList(),
      MyReportsFilter.archived => own.where((i) => i.isArchived).toList(),
    };
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = AppColors.of(context);
    final own = _ownItems;
    final visible = _filteredOwnItems;

    return Scaffold(
      appBar: AppBar(title: const Text('Manage My Reports')),
      body: SafeArea(
        child: ResponsiveContainer(
          maxWidth: AppBreakpoints.formMaxWidth + 120,
          applyVerticalPadding: true,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              SectionHeader(
                title: 'Your reports',
                subtitle:
                    '${own.length} total · Edit, update status, archive, or delete',
              ),
              const SizedBox(height: AppSpacing.sm),
              Wrap(
                spacing: AppSpacing.xs,
                runSpacing: AppSpacing.xs,
                children: [
                  for (final f in MyReportsFilter.values)
                    ChoiceChip(
                      label: Text(f.label),
                      selected: _filter == f,
                      onSelected: (_) => setState(() => _filter = f),
                    ),
                ],
              ),
              const SizedBox(height: AppSpacing.md),
              if (visible.isEmpty)
                Expanded(
                  child: EmptyStateView(
                    icon: Icons.assignment_outlined,
                    title: 'No ${_filter.label.toLowerCase()} reports',
                    subtitle:
                        'Reports you post appear here so you can update statuses, edit details, archive, or remove them.',
                    actionLabel: _filter != MyReportsFilter.all
                        ? 'Show active reports'
                        : 'Close',
                    onAction: () {
                      if (_filter != MyReportsFilter.all) {
                        setState(() => _filter = MyReportsFilter.all);
                      } else {
                        Navigator.of(context).pop();
                      }
                    },
                  ),
                )
              else
                Expanded(
                  child: ListView.separated(
                    itemCount: visible.length,
                    separatorBuilder: (_, _) =>
                        const SizedBox(height: AppSpacing.sm),
                    itemBuilder: (context, index) {
                      final item = visible[index];
                      return _ManagedReportCard(
                        item: item,
                        theme: theme,
                        colors: colors,
                        onOpenDetails: () {
                          Navigator.of(context).pushNamed(
                            AppRoutes.itemDetail,
                            arguments: ItemDetailArgs(item: item),
                          );
                        },
                        onEdit: () => _editReport(context, item),
                        onChangeLifecycle: (next) {
                          widget.onItemUpdated(
                            item.copyWith(
                              lifecycle: next,
                              status: next.publicStatus,
                              timeAgo: 'Status: ${next.label}',
                            ),
                          );
                        },
                        onToggleArchive: () {
                          final nextArchived = !item.isArchived;
                          widget.onItemUpdated(
                            item.copyWith(isArchived: nextArchived),
                          );
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(
                              content: Text(
                                nextArchived
                                    ? 'Archived "${item.title}".'
                                    : 'Restored "${item.title}" from archive.',
                              ),
                            ),
                          );
                        },
                        onDelete: () => _confirmDelete(context, item),
                      );
                    },
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }

  Future<void> _editReport(BuildContext context, ItemReport item) async {
    await Navigator.of(context).push<void>(
      MaterialPageRoute<void>(
        builder: (editContext) => Scaffold(
          appBar: AppBar(title: const Text('Edit Report')),
          body: SafeArea(
            child: ReportItemScreen(
              editingItem: item,
              neighbourhood: item.neighbourhood,
              reporterName: item.reporterName,
              onReportSubmitted: (updated) {
                widget.onItemUpdated(updated);
                Navigator.of(editContext).pop();
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(content: Text('Updated "${updated.title}".')),
                );
              },
            ),
          ),
        ),
      ),
    );
  }

  Future<void> _confirmDelete(BuildContext context, ItemReport item) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Delete report?'),
        content: Text(
          'Permanently delete "${item.title}"? This action cannot be undone.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () => Navigator.of(dialogContext).pop(true),
            child: const Text('Delete'),
          ),
        ],
      ),
    );

    if (confirmed == true) {
      widget.onItemDeleted(item.id);
    }
  }
}

class _ManagedReportCard extends StatelessWidget {
  const _ManagedReportCard({
    required this.item,
    required this.theme,
    required this.colors,
    required this.onOpenDetails,
    required this.onEdit,
    required this.onChangeLifecycle,
    required this.onToggleArchive,
    required this.onDelete,
  });

  final ItemReport item;
  final ThemeData theme;
  final AppColors colors;
  final VoidCallback onOpenDetails;
  final VoidCallback onEdit;
  final ValueChanged<ReportLifecycle> onChangeLifecycle;
  final VoidCallback onToggleArchive;
  final VoidCallback onDelete;

  @override
  Widget build(BuildContext context) {
    final lifecycle = item.effectiveLifecycle;
    final (Color bg, Color fg) = switch (lifecycle) {
      ReportLifecycle.active => (colors.lostContainer, colors.lost),
      ReportLifecycle.matched => (
          theme.colorScheme.primaryContainer,
          theme.colorScheme.onPrimaryContainer,
        ),
      ReportLifecycle.returned => (colors.foundContainer, colors.found),
      ReportLifecycle.closed => (colors.reunitedContainer, colors.reunited),
    };

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.md),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(
                  child: Wrap(
                    spacing: AppSpacing.xs,
                    runSpacing: AppSpacing.xxs,
                    crossAxisAlignment: WrapCrossAlignment.center,
                    children: [
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: AppSpacing.sm,
                          vertical: 3,
                        ),
                        decoration: BoxDecoration(
                          color: bg,
                          borderRadius: BorderRadius.circular(AppRadius.pill),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(lifecycle.icon, size: 14, color: fg),
                            const SizedBox(width: 4),
                            Text(
                              lifecycle.label,
                              style: theme.textTheme.labelMedium?.copyWith(
                                color: fg,
                              ),
                            ),
                          ],
                        ),
                      ),
                      if (item.isArchived)
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: AppSpacing.xs,
                            vertical: 3,
                          ),
                          decoration: BoxDecoration(
                            color: theme.colorScheme.surfaceContainer,
                            borderRadius: BorderRadius.circular(AppRadius.pill),
                          ),
                          child: Text(
                            'Archived',
                            style: theme.textTheme.labelSmall,
                          ),
                        ),
                    ],
                  ),
                ),
                const SizedBox(width: AppSpacing.xs),
                PopupMenuButton<ReportLifecycle>(
                  tooltip: 'Update status',
                  onSelected: onChangeLifecycle,
                  itemBuilder: (_) => [
                    for (final status in ReportLifecycle.values)
                      PopupMenuItem(
                        value: status,
                        child: Row(
                          children: [
                            Icon(status.icon, size: 18),
                            const SizedBox(width: AppSpacing.xs),
                            Text('Set ${status.label}'),
                          ],
                        ),
                      ),
                  ],
                  child: Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: AppSpacing.xs,
                      vertical: 4,
                    ),
                    child: Text(
                      'Status',
                      style: theme.textTheme.labelLarge?.copyWith(
                        color: theme.colorScheme.primary,
                      ),
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: AppSpacing.xs),
            InkWell(
              onTap: onOpenDetails,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(item.title, style: theme.textTheme.titleMedium),
                  const SizedBox(height: 2),
                  Text(
                    '${item.category.label} · ${item.publicLocationLabel}',
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: colors.textMuted,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: AppSpacing.sm),
            Divider(height: 1, color: colors.borderSubtle),
            const SizedBox(height: AppSpacing.xs),
            Wrap(
              spacing: AppSpacing.xs,
              runSpacing: AppSpacing.xxs,
              children: [
                TextButton.icon(
                  onPressed: onEdit,
                  icon: const Icon(Icons.edit_outlined, size: 18),
                  label: const Text('Edit'),
                ),
                TextButton.icon(
                  onPressed: onToggleArchive,
                  icon: Icon(
                    item.isArchived
                        ? Icons.unarchive_outlined
                        : Icons.archive_outlined,
                    size: 18,
                  ),
                  label: Text(item.isArchived ? 'Unarchive' : 'Archive'),
                ),
                TextButton.icon(
                  onPressed: onDelete,
                  icon: Icon(Icons.delete_outline, size: 18, color: colors.lost),
                  label: Text('Delete', style: TextStyle(color: colors.lost)),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
