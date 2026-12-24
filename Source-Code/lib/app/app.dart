import 'package:material_ui/material_ui.dart';

import '../core/routing/app_router.dart';
import '../core/routing/app_routes.dart';
import '../core/theme/app_theme.dart';
import '../features/items/data/sample_items.dart';
import '../features/items/domain/item_model.dart';

/// Root Findora application widget configuring themes, routing, and starter state.
class FindoraApp extends StatefulWidget {
  const FindoraApp({super.key});

  @override
  State<FindoraApp> createState() => _FindoraAppState();
}

class _FindoraAppState extends State<FindoraApp> {
  ThemeMode _themeMode = ThemeMode.system;
  final List<ItemReport> _items = List<ItemReport>.from(sampleNeighbourhoodItems);

  void _handleThemeChanged(ThemeMode mode) {
    setState(() => _themeMode = mode);
  }

  void _handleReportSubmitted(ItemReport item) {
    setState(() => _items.insert(0, item));
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Findora',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light,
      darkTheme: AppTheme.dark,
      themeMode: _themeMode,
      initialRoute: AppRoutes.home,
      onGenerateRoute: (settings) => AppRouter.onGenerateRoute(
        settings,
        themeMode: _themeMode,
        onThemeModeChanged: _handleThemeChanged,
        items: _items,
        onReportSubmitted: _handleReportSubmitted,
      ),
    );
  }
}
