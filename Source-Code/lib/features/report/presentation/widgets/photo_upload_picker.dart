import 'package:material_ui/material_ui.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../items/domain/item_model.dart';
import '../../application/photo_processor.dart';
import '../../domain/report_photo.dart';

/// Multi-photo upload, compression, preview, validation, and deletion widget.
class PhotoUploadPicker extends StatefulWidget {
  const PhotoUploadPicker({
    super.key,
    required this.category,
    required this.photos,
    required this.onPhotosAdded,
    required this.onPhotoRemoved,
  });

  final ItemCategory category;
  final List<ReportPhoto> photos;
  final ValueChanged<List<ReportPhoto>> onPhotosAdded;
  final ValueChanged<String> onPhotoRemoved;

  @override
  State<PhotoUploadPicker> createState() => _PhotoUploadPickerState();
}

class _PhotoUploadPickerState extends State<PhotoUploadPicker> {
  String? _validationError;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = AppColors.of(context);
    final count = widget.photos.length;
    final canAddMore = count < PhotoProcessor.maxPhotosPerReport;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Expanded(
              child: Text(
                'Photos ($count/${PhotoProcessor.maxPhotosPerReport})',
                style: theme.textTheme.labelLarge,
              ),
            ),
            if (count > 0 && canAddMore)
              TextButton.icon(
                onPressed: () => _showUploadSheet(context),
                icon: const Icon(Icons.add_a_photo_outlined, size: 18),
                label: const Text('Add more'),
              ),
          ],
        ),
        const SizedBox(height: AppSpacing.xs),
        if (_validationError != null) ...[
          Semantics(
            liveRegion: true,
            child: Container(
              width: double.infinity,
              margin: const EdgeInsets.only(bottom: AppSpacing.sm),
              padding: const EdgeInsets.all(AppSpacing.sm),
              decoration: BoxDecoration(
                color: colors.lostContainer,
                borderRadius: BorderRadius.circular(AppRadius.md),
                border: Border.all(color: colors.lost.withValues(alpha: 0.35)),
              ),
              child: Row(
                children: [
                  Icon(Icons.error_outline, color: colors.lost, size: 18),
                  const SizedBox(width: AppSpacing.xs),
                  Expanded(
                    child: Text(
                      _validationError!,
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: colors.lost,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                  IconButton(
                    onPressed: () => setState(() => _validationError = null),
                    tooltip: 'Dismiss photo error',
                    visualDensity: VisualDensity.compact,
                    icon: Icon(Icons.close, size: 16, color: colors.lost),
                  ),
                ],
              ),
            ),
          ),
        ],
        if (widget.photos.isEmpty)
          InkWell(
            onTap: () => _showUploadSheet(context),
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
                    'Add item photos (up to ${PhotoProcessor.maxPhotosPerReport})',
                    style: theme.textTheme.titleSmall,
                  ),
                  const SizedBox(height: 2),
                  Text(
                    'JPG, PNG or WebP · Max 10 MB · Auto-compressed for fast upload',
                    textAlign: TextAlign.center,
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: colors.textMuted,
                    ),
                  ),
                ],
              ),
            ),
          )
        else
          SizedBox(
            height: 134,
            child: ListView.separated(
              scrollDirection: Axis.horizontal,
              itemCount: widget.photos.length,
              separatorBuilder: (_, _) => const SizedBox(width: AppSpacing.sm),
              itemBuilder: (context, index) {
                final photo = widget.photos[index];
                return _PhotoThumbnailCard(
                  photo: photo,
                  onPreview: () => _openPreview(context, photo),
                  onDelete: () {
                    setState(() => _validationError = null);
                    widget.onPhotoRemoved(photo.id);
                  },
                );
              },
            ),
          ),
      ],
    );
  }

  Future<void> _showUploadSheet(BuildContext context) async {
    setState(() => _validationError = null);
    final action = await showModalBottomSheet<String>(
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
                subtitle: const Text('Capture and auto-compress camera photo'),
                onTap: () => Navigator.of(sheetContext).pop('camera'),
              ),
              ListTile(
                leading: const Icon(Icons.collections_outlined),
                title: const Text('Choose multiple from gallery'),
                subtitle: const Text('Attach up to 5 photos at once'),
                onTap: () => Navigator.of(sheetContext).pop('gallery'),
              ),
              ListTile(
                leading: const Icon(Icons.upload_file_outlined),
                title: const Text('Attach custom image file'),
                subtitle: const Text('Validate file type (JPG/PNG/WebP) and size'),
                onTap: () => Navigator.of(sheetContext).pop('custom'),
              ),
            ],
          ),
        ),
      ),
    );

    if (!context.mounted || action == null) return;

    switch (action) {
      case 'camera':
        _tryAddPhotos([
          (
            fileName: '${widget.category.label.toLowerCase()}_camera_photo.jpg',
            sizeBytes: 1450 * 1024,
            accent: 0xFF0B6E64,
          ),
        ]);
      case 'gallery':
        await _showGalleryMultiSelect(context);
      case 'custom':
        await _showCustomFileDialog(context);
    }
  }

  Future<void> _showGalleryMultiSelect(BuildContext context) async {
    final prefix = widget.category.label.toLowerCase();
    final galleryPresets = [
      (
        label: '${prefix}_front_view.jpg',
        sizeBytes: 1850 * 1024,
        accent: 0xFF0B6E64,
      ),
      (
        label: '${prefix}_closeup_detail.png',
        sizeBytes: 2400 * 1024,
        accent: 0xFFB94E22,
      ),
      (
        label: '${prefix}_location_context.webp',
        sizeBytes: 980 * 1024,
        accent: 0xFF1D4ED8,
      ),
    ];

    final selectedIndices = <int>{0};

    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => StatefulBuilder(
        builder: (context, setDialogState) => AlertDialog(
          title: const Text('Select gallery photos'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              for (var i = 0; i < galleryPresets.length; i++)
                CheckboxListTile(
                  value: selectedIndices.contains(i),
                  title: Text(galleryPresets[i].label),
                  subtitle: Text(
                    ReportPhoto.formatByteSize(galleryPresets[i].sizeBytes),
                  ),
                  onChanged: (checked) {
                    setDialogState(() {
                      if (checked == true) {
                        selectedIndices.add(i);
                      } else {
                        selectedIndices.remove(i);
                      }
                    });
                  },
                ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(dialogContext).pop(false),
              child: const Text('Cancel'),
            ),
            FilledButton(
              onPressed: selectedIndices.isEmpty
                  ? null
                  : () => Navigator.of(dialogContext).pop(true),
              child: Text('Attach (${selectedIndices.length})'),
            ),
          ],
        ),
      ),
    );

    if (confirmed == true) {
      final chosen = selectedIndices.toList()..sort();
      _tryAddPhotos([
        for (final idx in chosen)
          (
            fileName: galleryPresets[idx].label,
            sizeBytes: galleryPresets[idx].sizeBytes,
            accent: galleryPresets[idx].accent,
          ),
      ]);
    }
  }

  Future<void> _showCustomFileDialog(BuildContext context) async {
    final result = await showDialog<({String fileName, int byteCount})>(
      context: context,
      builder: (_) => _CustomFileDialog(
        defaultName: '${widget.category.label.toLowerCase()}_upload.jpg',
      ),
    );

    if (result != null) {
      _tryAddPhotos([
        (
          fileName: result.fileName,
          sizeBytes: result.byteCount,
          accent: 0xFF0B6E64,
        ),
      ]);
    }
  }

  void _tryAddPhotos(
    List<({String fileName, int sizeBytes, int accent})> candidates,
  ) {
    final added = <ReportPhoto>[];
    String? error;

    for (final item in candidates) {
      try {
        final photo = PhotoProcessor.validateAndCompress(
          fileName: item.fileName,
          originalByteCount: item.sizeBytes,
          existingCount: widget.photos.length + added.length,
          accentArgb: item.accent,
        );
        added.add(photo);
      } on PhotoValidationException catch (e) {
        error = e.message;
        break;
      }
    }

    if (added.isNotEmpty) {
      widget.onPhotosAdded(added);
    }
    setState(() => _validationError = error);
  }

  Future<void> _openPreview(BuildContext context, ReportPhoto photo) async {
    final theme = Theme.of(context);
    final colors = AppColors.of(context);

    await showDialog<void>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Text(
          photo.fileName,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            ClipRRect(
              borderRadius: BorderRadius.circular(AppRadius.md),
              child: Container(
                width: 240,
                height: 180,
                color: colors.trustTint,
                child: photo.bytes != null
                    ? Image.memory(
                        photo.bytes!,
                        fit: BoxFit.contain,
                        filterQuality: FilterQuality.medium,
                      )
                    : Icon(
                        Icons.photo_outlined,
                        size: 56,
                        color: theme.colorScheme.primary,
                      ),
              ),
            ),
            const SizedBox(height: AppSpacing.sm),
            Text(
              'Original: ${photo.formattedOriginalSize} → Compressed: ${photo.formattedCompressedSize}',
              style: theme.textTheme.bodySmall,
            ),
            if (photo.compressionSavedPercent > 0)
              Text(
                'Saved ${photo.compressionSavedPercent}% (${photo.mimeType})',
                style: theme.textTheme.labelMedium?.copyWith(color: colors.found),
              ),
          ],
        ),
        actions: [
          TextButton.icon(
            onPressed: () {
              Navigator.of(dialogContext).pop();
              widget.onPhotoRemoved(photo.id);
            },
            icon: Icon(Icons.delete_outline, color: colors.lost),
            label: Text('Delete', style: TextStyle(color: colors.lost)),
          ),
          FilledButton(
            onPressed: () => Navigator.of(dialogContext).pop(),
            child: const Text('Close'),
          ),
        ],
      ),
    );
  }
}

