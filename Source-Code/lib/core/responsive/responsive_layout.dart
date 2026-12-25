import 'package:material_ui/material_ui.dart';

import '../theme/app_colors.dart';
import 'breakpoints.dart';

/// Exposes the current [ScreenSize] and [BoxConstraints] to responsive widgets.
class ResponsiveBuilder extends StatelessWidget {
  const ResponsiveBuilder({super.key, required this.builder});

  final Widget Function(
    BuildContext context,
    ScreenSize screenSize,
    BoxConstraints constraints,
  ) builder;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final size = AppBreakpoints.fromWidth(constraints.maxWidth);
        return builder(context, size, constraints);
      },
    );
  }
}

/// Centers content within a readable maximum width with adaptive padding.
class ResponsiveContainer extends StatelessWidget {
  const ResponsiveContainer({
    super.key,
    required this.child,
    this.maxWidth = AppBreakpoints.maxContentWidth,
    this.applyVerticalPadding = false,
  });

  final Widget child;
  final double maxWidth;
  final bool applyVerticalPadding;

  @override
  Widget build(BuildContext context) {
    final width = MediaQuery.sizeOf(context).width;
    final horizontal = AppBreakpoints.horizontalPadding(width);

    return Align(
      alignment: Alignment.topCenter,
      child: ConstrainedBox(
        constraints: BoxConstraints(maxWidth: maxWidth),
        child: Padding(
          padding: EdgeInsets.symmetric(
            horizontal: horizontal,
            vertical: applyVerticalPadding ? horizontal : 0,
          ),
          child: child,
        ),
      ),
    );
  }
}

/// Navigation item descriptor shared by bottom [NavigationBar] and [NavigationRail].
class AdaptiveDestination {
  const AdaptiveDestination({
    required this.label,
    required this.icon,
    required this.selectedIcon,
    this.badgeCount = 0,
  });

  final String label;
  final IconData icon;
  final IconData selectedIcon;
  final int badgeCount;
}

/// Mobile-first adaptive navigation shell:
/// bottom bar on compact screens, navigation rail on medium/expanded screens.
class ResponsiveScaffold extends StatelessWidget {
  const ResponsiveScaffold({
    super.key,
    required this.destinations,
    required this.selectedIndex,
    required this.onDestinationSelected,
    required this.body,
    this.appBar,
    this.floatingActionButton,
  });

  final List<AdaptiveDestination> destinations;
  final int selectedIndex;
  final ValueChanged<int> onDestinationSelected;
  final Widget body;
  final PreferredSizeWidget? appBar;
  final Widget? floatingActionButton;

  @override
  Widget build(BuildContext context) {
    final screenSize = AppBreakpoints.of(context);
    final colors = AppColors.of(context);

    if (screenSize == ScreenSize.compact) {
      return Scaffold(
        appBar: appBar,
        body: SafeArea(child: body),
        floatingActionButton: floatingActionButton,
        bottomNavigationBar: Semantics(
          container: true,
          label: 'Primary navigation',
          child: NavigationBar(
            selectedIndex: selectedIndex,
            onDestinationSelected: onDestinationSelected,
            destinations: destinations
                .map(
                  (item) => NavigationDestination(
                    tooltip: item.label,
                    icon: item.badgeCount > 0
                        ? Badge.count(
                            count: item.badgeCount,
                            child: Icon(item.icon),
                          )
                        : Icon(item.icon),
                    selectedIcon: item.badgeCount > 0
                        ? Badge.count(
                            count: item.badgeCount,
                            child: Icon(item.selectedIcon),
                          )
                        : Icon(item.selectedIcon),
                    label: item.label,
                  ),
                )
                .toList(),
          ),
        ),
      );
    }

    return Scaffold(
      appBar: appBar,
      floatingActionButton: floatingActionButton,
      body: SafeArea(
        child: Row(
          children: [
            Semantics(
              container: true,
              label: 'Primary navigation',
              child: NavigationRail(
                selectedIndex: selectedIndex,
                onDestinationSelected: onDestinationSelected,
                extended: screenSize == ScreenSize.expanded,
                minWidth: 72,
                minExtendedWidth: 216,
                labelType: screenSize == ScreenSize.expanded
                    ? NavigationRailLabelType.none
                    : NavigationRailLabelType.all,
                destinations: destinations
                    .map(
                      (item) => NavigationRailDestination(
                        icon: item.badgeCount > 0
                            ? Badge.count(
                                count: item.badgeCount,
                                child: Icon(item.icon),
                              )
                            : Icon(item.icon),
                        selectedIcon: item.badgeCount > 0
                            ? Badge.count(
                                count: item.badgeCount,
                                child: Icon(item.selectedIcon),
                              )
                            : Icon(item.selectedIcon),
                        label: Text(item.label),
                      ),
                    )
                    .toList(),
              ),
            ),
            VerticalDivider(width: 1, thickness: 1, color: colors.borderSubtle),
            Expanded(child: body),
          ],
        ),
      ),
    );
  }
}
