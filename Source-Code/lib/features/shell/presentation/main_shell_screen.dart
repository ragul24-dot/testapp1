import 'package:material_ui/material_ui.dart';

import '../../../core/responsive/breakpoints.dart';
import '../../../core/responsive/responsive_layout.dart';
import '../../../core/widgets/brand_logo.dart';
import '../../activity/presentation/activity_screen.dart';
import '../../auth/application/auth_controller.dart';
import '../../items/domain/item_model.dart';
import '../../items/presentation/explore_screen.dart';
import '../../profile/presentation/profile_screen.dart';
import '../../report/presentation/report_item_screen.dart';

/// Top-level adaptive shell connecting Findora's primary mobile-first tabs.
class MainShellScreen extends StatefulWidget {
  const MainShellScreen({
    super.key,
    required this.authController,
    required this.themeMode,
    required this.onThemeModeChanged,
    required this.items,
    required this.onReportSubmitted,
  });

  final AuthController authController;
  final ThemeMode themeMode;
  final ValueChanged<ThemeMode> onThemeModeChanged;
  final List<ItemReport> items;
  final ValueChanged<ItemReport> onReportSubmitted;

  @override
  State<MainShellScreen> createState() => _MainShellScreenState();
}

class _MainShellScreenState extends State<MainShellScreen> {
  int _selectedIndex = 0;
  ReportType _reportInitialType = ReportType.lost;

  static const List<AdaptiveDestination> _destinations = [
    AdaptiveDestination(
      label: 'Nearby',
      icon: Icons.explore_outlined,
      selectedIcon: Icons.explore,
    ),
    AdaptiveDestination(
      label: 'Report',
      icon: Icons.add_circle_outline,
      selectedIcon: Icons.add_circle,
    ),
    AdaptiveDestination(
      label: 'Updates',
      icon: Icons.notifications_outlined,
      selectedIcon: Icons.notifications,
    ),
    AdaptiveDestination(
      label: 'Profile',
      icon: Icons.person_outline,
      selectedIcon: Icons.person,
    ),
  ];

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
    final neighbourhood = user?.neighbourhood ?? 'Maple Grove';
    final reporterName = user?.displayName ?? 'Neighbour';

    return ResponsiveScaffold(
      destinations: _destinations,
      selectedIndex: _selectedIndex,
      onDestinationSelected: _selectTab,
      appBar: AppBar(
        title: const FindoraWordmark(showTagline: true),
        actions: [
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
          ExploreScreen(
            items: widget.items,
            neighbourhood: neighbourhood,
            onReportLostTap: () => _openReportTab(ReportType.lost),
            onReportFoundTap: () => _openReportTab(ReportType.found),
            onViewUpdatesTap: () => _selectTab(2),
          ),
          ReportItemScreen(
            initialReportType: _reportInitialType,
            neighbourhood: neighbourhood,
            reporterName: reporterName,
            onReportSubmitted: (item) {
              widget.onReportSubmitted(item);
              _selectTab(0);
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(content: Text('Posted "${item.title}" to Nearby.')),
              );
            },
          ),
          ActivityScreen(
            items: widget.items,
            onBrowseNearby: () => _selectTab(0),
          ),
          ProfileScreen(
            authController: widget.authController,
            themeMode: widget.themeMode,
            onThemeModeChanged: widget.onThemeModeChanged,
          ),
        ],
      ),
    );
  }
}
