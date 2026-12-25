import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/responsive/breakpoints.dart';
import '../../../core/responsive/responsive_layout.dart';
import '../../../core/routing/app_routes.dart';
import '../../../core/widgets/brand_logo.dart';
import '../../activity/presentation/activity_screen.dart';
import '../../auth/application/auth_controller.dart';
import '../../items/domain/feed_filter.dart';
import '../../items/domain/item_model.dart';
import '../../items/presentation/explore_screen.dart';
import '../../messaging/application/messaging_controller.dart';
import '../../messaging/presentation/messages_inbox_screen.dart';
import '../../notifications/application/notifications_controller.dart';
import '../../profile/application/user_preferences_controller.dart';
import '../../profile/presentation/profile_screen.dart';
import '../../report/presentation/report_item_screen.dart';
import '../../saved/application/saved_reports_controller.dart';
import '../../verification/application/trust_controller.dart';

/// Top-level adaptive shell connecting Findora's primary mobile-first tabs.
class MainShellScreen extends StatefulWidget {
  const MainShellScreen({
    super.key,
    required this.authController,
    required this.messagingController,
    required this.notificationsController,
    required this.savedReportsController,
    required this.preferencesController,
    required this.trustController,
    required this.themeMode,
    required this.onThemeModeChanged,
    required this.items,
    required this.onReportSubmitted,
    required this.onSaveSearch,
  });

  final AuthController authController;
  final MessagingController messagingController;
  final NotificationsController notificationsController;
  final SavedReportsController savedReportsController;
  final UserPreferencesController preferencesController;
  final TrustController trustController;
  final ThemeMode themeMode;
  final ValueChanged<ThemeMode> onThemeModeChanged;
  final List<ItemReport> items;
  final ValueChanged<ItemReport> onReportSubmitted;
  final ValueChanged<FeedFilter> onSaveSearch;

  @override
  State<MainShellScreen> createState() => _MainShellScreenState();
}

class _MainShellScreenState extends State<MainShellScreen> {
  int _selectedIndex = 0;
  ReportType _reportInitialType = ReportType.lost;

  void _selectTab(int index) {
    setState(() => _selectedIndex = index);
  }

  void _openReportTab(ReportType type) {
    setState(() {
      _reportInitialType = type;
      _selectedIndex = 1;
    });
  }

