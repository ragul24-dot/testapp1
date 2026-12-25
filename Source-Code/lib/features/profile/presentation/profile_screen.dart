import 'package:material_ui/material_ui.dart';

import '../../../core/responsive/breakpoints.dart';
import '../../../core/responsive/responsive_layout.dart';
import '../../../core/routing/app_routes.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/widgets/app_button.dart';
import '../../../core/widgets/section_header.dart';
import '../../auth/application/auth_controller.dart';
import '../../auth/domain/auth_user.dart';
import '../../items/domain/item_model.dart';
import '../../location/domain/neighbourhood_location.dart';
import '../../saved/application/saved_reports_controller.dart';
import '../../verification/application/trust_controller.dart';
import '../application/user_preferences_controller.dart';

/// User Profile page displaying user's reports, saved items, contact preferences,
/// location settings, community trust indicators, and account settings.
class ProfileScreen extends StatelessWidget {
  const ProfileScreen({
    super.key,
    required this.authController,
    required this.savedReportsController,
    required this.preferencesController,
    required this.trustController,
    required this.items,
    required this.themeMode,
    required this.onThemeModeChanged,
  });

  final AuthController authController;
  final SavedReportsController savedReportsController;
  final UserPreferencesController preferencesController;
  final TrustController trustController;
  final List<ItemReport> items;
  final ThemeMode themeMode;
  final ValueChanged<ThemeMode> onThemeModeChanged;

  static const List<String> _neighbourhoodOptions = [
    'Maple Grove',
    'Cedar Lane',
    'Oakridge',
  ];

  static const List<double> _radiusOptions = [0.5, 1.0, 2.0, 5.0];

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = AppColors.of(context);

