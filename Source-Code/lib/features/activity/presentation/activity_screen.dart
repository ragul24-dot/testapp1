import 'package:material_ui/material_ui.dart';

import '../../../core/responsive/responsive_layout.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/widgets/empty_state_view.dart';
import '../../../core/widgets/section_header.dart';

/// Starter updates and neighbourhood alerts tab.
class ActivityScreen extends StatelessWidget {
  const ActivityScreen({super.key, required this.onBrowseNearby});

  final VoidCallback onBrowseNearby;

  @override
  Widget build(BuildContext context) {
    return ResponsiveContainer(
      applyVerticalPadding: true,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const SectionHeader(
            title: 'Neighbourhood Updates',
            subtitle: 'Replies, matches, and nearby alerts appear here.',
          ),
          const SizedBox(height: AppSpacing.lg),
          Expanded(
            child: EmptyStateView(
              icon: Icons.notifications_none_outlined,
              title: 'All quiet on your block',
              subtitle:
                  'Follow a lost or found post to receive updates when neighbours respond.',
              actionLabel: 'Browse nearby posts',
              onAction: onBrowseNearby,
            ),
          ),
        ],
      ),
    );
  }
}
