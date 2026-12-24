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

enum FeedTypeFilter { all, lost, found }

/// Mobile-first neighbourhood feed of nearby lost and found reports.
class ExploreScreen extends StatefulWidget {
  const ExploreScreen({
    super.key,
    required this.items,
    required this.onCreateReportTap,
  });

  final List<ItemReport> items;
  final VoidCallback onCreateReportTap;

  @override
  State<ExploreScreen> createState() => _ExploreScreenState();
}

class _ExploreScreenState extends State<ExploreScreen> {
  FeedTypeFilter _typeFilter = FeedTypeFilter.all;
  ItemCategory _selectedCategory = ItemCategory.all;

  List<ItemReport> get _filteredItems {
    return widget.items.where((item) {
      final matchesType = switch (_typeFilter) {
        FeedTypeFilter.all => true,
        FeedTypeFilter.lost => item.type == ReportType.lost,
        FeedTypeFilter.found => item.type == ReportType.found,
      };
      final matchesCategory = _selectedCategory == ItemCategory.all ||
          item.category == _selectedCategory;
      return matchesType && matchesCategory;
    }).toList();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = AppColors.of(context);
    final filtered = _filteredItems;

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
                                'Maple Grove · 1 km trusted circle',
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
                          'Neighbours helping neighbours reunite lost belongings safely.',
                          style: theme.textTheme.bodyMedium?.copyWith(
                            color: colors.textMuted,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: AppSpacing.md),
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
                  const SizedBox(height: AppSpacing.md),
                  SectionHeader(
                    title: 'Recent reports',
                    subtitle:
                        '${filtered.length} ${filtered.length == 1 ? 'item' : 'items'} in your area',
                  ),
                ],
              ),
            ),
          ),
          if (filtered.isEmpty)
            SliverFillRemaining(
              hasScrollBody: false,
              child: EmptyStateView(
                icon: Icons.manage_search_outlined,
                title: 'No matching reports',
                subtitle:
                    'Try clearing your filters or post a new lost or found report for your neighbours.',
                actionLabel: 'Reset filters',
                onAction: () {
                  setState(() {
                    _typeFilter = FeedTypeFilter.all;
                    _selectedCategory = ItemCategory.all;
                  });
                },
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
