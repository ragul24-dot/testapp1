import 'package:material_ui/material_ui.dart';

import '../../../core/responsive/breakpoints.dart';
import '../../../core/responsive/responsive_layout.dart';
import '../../../core/routing/app_routes.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/widgets/empty_state_view.dart';
import '../../../core/widgets/section_header.dart';
import '../../../core/widgets/status_badge.dart';
import '../../items/domain/item_model.dart';
import '../application/admin_controller.dart';
import '../domain/admin_models.dart';

enum AdminSection {
  overview('Overview', Icons.dashboard_outlined),
  users('Users', Icons.people_outline),
  reports('Reports', Icons.assignment_outlined),
  flagged('Flagged', Icons.flag_outlined),
  categories('Categories', Icons.category_outlined),
  locations('Locations', Icons.location_city_outlined),
  activity('Activity', Icons.history_outlined);

  const AdminSection(this.label, this.icon);

  final String label;
  final IconData icon;
}

/// Mobile-first Admin Dashboard for managing users, reports, flagged content,
/// categories, locations, and community activity.
class AdminDashboardScreen extends StatefulWidget {
  const AdminDashboardScreen({
    super.key,
    required this.adminController,
    required this.items,
    required this.onItemUpdated,
    required this.onItemDeleted,
  });

  final AdminController adminController;
  final List<ItemReport> items;
  final ValueChanged<ItemReport> onItemUpdated;
  final ValueChanged<String> onItemDeleted;

  @override
  State<AdminDashboardScreen> createState() => _AdminDashboardScreenState();
}

class _AdminDashboardScreenState extends State<AdminDashboardScreen> {
  AdminSection _section = AdminSection.overview;
  late List<ItemReport> _items;

  @override
  void initState() {
    super.initState();
    _items = List<ItemReport>.from(widget.items);
  }

  @override
  void didUpdateWidget(covariant AdminDashboardScreen oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (!identical(oldWidget.items, widget.items)) {
      _items = List<ItemReport>.from(widget.items);
    }
  }

  void _updateReport(ItemReport updated) {
    setState(() {
      final index = _items.indexWhere((item) => item.id == updated.id);
      if (index != -1) {
        _items[index] = updated;
      }
    });
    widget.onItemUpdated(updated);
  }

