import 'package:material_ui/material_ui.dart';

import '../core/config/app_config.dart';
import '../core/routing/app_router.dart';
import '../core/routing/app_routes.dart';
import '../core/theme/app_theme.dart';
import '../features/auth/application/auth_controller.dart';
import '../features/items/data/sample_items.dart';
import '../features/items/domain/feed_filter.dart';
import '../features/items/domain/item_model.dart';
import '../features/messaging/application/messaging_controller.dart';
import '../features/notifications/application/notifications_controller.dart';
import '../features/onboarding/application/onboarding_controller.dart';
import '../features/admin/application/admin_controller.dart';
import '../features/profile/application/user_preferences_controller.dart';
import '../features/saved/application/saved_reports_controller.dart';
import '../features/verification/application/trust_controller.dart';

/// Root Findora application widget configuring themes, routing, onboarding,
/// auth, messaging, notifications, saved reports, preferences, and trust state.
class FindoraApp extends StatefulWidget {
  const FindoraApp({
    super.key,
    this.config = const AppConfig(),
    this.authController,
    this.onboardingController,
    this.messagingController,
    this.notificationsController,
    this.savedReportsController,
    this.preferencesController,
    this.trustController,
    this.adminController,
  });

  final AppConfig config;
  final AuthController? authController;
  final OnboardingController? onboardingController;
  final MessagingController? messagingController;
  final NotificationsController? notificationsController;
  final SavedReportsController? savedReportsController;
  final UserPreferencesController? preferencesController;
  final TrustController? trustController;
  final AdminController? adminController;

  @override
  State<FindoraApp> createState() => _FindoraAppState();
}

class _FindoraAppState extends State<FindoraApp> {
  late final AuthController _authController;
  late final bool _ownsAuthController;
  late final OnboardingController _onboardingController;
  late final bool _ownsOnboardingController;
  late final MessagingController _messagingController;
  late final bool _ownsMessagingController;
  late final NotificationsController _notificationsController;
  late final bool _ownsNotificationsController;
  late final SavedReportsController _savedReportsController;
  late final bool _ownsSavedReportsController;
  late final UserPreferencesController _preferencesController;
  late final bool _ownsPreferencesController;
  late final TrustController _trustController;
  late final bool _ownsTrustController;
  late final AdminController _adminController;
  late final bool _ownsAdminController;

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
    _ownsMessagingController = widget.messagingController == null;
    _messagingController = widget.messagingController ?? MessagingController();
    _ownsNotificationsController = widget.notificationsController == null;
    _notificationsController =
        widget.notificationsController ?? NotificationsController();
    _ownsSavedReportsController = widget.savedReportsController == null;
    _savedReportsController =
        widget.savedReportsController ?? SavedReportsController();
    _ownsPreferencesController = widget.preferencesController == null;
    _preferencesController =
        widget.preferencesController ?? UserPreferencesController();
    _ownsTrustController = widget.trustController == null;
    _trustController = widget.trustController ?? TrustController();
    _ownsAdminController = widget.adminController == null;
    _adminController = widget.adminController ?? AdminController();
  }

  @override
  void dispose() {
    if (_ownsAuthController) _authController.dispose();
    if (_ownsOnboardingController) _onboardingController.dispose();
    if (_ownsMessagingController) _messagingController.dispose();
    if (_ownsNotificationsController) _notificationsController.dispose();
    if (_ownsSavedReportsController) _savedReportsController.dispose();
    if (_ownsPreferencesController) _preferencesController.dispose();
    if (_ownsTrustController) _trustController.dispose();
    if (_ownsAdminController) _adminController.dispose();
    super.dispose();
  }

  void _handleThemeChanged(ThemeMode mode) {
    setState(() => _themeMode = mode);
  }

  void _handleReportSubmitted(ItemReport item) {
    setState(() => _items.insert(0, item));
    _trustController.incrementHelpfulPosts();
    _notificationsController.notifyReportPublished(item, _items);
  }

  void _handleItemUpdated(ItemReport updated) {
    setState(() {
      final index = _items.indexWhere((item) => item.id == updated.id);
      if (index != -1) {
        _items[index] = updated;
      }
    });
    _messagingController.syncItemStatus(updated);
    if (updated.status == ReportStatus.reunited) {
      _notificationsController.notifyReportResolved(updated);
    }
  }

  void _handleItemDeleted(String itemId) {
    setState(() {
      _items.removeWhere((item) => item.id == itemId);
    });
    _savedReportsController.removeSaved(itemId);
  }

  void _handleSaveSearch(FeedFilter filter) {
    final parts = <String>[
      if (filter.keyword.trim().isNotEmpty) '"${filter.keyword.trim()}"',
      if (filter.category != ItemCategory.all) filter.category.label,
      if (filter.locationQuery.trim().isNotEmpty) filter.locationQuery.trim(),
    ];
    final label = parts.isEmpty ? 'All nearby reports' : parts.join(' · ');
    _notificationsController.addSavedSearch(
      label: label,
      keyword: filter.keyword,
      category: filter.category,
      neighbourhood: filter.locationQuery,
    );
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: widget.config.appName,
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light,
      darkTheme: AppTheme.dark,
      themeMode: _themeMode,
      initialRoute: AppRoutes.home,
      onGenerateRoute: (settings) => AppRouter.onGenerateRoute(
        settings,
        onboardingController: _onboardingController,
        authController: _authController,
        messagingController: _messagingController,
        notificationsController: _notificationsController,
        savedReportsController: _savedReportsController,
        preferencesController: _preferencesController,
        trustController: _trustController,
        adminController: _adminController,
        themeMode: _themeMode,
        onThemeModeChanged: _handleThemeChanged,
        items: _items,
        onReportSubmitted: _handleReportSubmitted,
        onItemUpdated: _handleItemUpdated,
        onItemDeleted: _handleItemDeleted,
        onSaveSearch: _handleSaveSearch,
      ),
    );
  }
}
