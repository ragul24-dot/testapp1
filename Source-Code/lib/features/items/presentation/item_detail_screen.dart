import 'package:material_ui/material_ui.dart';

import '../../../core/responsive/breakpoints.dart';
import '../../../core/responsive/responsive_layout.dart';
import '../../../core/routing/app_routes.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/widgets/app_button.dart';
import '../../../core/widgets/status_badge.dart';
import '../../location/presentation/widgets/interactive_location_map.dart';
import '../../matching/application/item_matcher.dart';
import '../../matching/presentation/widgets/match_suggestion_card.dart';
import '../../report/domain/report_photo.dart';
import '../../saved/application/saved_reports_controller.dart';
import '../../verification/application/trust_controller.dart';
import '../../verification/presentation/report_suspicious_sheet.dart';
import '../domain/item_model.dart';
import 'widgets/contact_reporter_sheet.dart';
import 'widgets/report_timeline_card.dart';

/// Detailed report view showing photos, description, location, timeline,
/// owner/reporter info, report status, possible matches, secure chat contact, and resolve action.
class ItemDetailScreen extends StatefulWidget {
  const ItemDetailScreen({
    super.key,
    required this.item,
    this.allItems = const [],
    this.savedReportsController,
    this.trustController,
    this.onItemUpdated,
    this.onStartSecureChat,
  });

  final ItemReport item;
  final List<ItemReport> allItems;
  final SavedReportsController? savedReportsController;
  final TrustController? trustController;
  final ValueChanged<ItemReport>? onItemUpdated;
  final String Function(ItemReport item, String initialMessage)?
      onStartSecureChat;

  @override
  State<ItemDetailScreen> createState() => _ItemDetailScreenState();
}

class _ItemDetailScreenState extends State<ItemDetailScreen> {
  late ItemReport _item;