    return ListenableBuilder(
      listenable: Listenable.merge([
        authController,
        savedReportsController,
        preferencesController,
        trustController,
      ]),
      builder: (context, _) {
        final user = authController.currentUser;
        final currentUserName = user?.displayName ?? 'Neighbour';
        final ownReports = items
            .where(
              (item) =>
                  item.isOwnReport || item.reporterName == currentUserName,
            )
            .toList();
        final activeOwnCount =
            ownReports.where((i) => !i.isArchived).length;
        final savedCount = savedReportsController.count;

        return SingleChildScrollView(
          padding: const EdgeInsets.symmetric(vertical: AppSpacing.md),
          child: ResponsiveContainer(
            maxWidth: AppBreakpoints.formMaxWidth,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Neighbourhood Profile',
                  style: theme.textTheme.headlineSmall,
                ),
                const SizedBox(height: AppSpacing.md),
                if (user != null)
                  _SignedInProfileCard(
                    user: user,
                    neighbourhood: preferencesController.neighbourhood,
                    radiusKm: preferencesController.alertRadiusKm,
                  )
                else
                  Card(
                    child: Padding(
                      padding: const EdgeInsets.all(AppSpacing.md),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Browsing as guest',
                            style: theme.textTheme.titleMedium,
                          ),
                          const SizedBox(height: AppSpacing.xxs),
                          Text(
                            'Sign in or create an account to manage your neighbourhood alerts and reports.',
                            style: theme.textTheme.bodyMedium?.copyWith(
                              color: colors.textMuted,
                            ),
                          ),
                          const SizedBox(height: AppSpacing.md),
                          FindoraButton(
                            label: 'Sign in or Create Account',
                            icon: Icons.login_outlined,
                            fullWidth: true,
                            onPressed: authController.signOut,
                          ),
                        ],
                      ),
                    ),
                  ),
                const SizedBox(height: AppSpacing.lg),
                const SectionHeader(
                  title: 'Trust Indicators',
                  subtitle: 'Community verification and safe return reputation.',
                ),
                const SizedBox(height: AppSpacing.sm),
                _TrustIndicatorsCard(
                  trustController: trustController,
                  theme: theme,
                  colors: colors,
                ),
                const SizedBox(height: AppSpacing.lg),
                const SectionHeader(
                  title: 'My Reports & Saved Items',
                  subtitle: 'Manage your posts or organize bookmarked reports.',
                ),
                const SizedBox(height: AppSpacing.sm),
                Card(
                  child: Column(
                    children: [
                      ListTile(
                        leading: Icon(
                          Icons.assignment_outlined,
                          color: theme.colorScheme.primary,
                        ),
                        title: const Text('My reports'),
                        subtitle: Text(
                          '$activeOwnCount active · ${ownReports.length} total',
                        ),
                        trailing: const Icon(Icons.chevron_right),
                        onTap: () {
                          Navigator.of(context).pushNamed(AppRoutes.myReports);
                        },
                      ),
                      Divider(height: 1, color: colors.borderSubtle),
                      ListTile(
                        leading: Icon(
                          Icons.bookmarks_outlined,
                          color: theme.colorScheme.primary,
                        ),
                        title: const Text('Saved reports'),
                        subtitle: Text(
                          '$savedCount bookmarked ${savedCount == 1 ? 'item' : 'items'}',
                        ),
                        trailing: const Icon(Icons.chevron_right),
                        onTap: () {
                          Navigator.of(context).pushNamed(
                            AppRoutes.savedReports,
                          );
                        },
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: AppSpacing.lg),
                const SectionHeader(
                  title: 'Contact Preferences',
                  subtitle: 'Choose how neighbours reach you safely.',
                ),
                const SizedBox(height: AppSpacing.sm),
                Card(
                  child: Padding(
                    padding: const EdgeInsets.all(AppSpacing.md),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Preferred method',
                          style: theme.textTheme.labelLarge,
                        ),
                        const SizedBox(height: AppSpacing.xs),
                        Wrap(
                          spacing: AppSpacing.xs,
                          runSpacing: AppSpacing.xs,
                          children: ContactPreference.values.map((pref) {
                            return ChoiceChip(
                              avatar: Icon(pref.icon, size: 16),
                              label: Text(pref.label),
                              selected:
                                  preferencesController.defaultContactPreference ==
                                      pref,
                              onSelected: (_) {
                                preferencesController
                                    .setDefaultContactPreference(pref);
                              },
                            );
                          }).toList(),
                        ),
                        const Divider(height: AppSpacing.lg),
                        SwitchListTile(
                          contentPadding: EdgeInsets.zero,
                          value: preferencesController.hidePrivateContactDetails,
                          onChanged:
                              preferencesController.setHidePrivateContactDetails,
                          title: const Text('Hide phone & email publicly'),
                          subtitle: const Text(
                            'Route first contact through secure Findora chat',
                          ),
                        ),
                        SwitchListTile(
                          contentPadding: EdgeInsets.zero,
                          value: preferencesController.allowNeighbourMessages,
                          onChanged:
                              preferencesController.setAllowNeighbourMessages,
                          title: const Text('Allow neighbour messages'),
                          subtitle: const Text(
                            'Receive in-app inquiries on open reports',
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: AppSpacing.lg),
                const SectionHeader(
                  title: 'Location Settings',
                  subtitle: 'Control your neighbourhood circle and privacy zone.',
                ),
                const SizedBox(height: AppSpacing.sm),
                Card(
                  child: Padding(
                    padding: const EdgeInsets.all(AppSpacing.md),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Home neighbourhood',
                          style: theme.textTheme.labelLarge,
                        ),
                        const SizedBox(height: AppSpacing.xs),
                        Wrap(
                          spacing: AppSpacing.xs,
                          runSpacing: AppSpacing.xs,
                          children: _neighbourhoodOptions.map((area) {
                            return ChoiceChip(
                              label: Text(area),
                              selected:
                                  preferencesController.neighbourhood == area,
                              onSelected: (_) {
                                preferencesController.setNeighbourhood(area);
                              },
                            );
                          }).toList(),
                        ),
                        const SizedBox(height: AppSpacing.md),
                        Text(
                          'Alert radius',
                          style: theme.textTheme.labelLarge,
                        ),
                        const SizedBox(height: AppSpacing.xs),
                        Wrap(
                          spacing: AppSpacing.xs,
                          runSpacing: AppSpacing.xs,
                          children: _radiusOptions.map((radius) {
                            return ChoiceChip(
                              label: Text('${radius.toStringAsFixed(1)} km'),
                              selected:
                                  preferencesController.alertRadiusKm == radius,
                              onSelected: (_) {
                                preferencesController.setAlertRadiusKm(radius);
                              },
                            );
                          }).toList(),
                        ),
                        const Divider(height: AppSpacing.lg),
                        SwitchListTile(
                          contentPadding: EdgeInsets.zero,
                          value: preferencesController.defaultPrivacyMode ==
                              LocationPrivacyMode.approximateZone,
                          onChanged: (approx) {
                            preferencesController.setDefaultPrivacyMode(
                              approx
                                  ? LocationPrivacyMode.approximateZone
                                  : LocationPrivacyMode.exactLandmark,
                            );
                          },
                          title: const Text('Default ~250 m privacy zone'),
                          subtitle: const Text(
                            'Blur exact coordinates on new reports',
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: AppSpacing.lg),
                const SectionHeader(
                  title: 'Account Settings & Appearance',
                  subtitle: 'Theme, alert preferences, and onboarding guide.',
                ),
                const SizedBox(height: AppSpacing.sm),
                SizedBox(
                  width: double.infinity,
                  child: SegmentedButton<ThemeMode>(
                    segments: const [
                      ButtonSegment(
                        value: ThemeMode.system,
                        label: Text('System'),
                        icon: Icon(Icons.brightness_auto_outlined),
                      ),
                      ButtonSegment(
                        value: ThemeMode.light,
                        label: Text('Light'),
                        icon: Icon(Icons.light_mode_outlined),
                      ),
                      ButtonSegment(
                        value: ThemeMode.dark,
                        label: Text('Dark'),
                        icon: Icon(Icons.dark_mode_outlined),
                      ),
                    ],
                    selected: <ThemeMode>{themeMode},
                    onSelectionChanged: (selected) {
                      onThemeModeChanged(selected.first);
                    },
                  ),
                ),
                const SizedBox(height: AppSpacing.sm),
                Card(
                  child: Column(
                    children: [
                      SwitchListTile(
                        value: preferencesController.matchAlertsEnabled,
                        onChanged: preferencesController.setMatchAlertsEnabled,
                        title: const Text('Smart match alerts'),
                        subtitle: const Text(
                          'Notify when Lost & Found items match closely',
                        ),
                      ),
                      Divider(height: 1, color: colors.borderSubtle),
                      SwitchListTile(
                        value: preferencesController.emailDigestEnabled,
                        onChanged: preferencesController.setEmailDigestEnabled,
                        title: const Text('Weekly neighbourhood summary'),
                        subtitle: const Text(
                          'Email digest of nearby found items & reunions',
                        ),
                      ),
                      Divider(height: 1, color: colors.borderSubtle),
                      ListTile(
                        leading: Icon(
                          Icons.auto_stories_outlined,
                          color: theme.colorScheme.primary,
                        ),
                        title: const Text('How Findora works'),
                        subtitle: const Text('Replay the 4-step neighbourhood tour'),
                        trailing: const Icon(Icons.chevron_right),
                        onTap: () {
                          Navigator.of(context).pushNamed(AppRoutes.onboarding);
                        },
                      ),
                      Divider(height: 1, color: colors.borderSubtle),
                      ListTile(
                        leading: Icon(
                          Icons.admin_panel_settings_outlined,
                          color: theme.colorScheme.primary,
                        ),
                        title: const Text('Admin Dashboard'),
                        subtitle: const Text(
                          'Manage users, reports, flags, categories, and zones',
                        ),
                        trailing: const Icon(Icons.chevron_right),
                        onTap: () {
                          Navigator.of(context)
                              .pushNamed(AppRoutes.adminDashboard);
                        },
                      ),
                    ],
                  ),
                ),
                if (user != null) ...[
                  const SizedBox(height: AppSpacing.xl),
                  const SectionHeader(
                    title: 'Account Session',
                    subtitle: 'Sign out of Findora on this device.',
                  ),
                  const SizedBox(height: AppSpacing.sm),
                  FindoraButton(
                    label: 'Log out',
                    icon: Icons.logout_outlined,
                    variant: FindoraButtonVariant.secondary,
                    fullWidth: true,
                    onPressed: () => _confirmLogout(context),
                  ),
                ],
                const SizedBox(height: AppSpacing.xl),
              ],
            ),
          ),
        );
      },
    );
  }

