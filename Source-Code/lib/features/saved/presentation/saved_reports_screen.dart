import 'package:material_ui/material_ui.dart';

import '../../../core/responsive/breakpoints.dart';
import '../../../core/responsive/responsive_layout.dart';
import '../../../core/routing/app_routes.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/widgets/empty_state_view.dart';
import '../../../core/widgets/item_card.dart';
import '../../../core/widgets/section_header.dart';
import '../../items/domain/feed_filter.dart';
import '../../items/domain/item_model.dart';
import '../application/saved_reports_controller.dart';
import '../domain/saved_report_entry.dart';

/// Page where users view, organize into folders, sort, and remove bookmarked reports.
class SavedReportsScreen extends StatefulWidget {
  const SavedReportsScreen({
    super.key,
    required this.savedReportsController,
    required this.allItems,
  });

  final SavedReportsController savedReportsController;
  final List<ItemReport> allItems;

  @override
  State<SavedReportsScreen> createState() => _SavedReportsScreenState();
}

class _SavedReportsScreenState extends State<SavedReportsScreen> {
  SavedFolder? _selectedFolder;
  StatusFilter _statusFilter = StatusFilter.all;
  FeedSortOrder _sortOrder = FeedSortOrder.recent;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = AppColors.of(context);

    return ListenableBuilder(
      listenable: widget.savedReportsController,
      builder: (context, _) {
        final controller = widget.savedReportsController;
        var resolved = controller.resolveItems(
          widget.allItems,
          folder: _selectedFolder,
        );

        if (_statusFilter.status != null) {
          resolved = resolved
              .where((pair) => pair.item.status == _statusFilter.status)
              .toList();
        }

        if (_sortOrder == FeedSortOrder.nearest) {
          resolved.sort(
            (a, b) => a.item.distanceMetersFromUser
                .compareTo(b.item.distanceMetersFromUser),
          );
        }

        return Scaffold(
          appBar: AppBar(
            title: const Text('Saved Reports'),
            actions: [
              if (controller.count > 0)
                TextButton(
                  onPressed: () => _confirmClearAll(context, controller),
                  child: const Text('Clear all'),
                ),
            ],
          ),
          body: SafeArea(
            child: ResponsiveContainer(
              maxWidth: AppBreakpoints.formMaxWidth + 120,
              applyVerticalPadding: true,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  SectionHeader(
                    title: 'Organize bookmarks',
                    subtitle:
                        '${controller.count} saved ${controller.count == 1 ? 'report' : 'reports'} across folders',
                    actionLabel: _sortOrder == FeedSortOrder.recent
                        ? 'Sort: Nearest'
                        : 'Sort: Recent',
                    onAction: () {
                      setState(() {
                        _sortOrder = _sortOrder == FeedSortOrder.recent
                            ? FeedSortOrder.nearest
                            : FeedSortOrder.recent;
                      });
                    },
                  ),
                  const SizedBox(height: AppSpacing.sm),
                  Wrap(
                    spacing: AppSpacing.xs,
                    runSpacing: AppSpacing.xs,
                    children: [
                      ChoiceChip(
                        label: Text('All (${controller.count})'),
                        selected: _selectedFolder == null,
                        onSelected: (_) {
                          setState(() => _selectedFolder = null);
                        },
                      ),
                      for (final folder in SavedFolder.values)
                        ChoiceChip(
                          avatar: Icon(folder.icon, size: 16),
                          label: Text(
                            '${folder.label} (${controller.countInFolder(folder)})',
                          ),
                          selected: _selectedFolder == folder,
                          onSelected: (_) {
                            setState(() => _selectedFolder = folder);
                          },
                        ),
                    ],
                  ),
                  const SizedBox(height: AppSpacing.sm),
                  SegmentedButton<StatusFilter>(
                    segments: const [
                      ButtonSegment(
                        value: StatusFilter.all,
                        label: Text('All'),
                      ),
                      ButtonSegment(
                        value: StatusFilter.open,
                        label: Text('Open'),
                      ),
                      ButtonSegment(
                        value: StatusFilter.reunited,
                        label: Text('Reunited'),
                      ),
                    ],
                    selected: <StatusFilter>{_statusFilter},
                    onSelectionChanged: (selected) {
                      setState(() => _statusFilter = selected.first);
                    },
                  ),
                  const SizedBox(height: AppSpacing.md),
                  if (resolved.isEmpty)
                    Expanded(
                      child: EmptyStateView(
                        icon: Icons.bookmarks_outlined,
                        title: controller.count == 0
                            ? 'No saved reports yet'
                            : 'Nothing in this folder',
                        subtitle: controller.count == 0
                            ? 'Bookmark lost or found reports on the feed to keep track of them here.'
                            : 'Try switching folders or status filters.',
                        actionLabel: _selectedFolder != null ||
                                _statusFilter != StatusFilter.all
                            ? 'Show all saved'
                            : 'Browse nearby posts',
                        onAction: () {
                          if (_selectedFolder != null ||
                              _statusFilter != StatusFilter.all) {
                            setState(() {
                              _selectedFolder = null;
                              _statusFilter = StatusFilter.all;
                            });
                          } else {
                            Navigator.of(context).pop();
                          }
                        },
                      ),
                    )
                  else
                    Expanded(
                      child: ListView.separated(
                        itemCount: resolved.length,
                        separatorBuilder: (_, _) =>
                            const SizedBox(height: AppSpacing.md),
                        itemBuilder: (context, index) {
                          final record = resolved[index];
                          final entry = record.entry;
                          final item = record.item;

                          return Column(
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            children: [
                              Padding(
                                padding: const EdgeInsets.only(
                                  bottom: AppSpacing.xxs,
                                ),
                                child: Row(
                                  children: [
                                    Icon(
                                      entry.folder.icon,
                                      size: 16,
                                      color: theme.colorScheme.primary,
                                    ),
                                    const SizedBox(width: AppSpacing.xxs),
                                    Expanded(
                                      child: Text(
                                        '${entry.folder.label} · ${entry.savedAtLabel}',
                                        maxLines: 1,
                                        overflow: TextOverflow.ellipsis,
                                        style: theme.textTheme.labelMedium
                                            ?.copyWith(color: colors.textMuted),
                                      ),
                                    ),
                                    PopupMenuButton<SavedFolder>(
                                      tooltip: 'Move to folder',
                                      onSelected: (folder) {
                                        controller.moveToFolder(
                                          item.id,
                                          folder,
                                        );
                                      },
                                      itemBuilder: (_) => [
                                        for (final f in SavedFolder.values)
                                          PopupMenuItem(
                                            value: f,
                                            child: Row(
                                              children: [
                                                Icon(f.icon, size: 18),
                                                const SizedBox(
                                                  width: AppSpacing.xs,
                                                ),
                                                Text(f.label),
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
                                          'Move',
                                          style: theme.textTheme.labelMedium
                                              ?.copyWith(
                                            color: theme.colorScheme.primary,
                                          ),
                                        ),
                                      ),
                                    ),
                                    TextButton.icon(
                                      onPressed: () {
                                        controller.removeSaved(item.id);
                                        ScaffoldMessenger.of(context)
                                            .showSnackBar(
                                          SnackBar(
                                            content: Text(
                                              'Removed "${item.title}" from saved.',
                                            ),
                                            action: SnackBarAction(
                                              label: 'Undo',
                                              onPressed: () {
                                                controller.restoreEntry(entry);
                                              },
                                            ),
                                          ),
                                        );
                                      },
                                      icon: const Icon(
                                        Icons.bookmark_remove_outlined,
                                        size: 18,
                                      ),
                                      label: const Text('Remove'),
                                    ),
                                  ],
                                ),
                              ),
                              NeighbourhoodItemCard(
                                item: item,
                                isSaved: true,
                                onToggleSaved: () {
                                  controller.removeSaved(item.id);
                                },
                                onTap: () {
                                  Navigator.of(context).pushNamed(
                                    AppRoutes.itemDetail,
                                    arguments: ItemDetailArgs(item: item),
                                  );
                                },
                              ),
                            ],
                          );
                        },
                      ),
                    ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  Future<void> _confirmClearAll(
    BuildContext context,
    SavedReportsController controller,
  ) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Clear all saved reports?'),
        content: const Text(
          'This removes all bookmarks from your saved list. The original posts stay on the board.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () => Navigator.of(dialogContext).pop(true),
            child: const Text('Clear all'),
          ),
        ],
      ),
    );

    if (confirmed == true) {
      controller.clearAll();
    }
  }
}