  void _deleteReport(String itemId) {
    setState(() {
      _items.removeWhere((item) => item.id == itemId);
    });
    widget.onItemDeleted(itemId);
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = AppColors.of(context);

    return ListenableBuilder(
      listenable: widget.adminController,
      builder: (context, _) {
        final admin = widget.adminController;
        final flaggedItems =
            _items.where((i) => i.isFlaggedSuspicious).toList();

        return Scaffold(
          appBar: AppBar(title: const Text('Admin Dashboard')),
          body: SafeArea(
            child: ResponsiveContainer(
              maxWidth: AppBreakpoints.maxContentWidth,
              applyVerticalPadding: true,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Wrap(
                    spacing: AppSpacing.xs,
                    runSpacing: AppSpacing.xs,
                    children: [
                      for (final section in AdminSection.values)
                        ChoiceChip(
                          avatar: Icon(section.icon, size: 16),
                          label: Text(
                            section == AdminSection.flagged &&
                                    flaggedItems.isNotEmpty
                                ? '${section.label} (${flaggedItems.length})'
                                : section.label,
                          ),
                          selected: _section == section,
                          onSelected: (_) {
                            setState(() => _section = section);
                          },
                        ),
                    ],
                  ),
                  const SizedBox(height: AppSpacing.md),
                  Expanded(
                    child: switch (_section) {
                      AdminSection.overview => _buildOverview(
                          theme,
                          colors,
                          admin,
                          flaggedItems.length,
                        ),
                      AdminSection.users => _buildUsers(theme, colors, admin),
                      AdminSection.reports => _buildReports(theme, colors, admin),
                      AdminSection.flagged => _buildFlagged(
                          theme,
                          colors,
                          admin,
                          flaggedItems,
                        ),
                      AdminSection.categories =>
                        _buildCategories(theme, colors, admin),
                      AdminSection.locations =>
                        _buildLocations(theme, colors, admin),
                      AdminSection.activity =>
                        _buildActivity(theme, colors, admin),
                    },
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  Widget _buildOverview(
    ThemeData theme,
    AppColors colors,
    AdminController admin,
    int flaggedCount,
  ) {
    final metrics = [
      (
        label: 'Users',
        value: '${admin.users.length}',
        icon: Icons.people_outline,
        target: AdminSection.users,
      ),
      (
        label: 'Reports',
        value: '${_items.length}',
        icon: Icons.assignment_outlined,
        target: AdminSection.reports,
      ),
      (
        label: 'Flagged',
        value: '$flaggedCount',
        icon: Icons.flag_outlined,
        target: AdminSection.flagged,
      ),
      (
        label: 'Categories',
        value: '${admin.categories.where((c) => c.enabled).length}',
        icon: Icons.category_outlined,
        target: AdminSection.categories,
      ),
      (
        label: 'Locations',
        value: '${admin.locations.where((l) => l.active).length}',
        icon: Icons.location_city_outlined,
        target: AdminSection.locations,
      ),
      (
        label: 'Activity',
        value: '${admin.activityLog.length}',
        icon: Icons.history_outlined,
        target: AdminSection.activity,
      ),
    ];

    return SingleChildScrollView(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const SectionHeader(
            title: 'Community Overview',
            subtitle: 'Tap any section card to manage operations.',
          ),
          const SizedBox(height: AppSpacing.sm),
          LayoutBuilder(
            builder: (context, box) {
              final columns = box.maxWidth < 560 ? 2 : 3;
              const spacing = AppSpacing.sm;
              final cardWidth =
                  (box.maxWidth - (spacing * (columns - 1))) / columns;

              return Wrap(
                spacing: spacing,
                runSpacing: spacing,
                children: metrics.map((m) {
                  return SizedBox(
                    width: cardWidth,
                    child: Card(
                      clipBehavior: Clip.antiAlias,
                      child: InkWell(
                        onTap: () => setState(() => _section = m.target),
                        borderRadius: BorderRadius.circular(AppRadius.lg),
                        child: Padding(
                          padding: const EdgeInsets.all(AppSpacing.md),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Icon(
                                m.icon,
                                color: theme.colorScheme.primary,
                                size: AppSizes.iconMd,
                              ),
                              const SizedBox(height: AppSpacing.sm),
                              Text(
                                m.value,
                                style: theme.textTheme.headlineSmall,
                              ),
                              Text(
                                m.label,
                                style: theme.textTheme.bodySmall?.copyWith(
                                  color: colors.textMuted,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  );
                }).toList(),
              );
            },
          ),
        ],
      ),
    );
  }

  Widget _buildUsers(
    ThemeData theme,
    AppColors colors,
    AdminController admin,
  ) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SectionHeader(
          title: 'Manage Users',
          subtitle: '${admin.users.length} registered neighbours',
        ),
        const SizedBox(height: AppSpacing.sm),
        Expanded(
          child: ListView.separated(
            itemCount: admin.users.length,
            separatorBuilder: (_, _) => const SizedBox(height: AppSpacing.sm),
            itemBuilder: (context, index) {
              final user = admin.users[index];
              final isSuspended = user.status == AdminUserStatus.suspended;
              final isVerified = user.status == AdminUserStatus.verified;

              return Card(
                child: Padding(
                  padding: const EdgeInsets.all(AppSpacing.md),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  user.name,
                                  style: theme.textTheme.titleMedium,
                                ),
                                Text(
                                  '${user.email} · ${user.neighbourhood}',
                                  style: theme.textTheme.bodySmall?.copyWith(
                                    color: colors.textMuted,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: AppSpacing.sm,
                              vertical: 3,
                            ),
                            decoration: BoxDecoration(
                              color: isSuspended
                                  ? colors.lostContainer
                                  : isVerified
                                      ? colors.foundContainer
                                      : colors.reunitedContainer,
                              borderRadius:
                                  BorderRadius.circular(AppRadius.pill),
                            ),
                            child: Text(
                              user.status.label,
                              style: theme.textTheme.labelSmall?.copyWith(
                                color: isSuspended
                                    ? colors.lost
                                    : isVerified
                                        ? colors.found
                                        : colors.reunited,
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: AppSpacing.xs),
                      Wrap(
                        spacing: AppSpacing.xs,
                        children: [
                          if (!isVerified)
                            TextButton.icon(
                              onPressed: () {
                                admin.setUserStatus(
                                  user.id,
                                  AdminUserStatus.verified,
                                );
                              },
                              icon: const Icon(
                                Icons.verified_user_outlined,
                                size: 18,
                              ),
                              label: const Text('Verify'),
                            ),
                          TextButton.icon(
                            onPressed: () {
                              admin.setUserStatus(
                                user.id,
                                isSuspended
                                    ? AdminUserStatus.active
                                    : AdminUserStatus.suspended,
                              );
                            },
                            icon: Icon(
                              isSuspended
                                  ? Icons.check_circle_outline
                                  : Icons.block_outlined,
                              size: 18,
                              color: isSuspended ? colors.found : colors.lost,
                            ),
                            label: Text(
                              isSuspended ? 'Reinstate' : 'Suspend',
                              style: TextStyle(
                                color: isSuspended ? colors.found : colors.lost,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              );
            },
          ),
        ),
      ],
    );
  }

  Widget _buildReports(
    ThemeData theme,
    AppColors colors,
    AdminController admin,
  ) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SectionHeader(
          title: 'Manage Reports',
          subtitle: '${_items.length} reports on Findora',
        ),
        const SizedBox(height: AppSpacing.sm),
        Expanded(
          child: ListView.separated(
            itemCount: _items.length,
            separatorBuilder: (_, _) => const SizedBox(height: AppSpacing.sm),
            itemBuilder: (context, index) {
              final item = _items[index];
              return Card(
                child: Padding(
                  padding: const EdgeInsets.all(AppSpacing.md),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          ItemStatusBadge(type: item.type, status: item.status),
                          const SizedBox(width: AppSpacing.xs),
                          Expanded(
                            child: Text(
                              item.effectiveLifecycle.label,
                              style: theme.textTheme.labelMedium?.copyWith(
                                color: colors.textMuted,
                              ),
                            ),
                          ),
                          PopupMenuButton<ReportLifecycle>(
                            tooltip: 'Set report status',
                            onSelected: (next) {
                              _updateReport(
                                item.copyWith(
                                  lifecycle: next,
                                  status: next.publicStatus,
                                ),
                              );
                              admin.logModerationAction(
                                'Admin updated report status',
                                '"${item.title}" set to ${next.label}.',
                              );
                            },
                            itemBuilder: (_) => [
                              for (final s in ReportLifecycle.values)
                                PopupMenuItem(
                                  value: s,
                                  child: Text('Set ${s.label}'),
                                ),
                            ],
                            child: Padding(
                              padding: const EdgeInsets.all(4),
                              child: Text(
                                'Status',
                                style: theme.textTheme.labelLarge?.copyWith(
                                  color: theme.colorScheme.primary,
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: AppSpacing.xs),
                      InkWell(
                        onTap: () {
                          Navigator.of(context).pushNamed(
                            AppRoutes.itemDetail,
                            arguments: ItemDetailArgs(item: item),
                          );
                        },
                        child: Text(
                          item.title,
                          style: theme.textTheme.titleMedium,
                        ),
                      ),
                      Text(
                        '${item.reporterName} · ${item.publicLocationLabel}',
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: colors.textMuted,
                        ),
                      ),
                      const SizedBox(height: AppSpacing.xs),
                      Wrap(
                        spacing: AppSpacing.xs,
                        children: [
                          TextButton.icon(
                            onPressed: () {
                              final next = !item.isArchived;
                              _updateReport(
                                item.copyWith(isArchived: next),
                              );
                              admin.logModerationAction(
                                next
                                    ? 'Admin archived report'
                                    : 'Admin restored report',
                                item.title,
                              );
                            },
                            icon: Icon(
                              item.isArchived
                                  ? Icons.unarchive_outlined
                                  : Icons.archive_outlined,
                              size: 18,
                            ),
                            label: Text(item.isArchived ? 'Restore' : 'Archive'),
                          ),
                          TextButton.icon(
                            onPressed: () {
                              _deleteReport(item.id);
                              admin.logModerationAction(
                                'Admin deleted report',
                                item.title,
                              );
                            },
                            icon: Icon(
                              Icons.delete_outline,
                              size: 18,
                              color: colors.lost,
                            ),
                            label: Text(
                              'Delete',
                              style: TextStyle(color: colors.lost),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              );
            },
          ),
        ),
      ],
    );
  }

  Widget _buildFlagged(
    ThemeData theme,
    AppColors colors,
    AdminController admin,
    List<ItemReport> flaggedItems,
  ) {
    if (flaggedItems.isEmpty) {
      return const EmptyStateView(
        icon: Icons.verified_user_outlined,
        title: 'No flagged content',
        subtitle:
            'Reports flagged by neighbours for review will appear here for moderation.',
      );
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SectionHeader(
          title: 'Flagged Content',
          subtitle: '${flaggedItems.length} item(s) awaiting review',
        ),
        const SizedBox(height: AppSpacing.sm),
        Expanded(
          child: ListView.separated(
            itemCount: flaggedItems.length,
            separatorBuilder: (_, _) => const SizedBox(height: AppSpacing.sm),
            itemBuilder: (context, index) {
              final item = flaggedItems[index];
              return Card(
                child: Padding(
                  padding: const EdgeInsets.all(AppSpacing.md),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(item.title, style: theme.textTheme.titleMedium),
                      const SizedBox(height: 2),
                      Text(
                        'Flag reason: ${item.suspiciousReason ?? 'Reported by neighbour'}',
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: colors.lost,
                        ),
                      ),
                      const SizedBox(height: AppSpacing.sm),
                      Wrap(
                        spacing: AppSpacing.xs,
                        children: [
                          OutlinedButton.icon(
                            onPressed: () {
                              _updateReport(
                                item.copyWith(
                                  isFlaggedSuspicious: false,
                                  suspiciousReason: '',
                                ),
                              );
                              admin.logModerationAction(
                                'Flag dismissed',
                                'Approved "${item.title}" after review.',
                              );
                            },
                            icon: const Icon(Icons.check, size: 18),
                            label: const Text('Dismiss flag'),
                          ),
                          FilledButton.icon(
                            onPressed: () {
                              _deleteReport(item.id);
                              admin.logModerationAction(
                                'Flagged post removed',
                                'Removed "${item.title}" from Findora.',
                              );
                            },
                            icon: const Icon(Icons.delete_outline, size: 18),
                            label: const Text('Remove post'),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              );
            },
          ),
        ),
      ],
    );
  }

  Widget _buildCategories(
    ThemeData theme,
    AppColors colors,
    AdminController admin,
  ) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SectionHeader(
          title: 'Categories',
          subtitle: 'Enable, disable, or add item categories.',
          actionLabel: 'Add category',
          onAction: () => _openAddNameDialog(
            context,
            title: 'Add item category',
            hint: 'e.g. Bicycles',
            onAdd: admin.addCategory,
          ),
        ),
        const SizedBox(height: AppSpacing.sm),
        Expanded(
          child: ListView.separated(
            itemCount: admin.categories.length,
            separatorBuilder: (_, _) => const SizedBox(height: AppSpacing.xs),
            itemBuilder: (context, index) {
              final cat = admin.categories[index];
              return Card(
                child: SwitchListTile(
                  secondary: Icon(cat.icon, color: theme.colorScheme.primary),
                  title: Text(cat.name),
                  subtitle: Text(cat.enabled ? 'Active' : 'Hidden'),
                  value: cat.enabled,
                  onChanged: (_) => admin.toggleCategory(cat.id),
                ),
              );
            },
          ),
        ),
      ],
    );
  }

  Widget _buildLocations(
    ThemeData theme,
    AppColors colors,
    AdminController admin,
  ) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SectionHeader(
          title: 'Neighbourhood Locations',
          subtitle: 'Manage active local zones and alert radii.',
          actionLabel: 'Add zone',
          onAction: () => _openAddNameDialog(
            context,
            title: 'Add neighbourhood zone',
            hint: 'e.g. Riverside Park',
            onAdd: (name) => admin.addLocation(name, radiusKm: 1.5),
          ),
        ),
        const SizedBox(height: AppSpacing.sm),
        Expanded(
          child: ListView.separated(
            itemCount: admin.locations.length,
            separatorBuilder: (_, _) => const SizedBox(height: AppSpacing.xs),
            itemBuilder: (context, index) {
              final loc = admin.locations[index];
              return Card(
                child: SwitchListTile(
                  secondary: Icon(
                    Icons.location_on_outlined,
                    color: theme.colorScheme.primary,
                  ),
                  title: Text(loc.name),
                  subtitle: Text(
                    'Radius ${loc.radiusKm.toStringAsFixed(1)} km · ${loc.active ? 'Active' : 'Paused'}',
                  ),
                  value: loc.active,
                  onChanged: (_) => admin.toggleLocation(loc.id),
                ),
              );
            },
          ),
        ),
      ],
    );
  }

  Widget _buildActivity(
    ThemeData theme,
    AppColors colors,
    AdminController admin,
  ) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SectionHeader(
          title: 'Community Activity',
          subtitle: '${admin.activityLog.length} recent governance events',
        ),
        const SizedBox(height: AppSpacing.sm),
        Expanded(
          child: ListView.separated(
            itemCount: admin.activityLog.length,
            separatorBuilder: (_, _) => const SizedBox(height: AppSpacing.xs),
            itemBuilder: (context, index) {
              final entry = admin.activityLog[index];
              return Card(
                child: ListTile(
                  leading: CircleAvatar(
                    backgroundColor: colors.trustTint,
                    child: Icon(
                      entry.icon,
                      color: theme.colorScheme.primary,
                      size: 20,
                    ),
                  ),
                  title: Text(entry.title),
                  subtitle: Text(entry.subtitle),
                  trailing: Text(
                    entry.timestampLabel,
                    style: theme.textTheme.labelSmall?.copyWith(
                      color: colors.textMuted,
                    ),
                  ),
                ),
              );
            },
          ),
        ),
      ],
    );
  }

  Future<void> _openAddNameDialog(
    BuildContext context, {
    required String title,
    required String hint,
    required ValueChanged<String> onAdd,
  }) async {
    final result = await showDialog<String>(
      context: context,
      builder: (_) => _AddNameDialog(title: title, hint: hint),
    );
    if (result != null && result.trim().isNotEmpty) {
      onAdd(result.trim());
    }
  }
}

class _AddNameDialog extends StatefulWidget {
  const _AddNameDialog({required this.title, required this.hint});

  final String title;
  final String hint;

  @override
  State<_AddNameDialog> createState() => _AddNameDialogState();
}

class _AddNameDialogState extends State<_AddNameDialog> {
  final TextEditingController _controller = TextEditingController();

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: Text(widget.title),
      content: TextField(
        controller: _controller,
        decoration: InputDecoration(hintText: widget.hint),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: const Text('Cancel'),
        ),
        FilledButton(
          onPressed: () => Navigator.of(context).pop(_controller.text),
          child: const Text('Add'),
        ),
      ],
    );
  }
}