  Future<void> _confirmLogout(BuildContext context) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Log out of Findora?'),
        content: const Text(
          'You will need to sign in again to post reports or manage alerts.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () => Navigator.of(dialogContext).pop(true),
            child: const Text('Log out'),
          ),
        ],
      ),
    );

    if (confirmed == true) {
      authController.signOut();
    }
  }
}

class _TrustIndicatorsCard extends StatelessWidget {
  const _TrustIndicatorsCard({
    required this.trustController,
    required this.theme,
    required this.colors,
  });

  final TrustController trustController;
  final ThemeData theme;
  final AppColors colors;

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.md),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(AppSpacing.sm),
                  decoration: BoxDecoration(
                    color: colors.foundContainer,
                    borderRadius: BorderRadius.circular(AppRadius.md),
                  ),
                  child: Icon(
                    Icons.verified_user_outlined,
                    color: colors.found,
                    size: AppSizes.iconMd,
                  ),
                ),
                const SizedBox(width: AppSpacing.sm),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Trust score: ${trustController.trustScore}/100',
                        style: theme.textTheme.titleMedium,
                      ),
                      Text(
                        '${trustController.verifiedReturns} verified returns · ${trustController.helpfulPosts} helpful reports',
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: colors.textMuted,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: AppSpacing.sm),
            Wrap(
              spacing: AppSpacing.xs,
              runSpacing: AppSpacing.xs,
              children: trustController.badges.map((badge) {
                return Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: AppSpacing.sm,
                    vertical: 4,
                  ),
                  decoration: BoxDecoration(
                    color: colors.trustTint,
                    borderRadius: BorderRadius.circular(AppRadius.pill),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(
                        Icons.verified_outlined,
                        size: 14,
                        color: theme.colorScheme.primary,
                      ),
                      const SizedBox(width: 4),
                      Text(badge, style: theme.textTheme.labelSmall),
                    ],
                  ),
                );
              }).toList(),
            ),
          ],
        ),
      ),
    );
  }
}

