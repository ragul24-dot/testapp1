import 'package:material_ui/material_ui.dart';

import '../../../core/responsive/breakpoints.dart';
import '../../../core/responsive/responsive_layout.dart';
import '../../../core/routing/app_routes.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/widgets/category_chip.dart';
import '../../../core/widgets/empty_state_view.dart';
import '../../../core/widgets/item_card.dart';
import '../../../core/widgets/section_header.dart';
import '../../matching/application/item_matcher.dart';
import '../../saved/application/saved_reports_controller.dart';
import '../domain/feed_filter.dart';
import '../domain/item_model.dart';
import 'widgets/advanced_filter_sheet.dart';
import 'widgets/recent_activity_card.dart';

/// Mobile-first Home Dashboard and Lost/Found Feed with keyword search,
/// multi-criteria filtering, recent activity, and quick report actions.
class ExploreScreen extends StatefulWidget {
  const ExploreScreen({
    super.key,
    required this.items,
    required this.onReportLostTap,
    required this.onReportFoundTap,
    required this.onViewUpdatesTap,
    this.savedReportsController,
    this.onSaveSearchTap,
    this.neighbourhood = 'Maple Grove',
  });

  final List<ItemReport> items;
  final VoidCallback onReportLostTap;
  final VoidCallback onReportFoundTap;
  final VoidCallback onViewUpdatesTap;
  final SavedReportsController? savedReportsController;
  final ValueChanged<FeedFilter>? onSaveSearchTap;
  final String neighbourhood;

  @override
  State<ExploreScreen> createState() => _ExploreScreenState();
}

class _ExploreScreenState extends State<ExploreScreen> {
  final TextEditingController _searchController = TextEditingController();
  FeedFilter _filter = const FeedFilter();

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = AppColors.of(context);
    final publicItems =
        widget.items.where((item) => !item.isArchived).toList();
    final filtered = _filter.apply(publicItems);
    final openLostCount = publicItems
        .where((i) => i.type == ReportType.lost && i.status == ReportStatus.open)
        .length;
    final openFoundCount = publicItems
        .where((i) => i.type == ReportType.found && i.status == ReportStatus.open)
        .length;
    final reunitedCount = publicItems
        .where((i) => i.status == ReportStatus.reunited)
        .length;
    final advancedCount = _filter.advancedFilterCount;
    final matchCount = ItemMatcher.findAllMatches(publicItems).length;

