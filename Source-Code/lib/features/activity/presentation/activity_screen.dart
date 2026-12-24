import 'package:material_ui/material_ui.dart';

import '../../../core/responsive/responsive_layout.dart';
import '../../../core/routing/app_routes.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/widgets/empty_state_view.dart';
import '../../../core/widgets/section_header.dart';
import '../../items/domain/item_model.dart';
import '../../items/presentation/widgets/recent_activity_card.dart';

/// Updates and recent neighbourhood activity tab.
class ActivityScreen extends StatelessWidget {
  const ActivityScreen({
    super.key,
    required this.items,
    required this.onBrowseNearby,
  });

  final List<ItemReport> items;
  final VoidCallback onBrowseNearby;

  @override
  Widget build(BuildContext context) {
    return ResponsiveContainer(
      applyVerticalPadding: true,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SectionHeader(
            title: 'Neighbourhood Updates',
            subtitle: 'Recent sightings, reports, and reunions on your block.',
            actionLabel: 'Nearby board',
            onAction: onBrowseNearby,
          ),
          const SizedBox(height: AppSpacing.md),
          if (items.isEmpty)
            Expanded(
              child: EmptyStateView(
                icon: Icons.notifications_none_outlined,
                title: 'All quiet on your block',
                subtitle:
                    'Follow a lost or found post to receive updates when neighbours respond.',
                actionLabel: 'Browse nearby posts',
                onAction: onBrowseNearby,
              ),
            )
          else
            Expanded(
              child: SingleChildScrollView(
                child: RecentActivityCard(
                  items: items,
                  onItemTap: (item) {
                    Navigator.of(context).pushNamed(
                      AppRoutes.itemDetail,
                      arguments: ItemDetailArgs(item: item),
                    );
                  },
                ),
              ),
            ),
        ],
      ),
    );
  }
}
