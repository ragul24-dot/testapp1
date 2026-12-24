import 'package:material_ui/material_ui.dart';

import '../../../../core/responsive/breakpoints.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/widgets/app_button.dart';
import '../../domain/feed_filter.dart';
import '../../domain/item_model.dart';

/// Opens a mobile-first bottom sheet for advanced search and filtering.
Future<FeedFilter?> showAdvancedFilterSheet(
  BuildContext context, {
  required FeedFilter currentFilter,
}) {
  return showModalBottomSheet<FeedFilter>(
    context: context,
    isScrollControlled: true,
    showDragHandle: true,
    builder: (_) => _AdvancedFilterSheet(currentFilter: currentFilter),
  );
}

class _AdvancedFilterSheet extends StatefulWidget {
  const _AdvancedFilterSheet({required this.currentFilter});

  final FeedFilter currentFilter;

  @override
  State<_AdvancedFilterSheet> createState() => _AdvancedFilterSheetState();
}

class _AdvancedFilterSheetState extends State<_AdvancedFilterSheet> {
  static const List<String> _quickAreas = [
    'Maple Grove',
    'Cedar Lane',
    'Oakridge',
  ];

  late FeedFilter _draft;
  late final TextEditingController _locationController;

  @override
  void initState() {
    super.initState();
    _draft = widget.currentFilter;
    _locationController = TextEditingController(
      text: widget.currentFilter.locationQuery,
    );
  }

