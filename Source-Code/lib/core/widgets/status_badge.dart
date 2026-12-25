import 'package:material_ui/material_ui.dart';

import '../../features/items/domain/item_model.dart';
import '../theme/app_colors.dart';
import '../theme/app_spacing.dart';

/// Semantic pill badge communicating Lost, Found, or Reunited item state.
class ItemStatusBadge extends StatelessWidget {
  const ItemStatusBadge({
    super.key,
    required this.type,
    this.status = ReportStatus.open,
  });

  final ReportType type;
  final ReportStatus status;

  @override
  Widget build(BuildContext context) {
    final colors = AppColors.of(context);

    final (String label, IconData icon, Color bg, Color fg) =
        status == ReportStatus.reunited
            ? (
                'Reunited',
                Icons.verified_outlined,
                colors.reunitedContainer,
                colors.reunited,
              )
            : switch (type) {
                ReportType.lost => (
                    'Lost',
                    Icons.search_outlined,
                    colors.lostContainer,
                    colors.lost,
                  ),
                ReportType.found => (
                    'Found',
                    Icons.volunteer_activism_outlined,
                    colors.foundContainer,
                    colors.found,
                  ),
              };

    return Semantics(
      container: true,
      label: 'Status: $label',
      child: ExcludeSemantics(
        child: Container(
          padding: const EdgeInsets.symmetric(
            horizontal: AppSpacing.sm,
            vertical: AppSpacing.xxs + 1,
          ),
          decoration: BoxDecoration(
            color: bg,
            borderRadius: BorderRadius.circular(AppRadius.pill),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(icon, size: 14, color: fg),
              const SizedBox(width: AppSpacing.xxs),
              Text(
                label,
                style:
                    Theme.of(context).textTheme.labelMedium?.copyWith(color: fg),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