  @override
  void initState() {
    super.initState();
    _item = widget.item;
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = AppColors.of(context);
    final isResolved = _item.status == ReportStatus.reunited;

    final whenText = [
      if (_item.eventDateLabel != null) _item.eventDateLabel!,
      if (_item.eventTimeLabel != null) _item.eventTimeLabel!,
    ].join(' · ');

    final contactText = '${_item.contactPreference.label} (private details protected)';

    final initial = _item.reporterName.trim().isNotEmpty
        ? _item.reporterName.trim()[0].toUpperCase()
        : 'N';
    final suggestedMatches = ItemMatcher.findMatchesForItem(
      _item,
      widget.allItems,
    );

    return Scaffold(
      appBar: AppBar(
        title: const Text('Report Details'),
        actions: [
          if (widget.savedReportsController != null)
            ListenableBuilder(
              listenable: widget.savedReportsController!,
              builder: (context, _) {
                final saved = widget.savedReportsController!.isSaved(_item.id);
                return IconButton(
                  tooltip: saved ? 'Remove bookmark' : 'Bookmark report',
                  onPressed: () {
                    final nowSaved =
                        widget.savedReportsController!.toggleSaved(_item.id);
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(
                        content: Text(
                          nowSaved
                              ? 'Saved "${_item.title}" to bookmarks.'
                              : 'Removed "${_item.title}" from saved.',
                        ),
                      ),
                    );
                  },
                  icon: Icon(
                    saved ? Icons.bookmark : Icons.bookmark_border,
                    color: saved ? theme.colorScheme.primary : null,
                  ),
                );
              },
            ),
          Padding(
            padding: const EdgeInsets.only(right: AppSpacing.md),
            child: ItemStatusBadge(type: _item.type, status: _item.status),
          ),
        ],
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(vertical: AppSpacing.md),
          child: ResponsiveBuilder(
            builder: (context, _, constraints) {
              final twoColumn =
                  AppBreakpoints.useTwoColumnDetail(constraints.maxWidth);
              final containerMaxWidth = twoColumn
                  ? AppBreakpoints.maxContentWidth
                  : AppBreakpoints.formMaxWidth + 120;

              final flaggedBanner = _item.isFlaggedSuspicious
                  ? Semantics(
                      liveRegion: true,
                      child: Container(
                        width: double.infinity,
                        margin: const EdgeInsets.only(bottom: AppSpacing.md),
                        padding: const EdgeInsets.all(AppSpacing.sm),
                        decoration: BoxDecoration(
                          color: colors.lostContainer,
                          borderRadius: BorderRadius.circular(AppRadius.md),
                          border: Border.all(
                            color: colors.lost.withValues(alpha: 0.35),
                          ),
                        ),
                        child: Row(
                          children: [
                            Icon(
                              Icons.flag_outlined,
                              color: colors.lost,
                              size: AppSizes.iconSm,
                            ),
                            const SizedBox(width: AppSpacing.xs),
                            Expanded(
                              child: Text(
                                'Flagged for community review: ${_item.suspiciousReason ?? 'Suspicious activity'}',
                                style: theme.textTheme.bodySmall?.copyWith(
                                  color: colors.lost,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    )
                  : const SizedBox.shrink();

              final photosWidget = _buildPhotoSection(theme, colors);

              final titleAndMeta = <Widget>[
                Row(
                  children: [
                    ItemStatusBadge(type: _item.type, status: _item.status),
                    const SizedBox(width: AppSpacing.xs),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: AppSpacing.xs,
                        vertical: 3,
                      ),
                      decoration: BoxDecoration(
                        color: theme.colorScheme.surfaceContainer,
                        borderRadius: BorderRadius.circular(AppRadius.pill),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(
                            _item.category.icon,
                            size: 14,
                            color: theme.colorScheme.primary,
                          ),
                          const SizedBox(width: 4),
                          Text(
                            _item.category.label,
                            style: theme.textTheme.labelSmall,
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: AppSpacing.xs),
                    Expanded(
                      child: Text(
                        _item.timeAgo,
                        textAlign: TextAlign.end,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: colors.textMuted,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: AppSpacing.sm),
                Semantics(
                  header: true,
                  child: Text(_item.title, style: theme.textTheme.headlineSmall),
                ),
                const SizedBox(height: AppSpacing.md),
                Semantics(
                  header: true,
                  child: Text('Description', style: theme.textTheme.titleMedium),
                ),
                const SizedBox(height: AppSpacing.xs),
                Text(_item.description, style: theme.textTheme.bodyLarge),
                if (_item.additionalNotes != null) ...[
                  const SizedBox(height: AppSpacing.md),
                  Semantics(
                    header: true,
                    child: Text(
                      'Additional notes',
                      style: theme.textTheme.titleMedium,
                    ),
                  ),
                  const SizedBox(height: AppSpacing.xs),
                  Text(
                    _item.additionalNotes!,
                    style: theme.textTheme.bodyMedium?.copyWith(
                      color: colors.textMuted,
                    ),
                  ),
                ],
              ];

              final locationSection = <Widget>[
                Semantics(
                  header: true,
                  child: Text(
                    'Location & details',
                    style: theme.textTheme.titleMedium,
                  ),
                ),
                const SizedBox(height: AppSpacing.xs),
                Card(
                  child: Padding(
                    padding: const EdgeInsets.all(AppSpacing.md),
                    child: Column(
                      children: [
                        _MetaRow(
                          icon: Icons.location_on_outlined,
                          label: _item.type == ReportType.lost
                              ? 'Last seen'
                              : 'Found at',
                          value: _item.publicLocationLabel,
                        ),
                        if (whenText.isNotEmpty) ...[
                          const Divider(height: AppSpacing.lg),
                          _MetaRow(
                            icon: Icons.event_outlined,
                            label: _item.type == ReportType.lost
                                ? 'Date & time'
                                : 'Found date',
                            value: whenText,
                          ),
                        ],
                        if (_item.storageDetails != null) ...[
                          const Divider(height: AppSpacing.lg),
                          _MetaRow(
                            icon: Icons.inventory_2_outlined,
                            label: 'Storage',
                            value: _item.storageDetails!,
                          ),
                        ],
                        const Divider(height: AppSpacing.lg),
                        _MetaRow(
                          icon: Icons.near_me_outlined,
                          label: 'Distance',
                          value: _item.effectiveDistanceLabel,
                        ),
                      ],
                    ),
                  ),
                ),
                if (_item.location != null) ...[
                  const SizedBox(height: AppSpacing.md),
                  Semantics(
                    header: true,
                    child: Text(
                      'Location area',
                      style: theme.textTheme.titleMedium,
                    ),
                  ),
                  const SizedBox(height: AppSpacing.xs),
                  InteractiveLocationMap(
                    location: _item.location!,
                    height: 156,
                    interactive: false,
                  ),
                  const SizedBox(height: AppSpacing.xs),
                  Text(
                    _item.location!.isApproximate
                        ? 'Privacy-friendly ~250 m zone shown (${_item.location!.formattedCoordinates}).'
                        : 'Landmark coordinates: ${_item.location!.formattedCoordinates}',
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: colors.textMuted,
                    ),
                  ),
                ],
              ];

              final timelineAndActions = <Widget>[
                Semantics(
                  header: true,
                  child: Text(
                    'Report timeline',
                    style: theme.textTheme.titleMedium,
                  ),
                ),
                const SizedBox(height: AppSpacing.xs),
                ReportTimelineCard(events: _item.timelineEvents),
                if (suggestedMatches.isNotEmpty) ...[
                  const SizedBox(height: AppSpacing.lg),
                  Semantics(
                    header: true,
                    child: Text(
                      'Possible matches',
                      style: theme.textTheme.titleMedium,
                    ),
                  ),
                  const SizedBox(height: AppSpacing.xs),
                  for (var i = 0; i < suggestedMatches.length; i++) ...[
                    MatchSuggestionCard(
                      suggestion: suggestedMatches[i],
                      focusItemId: _item.id,
                      onItemTap: (matched) {
                        Navigator.of(context).pushNamed(
                          AppRoutes.itemDetail,
                          arguments: ItemDetailArgs(item: matched),
                        );
                      },
                    ),
                    if (i < suggestedMatches.length - 1)
                      const SizedBox(height: AppSpacing.sm),
                  ],
                ],
                const SizedBox(height: AppSpacing.lg),
                Semantics(
                  header: true,
                  child: Text(
                    _item.type == ReportType.lost
                        ? 'Owner information'
                        : 'Reporter information',
                    style: theme.textTheme.titleMedium,
                  ),
                ),
                const SizedBox(height: AppSpacing.xs),
                Card(
                  child: Padding(
                    padding: const EdgeInsets.all(AppSpacing.md),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            CircleAvatar(
                              radius: 22,
                              backgroundColor:
                                  theme.colorScheme.primaryContainer,
                              child: Text(
                                initial,
                                style: theme.textTheme.titleMedium?.copyWith(
                                  color: theme.colorScheme.onPrimaryContainer,
                                ),
                              ),
                            ),
                            const SizedBox(width: AppSpacing.sm),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    _item.reporterName,
                                    style: theme.textTheme.titleMedium,
                                  ),
                                  Text(
                                    'Verified ${_item.neighbourhood} neighbour',
                                    style: theme.textTheme.bodySmall?.copyWith(
                                      color: colors.textMuted,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            Icon(
                              Icons.verified_user_outlined,
                              color: theme.colorScheme.primary,
                              size: AppSizes.iconMd,
                            ),
                          ],
                        ),
                        const Divider(height: AppSpacing.lg),
                        _MetaRow(
                          icon: _item.contactPreference.icon,
                          label: _item.type == ReportType.lost
                              ? 'Contact'
                              : 'Preferred contact',
                          value: contactText,
                        ),
                        const Divider(height: AppSpacing.lg),
                        _MetaRow(
                          icon: Icons.verified_outlined,
                          label: 'Community trust',
                          value: _item.isReturnConfirmed
                              ? 'Verified return (${_item.returnConfirmationCount})'
                              : 'Verified neighbour · Score ${widget.trustController?.trustScore ?? 96}/100',
                        ),
                      ],
                    ),
                  ),
                ),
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
                  label: _item.type == ReportType.lost
                      ? 'Contact ${_item.reporterName}'
                      : 'Claim or contact ${_item.reporterName}',
                  icon: _item.contactPreference.icon,
                  fullWidth: true,
                  onPressed: isResolved ? null : _openContactSheet,
                ),
                const SizedBox(height: AppSpacing.sm),
                if (isResolved)
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.symmetric(
                      horizontal: AppSpacing.md,
                      vertical: AppSpacing.sm,
                    ),
                    decoration: BoxDecoration(
                      color: colors.reunitedContainer,
                      borderRadius: BorderRadius.circular(AppRadius.md),
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(
                          Icons.verified_outlined,
                          size: AppSizes.iconSm,
                          color: colors.reunited,
                        ),
                        const SizedBox(width: AppSpacing.xs),
                        Text(
                          'Resolved · Reunited',
                          style: theme.textTheme.labelLarge?.copyWith(
                            color: colors.reunited,
                          ),
                        ),
                      ],
                    ),
                  )
                else
                  FindoraButton(
                    label: 'Mark as Resolved',
                    icon: Icons.check_circle_outline,
                    variant: FindoraButtonVariant.tonal,
                    fullWidth: true,
                    onPressed: _confirmMarkResolved,
                  ),
                const SizedBox(height: AppSpacing.sm),
                Row(
                  children: [
                    Expanded(
                      child: OutlinedButton.icon(
                        onPressed: _item.isReturnConfirmed
                            ? null
                            : _confirmItemReturn,
                        icon: Icon(
                          _item.isReturnConfirmed
                              ? Icons.verified
                              : Icons.handshake_outlined,
                          size: AppSizes.iconSm,
                        ),
                        label: Text(
                          _item.isReturnConfirmed
                              ? 'Return Confirmed'
                              : 'Confirm Return',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                    ),
                    const SizedBox(width: AppSpacing.xs),
                    Expanded(
                      child: OutlinedButton.icon(
                        onPressed: _item.isFlaggedSuspicious
                            ? null
                            : _reportSuspiciousPost,
                        icon: const Icon(
                          Icons.flag_outlined,
                          size: AppSizes.iconSm,
                        ),
                        label: Text(
                          _item.isFlaggedSuspicious
                              ? 'Flagged'
                              : 'Report suspicious',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                    ),
                  ],
                ),
              ];

              return ResponsiveContainer(
                maxWidth: containerMaxWidth,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    flaggedBanner,
                    if (twoColumn)
                      Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Expanded(
                            flex: 5,
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                photosWidget,
                                const SizedBox(height: AppSpacing.lg),
                                ...locationSection,
                              ],
                            ),
                          ),
                          const SizedBox(width: AppSpacing.lg),
                          Expanded(
                            flex: 6,
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                ...titleAndMeta,
                                const SizedBox(height: AppSpacing.lg),
                                ...timelineAndActions,
                              ],
                            ),
                          ),
                        ],
                      )
                    else ...[
                      photosWidget,
                      const SizedBox(height: AppSpacing.md),
                      ...titleAndMeta,
                      const SizedBox(height: AppSpacing.lg),
                      ...locationSection,
                      const SizedBox(height: AppSpacing.lg),
                      ...timelineAndActions,
                    ],
                  ],
                ),
              );
            },
          ),
        ),
      ),
    );
  }

  Widget _buildPhotoSection(ThemeData theme, AppColors colors) {
    if (_item.photos.isNotEmpty) {
      return SizedBox(
        height: 184,
        child: ListView.separated(
          scrollDirection: Axis.horizontal,
          itemCount: _item.photos.length,
          separatorBuilder: (_, _) => const SizedBox(width: AppSpacing.sm),
          itemBuilder: (context, index) {
            final photo = _item.photos[index];
            return InkWell(
              onTap: () => _openPhotoZoom(photo),
              borderRadius: BorderRadius.circular(AppRadius.lg),
              child: Container(
                width: _item.photos.length == 1 ? 260 : 200,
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
                              semanticLabel:
                                  '${_item.title} photo ${index + 1}: ${photo.fileName}',
                            )
                          : Semantics(
                              image: true,
                              label: 'Photo ${index + 1}: ${photo.fileName}',
                              child: Icon(
                                Icons.photo_outlined,
                                size: 48,
                                color: theme.colorScheme.primary,
                              ),
                            ),
                    ),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: AppSpacing.sm,
                        vertical: AppSpacing.xs,
                      ),
                      color: theme.colorScheme.surface,
                      child: Row(
                        children: [
                          Expanded(
                            child: Text(
                              photo.fileName,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: theme.textTheme.labelMedium,
                            ),
                          ),
                          Text(
                            '${index + 1}/${_item.photos.length}',
                            style: theme.textTheme.labelSmall?.copyWith(
                              color: colors.textMuted,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            );
          },
        ),
      );
    }

    return Semantics(
      image: true,
      label: _item.photoLabel != null
          ? '${_item.category.label} photo preview: ${_item.photoLabel}'
          : '${_item.category.label} placeholder illustration for ${_item.title}',
      child: Container(
        height: 164,
        width: double.infinity,
        decoration: BoxDecoration(
          color: _item.photoLabel != null
              ? colors.trustTint
              : theme.colorScheme.surfaceContainer,
          borderRadius: BorderRadius.circular(AppRadius.lg),
          border: Border.all(color: colors.borderSubtle),
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              _item.photoLabel != null
                  ? Icons.photo_outlined
                  : _item.category.icon,
              size: 48,
              color: theme.colorScheme.primary,
            ),
            const SizedBox(height: AppSpacing.xs),
            Text(
              _item.photoLabel ?? _item.category.label,
              style: theme.textTheme.labelLarge?.copyWith(
                color: colors.textMuted,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _openPhotoZoom(ReportPhoto photo) async {
    await showDialog<void>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Text(photo.fileName, maxLines: 1, overflow: TextOverflow.ellipsis),
        content: ClipRRect(
          borderRadius: BorderRadius.circular(AppRadius.md),
          child: Container(
            width: 240,
            height: 200,
            color: AppColors.of(context).trustTint,
            child: photo.bytes != null
                ? Image.memory(
                    photo.bytes!,
                    fit: BoxFit.contain,
                    semanticLabel:
                        'Expanded view of ${photo.fileName} for ${_item.title}',
                  )
                : Semantics(
                    image: true,
                    label: 'Preview placeholder for ${photo.fileName}',
                    child: const Icon(Icons.photo_outlined, size: 56),
                  ),
          ),
        ),
        actions: [
          FilledButton(
            onPressed: () => Navigator.of(dialogContext).pop(),
            child: const Text('Close'),
          ),
        ],
      ),
    );
  }

  Future<void> _openContactSheet() async {
    final sent = await showContactReporterSheet(context, item: _item);
    if (sent == null || !mounted) return;

    if (widget.onStartSecureChat != null) {
      final conversationId = widget.onStartSecureChat!(_item, sent);
      Navigator.of(context).pushNamed(
        AppRoutes.chatThread,
        arguments: ChatThreadArgs(conversationId: conversationId),
      );
      return;
    }

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          'Message sent to ${_item.reporterName} via secure chat.',
        ),
      ),
    );
  }

  Future<void> _confirmMarkResolved() async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Mark item as resolved?'),
        content: Text(
          'This will update "${_item.title}" to Reunited on the neighbourhood board.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () => Navigator.of(dialogContext).pop(true),
            child: const Text('Mark Resolved'),
          ),
        ],
      ),
    );

    if (confirmed == true && mounted) {
      final updated = _item.copyWith(
        status: ReportStatus.reunited,
        lifecycle: ReportLifecycle.returned,
        timeAgo: 'Resolved just now',
      );
      setState(() => _item = updated);
      widget.onItemUpdated?.call(updated);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Marked "${updated.title}" as resolved.')),
      );
    }
  }

  Future<void> _confirmItemReturn() async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Confirm safe item return?'),
        content: Text(
          'Verify that "${_item.title}" was safely returned. This updates community trust indicators.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () => Navigator.of(dialogContext).pop(true),
            child: const Text('Confirm Return'),
          ),
        ],
      ),
    );

    if (confirmed == true && mounted) {
      widget.trustController?.recordReturnConfirmation(_item.id);
      final updated = _item.copyWith(
        status: ReportStatus.reunited,
        lifecycle: ReportLifecycle.returned,
        isReturnConfirmed: true,
        returnConfirmationCount: _item.returnConfirmationCount + 1,
        timeAgo: 'Return confirmed',
      );
      setState(() => _item = updated);
      widget.onItemUpdated?.call(updated);
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Item return confirmed! Community trust updated.'),
        ),
      );
    }
  }

  Future<void> _reportSuspiciousPost() async {
    final result = await showReportSuspiciousSheet(context, item: _item);
    if (result == null || !mounted) return;

    widget.trustController?.recordSuspiciousFlag(_item.id, result.reason);
    final updated = _item.copyWith(
      isFlaggedSuspicious: true,
      suspiciousReason: result.reason.label,
    );
    setState(() => _item = updated);
    widget.onItemUpdated?.call(updated);
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          'Reported for review (${result.reason.label}). Thank you for keeping Findora safe.',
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
