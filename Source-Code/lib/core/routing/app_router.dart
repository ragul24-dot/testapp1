import 'package:material_ui/material_ui.dart';

import '../../core/theme/app_spacing.dart';
import '../../features/auth/application/auth_controller.dart';
import '../../features/auth/presentation/login_screen.dart';
import '../../features/auth/presentation/password_reset_screen.dart';
import '../../features/auth/presentation/sign_up_screen.dart';
import '../../features/items/domain/feed_filter.dart';
import '../../features/items/domain/item_model.dart';
import '../../features/items/presentation/item_detail_screen.dart';
import '../../features/matching/presentation/matches_screen.dart';
import '../../features/messaging/application/messaging_controller.dart';
import '../../features/messaging/presentation/chat_thread_screen.dart';
import '../../features/notifications/application/notifications_controller.dart';
import '../../features/admin/application/admin_controller.dart';
import '../../features/admin/presentation/admin_dashboard_screen.dart';
import '../../features/onboarding/application/onboarding_controller.dart';
import '../../features/onboarding/presentation/onboarding_screen.dart';
import '../../features/profile/application/user_preferences_controller.dart';
import '../../features/report/presentation/my_reports_screen.dart';
import '../../features/report/presentation/report_item_screen.dart';
import '../../features/saved/application/saved_reports_controller.dart';
import '../../features/saved/presentation/saved_reports_screen.dart';
import '../../features/shell/presentation/main_shell_screen.dart';
import '../../features/verification/application/trust_controller.dart';
import 'app_routes.dart';

/// Centralized route generator for Findora onboarding, auth, and app screens.
abstract final class AppRouter {
  static Route<dynamic> onGenerateRoute(
    RouteSettings settings, {
    required OnboardingController onboardingController,
    required AuthController authController,
    required MessagingController messagingController,
    required NotificationsController notificationsController,
    required SavedReportsController savedReportsController,
    required UserPreferencesController preferencesController,
    required TrustController trustController,
    required AdminController adminController,
    required ThemeMode themeMode,
    required ValueChanged<ThemeMode> onThemeModeChanged,
    required List<ItemReport> items,
    required ValueChanged<ItemReport> onReportSubmitted,
    required ValueChanged<ItemReport> onItemUpdated,
    required ValueChanged<String> onItemDeleted,
    required ValueChanged<FeedFilter> onSaveSearch,
  }) {
    final currentUserName = authController.currentUser?.displayName ?? 'You';

    switch (settings.name) {
      case AppRoutes.home:
        return MaterialPageRoute<void>(
          settings: settings,
          builder: (_) => ListenableBuilder(
            listenable: Listenable.merge([
              onboardingController,
              authController,
            ]),
            builder: (context, _) {
              if (!onboardingController.hasCompleted) {
                return OnboardingScreen(
                  onFinished: onboardingController.complete,
                );
              }
              if (!authController.isAuthenticated && !authController.isGuest) {
                return LoginScreen(authController: authController);
              }
              return MainShellScreen(
                authController: authController,
                messagingController: messagingController,
                notificationsController: notificationsController,
                savedReportsController: savedReportsController,
                preferencesController: preferencesController,
                trustController: trustController,
                themeMode: themeMode,
                onThemeModeChanged: onThemeModeChanged,
                items: items,
                onReportSubmitted: onReportSubmitted,
                onSaveSearch: onSaveSearch,
              );
            },
          ),
        );

      case AppRoutes.onboarding:
        return MaterialPageRoute<void>(
          settings: settings,
          builder: (context) => OnboardingScreen(
            onFinished: () {
              onboardingController.complete();
              if (Navigator.of(context).canPop()) {
                Navigator.of(context).pop();
              }
            },
          ),
        );

      case AppRoutes.login:
        return MaterialPageRoute<void>(
          settings: settings,
          builder: (_) => LoginScreen(authController: authController),
        );

      case AppRoutes.signup:
        return MaterialPageRoute<void>(
          settings: settings,
          builder: (_) => SignUpScreen(authController: authController),
        );

      case AppRoutes.forgotPassword:
        return MaterialPageRoute<void>(
          settings: settings,
          builder: (_) => PasswordResetScreen(authController: authController),
        );

      case AppRoutes.report:
        return MaterialPageRoute<void>(
          settings: settings,
          builder: (_) => Scaffold(
            appBar: AppBar(title: const Text('Report an Item')),
            body: SafeArea(
              child: ReportItemScreen(
                onReportSubmitted: onReportSubmitted,
              ),
            ),
          ),
        );

      case AppRoutes.itemDetail:
        final args = settings.arguments;
        if (args is ItemDetailArgs) {
          return MaterialPageRoute<void>(
            settings: settings,
            builder: (context) => ItemDetailScreen(
              item: args.item,
              allItems: items,
              savedReportsController: savedReportsController,
              trustController: trustController,
              onItemUpdated: onItemUpdated,
              onStartSecureChat: (item, initialMessage) {
                final conversation =
                    messagingController.openOrCreateConversation(
                  item: item,
                  currentUserName: currentUserName,
                  initialMessage: initialMessage,
                );
                notificationsController.notifyNewMessage(
                  senderName: item.reporterName,
                  itemTitle: item.title,
                  conversationId: conversation.id,
                  itemId: item.id,
                );
                return conversation.id;
              },
            ),
          );
        }
        return _notFoundRoute(settings);

      case AppRoutes.chatThread:
        final args = settings.arguments;
        if (args is ChatThreadArgs) {
          return MaterialPageRoute<void>(
            settings: settings,
            builder: (_) => ChatThreadScreen(
              conversationId: args.conversationId,
              messagingController: messagingController,
              currentUserName: currentUserName,
            ),
          );
        }
        return _notFoundRoute(settings);

      case AppRoutes.matches:
        return MaterialPageRoute<void>(
          settings: settings,
          builder: (_) => MatchesScreen(items: items),
        );

      case AppRoutes.savedReports:
        return MaterialPageRoute<void>(
          settings: settings,
          builder: (_) => SavedReportsScreen(
            savedReportsController: savedReportsController,
            allItems: items,
          ),
        );

      case AppRoutes.myReports:
        return MaterialPageRoute<void>(
          settings: settings,
          builder: (_) => MyReportsScreen(
            items: items,
            currentUserName: currentUserName,
            onItemUpdated: onItemUpdated,
            onItemDeleted: onItemDeleted,
          ),
        );

      case AppRoutes.adminDashboard:
        return MaterialPageRoute<void>(
          settings: settings,
          builder: (_) => AdminDashboardScreen(
            adminController: adminController,
            items: items,
            onItemUpdated: onItemUpdated,
            onItemDeleted: onItemDeleted,
          ),
        );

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
                  child: const Text('Back to Home'),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