  @override
  Widget build(BuildContext context) {
    final isCompact = AppBreakpoints.isCompact(context);
    final user = widget.authController.currentUser;
    final reporterName = user?.displayName ?? 'Neighbour';

    return ListenableBuilder(
      listenable: Listenable.merge([
        widget.messagingController,
        widget.notificationsController,
        widget.savedReportsController,
        widget.preferencesController,
        widget.trustController,
      ]),
      builder: (context, _) {
        final neighbourhood = widget.preferencesController.neighbourhood;
        final destinations = [
          const AdaptiveDestination(
            label: 'Nearby',
            icon: Icons.explore_outlined,
            selectedIcon: Icons.explore,
          ),
          const AdaptiveDestination(
            label: 'Report',
            icon: Icons.add_circle_outline,
            selectedIcon: Icons.add_circle,
          ),
          AdaptiveDestination(
            label: 'Messages',
            icon: Icons.chat_bubble_outline,
            selectedIcon: Icons.chat_bubble,
            badgeCount: widget.messagingController.totalUnreadCount,
          ),
          AdaptiveDestination(
            label: 'Updates',
            icon: Icons.notifications_outlined,
            selectedIcon: Icons.notifications,
            badgeCount: widget.notificationsController.unreadCount,
          ),
          const AdaptiveDestination(
            label: 'Profile',
            icon: Icons.person_outline,
            selectedIcon: Icons.person,
          ),
        ];

        final tabs = <Widget>[
          ExploreScreen(
            items: widget.items,
            neighbourhood: neighbourhood,
            savedReportsController: widget.savedReportsController,
            onReportLostTap: () => _openReportTab(ReportType.lost),
            onReportFoundTap: () => _openReportTab(ReportType.found),
            onViewUpdatesTap: () => _selectTab(3),
            onSaveSearchTap: (filter) {
              widget.onSaveSearch(filter);
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(
                  content: Text(
                    'Search saved! You will get alerts for new matches.',
                  ),
                ),
              );
            },
          ),
          ReportItemScreen(
            initialReportType: _reportInitialType,
            neighbourhood: neighbourhood,
            reporterName: reporterName,
            defaultContactPreference:
                widget.preferencesController.defaultContactPreference,
            defaultPrivacyMode:
                widget.preferencesController.defaultPrivacyMode,
            onReportSubmitted: (item) {
              widget.onReportSubmitted(item);
              _selectTab(0);
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(content: Text('Posted "${item.title}" to Nearby.')),
              );
            },
          ),
          MessagesInboxScreen(
            messagingController: widget.messagingController,
            currentUserName: reporterName,
            onBrowseNearby: () => _selectTab(0),
          ),
          ActivityScreen(
            notificationsController: widget.notificationsController,
            items: widget.items,
            onBrowseNearby: () => _selectTab(0),
            onOpenMessages: (conversationId) {
              if (conversationId != null) {
                widget.messagingController.markAsRead(conversationId);
                Navigator.of(context).pushNamed(
                  AppRoutes.chatThread,
                  arguments: ChatThreadArgs(conversationId: conversationId),
                );
              } else {
                _selectTab(2);
              }
            },
          ),
          ProfileScreen(
            authController: widget.authController,
            savedReportsController: widget.savedReportsController,
            preferencesController: widget.preferencesController,
            trustController: widget.trustController,
            items: widget.items,
            themeMode: widget.themeMode,
            onThemeModeChanged: widget.onThemeModeChanged,
          ),
        ];

        return CallbackShortcuts(
          bindings: <ShortcutActivator, VoidCallback>{
            const SingleActivator(LogicalKeyboardKey.digit1, alt: true): () =>
                _selectTab(0),
            const SingleActivator(LogicalKeyboardKey.digit2, alt: true): () =>
                _selectTab(1),
            const SingleActivator(LogicalKeyboardKey.digit3, alt: true): () =>
                _selectTab(2),
            const SingleActivator(LogicalKeyboardKey.digit4, alt: true): () =>
                _selectTab(3),
            const SingleActivator(LogicalKeyboardKey.digit5, alt: true): () =>
                _selectTab(4),
          },
          child: Focus(
            autofocus: true,
            child: FocusTraversalGroup(
              policy: OrderedTraversalPolicy(),
              child: ResponsiveScaffold(
              destinations: destinations,
              selectedIndex: _selectedIndex,
              onDestinationSelected: _selectTab,
              appBar: AppBar(
                title: const FindoraWordmark(showTagline: true),
                actions: [
                  IconButton(
                    tooltip: 'Saved reports',
                    onPressed: () {
                      Navigator.of(context).pushNamed(AppRoutes.savedReports);
                    },
                    icon: widget.savedReportsController.count > 0
                        ? Badge.count(
                            count: widget.savedReportsController.count,
                            child: const Icon(Icons.bookmarks_outlined),
                          )
                        : const Icon(Icons.bookmarks_outlined),
                  ),
                  if (!isCompact && _selectedIndex != 1)
                    Padding(
                      padding: const EdgeInsets.only(right: 16),
                      child: FilledButton.icon(
                        onPressed: () => _openReportTab(ReportType.lost),
                        icon: const Icon(Icons.add),
                        label: const Text('Report item'),
                      ),
                    ),
                ],
              ),
              floatingActionButton: isCompact && _selectedIndex == 0
                  ? FloatingActionButton.extended(
                      onPressed: () => _openReportTab(ReportType.lost),
                      icon: const Icon(Icons.add),
                      label: const Text('Report'),
                    )
                  : null,
              body: IndexedStack(
                index: _selectedIndex,
                children: [
                  for (var i = 0; i < tabs.length; i++)
                    ExcludeFocus(
                      excluding: i != _selectedIndex,
                      child: ExcludeSemantics(
                        excluding: i != _selectedIndex,
                        child: tabs[i],
                      ),
                    ),
                ],
              ),
            ),
          ),
        ),
      );
      },
    );
  }
}