    return ResponsiveContainer(
      child: CustomScrollView(
        slivers: [
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.only(
                top: AppSpacing.md,
                bottom: AppSpacing.sm,
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(
                    padding: const EdgeInsets.all(AppSpacing.md),
                    decoration: BoxDecoration(
                      color: colors.trustTint,
                      borderRadius: BorderRadius.circular(AppRadius.lg),
                      border: Border.all(color: colors.borderSubtle),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Icon(
                              Icons.verified_user_outlined,
                              size: AppSizes.iconSm,
                              color: theme.colorScheme.primary,
                            ),
                            const SizedBox(width: AppSpacing.xs),
                            Expanded(
                              child: Text(
                                '${widget.neighbourhood} · 1 km trusted circle',
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: theme.textTheme.labelLarge?.copyWith(
                                  color: theme.colorScheme.primary,
                                ),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: AppSpacing.xs),
                        Text(
                          'Neighbourhood Board',
                          style: theme.textTheme.headlineSmall,
                        ),
                        const SizedBox(height: AppSpacing.xxs),
                        Text(
                          '$openLostCount lost · $openFoundCount found · $reunitedCount reunited nearby',
                          style: theme.textTheme.bodyMedium?.copyWith(
                            color: colors.textMuted,
                          ),
                        ),
                        const SizedBox(height: AppSpacing.md),
                        Row(
                          children: [
                            Expanded(
                              child: OutlinedButton.icon(
                                onPressed: widget.onReportLostTap,
                                style: OutlinedButton.styleFrom(
                                  backgroundColor: colors.lostContainer,
                                  foregroundColor: colors.lost,
                                  side: BorderSide(
                                    color: colors.lost.withValues(alpha: 0.25),
                                  ),
                                ),
                                icon: const Icon(
                                  Icons.search_outlined,
                                  size: AppSizes.iconSm,
                                ),
                                label: const Text(
                                  'Report Lost',
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                ),
                              ),
                            ),
                            const SizedBox(width: AppSpacing.sm),
                            Expanded(
                              child: FilledButton.icon(
                                onPressed: widget.onReportFoundTap,
                                icon: const Icon(
                                  Icons.volunteer_activism_outlined,
                                  size: AppSizes.iconSm,
                                ),
                                label: const Text(
                                  'Report Found',
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: AppSpacing.md),
                  Row(
                    children: [
                      Expanded(
                        child: TextField(
                          controller: _searchController,
                          textInputAction: TextInputAction.search,
                          onChanged: (value) {
                            setState(() {
                              _filter = _filter.copyWith(keyword: value);
                            });
                          },
                          decoration: InputDecoration(
                            hintText: 'Search items, landmarks, or streets...',
                            prefixIcon: const Icon(Icons.search),
                            suffixIcon: _filter.keyword.isNotEmpty
                                ? IconButton(
                                    onPressed: () {
                                      _searchController.clear();
                                      setState(() {
                                        _filter = _filter.copyWith(keyword: '');
                                      });
                                    },
                                    tooltip: 'Clear search',
                                    icon: const Icon(Icons.close),
                                  )
                                : null,
                          ),
                        ),
                      ),
                      const SizedBox(width: AppSpacing.xs),
                      OutlinedButton.icon(
                        onPressed: _openAdvancedFilters,
                        style: OutlinedButton.styleFrom(
                          backgroundColor: advancedCount > 0
                              ? theme.colorScheme.primaryContainer
                              : null,
                          foregroundColor: advancedCount > 0
                              ? theme.colorScheme.onPrimaryContainer
                              : null,
                        ),
                        icon: const Icon(Icons.tune, size: 18),
                        label: Text(
                          advancedCount > 0 ? 'Filters ($advancedCount)' : 'Filters',
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: AppSpacing.sm),
                  SegmentedButton<FeedTypeFilter>(
                    segments: const [
                      ButtonSegment(
                        value: FeedTypeFilter.all,
                        label: Text('All'),
                      ),
                      ButtonSegment(
                        value: FeedTypeFilter.lost,
                        label: Text('Lost'),
                        icon: Icon(Icons.search_outlined),
                      ),
                      ButtonSegment(
                        value: FeedTypeFilter.found,
                        label: Text('Found'),
                        icon: Icon(Icons.volunteer_activism_outlined),
                      ),
                    ],
                    selected: <FeedTypeFilter>{_filter.type},
                    onSelectionChanged: (selected) {
                      setState(() {
                        _filter = _filter.copyWith(type: selected.first);
                      });
                    },
                  ),
                  const SizedBox(height: AppSpacing.sm),
                  SizedBox(
                    height: 50,
                    child: ListView.separated(
                      scrollDirection: Axis.horizontal,
                      itemCount: ItemCategory.values.length,
                      separatorBuilder: (_, _) =>
                          const SizedBox(width: AppSpacing.xs),
                      itemBuilder: (context, index) {
                        final category = ItemCategory.values[index];
                        return CategoryFilterChip(
                          category: category,
                          selected: _filter.category == category,
                          onSelected: () {
                            setState(() {
                              _filter = _filter.copyWith(category: category);
                            });
                          },
                        );
                      },
                    ),
                  ),
                  if (advancedCount > 0 ||
                      (_filter.hasAnyFilter &&
                          widget.onSaveSearchTap != null)) ...[
                    const SizedBox(height: AppSpacing.sm),
                    Wrap(
                      spacing: AppSpacing.xs,
                      runSpacing: AppSpacing.xs,
                      crossAxisAlignment: WrapCrossAlignment.center,
                      children: [
                        if (advancedCount > 0)
                          _ActiveFilterStrip(
                            filter: _filter,
                            onChanged: (next) => setState(() => _filter = next),
                          ),
                        if (_filter.hasAnyFilter &&
                            widget.onSaveSearchTap != null)
                          ActionChip(
                            avatar: const Icon(
                              Icons.bookmark_add_outlined,
                              size: 16,
                            ),
                            label: const Text('Save search'),
                            onPressed: () => widget.onSaveSearchTap!(_filter),
                          ),
                      ],
                    ),
                  ],
                  if (!_filter.hasAnyFilter) ...[
                    if (matchCount > 0) ...[
                      const SizedBox(height: AppSpacing.md),
                      Card(
                        clipBehavior: Clip.antiAlias,
                        child: ListTile(
                          leading: CircleAvatar(
                            backgroundColor: colors.foundContainer,
                            child: Icon(
                              Icons.auto_awesome_outlined,
                              color: colors.found,
                            ),
                          ),
                          title: Text(
                            '$matchCount possible ${matchCount == 1 ? 'match' : 'matches'} found',
                          ),
                          subtitle: const Text(
                            'Compare lost & found reports by category, color, location, and date.',
                          ),
                          trailing: const Icon(Icons.chevron_right),
                          onTap: () {
                            Navigator.of(context).pushNamed(AppRoutes.matches);
                          },
                        ),
                      ),
                    ],
                    const SizedBox(height: AppSpacing.md),
                    SectionHeader(
                      title: 'Recent activity',
                      subtitle: 'Latest sightings and reunions near you',
                      actionLabel: 'See all',
                      onAction: widget.onViewUpdatesTap,
                    ),
                    const SizedBox(height: AppSpacing.xs),
                    RecentActivityCard(
                      items: publicItems,
                      onItemTap: (item) => _openDetails(context, item),
                    ),
                  ],
                  const SizedBox(height: AppSpacing.md),
                  SectionHeader(
                    title: 'Nearby posts',
                    subtitle:
                        '${filtered.length} ${filtered.length == 1 ? 'report' : 'reports'} in your area',
                    actionLabel: _filter.sortOrder == FeedSortOrder.recent
                        ? 'Sort: Nearest'
                        : 'Sort: Recent',
                    onAction: () {
                      setState(() {
                        _filter = _filter.copyWith(
                          sortOrder: _filter.sortOrder == FeedSortOrder.recent
                              ? FeedSortOrder.nearest
                              : FeedSortOrder.recent,
                        );
                      });
                    },
                  ),
                ],
              ),
            ),
          ),
          if (filtered.isEmpty)
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.only(
                  top: AppSpacing.sm,
                  bottom: AppSpacing.xxl,
                ),
                child: EmptyStateView(
                  icon: Icons.manage_search_outlined,
                  title: 'No matching reports',
                  subtitle:
                      'Try clearing your search or filters, or post a new lost or found report for your neighbours.',
                  actionLabel: 'Reset search & filters',
                  onAction: _resetFilters,
                ),
              ),
            )
          else
            SliverPadding(
              padding: const EdgeInsets.only(bottom: AppSpacing.xxl + 24),
              sliver: SliverToBoxAdapter(
                child: ResponsiveBuilder(
                  builder: (context, _, constraints) {
                    final columns =
                        AppBreakpoints.gridColumns(constraints.maxWidth);
                    if (columns == 1) {
                      return Column(
                        children: [
                          for (var i = 0; i < filtered.length; i++) ...[
                            _buildItemCard(filtered[i]),
                            if (i < filtered.length - 1)
                              const SizedBox(height: AppSpacing.sm),
                          ],
                        ],
                      );
                    }

                    return LayoutBuilder(
                      builder: (context, box) {
                        final spacing = AppSpacing.sm;
                        final cardWidth =
                            (box.maxWidth - (spacing * (columns - 1))) /
                                columns;
                        return Wrap(
                          spacing: spacing,
                          runSpacing: spacing,
                          children: filtered
                              .map(
                                (item) => SizedBox(
                                  width: cardWidth,
                                  child: _buildItemCard(item),
                                ),
                              )
                              .toList(),
                        );
                      },
                    );
                  },
                ),
              ),
            ),
        ],
      ),
    );
  }

  Future<void> _openAdvancedFilters() async {
    final updated = await showAdvancedFilterSheet(
      context,
      currentFilter: _filter,
    );
    if (updated != null && mounted) {
      setState(() => _filter = updated);
    }
  }

  void _resetFilters() {
    _searchController.clear();
    setState(() {
      _filter = _filter.clearAll();
    });
  }

  Widget _buildItemCard(ItemReport item) {
    final savedCtrl = widget.savedReportsController;
    if (savedCtrl == null) {
      return NeighbourhoodItemCard(
        item: item,
        onTap: () => _openDetails(context, item),
      );
    }

    return ListenableBuilder(
      listenable: savedCtrl,
      builder: (context, _) {
        final saved = savedCtrl.isSaved(item.id);
        return NeighbourhoodItemCard(
          item: item,
          isSaved: saved,
          onToggleSaved: () {
            final nowSaved = savedCtrl.toggleSaved(item.id);
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text(
                  nowSaved
                      ? 'Saved "${item.title}" to bookmarks.'
                      : 'Removed "${item.title}" from saved.',
                ),
              ),
            );
          },
          onTap: () => _openDetails(context, item),
        );
      },
    );
  }

  void _openDetails(BuildContext context, ItemReport item) {
    Navigator.of(context).pushNamed(
      AppRoutes.itemDetail,
      arguments: ItemDetailArgs(item: item),
    );
  }
}

class _ActiveFilterStrip extends StatelessWidget {
  const _ActiveFilterStrip({
    required this.filter,
    required this.onChanged,
  });

  final FeedFilter filter;
  final ValueChanged<FeedFilter> onChanged;

  @override
  Widget build(BuildContext context) {
    return Wrap(
      spacing: AppSpacing.xs,
      runSpacing: AppSpacing.xs,
      children: [
        if (filter.status != StatusFilter.all)
          InputChip(
            label: Text('Status: ${filter.status.label}'),
            onDeleted: () => onChanged(filter.copyWith(status: StatusFilter.all)),
          ),
        if (filter.locationQuery.trim().isNotEmpty)
          InputChip(
            label: Text('Location: ${filter.locationQuery.trim()}'),
            onDeleted: () => onChanged(filter.copyWith(locationQuery: '')),
          ),
        if (filter.dateRange != DateRangeFilter.anyTime)
          InputChip(
            label: Text('Date: ${filter.dateRange.label}'),
            onDeleted: () =>
                onChanged(filter.copyWith(dateRange: DateRangeFilter.anyTime)),
          ),
        if (filter.maxDistance != DistanceRadiusFilter.anyDistance)
          InputChip(
            label: Text(filter.maxDistance.label),
            onDeleted: () => onChanged(
              filter.copyWith(maxDistance: DistanceRadiusFilter.anyDistance),
            ),
          ),
      ],
    );
  }
}
