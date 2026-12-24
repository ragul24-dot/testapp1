import 'package:material_ui/material_ui.dart';

import '../../../core/responsive/breakpoints.dart';
import '../../../core/responsive/responsive_layout.dart';
import '../../../core/routing/app_routes.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/widgets/empty_state_view.dart';
import '../../items/domain/item_model.dart';
import '../application/item_matcher.dart';
import '../domain/match_suggestion.dart';
import 'widgets/match_suggestion_card.dart';

/// Displays ranked Lost <-> Found smart match suggestions across reports.
class MatchesScreen extends StatefulWidget {
  const MatchesScreen({super.key, required this.items});

  final List<ItemReport> items;

  @override
  State<MatchesScreen> createState() => _MatchesScreenState();
}

class _MatchesScreenState extends State<MatchesScreen> {
  MatchConfidence? _confidenceFilter;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = AppColors.of(context);
    final allMatches = ItemMatcher.findAllMatches(widget.items);
    final visible = _confidenceFilter == null
        ? allMatches
        : allMatches.where((m) => m.confidence == _confidenceFilter).toList();

    return Scaffold(
      appBar: AppBar(title: const Text('Suggested Matches')),
      body: SafeArea(
        child: ResponsiveContainer(
          maxWidth: AppBreakpoints.formMaxWidth + 120,
          applyVerticalPadding: true,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Smart comparison engine',
                style: theme.textTheme.titleMedium,
              ),
              const SizedBox(height: 2),
              Text(
                'Matches compare category, keywords, location, color, date, and description.',
                style: theme.textTheme.bodySmall?.copyWith(
                  color: colors.textMuted,
                ),
              ),
              const SizedBox(height: AppSpacing.sm),
              Wrap(
                spacing: AppSpacing.xs,
                runSpacing: AppSpacing.xs,
                children: [
                  ChoiceChip(
                    label: const Text('All'),
                    selected: _confidenceFilter == null,
                    onSelected: (_) {
                      setState(() => _confidenceFilter = null);
                    },
                  ),
                  for (final tier in MatchConfidence.values)
                    ChoiceChip(
                      label: Text(tier.label),
                      selected: _confidenceFilter == tier,
                      onSelected: (_) {
                        setState(() => _confidenceFilter = tier);
                      },
                    ),
                ],
              ),
              const SizedBox(height: AppSpacing.md),
              if (visible.isEmpty)
                const Expanded(
                  child: EmptyStateView(
                    icon: Icons.auto_awesome_outlined,
                    title: 'No matching pairs yet',
                    subtitle:
                        'When open Lost and Found reports share category, color, location, or description details, matches appear here.',
                  ),
                )
              else
                Expanded(
                  child: ListView.separated(
                    itemCount: visible.length,
                    separatorBuilder: (_, _) =>
                        const SizedBox(height: AppSpacing.sm),
                    itemBuilder: (context, index) {
                      return MatchSuggestionCard(
                        suggestion: visible[index],
                        onItemTap: (item) {
                          Navigator.of(context).pushNamed(
                            AppRoutes.itemDetail,
                            arguments: ItemDetailArgs(item: item),
                          );
                        },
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
}
