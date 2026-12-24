import 'package:material_ui/material_ui.dart';

import '../../../core/responsive/breakpoints.dart';
import '../../../core/responsive/responsive_layout.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/widgets/app_button.dart';
import '../../../core/widgets/status_badge.dart';
import '../../location/presentation/widgets/interactive_location_map.dart';
import '../domain/item_model.dart';

/// Detail view for an individual lost or found neighbourhood item.
class ItemDetailScreen extends StatelessWidget {
  const ItemDetailScreen({super.key, required this.item});

  final ItemReport item;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = AppColors.of(context);

    final whenText = [
      if (item.eventDateLabel != null) item.eventDateLabel!,
      if (item.eventTimeLabel != null) item.eventTimeLabel!,
    ].join(' · ');

    final contactText = item.contactDetail != null
        ? '${item.contactPreference.label} (${item.contactDetail})'
        : item.contactPreference.label;

    return Scaffold(
      appBar: AppBar(title: const Text('Report Details')),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(vertical: AppSpacing.md),
          child: ResponsiveContainer(
            maxWidth: AppBreakpoints.formMaxWidth + 120,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                if (item.photos.isNotEmpty)
                  SizedBox(
                    height: 176,
                    child: ListView.separated(
                      scrollDirection: Axis.horizontal,
                      itemCount: item.photos.length,
                      separatorBuilder: (_, _) =>
                          const SizedBox(width: AppSpacing.sm),
                      itemBuilder: (context, index) {
                        final photo = item.photos[index];
                        return Container(
                          width: item.photos.length == 1 ? 260 : 200,
                          clipBehavior: Clip.antiAlias,
                          decoration: BoxDecoration(
                            color: colors.trustTint,
                            borderRadius: BorderRadius.circular(AppRadius.lg),
                            border: Border.all(color: colors.borderSubtle),
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            children: [
                              Expanded(
                                child: photo.bytes != null
                                    ? Image.memory(
                                        photo.bytes!,
                                        fit: BoxFit.cover,
                                      )
                                    : Icon(
                                        Icons.photo_outlined,
                                        size: 48,
                                        color: theme.colorScheme.primary,
                                      ),
                              ),
                              Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: AppSpacing.sm,
                                  vertical: AppSpacing.xs,
                                ),
                                color: theme.colorScheme.surface,
                                child: Text(
                                  photo.fileName,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: theme.textTheme.labelMedium,
                                ),
                              ),
                            ],
                          ),
                        );
                      },
                    ),
                  )
                else
                  Container(
                    height: 164,
                    width: double.infinity,
                    decoration: BoxDecoration(
                      color: item.photoLabel != null
                          ? colors.trustTint
                          : theme.colorScheme.surfaceContainer,
                      borderRadius: BorderRadius.circular(AppRadius.lg),
                      border: Border.all(color: colors.borderSubtle),
                    ),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(
                          item.photoLabel != null
                              ? Icons.photo_outlined
                              : item.category.icon,
                          size: 48,
                          color: theme.colorScheme.primary,
                        ),
                        const SizedBox(height: AppSpacing.xs),
                        Text(
                          item.photoLabel ?? item.category.label,
                          style: theme.textTheme.labelLarge?.copyWith(
                            color: colors.textMuted,
                          ),
                        ),
                      ],
                    ),
                  ),
                const SizedBox(height: AppSpacing.md),
                Row(
                  children: [
                    ItemStatusBadge(type: item.type, status: item.status),
                    const Spacer(),
                    Text(
                      item.timeAgo,
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: colors.textMuted,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: AppSpacing.sm),
                Text(item.title, style: theme.textTheme.headlineSmall),
                const SizedBox(height: AppSpacing.sm),
                Card(
                  child: Padding(
                    padding: const EdgeInsets.all(AppSpacing.md),
                    child: Column(
                      children: [
                        _MetaRow(
                          icon: Icons.location_on_outlined,
                          label: item.type == ReportType.lost
                              ? 'Last seen'
                              : 'Found at',
                          value: item.publicLocationLabel,
                        ),
                        if (whenText.isNotEmpty) ...[
                          const Divider(height: AppSpacing.lg),
                          _MetaRow(
                            icon: Icons.event_outlined,
                            label: item.type == ReportType.lost
                                ? 'Date & time'
                                : 'Found date',
                            value: whenText,
                          ),
                        ],
                        if (item.storageDetails != null) ...[
                          const Divider(height: AppSpacing.lg),
                          _MetaRow(
                            icon: Icons.inventory_2_outlined,
                            label: 'Storage',
                            value: item.storageDetails!,
                          ),
                        ],
                        const Divider(height: AppSpacing.lg),
                        _MetaRow(
                          icon: item.contactPreference.icon,
                          label: item.type == ReportType.lost
                              ? 'Contact'
                              : 'Preferred contact',
                          value: contactText,
                        ),
                        const Divider(height: AppSpacing.lg),
                        _MetaRow(
                          icon: Icons.near_me_outlined,
                          label: 'Distance',
                          value: item.distanceLabel,
                        ),
                        const Divider(height: AppSpacing.lg),
                        _MetaRow(
                          icon: Icons.person_outline,
                          label: 'Posted by',
                          value: item.reporterName,
                        ),
                      ],
                    ),
                  ),
                ),
                if (item.location != null) ...[
                  const SizedBox(height: AppSpacing.md),
                  Text('Location area', style: theme.textTheme.titleMedium),
                  const SizedBox(height: AppSpacing.xs),
                  InteractiveLocationMap(
                    location: item.location!,
                    height: 156,
                    interactive: false,
                  ),
                  const SizedBox(height: AppSpacing.xs),
                  Text(
                    item.location!.isApproximate
                        ? 'Privacy-friendly ~250 m zone shown (${item.location!.formattedCoordinates}).'
                        : 'Landmark coordinates: ${item.location!.formattedCoordinates}',
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: colors.textMuted,
                    ),
                  ),
                ],
                const SizedBox(height: AppSpacing.md),
                Text('Description', style: theme.textTheme.titleMedium),
                const SizedBox(height: AppSpacing.xs),
                Text(item.description, style: theme.textTheme.bodyLarge),
                if (item.additionalNotes != null) ...[
                  const SizedBox(height: AppSpacing.md),
                  Text('Additional notes', style: theme.textTheme.titleMedium),
                  const SizedBox(height: AppSpacing.xs),
                  Text(
                    item.additionalNotes!,
                    style: theme.textTheme.bodyMedium?.copyWith(
                      color: colors.textMuted,
                    ),
                  ),
                ],
                const SizedBox(height: AppSpacing.md),
                Container(
                  padding: const EdgeInsets.all(AppSpacing.md),
                  decoration: BoxDecoration(
                    color: colors.trustTint,
                    borderRadius: BorderRadius.circular(AppRadius.lg),
                    border: Border.all(color: colors.borderSubtle),
                  ),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Icon(
                        Icons.shield_outlined,
                        color: theme.colorScheme.primary,
                        size: AppSizes.iconMd,
                      ),
                      const SizedBox(width: AppSpacing.sm),
                      Expanded(
                        child: Text(
                          'Meet in a well-lit public spot and verify unique details before handing over an item.',
                          style: theme.textTheme.bodySmall?.copyWith(
                            color: theme.colorScheme.onSurface,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: AppSpacing.xl),
                FindoraButton(
                  label: item.type == ReportType.lost
                      ? 'I spotted this item'
                      : 'Claim or verify ownership',
                  icon: item.contactPreference.icon,
                  fullWidth: true,
                  onPressed: () {
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(
                        content: Text(
                          'Reach ${item.reporterName} via $contactText.',
                        ),
                      ),
                    );
                  },
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _MetaRow extends StatelessWidget {
  const _MetaRow({
    required this.icon,
    required this.label,
    required this.value,
  });

  final IconData icon;
  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = AppColors.of(context);

    return Row(
      children: [
        Icon(icon, size: AppSizes.iconMd, color: theme.colorScheme.primary),
        const SizedBox(width: AppSpacing.sm),
        Text(
          label,
          style: theme.textTheme.bodyMedium?.copyWith(color: colors.textMuted),
        ),
        const SizedBox(width: AppSpacing.sm),
        Expanded(
          child: Text(
            value,
            textAlign: TextAlign.end,
            style: theme.textTheme.titleSmall,
          ),
        ),
      ],
    );
  }
}