class _SignedInProfileCard extends StatelessWidget {
  const _SignedInProfileCard({
    required this.user,
    required this.neighbourhood,
    required this.radiusKm,
  });

  final AuthUser user;
  final String neighbourhood;
  final double radiusKm;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = AppColors.of(context);
    final initial = user.displayName.trim().isNotEmpty
        ? user.displayName.trim()[0].toUpperCase()
        : 'N';

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.md),
        child: Row(
          children: [
            CircleAvatar(
              radius: 26,
              backgroundColor: theme.colorScheme.primaryContainer,
              child: Text(
                initial,
                style: theme.textTheme.titleLarge?.copyWith(
                  color: theme.colorScheme.onPrimaryContainer,
                ),
              ),
            ),
            const SizedBox(width: AppSpacing.md),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(user.displayName, style: theme.textTheme.titleMedium),
                  const SizedBox(height: 2),
                  Text(
                    user.email,
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: colors.textMuted,
                    ),
                  ),
                  const SizedBox(height: AppSpacing.xs),
                  Wrap(
                    spacing: AppSpacing.xs,
                    runSpacing: AppSpacing.xxs,
                    children: [
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: AppSpacing.xs,
                          vertical: 2,
                        ),
                        decoration: BoxDecoration(
                          color: colors.trustTint,
                          borderRadius: BorderRadius.circular(AppRadius.pill),
                        ),
                        child: Text(
                          '$neighbourhood · ${radiusKm.toStringAsFixed(1)} km',
                          style: theme.textTheme.labelSmall?.copyWith(
                            color: theme.colorScheme.primary,
                          ),
                        ),
                      ),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: AppSpacing.xs,
                          vertical: 2,
                        ),
                        decoration: BoxDecoration(
                          color: theme.colorScheme.secondaryContainer,
                          borderRadius: BorderRadius.circular(AppRadius.pill),
                        ),
                        child: Text(
                          user.provider == AuthProviderType.google
                              ? 'Google account'
                              : 'Email account',
                          style: theme.textTheme.labelSmall?.copyWith(
                            color: theme.colorScheme.onSecondaryContainer,
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
