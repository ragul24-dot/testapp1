import 'package:material_ui/material_ui.dart';

import '../core/routing/app_router.dart';
import '../core/routing/app_routes.dart';
import '../core/theme/app_theme.dart';
import '../features/auth/application/auth_controller.dart';
import '../features/items/data/sample_items.dart';
import '../features/items/domain/item_model.dart';
import '../features/onboarding/application/onboarding_controller.dart';

/// Root Findora application widget configuring themes, routing, onboarding, and auth state.
class FindoraApp extends StatefulWidget {
  const FindoraApp({
    super.key,
    this.authController,
    this.onboardingController,
  });

  final AuthController? authController;
  final OnboardingController? onboardingController;

  @override
  State<FindoraApp> createState() => _FindoraAppState();
}

class _FindoraAppState extends State<FindoraApp> {
  late final AuthController _authController;
  late final bool _ownsAuthController;
  late final OnboardingController _onboardingController;
  late final bool _ownsOnboardingController;
  ThemeMode _themeMode = ThemeMode.system;
  final List<ItemReport> _items = List<ItemReport>.from(sampleNeighbourhoodItems);

  @override
  void initState() {
    super.initState();
    _ownsAuthController = widget.authController == null;
    _authController = widget.authController ?? AuthController();
    _ownsOnboardingController = widget.onboardingController == null;
    _onboardingController =
        widget.onboardingController ?? OnboardingController();
  }

  @override
  void dispose() {
    if (_ownsAuthController) {
      _authController.dispose();
    }
    if (_ownsOnboardingController) {
      _onboardingController.dispose();
    }
    super.dispose();
  }

  void _handleThemeChanged(ThemeMode mode) {
    setState(() => _themeMode = mode);
  }

  void _handleReportSubmitted(ItemReport item) {
    setState(() => _items.insert(0, item));
  }

  void _handleItemUpdated(ItemReport updated) {
    setState(() {
      final index = _items.indexWhere((item) => item.id == updated.id);
      if (index != -1) {
        _items[index] = updated;
      }
    });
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
        onboardingController: _onboardingController,
        authController: _authController,
        themeMode: _themeMode,
        onThemeModeChanged: _handleThemeChanged,
        items: _items,
        onReportSubmitted: _handleReportSubmitted,
        onItemUpdated: _handleItemUpdated,
      ),
    );
  }
}
