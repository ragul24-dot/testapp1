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
import '../domain/item_model.dart';
import 'widgets/recent_activity_card.dart';

enum FeedTypeFilter { all, lost, found }

enum FeedSortOrder { recent, nearest }

/// Mobile-first Home Dashboard featuring quick actions, search, filters,
/// recent neighbourhood activity, and nearby lost & found posts.
class ExploreScreen extends StatefulWidget {
  const ExploreScreen({
    super.key,
    required this.items,
    required this.onReportLostTap,
    required this.onReportFoundTap,
    required this.onViewUpdatesTap,
    this.neighbourhood = 'Maple Grove',
  });

  final List<ItemReport> items;
  final VoidCallback onReportLostTap;
  final VoidCallback onReportFoundTap;
  final VoidCallback onViewUpdatesTap;
  final String neighbourhood;

  @override
  State<ExploreScreen> createState() => _ExploreScreenState();
}

class _ExploreScreenState extends State<ExploreScreen> {
  final TextEditingController _searchController = TextEditingController();
  String _searchQuery = '';
  FeedTypeFilter _typeFilter = FeedTypeFilter.all;
  ItemCategory _selectedCategory = ItemCategory.all;
  FeedSortOrder _sortOrder = FeedSortOrder.recent;

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  List<ItemReport> get _filteredItems {
    final query = _searchQuery.trim().toLowerCase();
    final matched = widget.items.where((item) {
      final matchesType = switch (_typeFilter) {
        FeedTypeFilter.all => true,
        FeedTypeFilter.lost => item.type == ReportType.lost,
        FeedTypeFilter.found => item.type == ReportType.found,
      };
      final matchesCategory = _selectedCategory == ItemCategory.all ||
          item.category == _selectedCategory;
      final matchesQuery = query.isEmpty ||
          item.title.toLowerCase().contains(query) ||
          item.description.toLowerCase().contains(query) ||
          item.landmark.toLowerCase().contains(query) ||
          item.neighbourhood.toLowerCase().contains(query) ||
          item.category.label.toLowerCase().contains(query);
      return matchesType && matchesCategory && matchesQuery;
    }).toList();

    if (_sortOrder == FeedSortOrder.nearest) {
      matched.sort(
        (a, b) => a.distanceMetersFromUser.compareTo(b.distanceMetersFromUser),
      );
    }

    return matched;
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = AppColors.of(context);
    final filtered = _filteredItems;
    final openLostCount = widget.items
        .where((i) => i.type == ReportType.lost && i.status == ReportStatus.open)
        .length;
    final openFoundCount = widget.items
        .where((i) => i.type == ReportType.found && i.status == ReportStatus.open)
        .length;
    final reunitedCount = widget.items
        .where((i) => i.status == ReportStatus.reunited)
        .length;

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
                  TextField(
                    controller: _searchController,
                    textInputAction: TextInputAction.search,
                    onChanged: (value) {
                      setState(() => _searchQuery = value);
                    },
                    decoration: InputDecoration(
                      hintText: 'Search items, landmarks, or streets...',
                      prefixIcon: const Icon(Icons.search),
                      suffixIcon: _searchQuery.isNotEmpty
                          ? IconButton(
                              onPressed: () {
                                _searchController.clear();
                                setState(() => _searchQuery = '');
                              },
                              tooltip: 'Clear search',
                              icon: const Icon(Icons.close),
                            )
                          : null,
                    ),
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
                    selected: <FeedTypeFilter>{_typeFilter},
                    onSelectionChanged: (selected) {
                      setState(() => _typeFilter = selected.first);
                    },
                  ),
                  const SizedBox(height: AppSpacing.sm),
                  SizedBox(
                    height: 44,
                    child: ListView.separated(
                      scrollDirection: Axis.horizontal,
                      itemCount: ItemCategory.values.length,
                      separatorBuilder: (_, _) =>
                          const SizedBox(width: AppSpacing.xs),
                      itemBuilder: (context, index) {
                        final category = ItemCategory.values[index];
                        return CategoryFilterChip(
                          category: category,
                          selected: _selectedCategory == category,
                          onSelected: () {
                            setState(() => _selectedCategory = category);
                          },
                        );
                      },
                    ),
                  ),
                  if (_searchQuery.isEmpty &&
                      _typeFilter == FeedTypeFilter.all &&
                      _selectedCategory == ItemCategory.all) ...[
                    const SizedBox(height: AppSpacing.md),
                    SectionHeader(
                      title: 'Recent activity',
                      subtitle: 'Latest sightings and reunions near you',
                      actionLabel: 'See all',
                      onAction: widget.onViewUpdatesTap,
                    ),
                    const SizedBox(height: AppSpacing.xs),
                    RecentActivityCard(
                      items: widget.items,
                      onItemTap: (item) => _openDetails(context, item),
                    ),
                  ],
                  const SizedBox(height: AppSpacing.md),
                  SectionHeader(
                    title: 'Nearby posts',
                    subtitle:
                        '${filtered.length} ${filtered.length == 1 ? 'report' : 'reports'} in your area',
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
                  onAction: () {
                    _searchController.clear();
                    setState(() {
                      _searchQuery = '';
                      _typeFilter = FeedTypeFilter.all;
                      _selectedCategory = ItemCategory.all;
                    });
                  },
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
                            NeighbourhoodItemCard(
                              item: filtered[i],
                              onTap: () => _openDetails(context, filtered[i]),
                            ),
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
                                  child: NeighbourhoodItemCard(
                                    item: item,
                                    onTap: () => _openDetails(context, item),
                                  ),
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

  void _openDetails(BuildContext context, ItemReport item) {
    Navigator.of(context).pushNamed(
      AppRoutes.itemDetail,
      arguments: ItemDetailArgs(item: item),
    );
  }
}
