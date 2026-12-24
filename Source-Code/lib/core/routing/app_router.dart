import 'package:material_ui/material_ui.dart';

import '../../core/theme/app_spacing.dart';
import '../../features/items/domain/item_model.dart';
import '../../features/items/presentation/item_detail_screen.dart';
import '../../features/report/presentation/report_item_screen.dart';
import '../../features/shell/presentation/main_shell_screen.dart';
import 'app_routes.dart';

/// Centralized route generator for Findora navigation.
abstract final class AppRouter {
  static Route<dynamic> onGenerateRoute(
    RouteSettings settings, {
    required ThemeMode themeMode,
    required ValueChanged<ThemeMode> onThemeModeChanged,
    required List<ItemReport> items,
    required ValueChanged<ItemReport> onReportSubmitted,
  }) {
    switch (settings.name) {
      case AppRoutes.home:
        return MaterialPageRoute<void>(
          settings: settings,
          builder: (_) => MainShellScreen(
            themeMode: themeMode,
            onThemeModeChanged: onThemeModeChanged,
            items: items,
            onReportSubmitted: onReportSubmitted,
          ),
        );

      case AppRoutes.report:
        return MaterialPageRoute<void>(
          settings: settings,
          builder: (_) => Scaffold(
            appBar: AppBar(title: const Text('Report an Item')),
            body: SafeArea(
              child: ReportItemScreen(
                onReportSubmitted: (item) {
                  onReportSubmitted(item);
                },
              ),
            ),
          ),
        );

      case AppRoutes.itemDetail:
        final args = settings.arguments;
        if (args is ItemDetailArgs) {
          return MaterialPageRoute<void>(
            settings: settings,
            builder: (_) => ItemDetailScreen(item: args.item),
          );
        }
        return _notFoundRoute(settings);

      default:
        return _notFoundRoute(settings);
    }
  }

  static MaterialPageRoute<void> _notFoundRoute(RouteSettings settings) {
    return MaterialPageRoute<void>(
      settings: settings,
      builder: (context) => Scaffold(
        appBar: AppBar(title: const Text('Page not found')),
        body: Center(
          child: Padding(
            padding: const EdgeInsets.all(AppSpacing.lg),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Icon(Icons.explore_off_outlined, size: 48),
                const SizedBox(height: AppSpacing.md),
                Text(
                  'Route "${settings.name ?? ''}" could not be found.',
                  textAlign: TextAlign.center,
                  style: Theme.of(context).textTheme.bodyLarge,
                ),
                const SizedBox(height: AppSpacing.md),
                FilledButton(
                  onPressed: () => Navigator.of(context).pushNamedAndRemoveUntil(
                    AppRoutes.home,
                    (route) => false,
                  ),
                  child: const Text('Back to Nearby'),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
