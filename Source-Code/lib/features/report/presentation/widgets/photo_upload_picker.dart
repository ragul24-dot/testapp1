import 'package:material_ui/material_ui.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../items/domain/item_model.dart';

/// Mobile-first photo upload/attachment picker for Findora item reports.
class PhotoUploadPicker extends StatelessWidget {
  const PhotoUploadPicker({
    super.key,
    required this.category,
    required this.selectedPhotoLabel,
    required this.onPhotoSelected,
    required this.onPhotoRemoved,
  });

  final ItemCategory category;
  final String? selectedPhotoLabel;
  final ValueChanged<String> onPhotoSelected;
  final VoidCallback onPhotoRemoved;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = AppColors.of(context);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text('Photo upload', style: theme.textTheme.labelLarge),
        const SizedBox(height: AppSpacing.xs),
        if (selectedPhotoLabel != null)
          Card(
            child: Padding(
              padding: const EdgeInsets.all(AppSpacing.sm),
              child: Row(
                children: [
                  Container(
                    width: 60,
                    height: 60,
                    decoration: BoxDecoration(
                      color: colors.trustTint,
                      borderRadius: BorderRadius.circular(AppRadius.md),
                    ),
                    child: Icon(
                      category.icon,
                      color: theme.colorScheme.primary,
                      size: AppSizes.iconLg,
                    ),
                  ),
                  const SizedBox(width: AppSpacing.sm),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Icon(
                              Icons.check_circle_outline,
                              size: 16,
                              color: colors.found,
                            ),
                            const SizedBox(width: AppSpacing.xxs),
                            Text(
                              'Photo attached',
                              style: theme.textTheme.labelMedium?.copyWith(
                                color: colors.found,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 2),
                        Text(
                          selectedPhotoLabel!,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: theme.textTheme.bodySmall?.copyWith(
                            color: colors.textMuted,
                          ),
                        ),
                      ],
                    ),
                  ),
                  IconButton(
                    onPressed: onPhotoRemoved,
                    tooltip: 'Remove photo',
                    icon: const Icon(Icons.delete_outline),
                  ),
                ],
              ),
            ),
          )
        else
          InkWell(
            onTap: () => _showPhotoOptions(context),
            borderRadius: BorderRadius.circular(AppRadius.lg),
            child: Container(
              width: double.infinity,
              padding: const EdgeInsets.symmetric(
                horizontal: AppSpacing.md,
                vertical: AppSpacing.lg,
              ),
              decoration: BoxDecoration(
                color: colors.surfaceElevated,
                borderRadius: BorderRadius.circular(AppRadius.lg),
                border: Border.all(color: colors.borderSubtle),
              ),
              child: Column(
                children: [
                  Container(
                    padding: const EdgeInsets.all(AppSpacing.sm),
                    decoration: BoxDecoration(
                      color: colors.trustTint,
                      shape: BoxShape.circle,
                    ),
                    child: Icon(
                      Icons.add_a_photo_outlined,
                      color: theme.colorScheme.primary,
                      size: AppSizes.iconMd,
                    ),
                  ),
                  const SizedBox(height: AppSpacing.xs),
                  Text(
                    'Add item photo (optional)',
                    style: theme.textTheme.titleSmall,
                  ),
                  const SizedBox(height: 2),
                  Text(
                    'Upload from gallery or capture a clear photo',
                    textAlign: TextAlign.center,
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: colors.textMuted,
                    ),
                  ),
                ],
              ),
            ),
          ),
      ],
    );
  }

  Future<void> _showPhotoOptions(BuildContext context) async {
    final chosen = await showModalBottomSheet<String>(
      context: context,
      showDragHandle: true,
      builder: (sheetContext) => SafeArea(
        child: Padding(
          padding: const EdgeInsets.only(bottom: AppSpacing.md),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              ListTile(
                leading: const Icon(Icons.photo_camera_outlined),
                title: const Text('Take a photo'),
                subtitle: const Text('Attach camera snapshot of the item'),
                onTap: () => Navigator.of(sheetContext).pop(
                  '${category.label.toLowerCase()}_camera_photo.jpg',
                ),
              ),
              ListTile(
                leading: const Icon(Icons.photo_library_outlined),
                title: const Text('Choose from gallery'),
                subtitle: const Text('Pick an existing photo from your device'),
                onTap: () => Navigator.of(sheetContext).pop(
                  '${category.label.toLowerCase()}_gallery_photo.jpg',
                ),
              ),
            ],
          ),
        ),
      ),
    );

    if (chosen != null) {
      onPhotoSelected(chosen);
    }
  }
}