  @override
  void dispose() {
    _locationController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return SafeArea(
      child: Padding(
        padding: EdgeInsets.only(
          left: AppSpacing.md,
          right: AppSpacing.md,
          bottom: MediaQuery.viewInsetsOf(context).bottom + AppSpacing.md,
        ),
        child: ConstrainedBox(
          constraints: const BoxConstraints(
            maxWidth: AppBreakpoints.formMaxWidth,
            maxHeight: 680,
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Row(
                children: [
                  Expanded(
                    child: Text(
                      'Filter & Sort Reports',
                      style: theme.textTheme.titleLarge,
                    ),
                  ),
                  IconButton(
                    onPressed: () => Navigator.of(context).pop(),
                    tooltip: 'Close filters',
                    icon: const Icon(Icons.close),
                  ),
                ],
              ),
              const SizedBox(height: AppSpacing.xs),
              Flexible(
                child: SingleChildScrollView(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('Report type', style: theme.textTheme.labelLarge),
                      const SizedBox(height: AppSpacing.xs),
                      Wrap(
                        spacing: AppSpacing.xs,
                        runSpacing: AppSpacing.xs,
                        children: [
                          for (final t in FeedTypeFilter.values)
                            ChoiceChip(
                              label: Text(switch (t) {
                                FeedTypeFilter.all => 'All',
                                FeedTypeFilter.lost => 'Lost',
                                FeedTypeFilter.found => 'Found',
                              }),
                              selected: _draft.type == t,
                              onSelected: (_) {
                                setState(() => _draft = _draft.copyWith(type: t));
                              },
                            ),
                        ],
                      ),
                      const SizedBox(height: AppSpacing.md),
                      Text('Report status', style: theme.textTheme.labelLarge),
                      const SizedBox(height: AppSpacing.xs),
                      Wrap(
                        spacing: AppSpacing.xs,
                        runSpacing: AppSpacing.xs,
                        children: [
                          for (final status in StatusFilter.values)
                            ChoiceChip(
                              label: Text(status.label),
                              selected: _draft.status == status,
                              onSelected: (_) {
                                setState(
                                  () => _draft = _draft.copyWith(status: status),
                                );
                              },
                            ),
                        ],
                      ),
                      const SizedBox(height: AppSpacing.md),
                      Text('Category', style: theme.textTheme.labelLarge),
                      const SizedBox(height: AppSpacing.xs),
                      Wrap(
                        spacing: AppSpacing.xs,
                        runSpacing: AppSpacing.xs,
                        children: [
                          for (final category in ItemCategory.values)
                            ChoiceChip(
                              avatar: Icon(category.icon, size: 16),
                              label: Text(category.label),
                              selected: _draft.category == category,
                              onSelected: (_) {
                                setState(
                                  () => _draft =
                                      _draft.copyWith(category: category),
                                );
                              },
                            ),
                        ],
                      ),
                      const SizedBox(height: AppSpacing.md),
                      Text('Location', style: theme.textTheme.labelLarge),
                      const SizedBox(height: AppSpacing.xs),
                      TextField(
                        controller: _locationController,
                        onChanged: (value) {
                          setState(() {
                            _draft = _draft.copyWith(locationQuery: value);
                          });
                        },
                        decoration: InputDecoration(
                          hintText: 'Area, street, or landmark...',
                          prefixIcon: const Icon(Icons.location_on_outlined),
                          suffixIcon: _locationController.text.isNotEmpty
                              ? IconButton(
                                  onPressed: () {
                                    _locationController.clear();
                                    setState(() {
                                      _draft =
                                          _draft.copyWith(locationQuery: '');
                                    });
                                  },
                                  icon: const Icon(Icons.close),
                                )
                              : null,
                        ),
                      ),
                      const SizedBox(height: AppSpacing.xs),
                      Wrap(
                        spacing: AppSpacing.xs,
                        runSpacing: AppSpacing.xs,
                        children: _quickAreas.map((area) {
                          final selected = _draft.locationQuery
                                  .trim()
                                  .toLowerCase() ==
                              area.toLowerCase();
                          return ChoiceChip(
                            label: Text(area),
                            selected: selected,
                            onSelected: (isSelected) {
                              final next = isSelected ? area : '';
                              _locationController.text = next;
                              setState(() {
                                _draft = _draft.copyWith(locationQuery: next);
                              });
                            },
                          );
                        }).toList(),
                      ),
                      const SizedBox(height: AppSpacing.md),
                      Text('Date', style: theme.textTheme.labelLarge),
                      const SizedBox(height: AppSpacing.xs),
                      Wrap(
                        spacing: AppSpacing.xs,
                        runSpacing: AppSpacing.xs,
                        children: [
                          for (final range in DateRangeFilter.values)
                            ChoiceChip(
                              label: Text(range.label),
                              selected: _draft.dateRange == range,
                              onSelected: (_) {
                                setState(
                                  () =>
                                      _draft = _draft.copyWith(dateRange: range),
                                );
                              },
                            ),
                        ],
                      ),
                      const SizedBox(height: AppSpacing.md),
                      Text('Distance', style: theme.textTheme.labelLarge),
                      const SizedBox(height: AppSpacing.xs),
                      Wrap(
                        spacing: AppSpacing.xs,
                        runSpacing: AppSpacing.xs,
                        children: [
                          for (final radius in DistanceRadiusFilter.values)
                            ChoiceChip(
                              label: Text(radius.label),
                              selected: _draft.maxDistance == radius,
                              onSelected: (_) {
                                setState(
                                  () => _draft =
                                      _draft.copyWith(maxDistance: radius),
                                );
                              },
                            ),
                        ],
                      ),
                      const SizedBox(height: AppSpacing.md),
                      Text('Sort by', style: theme.textTheme.labelLarge),
                      const SizedBox(height: AppSpacing.xs),
                      Wrap(
                        spacing: AppSpacing.xs,
                        runSpacing: AppSpacing.xs,
                        children: [
                          ChoiceChip(
                            label: const Text('Most recent'),
                            selected: _draft.sortOrder == FeedSortOrder.recent,
                            onSelected: (_) {
                              setState(() {
                                _draft = _draft.copyWith(
                                  sortOrder: FeedSortOrder.recent,
                                );
                              });
                            },
                          ),
                          ChoiceChip(
                            label: const Text('Nearest first'),
                            selected: _draft.sortOrder == FeedSortOrder.nearest,
                            onSelected: (_) {
                              setState(() {
                                _draft = _draft.copyWith(
                                  sortOrder: FeedSortOrder.nearest,
                                );
                              });
                            },
                          ),
                        ],
                      ),
                      const SizedBox(height: AppSpacing.md),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: AppSpacing.sm),
              Row(
                children: [
                  Expanded(
                    child: FindoraButton(
                      label: 'Clear all',
                      variant: FindoraButtonVariant.secondary,
                      fullWidth: true,
                      onPressed: () {
                        _locationController.clear();
                        setState(() {
                          _draft = const FeedFilter();
                        });
                      },
                    ),
                  ),
                  const SizedBox(width: AppSpacing.sm),
                  Expanded(
                    flex: 2,
                    child: FindoraButton(
                      label: 'Apply filters',
                      icon: Icons.check,
                      fullWidth: true,
                      onPressed: () => Navigator.of(context).pop(_draft),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