class _PhotoThumbnailCard extends StatelessWidget {
  const _PhotoThumbnailCard({
    required this.photo,
    required this.onPreview,
    required this.onDelete,
  });

  final ReportPhoto photo;
  final VoidCallback onPreview;
  final VoidCallback onDelete;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = AppColors.of(context);

    return SizedBox(
      width: 118,
      child: Card(
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onPreview,
          child: Stack(
            children: [
              Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Expanded(
                    child: Container(
                      color: colors.trustTint,
                      child: photo.bytes != null
                          ? Image.memory(
                              photo.bytes!,
                              fit: BoxFit.cover,
                              semanticLabel: 'Uploaded photo ${photo.fileName}',
                            )
                          : Semantics(
                              image: true,
                              label: 'Photo placeholder for ${photo.fileName}',
                              child: Icon(
                                Icons.photo_outlined,
                                color: theme.colorScheme.primary,
                              ),
                            ),
                    ),
                  ),
                  Padding(
                    padding: const EdgeInsets.all(AppSpacing.xs),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          photo.fileName,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: theme.textTheme.labelSmall,
                        ),
                        Text(
                          photo.compressionSavedPercent > 0
                              ? '${photo.formattedCompressedSize} (-${photo.compressionSavedPercent}%)'
                              : photo.formattedCompressedSize,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: theme.textTheme.labelSmall?.copyWith(
                            color: colors.found,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              Positioned(
                top: 4,
                right: 4,
                child: Material(
                  color: theme.colorScheme.surface.withValues(alpha: 0.9),
                  shape: const CircleBorder(),
                  child: IconButton(
                    onPressed: onDelete,
                    tooltip: 'Delete photo ${photo.fileName}',
                    constraints: const BoxConstraints.tightFor(
                      width: 28,
                      height: 28,
                    ),
                    padding: EdgeInsets.zero,
                    iconSize: 16,
                    icon: const Icon(Icons.close),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _CustomFileDialog extends StatefulWidget {
  const _CustomFileDialog({required this.defaultName});

  final String defaultName;

  @override
  State<_CustomFileDialog> createState() => _CustomFileDialogState();
}

class _CustomFileDialogState extends State<_CustomFileDialog> {
  late final TextEditingController _nameController;
  final TextEditingController _sizeMbController =
      TextEditingController(text: '2.4');

  @override
  void initState() {
    super.initState();
    _nameController = TextEditingController(text: widget.defaultName);
  }

  @override
  void dispose() {
    _nameController.dispose();
    _sizeMbController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text('Attach image file'),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          TextField(
            controller: _nameController,
            decoration: const InputDecoration(
              labelText: 'File name',
              hintText: 'e.g. item_photo.jpg',
            ),
          ),
          const SizedBox(height: AppSpacing.sm),
          TextField(
            controller: _sizeMbController,
            keyboardType: const TextInputType.numberWithOptions(decimal: true),
            decoration: const InputDecoration(
              labelText: 'File size (MB)',
              hintText: 'e.g. 2.4 (max 10 MB)',
            ),
          ),
        ],
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: const Text('Cancel'),
        ),
        FilledButton(
          onPressed: () {
            final parsedMb =
                double.tryParse(_sizeMbController.text.trim()) ?? 0;
            Navigator.of(context).pop((
              fileName: _nameController.text,
              byteCount: (parsedMb * 1024 * 1024).round(),
            ));
          },
          child: const Text('Upload'),
        ),
      ],
    );
  }
}
